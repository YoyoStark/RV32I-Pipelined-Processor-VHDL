library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
    Port ( A : in  STD_LOGIC_VECTOR (31 downto 0);
           B : in  STD_LOGIC_VECTOR (31 downto 0);
           AluOp : in  STD_LOGIC_VECTOR (2 downto 0);
           AluSrc : in  STD_LOGIC_VECTOR (1 downto 0);
           AluClk : in  STD_LOGIC;
           reset : in  STD_LOGIC;
           Result : out STD_LOGIC_VECTOR (31 downto 0);
           Z,N,C,Ovf : out STD_LOGIC);

end ALU;

architecture Behavioral of ALU is

 process(AluClk, reset)
    begin
    if reset = '1' then
        Result <= (others => '0');
        Z <= '0';
        N <= '0';
        C <= '0';
        Ovf <= '0';
    elsif rising_edge(AluClk) then
