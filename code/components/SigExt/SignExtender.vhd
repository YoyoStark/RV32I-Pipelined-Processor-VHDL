library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity SignExtend is
    Port ( 
        Input  : in  STD_LOGIC_VECTOR (15 downto 0);
        Output : out STD_LOGIC_VECTOR (31 downto 0)
    );
end SignExtend;

architecture Behavioral of SignExtend is
begin
    -- Take the 16th bit (Input(15)) and copy it to the upper 16 positions
    Output <= (31 downto 16 => Input(15)) & Input;
end Behavioral;