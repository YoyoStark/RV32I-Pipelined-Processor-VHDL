library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;  -- for to_hstring

entity OneOperand_tb is
end OneOperand_tb;

architecture behavior of OneOperand_tb is
    constant CLK_PERIOD : time := 50 ns;

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';

    signal In_Port  : std_logic_vector(31 downto 0) := (others => '0');
    signal Out_Port : std_logic_vector(31 downto 0);

    -- Register debug outputs
    signal DBG_R0, DBG_R1, DBG_R2, DBG_R3 : std_logic_vector(31 downto 0);
    signal DBG_R4, DBG_R5, DBG_R6, DBG_R7 : std_logic_vector(31 downto 0);

    -- helper function for assertion messages
    function assert_msg(signal_name: string; expected, actual: std_logic_vector(31 downto 0)) return string is
    begin
        return signal_name & " mismatch: expected=" & to_hstring(expected) & ", actual=" & to_hstring(actual);
    end function;

begin
    ----------------------------------------------------------------
    -- Instantiate CPU
    ----------------------------------------------------------------
    DUT: entity work.cpu
        port map(
            clk      => clk,
            reset    => reset,
            In_Port  => In_Port,
            Out_Port => Out_Port,
            DBG_R0   => DBG_R0,
            DBG_R1   => DBG_R1,
            DBG_R2   => DBG_R2,
            DBG_R3   => DBG_R3,
            DBG_R4   => DBG_R4,
            DBG_R5   => DBG_R5,
            DBG_R6   => DBG_R6,
            DBG_R7   => DBG_R7
        );

    ----------------------------------------------------------------
    -- Clock generation
    ----------------------------------------------------------------
    clk_process: process
    begin
        while true loop
            clk <= '0';
            wait for CLK_PERIOD/2;
            clk <= '1';
            wait for CLK_PERIOD/2;
        end loop;
    end process;

    ----------------------------------------------------------------
    -- Test sequence (check registers only)
    ----------------------------------------------------------------
    stim_proc: process
    begin
        -- Reset CPU for 1 cycle
        reset <= '1';
        wait for CLK_PERIOD;
        reset <= '0';
        wait for CLK_PERIOD;

        ----------------------------------------------------------------
        -- NOP (no change)
        ----------------------------------------------------------------
        wait for CLK_PERIOD;
        wait for CLK_PERIOD;
        wait for CLK_PERIOD;

        In_Port <= x"00000005";

        wait for CLK_PERIOD;

        In_Port <= x"0000000A";
       
        wait for CLK_PERIOD;
        ----------------------------------------------------------------
        -- NOT R1
        ----------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R1 = x"FFFFFFFF"
            report assert_msg("R1 after NOT", x"FFFFFFFF", DBG_R1) severity error;

        ----------------------------------------------------------------
        -- INC R1
        ----------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R1 = x"00000000"
            report assert_msg("R1 after INC", x"00000000", DBG_R1) severity error;

        ----------------------------------------------------------------
        -- IN R1
        ----------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R1 = x"00000005"
            report assert_msg("R1 after IN", x"00000005", DBG_R1) severity error;
        ----------------------------------------------------------------
        -- IN R2
        ----------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R2 = x"0000000A"
            report assert_msg("R2 after IN", x"0000000A", DBG_R2) severity error;

        ----------------------------------------------------------------
        -- NOT R2
        ----------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R2 = x"FFFFFFF5"
            report assert_msg("R2 after NOT", x"FFFFFFF5", DBG_R2) severity error;

        ----------------------------------------------------------------
        -- INC R1
        ----------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R1 = x"00000006"
            report assert_msg("R1 after 2nd INC", x"00000006", DBG_R1) severity error;

        ----------------------------------------------------------------
        -- OUT R1
        ----------------------------------------------------------------
        wait for CLK_PERIOD*2;
        assert Out_Port = DBG_R1
            report assert_msg("OUT R1", DBG_R1, Out_Port) severity error;

        ----------------------------------------------------------------
        -- OUT R2
        ----------------------------------------------------------------
        wait for CLK_PERIOD;
        assert Out_Port = DBG_R2
            report assert_msg("OUT R2", DBG_R2, Out_Port) severity error;

        ----------------------------------------------------------------
        -- SETC (we can't check flags yet)
        wait for CLK_PERIOD;

        ----------------------------------------------------------------
        -- INC R2
        ----------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R2 = x"FFFFFFF6"
            report assert_msg("R2 after INC", x"FFFFFFF6", DBG_R2) severity error;

        ----------------------------------------------------------------
        -- OUT R2
        ----------------------------------------------------------------
        wait for CLK_PERIOD*2;
        assert Out_Port = DBG_R2
            report assert_msg("OUT R2 2nd time", DBG_R2, Out_Port) severity error;

        ----------------------------------------------------------------
        -- HLT (simulation stop)
        ----------------------------------------------------------------
        wait for CLK_PERIOD;
        report "Simulation finished successfully" severity note;
        wait;
    end process;

end behavior;