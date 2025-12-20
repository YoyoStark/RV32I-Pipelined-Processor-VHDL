library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;

entity cpu_tb_memory is
end cpu_tb_memory;

architecture behavior of cpu_tb_memory is
    constant CLK_PERIOD : time := 50 ns;

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';

    signal In_Port  : std_logic_vector(31 downto 0) := (others => '0');
    signal Out_Port : std_logic_vector(31 downto 0);

    -- Register debug outputs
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

        ------------------------------------------------------------
        -- IN R2 = 19
        ------------------------------------------------------------
        In_Port <= x"00000019";
        wait for CLK_PERIOD;
        In_Port <= x"FFFFFFFF";
        wait for CLK_PERIOD;
        In_Port <= x"FFFFF320";
        wait for CLK_PERIOD;
        wait for CLK_PERIOD;
        wait for CLK_PERIOD;
        assert DBG_R2 = x"00000019"
            report assert_msg("R2 after IN", x"00000019", DBG_R2)
            severity error;

        ------------------------------------------------------------
        -- IN R3 = FFFFFFFF
        ------------------------------------------------------------
        
        wait for CLK_PERIOD;
        assert DBG_R3 = x"FFFFFFFF"
            report assert_msg("R3 after IN", x"FFFFFFFF", DBG_R3)
            severity error;

        ------------------------------------------------------------
        -- IN R4 = FFFFF320
        ------------------------------------------------------------
        
        wait for CLK_PERIOD;
        assert DBG_R4 = x"FFFFF320"
            report assert_msg("R4 after IN", x"FFFFF320", DBG_R4)
            severity error;

        ------------------------------------------------------------
        -- LDM R1, 5
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R1 = x"00000005"
            report assert_msg("R1 after LDM", x"00000005", DBG_R1)
            severity error;

        ------------------------------------------------------------
        -- PUSH R1 ; PUSH R2 ; POP R1 ; POP R2
        ------------------------------------------------------------
        In_Port <= x"00000010";
        wait for CLK_PERIOD*6;

        assert DBG_R1 = x"00000019"
            report assert_msg("R1 after POP", x"00000019", DBG_R1)
            severity error;
        assert DBG_R2 = x"00000005"
            report assert_msg("R2 after POP", x"00000005", DBG_R2)
            severity error;

        ------------------------------------------------------------
        -- ADD R5, R2, R1  => 1E
        ------------------------------------------------------------
        wait for CLK_PERIOD*2;
        assert DBG_R5 = x"0000001E"
            report assert_msg("R5 after ADD", x"0000001E", DBG_R5)
            severity error;

        ------------------------------------------------------------
        -- IN R5 = 10
        ------------------------------------------------------------
        
        wait for CLK_PERIOD*3;
        assert DBG_R5 = x"00000010"
            report assert_msg("R5 after IN", x"00000010", DBG_R5)
            severity error;

        ------------------------------------------------------------
        -- STD / LDD sequence
        ------------------------------------------------------------
        wait for CLK_PERIOD*4;

        assert DBG_R3 = x"00000019"
            report assert_msg("R3 after LDD", x"00000019", DBG_R3)
            severity error;
        
        wait for CLK_PERIOD;
        assert DBG_R4 = x"00000005"
            report assert_msg("R4 after LDD", x"00000005", DBG_R4)
            severity error;

        ------------------------------------------------------------
        -- ADD R5, R4, R3 => 1E
        ------------------------------------------------------------
        wait for CLK_PERIOD*2;
        assert DBG_R5 = x"0000001E"
            report assert_msg("R5 after ADD 2", x"0000001E", DBG_R5)
            severity error;

        ------------------------------------------------------------
        -- Final load-use hazard chain
        ------------------------------------------------------------
        In_Port <= x"00000010"; -- IN R5
        wait for CLK_PERIOD*5;

        In_Port <= x"00000019"; -- IN R2
        wait for CLK_PERIOD;

        wait for CLK_PERIOD;

        assert DBG_R2 = x"0000001E"
            report assert_msg("R2 final ADD", x"0000001E", DBG_R2)
            severity error;

        ------------------------------------------------------------
        -- STD R4,200(R2)
        ------------------------------------------------------------
        wait for CLK_PERIOD*2;

        ------------------------------------------------------------
        -- LDD R3,201(R5)
        ------------------------------------------------------------
        wait for CLK_PERIOD*2;
        assert DBG_R3 = x"00000019"
            report assert_msg("R3 after LDD 2", x"00000019", DBG_R3)
            severity error;

        ------------------------------------------------------------
        -- LDD R2,200(R3)
        ------------------------------------------------------------
        wait for CLK_PERIOD*2;
        assert DBG_R2 = x"00000005"
            report assert_msg("R2 after LDD", x"00000005", DBG_R2)
            severity error;

        ------------------------------------------------------------
        -- ADD R2, R2, R3 => 1E
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        assert DBG_R2 = x"0000001E"
            report assert_msg("R2 final ADD", x"0000001E", DBG_R2)
            severity error;
        ------------------------------------------------------------
        -- HLT
        ------------------------------------------------------------
        wait for CLK_PERIOD;
        report "Simulation finished successfully" severity note;
        wait;
    end process;

end behavior;