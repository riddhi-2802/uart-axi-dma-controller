module tb_uart_rx;

    logic clk;
    logic reset;
    logic rx;
    logic baud_tick;

    logic data_valid;
    logic [7:0] data_out;


    uart_rx dut(

        .clk(clk),
        .reset(reset),
        .rx(rx),
        .baud_tick(baud_tick),
        .data_valid(data_valid),
        .data_out(data_out)
    );

    initial begin
        clk=0;
        forever #5 clk=~clk;
    end

    initial begin
        reset=1;
        rx=1;
        baud_tick=0;
        #20 reset =0;
    end

    task send_bit(input logic bit_value);
        begin
            rx=bit_value;
            baud_tick=1;
            @(posedge clk);
            baud_tick=0;
            @(posedge clk);
        end
    endtask

    initial begin

    // Wait until reset is released
    #30;

    // UART frame
    send_bit(0);   // Start bit
    send_bit(1);   // Bit 0
    send_bit(1);   // Bit 1
    send_bit(0);   // Bit 2
    send_bit(0);   // Bit 3
    send_bit(1);   // Bit 4
    send_bit(0);   // Bit 5
    send_bit(1);   // Bit 6
    send_bit(0);   // Bit 7
    send_bit(1);   // Stop bit

    #20;
    $finish;
end

    initial begin
        $dumpfile("uart_rx.vcd");
        $dumpvars(0,tb_uart_rx);
    end
endmodule