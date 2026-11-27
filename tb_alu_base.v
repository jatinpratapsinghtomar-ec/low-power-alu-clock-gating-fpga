`timescale 1ns/1ps
// Self-checking testbench for alu_top_base
// Latency: input regs (edge 1) -> output regs (edge 2)
module tb_alu_base;
  reg clk = 0;
  reg [31:0] a, b; reg [3:0] op;
  wire [31:0] result; wire zero, carry, overflow;
  integer errors = 0, tests = 0;

  alu_top_base dut(.clk(clk), .a(a), .b(b), .op(op),
                   .result(result), .zero(zero), .carry(carry), .overflow(overflow));
  always #5 clk = ~clk;   // 100 MHz

  task check(input [3:0] t_op, input [31:0] t_a, t_b);
    reg [31:0] exp; reg [32:0] s;
    begin
      @(negedge clk);              // drive inputs away from the clock edge (no race)
      a = t_a; b = t_b; op = t_op;
      repeat (2) @(posedge clk);
      #1;
      case (t_op)
        0: begin s = {1'b0,t_a}+{1'b0,t_b}; exp = s[31:0]; end
        1: begin s = {1'b0,t_a}-{1'b0,t_b}; exp = s[31:0]; end
        2: exp = t_a & t_b;
        3: exp = t_a | t_b;
        4: exp = t_a ^ t_b;
        5: exp = ~t_a;
        6: exp = t_a << t_b[4:0];
        7: exp = t_a >> t_b[4:0];
        8: exp = (t_a == t_b);
        9: exp = (t_a <  t_b);
        default: exp = 0;
      endcase
      tests = tests + 1;
      if (result !== exp || zero !== (exp == 0)) begin
        errors = errors + 1;
        $display("FAIL op=%0d a=%h b=%h got=%h exp=%h", t_op, t_a, t_b, result, exp);
      end else
        $display("PASS op=%0d a=%h b=%h result=%h zero=%b carry=%b ovf=%b",
                 t_op, t_a, t_b, result, zero, carry, overflow);
    end
  endtask

  integer i;
  initial begin
    $dumpfile("tb_alu_base.vcd"); $dumpvars(0, tb_alu_base);
    a = 0; b = 0; op = 0;
    repeat (3) @(posedge clk);
    for (i = 0; i < 10; i = i + 1) begin
      check(i, 32'd10,        32'd3);            // normal
      check(i, 32'd0,         32'd0);            // zero
      check(i, 32'hFFFFFFFF,  32'd1);            // max / carry
      check(i, 32'h7FFFFFFF,  32'd1);            // signed overflow
      check(i, 32'h80000000,  32'd4);            // MSB set
    end
    $display("=== %0d tests, %0d errors ===", tests, errors);
    if (errors == 0) $display("ALL TESTS PASSED");
    $finish;
  end
endmodule
