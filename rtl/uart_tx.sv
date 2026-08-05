module uart_tx (
    input logic clk,
    input logic reset,
    input logic baud_tick,
    input logic start,
    input logic [7:0] data_in,

    output logic tx,
    output logic busy

);

logic [7:0] shift_reg;
logic [2:0] bit_counter;
 
typedef enum logic [1:0]{
    IDLE,
    START,
    DATA,
    STOP
 } state_t;
state_t state;

always_ff @(posedge clk) begin

    if (reset) begin
        state<=IDLE;
        tx<=1'b1;
        busy<=1'b0;
        shift_reg<=0;
        bit_counter<=0;
    end

    else begin
        case (state)

            IDLE: begin
                tx<=1'b1;
                busy<=1'b0;
                
                if (start) begin

                    shift_reg<=data_in;
                    bit_counter<=0;
                    busy<=1'b1;
                    state<=START;
                end
            end

            START: begin
                tx<=1'b0;

                if (baud_tick) begin
                    
                    state<=DATA;
                end
            end

            DATA: begin
                tx<= shift_reg[0];
                if (baud_tick) begin
                    shift_reg<=shift_reg >>1;
                    bit_counter<=bit_counter+1;

                    if (bit_counter==7) 
                        state<=STOP;
                    else
                        state<=DATA;
                end
            end

            STOP: begin

                tx<=1'b1;
                if(baud_tick) begin
                    busy<=1'b0;
                    state<=IDLE;
                end
            end

    
        endcase
    end
end

endmodule