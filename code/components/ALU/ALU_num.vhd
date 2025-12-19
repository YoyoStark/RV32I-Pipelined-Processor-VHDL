library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU_num is
    Port ( 
        A : in  STD_LOGIC_VECTOR (31 downto 0);
        B : in  STD_LOGIC_VECTOR (31 downto 0);
        AluOp : in  STD_LOGIC_VECTOR (2 downto 0);
        Result : out STD_LOGIC_VECTOR (31 downto 0);
        Result_2 : out STD_LOGIC_VECTOR (31 downto 0);
        CCR : out STD_LOGIC_VECTOR (3 downto 0)
    );
end ALU_num;

architecture Behavioral of ALU_num is

    -- 33-bit signals to capture Carry Out correctly
    signal Sum_Unsigned : unsigned(32 downto 0);
    signal Op_A_33      : unsigned(32 downto 0);
    signal Op_B_33      : unsigned(32 downto 0);
    signal Cin_Val      : unsigned(0 downto 0);

    signal result_final : STD_LOGIC_VECTOR(31 downto 0);
    signal flag_C       : std_logic;
    signal flag_Z       : std_logic;
    signal flag_N       : std_logic;
    
    signal IsSwap       : std_logic;

begin

    -- 1. ARITHMETIC UNIT (Behavioral)
    -- We convert inputs to 33-bit Unsigned to handle Overflow/Carry automatically
    Op_A_33 <= resize(unsigned(A), 33);

    -- Prepare Operand B and Carry In based on Operation (ADD vs SUB)
    process(B, AluOp)
    begin
        if AluOp = "110" then -- SUB (A + NOT B + 1)
            Op_B_33 <= resize(unsigned(not B), 33);
            Cin_Val <= "1";
        else -- ADD (000) or others
            Op_B_33 <= resize(unsigned(B), 33);
            Cin_Val <= "0";
        end if;
    end process;

    -- Perform Addition
    Sum_Unsigned <= Op_A_33 + Op_B_33 + Cin_Val;


    -- 2. MAIN MUX & LOGIC
    process(A, B, AluOp, Sum_Unsigned)
    begin
        -- Defaults
        result_final <= (others => '0');
        flag_C       <= '0';
        IsSwap       <= '0';

        case AluOp is 
            when "000" | "110" => -- ADD / SUB
                result_final <= std_logic_vector(Sum_Unsigned(31 downto 0));
                flag_C       <= Sum_Unsigned(32); -- Bit 32 is the Carry Out

            when "001" => -- AND
                result_final <= A and B;

            when "010" => -- NOT A
                result_final <= not A;

            when "011" => -- Pass B (MOV)
                result_final <= B;
            
            when "100" => -- Pass A
                result_final <= A;

            when "111" => -- SWAP
                result_final <= B; -- Result 1 gets B
                IsSwap <= '1';     -- Trigger Result 2 to get A

            when others =>
                result_final <= (others => '0');
        end case;
    end process;

    -- 3. FLAGS & OUTPUTS
    flag_Z <= '1' when result_final = x"00000000" else '0';
    flag_N <= result_final(31); -- MSB is Negative flag

    -- CCR Mapping (C, N, Z, 0)
    CCR <= flag_C & flag_N & flag_Z & '0';
    
    Result   <= result_final;
    Result_2 <= A when IsSwap = '1' else B;

end Behavioral;