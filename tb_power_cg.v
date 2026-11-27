`timescale 1ns/1ps
// Power-analysis testbench for alu_top_cg
// 1000 cycles @100MHz. Active 25% of the time (new random operands every cycle),
// 2 flush cycles (en=1, operands held), then idle (en = 0, clock gated).
// Same random seed in base and cg testbenches => identical stimulus for a fair comparison.
module tb_power_cg;
  reg clk = 0;
  reg en = 0;
  reg [31:0] a = 0, b = 0;
  reg [3:0]  op = 0;
  wire [31:0] result; wire zero, carry, overflow;
  integer cycle, seed;

  alu_top_cg dut(.clk(clk), .en(en), .a(a), .b(b), .op(op),
         .result(result), .zero(zero), .carry(carry), .overflow(overflow));

  always #5 clk = ~clk;   // 100 MHz

  initial begin
    seed = 32'd12345;
    repeat (4) @(negedge clk);
    for (cycle = 0; cycle < 1000; cycle = cycle + 1) begin
      @(negedge clk);                       // drive inputs away from the clock edge
      if ((cycle % 100) < 25) begin         // ACTIVE phase
        en = 1;
        a  = $random(seed);
        b  = $random(seed);
        op = {$random(seed)} % 10;
      end else if ((cycle % 100) < 27) begin // FLUSH phase: keep enable high 2 extra
        en = 1;                              // cycles so the 2-stage pipeline finishes
      end else begin                        // IDLE phase
        en = 0;
      end
    end
    repeat (4) @(negedge clk);
    $display("Power testbench finished");
    $finish;
  end
endmodule
