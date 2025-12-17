vcom -2008 pkg/records.vhd
vcom -2008 components/control_unit/control_unit.vhd
vcom -2008 components/control_unit/control_unit_tb.vhd

vsim -c work.Control_Unit_TB

# Add waveforms (optional - uncomment to use)
# add wave -r /*
# view wave
# wave zoom full

# Run simulation
run -all

# Print statistics
# echo "=========================================="
# echo "Control Unit Testbench simulation complete!"
