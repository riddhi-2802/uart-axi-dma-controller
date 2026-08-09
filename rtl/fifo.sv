module fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 8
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

    // FIFO memory
    logic [DATA_WIDTH-1:0] fifo_mem [0:DEPTH-1];

    // Pointers
    logic [$clog2(DEPTH)-1:0] rd_ptr;
    logic [$clog2(DEPTH)-1:0] wr_ptr;

    // Number of stored elements
    logic [$clog2(DEPTH):0] count;

    always_ff @(posedge clk) begin

        if (reset) begin
            wr_ptr   <= 0;
            rd_ptr   <= 0;
            count    <= 0;
            data_out <= 0;
        end

        else begin

            // Write only
            if (wr_en && !full && !(rd_en && !empty)) begin

                fifo_mem[wr_ptr] <= data_in;
                wr_ptr <= wr_ptr + 1'b1;
                count <= count + 1'b1;

            end

            // Read only
            else if (rd_en && !empty && !(wr_en && !full)) begin

                data_out <= fifo_mem[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;
                count <= count - 1'b1;

            end

            // Simultaneous read and write
            else if (wr_en && !full && rd_en && !empty) begin

                fifo_mem[wr_ptr] <= data_in;
                wr_ptr <= wr_ptr + 1'b1;

                data_out <= fifo_mem[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;

                // Count remains unchanged

            end

        end

    end

    assign full  = (count == DEPTH);
    assign empty = (count == 0);

endmodule