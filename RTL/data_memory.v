
module data_memory (

    input wire clk,
    input wire rst,

    input wire [7:0] address,

    input wire [15:0] write_data,

    input wire mem_write,

    output wire [15:0] read_data

);

    // 256 locations, each 16 bits
    reg [15:0] ram [0:255];

    integer i;

    // Synchronous write and reset
    always @(posedge clk) begin

        if (rst) begin

            for (i = 0; i < 256; i = i + 1) begin
                ram[i] <= 16'b0000000000000000;
            end

        end

        else if (mem_write) begin

            ram[address] <= write_data;

        end

    end

    // Asynchronous read
    assign read_data = ram[address];

endmodule

