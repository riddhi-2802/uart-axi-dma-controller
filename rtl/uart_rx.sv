module uart_rx (
    input logic clk,
    input logic reset,
    input logic baud_tick,
    input logic rx,

    output logic [7:0] data_out,
    output logic data_valid

);

typedef enum logic [1:0] { 
    IDLE,
    START,
    DATA,
    STOP
} state_t;

state_t state;

logic [7:0] shift_reg;
logic [2:0] bit_counter;

always_ff @(posedge clk) begin
    if (reset) begin
        state<=IDLE;
        shift_reg<=8'b0;
        bit_counter<=3'b0;
        data_valid<=1'b0;
        data_out<=8'b0;
    end
    else begin
        case (state)
            IDLE: begin
                data_valid<=1'b0;
                 if (rx==1'b0) begin
                    state<=START;
                    bit_counter<=3'b0;
                 end
            
            end

            START: begin
                if (baud_tick) begin
                    state<= DATA;
                end

            end

            DATA: begin
                if (baud_tick) begin
                    shift_reg[bit_counter]<=rx;
                    if (bit_counter==3'b111) begin
                        state<=STOP;
                    end

                    else begin
                        bit_counter<=bit_counter+1;
                    end
                
                end

            end

            STOP: begin
                if (baud_tick) begin
                    data_out<=shift_reg;
                    data_valid<=1'b1;
                    state<=IDLE;
                end

            end
        
        endcase

    end


end


endmodule