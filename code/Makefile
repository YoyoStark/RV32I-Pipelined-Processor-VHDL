compile:
	vcom pkg\records.vhd
	vcom components\control_unit\control_unit.vhd
	vcom components\control_unit\pc_src_control_unit.vhd
	vcom components\memory\sp.vhd
	vcom stages\Fetch.vhd
	vcom stages\Memory_Stage.vhd
	vcom stages\Writeback.vhd
	vcom stages\Decode.vhd
	vcom stages\Execute.vhd
	vcom Pipeline_Registers\IF_ID.vhd
	vcom Pipeline_Registers\ID_EX.vhd
	vcom Pipeline_Registers\EX_MEM.vhd
	vcom Pipeline_Registers\MEM_WB.vhd

	vcom cpu.vhd


test:
	vsim -do components\control_unit\run_control_unit_tb.do
