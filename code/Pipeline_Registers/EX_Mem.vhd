library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.cpu_pkg.ALL;

entity Pipe_EX_MEM is
    Port (
        clk : in  std_logic;
        rst : in  std_logic;
        en : in  std_logic; 
        flush : in  std_logic;
        
        INN : in  t_EX_MEM_Pipe;
        OUTT : out t_EX_MEM_Pipe
    );
end Pipe_EX_MEM;

architecture EX_MEM of Pipe_EX_MEM is
begin
    process(clk, rst)
    begin
        if rst = '1' then
            OUTT <= C_EX_MEM_RESET;
        elsif rising_edge(clk) then
            if flush = '1' then
                -- When flushing , we insert a bubble
                OUTT <= C_EX_MEM_RESET;
            elsif en = '1' then
                OUTT <= INN;
            end if;
        end if;
    end process;
end EX_MEM;