
module alu (
    input  wire [15:0] operand_a,
    input  wire [15:0] operand_b,
    input  wire [2:0]  alu_control,

    output reg  [15:0] alu_result,
    output reg         zero_flag,
    output reg         carry_flag
);

    reg [16:0] temp_result;

    always @(*) begin

        // Default values
        alu_result = 16'b0000000000000000;
        carry_flag = 1'b0;
        temp_result = 17'b0;

        case (alu_control)

            // ADD
            3'b000: begin
                temp_result = {1'b0, operand_a}
                            + {1'b0, operand_b};

                alu_result = temp_result[15:0];
                carry_flag = temp_result[16];
            end

            // SUB
            3'b001: begin
                alu_result = operand_a - operand_b;
                carry_flag = (operand_a >= operand_b);
            end

            // AND
            3'b010: begin
                alu_result = operand_a & operand_b;
            end

            // OR
            3'b011: begin
                alu_result = operand_a | operand_b;
            end

            // XOR
            3'b100: begin
                alu_result = operand_a ^ operand_b;
            end

            // PASS A
            3'b101: begin
                alu_result = operand_a;
            end

            // NOT A
            3'b110: begin
                alu_result = ~operand_a;
            end

            // PASS B
            3'b111: begin
                alu_result = operand_b;
            end

            default: begin
                alu_result = 16'b0;
            end

        endcase

        // Zero flag
        zero_flag = (alu_result == 16'b0);

    end

endmodule

