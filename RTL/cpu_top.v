
module cpu_top (

    input wire clk,
    input wire rst,

    output wire [7:0] pc_out,
    output wire [15:0] instruction,

    output wire halt,
    output wire illegal_instr

);

    // ==================================
    // INTERNAL SIGNALS
    // ==================================

    wire [3:0] opcode;

    wire [1:0] rd;
    wire [1:0] rs1;
    wire [1:0] rs2;

    wire [9:0] immediate;
    wire [7:0] address;

    wire opcode_valid;

    wire [2:0] alu_control;

    wire reg_write;
    wire mem_read;
    wire mem_write;

    wire pc_enable;
    wire pc_jump;

    wire alu_src_imm;
    wire mem_to_reg;

    wire [7:0] reg_data1;
    wire [7:0] reg_data2;

    wire [7:0] alu_b;
    wire [7:0] alu_result;
    wire alu_zero;

    wire zero_for_control;

    wire [7:0] ram_read_data;

    wire [7:0] writeback_data;

    wire [1:0] rf_read_addr1;

    // ==================================
    // PROGRAM COUNTER
    // ==================================

    program_counter PC (

        .clk(clk),
        .rst(rst),

        .pc_enable(pc_enable),
        .pc_jump(pc_jump),

        .jump_addr(address),

        .pc_out(pc_out)

    );

    // ==================================
    // INSTRUCTION MEMORY
    // ==================================

    instruction_memory IMEM (

        .address(pc_out),

        .instruction(instruction)

    );

    // ==================================
    // INSTRUCTION DECODER
    // ==================================

    instruction_decoder DECODER (

        .instruction(instruction),

        .opcode(opcode),

        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),

        .immediate(immediate),
        .address(address),

        .opcode_valid(opcode_valid)

    );

    // ==================================
    // REGISTER FILE READ ADDRESS
    // ==================================

    // JZ tests R0.
    // STORE uses RD as its source register.

    assign rf_read_addr1 =
        (opcode == 4'b1010) ? 2'b00 :
        (opcode == 4'b1000) ? rd :
                              rs1;

    // ==================================
    // REGISTER FILE
    // ==================================

    register_file RF (

        .clk(clk),
        .rst(rst),

        .read_addr1(rf_read_addr1),
        .read_addr2(rs2),

        .write_addr(rd),
        .write_data(writeback_data),

        .reg_write(reg_write),

        .read_data1(reg_data1),
        .read_data2(reg_data2)

    );

    // ==================================
    // ALU INPUT MULTIPLEXER
    // ==================================

    assign alu_b =
        alu_src_imm ? immediate[7:0] : reg_data2;

    // ==================================
    // ALU
    // ==================================

    alu ALU (

        .a(reg_data1),
        .b(alu_b),

        .alu_control(alu_control),

        .result(alu_result),
        .zero_flag(alu_zero)

    );

    // JZ checks whether R0 is zero.
    assign zero_for_control =
        (opcode == 4'b1010) ?
        (reg_data1 == 8'b00000000) :
        alu_zero;

    // ==================================
    // CONTROL UNIT
    // ==================================

    control_unit CU (

        .opcode(opcode),
        .zero_flag(zero_for_control),
        .rst(rst),

        .alu_control(alu_control),

        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),

        .pc_enable(pc_enable),
        .pc_jump(pc_jump),

        .alu_src_imm(alu_src_imm),
        .mem_to_reg(mem_to_reg),

        .halt(halt),
        .illegal_instr(illegal_instr)

    );

    // ==================================
    // DATA MEMORY
    // ==================================

    data_memory DMEM (

        .clk(clk),
        .rst(rst),

        .address(address),

        .write_data(reg_data1),

        .mem_write(mem_write),

        .read_data(ram_read_data)

    );

    // ==================================
    // WRITEBACK MULTIPLEXER
    // ==================================

    assign writeback_data =
        mem_to_reg ? ram_read_data : alu_result;

endmodule
