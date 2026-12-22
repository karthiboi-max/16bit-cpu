
`timescale 1ns/1ps

module tb_instruction_decoder;

    reg [15:0] instruction;

    wire [3:0] opcode;

    wire [1:0] rd;
    wire [1:0] rs1;
    wire [1:0] rs2;

    wire [9:0] immediate;
    wire [7:0] address;

    wire opcode_valid;

    integer pass_count;
    integer fail_count;

    // DUT instantiation
    instruction_decoder DUT (

        .instruction(instruction),

        .opcode(opcode),

        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),

        .immediate(immediate),
        .address(address),

        .opcode_valid(opcode_valid)

    );

    initial begin

        $dumpfile("instruction_decoder.vcd");
        $dumpvars(0, tb_instruction_decoder);

        pass_count = 0;
        fail_count = 0;

        instruction = 16'h0000;
        #10;

        // Test 1: NOP
        if (opcode !== 4'h0 || !opcode_valid) begin
            $display("FAIL: NOP");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: NOP");
            pass_count = pass_count + 1;
        end

        // Test 2: MOVI R1, 25
        instruction = 16'h1419;
        #10;

        if (opcode !== 4'h1 ||
            rd !== 2'b01 ||
            immediate !== 10'd25 ||
            !opcode_valid) begin
            $display("FAIL: MOVI");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: MOVI R1,25");
            pass_count = pass_count + 1;
        end

        // Test 3: ADD R1,R2,R3
        instruction = 16'h2AC0;
        #10;

        if (opcode !== 4'h2 ||
            rd !== 2'b01 ||
            rs1 !== 2'b10 ||
            rs2 !== 2'b11 ||
            !opcode_valid) begin
            $display("FAIL: ADD");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: ADD R1,R2,R3");
            pass_count = pass_count + 1;
        end

        // Test 4: SUB
        instruction = 16'h3AC0;
        #10;

        if (opcode !== 4'h3 || !opcode_valid) begin
            $display("FAIL: SUB");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: SUB");
            pass_count = pass_count + 1;
        end

        // Test 5: LOAD address 0x45
        instruction = 16'h7045;
        #10;

        if (opcode !== 4'h7 ||
            address !== 8'h45 ||
            !opcode_valid) begin
            $display("FAIL: LOAD");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: LOAD");
            pass_count = pass_count + 1;
        end

        // Test 6: STORE address 0x60
        instruction = 16'h8060;
        #10;

        if (opcode !== 4'h8 ||
            address !== 8'h60 ||
            !opcode_valid) begin
            $display("FAIL: STORE");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: STORE");
            pass_count = pass_count + 1;
        end

        // Test 7: JMP address 50
        instruction = 16'h9032;
        #10;

        if (opcode !== 4'h9 ||
            address !== 8'h32 ||
            !opcode_valid) begin
            $display("FAIL: JMP");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: JMP");
            pass_count = pass_count + 1;
        end

        // Test 8: JZ address 70
        instruction = 16'hA046;
        #10;

        if (opcode !== 4'hA ||
            address !== 8'h46 ||
            !opcode_valid) begin
            $display("FAIL: JZ");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: JZ");
            pass_count = pass_count + 1;
        end

        // Test 9: HALT
        instruction = 16'hF000;
        #10;

        if (opcode !== 4'hF || !opcode_valid) begin
            $display("FAIL: HALT");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: HALT");
            pass_count = pass_count + 1;
        end

        // Test 10: Invalid opcode
        instruction = 16'hB000;
        #10;

        if (opcode_valid !== 1'b0) begin
            $display("FAIL: Invalid opcode");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Invalid opcode");
            pass_count = pass_count + 1;
        end

        // Final test report
        $display("--------------------------------");
        $display("INSTRUCTION DECODER TEST REPORT");
        $display("--------------------------------");

        $display("Total Tests : 10");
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
            "TIME=%0t INSTR=%h OPCODE=%h RD=%b RS1=%b RS2=%b IMM=%h ADDR=%h VALID=%b",
            $time,
            instruction,
            opcode,
            rd,
            rs1,
            rs2,
            immediate,
            address,
            opcode_valid
        );

    end

endmodule

