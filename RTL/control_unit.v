
module control_unit (

    input wire [3:0] opcode,
    input wire zero_flag,
    input wire rst,

    output reg [2:0] alu_control,

    output reg reg_write,
    output reg mem_read,
    output reg mem_write,

    output reg pc_enable,
    output reg pc_jump,

    output reg alu_src_imm,
    output reg mem_to_reg,

    output reg halt,
    output reg illegal_instr

);

    always @(*) begin

        // Default control signals
        alu_control   = 3'b000;

        reg_write     = 1'b0;
        mem_read      = 1'b0;
        mem_write     = 1'b0;

        pc_enable     = 1'b0;
        pc_jump       = 1'b0;

        alu_src_imm   = 1'b0;
        mem_to_reg    = 1'b0;

        halt          = 1'b0;
        illegal_instr = 1'b0;

        if (!rst) begin

            case (opcode)

                // NOP
                4'b0000: begin
                    pc_enable = 1'b1;
                end

                // MOVI
                4'b0001: begin
                    alu_control = 3'b111;
                    alu_src_imm = 1'b1;
                    reg_write = 1'b1;
                    pc_enable = 1'b1;
                end

                // ADD
                4'b0010: begin
                    alu_control = 3'b000;
                    reg_write = 1'b1;
                    pc_enable = 1'b1;
                end

                // SUB
                4'b0011: begin
                    alu_control = 3'b001;
                    reg_write = 1'b1;
                    pc_enable = 1'b1;
                end

                // AND
                4'b0100: begin
                    alu_control = 3'b010;
                    reg_write = 1'b1;
                    pc_enable = 1'b1;
                end

                // OR
                4'b0101: begin
                    alu_control = 3'b011;
                    reg_write = 1'b1;
                    pc_enable = 1'b1;
                end

                // XOR
                4'b0110: begin
                    alu_control = 3'b100;
                    reg_write = 1'b1;
                    pc_enable = 1'b1;
                end

                // LOAD
                4'b0111: begin
                    alu_control = 3'b000;
                    alu_src_imm = 1'b1;
                    reg_write = 1'b1;
                    mem_read = 1'b1;
                    mem_to_reg = 1'b1;
                    pc_enable = 1'b1;
                end

                // STORE
                4'b1000: begin
                    alu_control = 3'b000;
                    alu_src_imm = 1'b1;
                    mem_write = 1'b1;
                    pc_enable = 1'b1;
                end

                // JMP
                4'b1001: begin
                    pc_enable = 1'b1;
                    pc_jump = 1'b1;
                end

                // JZ
                4'b1010: begin
                    pc_enable = 1'b1;
                    pc_jump = zero_flag;
                end

                // HALT
                4'b1111: begin
                    halt = 1'b1;
                    pc_enable = 1'b0;
                end

                // Illegal instruction
                default: begin
                    illegal_instr = 1'b1;
                    pc_enable = 1'b0;
                end

            endcase

        end

    end

endmodule

