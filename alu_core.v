// 32-bit combinational ALU core
// op: 0 ADD, 1 SUB, 2 AND, 3 OR, 4 XOR, 5 NOT(a), 6 SHL, 7 SHR, 8 EQ, 9 LT
module alu_core(
  input  [31:0] a, b,
  input  [3:0]  op,
  output reg [31:0] y,
  output reg carry, overflow
);
  wire [32:0] add = {1'b0,a} + {1'b0,b};
  wire [32:0] sub = {1'b0,a} - {1'b0,b};
  always @(*) begin
    carry = 1'b0; overflow = 1'b0;
    case (op)
      4'd0: begin y = add[31:0]; carry = add[32];
                  overflow = (a[31]==b[31]) && (y[31]!=a[31]); end
      4'd1: begin y = sub[31:0]; carry = sub[32];
                  overflow = (a[31]!=b[31]) && (y[31]!=a[31]); end
      4'd2: y = a & b;
      4'd3: y = a | b;
      4'd4: y = a ^ b;
      4'd5: y = ~a;
      4'd6: y = a << b[4:0];
      4'd7: y = a >> b[4:0];
      4'd8: y = {31'd0, (a == b)};
      4'd9: y = {31'd0, (a < b)};
      default: y = 32'd0;
    endcase
  end
endmodule
