module top(
    input logic clk,
    input logic reset,

    input logic tx_start,
    input logic dma_start,

    input logic [7:0] tx_data,
    input logic [7:0] transfer_size,

    output logic dma_done,
    output logic tx_busy_out
);

    logic baud_tick;

    logic serial_line;

    logic tx_busy;

    logic [7:0] rx_data;
    logic rx_data_valid;

    logic [7:0] fifo_data;
    logic fifo_empty;
    logic fifo_full;
    logic fifo_rd_en;

    logic [7:0] axi_data;
    logic [7:0] axi_address;
    logic axi_write_en;

    logic axi_done;

    // Export UART TX busy signal
    assign tx_busy_out = tx_busy;

    //------------------------------------
    // Baud Generator
    //------------------------------------
    baud_generator baud_gen(
        .clk(clk),
        .reset(reset),
        .baud_tick(baud_tick)
    );

    //------------------------------------
    // UART Transmitter
    //------------------------------------
    uart_tx tx(
        .clk(clk),
        .reset(reset),
        .baud_tick(baud_tick),
        .start(tx_start),
        .data_in(tx_data),

        .tx(serial_line),
        .busy(tx_busy)
    );

    //------------------------------------
    // UART Receiver
    //------------------------------------
    uart_rx rx(
        .clk(clk),
        .reset(reset),
        .baud_tick(baud_tick),
        .rx(serial_line),

        .data_out(rx_data),
        .data_valid(rx_data_valid)
    );

    //------------------------------------
    // FIFO
    //------------------------------------
    fifo fifo_buffer(
        .clk(clk),
        .reset(reset),

        .data_in(rx_data),

        .wr_en(rx_data_valid),

        .rd_en(fifo_rd_en),

        .data_out(fifo_data),

        .full(fifo_full),

        .empty(fifo_empty)
    );

    //------------------------------------
    // DMA
    //------------------------------------
    dma dma_controller(
        .clk(clk),
        .reset(reset),

        // Start DMA only when triggered externally and FIFO has enough data
        .start(dma_start && !fifo_empty),

        .fifo_data(fifo_data),

        .transfer_size(transfer_size),

        .fifo_empty(fifo_empty),

        .fifo_rd_en(fifo_rd_en),

        .axi_data(axi_data),

        .axi_address(axi_address),

        .axi_write_en(axi_write_en),

        .done(dma_done)
    );

    //------------------------------------
    // AXI Master
    //------------------------------------
    axi_master axi(
        .clk(clk),
        .reset(reset),

        .data_in(axi_data),

        .address(axi_address),

        .write_en(axi_write_en),

        .done(axi_done)
    );

endmodule
