module tb_axi_master;

    logic clk;
    logic reset;
    logic [7:0] data_in;
    logic [7:0] address;
    logic write_en;
    logic done;

    axi_master dut (
        .clk(clk),
        .reset(reset),
        .data_in(data_in),
        .address(address),
        .write_en(write_en),
        .done(done)
    );

    // Clock Generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Stimulus
    initial begin

        // Reset
        reset = 1;
        write_en = 0;
        data_in = 0;
        address = 0;

        #20;
        reset = 0;

        // Write A5 to address 0
        address = 8'd0;
        data_in = 8'hA5;
        write_en = 1;
        #10;
        write_en = 0;

        // Write 3C to address 1
        #10;
        address = 8'd1;
        data_in = 8'h3C;
        write_en = 1;
        #10;
        write_en = 0;

        // Write 7F to address 2
        #10;
        address = 8'd2;
        data_in = 8'h7F;
        write_en = 1;
        #10;
        write_en = 0;

        #20;
        $finish;

    end

    // Waveform dump
    initial begin
        $dumpfile("axi_master.vcd");
        $dumpvars(0, tb_axi_master);
    end

endmodule