library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_pkg.all;

entity PCSrc_Control_Unit is
    Port ( opcode : in  std_logic_vector (9 downto 0);
            clk : in std_logic;
            reset : in std_logic;
            Jump_Mem : in std_logic;
            branch_fetch : in std_logic;
            PCSrc : out std_logic_vector (1 downto 0)
    );
end PCSrc_Control_Unit;

architecture arch_pc_src_control_unit of PCSrc_Control_Unit is

    signal bit_0, bit_1, bit_2, bit_3, bit_4, bit_5 : std_logic;
    signal bit_6, bit_7, bit_8, bit_9 : std_logic;
    signal Jump_Imm : std_logic;
    signal start_up_flag: std_logic;
    signal start_up_flag_2: std_logic;

BEGIN

    -- Extract bits from opcode
    bit_0 <= opcode(0);
    bit_1 <= opcode(1);
    bit_2 <= opcode(2);
    bit_3 <= opcode(3);
    bit_4 <= opcode(4);
    bit_5 <= opcode(5);
    bit_6 <= opcode(6);
    bit_7 <= opcode(7);
    bit_8 <= opcode(8);
    bit_9 <= opcode(9);

    Jump_Imm <= (bit_5 or bit_9) and bit_8 and (not bit_4);

    process(clk, reset)
    begin
        if reset = '1' then
            start_up_flag <= '1';
            start_up_flag_2 <= '1';
        elsif rising_edge(clk) and start_up_flag ='1' then
            start_up_flag <= '0';
        elsif rising_edge(clk) and start_up_flag ='0' then
            start_up_flag_2 <= '0';
        end if;
    end process;
    
    -- Decode Logic
    process(reset, start_up_flag_2, opcode, Jump_Mem, branch_fetch)
    begin
        if reset = '1' then
            PCSrc <= "01"; -- mem address on reset M[0]
        elsif start_up_flag = '1' then
            PCSrc <= "01"; -- mem address on reset M[0]

        else 
            if Jump_Mem = '1' then
            PCSrc <= "01"; -- jump to mem address
            elsif Jump_Imm = '1' then
                PCSrc <= "10"; -- jump to immediate address
            elsif branch_fetch = '1' then
                PCSrc <= "11"; -- branch
            else
                PCSrc <= "00"; -- pc+1
            end if;
        end if;
        
    end process;

end architecture arch_pc_src_control_unit;
