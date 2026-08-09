module dma_tb;
    logic clk;
    logic reset;
    logic start;
    logic [7:0] fifo_data;
    logic [7:0] transfer_size;
    logic fifo_empty;
    logic fifo_rd_en;
    logic [7:0] axi_data;
    logic [7:0] axi_address;
    logic axi_write_en;
    logic done;

dma dut (
    .clk(clk),
    .reset(reset),
    .start(start),
    .fifo_data(fifo_data),
    .transfer_size(transfer_size),
    .fifo_empty(fifo_empty),
    .fifo_rd_en(fifo_rd_en),
    .axi_data(axi_data),
    .axi_address(axi_address),
    .axi_write_en(axi_write_en),
    .done(done)

);

initial begin
    clk=0;
    forever #5 clk=~clk;
end

initial begin
    reset = 1;
    start = 0;
    fifo_empty = 1;
    fifo_data = 0;
    transfer_size = 0;

    #20;
    reset = 0;

    transfer_size = 3;
    start = 1;
    fifo_empty = 0;

    fifo_data = 8'hA5;
    #10;

    fifo_data = 8'h3C;
    #10;

    fifo_data = 8'h7F;
    #10;

    fifo_empty = 1;
    #20;
    $finish;

    
end

initial begin
    $dumpfile("dma.vcd");
    $dumpvars(0,dma_tb);
end



endmodule