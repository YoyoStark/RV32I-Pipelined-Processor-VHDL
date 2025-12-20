library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;

entity cpu_tb_basic is
end cpu_tb_basic;

architecture behavior of cpu_tb_basic is
    constant CLK_PERIOD : time := 50 ns;

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';

    signal In_Port  : std_logic_vector(31 downto 0) := (others => '0');
    signal Out_Port : std_logic_vector(31 downto 0);

    -- Debug registers
    signal DBG_R0, DBG_R1, DBG_R2, DBG_R3 : std_logic_vector(31 downto 0);
    signal DBG_R4, DBG_R5, DBG_R6, DBG_R7 : std_logic_vector(31 downto 0);

    function assert_msg(
        signal_name : string;
        expected, actual : std_logic_vector(31 downto 0)
    ) return string is
    begin
        return signal_name & " mismatch: expected="
               & to_hstring(expected) & ", actual="
               & to_hstring(actual);
    end function;

begin
    ----------------------------------------------------------------
    -- DUT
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
    -- Clock
    ----------------------------------------------------------------
    clk_process : process
    begin
        while true loop
            clk <= '0'; wait for CLK_PERIOD/2;
            clk <= '1'; wait for CLK_PERIOD/2;
        end loop;
    end process;

    ----------------------------------------------------------------
    -- Test sequence
    ----------------------------------------------------------------
    stim_proc : process
    begin
        ------------------------------------------------------------
        -- RESET
        ------------------------------------------------------------
        reset <= '1';
        wait for CLK_PERIOD;
        reset <= '0';
        wait for CLK_PERIOD;
        In_Port <= x"FFFFFFFF";

        ------------------------------------------------------------
        -- LDM R0, 1
        ------------------------------------------------------------
        wait for CLK_PERIOD*5;
        assert DBG_R0 = x"00000001"
            report assert_msg("R0 after LDM", x"00000001", DBG_R0)
            severity error;

        ------------------------------------------------------------
        -- LDM R1, AAAA
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R1 = x"0000AAAA"
            report assert_msg("R1 after LDM", x"0000AAAA", DBG_R1)
            severity error;

        ------------------------------------------------------------
        -- LDM R2, FFFF
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R2 = x"0000FFFF"
            report assert_msg("R2 after LDM", x"0000FFFF", DBG_R2)
            severity error;

        ------------------------------------------------------------
        -- INC R0
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R0 = x"00000002"
            report assert_msg("R0 after INC", x"00000002", DBG_R0)
            severity error;

        ------------------------------------------------------------
        -- MOV R1, R4
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R4 = x"0000AAAA"
            report assert_msg("R4 after MOV", x"0000AAAA", DBG_R4)
            severity error;

        ------------------------------------------------------------
        -- NOT R1
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R1 = x"FFFF5555"
            report assert_msg("R1 after NOT", x"FFFF5555", DBG_R1)
            severity error;

        ------------------------------------------------------------
        -- MOV R0, R3
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R3 = x"00000002"
            report assert_msg("R3 after MOV", x"00000002", DBG_R3)
            severity error;

        ------------------------------------------------------------
        -- IN R0 = FFFFFFFF
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R0 = x"FFFFFFFF"
            report assert_msg("R0 after IN", x"FFFFFFFF", DBG_R0)
            severity error;

        ------------------------------------------------------------
        -- OUT R0
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert Out_Port = x"FFFFFFFF"
            report assert_msg("OUT R0", x"FFFFFFFF", Out_Port)
            severity error;

        ------------------------------------------------------------
        -- AND R5, R1, R0
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R5 = x"FFFF5555"
            report assert_msg("R5 after AND", x"FFFF5555", DBG_R5)
            severity error;

        ------------------------------------------------------------
        -- MOV R0, R6
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R6 = x"FFFFFFFF"
            report assert_msg("R6 after MOV", x"FFFFFFFF", DBG_R6)
            severity error;

        ------------------------------------------------------------
        -- NOT R6
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R6 = x"00000000"
            report assert_msg("R6 after NOT", x"00000000", DBG_R6)
            severity error;

        ------------------------------------------------------------
        -- INC R0
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R0 = x"00000000"
            report assert_msg("R0 after final INC", x"00000000", DBG_R0)
            severity error;

        ------------------------------------------------------------
        -- HLT
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        report "Simulation finished successfully" severity note;
        wait;
    end process;

end behavior;