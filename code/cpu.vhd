library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.cpu_pkg.ALL;

entity cpu is
    Port ( clk : in  std_logic;
           reset : in  std_logic;
           In_Port: in  std_logic_vector (31 downto 0);
           Out_Port: out  std_logic_vector (31 downto 0);
           
            DBG_R0 : out std_logic_vector(31 downto 0);
            DBG_R1 : out std_logic_vector(31 downto 0);
            DBG_R2 : out std_logic_vector(31 downto 0);
            DBG_R3 : out std_logic_vector(31 downto 0);
            DBG_R4 : out std_logic_vector(31 downto 0);
            DBG_R5 : out std_logic_vector(31 downto 0);
            DBG_R6 : out std_logic_vector(31 downto 0);
            DBG_R7 : out std_logic_vector(31 downto 0)

    );
end cpu;

architecture arch_cpu of cpu is

    -- Signals for inter-stage connections
    signal IF_ID_Pipe_Sig_In: t_IF_ID_Pipe;
    signal ID_EX_Pipe_Sig_In : t_ID_EX_Pipe;
    signal EX_MEM_Pipe_Sig_In : t_EX_MEM_Pipe;
    signal MEM_WB_Pipe_Sig_In: t_MEM_WB_Pipe;

    signal IF_ID_Pipe_Sig_Out: t_IF_ID_Pipe;
    signal ID_EX_Pipe_Sig_Out : t_ID_EX_Pipe;
    signal EX_MEM_Pipe_Sig_Out : t_EX_MEM_Pipe;
    signal MEM_WB_Pipe_Sig_Out: t_MEM_WB_Pipe;

    signal Mem_Read_Data : std_logic_vector(31 downto 0);
    signal Mem_Write_Data : std_logic_vector(31 downto 0);
    signal PC_Out : std_logic_vector(31 downto 0);
    signal WB_WrData1 : std_logic_vector(31 downto 0);
    signal WB_WrData2 : std_logic_vector(31 downto 0);
    signal Mem_Addr_Out : std_logic_vector(31 downto 0);
    signal Mem_Addr : std_logic_vector(31 downto 0);

    -- control signals
    signal branch_fetch : std_logic;
    signal Write_en : std_logic;
    signal Read_en : std_logic;
    signal Read_en_Or_PC_Write : std_logic;
    signal PC_Write     : std_logic; 
    signal IF_ID_Write  : std_logic;
    signal ID_EX_Write  : std_logic;
    signal EX_MEM_Write : std_logic;
    signal MEM_WB_Write : std_logic;

    signal IF_ID_Flush  : std_logic;
    signal ID_EX_Flush  : std_logic;
    signal EX_MEM_Flush : std_logic;
    signal ForwardA : std_logic_vector(3 downto 0);
    signal ForwardB : std_logic_vector(3 downto 0);

    signal R0_out_sig, R1_out_sig, R2_out_sig, R3_out_sig : std_logic_vector(31 downto 0);
    signal R4_out_sig, R5_out_sig, R6_out_sig, R7_out_sig : std_logic_vector(31 downto 0);

    signal Branch_Executed : std_logic;

    signal update_PC_en :  std_logic;
    signal new_PC :  STD_LOGIC_VECTOR (31 downto 0);
    signal predict_taken :  std_logic;

    signal IF_ID_Flush_Or_Wrong_Prediction : std_logic;
    signal ID_EX_Flush_Or_Wrong_Prediction : std_logic;
    begin
        -- Instantiate pipeline registers
    IF_ID_Flush_Or_Wrong_Prediction <=IF_ID_Flush or update_PC_en;
    Pipe_IF_ID_Inst : entity work.Pipe_IF_ID
        port map (
            clk => clk,
            rst => reset,
            en => IF_ID_Write,
            flush => IF_ID_Flush_Or_Wrong_Prediction,
            INN => IF_ID_Pipe_Sig_In,
            OUTT => IF_ID_Pipe_Sig_Out
        );
    ID_EX_Flush_Or_Wrong_Prediction <=ID_EX_Flush or update_PC_en;
    Pipe_ID_EX_Inst : entity work.Pipe_ID_EX
        port map (
            clk => clk,
            rst => reset,
            en => ID_EX_Write,
            flush => ID_EX_Flush_Or_Wrong_Prediction,
            INN => ID_EX_Pipe_Sig_In,
            OUTT => ID_EX_Pipe_Sig_Out
        );
    Pipe_EX_MEM_Inst : entity work.Pipe_EX_MEM
        port map (
            clk => clk,
            rst => reset,
            en => EX_MEM_Write,
            flush => EX_MEM_Flush,
            INN => EX_MEM_Pipe_Sig_In,
            OUTT => EX_MEM_Pipe_Sig_Out
        );
    Pipe_MEM_WB_Inst : entity work.Pipe_MEM_WB
    port map (
        clk => clk,
        rst => reset,
        en => MEM_WB_Write,
        INN => MEM_WB_Pipe_Sig_In,
        OUTT => MEM_WB_Pipe_Sig_Out
    );

    -- Instantiate Memory
    Read_en_Or_PC_Write <= Read_en or PC_Write;  
    Mem_Addr <= PC_Out when ((Read_en or Write_en) = '0') else Mem_Addr_Out; -- memory address mux logic
    Memory_Block: entity work.Memory 
        Generic map (
                Address_bits => 12,
                Data_width => 32
        )
        
        port map (
            clk => clk,
            reset => reset,
            re_en => Read_en_Or_PC_Write ,  
            wr_en => Write_en,  
            addr => Mem_Addr(11 downto 0),  
            data_in => Mem_Write_Data,  
            data_out => Mem_Read_Data  
        );

    -- Instantiate Fetch Stage
    Fetch_Stage_Inst : entity work.Fetch_Stage
        port map (
            clk => clk,
            reset => reset,
            PC_Write => PC_Write,  
            Mem_Data_In => Mem_Read_Data,
            Jump_Mem => MEM_WB_Pipe_Sig_Out.control_flags.Jump_Mem,  
            branch_fetch => branch_fetch,  
            update_PC_en => update_PC_en,
            new_PC => new_PC,
            predict_taken => predict_taken,
            Branch_Target => EX_MEM_Pipe_Sig_Out.Offset, 
            IN_Port_Data => In_Port,
            PC_Out => PC_Out,  
            IF_ID_Out => IF_ID_Pipe_Sig_In
        );

    -- Instantiate Decode Stage
    Decode_Stage_Inst : entity work.decode
        port map (
            clk => clk,
            reset => reset,
            IF_ID => IF_ID_Pipe_Sig_Out,

            WB_WrEn1 => MEM_WB_Pipe_Sig_Out.Control_Flags.RegWrite,
            WB_WrEn2 => MEM_WB_Pipe_Sig_Out.Control_Flags.RegWrite2,
            WB_WrAddr1 => MEM_WB_Pipe_Sig_Out.Reg_Write_addr_1,
            WB_WrAddr2 => MEM_WB_Pipe_Sig_Out.Reg_Write_addr_2,
            WB_WrData1 => WB_WrData1,
            WB_WrData2 => WB_WrData2,
            
            

            ID_EX => ID_EX_Pipe_Sig_In,

            DBG_R0 => R0_out_sig,
            DBG_R1 => R1_out_sig,
            DBG_R2 => R2_out_sig,
            DBG_R3 => R3_out_sig,
            DBG_R4 => R4_out_sig,
            DBG_R5 => R5_out_sig,
            DBG_R6 => R6_out_sig,
            DBG_R7 => R7_out_sig

        );

    -- Instantiate Execute Stage
    Execute_Stage_Inst : entity work.Stage_Execute
        port map (
            clk => clk,
            reset => reset,
            ID_EX_In => ID_EX_Pipe_Sig_Out,
            ForwardA => ForwardA,
            ForwardB => ForwardB,
            ALU_Forwarded_Data_1 => EX_MEM_Pipe_Sig_Out.ALU_Result_1,
            Mem_Forwarded_Data => WB_WrData1,
            ALU_Result_1_EX_MEM => EX_MEM_Pipe_Sig_Out.ALU_Result_1,
            ALU_Result_1_MEM_WB => MEM_WB_Pipe_Sig_Out.ALU_Result_1,
            ALU_Result_2_EX_MEM => EX_MEM_Pipe_Sig_Out.ALU_Result_2,
            ALU_Result_2_MEM_WB => MEM_WB_Pipe_Sig_Out.ALU_Result_2,
            Mem_Forwarded_In_Port_Data =>  MEM_WB_Pipe_Sig_Out.In_Port,
            EX_MEM_Out => EX_MEM_Pipe_Sig_In
        );

    -- Instantiation Memory Stage
    Memory_Stage_Inst : entity work.Memory_Stage
        port map (
            EX_MEM_In => EX_MEM_Pipe_Sig_Out,
            Mem_Data_IN => Mem_Read_Data,  
            Mem_Wr_En => Write_en,  
            Mem_Rd_En => Read_en,  
            branch_fetch => branch_fetch,  
            Mem_Write_Data_Out => Mem_Write_Data,  
            Mem_Addr_Out => Mem_Addr_Out, 
            Mem_WB_Out => MEM_WB_Pipe_Sig_In
        );

    -- Instantiate Writeback Stage
    Writeback_Stage_Inst : entity work.writeback
        port map (
            clk => clk,
            reset => reset,
            WB_WrData1 => WB_WrData1,
            WB_WrData2 => WB_WrData2,
            MEM_WB => MEM_WB_Pipe_Sig_Out,
            Out_Port_Data => Out_Port 
        );

    Hazard_Control_Unit: entity work.Hazard_Unit
        port map(
            clk => clk,
            reset => reset,
            IF_ID_Reg  => IF_ID_Pipe_Sig_Out,
            ID_EX_Reg  => ID_EX_Pipe_Sig_Out,
            EX_MEM_Reg => EX_MEM_Pipe_Sig_Out,
            MEM_WB_Reg => MEM_WB_Pipe_Sig_Out,
            instruction => IF_ID_Pipe_Sig_Out.Instruction,
            Branch_Taken => branch_fetch, 

            
            PC_Write     => PC_Write, 
            IF_ID_Write  => IF_ID_Write,
            ID_EX_Write  => ID_EX_Write,
            EX_MEM_Write => EX_MEM_Write,
            MEM_WB_Write => MEM_WB_Write,

            -- '1' = Clear Register (Insert Bubble), '0' = Normal
            IF_ID_Flush  => IF_ID_Flush,
            ID_EX_Flush  => ID_EX_Flush,
            EX_MEM_Flush => EX_MEM_Flush,

            -- Forwarding Control Signals (Added)
            -- "00": No Forwarding (Use RegFile value)
            -- "10": Forward from EX/MEM (ALU Result)
            -- "01": Forward from MEM/WB (WriteBack Data)
            ForwardA     => ForwardA,
            ForwardB     => ForwardB
        );
        -- TODO revise if/id, id/ex flush

        Branch_Executed <= EX_MEM_Pipe_Sig_Out.Control_Flags.Branch(0) or EX_MEM_Pipe_Sig_Out.Control_Flags.Branch(1);
        Dynamic_Prediction_Unit: entity work.Dynamic_Branch_Prediction
            port map(
                clk    => clk,
                reset  => reset,
                opcode => Mem_Read_Data(31 downto 22),
                Branch_Executed     => Branch_Executed,
                PC_Plus_1 => EX_MEM_Pipe_Sig_Out.PC_Plus_1,
                Branch_Target => EX_MEM_Pipe_Sig_Out.Offset,
                Branch_Taken => branch_fetch,
                update_PC_en => update_PC_en,
                new_PC => new_PC,
                predict_taken => predict_taken  
            );

        DBG_R0 <= R0_out_sig;
        DBG_R1 <= R1_out_sig;
        DBG_R2 <= R2_out_sig;
        DBG_R3 <= R3_out_sig;
        DBG_R4 <= R4_out_sig;
        DBG_R5 <= R5_out_sig;
        DBG_R6 <= R6_out_sig;
        DBG_R7 <= R7_out_sig;
    
end arch_cpu;