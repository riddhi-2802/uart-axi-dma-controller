`timescale 1ns/1ps

module tb_top;

logic clk;
logic reset;

logic tx_start;
logic dma_start;

logic [7:0] tx_data;
logic [7:0] transfer_size;

logic dma_done;
logic tx_busy_out;


// ============================================================
// DUT
// ============================================================

top dut (
    .clk(clk),
    .reset(reset),

    .tx_start(tx_start),
    .dma_start(dma_start),

    .tx_data(tx_data),
    .transfer_size(transfer_size),

    .dma_done(dma_done),
    .tx_busy_out(tx_busy_out)
);


// ============================================================
// 100 MHz CLOCK
// ============================================================

always #5 clk = ~clk;


// ============================================================
// TASK: SEND ONE UART BYTE
// ============================================================

task automatic send_byte(input logic [7:0] data);
begin

    @(negedge clk);

    tx_data  = data;
    tx_start = 1'b1;

    @(negedge clk);

    tx_start = 1'b0;

    wait(tx_busy_out == 1'b1);
    wait(tx_busy_out == 1'b0);

end
endtask


// ============================================================
// TASK: START DMA
// ============================================================

task automatic start_dma;
begin

    @(negedge clk);

    dma_start = 1'b1;

    @(negedge clk);

    dma_start = 1'b0;

    $display("DMA Started");

    wait(dma_done == 1'b1);

    $display("DMA Finished");

    // Allow final AXI memory write to complete
    #20;

end
endtask


// ============================================================
// TEST 1: THREE BYTE TRANSFER
//
// A5 -> Memory[0]
// 3C -> Memory[1]
// 7F -> Memory[2]
// ============================================================

task automatic test_three_bytes;
begin

    $display("");
    $display("========================================");
    $display("      TEST 1: THREE BYTE TRANSFER");
    $display("========================================");

    // Reset
    reset = 1'b1;

    repeat(2) @(posedge clk);

    reset = 1'b0;

    transfer_size = 8'd3;

    $display("Reset released");

    // Send bytes
    send_byte(8'hA5);
    $display("Sent: A5");

    send_byte(8'h3C);
    $display("Sent: 3C");

    send_byte(8'h7F);
    $display("Sent: 7F");

    // Allow RX and FIFO to settle
    #100;

    // Start DMA
    start_dma;

    // Display memory
    $display("");
    $display("Memory[0] = %h", dut.axi.memory[0]);
    $display("Memory[1] = %h", dut.axi.memory[1]);
    $display("Memory[2] = %h", dut.axi.memory[2]);

    // Verify
    if ((dut.axi.memory[0] === 8'hA5) &&
        (dut.axi.memory[1] === 8'h3C) &&
        (dut.axi.memory[2] === 8'h7F)) begin

        $display("TEST 1 PASSED");

    end
    else begin

        $display("TEST 1 FAILED");

    end

end
endtask


// ============================================================
// TEST 2: SINGLE BYTE TRANSFER
//
// B2 -> Memory[0]
// ============================================================

task automatic test_single_byte;
begin

    $display("");
    $display("========================================");
    $display("      TEST 2: SINGLE BYTE TRANSFER");
    $display("========================================");

    // Reset
    reset = 1'b1;

    repeat(2) @(posedge clk);

    reset = 1'b0;

    transfer_size = 8'd1;

    $display("Reset released");

    // Send one byte
    send_byte(8'hB2);

    $display("Sent: B2");

    // Allow RX and FIFO to settle
    #100;

    // Start DMA
    start_dma;

    // Display memory
    $display("");
    $display("Memory[0] = %h", dut.axi.memory[0]);

    // Verify
    if (dut.axi.memory[0] === 8'hB2) begin

        $display("TEST 2 PASSED");

    end
    else begin

        $display("TEST 2 FAILED");

    end

end
endtask


// ============================================================
// MAIN TEST
// ============================================================

initial begin

    // Initial values
    clk = 1'b0;

    reset = 1'b1;

    tx_start = 1'b0;
    dma_start = 1'b0;

    tx_data = 8'h00;
    transfer_size = 8'd0;

    // Initial reset
    #20;

    reset = 1'b0;


    // TEST 1
    test_three_bytes;


    // TEST 2
    test_single_byte;


    // Final message
    $display("");
    $display("========================================");
    $display("        ALL TESTS COMPLETED");
    $display("========================================");

    #20;

    $finish;

end


// ============================================================
// WAVEFORM DUMP
// ============================================================

initial begin

    $dumpfile("top.vcd");
    $dumpvars(0, tb_top);

end

endmodule