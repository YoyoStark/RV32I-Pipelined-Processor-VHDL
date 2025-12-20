library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.cpu_pkg.ALL;

entity Hazard_Unit is
    Port (
        clk: std_logic;
        reset: std_logic;
        -- Pipeline Registers (Inputs for analysis)
        -- We read the state of the pipeline to detect conflicts
        IF_ID_Reg  : in t_IF_ID_Pipe;
        ID_EX_Reg  : in t_ID_EX_Pipe;
        EX_MEM_Reg : in t_EX_MEM_Pipe;
        MEM_WB_Reg : in t_MEM_WB_Pipe;
        instruction : in std_logic_vector(31 downto 0);
        -- Additional Control Inputs
        Branch_Taken : in std_logic; -- High if Branch condition met in EX stage

        -- Outputs (Pipeline Controls)
        -- '1' = Normal Operation, '0' = Stall/Freeze
        PC_Write     : out std_logic; 
        IF_ID_Write  : out std_logic;
        ID_EX_Write  : out std_logic;
        EX_MEM_Write : out std_logic;
        MEM_WB_Write : out std_logic;

        -- '1' = Clear Register (Insert Bubble), '0' = Normal
        IF_ID_Flush  : out std_logic;
        ID_EX_Flush  : out std_logic;
        EX_MEM_Flush : out std_logic;

         -- Forwarding Control Signals (Added)
        -- "00": No Forwarding (Use RegFile value)
        -- "10": Forward from EX/MEM (ALU Result)
        -- "01": Forward from MEM/WB (WriteBack Data)
        ForwardA     : out std_logic_vector(3 downto 0);
        ForwardB     : out std_logic_vector(3 downto 0)
    );
end Hazard_Unit;

architecture Behavioral of Hazard_Unit is
    signal Halt_Latched : std_logic;

