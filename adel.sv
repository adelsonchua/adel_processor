module adel (           // Architecture
    input clk, nrst,    // Design that's
    input [15:0] inst,  // Easy to
    output reg [7:0] pc // Learn
);
reg [7:0] rf [0:3];
wire [1:0] opc, dst, src1;
wire w, rs;
wire [7:0] imm;
wire [7:0] npc = pc + 8'd1;
wire signed [7:0] a = rf[src1];
wire [3:0] br = {a>0, a<0, a!=0, a==0};
wire [7:0] x = rs ? rf[imm[1:0]] : imm;
wire [7:0] y = opc==0 ? a+x : opc==1 ? a-x :
               opc==2 ? a&x : a|x;
assign {w, opc, rs, dst, src1, imm} = inst;

always @(posedge clk or negedge nrst)
    if (!nrst) begin
        pc <= 0;
        for (integer i = 0; i < 4; i = i + 1)
            rf[i] <= 0;
    end
    else begin
        pc <= !w && br[opc] ? pc+imm : npc;
        if (w) rf[dst] <= y;
    end
endmodule
