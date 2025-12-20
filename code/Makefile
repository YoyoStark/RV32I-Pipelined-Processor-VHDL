compile:
	vlib work
	vmap work work
	vcom pkg\records.vhd
	vcom components\alu\OneBitAdder.vhd
	vcom components\alu\NBitAdder.vhd
	vcom components\alu\CarrySelecterAdder_N.vhd
	vcom components/ALU/Adder_N.vhd

	vcom components\alu\alu.vhd


	vcom components\control_unit\control_unit.vhd
	vcom components\control_unit\pc_src_control_unit.vhd


	vcom components\memory\sp.vhd
	vcom components\memory\memory.vhd

	vcom components\register_file\register_file.vhd

	vcom components\SigExt\SignExtender.vhd

	vcom Pipeline_Registers\IF_ID.vhd
	vcom Pipeline_Registers\ID_EX.vhd
	vcom Pipeline_Registers\EX_MEM.vhd
	vcom Pipeline_Registers\MEM_WB.vhd

	vcom stages\Fetch.vhd
	vcom stages\Decode.vhd
	vcom stages\Execute.vhd
	vcom stages\Memory_Stage.vhd
	vcom stages\Writeback.vhd

	vcom components\Dynamic_Branch_Prediction\DBP.vhd
	vcom hazard.vhd
	vcom cpu.vhd

asm_file=program.asm
assemble:
	python assembler/assembler.py assembler/${asm_file} components/memory/program2.mem

test:
	vsim -do components\control_unit\run_control_unit_tb.do
