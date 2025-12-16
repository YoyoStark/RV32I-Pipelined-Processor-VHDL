library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.branch_predictor_pkg.all;

entity Branch_Predictor is
    port (
        clk : in std_logic;
        rst : in std_logic;
        pc_fetch : in  std_logic_vector(31 downto 0);
        predict_taken : out std_logic;
        update_en : in std_logic;
        pc_update : in std_logic_vector(31 downto 0);
        actual_taken : in std_logic
    );
end entity Branch_Predictor;

architecture Behavioral of Branch_Predictor is

    type bp_table_t is array (0 to BP_ENTRIES-1)
        of std_logic_vector(1 downto 0);

    signal bp_table : bp_table_t;

    signal fetch_index  : integer range 0 to BP_ENTRIES-1;
    signal update_index : integer range 0 to BP_ENTRIES-1;

begin

    -- Indexing (word-aligned PC)
    fetch_index  <= to_integer(unsigned(pc_fetch(7 downto 2)));
    update_index <= to_integer(unsigned(pc_update(7 downto 2)));

    -- Prediction logic (combinational)
    predict_taken <= bp_table(fetch_index)(1);

    -- Update logic (sequential)
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                for i in 0 to BP_ENTRIES-1 loop
                    bp_table(i) <= BP_WEAKLY_NOT_TAKEN;
                end loop;

            elsif update_en = '1' then
                case bp_table(update_index) is

                    when BP_STRONGLY_NOT_TAKEN =>
                        if actual_taken = '1' then
                            bp_table(update_index) <= BP_WEAKLY_NOT_TAKEN;
                        end if;

                    when BP_WEAKLY_NOT_TAKEN =>
                        if actual_taken = '1' then
                            bp_table(update_index) <= BP_WEAKLY_TAKEN;
                        else
                            bp_table(update_index) <= BP_STRONGLY_NOT_TAKEN;
                        end if;

                    when BP_WEAKLY_TAKEN =>
                        if actual_taken = '1' then
                            bp_table(update_index) <= BP_STRONGLY_TAKEN;
                        else
                            bp_table(update_index) <= BP_WEAKLY_NOT_TAKEN;
                        end if;

                    when BP_STRONGLY_TAKEN =>
                        if actual_taken = '0' then
                            bp_table(update_index) <= BP_WEAKLY_TAKEN;
                        end if;

                    when others =>
                        bp_table(update_index) <= BP_WEAKLY_NOT_TAKEN;

                end case;
            end if;
        end if;
    end process;

end Behavioral;
