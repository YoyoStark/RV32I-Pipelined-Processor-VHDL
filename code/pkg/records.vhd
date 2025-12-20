library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package cpu_pkg is

    type t_Control_Flags is record
        RegWrite   : std_logic;
        RegWrite2  : std_logic;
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
        Out_Write  : std_logic;
        Swap       : std_logic;
    end record t_Control_Flags;

    constant C_CONTROL_RESET : t_Control_Flags := (
        RegWrite => '0', RegWrite2 => '0', MemRead => '0', MemWrite => '0', ALUSrc => "00", RegDst => '0',  AddrSrc => '0',
        Branch => "00", Jump_Mem => '0', Jump_Imm => '0',
        MemToReg => "00", SP_Write => '0', Flag_Write => '0', ALUOp => "000", Out_Write => '0', Swap => '0'
    );

    type t_IF_ID_Pipe is record
        -- Data Path
        PC_Plus_1   : std_logic_vector(31 downto 0);
        Instruction : std_logic_vector(31 downto 0);
        IN_Port : std_logic_vector(31 downto 0);
    end record t_IF_ID_Pipe;

    -- Helper to reset the pipeline register
    constant C_IF_ID_RESET : t_IF_ID_Pipe := (
        PC_Plus_1 => (others => '0'),
        Instruction => "10000001010000000000000000000000", -- NOP Instruction
        IN_Port => (others => '0')
    );


    type t_ID_EX_Pipe is record
        -- Data Path
        PC_Plus_1   : std_logic_vector(31 downto 0);
        Reg_Read_Data_1 : std_logic_vector(31 downto 0);
        Reg_Read_Data_2 : std_logic_vector(31 downto 0);
        Imm: std_logic_vector(15 downto 0);
        IN_Port : std_logic_vector(31 downto 0);

       
        
        -- Addresses for Forwarding/Writeback
        Rsrc1_addr    : std_logic_vector(2 downto 0);
        Rsrc2_addr    : std_logic_vector(2 downto 0);
        Rdst_addr    : std_logic_vector(2 downto 0);
        
        -- The Control Signals (Nested Record!)
        Control_Flags        : t_Control_Flags;
    end record t_ID_EX_Pipe;

    -- Helper to reset the pipeline register
    constant C_ID_EX_RESET : t_ID_EX_Pipe := (
        PC_Plus_1 => (others => '0'),
        Reg_Read_Data_1 => (others => '0'),
        Reg_Read_Data_2 => (others => '0'),
        Imm => (others => '0'),
        Rdst_addr => (others => '0'),
        Rsrc1_addr => (others => '0'),
        Rsrc2_addr => (others => '0'),
        IN_Port => (others => '0'),
        Control_Flags => C_CONTROL_RESET  -- Nested reset
    );

    type t_EX_MEM_Pipe is record
        -- Data Path
        PC_Plus_1   : std_logic_vector(31 downto 0);
        SP : std_logic_vector(31 downto 0);
        Mem_Write_Data : std_logic_vector(31 downto 0);
        ALU_Result_1 : std_logic_vector(31 downto 0);
        ALU_Result_2 : std_logic_vector(31 downto 0);
        IN_Port : std_logic_vector(31 downto 0);


        
        -- Addresses for Forwarding/Writeback
        Offset: std_logic_vector(11 downto 0);
        Reg_Write_addr_1    : std_logic_vector(2 downto 0);
        Reg_Write_addr_2    : std_logic_vector(2 downto 0);
        
        -- The Control Signals (Nested Record!)
        CCR : std_logic_vector(2 downto 0);
        Control_Flags        : t_Control_Flags;
    end record t_EX_MEM_Pipe;

    -- Helper to reset the pipeline register
    constant C_EX_MEM_RESET : t_EX_MEM_Pipe := (
        PC_Plus_1 => (others => '0'),
        SP => (others => '0'),
        Mem_Write_Data => (others => '0'),
        ALU_Result_1 => (others => '0'),
        ALU_Result_2 => (others => '0'),
        Offset => (others => '0'),
        Reg_Write_addr_1 => (others => '0'),
        Reg_Write_addr_2 => (others => '0'),
        IN_Port => (others => '0'),
        CCR => (others => '0'),
        Control_Flags => C_CONTROL_RESET  -- Nested reset
    );

    type t_MEM_WB_Pipe is record
        -- Data Path
        Mem_Read_Data : std_logic_vector(31 downto 0);
        ALU_Result_1 : std_logic_vector(31 downto 0);
        ALU_Result_2 : std_logic_vector(31 downto 0);
        IN_Port : std_logic_vector(31 downto 0);


        
        -- Addresses for Forwarding/Writeback
        Reg_Write_addr_1    : std_logic_vector(2 downto 0);
        Reg_Write_addr_2    : std_logic_vector(2 downto 0);
        
        -- The Control Signals (Nested Record!)
        Control_Flags        : t_Control_Flags;
    end record t_MEM_WB_Pipe;

    -- Helper to reset the pipeline register
    constant C_MEM_WB_RESET : t_MEM_WB_Pipe := (
        Mem_Read_Data => (others => '0'),
        IN_Port => (others => '0'),
        ALU_Result_1 => (others => '0'),
        ALU_Result_2 => (others => '0'),
        Reg_Write_addr_1 => (others => '0'),
        Reg_Write_addr_2 => (others => '0'),
        Control_Flags => C_CONTROL_RESET  -- Nested reset
    );


end package cpu_pkg;