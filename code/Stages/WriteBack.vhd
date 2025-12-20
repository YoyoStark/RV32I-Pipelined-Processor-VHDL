library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_pkg.ALL;


entity writeback is
    port (
        clk     : in std_logic;
        reset     : in std_logic;
        -- From MEM/WB pipeline register
        MEM_WB : in  t_MEM_WB_Pipe;

        -- To Register File
        WB_WrEn1   : out std_logic;
        WB_WrAddr1 : out std_logic_vector(2 downto 0);
        WB_WrData1 : out std_logic_vector(31 downto 0);
        WB_WrEn2   : out std_logic;
        WB_WrAddr2 : out std_logic_vector(2 downto 0);
        WB_WrData2 : out std_logic_vector(31 downto 0);
        WB_RegWrite: out std_logic;
        Out_Port_Data: out std_logic_vector(31 downto 0)
    );
end entity writeback;

architecture rtl of writeback is
    signal out_port_data_reg : std_logic_vector(31 downto 0);
begin

    WB_WrEn1 <= MEM_WB.Control_Flags.RegWrite;
    WB_WrEn2 <= MEM_WB.Control_Flags.RegWrite2;

    WB_WrAddr1 <= MEM_WB.Reg_Write_addr_1;
    WB_WrAddr2 <= MEM_WB.Reg_Write_addr_2;

    WB_RegWrite <= MEM_WB.Control_Flags.RegWrite;

    WB_WrData1 <=
                MEM_WB.ALU_Result_1  when (MEM_WB.Control_Flags.MemToReg = "00") or (MEM_WB.Control_Flags.Swap = '1') else  -- ALU result
                MEM_WB.Mem_Read_Data when MEM_WB.Control_Flags.MemToReg = "01" else  -- Memory
                MEM_WB.IN_Port       when (MEM_WB.Control_Flags.MemToReg = "10") and (MEM_WB.Control_Flags.Swap = '0') else  -- Input port
                (others => '0');      

    WB_WrData2 <= MEM_WB.ALU_Result_2;
    
    process(clk, reset)
    begin
        if reset = '1' then
            out_port_data_reg <= (others => '0'); -- Default value (e.g., LEDs off)
        elsif rising_edge(clk) then
            -- Only update when the instruction tells us to
            if MEM_WB.Control_Flags.Out_Write = '1' then
                out_port_data_reg <= MEM_WB.ALU_Result_1;
            end if; -- latching
        end if;
    end process;

    -- 3. Connect the Register to the physical Output Port
    Out_Port_Data <= out_port_data_reg;

end architecture rtl;


