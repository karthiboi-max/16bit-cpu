
`timescale 1ns/1ps

module tb_cpu_memory;

reg clk, reset;
reg MEM_WRITE, MEM_READ;

reg [7:0] ADDRESS;
reg [15:0] WRITE_DATA;

wire [15:0] READ_DATA;

integer errors;

cpu_memory DUT (
    .clk(clk),
    .reset(reset),
    .MEM_WRITE(MEM_WRITE),
    .MEM_READ(MEM_READ),
    .ADDRESS(ADDRESS),
    .WRITE_DATA(WRITE_DATA),
    .READ_DATA(READ_DATA)
);

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

task write_mem;
    input [7:0] addr;
    input [15:0] data;
    begin
        @(negedge clk);
        ADDRESS = addr;
        WRITE_DATA = data;
        MEM_WRITE = 1;

        @(negedge clk);
        MEM_WRITE = 0;
    end
endtask

task read_check;
    input [7:0] addr;
    input [15:0] expected;
    begin
        ADDRESS = addr;
        MEM_READ = 1;
        #2;

        if (READ_DATA !== expected) begin
            $display("FAIL ADDR=%h DATA=%h EXPECTED=%h",
                addr,READ_DATA,expected);
            errors = errors + 1;
        end
        else
            $display("PASS ADDR=%h DATA=%h",
                addr,READ_DATA);
    end
endtask

initial begin

    $dumpfile("cpu_memory.vcd");
    $dumpvars(0,tb_cpu_memory);

    errors = 0;
    reset = 1;
    MEM_WRITE = 0;
    MEM_READ = 0;
    ADDRESS = 0;
    WRITE_DATA = 0;

    repeat (3) @(negedge clk);
    reset = 0;

    write_mem(8'd10,16'hABCD);
    write_mem(8'd20,16'h1234);
    write_mem(8'd30,16'hFFFF);

    read_check(8'd10,16'hABCD);
    read_check(8'd20,16'h1234);
    read_check(8'd30,16'hFFFF);

    // Check write disabled
    MEM_READ = 0;
    write_mem(8'd10,16'h1111);

    // Check updated value
    read_check(8'd10,16'h1111);

    MEM_READ = 0;

    if (errors == 0)
        $display("MEMORY TEST PASSED");
    else
        $display("MEMORY TEST FAILED: %0d errors",errors);

    $finish;

end

endmodule
