
`timescale 1ns/1ps

module tb_register_file;

    reg clk;
    reg rst;

    reg [1:0] read_addr1;
    reg [1:0] read_addr2;

    reg [1:0] write_addr;
    reg [15:0] write_data;

    reg reg_write;

    wire [15:0] read_data1;
    wire [15:0] read_data2;

    // DUT instantiation
    register_file DUT (

        .clk(clk),
        .rst(rst),

        .read_addr1(read_addr1),
        .read_addr2(read_addr2),

        .write_addr(write_addr),
        .write_data(write_data),

        .reg_write(reg_write),

        .read_data1(read_data1),
        .read_data2(read_data2)

    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Main stimulus
    initial begin

        $dumpfile("register_file.vcd");
        $dumpvars(0, tb_register_file);

        // Initial values
        rst = 1;
        reg_write = 0;

        read_addr1 = 0;
        read_addr2 = 0;

        write_addr = 0;
        write_data = 0;

        // Reset
        @(posedge clk);
        #1;
        rst = 0;

        // Write R0 = 16'h1010
        @(negedge clk);
        write_addr = 2'b00;
        write_data = 16'h1010;
        reg_write = 1;

        // Write R1 = 16'h2020
        @(negedge clk);
        write_addr = 2'b01;
        write_data = 16'h2020;

        // Write R2 = 16'h3030
        @(negedge clk);
        write_addr = 2'b10;
        write_data = 16'h3030;

        // Write R3 = 16'h4040
        @(negedge clk);
        write_addr = 2'b11;
        write_data = 16'h4040;

        // Disable write
        @(negedge clk);
        reg_write = 0;

        // Read R0 and R1 simultaneously
        read_addr1 = 2'b00;
        read_addr2 = 2'b01;
        #2;

        if (read_data1 !== 16'h1010 ||
            read_data2 !== 16'h2020)
            $display("ERROR: R0/R1 read failed");
        else
            $display("PASS: R0=%h R1=%h",
                     read_data1, read_data2);

        // Read R2 and R3 simultaneously
        read_addr1 = 2'b10;
        read_addr2 = 2'b11;
        #2;

        if (read_data1 !== 16'h3030 ||
            read_data2 !== 16'h4040)
            $display("ERROR: R2/R3 read failed");
        else
            $display("PASS: R2=%h R3=%h",
                     read_data1, read_data2);

        // Check write disable
        @(negedge clk);
        write_addr = 2'b00;
        write_data = 16'hFFFF;
        reg_write = 0;

        @(posedge clk);
        #1;

        read_addr1 = 2'b00;
        #2;

        if (read_data1 !== 16'h1010)
            $display("ERROR: Write enable test failed");
        else
            $display("PASS: Write enable test passed");

        $display("16-BIT REGISTER FILE TEST COMPLETED");

        $finish;

    end

    // Monitor signals
    initial begin

        $monitor(
            "TIME=%0t CLK=%b RST=%b WE=%b WADDR=%b WDATA=%h RD1=%h RD2=%h",
            $time,
            clk,
            rst,
            reg_write,
            write_addr,
            write_data,
            read_data1,
            read_data2
        );

    end

endmodule

