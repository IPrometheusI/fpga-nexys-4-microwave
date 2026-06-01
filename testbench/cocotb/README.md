# cocotb regression

This directory contains a cocotb regression for `rtl/Micro.v`. It is intended
for free local simulation with Icarus Verilog, and can also be tried with
Verilator.

## Run with Icarus

```sh
cd testbench/cocotb
make SIM=icarus
```

## Run with Verilator

```sh
cd testbench/cocotb
make SIM=verilator
```

## Notes

- The Makefile compiles the DUT with `COCOTB_FAST_CLOCKS`, which enables
  simulation-only internal clocks so the regression does not wait for the large
  RTL clock dividers.
- The test checks state transitions, manual timers, food presets, power modes,
  display scan patterns, segment patterns, timer ranges, and `aud_sd`.
- Wave dumps can be requested with `WAVES=1`.
