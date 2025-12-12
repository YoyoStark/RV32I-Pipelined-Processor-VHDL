library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity memory is
    generic (
        Address_bits : integer := 18;
        Data_width   : integer := 32
    );
    port(
        clk       : in  std_logic;
        reset     : in  std_logic;

        addr      : in  std_logic_vector(Address_bits - 1 downto 0);
        data_in   : in  std_logic_vector(Data_width - 1 downto 0);
        data_out  : out std_logic_vector(Data_width - 1 downto 0);

        wr_en     : in  std_logic;  
        re_en     : in  std_logic  
    );
end entity;

architecture Behavioral of memory is

    type memory_array is array (0 to 2**Address_bits - 1)
        of std_logic_vector(Data_width - 1 downto 0);

    signal mem : memory_array := (others => (others => '0'));
    --signal data_out_reg : std_logic_vector(Data_width - 1 downto 0);

begin

    -- WRITE PROCESS (rising edge only)
    
    write_proc : process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                mem <= (others => (others => '0'));
            elsif wr_en = '1' then
                mem(to_integer(unsigned(addr))) <= data_in;
            end if;
        end if;
    end process;

    -- READ PROCESS 
    read_proc : process(addr, re_en, mem)
    begin
        if re_en = '1' then
            data_out <= mem(to_integer(unsigned(addr)));
        else
            data_out <= (others => '0');  -- output 0 when not reading
        end if;
    end process;



    --data_out <= data_out_reg;

end Behavioral;
