library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_pkg.ALL;

entity Stage_Execute is
    Port (
        clk : in  STD_LOGIC;
        reset : in  STD_LOGIC;
        -- Inputs from ID/EX Register
        ID_EX_In    : in t_ID_EX_Pipe;
        ForwardA    : in std_logic_vector(3 downto 0);
        ForwardB    : in std_logic_vector(3 downto 0);
        ALU_Forwarded_Data_1    : in std_logic_vector(31 downto 0);
        Mem_Forwarded_Data    : in std_logic_vector(31 downto 0);
        ALU_Result_1_EX_MEM    : in std_logic_vector(31 downto 0);
        ALU_Result_1_MEM_WB    : in std_logic_vector(31 downto 0);
        ALU_Result_2_EX_MEM    : in std_logic_vector(31 downto 0);
        ALU_Result_2_MEM_WB    : in std_logic_vector(31 downto 0);
        Mem_Forwarded_In_Port_Data   : in std_logic_vector(31 downto 0);

        -- Outputs to EX/MEM Register
        EX_MEM_Out  : out t_EX_MEM_Pipe
    );
end Stage_Execute;

architecture Behavioral of Stage_Execute is

    component ALU is
        Port ( 
            A : in  STD_LOGIC_VECTOR (31 downto 0);
            B : in  STD_LOGIC_VECTOR (31 downto 0);
            AluOp : in  STD_LOGIC_VECTOR (2 downto 0);
            Result : out STD_LOGIC_VECTOR (31 downto 0);
            Result_2 : out STD_LOGIC_VECTOR (31 downto 0);
            CCR : out STD_LOGIC_VECTOR (3 downto 0)
        );
    end component;

    component SignExtend is
        Port ( 
            Input  : in  STD_LOGIC_VECTOR (15 downto 0);
            Output : out STD_LOGIC_VECTOR (31 downto 0)
        );
    end component;

    component StackPointer is
        Port ( 
            clk : in  STD_LOGIC;
            rst : in  STD_LOGIC;
            SP_Write : in  STD_LOGIC; 
            New_Sp : in  STD_LOGIC_VECTOR (31 downto 0); -- New SP Value
            Current_Sp : out STD_LOGIC_VECTOR (31 downto 0)  -- Current SP Value
        );
    end component;

    signal Src_A : std_logic_vector(31 downto 0); 
    signal forwarded_Src_A : std_logic_vector(31 downto 0); 
    
    signal Src_B : std_logic_vector(31 downto 0); 
    signal forwarded_Src_B : std_logic_vector(31 downto 0); 
    signal Extended_Imm : std_logic_vector(31 downto 0);
    
    signal ALU_Res1_Sig : std_logic_vector(31 downto 0);
    signal ALU_Res2_Sig : std_logic_vector(31 downto 0);
    signal ALU_CCR_Sig : std_logic_vector(3 downto 0);

    signal Current_SP  : std_logic_vector(31 downto 0); 


begin

    U_SignExtend : SignExtend
    port map (
        Input  => ID_EX_In.Imm,
        Output => Extended_Imm
    );

    SP: StackPointer
    port map (
        clk => clk,
        rst => reset, 
        SP_Write => ID_EX_In.Control_Flags.SP_Write,
        New_Sp => ALU_Res1_Sig,  
        Current_Sp => Current_SP
    );
    -- 1. Input A Setup 
    forwarded_Src_A <=
                     ALU_Result_1_EX_MEM when ForwardA ="0101" else
                    ALU_Result_1_MEM_WB when ForwardA ="0110" else
                    ALU_Result_2_EX_MEM when ForwardA ="0111" else
                    ALU_Result_2_MEM_WB when ForwardA ="1000" else
                    Mem_Forwarded_In_Port_Data when ForwardA = "0100" else
                    ID_EX_In.IN_Port when ForwardA = "0011" else
                    ALU_Forwarded_Data_1 when ForwardA = "0010" else 
                    Mem_Forwarded_Data when ForwardA = "0001" else
                    ID_EX_In.Reg_Read_Data_1;
    Src_A <= 
            forwarded_Src_A when ID_EX_In.Control_Flags.SP_Write = '0' else
            Current_SP;

    -- 2. Input B Setup (Mux between Register and Immediate)
    -- If ALUSrc='00' use Reg_Data_2, If '01' use Immediate, if '10' use 1 
    forwarded_Src_B <=
                    ALU_Result_1_EX_MEM when ForwardB ="0101" else
                    ALU_Result_1_MEM_WB when ForwardB ="0110" else
                    ALU_Result_2_EX_MEM when ForwardB ="0111" else
                    ALU_Result_2_MEM_WB when ForwardB ="1000" else
                    ALU_Forwarded_Data_1 when ForwardB = "0010" else 
                    Mem_Forwarded_Data when ForwardB = "0001" else
                    ID_EX_In.Reg_Read_Data_2;
                
    Src_B <= 
            forwarded_Src_B when ID_EX_In.Control_Flags.ALUSrc = "00" else 
            Extended_Imm   when ID_EX_In.Control_Flags.ALUSrc = "01" else
            x"00000001";            
        
    -- 3. ALU Instantiation
    U_ALU : ALU
    port map (
        A => Src_A,
        B => Src_B,
        AluOp => ID_EX_In.Control_Flags.ALUOp,
        Result => ALU_Res1_Sig,
        Result_2 => ALU_Res2_Sig,
        CCR => ALU_CCR_Sig
    );

    -- 4. Output Assignment
    
    -- Pass Controls and PC+1 and in port
    EX_MEM_Out.Control_Flags <= ID_EX_In.Control_Flags;
    EX_MEM_Out.PC_Plus_1 <= ID_EX_In.PC_Plus_1;
    EX_MEM_Out.IN_Port <= ID_EX_In.IN_Port;

    -- ALU Results
    EX_MEM_Out.ALU_Result_1 <= ALU_Res1_Sig;
    EX_MEM_Out.ALU_Result_2 <= ALU_Res2_Sig;

    -- Memory Write Data
    EX_MEM_Out.Mem_Write_Data <= forwarded_Src_B; 

    EX_MEM_Out.Reg_Write_addr_1 <= 
                                ID_EX_In.Rsrc1_addr when (ID_EX_In.Control_Flags.Swap = '1') else 
                                ID_EX_In.Rdst_addr when ID_EX_In.Control_Flags.RegDst = '1' else
                                ID_EX_In.Rsrc2_addr;  
    EX_MEM_Out.Reg_Write_addr_2 <= ID_EX_In.Rsrc2_addr;  

    -- CCR Mapping (Mapping 4-bit ALU CCR to 3-bit Pipe CCR)
    EX_MEM_Out.CCR(2) <= ALU_CCR_Sig(3); -- C
    EX_MEM_Out.CCR(1) <= ALU_CCR_Sig(2); -- N
    EX_MEM_Out.CCR(0) <= ALU_CCR_Sig(1); -- Z
    
    EX_MEM_Out.SP <= Current_SP;

    EX_MEM_Out.Offset <= Extended_Imm(11 downto 0); 

end Behavioral;