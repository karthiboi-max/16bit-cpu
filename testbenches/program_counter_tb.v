
`timescale 1ns/1ps

module tb_program_counter;

    reg clk;
    reg rst;

    reg pc_enable;
    reg pc_jump;

    reg [7:0] jump_addr;

    wire [7:0] pc_out;

    integer pass_count;
    integer fail_count;

    // DUT instantiation
    program_counter DUT (

        .clk(clk),
        .rst(rst),

        .pc_enable(pc_enable),
        .pc_jump(pc_jump),

        .jump_addr(jump_addr),

        .pc_out(pc_out)

    );

    // Clock generation: 10 ns period
    initial begin

        clk = 0;

        forever #5 clk = ~clk;

    end

    // Test stimulus
    initial begin

        $dumpfile("program_counter.vcd");
        $dumpvars(0, tb_program_counter);

        pass_count = 0;
        fail_count = 0;

        // Initial conditions
        rst = 1;
        pc_enable = 0;
        pc_jump = 0;
        jump_addr = 0;

        // Test 1: Reset
        @(posedge clk);
        #1;

        if (pc_out !== 8'd0) begin
            $display("FAIL: Reset");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Reset");
            pass_count = pass_count + 1;
        end

        rst = 0;

        // Test 2: Increment
        @(negedge clk);
        pc_enable = 1;
        pc_jump = 0;

        @(posedge clk);
        #1;

        if (pc_out !== 8'd1) begin
            $display("FAIL: Increment 1");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Increment 1");
            pass_count = pass_count + 1;
        end

        // Test 3: Increment again
        @(posedge clk);
        #1;

        if (pc_out !== 8'd2) begin
            $display("FAIL: Increment 2");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Increment 2");
            pass_count = pass_count + 1;
        end

        // Test 4: Hold
        @(negedge clk);
        pc_enable = 0;

        @(posedge clk);
        #1;

        if (pc_out !== 8'd2) begin
            $display("FAIL: Hold");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Hold");
            pass_count = pass_count + 1;
        end

        // Test 5: Jump
        @(negedge clk);
        pc_enable = 1;
        pc_jump = 1;
        jump_addr = 8'd50;

        @(posedge clk);
        #1;

        if (pc_out !== 8'd50) begin
            $display("FAIL: Jump");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Jump");
            pass_count = pass_count + 1;
        end

        // Test 6: Increment after jump
        @(negedge clk);
        pc_jump = 0;

        @(posedge clk);
        #1;

        if (pc_out !== 8'd51) begin
            $display("FAIL: Increment after jump");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Increment after jump");
            pass_count = pass_count + 1;
        end

        // Test 7: Jump to maximum address
        @(negedge clk);
        pc_jump = 1;
        jump_addr = 8'hFF;

        @(posedge clk);
        #1;

        if (pc_out !== 8'hFF) begin
            $display("FAIL: Maximum address jump");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Maximum address jump");
            pass_count = pass_count + 1;
        end

        // Test 8: 8-bit overflow
        @(negedge clk);
        pc_jump = 0;

        @(posedge clk);
        #1;

        if (pc_out !== 8'h00) begin
            $display("FAIL: PC overflow");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: PC overflow");
            pass_count = pass_count + 1;
        end

        // Test 9: Reset during operation
        @(negedge clk);
        rst = 1;

        @(posedge clk);
        #1;

        if (pc_out !== 8'h00) begin
            $display("FAIL: Reset priority");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Reset priority");
            pass_count = pass_count + 1;
        end

        // Test 10: Reset with jump enabled
        @(negedge clk);
        pc_enable = 1;
        pc_jump = 1;
        jump_addr = 8'hAA;

        @(posedge clk);
        #1;

        if (pc_out !== 8'h00) begin
            $display("FAIL: Reset priority over jump");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Reset priority over jump");
            pass_count = pass_count + 1;
        end

        // Final report
        $display("--------------------------------");
        $display("16-BIT CPU PROGRAM COUNTER REPORT");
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
            "TIME=%0t CLK=%b RST=%b ENABLE=%b JUMP=%b JADDR=%h PC=%h",
            $time,
            clk,
            rst,
            pc_enable,
            pc_jump,
            jump_addr,
            pc_out
        );

    end

endmodule

