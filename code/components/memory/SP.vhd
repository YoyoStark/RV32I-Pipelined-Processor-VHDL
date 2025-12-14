library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity StackPointer is
    generic (
        DATA_WIDTH : integer := 32;
        INIT_VAL   : std_logic_vector(31 downto 0) := x"AAAAAAAA" 
    );
    Port ( 
        clk : in  STD_LOGIC;
        rst : in  STD_LOGIC;
        SP_Write : in  STD_LOGIC; 
        New_Sp : in  STD_LOGIC_VECTOR (DATA_WIDTH-1 downto 0); -- New SP Value
        Current_Sp : out STD_LOGIC_VECTOR (DATA_WIDTH-1 downto 0)  -- Current SP Value
    );
end StackPointer;

architecture sp of StackPointer is
    signal sp_reg : std_logic_vector(DATA_WIDTH-1 downto 0) := INIT_VAL;
begin

    process(clk, rst)
    begin
        if rst = '1' then
            sp_reg <= INIT_VAL; -- Reset value

        elsif rising_edge(clk) then
            if SP_Write = '1' then
                sp_reg <= New_Sp;
            end if;
        end if;
    end process;

    Current_Sp <= sp_reg;

end sp;