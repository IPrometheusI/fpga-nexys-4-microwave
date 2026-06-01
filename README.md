# Microwave Oven with State Machine on FPGA

A Verilog simulation of a microwave oven control panel for the **Digilent Nexys 4 (Xilinx Artix-7)** FPGA. It models a wall clock, user-set and preset cooking timers, power-level selection, a multiplexed 7-segment display, and audio/LED feedback, all driven by a main state machine.

## Repository Structure

```
.
├── rtl/         # Synthesizable Verilog: master Micro.v + one .v per leaf module
├── testbench/   # Verification: Icarus, UVM and cocotb benches (+ EDA Playground package)
└── vlsi/        # ASIC back-end flow (OpenLane + Sky130)
```

- **`rtl/`** holds one module per file. The master `rtl/Micro.v` `` `include ``s the eight leaf modules (`clock_divider`, `clock_segundos`, `tiempo`, `audio`, `sonido_final`, `timer`, `estado`, `decoder`) and defines the top-level `Micro`.
- **`testbench/`** contains the Icarus regression (`micro_icarus_tb.sv`), the UVM environment (`micro_uvm_tb.sv`), the cocotb suite (`testbench/cocotb/`), and a flattened EDA Playground package (`testbench/eda_playground/`).
- **`vlsi/`** hosts the back-end ASIC flow (OpenLane + Sky130, RTL→GDSII). See `vlsi/README.md`.

## Build & Test

Compile/synthesize **only** `rtl/Micro.v` with `rtl/` on the include path; the `` `include ``s pull in the leaf modules. For Vivado, set the part to `xc7a100tcsg324-1` and add `rtl/` as an *include directory*.

- **Icarus regression:** `iverilog -g2012 -Wall -I rtl -s micro_icarus_tb -o /tmp/micro_icarus_tb.vvp rtl/Micro.v testbench/micro_icarus_tb.sv && vvp /tmp/micro_icarus_tb.vvp`
- **cocotb regression:** `cd testbench/cocotb && make SIM=icarus` (or `SIM=verilator`)
- **UVM:** needs a UVM-capable simulator (xsim, Questa, VCS, Xcelium); in the browser, paste the `testbench/eda_playground/` package.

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
