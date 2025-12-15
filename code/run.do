vlib work
vcom -work work components/ALU/oneBitAdder.vhd
vcom -work work components/ALU/NBitAdder.vhd
vcom -work work components/ALU/CarrySelecterAdder_N.vhd
vcom -work work components/ALU/Adder_N.vhd
vcom -work work components/ALU/ALU.vhd
vcom -work work components/ALU/ALU_tb.vhd
vcom -work work components/memory/memory.vhd
vcom -work work components/memory/tb_memory.vhd
vsim -voptargs=+acc work.Stark_tb
radix -hexadecimal
add wave -position end  sim:/Stark_tb/tb_AluOp
add wave -position end  sim:/Stark_tb/tb_A
add wave -position end  sim:/Stark_tb/tb_B
add wave -position end  sim:/Stark_tb/tb_Result
add wave -position end  sim:/Stark_tb/tb_Result_2
add wave -position end  sim:/Stark_tb/tb_CCR
run -all