begin
    -- 1. SYNCHRONOUS PROCESS: The "Memory" of the Hazard Unit
    -- This ensures that once HLT is detected, it stays detected until Reset.
    process(clk, reset)
    begin
        if reset = '1' then
            Halt_Latched <= '0';
        elsif rising_edge(clk) then
            -- If we see HLT on the bus, we lock the state to '1'
            if (EX_MEM_Reg.Control_Flags.MemRead = '0') and (EX_MEM_Reg.Control_Flags.MemWrite = '0') then

                if (instruction(31 downto 22) = "0000000110") then 
                    Halt_Latched <= '1';
                end if;
            end if;
            -- Implicit else: Keep Halt_Latched value (Stay frozen)
        end if;
    end process;

    process(IF_ID_Reg, ID_EX_Reg, EX_MEM_Reg, MEM_WB_Reg, Branch_Taken, instruction)
        -- Helper Variables for Readability
        variable Rs_Addr_ID : std_logic_vector(2 downto 0);
        variable Rt_Addr_ID : std_logic_vector(2 downto 0);
        variable Rd_Addr_EX : std_logic_vector(2 downto 0);
        variable Rs_Addr_EX : std_logic_vector(2 downto 0);
        variable Rt_Addr_EX : std_logic_vector(2 downto 0);
        
        variable MemRead_EX : std_logic;
        
        variable Mem_Busy   : boolean;
        variable Load_Use   : boolean;
        variable Halt_Active : boolean;
    begin
        -- 1. Default State: Everything Enabled, No Flushes
        PC_Write     <= '1';
        IF_ID_Write  <= '1';
        ID_EX_Write  <= '1';
        EX_MEM_Write <= '1';
        MEM_WB_Write <= '1';
        
        IF_ID_Flush  <= '0';
        ID_EX_Flush  <= '0';
        EX_MEM_Flush <= '0';

        ForwardA     <= "0000";
        ForwardB     <= "0000";
        -- 2. Extract Fields
        -- Assume R-Type/I-Type format: Rs=21-19, Rt=18-16
        Rs_Addr_ID := IF_ID_Reg.Instruction(21 downto 19);
        Rt_Addr_ID := IF_ID_Reg.Instruction(18 downto 16);
        
          -- For Forwarding Logic (Instruction in Execute)
        -- These fields (Rs_Addr, Rt_Addr) must exist in the ID_EX pipeline record
        Rs_Addr_EX := ID_EX_Reg.Rsrc1_addr; 
        Rt_Addr_EX := ID_EX_Reg.Rsrc2_addr;

        -- Check Instruction currently in EX stage
        Rd_Addr_EX := ID_EX_Reg.Rdst_addr; 
        MemRead_EX := ID_EX_Reg.Control_Flags.MemRead;

        -- 3. Detect Conditions


        -- B. Structural Hazard (Unified Memory)
        -- If MEM stage is accessing memory (Read or Write), IF stage cannot fetch.
        if (EX_MEM_Reg.Control_Flags.MemRead = '1') or (EX_MEM_Reg.Control_Flags.MemWrite = '1') then
            Mem_Busy := true;
        else
            Mem_Busy := false;
        end if;

        -- A. Halt Detection
        -- If HLT is in any active stage, we freeze the processor.
        -- Assuming 'Halt' is a bit in Control_Flags (from Opcode 1111100000)
        -- Note: We check ID_EX, EX_MEM, MEM_WB. IF_ID hasn't been decoded yet (Control_Flags not valid).

        -- HLT
        if (Halt_Latched = '1') then
            Halt_Active := true;
        elsif (Mem_Busy = false) and (instruction(31 downto 22) = "0000000110")  then 
            Halt_Active := true;
        else
            Halt_Active := false;
        end if;

        

        -- C. Load-Use Data Hazard
        -- If EX is loading a value that ID needs immediately.
        Load_Use := false;
        if (MemRead_EX = '1') then
            -- If destination of Load matches Source 1 or Source 2 of Decode
            if (Rd_Addr_EX = Rs_Addr_ID) or (Rd_Addr_EX = Rt_Addr_ID) then
                Load_Use := true;
            end if;
        end if;

        -- 4. Resolution Logic (Priority Driven)

        

        if Mem_Busy then
            -- Structural Hazard Solution
            -- 1. Freeze PC (Can't fetch new)
            -- 2. Freeze IF/ID (Can't update instruction)
            -- 3. Flush ID/EX (Send a bubble to EX so the pipeline drains while we wait)
            PC_Write    <= '0';
            IF_ID_Write <= '0';
            ID_EX_Flush <= '1'; 

        elsif Load_Use then
            -- Data Hazard Solution (Stall)
            -- 1. Freeze PC (Retake fetch later)
            -- 2. Freeze IF/ID (Retake decode later)
            -- 3. Flush ID/EX (Insert bubble)
            PC_Write    <= '0';
            IF_ID_Write <= '0';
            ID_EX_Flush <= '1';

        elsif Branch_Taken = '1' then
            -- Control Hazard Solution (Flush)
            -- Branch decided in EX stage. The Instructions in IF and ID are wrong path.
            -- 1. Flush IF/ID
            -- 2. Flush ID/EX
            -- PC is updated automatically by the Branch Mux in Fetch Stage
            IF_ID_Flush <= '1';
            ID_EX_Flush <= '1';
        end if;

        if Halt_Active then
            PC_Write    <= '0'; -- Stop Fetching
            IF_ID_Flush <= '1'; -- Turn HLT into NOP (Bubble)
            -- Note: ID_EX_Write etc. remain '1' (Default) unless Mem_Busy set them to '0'.
        end if;

        -- 5. Data Forwarding Logic (Combinational)
        -- Handles EX Hazard (Distance 1) and MEM Hazard (Distance 2)
        -- Priority: EX Hazard overrides MEM Hazard (most recent value)
        
        -- TODO handle swap
        -- Forwarding for Operand A (Rs)
        if ((EX_MEM_Reg.Control_Flags.RegWrite = '1') and (EX_MEM_Reg.Reg_Write_addr_1 /= "000") and (EX_MEM_Reg.Reg_Write_addr_1 = Rs_Addr_EX)) then
            if (EX_MEM_Reg.Control_Flags.Swap = '1') then
                ForwardA <= "0101";  -- forward alu result 1 from (EX/MEM)
            elsif (EX_MEM_Reg.Control_Flags.MemToReg = "10") then
                ForwardA <= "0011"; -- Forward from IN Port in execute
            else
                ForwardA <= "0010"; -- Forward from ALU Result (EX/MEM)
            end if;
        elsif (EX_MEM_Reg.Control_Flags.RegWrite2 = '1') and (EX_MEM_Reg.Reg_Write_addr_2 /= "000") and (EX_MEM_Reg.Reg_Write_addr_2 = Rs_Addr_EX) then
            ForwardA <= "0111";  -- forward alu result 2 from (EX/MEM)

        elsif ((MEM_WB_Reg.Control_Flags.RegWrite = '1') and (MEM_WB_Reg.Reg_Write_addr_1 /= "000") and (MEM_WB_Reg.Reg_Write_addr_1 = Rs_Addr_EX)) then
            if (MEM_WB_Reg.Control_Flags.Swap = '1') then
                ForwardA <= "0110";  -- forward alu result 1 from (MEM/WB)
            elsif (MEM_WB_Reg.Control_Flags.MemToReg = "10") then
                ForwardA <= "0100"; -- Forward from IN Port in MEMORY
            else
                ForwardA <= "0001"; -- Forward from Mem Result (MEM/WB)
            end if;
            -- ForwardA <= "01"; -- Forward from MEM/WB
        elsif (MEM_WB_Reg.Control_Flags.RegWrite2 = '1') and (MEM_WB_Reg.Reg_Write_addr_2 /= "000") and (MEM_WB_Reg.Reg_Write_addr_2 = Rs_Addr_EX) then
            ForwardA <= "1000";  -- forward alu result 2 from (MEM/WB)
        else
            ForwardA <= "0000"; -- No Forwarding
        end if;
        
        -- Forwarding for Operand B (Rt)
        -- Forwarding for Operand B (Rt)
        if ((EX_MEM_Reg.Control_Flags.RegWrite = '1') and (EX_MEM_Reg.Reg_Write_addr_1 /= "000") and (EX_MEM_Reg.Reg_Write_addr_1 = Rt_Addr_EX)) then
            if (EX_MEM_Reg.Control_Flags.Swap = '1') then
                ForwardB <= "0101";  -- forward alu result 1 from (EX/MEM)
            else
                ForwardB <= "0010"; -- Forward from EX/MEM
            end if;
        elsif (EX_MEM_Reg.Control_Flags.RegWrite2 = '1') and (EX_MEM_Reg.Reg_Write_addr_2 /= "000") and (EX_MEM_Reg.Reg_Write_addr_2 = Rt_Addr_EX) then
            ForwardB <= "0111";  -- forward alu result 2 from (EX/MEM)
        elsif ((MEM_WB_Reg.Control_Flags.RegWrite = '1') and (MEM_WB_Reg.Reg_Write_addr_1 /= "000") and (MEM_WB_Reg.Reg_Write_addr_1 = Rt_Addr_EX)) then
            if (MEM_WB_Reg.Control_Flags.Swap = '1') then
                ForwardB <= "0110";  -- forward alu result 1 from (MEM/WB)
            else
                ForwardB <= "0001"; -- Forward from MEM/WB
            end if;
        elsif (MEM_WB_Reg.Control_Flags.RegWrite2 = '1') and (MEM_WB_Reg.Reg_Write_addr_2 /= "000") and (MEM_WB_Reg.Reg_Write_addr_2 = Rt_Addr_EX) then
            ForwardB <= "1000";  -- forward alu result 2 from (MEM/WB)
        else
            ForwardB <= "0000"; -- No Forwarding
        end if;


    end process;
end Behavioral;