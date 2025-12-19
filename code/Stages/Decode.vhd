library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_pkg.ALL;

entity decode is
    port (
        clk     : in std_logic;
        reset   : in std_logic;

        -- From IF/ID pipeline register
        IF_ID   : in  t_IF_ID_Pipe;

        -- Write-back interface (from MEM/WB)
        WB_WrEn1     : in std_logic;
        WB_WrAddr1   : in std_logic_vector(2 downto 0);
        WB_WrData1   : in std_logic_vector(31 downto 0);

        WB_WrEn2     : in std_logic;
        WB_WrAddr2   : in std_logic_vector(2 downto 0);
        WB_WrData2   : in std_logic_vector(31 downto 0);

        -- To ID/EX pipeline register
        ID_EX   : out t_ID_EX_Pipe;

        -- add debug ports
        DBG_R0 : out std_logic_vector(31 downto 0);
        DBG_R1 : out std_logic_vector(31 downto 0);
        DBG_R2 : out std_logic_vector(31 downto 0);
        DBG_R3 : out std_logic_vector(31 downto 0);
        DBG_R4 : out std_logic_vector(31 downto 0);
        DBG_R5 : out std_logic_vector(31 downto 0);
        DBG_R6 : out std_logic_vector(31 downto 0);
        DBG_R7 : out std_logic_vector(31 downto 0)
    );
end entity decode;

architecture rtl of decode is

component register_file is
        port (
            clk     : in  std_logic;
            rst     : in  std_logic;
            WrEn1   : in  std_logic;
            WrEn2   : in  std_logic;
            WrAddr1 : in  std_logic_vector(2 downto 0);
            WrAddr2 : in  std_logic_vector(2 downto 0);
            WrData1 : in  std_logic_vector(31 downto 0);
            WrData2 : in  std_logic_vector(31 downto 0);
            RdAddr1 : in  std_logic_vector(2 downto 0);
            RdAddr2 : in  std_logic_vector(2 downto 0);
            RdData1 : out std_logic_vector(31 downto 0);
            RdData2 : out std_logic_vector(31 downto 0);

            DBG_R0 : out std_logic_vector(31 downto 0);
            DBG_R1 : out std_logic_vector(31 downto 0);
            DBG_R2 : out std_logic_vector(31 downto 0);
            DBG_R3 : out std_logic_vector(31 downto 0);
            DBG_R4 : out std_logic_vector(31 downto 0);
            DBG_R5 : out std_logic_vector(31 downto 0);
            DBG_R6 : out std_logic_vector(31 downto 0);
            DBG_R7 : out std_logic_vector(31 downto 0)
        );
    end component;

component Control_Unit is
    Port ( opcode : in  STD_LOGIC_VECTOR (9 downto 0);
            reset : in std_logic;
            control_flags : out t_Control_Flags
    );
    end component;      

    -- Register file signals
    signal rd_addr1, rd_addr2 : std_logic_vector(2 downto 0);
    signal rd_data1, rd_data2 : std_logic_vector(31 downto 0);
    signal imm16 : std_logic_vector(15 downto 0);

    signal ctrl_flags_sig : t_Control_Flags;
        -- internal signals
    signal dbg_r0_sig, dbg_r1_sig, dbg_r2_sig, dbg_r3_sig : std_logic_vector(31 downto 0);
    signal dbg_r4_sig, dbg_r5_sig, dbg_r6_sig, dbg_r7_sig : std_logic_vector(31 downto 0);

begin

    ----------------------------------------------------
    -- Register File Instantiation
    ----------------------------------------------------
    RF : register_file
        port map (
            clk     => clk,
            rst     => reset,

            WrEn1   => WB_WrEn1,
            WrEn2   => '0',           -- only one WB port used
            WrAddr1 => WB_WrAddr1,
            WrAddr2 => (others => '0'),
            WrData1 => WB_WrData1,
            WrData2 => (others => '0'),

            RdAddr1 => rd_addr1,
            RdAddr2 => rd_addr2,
            RdData1 => rd_data1,
            RdData2 => rd_data2,

            DBG_R0 => dbg_r0_sig,
            DBG_R1 => dbg_r1_sig,
            DBG_R2 => dbg_r2_sig,
            DBG_R3 => dbg_r3_sig,
            DBG_R4 => dbg_r4_sig,
            DBG_R5 => dbg_r5_sig,
            DBG_R6 => dbg_r6_sig,
            DBG_R7 => dbg_r7_sig
        );

    CU : Control_Unit
    port map (
        opcode        => IF_ID.Instruction(31 downto 22), 
        reset         => reset,
        control_flags => ctrl_flags_sig
    );

    ----------------------------------------------------
    -- Instruction Decode (combinational)
    ----------------------------------------------------
    rd_addr1 <= IF_ID.Instruction(21 downto 19);
    rd_addr2 <= IF_ID.Instruction(18 downto 16);

    imm16 <= IF_ID.Instruction(15 downto 0);

    ----------------------------------------------------
    -- ID/EX Pipeline Register
    ----------------------------------------------------
    -- process(clk, reset)
    -- begin
    --     if reset = '1' then
    --         ID_EX <= C_ID_EX_RESET;

    --     elsif rising_edge(clk) then
            
    --         end if;
    -- end process;

    ID_EX.PC_Plus_1         <= IF_ID.PC_Plus_1;
    ID_EX.Reg_Read_Data_1   <= rd_data1;
    ID_EX.Reg_Read_Data_2   <= rd_data2;
    ID_EX.Imm               <= imm16;
    ID_EX.IN_Port           <= IF_ID.IN_Port;

    ID_EX.Rsrc1_addr        <= rd_addr1;
    ID_EX.Rsrc2_addr        <= rd_addr2;
    ID_EX.Rdst_addr         <= IF_ID.Instruction(15 downto 13);

    -- Control signals
    ID_EX.Control_Flags     <= ctrl_flags_sig;

    DBG_R0 <= dbg_r0_sig;
    DBG_R1 <= dbg_r1_sig;
    DBG_R2 <= dbg_r2_sig;
    DBG_R3 <= dbg_r3_sig;
    DBG_R4 <= dbg_r4_sig;
    DBG_R5 <= dbg_r5_sig;
    DBG_R6 <= dbg_r6_sig;
    DBG_R7 <= dbg_r7_sig;

end architecture rtl;