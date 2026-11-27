`timescale 1ns/1ps
// Power-analysis testbench for alu_top_base
// 1000 cycles @100MHz. Active 25% of the time (new random operands every cycle),
// idle 75% (operands held constant (clock keeps running)).
// Same random seed in base and cg testbenches => identical stimulus for a fair comparison.
module tb_power_base;
  reg clk = 0;
  reg [31:0] a = 0, b = 0;
  reg [3:0]  op = 0;
  wire [31:0] result; wire zero, carry, overflow;
  integer cycle, seed;

  alu_top_base dut(.clk(clk), .a(a), .b(b), .op(op),
         .result(result), .zero(zero), .carry(carry), .overflow(overflow));

  always #5 clk = ~clk;   // 100 MHz

  initial begin
    seed = 32'd12345;
    repeat (4) @(negedge clk);
    for (cycle = 0; cycle < 1000; cycle = cycle + 1) begin
      @(negedge clk);                       // drive inputs away from the clock edge
      if ((cycle % 100) < 25) begin         // ACTIVE phase
        a  = $random(seed);
        b  = $random(seed);
        op = {$random(seed)} % 10;
      end else begin                        // IDLE phase
      end
    end
    repeat (4) @(negedge clk);
    $display("Power testbench finished");
    $finish;
  end
endmodule
