
`timescale 1ns/1ps

module tb_cpu_verification;

    reg clk;
    reg rst;

    wire [7:0] pc_out;
    wire [15:0] instruction;

    wire halt;
    wire illegal_instr;

    integer cycles;
    integer errors;

    cpu_top DUT (

        .clk(clk),
        .rst(rst),

        .pc_out(pc_out),
        .instruction(instruction),

        .halt(halt),
        .illegal_instr(illegal_instr)

    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Waveform generation
    initial begin

        $dumpfile("cpu_verification.vcd");
        $dumpvars(0, tb_cpu_verification);

    end

    // Verification task
    task check_register;

        input [1:0] reg_address;
        input [7:0] expected_value;

        begin

            if (DUT.RF.regs[reg_address] !== expected_value) begin

                $display(
                    "FAIL: R%0d Expected=%h Actual=%h",
                    reg_address,
                    expected_value,
                    DUT.RF.regs[reg_address]
                );

                errors = errors + 1;

            end

            else begin

                $display(
                    "PASS: R%0d = %h",
                    reg_address,
                    expected_value
                );

            end

        end

    endtask

    initial begin

        rst = 1;
        cycles = 0;
        errors = 0;

        repeat (2) @(posedge clk);

        @(negedge clk);
        rst = 0;

        // Wait for CPU HALT
        while (!halt && cycles < 20) begin

            @(posedge clk);
            #1;

            cycles = cycles + 1;

            $display(
                "CYCLE=%0d PC=%h INST=%h",
                cycles,
                pc_out,
                instruction
            );

        end

        #2;

        if (!halt) begin

            $display("FAIL: CPU did not halt");
            errors = errors + 1;

        end

        else begin

            $display("PASS: CPU HALT detected");

        end

        if (illegal_instr) begin

            $display("FAIL: Illegal instruction detected");
            errors = errors + 1;

        end

        check_register(2'd0, 8'd25);
        check_register(2'd1, 8'd25);
        check_register(2'd2, 8'd10);
        check_register(2'd3, 8'd35);

        $display("--------------------------------");

        if (errors == 0)
            $display("CPU VERIFICATION PASSED");

        else
            $display("CPU VERIFICATION FAILED: %0d errors", errors);

        $display("--------------------------------");

        $finish;

    end

endmodule
