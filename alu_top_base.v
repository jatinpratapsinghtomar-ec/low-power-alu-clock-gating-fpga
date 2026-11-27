// Baseline registered ALU (NO clock gating)
module alu_top_base(
  input clk,
  input [31:0] a, b,
  input [3:0]  op,
  output reg [31:0] result,
  output reg zero, carry, overflow
);
  reg [31:0] ra, rb; reg [3:0] rop;
  wire [31:0] y; wire c, o;
  alu_core u(.a(ra), .b(rb), .op(rop), .y(y), .carry(c), .overflow(o));
  always @(posedge clk) begin
    ra <= a; rb <= b; rop <= op;
    result <= y; zero <= (y == 32'd0); carry <= c; overflow <= o;
  end
endmodule
