compile:
	vcom pkg\records.vhd
	vcom components\control_unit\control_unit.vhd
	vcom components\control_unit\pc_src_control_unit.vhd
	vcom stages\Fetch.vhd
	vcom stages\Memory_Stage.vhd


test:
	vsim -do components\control_unit\run_control_unit_tb.do
