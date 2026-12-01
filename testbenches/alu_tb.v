
`timescale 1ns/1ps

module tb_alu;

reg [15:0] A, B;
reg [3:0] ALU_CTRL;

wire [15:0] ALU_OUT;
wire ZERO, CARRY;

integer errors;

alu DUT (
    .A(A),
    .B(B),
    .ALU_CTRL(ALU_CTRL),
    .ALU_OUT(ALU_OUT),
    .ZERO(ZERO),
    .CARRY(CARRY)
);

task check;
    input [15:0] expected;
    begin
        #5;
        if (ALU_OUT !== expected) begin
            $display("FAIL CTRL=%h A=%h B=%h OUT=%h EXPECTED=%h",
                ALU_CTRL,A,B,ALU_OUT,expected);
            errors = errors + 1;
        end
        else
            $display("PASS CTRL=%h OUT=%h",
                ALU_CTRL,ALU_OUT);
    end
endtask

initial begin

    $dumpfile("alu.vcd");
    $dumpvars(0,tb_alu);

    errors = 0;

    A = 16'd100;
    B = 16'd50;

    ALU_CTRL = 4'h0;
    check(16'd150);

    ALU_CTRL = 4'h1;
    check(16'd50);

    ALU_CTRL = 4'h2;
    check(16'd32);

    ALU_CTRL = 4'h3;
    check(16'd118);

    ALU_CTRL = 4'h4;
    check(16'd86);

    ALU_CTRL = 4'h5;
    check(16'hFF9B);

    ALU_CTRL = 4'h6;
    check(16'd101);

    ALU_CTRL = 4'h7;
    check(16'd99);

    ALU_CTRL = 4'h8;
    check(16'd200);

    ALU_CTRL = 4'h9;
    check(16'd50);

    // Carry test
    A = 16'hFFFF;
    B = 16'h0001;
    ALU_CTRL = 4'h0;
    check(16'h0000);

    if (CARRY !== 1'b1) begin
        $display("FAIL: ADD CARRY");
        errors = errors + 1;
    end

    // Zero flag test
    A = 16'd10;
    B = 16'd10;
    ALU_CTRL = 4'h1;
    check(16'h0000);

    if (ZERO !== 1'b1) begin
        $display("FAIL: ZERO FLAG");
        errors = errors + 1;
    end

    if (errors == 0)
        $display("ALU TEST PASSED");
    else
        $display("ALU TEST FAILED: %0d errors",errors);

    $finish;

end

endmodule
