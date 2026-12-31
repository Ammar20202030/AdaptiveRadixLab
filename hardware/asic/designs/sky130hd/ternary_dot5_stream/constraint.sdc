# Starter 100 MHz core-clock constraint for the Sky130HD exploratory run.
create_clock -name core_clk -period 10.000 [get_ports clk]
