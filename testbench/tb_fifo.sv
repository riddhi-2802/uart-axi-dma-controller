module fifo_tb;
    logic clk;
    logic reset;
    logic [7:0] data_in;
    logic rd_en;
    logic wr_en;
    logic [7:0] data_out;
    logic full;
    logic empty;


fifo #(
    .DATA_WIDTH(8),
    .DEPTH(8)
) dut(
    .clk(clk),
    .reset(reset),
    .data_in(data_in),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .data_out(data_out),
    .full(full),
    .empty(empty)
);

initial begin
    clk=0;
    forever #5 clk=~clk;
end

initial begin
    reset=1;
    wr_en=0;
    rd_en=0;
    data_in=0;
    #20;
    reset = 0;
    data_in = 8'hA5;
    wr_en = 1;
    #10;
    wr_en = 0;
    #10;
    data_in = 8'h3C;
    wr_en = 1;
    #10;
    wr_en = 0;
    #10;
    data_in = 8'h7F;
    wr_en = 1;
    #10;
    wr_en = 0;
    #20;

    // Read 1
    rd_en = 1;
    #10;
    rd_en = 0;

    // Read 2
    #10;
    rd_en = 1;
    #10;
    rd_en = 0;

    // Read 3
    #10;
    rd_en = 1;
    #10;
    rd_en = 0;

    #20;
    $finish;
end

initial begin
    $dumpfile("fifo.vcd");
    $dumpvars(0, fifo_tb);
end


endmodule