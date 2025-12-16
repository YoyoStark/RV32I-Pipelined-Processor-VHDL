library ieee;
use ieee.std_logic_1164.all;

package branch_predictor_pkg is

    -- 2-bit saturating counter states
    constant BP_STRONGLY_NOT_TAKEN : std_logic_vector(1 downto 0) := "00";
    constant BP_WEAKLY_NOT_TAKEN   : std_logic_vector(1 downto 0) := "01";
    constant BP_WEAKLY_TAKEN       : std_logic_vector(1 downto 0) := "10";
    constant BP_STRONGLY_TAKEN     : std_logic_vector(1 downto 0) := "11";

    constant BP_ENTRIES : integer := 64; -- or 128, 256

end package;
