library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.branch_predictor_pkg.all;

entity Branch_Target_Buffer is
    port (
        clk : in std_logic;
        rst : in std_logic;
        pc_fetch   : in  std_logic_vector(31 downto 0);
        target_out : out std_logic_vector(31 downto 0);
        update_en  : in std_logic;
        pc_update  : in std_logic_vector(31 downto 0);
        target_in  : in std_logic_vector(31 downto 0)
    );
end entity Branch_Target_Buffer;

architecture Behavioral of Branch_Target_Buffer is

    type btb_table_t is array (0 to BP_ENTRIES-1)
        of std_logic_vector(31 downto 0);

    signal btb : btb_table_t;

    signal fetch_index  : integer range 0 to BP_ENTRIES-1;
    signal update_index : integer range 0 to BP_ENTRIES-1;

begin

    fetch_index  <= to_integer(unsigned(pc_fetch(7 downto 2)));
    update_index <= to_integer(unsigned(pc_update(7 downto 2)));

    -- FETCH output (combinational)
    target_out <= btb(fetch_index);

    -- UPDATE logic
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                for i in 0 to BP_ENTRIES-1 loop
                    btb(i) <= (others => '0');
                end loop;

            elsif update_en = '1' then
                btb(update_index) <= target_in;
            end if;
        end if;
    end process;

end architecture Behavioral;
