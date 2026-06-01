import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


ST_SEC60 = 2
ST_SEC10 = 3
ST_SEC1 = 4
ST_IDLE = 5
ST_DESCONGELAR = 6
ST_PALOMITAS = 7
ST_MANTEQUILLA = 8
ST_PIZZA = 9
ST_P100 = 10
ST_P350 = 11
ST_P700 = 12

INPUT_NAMES = [
    "up_start",
    "right_60",
    "down_cancel",
    "left_1",
    "center_10",
    "button_descongelar",
    "button_palomitas",
    "button_mantequilla",
    "button_pizza",
    "mod_hour",
    "mod_min",
    "plus",
    "minus",
    "boton_100",
    "boton_350",
    "boton_700",
]

DISPLAY_PATTERNS = {
    0b11111110,
    0b11111101,
    0b11110111,
    0b11101111,
    0b10111111,
    0b01111111,
    0b11011111,
    0b11111011,
}

SEGMENT_PATTERNS = {
    0b0000001,
    0b1001111,
    0b0010010,
    0b0000110,
    0b1001100,
    0b0100100,
    0b0100000,
    0b0001111,
    0b0000000,
    0b0000100,
    0b1111111,
    0b0011000,
}

LEGAL_STATES = {
    ST_SEC60,
    ST_SEC10,
    ST_SEC1,
    ST_IDLE,
    ST_DESCONGELAR,
    ST_PALOMITAS,
    ST_MANTEQUILLA,
    ST_PIZZA,
    ST_P100,
    ST_P350,
    ST_P700,
}


class MicroCoverage:
    def __init__(self):
        self.states = set()
        self.state_transitions = set()
        self.displays = set()
        self.segments = set()
        self.finish_seen = False
        self.led_seen = False
        self.last_state = None
        self.invalid_state_samples = 0
        self.invalid_display_samples = 0
        self.invalid_segment_samples = 0

    def sample(self, dut):
        state = safe_int(dut.state)
        if state in LEGAL_STATES:
            self.states.add(state)
            if self.last_state is not None and self.last_state != state:
                self.state_transitions.add((self.last_state, state))
            self.last_state = state
        elif state is not None:
            self.invalid_state_samples += 1

        displays = safe_int(dut.displays)
        if displays in DISPLAY_PATTERNS:
            self.displays.add(displays)
        elif displays is not None:
            self.invalid_display_samples += 1

        segments = safe_int(dut.segments)
        if segments in SEGMENT_PATTERNS:
            self.segments.add(segments)
        elif segments is not None:
            self.invalid_segment_samples += 1

        finish_sound = safe_int(dut.finish_sound)
        if finish_sound == 1:
            self.finish_seen = True

        leds = safe_int(dut.leds)
        if leds not in (None, 0):
            self.led_seen = True

    def summary(self):
        return (
            f"states={sorted(self.states)} "
            f"transitions={sorted(self.state_transitions)} "
            f"displays={len(self.displays)}/8 "
            f"segments={len(self.segments)} "
            f"finish={int(self.finish_seen)} leds={int(self.led_seen)} "
            f"invalid_samples="
            f"{self.invalid_state_samples}/"
            f"{self.invalid_display_samples}/"
            f"{self.invalid_segment_samples}"
        )


def safe_int(handle):
    value = handle.value
    if not value.is_resolvable:
        return None
    return int(value)


def set_input(dut, name, value):
    getattr(dut, name).value = int(value)


def clear_inputs(dut):
    for name in INPUT_NAMES:
        set_input(dut, name, 0)


async def settle_after_edge(dut):
    await RisingEdge(dut.clk)
    await Timer(1, unit="ps")


async def wait_cycles(dut, cycles):
    for _ in range(cycles):
        await settle_after_edge(dut)


async def press_signal(dut, signal_name, hold_cycles=4, idle_cycles=8):
    clear_inputs(dut)
    await settle_after_edge(dut)
    set_input(dut, signal_name, 1)
    await wait_cycles(dut, hold_cycles)
    clear_inputs(dut)
    await wait_cycles(dut, idle_cycles)


async def press_clock_adjust(dut, mode_name, direction_name, hold_cycles=4):
    clear_inputs(dut)
    await settle_after_edge(dut)
    set_input(dut, mode_name, 1)
    set_input(dut, direction_name, 1)
    await wait_cycles(dut, hold_cycles)
    clear_inputs(dut)
    await wait_cycles(dut, 8)


async def expect_state(dut, expected, label):
    await wait_cycles(dut, 2)
    observed = safe_int(dut.state)
    assert observed == expected, f"{label}: state esperado={expected}, observado={observed}"


