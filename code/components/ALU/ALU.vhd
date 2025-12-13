library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
    Port ( A : in  STD_LOGIC_VECTOR (31 downto 0);
           B : in  STD_LOGIC_VECTOR (31 downto 0);
           AluOp : in  STD_LOGIC_VECTOR (2 downto 0);
           Result : out STD_LOGIC_VECTOR (31 downto 0);
           Result_2: out STD_LOGIC_VECTOR (31 downto 0);  -- will be used for swap operations
           CCR : out STD_LOGIC_VECTOR (3 downto 0)
    );
end ALU;

architecture YoyoStark of ALU is

    signal adder_a : STD_LOGIC_VECTOR(31 downto 0);
    signal adder_b : STD_LOGIC_VECTOR(31 downto 0);
    signal adder_cin : STD_LOGIC;


    signal adder_sum : STD_LOGIC_VECTOR(31 downto 0);
    signal adder_cout : STD_LOGIC;

    signal result_final : STD_LOGIC_VECTOR(31 downto 0);
    signal carry_out : STD_LOGIC;

    signal IsSwap : STD_LOGIC;

    signal Z,N,C : STD_LOGIC; -- CCR flags


    Component adderN is
        generic (
            N : integer := 32;
            BLOCK_SIZE : integer := 8
        );

        port(
            A, B : IN std_logic_vector(N-1 downto 0);
            cin : IN std_logic;
            cout : OUT std_logic;
            sum : OUT std_logic_vector(N-1 downto 0)
            );

    END COMPONENT;

BEGIN

process (A,B, AluOp)
begin
    adder_a <= (others => '0');
    adder_b <= (others => '0');
    adder_cin <= '0';

    case AluOp is 

        when "000" | "110" =>
            adder_a <= A;
            if AluOp = "000" then
                adder_b <= B;
                adder_cin <= '0';
            else
                adder_b <= NOT B;
                adder_cin <= '1';
            end if;

        when others =>
            adder_a <= (others => '0');
            adder_b <= (others => '0');
            adder_cin <= '0';
    end case;
end process;

Adder32 : adderN
    generic map (N => 32, BLOCK_SIZE => 8)
    port map (
        A => adder_a,
        B => adder_b,
        cin => adder_cin,
        cout => adder_cout,
        sum => adder_sum
    );

process(A, B, AluOp, adder_sum, adder_cout)
begin
    
    result_final <= (others => '0');
    C <= '0';
    IsSwap <= '0';

    case AluOp is 

        when "000" | "110" =>
            result_final <= adder_sum;
            C <= adder_cout;

        when "001" =>
            result_final <= A and B;

        when "010" =>
            result_final <= NOT A;

        when "011" =>
            result_final <=B;
        
        when "100" =>
            result_final <= A;

        when "111" =>
            result_final <= B;
            IsSwap <= '1';

        when others =>
            result_final <= (others => '0');
    end case;

end process;

    Z <= '1' when result_final = X"00000000" else '0';
    N <= result_final(31);

    CCR <= Z & N & C & '0';
    Result <= result_final;
    Result_2 <= A when IsSwap = '1' else B;

end architecture YoyoStark;
