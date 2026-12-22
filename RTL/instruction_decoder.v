
module instruction_decoder (

    input wire [15:0] instruction,

    output wire [3:0] opcode,

    output wire [1:0] rd,
    output wire [1:0] rs1,
    output wire [1:0] rs2,

    output wire [9:0] immediate,
    output wire [7:0] address,

    output reg opcode_valid

);

    // Common instruction fields
    assign opcode = instruction[15:12];

    assign rd  = instruction[11:10];
    assign rs1 = instruction[9:8];
    assign rs2 = instruction[7:6];

    // Instruction-specific fields
    assign immediate = instruction[9:0];

    assign address = instruction[7:0];

    // Supported opcode detection
    always @(*) begin

        opcode_valid = 1'b0;

        case (opcode)

            4'b0000: opcode_valid = 1'b1; // NOP
            4'b0001: opcode_valid = 1'b1; // MOVI
            4'b0010: opcode_valid = 1'b1; // ADD
            4'b0011: opcode_valid = 1'b1; // SUB
            4'b0100: opcode_valid = 1'b1; // AND
            4'b0101: opcode_valid = 1'b1; // OR
            4'b0110: opcode_valid = 1'b1; // XOR
            4'b0111: opcode_valid = 1'b1; // LOAD
            4'b1000: opcode_valid = 1'b1; // STORE
            4'b1001: opcode_valid = 1'b1; // JMP
            4'b1010: opcode_valid = 1'b1; // JZ
            4'b1111: opcode_valid = 1'b1; // HALT

            default: opcode_valid = 1'b0;

        endcase

    end

endmodule

