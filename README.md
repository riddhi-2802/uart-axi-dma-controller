# UART controller with FIFO and DMA

A SystemVerilog design that receives bytes over UART, buffers them in a FIFO, and uses a DMA controller to write them to consecutive memory addresses through a simplified AXI-style interface.

```mermaid
flowchart LR
    TX[UART TX] -->|serial| RX[UART RX] --> FIFO[FIFO] --> DMA[DMA controller] --> AXI[AXI-style write] --> MEM[(Memory)]
```

![End-to-end simulation in GTKWave](screenshots/uart_dma_full_waveform.png)

## Modules

| File | What it does |
|:--|:--|
| `baud_generator.sv` | Generates the baud-rate tick for the UART blocks |
| `uart_tx.sv` | Sends 8-bit data as a serial stream |
| `uart_rx.sv` | Receives the serial stream and flags each valid byte |
| `fifo.sv` | Buffers received bytes before the DMA transfer |
| `dma.sv` | Reads the FIFO and drives memory address, data and write enable |
| `axi_master.sv` | Simplified AXI-style memory write interface |
| `top.sv` | Connects the full path |

## DMA state machine

```mermaid
stateDiagram-v2
    direction LR
    [*] --> IDLE
    IDLE --> READ_FIFO: start
    READ_FIFO --> WAIT_FIFO
    WAIT_FIFO --> WRITE_AXI
    WRITE_AXI --> READ_FIFO: more data
    WRITE_AXI --> IDLE: complete
```

`WAIT_FIFO` gives the FIFO output time to update before the DMA captures the byte.

## Verification

`testbench/tb_top.sv` checks the whole path. Each main block also has its own testbench.

| Test | Bytes sent | Memory after transfer | Result |
|:--|:--|:--|:--|
| Three bytes | `A5` `3C` `7F` | `[0]=A5` `[1]=3C` `[2]=7F` | Passed |
| Single byte | `B2` | `[0]=B2` | Passed |

## Run it

You need Icarus Verilog and GTKWave.

```bash
iverilog -g2012 -o top_sim rtl/*.sv testbench/tb_top.sv
vvp top_sim
gtkwave top.vcd
```

## Scope

The memory side is a simplified AXI-style interface, not a full AXI4 or AXI4-Lite implementation. This version verifies the data path in RTL simulation.

## Next

- AXI4-Lite with full handshaking
- DMA status and interrupt reporting
- SystemVerilog Assertions, functional coverage and a UVM environment
- FPGA validation

## Author

Riddhima Prakash, B.E. Electronics and Communication Engineering, BMS College of Engineering, Bengaluru
