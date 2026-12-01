
`timescale 1ns/1ps

module tb_cpu_top;

reg clk;
reg reset;

wire [7:0] PC;
wire HALTED;

integer errors;
integer cycles;

cpu_top DUT (
    .clk(clk),
    .reset(reset),
    .PC(PC),
    .HALTED(HALTED)
);

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial begin

$dumpfile("cpu_top.vcd");
    $dumpvars(0,tb_cpu_top);

errors = 0;
    cycles = 0;

// Initialize instruction memory
    DUT.IMEM[0] = 16'h0000;
    DUT.IMEM[1] = 16'hF000;

// Reset
    reset = 1;

    repeat (3) @(negedge clk);

    reset = 0;

// Wait for HALT
    while (!HALTED && cycles<10) begin
        @(negedge clk);
        cycles = cycles + 1;
    end

    #1;

if (HALTED !== 1'b1) begin
        $display("FAIL: HALT");
        errors = errors + 1;
    end
    else
        $display("PASS: HALT");

if (PC !== 8'd1) begin
        $display("FAIL: PC VALUE = %h",PC);
        errors = errors + 1;
    end
    else
        $display("PASS: PC");

if (errors == 0)
        $display("CPU TOP TEST PASSED");
    else
        $display("CPU TOP TEST FAILED: %0d errors",errors);

    $finish;

end

endmodule
