
# ==========================================
# 16-BIT CPU - COMMON SDC
# Design Compiler & Fusion Compiler
# Clock Frequency: 100 MHz
# Clock Period: 10 ns
# ==========================================

# Clock definition
create_clock -name CLK \
    -period 10.000 \
    [get_ports clk]

# Clock uncertainty
set_clock_uncertainty 0.200 [get_clocks CLK]

# Clock transition
set_clock_transition 0.100 [get_clocks CLK]

# Input delay
set_input_delay -max 1.000 \
    -clock CLK [get_ports reset]

# Output delay
set_output_delay -max 1.000 \
    -clock CLK [get_ports {PC[*]}]

set_output_delay -max 1.000 \
    -clock CLK [get_ports HALTED]

# Output load
set_load 0.050 [get_ports {PC[*]}]
set_load 0.050 [get_ports HALTED]

# Asynchronous reset
set_false_path -from [get_ports reset]

# Design limits
set_max_transition 0.500 [current_design]
set_max_fanout 16 [current_design]

# ==========================================
# END OF SDC
# ==========================================
