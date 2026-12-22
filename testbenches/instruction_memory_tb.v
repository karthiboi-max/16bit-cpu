
`timescale 1ns/1ps

module tb_instruction_memory;

    reg [7:0] address;

    wire [15:0] instruction;

    integer pass_count;
    integer fail_count;

    // DUT instantiation
    instruction_memory DUT (

        .address(address),
        .instruction(instruction)

    );

    initial begin

        $dumpfile("instruction_memory.vcd");
        $dumpvars(0, tb_instruction_memory);

        pass_count = 0;
        fail_count = 0;

        // Allow ROM initialization
        #5;

        // Test 1: Read instruction at address 0
        address = 8'h00;
        #10;

        if (instruction !== 16'h1419) begin
            $display("FAIL: Address 0, Expected=1419, Got=%h",
                     instruction);
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Address 0 = %h", instruction);
            pass_count = pass_count + 1;
        end

        // Test 2: Read instruction at address 1
        address = 8'h01;
        #10;

        if (instruction !== 16'h180A) begin
            $display("FAIL: Address 1, Expected=180A, Got=%h",
                     instruction);
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Address 1 = %h", instruction);
            pass_count = pass_count + 1;
        end

        // Test 3: Read instruction at address 2
        address = 8'h02;
        #10;

        if (instruction !== 16'h26C0) begin
            $display("FAIL: Address 2, Expected=26C0, Got=%h",
                     instruction);
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Address 2 = %h", instruction);
            pass_count = pass_count + 1;
        end

        // Test 4: Read instruction at address 3
        address = 8'h03;
        #10;

        if (instruction !== 16'h3E00) begin
            $display("FAIL: Address 3, Expected=3E00, Got=%h",
                     instruction);
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Address 3 = %h", instruction);
            pass_count = pass_count + 1;
        end

        // Test 5: Read HALT instruction
        address = 8'h04;
        #10;

        if (instruction !== 16'hF000) begin
            $display("FAIL: Address 4, Expected=F000, Got=%h",
                     instruction);
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Address 4 = %h", instruction);
            pass_count = pass_count + 1;
        end

        // Final report
        $display("--------------------------------");
        $display("16-BIT INSTRUCTION MEMORY REPORT");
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
            "TIME=%0t ADDRESS=%h INSTRUCTION=%h",
            $time,
            address,
            instruction
        );

    end

endmodule

