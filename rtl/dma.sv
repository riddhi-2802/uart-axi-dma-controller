module dma (
    input logic clk,
    input logic reset,
    input logic start,
    input logic [7:0] fifo_data,
    input logic [7:0] transfer_size,
    input logic fifo_empty,
    output logic fifo_rd_en,
    output logic done
    
);

logic [7:0] memory [0:255];
logic [$clog2(256)-1:0] mem_ptr;
logic [7:0] transfer_count;
always_ff @(posedge clk) begin

    if (reset) begin
         mem_ptr <= 0;
        transfer_count <= 0;
        fifo_rd_en <= 0;
        done <= 0;
    end

    else begin
        fifo_rd_en <= 0;
        done <= 0;

        if (start) begin
            if (!fifo_empty && transfer_count < transfer_size) begin
                fifo_rd_en <= 1;
                memory[mem_ptr]<=fifo_data;
                mem_ptr<=mem_ptr+1;
                transfer_count <= transfer_count + 1;
                if (transfer_count+1==transfer_size) begin
                    done<=1;
                end
            end

        end
    end
    

    
end

endmodule