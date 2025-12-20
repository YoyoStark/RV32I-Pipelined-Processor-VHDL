vlib work
vcom -work work pkg/records.vhd

vcom -work work components/ALU/oneBitAdder.vhd
vcom -work work components/ALU/NBitAdder.vhd
vcom -work work components/ALU/CarrySelecterAdder_N.vhd
vcom -work work components/ALU/Adder_N.vhd
vcom -work work components/ALU/ALU.vhd
vcom -work work components/register_file/register_file.vhd

vcom -work work components/memory/memory.vhd
vcom -work work components/memory/sp.vhd

vcom -work work components/SigExt/SignExtender.vhd

vcom -work work components/control_unit/control_unit.vhd
vcom -work work components/control_unit/pc_src_control_unit.vhd


vcom -work work Pipeline_Registers/IF_ID.vhd
vcom -work work Pipeline_Registers/ID_EX.vhd
vcom -work work Pipeline_Registers/EX_MEM.vhd
vcom -work work Pipeline_Registers/MEM_WB.vhd

vcom -work work stages/Fetch.vhd
vcom -work work stages/Memory_Stage.vhd
vcom -work work stages/Writeback.vhd
vcom -work work stages/Decode.vhd
vcom -work work stages/Execute.vhd

vcom -work work hazard.vhd

vcom -work work cpu.vhd
vcom -work work -2008 Two_Operand_tb.vhd

vsim Two_Operand_tb

# ==================================================
# CLOCK & RESET
# ==================================================
add wave -divider "Clock & Reset"
add wave sim:/Two_Operand_tb/clk
add wave sim:/Two_Operand_tb/reset

# ==================================================
# INPUT / OUTPUT PORTS
# ==================================================
add wave -divider "I/O Ports"
add wave sim:/Two_Operand_tb/In_Port
add wave sim:/Two_Operand_tb/Out_Port

# ==================================================
# REGISTER FILE
# ==================================================
add wave -divider "Registers"
add wave sim:/Two_Operand_tb/DBG_R0
add wave sim:/Two_Operand_tb/DBG_R1
add wave sim:/Two_Operand_tb/DBG_R2
add wave sim:/Two_Operand_tb/DBG_R3
add wave sim:/Two_Operand_tb/DBG_R4
add wave sim:/Two_Operand_tb/DBG_R5
add wave sim:/Two_Operand_tb/DBG_R6
add wave sim:/Two_Operand_tb/DBG_R7

# ==================================================
# ALU
# ==================================================
add wave -divider "Execute Stage - ALU"
add wave sim:/Two_Operand_tb/DUT/EX_MEM_Pipe_Sig_Out.ALU_Result_1
add wave sim:/Two_Operand_tb/DUT/EX_MEM_Pipe_Sig_Out.ALU_Result_2

# ==================================================
# FLAGS
# ==================================================
add wave -divider "Flags"
add wave -divider "Execute Stage - Flags"
add wave sim:/Two_Operand_tb/DUT/EX_MEM_Pipe_Sig_Out.CCR

# ==================================================
# RUN SIMULATION
# ==================================================
run -all
