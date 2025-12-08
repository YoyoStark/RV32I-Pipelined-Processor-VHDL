library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity memory is
    generic (
        Address_bits : INTEGER := 18;  
        Data_width   : INTEGER := 32   
    );
    port(
        clk     : in  std_logic;
        reset   : in  std_logic;
        
        WriteAddress : in std_logic_vector(Address_bits - 1 downto 0);
        ReadAddress  : in std_logic_vector(Address_bits - 1 downto 0);
        Write_data   : in std_logic_vector(Data_width - 1 downto 0);
        Read_data    : out std_logic_vector(Data_width - 1 downto 0);

        --control signals
        wr_en   : in  std_logic;  -- write enable
        re_en   : in  std_logic   -- read enable
    );
end entity;

architecture Behavioral of memory is

    type memory_array IS ARRAY (0 TO 2**Address_bits - 1)
        OF STD_LOGIC_VECTOR(Data_width - 1 DOWNTO 0);

    signal memory : memory_array := (OTHERS => (OTHERS => '0'));
    signal read_data_reg : std_logic_vector(Data_width - 1 downto 0);

begin

    --  WRITE PROCESS 
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                memory <= (OTHERS => (OTHERS => '0'));
            else
                if wr_en = '1' then
                    memory(to_integer(unsigned(WriteAddress))) <= Write_data;
                end if;
            end if;
        end if;
    end process;

    --  READ PROCESS 
    process(ReadAddress, re_en, memory, reset)
    begin
        if reset = '1' then
            read_data_reg <= (others => '0');
        elsif re_en = '1' then
            read_data_reg <= memory(to_integer(unsigned(ReadAddress)));
        else
            read_data_reg <= (others => '0');  
        end if;
    end process;

    Read_data <= read_data_reg;

end Behavioral;
