
module register_file (

    input wire clk,
    input wire rst,

    // Read address ports
    input wire [1:0] read_addr1,
    input wire [1:0] read_addr2,

    // Write address and data
    input wire [1:0] write_addr,
    input wire [15:0] write_data,

    // Write enable
    input wire reg_write,

    // Read data outputs
    output wire [15:0] read_data1,
    output wire [15:0] read_data2

);

    // Four 16-bit registers
    reg [15:0] registers [0:3];

    integer i;

    // Sequential write and reset logic
    always @(posedge clk) begin

        if (rst) begin

            for (i = 0; i < 4; i = i + 1) begin
                registers[i] <= 16'b0000000000000000;
            end

        end

        else if (reg_write) begin

            registers[write_addr] <= write_data;

        end

    end

    // Combinational read port 1
    assign read_data1 = registers[read_addr1];

    // Combinational read port 2
    assign read_data2 = registers[read_addr2];

endmodule

