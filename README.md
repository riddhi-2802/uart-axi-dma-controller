AXI-Based UART Controller with FIFO and DMA

A SystemVerilog RTL project implementing an end-to-end UART data path with FIFO buffering and DMA-based memory transfers through a simplified AXI-style interface.

Overview

The design receives serial UART data, buffers the received bytes in a FIFO, and uses a DMA controller to transfer the buffered data to consecutive memory locations.

Data Flow
UART TX
   |
   v
UART RX
   |
   v
FIFO Buffer
   |
   v
DMA Controller
   |
   v
Simplified AXI-Style Interface
   |
   v
Memory

The integrated top-level module connects the UART transmitter, UART receiver, baud generator, FIFO, DMA controller, and AXI-style memory interface.

Features
SystemVerilog RTL implementation
UART transmitter and receiver
Baud-rate tick generation
8-bit FIFO buffering
DMA controller with transfer-size control
FIFO read sequencing with a dedicated wait state
Consecutive memory addressing during DMA transfers
Simplified AXI-style write interface
Integrated top-level module
Unit-level and end-to-end simulation testbenches
Icarus Verilog simulation
GTKWave waveform analysis
Module Description
Module	Description
baud_generator.sv	Generates the baud-rate timing tick used by the UART TX/RX blocks.
uart_tx.sv	Serializes 8-bit parallel data for UART transmission.
uart_rx.sv	Receives the UART serial stream and produces parallel 8-bit data with a valid indication.
fifo.sv	Buffers received UART bytes before DMA transfer.
dma.sv	Reads bytes from the FIFO and generates memory address, data, and write-control signals.
axi_master.sv	Provides the simplified AXI-style memory write interface used in the current version.
top.sv	Integrates the complete UART → FIFO → DMA → AXI-style data path.
DMA Operation

The DMA controller uses a four-state finite state machine:

IDLE
  |
  v
READ_FIFO
  |
  v
WAIT_FIFO
  |
  v
WRITE_AXI
  |
  +---- more data ----> READ_FIFO
  |
  +---- complete ------> IDLE

The WAIT_FIFO state gives the FIFO output time to update before the DMA captures the byte for the AXI-style write.

For a three-byte transfer:

FIFO Data       A5       3C       7F
Memory Address  00       01       02
Memory Data     A5       3C       7F
Verification

The integrated testbench testbench/tb_top.sv performs end-to-end verification of the UART → RX → FIFO → DMA → AXI-style memory path.

Test 1 - Three-Byte Transfer

Three UART bytes are transmitted:

A5 → 3C → 7F

Expected memory contents:

Memory[0] = A5
Memory[1] = 3C
Memory[2] = 7F

Result: TEST 1 PASSED

Test 2 - Single-Byte Transfer

A single UART byte is transmitted:

B2

Expected memory contents:

Memory[0] = B2

Result: TEST 2 PASSED

Final Simulation Result
========================================
      TEST 1: THREE BYTE TRANSFER
========================================
Reset released
Sent: A5
Sent: 3C
Sent: 7F
DMA Started
DMA Finished

Memory[0] = a5
Memory[1] = 3c
Memory[2] = 7f
TEST 1 PASSED

========================================
      TEST 2: SINGLE BYTE TRANSFER
========================================
Reset released
Sent: B2
DMA Started
DMA Finished

Memory[0] = b2
TEST 2 PASSED

========================================
        ALL TESTS COMPLETED
========================================

The end-to-end data path was verified for both multi-byte and single-byte transfers.

Waveform

The final integrated simulation was captured using GTKWave.

The waveform demonstrates:

UART transmit data
UART receive data
UART busy status
FIFO read activity
FIFO data
FIFO empty/full status
DMA start
DMA completion
DMA FIFO read enable
AXI-style write enable
AXI-style address
AXI-style data
Simulation
Prerequisites
Icarus Verilog
GTKWave
SystemVerilog support
Compile
iverilog -g2012 -o top_sim rtl/*.sv testbench/tb_top.sv
Run
vvp top_sim
View Waveform
gtkwave top.vcd
Individual Module Simulation

Individual testbenches are provided for the major RTL blocks:

testbench/
├── tb_axi.sv
├── tb_baud_generator.sv
├── tb_dma.sv
├── tb_fifo.sv
├── tb_top.sv
├── tb_uart_rx.sv
└── tb_uart_tx.sv
Repository Structure
uart-axi-dma-controller/
│
├── rtl/
│   ├── axi_master.sv
│   ├── baud_generator.sv
│   ├── dma.sv
│   ├── fifo.sv
│   ├── top.sv
│   ├── uart_rx.sv
│   └── uart_tx.sv
│
├── testbench/
│   ├── tb_axi.sv
│   ├── tb_baud_generator.sv
│   ├── tb_dma.sv
│   ├── tb_fifo.sv
│   ├── tb_top.sv
│   ├── tb_uart_rx.sv
│   └── tb_uart_tx.sv
│
├── docs/
│   └── waveforms/
│
├── reports/
│
├── screenshots/
│
└── README.md
Tools Used
SystemVerilog
Icarus Verilog
GTKWave
VS Code
WSL / Ubuntu
Git / GitHub
Current Scope and Limitation

The current implementation uses a simplified AXI-style memory interface for the DMA destination.

It does not claim to be a complete AXI4 or AXI4-Lite protocol implementation.

The current version focuses on demonstrating and verifying the complete:

UART
  ↓
UART RX
  ↓
FIFO
  ↓
DMA
  ↓
AXI-Style Interface
  ↓
Memory

data path at the RTL simulation level.

Future Work - V2
Full AXI4/AXI4-Lite protocol implementation
More complete AXI handshaking
Improved DMA control and status handling
DMA interrupt/status reporting
UVM-based verification environment
SystemVerilog Assertions (SVA)
Functional coverage
Code coverage
Additional corner-case testing
Stress testing
More extensive protocol verification
FPGA hardware validation
Learning Outcomes

This project provided practical experience with:

SystemVerilog RTL design
Modular hardware architecture
UART communication
Synchronous FIFO design
FSM-based DMA control
RTL module integration
Memory-mapped data transfer concepts
RTL simulation and debugging
Waveform-based verification using GTKWave
Git and GitHub-based hardware project management
Author

Riddhima Prakash

BMS College of Engineering
Electronics and Communication Engineering
