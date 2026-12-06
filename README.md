# Sequential Multiplier – Project 1

Digital systems project developed using SystemVerilog and Intel Quartus Prime.

## Overview

This project implements a sequential signed multiplier based on the **Booth multiplication algorithm**.

Two different hardware architectures are developed and compared:

- **Structured architecture:** separates the datapath and controlpath into independent modules.
- **Flat architecture:** integrates the control logic and datapath into a single module.

Both implementations perform signed multiplication using a sequential approach.

## Features

- Sequential signed multiplication using the Booth algorithm.
- Structured architecture based on Data-Path and Control-Path separation.
- Flat architecture with integrated control and datapath logic.
- Modular RTL design using SystemVerilog.
- Finite State Machine (FSM) for operation control.
- Basic and advanced verification environments.
- Randomized stimulus generation with constrained operands.
- Scoreboard-based result checking.
- Functional coverage analysis.
- Hardware resource and timing performance analysis.

## Project Structure

```text
multiplicador-booth/
│
├── rtl/
│   ├── estructurado/
│   │   ├── multipli.sv
│   │   ├── controlpath.sv
│   │   ├── datapath.sv
│   │   ├── registro_M.sv
|   |   ├── registro_X.sv
│   │   ├── shifter_LO.sv
│   │   ├── shifter_HI.sv
|   |   └── sum_sub.sv
│   │
│   └── plano/
│       └── multipli.sv
│
├── testbench/
│   ├── multipli_tb_avanzado.sv
│   └── multipli_tb.sv
│
├── quartus/
│   ├── estructurado/
│   │   ├── estructurado_avanzado.qpf
│   │   └── estructurado_avanzado.qsf
|   |
│   ├── plano/
│   │   ├── plano.qpf
│   │   └── plano.qsf
|   |   
│   └── archives/
│       ├── estructurado_avanzado.qar
│       └── plano.qar
│   
├── docs/
│   ├── Multiplicador_Report.pdf
│   └── Informe_Prestaciones.pdf
│
├── .gitignore
└── README.md
```

## Simulation and Verification

Two different testbenches have been developed to verify the structured multiplier architecture.

- **Basic testbench:** verifies the multiplier operation using directed and randomized test cases, checking the correctness of the results.
- **Advanced testbench:** uses SystemVerilog verification features, including constrained random stimulus generation, scoreboard-based checking and functional coverage.

Both testbenches have been simulated to verify the correct behavior of the multiplier.

## Implementation

- **FPGA Family:** Intel Cyclone IV
- **FPGA Device:** EP4CE115F29C7
- **Design Software:** Intel Quartus Prime
- **Simulation:** QuestaSim
- **HDL:** SystemVerilog
- **Multiplication Algorithm:** Booth
- **Architectures:** Structured and Flat
- **Operation:** Sequential signed multiplication

## Performance Analysis

Both architectures have been synthesized and analyzed using Intel Quartus Prime.

The performance report includes:

- Logic element and register utilization.
- Maximum operating frequency (Fmax).
- Operation latency.
- Maximum operation throughput.
- Comparison between structured and flat implementations.

## Documentation

The project documentation is available in the [`docs/`](docs/) directory.

- **Memoria:** describes the multiplier design, hardware architectures and verification methodology.
- **Performance Report:** presents the synthesis results and performance comparison between both architectures.

## Authors

- **Diego Alonso Romera**   [GitHub Profile](https://github.com/di0603)
- **Adrián Rubio Hervás**   [GitHub Profile](https://github.com/adriantel)

Universitat Politècnica de València (UPV)
