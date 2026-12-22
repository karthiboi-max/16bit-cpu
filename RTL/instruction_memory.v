
module instruction_memory (

    input wire [7:0] address,

    output wire [15:0] instruction

);

    // 256 locations, each 16 bits
    reg [15:0] rom [0:255];

    // Initialize instruction memory
    initial begin

        $readmemh("TB/program.hex", rom);

    end

    // Asynchronous instruction read
    assign instruction = rom[address];

endmodule

