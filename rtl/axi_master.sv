module axi_master(
    input logic clk,
    input logic reset,
    input logic [7:0] data_in,
    input logic [7:0] address,
    input logic write_en,
    output logic done
);
logic [7:0] memory [0:255];
always_ff @(posedge clk) begin
    if (reset) begin
        done <= 0;
    end
    else begin
        done <= 0;

        if (write_en) begin
            memory[address] <= data_in;
            done <= 1;
        end
    end

end
endmodule