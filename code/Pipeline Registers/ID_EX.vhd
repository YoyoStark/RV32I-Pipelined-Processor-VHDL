library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.cpu_pkg.ALL;

entity Pipe_ID_EX is
    Port (
        clk : in  std_logic;
        rst : in  std_logic;
        en : in  std_logic; 
        flush : in  std_logic;
        
        INN : in  t_ID_EX_Pipe;
        OUTT : out t_ID_EX_Pipe
    );
end Pipe_ID_EX;

architecture ID_EX of Pipe_ID_EX is
begin
    process(clk, rst)
    begin
        if rst = '1' then
            OUTT <= C_ID_EX_RESET;
        elsif rising_edge(clk) then
            if flush = '1' then
                -- When flushing (e.g., branch mispredict), we insert a bubble
                OUTT <= C_ID_EX_RESET;
            elsif en = '1' then
                OUTT <= INN;
            end if;
        end if;
    end process;
end ID_EX;