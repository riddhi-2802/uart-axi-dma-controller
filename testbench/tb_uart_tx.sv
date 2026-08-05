module tb_uart_tx;
    logic clk;
    logic reset;
    logic baud_tick;
    logic start;
    logic [7:0] data_in;

    logic tx;
    logic busy; 


    uart_tx dut(
        .clk(clk),
        .reset(reset),
        .baud_tick(baud_tick),
        .start(start),
        .data_in(data_in),

        .tx(tx),
        .busy(busy)
    );
    initial begin
        clk=0;
        forever begin
            #5 clk=~clk;
            end
    end

    initial begin
        reset=1;
        #20;
        reset=0;
    end
    
    initial begin
        baud_tick = 0;
        start = 0;

        data_in = 8'b01010011;
        #30;
        start=1;
        #10;
        start = 0;
    end
    initial begin

        #40;

        forever begin
            #20;
            baud_tick = 1;

            #10;
            baud_tick = 0;
        end
    end
    initial begin
        
        #300;
        $finish;
    end

    initial begin
        $dumpfile("uart_wave.vcd");
        $dumpvars(0, tb_uart_tx);
    end
     
endmodule