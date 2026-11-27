// Clock-gated registered ALU (Xilinx BUFGCE = glitch-free clock gate)
module alu_top_cg(
  input clk, en,
  input [31:0] a, b,
  input [3:0]  op,
  output reg [31:0] result,
  output reg zero, carry, overflow
);
  wire gclk;
  BUFGCE cg (.I(clk), .CE(en), .O(gclk));
  reg [31:0] ra, rb; reg [3:0] rop;
  wire [31:0] y; wire c, o;
  alu_core u(.a(ra), .b(rb), .op(rop), .y(y), .carry(c), .overflow(o));
  always @(posedge gclk) begin
    ra <= a; rb <= b; rop <= op;
    result <= y; zero <= (y == 32'd0); carry <= c; overflow <= o;
  end
endmodule
