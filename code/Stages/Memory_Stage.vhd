library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.cpu_pkg.ALL;

entity Memory_Stage is
    Port (
        -- Pipeline Inputs (From EX/MEM Register)
        EX_MEM_In  : in t_EX_MEM_Pipe;  -- Input from EX/MEM Pipeline Register
        Mem_Data_IN  : in std_logic_vector(31 downto 0);  -- Data read from memory (from Top Level)
        
        -- Outputs to Top Level (Shared Memory Interface)
        Mem_Wr_En      : out std_logic;    -- Memory Write Enable
        Mem_Rd_En      : out std_logic;    -- Memory Read Enable
        branch_fetch      : out std_logic;    -- Memory Write Enable
        Mem_Write_Data_Out  : out std_logic_vector(31 downto 0); -- Goes to Top-Level Addr Mux
        Mem_Addr_Out  : out std_logic_vector(31 downto 0); -- Goes to Top-Level Addr Mux
        Mem_WB_Out   : out t_MEM_WB_Pipe -- Output to MEM/WB Pipeline Register
    );
end Memory_Stage;

architecture Behavioral of Memory_Stage is
    signal branch_jc, branch_jn, branch_jz : std_logic;

begin

    -- 1. Address Selection Logic (The Mini-Mux)
    -- If PUSH/CALL, we write to the OLD SP (before decrement).
    -- Otherwise (LDD/STD/POP), we use the ALU Result.
    process(EX_MEM_In.ALU_Result_1, EX_MEM_In.SP, EX_MEM_In.Control_Flags.AddrSrc)
    begin
        case EX_MEM_In.Control_Flags.AddrSrc is
            when '0' =>  -- Normal Addressing (ALU Result)
                Mem_Addr_Out <= EX_MEM_In.ALU_Result_1;
            when '1' =>  -- PUSH/CALL (Use Old SP)
                Mem_Addr_Out <= EX_MEM_In.SP;
            when others =>
                Mem_Addr_Out <= EX_MEM_In.ALU_Result_1; -- Default case
        end case;
       
    end process;

    -- 2. Data Pass-through
    Mem_WB_Out.Mem_Read_Data <= Mem_Data_IN; -- Data read from memory
    Mem_WB_Out.ALU_Result_1 <= EX_MEM_In.ALU_Result_1; -- ALU Result passthrough
    Mem_WB_Out.ALU_Result_2 <= EX_MEM_In.ALU_Result_2; -- ALU Result passthrough
    Mem_WB_Out.IN_Port <= EX_MEM_In.IN_Port; -- IN Port passthrough

    Mem_WB_Out.Reg_Write_addr_1 <= EX_MEM_In.Reg_Write_addr_1; -- For WB Stage
    Mem_WB_Out.Reg_Write_addr_2 <= EX_MEM_In.Reg_Write_addr_2; -- For WB Stage
    Mem_WB_Out.Control_Flags <= EX_MEM_In.Control_Flags; -- Control_Flags passthrough

    Mem_Write_Data_Out   <= EX_MEM_In.Mem_Write_Data; -- Data to be written to memory

    -- 3. Activity Indicator
    -- This signal tells the Hazard Unit: "Hey, I'm using the memory, STALL THE FETCH!"
    Mem_Wr_En      <= EX_MEM_In.Control_Flags.MemWrite;   -- Control signal
    Mem_Rd_En      <= EX_MEM_In.Control_Flags.MemRead;    -- Control signal
    -- Branch decision logic (clean version)
    -- Branch(1:0): 00 = no branch, 01 = JC, 10 = JN, 11 = JZ
    
    branch_jz <= '1' when (EX_MEM_In.Control_Flags.Branch = "11" and EX_MEM_In.CCR(0) = '1') else '0'; -- Zero flag
    branch_jn <= '1' when (EX_MEM_In.Control_Flags.Branch = "10" and EX_MEM_In.CCR(1) = '1') else '0'; -- Negative flag
    branch_jc <= '1' when (EX_MEM_In.Control_Flags.Branch = "01" and EX_MEM_In.CCR(2) = '1') else '0'; -- Carry flag
    branch_fetch <= branch_jz or branch_jn or branch_jc; 

end Behavioral;