module fifo #(
    parameter DATA_WIDTH=8,
    parameter DEPTH=8
)(
    input logic clk,
    input logic reset,
    input logic [DATA_WIDTH-1:0] data_in,
    input logic rd_en,
    input logic wr_en,
    output logic [DATA_WIDTH-1:0] data_out,
    output logic full,
    output logic empty
);

// FIFO Memory
logic [DATA_WIDTH-1:0] fifo_mem [0:DEPTH-1];
// Read Pointer
logic [$clog2(DEPTH)-1:0] rd_ptr;
// Write Pointer
logic [$clog2(DEPTH)-1:0] wr_ptr;
// Count
logic [$clog2(DEPTH):0] count;

always_ff @(posedge clk) begin
    if (reset) begin
        wr_ptr <= 0;
        rd_ptr <= 0;
        count <= 0;
        data_out <= 0;
       
    end
    else begin


        //case 1: read and write together (simultaneous)
        if (wr_en && !full && rd_en && !empty) begin
            fifo_mem[wr_ptr]<=data_in;
            wr_ptr<=wr_ptr+1;

            data_out<=fifo_mem[rd_ptr];
            rd_ptr<=rd_ptr+1;
        end

        else if (wr_en && !full) begin
            fifo_mem[wr_ptr]<= data_in;
            wr_ptr<=wr_ptr+1;
            count<=count+1;
        end

        else if (rd_en && !empty) begin
            data_out<=fifo_mem[rd_ptr];
            rd_ptr<=rd_ptr+1;
            count<=count-1;
        end

              
        
    end
    
end

assign full=(count==DEPTH);
assign empty=(count==0);
endmodule
