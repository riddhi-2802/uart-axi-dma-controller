module dma (
    input logic clk,
    input logic reset,

    input logic start,

    input logic [7:0] fifo_data,
    input logic [7:0] transfer_size,
    input logic fifo_empty,

    output logic fifo_rd_en,

    output logic [7:0] axi_data,
    output logic [7:0] axi_address,
    output logic axi_write_en,

    output logic done
);

logic [7:0] mem_ptr;
logic [7:0] transfer_count;

typedef enum logic [1:0] {
    IDLE,
    READ_FIFO,
    WAIT_FIFO,
    WRITE_AXI
} state_t;

state_t state;

always_ff @(posedge clk) begin

    if (reset) begin

        mem_ptr        <= 8'd0;
        transfer_count <= 8'd0;

        fifo_rd_en     <= 1'b0;

        axi_data       <= 8'd0;
        axi_address    <= 8'd0;
        axi_write_en   <= 1'b0;

        done           <= 1'b0;

        state          <= IDLE;

    end

    else begin

        // Default signals
        fifo_rd_en   <= 1'b0;
        axi_write_en <= 1'b0;
        done         <= 1'b0;

        case (state)

            // --------------------------------
            // Wait for DMA start
            // --------------------------------
            IDLE: begin

                if (start) begin

                    mem_ptr        <= 8'd0;
                    transfer_count <= 8'd0;

                    state <= READ_FIFO;

                end

            end


            // --------------------------------
            // Request one byte from FIFO
            // --------------------------------
            READ_FIFO: begin

                if (!fifo_empty &&
                    transfer_count < transfer_size) begin

                    fifo_rd_en <= 1'b1;

                    // FIFO data_out updates on
                    // the clock edge.
                    state <= WAIT_FIFO;

                end

            end


            // --------------------------------
            // Wait for FIFO data_out to update
            // --------------------------------
            WAIT_FIFO: begin

                state <= WRITE_AXI;

            end


            // --------------------------------
            // Write FIFO data to AXI
            // --------------------------------
            WRITE_AXI: begin

                axi_data     <= fifo_data;
                axi_address  <= mem_ptr;
                axi_write_en <= 1'b1;

                mem_ptr        <= mem_ptr + 1'b1;
                transfer_count <= transfer_count + 1'b1;

                if (transfer_count + 1'b1 >= transfer_size) begin

                    done  <= 1'b1;
                    state <= IDLE;

                end

                else begin

                    state <= READ_FIFO;

                end

            end


            // --------------------------------
            // Safety state
            // --------------------------------
            default: begin

                state <= IDLE;

            end

        endcase

    end

end

endmodule