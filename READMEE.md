# Design and Implementation of a Low-Power 32-bit ALU with Clock Gating Technique on FPGA

**Group number:** 26

## Group members
| Name | Roll No. |
|---|---|
| [Jatin Pratap Singh Tomar] | [2313000014] |
| [Ayushi Richhariya] | [2313000007] |
| [Charvi Vijay] | [2315000649] |

**Guide:** [Dr Anuja Bhargava]

## University name
GLA University, Mathura — Department of Electronics & Communication Engineering (B.Tech, 4th Year, Odd Semester 2026-27)

## Project description

### Motivation
The ALU is the core computing block of every processor. In digital circuits the clock keeps switching even when a block is idle, and this unnecessary switching wastes dynamic power (`P = α · C · V² · f`). Low-power design matters for battery-powered and portable devices, so reducing clock activity of idle logic is a standard low-power technique.

### Objective
1. Design a 32-bit ALU in Verilog (ADD, SUB, AND, OR, XOR, NOT, shift left/right, equal, less-than) with carry, overflow and zero flags.
2. Build two versions: a baseline registered ALU and a clock-gated version that uses an enable signal and the Xilinx `BUFGCE` primitive (glitch-free clock gating).
3. Verify functionality by simulation and compare activity, power, area and timing of both versions on an Artix-7 FPGA target.

### Proposed model
Both versions use the same 2-stage pipeline: input registers → combinational ALU core → output registers (103 flip-flops in total).

```
a, b, op ──► [input regs] ──► ALU core ──► [output regs] ──► result, zero, carry, overflow
                  ▲                              ▲
 clk ─────────────┴──────────────────────────────┘                (baseline)
 clk ─► BUFGCE (CE = en) ─► gclk ─► all registers                 (clock-gated)
```

Because the ALU is a 2-stage pipeline, `en` must stay high for **2 extra clock cycles** after the last valid input; otherwise the last result is not flushed to the output register (observed and fixed during verification).

### Tools and target
Vivado 2018.2 (XSim, synthesis, implementation, power analysis), target device `xc7a35tcpg236-1` (Artix-7), clock constraint 100 MHz. Simulation and implementation only — **no physical FPGA board was available in the lab, so the design was not tested on hardware.**

### Verification
- Self-checking testbench `tb/tb_alu_base.v`: all 10 operations × 5 input patterns (normal, zero, `FFFFFFFF`, `7FFFFFFF`, `80000000`) = **50 tests, 0 errors**.
- Latency: result appears 2 clock edges after the inputs.
- Power testbenches (`tb/tb_power_base.v`, `tb/tb_power_cg.v`): 1000 cycles at 100 MHz, same random seed for both designs. Each 100-cycle block = 25 active cycles (new random operands), 2 flush cycles, then idle (operands held, `en = 0` in the gated design).

### Results
Post-implementation, Artix-7, 100 MHz. Power analysis used SAIF switching activity from post-synthesis functional simulation (confidence level: High).

| Parameter | Baseline | Clock-gated |
|---|---|---|
| Slice LUTs | 323 | 323 |
| Flip-flops | 103 | 103 |
| Slices | 127 | 132 |
| Bonded IOB | 104 | 105 (extra `en` pin) |
| Setup slack (WNS) | 2.188 ns | 2.552 ns |
| Hold slack (WHS) | 0.340 ns | 0.234 ns |
| Timing at 100 MHz | Met | Met |
| Clock toggles at flip-flops (SAIF) | 2015 | **550 (−72.7 %)** |
| Output toggles (SAIF) | 3656 | 3656 (functionally equivalent) |
| Total on-chip power (Vivado) | 0.082 W | 0.083 W |
| Dynamic power (Vivado) | 0.012 W | 0.012 W |
| Device static power (Vivado) | 0.070 W | 0.070 W |

**Findings and limitations (stated honestly):**
- Clock gating reduced the clock activity seen by the flip-flops by 72.7 %, with identical functional output.
- Vivado's FPGA power estimate did **not** show a measurable saving (0.082 W vs 0.083 W; difference is within the 3-decimal display resolution). Static power (85 %) and I/O power dominate on this small design, and gating does not change them. Vivado's clock power model may also not fully reflect the gated clock; we have not verified this.
- Savings of 15–30 % reported in literature were therefore **not reproduced** in the Vivado estimate on this FPGA. Clock gating is expected to show larger benefit in ASIC flows with custom clock trees.
- Not validated on a physical FPGA board.

## Repository structure
```
rtl/          alu_core.v, alu_top_base.v, alu_top_cg.v
tb/           tb_alu_base.v (functional), tb_power_base.v, tb_power_cg.v (SAIF stimulus)
constraints/  alu_clk.xdc  (100 MHz clock)
results/      reports/ (utilization, timing), saif/, screenshots/
```

## How to reproduce
1. Create a Vivado 2018.2 project for `xc7a35tcpg236-1`, add `rtl/*.v`, `constraints/alu_clk.xdc` and the testbenches in `tb/`.
2. Functional check: set `tb_alu_base` as simulation top, run behavioral simulation, `run all` → `ALL TESTS PASSED`.
3. Power: set `alu_top_base` (or `alu_top_cg`) as design top, run synthesis, then post-synthesis functional simulation of `tb_power_base` (or `tb_power_cg`) and dump SAIF:
   ```
   restart
   open_saif base.saif
   log_saif [get_objects -r /tb_power_base/dut/*]
   run all
   close_saif
   ```
4. In the implemented design: `read_saif base.saif -strip_path tb_power_base/dut`, then `report_power`.

## References
- Xilinx UG953, 7 Series FPGAs Libraries Guide (BUFGCE).
- Xilinx UG907, Vivado Design Suite User Guide: Power Analysis and Optimization.
