# Microwave Oven with State Machine on FPGA

<p align="center">
  <img src="https://img.shields.io/badge/HDL-Verilog-1F6FEB?style=for-the-badge" alt="Verilog">
  <img src="https://img.shields.io/badge/FPGA-Nexys%204%20%28Artix--7%29-E01F27?style=for-the-badge" alt="Nexys 4 (Artix-7)">
  <img src="https://img.shields.io/badge/ASIC-OpenLane%20%2B%20Sky130-F57C00?style=for-the-badge" alt="OpenLane + Sky130">
  <img src="https://img.shields.io/badge/Verification-Icarus%20%2B%20UVM-2EA44F?style=for-the-badge" alt="Icarus + UVM">
  <img src="https://img.shields.io/badge/License-MIT-6E40C9?style=for-the-badge" alt="MIT License">
</p>

A Verilog simulation of a microwave oven control panel for the **Digilent Nexys 4 (Xilinx Artix-7)** FPGA. It models a wall clock, user-set and preset cooking timers, power-level selection, a multiplexed 7-segment display, and audio/LED feedback, all driven by a main state machine. The same RTL is also taken through an open-source ASIC flow down to GDSII.

## Repository Structure

```
.
├── rtl/         # Synthesizable Verilog: master Micro.v + one .v per leaf module
├── testbench/   # Verification: Icarus and UVM benches (+ EDA Playground package)
├── vlsi/        # ASIC back-end flow (OpenLane + Sky130)
└── reporte/     # IEEE-format project report (LaTeX, figures under reporte/images/)
```

- **`rtl/`** holds one module per file. The master `rtl/Micro.v` `` `include ``s the eight leaf modules (`clock_divider`, `clock_segundos`, `tiempo`, `audio`, `sonido_final`, `timer`, `estado`, `decoder`) and defines the top-level `Micro`.
- **`testbench/`** contains the Icarus regression (`micro_icarus_tb.sv`), the UVM environment (`micro_uvm_tb.sv`), and a flattened EDA Playground package (`testbench/eda_playground/`).
- **`vlsi/`** hosts the back-end ASIC flow (OpenLane + Sky130, RTL→GDSII). See `vlsi/physical_design.md`.

## Architecture

The design is a single-level hierarchy: eight leaf modules wired together by the top-level `Micro`. Every sequential element runs on the **single 100 MHz board clock `clk`** and advances via **clock enables** (no derived/ripple clocks): a 1 Hz enable `en_s` for the wall clock and countdowns, and a ~1 kHz enable `en_out` for the display multiplexing and audio sampling. A global asynchronous, active-high reset `rst` fans out to every sequential module, forcing a known boot state (FSM in `IDLE`, wall clock at 19:52:04, timers at their defaults).

<p align="center">
  <img src="reporte/images/maquina_estados.png" width="540" alt="Microwave state machine">
  <br><sub>Main state machine: idle, manual timers, food presets, and power levels.</sub>
</p>

| Module | Role |
|--------|------|
| `Micro` | Top-level integration; generates the `number` 0–7 display sweep (gated by `en_out`) and wires buttons, displays, audio, LEDs and reset. |
| `clock_divider` | Generates the ~1 kHz multiplexing enable `en_out` plus the audio tone square waves (400 Hz, 1 kHz, 10 kHz) from the 100 MHz board clock. |
| `clock_segundos` | Generates the 1 Hz enable `en_s` (one-cycle strobe) time base for the wall clock and countdowns. |
| `tiempo` | 24 h wall clock (HH:MM:SS) with manual hour/minute adjust. |
| `estado` | Main FSM with priority for start, cancel, timers, presets and power. |
| `timer` | Countdown timers (60 s / 10 s / 1 s) plus food presets: descongelar 20 s, palomitas 30 s, mantequilla 5 s, pizza 15 s. |
| `decoder` | Multiplexes the 8 displays; translates digits with a combinational `seg7()` function (no large ROM). |
| `audio` / `sonido_final` | Button, cooking and end-of-cycle tones; also drive the alarm LED sequence. |

### Module block diagrams

<table>
  <tr>
    <td align="center"><img src="reporte/images/diagrama_clock_divider.png" width="300" alt="clock_divider"><br><sub><code>clock_divider</code></sub></td>
    <td align="center"><img src="reporte/images/diagrama_clock_segundos.png" width="300" alt="clock_segundos"><br><sub><code>clock_segundos</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="reporte/images/diagrama_tiempo.png" width="300" alt="tiempo"><br><sub><code>tiempo</code></sub></td>
    <td align="center"><img src="reporte/images/diagrama_timer.png" width="300" alt="timer"><br><sub><code>timer</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="reporte/images/diagrama_estado.png" width="300" alt="estado"><br><sub><code>estado</code></sub></td>
    <td align="center"><img src="reporte/images/diagrama_decoder.png" width="300" alt="decoder"><br><sub><code>decoder</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="reporte/images/diagrama_audio.png" width="300" alt="audio"><br><sub><code>audio</code></sub></td>
    <td align="center"><img src="reporte/images/diagrama_sonido_final.png" width="300" alt="sonido_final"><br><sub><code>sonido_final</code></sub></td>
  </tr>
</table>

## Build & Test

Compile/synthesize **only** `rtl/Micro.v` with `rtl/` on the include path; the `` `include ``s pull in the leaf modules. For Vivado, set the part to `xc7a100tcsg324-1` and add `rtl/` as an *include directory*.

- **Icarus regression:** `iverilog -g2012 -Wall -I rtl -s micro_icarus_tb -o /tmp/micro_icarus_tb.vvp rtl/Micro.v testbench/micro_icarus_tb.sv && vvp /tmp/micro_icarus_tb.vvp`
  Passes with 58 checks / 0 errors (prints `ICARUS_PASS`), including an async-reset test.
- **UVM:** needs a UVM-capable simulator (xsim, Questa, VCS, Xcelium); in the browser, paste the `testbench/eda_playground/` package.

## Physical Design (VLSI)

Beyond the FPGA target, the same RTL is taken to silicon with the open-source **OpenLane** flow on the **SkyWater Sky130** PDK (`clk` at 100 MHz / 10 ns). The latest run reaches GDSII clean, with no DRC, LVS, antenna, setup or hold violations.

<p align="center">
  <img src="reporte/images/micro_physical_layout.png" width="460" alt="Micro physical layout (OpenLane / Sky130)">
  <br><sub>Final physical layout of <code>Micro</code> (OpenLane / Sky130).</sub>
</p>

| Metric | Value |
|--------|-------|
| Technology | SkyWater Sky130 (130 nm) |
| Standard cells | 4,060 (320 sequential) |
| Die area | 78,645.9 µm² |
| Core utilization | 39.81 % |
| Estimated power | 2.099 mW |
| Setup / hold slack | +2.164 ns / +0.109 ns |
| DRC / LVS / antenna | 0 / 0 / 0 |

See `vlsi/physical_design.md` for the full flow notes.

## Authors

- **Maickol A. Fernández Obando**
  - Tecnológico de Costa Rica
  - Escuela de Ingeniería Electrónica
  - 2019007336
  - Campus San Carlos
  - unknownhuman@estudiantec.cr

- **Yerbis Vargas Morales**
  - Tecnológico de Costa Rica
  - Escuela de Ingeniería Electrónica
  - 2019066184
  - Campus San Carlos
  - yerbis67@estudiantec.cr

## License

This project is licensed under the MIT License.
