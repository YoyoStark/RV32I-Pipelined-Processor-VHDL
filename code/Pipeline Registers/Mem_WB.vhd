library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.cpu_pkg.ALL;

 entity Pipe_Mem_WB is
     Port (
         clk : in  std_logic;
         rst : in  std_logic;
         en : in  std_logic; 
--       flush : in  std_logic; deh a5er stage msh 7tag flush
         
         INN : in  t_Mem_WB_Pipe;
         OUTT : out t_Mem_WB_Pipe
     );
 end Pipe_Mem_WB;

architecture MEM_WB of Pipe_Mem_WB is
begin
    process(clk, rst)
    begin
        if rst = '1' then
            Output <= C_MEM_WB_RESET;
        elsif rising_edge(clk) then
            if en = '1' then
                Output <= Input;
            end if;
        end if;
    end process;
end MEM_WB;