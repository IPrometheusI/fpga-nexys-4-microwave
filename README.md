# Development of a Microwave with State Machine on FPGA

## Introduction

This project aims to develop the simulation of an environment that functions as an interface between the user and a microwave oven device. The highlighted systems include the implementation of predefined heating processes and user-configurable processes, such as heating time and current time. These processes are developed to realistically simulate the functioning of these electronic devices, applying knowledge about the programming language used for the Nexys 4 and the logical development in problem-solving and technique creation to optimize the system's performance, ensuring communication between the user and the machine.

## Repository Structure

```
.
├── rtl/                 # All synthesizable Verilog (master file + one .v per leaf module)
│   ├── Micro.v          #   master: `include`s the leaf modules + defines top-level Micro
│   ├── clock_divider.v
│   ├── clock_segundos.v
│   ├── tiempo.v
│   ├── audio.v
│   ├── sonido_final.v
│   ├── timer.v
│   ├── estado.v
│   └── decoder.v
├── testbench/           # SystemVerilog UVM testbench (work in progress)
├── vlsi/                # VLSI flow: synthesis, P&R, STA scripts and reports (work in progress)
├── Taller_Diseño_Digital_Proyecto_4.pdf  # Original course assignment
├── CLAUDE.md            # Guidance for Claude Code working on this repo
└── README.md
```

- **`rtl/Micro.v`** is the master file: it `` `include ``s the eight leaf modules and defines the top-level `Micro` that wires them together. Compile/synthesize **only** this file (with `rtl/` on the include path); the `` `include ``s pull in the rest. Target board: Digilent Nexys 4 (Xilinx Artix-7).
- **The leaf modules** — `clock_divider`, `clock_segundos`, `tiempo`, `audio`, `sonido_final`, `timer`, `estado`, `decoder` — each live in their own `.v` next to the master under `rtl/`.
- **`testbench/`** will host the UVM verification environment in SystemVerilog (`.sv`): agents, sequences, scoreboard, and the `tb_top` that instantiates the DUT from `rtl/`.
- **`vlsi/`** hosts the back-end **ASIC** flow (OpenLane + Sky130, RTL→GDSII): see `vlsi/README.md` for a step-by-step on macOS Apple Silicon and `vlsi/openlane/config.json` for the design configuration.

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
