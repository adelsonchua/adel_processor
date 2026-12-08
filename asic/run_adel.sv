`timescale 1ns/1ps

module run_adel;
    reg clk = 0;
    reg nrst = 1;
    reg [15:0] rom [0:255];
    wire [7:0] pc;
    adel dut(.clk(clk), .nrst(nrst), .inst(rom[pc]), .pc(pc));

    string program_path;
    integer cycles, words, fd;

    initial begin
        if (!$value$plusargs("program=%s", program_path))
            $fatal(1, "Provide +program=<hex file>");
        if (!$value$plusargs("cycles=%d", cycles) || cycles < 1)
            $fatal(1, "Provide +cycles=<positive integer>");
        if (!$value$plusargs("words=%d", words) || words < 1 || words > 256)
            $fatal(1, "Provide +words=<1 to 256>");

        fd = $fopen(program_path, "r");
        if (!fd) $fatal(1, "Cannot open %s", program_path);
        $fclose(fd);
        $readmemh(program_path, rom, 0, words - 1);

        #1 nrst = 0;
        #1 nrst = 1;
        for (integer n = 0; n < cycles; n = n + 1) begin
            #1;
            if ((^pc === 1'bx) || int'(pc) >= words || (^rom[pc] === 1'bx))
                $fatal(1, "Unprogrammed instruction at PC=%h", pc);
            $display("%0d PC=%h instruction=%h", n, pc, rom[pc]);
            clk = 1;
            #1 clk = 0;
        end
        $display("PC=%h R0=%h R1=%h R2=%h R3=%h", pc,
                 dut.rf[0], dut.rf[1], dut.rf[2], dut.rf[3]);
        $finish;
    end
endmodule
