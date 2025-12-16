library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_pkg.ALL;

--------No OUT_W yet-------------------------------------------------

entity writeback is
    port (
        -- From MEM/WB pipeline register
        MEM_WB : in  t_MEM_WB_Pipe;

        -- To Register File
        WB_WrEn1   : out std_logic;
        WB_WrAddr1 : out std_logic_vector(2 downto 0);
        WB_WrData1 : out std_logic_vector(31 downto 0);
        WB_RegWrite: out std_logic
    );
end entity writeback;

architecture rtl of writeback is
begin

    WB_WrEn1 <= MEM_WB.Control_Flags.RegWrite;

    WB_WrAddr1 <= MEM_WB.Reg_Write_addr_1;

    WB_RegWrite <= MEM_WB.Control_Flags.RegWrite;

    with MEM_WB.Control_Flags.MemToReg select
        WB_WrData1 <=
            MEM_WB.ALU_Result_1  when "00",  -- ALU result
            MEM_WB.Mem_Read_Data when "01",  -- Memory
            MEM_WB.IN_Port       when "10",  -- Input port
            (others => '0')      when others;

end architecture rtl;


