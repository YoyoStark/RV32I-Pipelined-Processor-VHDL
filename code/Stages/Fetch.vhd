library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_pkg.ALL;

entity Fetch_Stage is
    Port (
        clk           : in  std_logic;
        reset         : in  std_logic;
        
        -- Control Inputs
        PC_Write         : in  std_logic;                      -- 1=Freeze PC (Hazard Solution)
        Jump_Mem     : in  std_logic;   -- From mem stage (for call/ret/rti)
        branch_fetch     : in  std_logic;   -- From mem stage (for jc/jz/jnz)
        update_PC_en : in std_logic;
        new_PC : in std_logic_vector(31 downto 0);
        Predict_Taken : in std_logic;
        -- Data Inputs
        Branch_Target : in  std_logic_vector(11 downto 0);  -- From EX Stage (for JMP/Branch)
        Mem_Data_In   : in  std_logic_vector(31 downto 0);  -- SHARED BUS: Instruction OR mem Return Addr
        IN_Port_Data : in  std_logic_vector(31 downto 0); -- From Input Port (for IN instruction)
        
        -- Outputs to Top Level (Memory Mux)
        PC_Out        : out std_logic_vector(31 downto 0);  -- Goes to Top-Level Addr Mux
        
        -- Outputs to Pipeline Register (IF/ID)
        IF_ID_Out : out t_IF_ID_Pipe
    );
end Fetch_Stage;

architecture arch_fetch_stage of Fetch_Stage is
    signal PC_Reg     : std_logic_vector(31 downto 0);
    signal Next_PC    : std_logic_vector(31 downto 0);
    signal PC_Plus_1  : std_logic_vector(31 downto 0);
    signal PCSrc     : std_logic_vector(1 downto 0);   -- 00=Next, 01 mem, 10=jump_imm, 11=Branch
    signal start_up_flag: std_logic;
    signal start_up_flag_2: std_logic;
    component PCSrc_Control_Unit is
        Port ( opcode : in  std_logic_vector (9 downto 0);
                clk : in std_logic;
                reset : in std_logic;
                Jump_Mem : in std_logic;
                branch_fetch : in std_logic;
                PCSrc : out std_logic_vector (1 downto 0)
        );
    end component;
begin

    -- 1. PC Register Logic (With Stall)
    process(clk, reset)
    begin
        if reset = '1' then
            -- Reset Vector: Typically 0 or a specific start address
            PC_Reg <= (others => '0'); 
            start_up_flag<='1';
            start_up_flag_2<='1';
        elsif rising_edge(clk) then
            if start_up_flag = '1' then
                start_up_flag<='0';
            else
                start_up_flag_2<='0';
            end if;

            if PC_Write = '1' then 
                -- Only update PC if we are NOT stalled by the Memory Stage
                if update_PC_en = '1' then
                    PC_Reg <= new_PC;
                else
                    PC_Reg <= Next_PC;
                end if;
            end if;
            -- If PC_Write = '0', PC_Reg retains value (latches internally)
        end if;
    end process;

    -- 2. pc source control unit
    
    U_PCSrc_Control : PCSrc_Control_Unit
    port map (
        opcode => Mem_Data_In(31 downto 22),
        clk => clk,
        reset => reset,
        Jump_Mem => Jump_Mem,
        branch_fetch => branch_fetch,
        PCSrc => PCSrc
    );

    -- 3. Next PC Logic (The 4-to-1 Mux)
    PC_Plus_1 <= std_logic_vector(unsigned(PC_Reg) + 1);
    
    process(PCSrc, PC_Plus_1, Mem_Data_In, Predict_Taken)
    begin
        if PCSrc = "00" then
            Next_PC <= PC_Plus_1; 
        elsif PCSrc = "01" then
            Next_PC <= Mem_Data_In;
        elsif PCSrc = "10" then
            Next_PC <= std_logic_vector(resize(unsigned(Mem_Data_In(11 downto 0)), 32));
        elsif Predict_Taken = '1' then
            Next_PC <= std_logic_vector(resize(unsigned(Mem_Data_In(11 downto 0)), 32));
        else 
            Next_PC <= PC_Plus_1; 
        end if;

        -- case PCSrc is
        --     when "00" =>   Next_PC <= PC_Plus_1;      -- Normal Flow
        --     when "01" =>   Next_PC <= Mem_Data_In;    -- RET / RTI / Reset (From Memory!)
        --     when "10" =>   Next_PC <= std_logic_vector(resize(unsigned(Mem_Data_In(11 downto 0)), 32));  -- JMP / Call / Branch Taken
        --     -- when "11" =>   Next_PC <= std_logic_vector(resize(unsigned(Branch_Target), 32));  -- JMP / Call / Branch Taken
        --     when others => Next_PC <= PC_Plus_1;
        -- end case;
    end process;

    -- 4. Outputs
    PC_Out          <= PC_Reg;     -- Sent to Top Level to fight for Memory Access 
    IF_ID_Out.PC_Plus_1   <= PC_Plus_1;  -- Sent to IF/ID
    IF_ID_Out.Instruction <= Mem_Data_In when start_up_flag='0' else C_IF_ID_RESET.instruction;-- The data on the bus IS the instruction
                                   -- (Note: If Stalled, IF/ID reg will ignore this anyway)
    IF_ID_Out.IN_Port <= IN_Port_Data; -- Pass along IN Port Data

end arch_fetch_stage;