library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.cpu_pkg.ALL;

entity Pipe_IF_ID is
    Port (
        clk : in  std_logic;
        rst : in  std_logic;
        en : in  std_logic; -- Enable (1 = Normal, 0 = Stall)
        flush : in  std_logic; -- Flush (1 = Bubble, 0 = Normal)
        
        INN : in  t_IF_ID_Pipe;
        OUTT : out t_IF_ID_Pipe
    );
end Pipe_IF_ID;

architecture Behavioral of Pipe_IF_ID is
begin
    process(clk, rst)
    begin
        if rst = '1' then
            Output <= C_IF_ID_RESET;
        elsif rising_edge(clk) then
            if flush = '1' then
                Output <= C_IF_ID_RESET;
            elsif en = '1' then
                Output <= Input;
            end if;
            -- If en = '0', Stall
        end if;
    end process;
end Behavioral;