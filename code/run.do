vlib work
vcom -work work pkg/records.vhd

vcom -work work components/ALU/oneBitAdder.vhd
vcom -work work components/ALU/NBitAdder.vhd
vcom -work work components/ALU/CarrySelecterAdder_N.vhd
vcom -work work components/ALU/Adder_N.vhd
vcom -work work components/ALU/ALU.vhd

vcom -work work components/memory/memory.vhd
vcom -work work components/memory/sp.vhd

vcom -work work components/register_file/register_file.vhd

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

vcom -work work cpu.vhd

vsim -voptargs=+acc work.Stark_tb
radix -hexadecimal
add wave -position end  sim:/Stark_tb/tb_AluOp
add wave -position end  sim:/Stark_tb/tb_A
add wave -position end  sim:/Stark_tb/tb_B
add wave -position end  sim:/Stark_tb/tb_Result
add wave -position end  sim:/Stark_tb/tb_Result_2
add wave -position end  sim:/Stark_tb/tb_CCR
run -all