async def start_fast_clocks(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())


async def coverage_monitor(dut, coverage):
    while True:
        await settle_after_edge(dut)
        coverage.sample(dut)


async def wait_for_valid_display_outputs(dut, timeout_cycles=200):
    last_displays = None
    last_segments = None
    for _ in range(timeout_cycles):
        await wait_cycles(dut, 1)
        last_displays = safe_int(dut.displays)
        last_segments = safe_int(dut.segments)
        if last_displays in DISPLAY_PATTERNS and last_segments in SEGMENT_PATTERNS:
            return

    raise AssertionError(
        "No se observo salida de display valida; "
        f"ultimo displays={last_displays!r} segments={last_segments!r}"
    )


def check_timer_ranges(dut):
    checks = {
        "segundo_descongelar_out": (dut.segundo_descongelar_out, 20),
        "segundo_palomitas_out": (dut.segundo_palomitas_out, 30),
        "segundo_mantequilla_out": (dut.segundo_mantequilla_out, 5),
        "segundo_pizza_out": (dut.segundo_pizza_out, 15),
        "segundo_1_out": (dut.segundo_1_out, 1),
    }
    for name, (signal, maximum) in checks.items():
        value = safe_int(signal)
        if value is not None:
            assert value <= maximum, f"{name} fuera de rango: {value} > {maximum}"


@cocotb.test()
async def micro_directed_regression(dut):
    coverage = MicroCoverage()

    await start_fast_clocks(dut)
    cocotb.start_soon(coverage_monitor(dut, coverage))

    clear_inputs(dut)
    await wait_cycles(dut, 10)

    await press_signal(dut, "down_cancel")
    await expect_state(dut, ST_IDLE, "cancel inicial")

    await press_signal(dut, "boton_100")
    await expect_state(dut, ST_P100, "boton 100W")
    await press_signal(dut, "boton_350")
    await expect_state(dut, ST_P350, "boton 350W")
    await press_signal(dut, "boton_700")
    await expect_state(dut, ST_P700, "boton 700W")

    await press_signal(dut, "right_60")
    await expect_state(dut, ST_SEC60, "boton 60s")
    await press_signal(dut, "up_start")
    await wait_cycles(dut, 20)
    await press_signal(dut, "down_cancel")
    await expect_state(dut, ST_IDLE, "cancel despues 60s")

    await press_signal(dut, "center_10")
    await expect_state(dut, ST_SEC10, "boton 10s")
    await press_signal(dut, "up_start")
    await wait_cycles(dut, 20)
    await press_signal(dut, "down_cancel")
    await expect_state(dut, ST_IDLE, "cancel despues 10s")

    await press_signal(dut, "left_1")
    await expect_state(dut, ST_SEC1, "boton 1s")
    await press_signal(dut, "up_start")
    await wait_cycles(dut, 60)
    check_timer_ranges(dut)
    await press_signal(dut, "down_cancel")
    await expect_state(dut, ST_IDLE, "cancel despues 1s")

    await press_signal(dut, "button_descongelar")
    await expect_state(dut, ST_DESCONGELAR, "boton descongelar")
    check_timer_ranges(dut)
    await press_signal(dut, "down_cancel")

    await press_signal(dut, "button_palomitas")
    await expect_state(dut, ST_PALOMITAS, "boton palomitas")
    check_timer_ranges(dut)
    await press_signal(dut, "down_cancel")

    await press_signal(dut, "button_mantequilla")
    await expect_state(dut, ST_MANTEQUILLA, "boton mantequilla")
    check_timer_ranges(dut)
    await press_signal(dut, "down_cancel")

    await press_signal(dut, "button_pizza")
    await expect_state(dut, ST_PIZZA, "boton pizza")
    check_timer_ranges(dut)
    await press_signal(dut, "down_cancel")

    await press_clock_adjust(dut, "mod_hour", "plus")
    await press_clock_adjust(dut, "mod_hour", "minus")
    await press_clock_adjust(dut, "mod_min", "plus")
    await press_clock_adjust(dut, "mod_min", "minus")

    await wait_cycles(dut, 120)
    await wait_for_valid_display_outputs(dut)

    missing_states = sorted(LEGAL_STATES - coverage.states)
    assert not missing_states, f"Estados no cubiertos: {missing_states}"

    missing_displays = DISPLAY_PATTERNS - coverage.displays
    assert not missing_displays, f"Displays no cubiertos: {sorted(missing_displays)}"

    aud_sd = safe_int(dut.aud_sd)
    assert aud_sd == 1, f"aud_sd esperado=1 observado={aud_sd}"

    dut._log.info("COCOTB_COVERAGE %s", coverage.summary())
