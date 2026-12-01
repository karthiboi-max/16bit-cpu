`timescale 1ns/1ps

module tb_control_unit;

reg [3:0] OPCODE;

wire REG_WRITE;
wire MEM_READ;
wire MEM_WRITE;
wire [3:0] ALU_CTRL;
wire HALT;

integer i;
integer errors;

control_unit DUT (
    .OPCODE(OPCODE),
    .REG_WRITE(REG_WRITE),
    .MEM_READ(MEM_READ),
    .MEM_WRITE(MEM_WRITE),
    .ALU_CTRL(ALU_CTRL),
    .HALT(HALT)
);

initial begin

$dumpfile("control_unit.vcd");
    $dumpvars(0,tb_control_unit);

    errors = 0;

    for (i = 0; i < 16; i = i + 1) begin

OPCODE = i;
        #10;

$display(
            "OPCODE=%h REG_WRITE=%b MEM_READ=%b MEM_WRITE=%b ALU_CTRL=%h HALT=%b",
            OPCODE,REG_WRITE,MEM_READ,MEM_WRITE,ALU_CTRL,HALT
        );

case (i)
            1,2,3,4,5,6,7,8,9,10:
                if (REG_WRITE !== 1'b1)
                    errors = errors + 1;

11:
                if (MEM_READ !== 1'b1)
                    errors = errors + 1;

12:
                if (MEM_WRITE !== 1'b1)
                    errors = errors + 1;

15:
                if (HALT !== 1'b1)
                    errors = errors + 1;

default: begin
                if (REG_WRITE || MEM_READ ||
                    MEM_WRITE || HALT)
                    errors = errors + 1;
            end
        endcase

    end

if (errors == 0)
        $display("CONTROL UNIT TEST PASSED");
    else
        $display("CONTROL UNIT TEST FAILED: %0d errors",errors);

    $finish;

end

endmodule
