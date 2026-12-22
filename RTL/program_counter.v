
module program_counter (

    input wire clk,
    input wire rst,

    input wire pc_enable,
    input wire pc_jump,

    input wire [7:0] jump_addr,

    output reg [7:0] pc_out

);

    always @(posedge clk) begin

        // Synchronous reset
        if (rst) begin

            pc_out <= 8'b00000000;

        end

        // PC update enabled
        else if (pc_enable) begin

            // Jump operation
            if (pc_jump) begin

                pc_out <= jump_addr;

            end

            // Normal increment
            else begin

                pc_out <= pc_out + 8'd1;

            end

        end

        // Otherwise PC holds its value

    end

endmodule

