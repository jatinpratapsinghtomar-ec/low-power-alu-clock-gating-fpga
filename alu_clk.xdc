# 100 MHz clock constraint (needed so Vivado power/timing reports are meaningful)
create_clock -period 10.000 -name clk [get_ports clk]
