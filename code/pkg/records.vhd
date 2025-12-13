library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package cpu_pkg is

    type t_Control_Flags is record
        RegWrite   : std_logic;
        MemRead    : std_logic;
        MemWrite   : std_logic;
        SP_Write   : std_logic;
        Flag_Write : std_logic;
        RegDst     : std_logic;
        AddrSrc    : std_logic;
        Branch     : std_logic_vector(1 downto 0);
        Jump_Mem   : std_logic;
        Jump_Imm   : std_logic;
        ALUSrc     : std_logic_vector(1 downto 0);
        MemToReg   : std_logic_vector(1 downto 0); -- 0=ALU, 1=Mem, 2=Input
        ALUOp      : std_logic_vector(2 downto 0);
    end record t_Control_Flags;

    constant C_CONTROL_RESET : t_Control_Flags := (
        RegWrite => '0', MemRead => '0', MemWrite => '0', ALUSrc => "00", RegDst => '0',  AddrSrc => '0',
        Branch => "00", Jump_Mem => '0', Jump_Imm => '0',
        MemToReg => "00", SP_Write => '0', Flag_Write => '0', ALUOp => "000"
    );

end package cpu_pkg;