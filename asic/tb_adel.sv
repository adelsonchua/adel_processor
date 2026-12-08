`timescale 1ns/1ps

module tb_adel;
    reg clk = 0;
    reg nrst = 1;
    reg [15:0] inst = 0;
    wire [7:0] pc;
    adel dut(.clk(clk), .nrst(nrst), .inst(inst), .pc(pc));

    reg [7:0] expected_pc = 0;
    reg [7:0] expected_rf [0:3];
    integer steps = 0;

    task automatic check_state;
        if (pc !== expected_pc)
            $fatal(1, "step %0d inst=%h: PC=%h expected=%h",
                   steps, inst, pc, expected_pc);
        for (integer r = 0; r < 4; r = r + 1)
            if (dut.rf[r] !== expected_rf[r])
                $fatal(1, "step %0d inst=%h: R%0d=%h expected=%h",
                       steps, inst, r, dut.rf[r], expected_rf[r]);
    endtask

    task automatic reset_core;
        #1 nrst = 0; // Check asynchronous reset without a rising clock edge.
        expected_pc = 0;
        for (integer r = 0; r < 4; r = r + 1)
            expected_rf[r] = 0;
        #1 check_state();
        nrst = 1;
    endtask

    task automatic step(input [15:0] word);
        reg [7:0] a, b;
        reg [1:0] dest;
        integer signed value;
        bit take;
        inst = word;
        dest = word[11:10];
        a = expected_rf[word[9:8]];
        b = word[12] ? expected_rf[word[1:0]] : word[7:0];
        value = int'($signed(a));
        take = 0;
        if (word[15]) begin
            case (word[14:13])
                0: expected_rf[dest] = a + b;
                1: expected_rf[dest] = a - b;
                2: expected_rf[dest] = a & b;
                3: expected_rf[dest] = a | b;
            endcase
        end else begin
            case (word[14:13])
                0: take = value == 0; // BEQ
                1: take = value != 0; // BNE
                2: take = value < 0;  // BLT
                3: take = value > 0;  // BGT
            endcase
        end
        expected_pc = expected_pc + (take ? word[7:0] : 8'd1);
        steps = steps + 1;
        #1 clk = 1;
        #1 check_state();
        #1 clk = 0;
    endtask

    initial begin
        reset_core();
        step(16'h00ff); // BEQ R0, -1: 0 -> 255.
        step(16'h0002); // BEQ R0, +2: 255 -> 1.
        step(16'h0000); // BEQ R0, 0: stay at 1.

        // Reset each input case so R0 is a known zero for loading R1.
        // Check every signed byte against all four branch opcodes.
        for (integer n = 0; n < 256; n = n + 1) begin
            reset_core();
            step({8'h84, n[7:0]}); // ADD R1, R0, n.
            for (integer op = 0; op < 4; op = op + 1)
                step({1'b0, op[1:0], 1'b0, 2'b00, 2'b01, 8'hfd});

            // Exercise all destinations and both ALU operand forms.
            for (integer op = 0; op < 4; op = op + 1) begin
                step({1'b1, op[1:0], 1'b0, op[1:0], 2'b01, 8'ha5});
                step({1'b1, op[1:0], 1'b1, op[1:0], 2'b10,
                      6'b0, 2'b11});
            end
        end
        reset_core();
        $display("PASS: ADEL state matched the ISA for %0d instructions", steps);
        $finish;
    end
endmodule
