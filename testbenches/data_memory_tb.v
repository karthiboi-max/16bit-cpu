
`timescale 1ns/1ps

module tb_data_memory;

    reg clk;
    reg rst;

    reg [7:0] address;
    reg [15:0] write_data;

    reg mem_write;

    wire [15:0] read_data;

    integer pass_count;
    integer fail_count;

    // DUT instantiation
    data_memory DUT (

        .clk(clk),
        .rst(rst),

        .address(address),
        .write_data(write_data),

        .mem_write(mem_write),

        .read_data(read_data)

    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        $dumpfile("data_memory.vcd");
        $dumpvars(0, tb_data_memory);

        pass_count = 0;
        fail_count = 0;

        rst = 1;
        address = 0;
        write_data = 0;
        mem_write = 0;

        // Reset RAM
        @(posedge clk);
        #1;
        rst = 0;

        // Write 0xA5A5 to address 10
        @(negedge clk);
        address = 8'd10;
        write_data = 16'hA5A5;
        mem_write = 1;

        @(posedge clk);
        #1;

        // Write 0x5A5A to address 20
        @(negedge clk);
        address = 8'd20;
        write_data = 16'h5A5A;

        @(posedge clk);
        #1;

        // Disable writes
        @(negedge clk);
        mem_write = 0;

        // Read address 10
        address = 8'd10;
        #2;

        if (read_data !== 16'hA5A5) begin
            $display("FAIL: Read address 10");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: RAM[10] = %h", read_data);
            pass_count = pass_count + 1;
        end

        // Read address 20
        address = 8'd20;
        #2;

        if (read_data !== 16'h5A5A) begin
            $display("FAIL: Read address 20");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: RAM[20] = %h", read_data);
            pass_count = pass_count + 1;
        end

        // Test write disable
        @(negedge clk);
        address = 8'd10;
        write_data = 16'hFFFF;
        mem_write = 0;

        @(posedge clk);
        #1;

        if (read_data !== 16'hA5A5) begin
            $display("FAIL: Write enable test");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Write enable test");
            pass_count = pass_count + 1;
        end

        // Overwrite address 10
        @(negedge clk);
        address = 8'd10;
        write_data = 16'h3333;
        mem_write = 1;

        @(posedge clk);
        #1;

        if (read_data !== 16'h3333) begin
            $display("FAIL: Overwrite test");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Overwrite test");
            pass_count = pass_count + 1;
        end

        // Reset RAM
        @(negedge clk);
        rst = 1;
        mem_write = 0;

        @(posedge clk);
        #1;

        rst = 0;

        address = 8'd10;
        #2;

        if (read_data !== 16'h0000) begin
            $display("FAIL: RAM reset test");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: RAM reset test");
            pass_count = pass_count + 1;
        end

        // Final report
        $display("--------------------------------");
        $display("16-BIT DATA MEMORY TEST REPORT");
        $display("--------------------------------");

        $display("Total Tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);

        if (fail_count == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: SOME TESTS FAILED");

        $display("--------------------------------");

        $finish;

    end

    // Signal monitoring
    initial begin

        $monitor(
            "TIME=%0t CLK=%b RST=%b ADDR=%h WD=%h WE=%b RD=%h",
            $time,
            clk,
            rst,
            address,
            write_data,
            mem_write,
            read_data
        );

    end

endmodule

