LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY tb_register_file IS
END tb_register_file;

ARCHITECTURE behavior OF tb_register_file IS

    -- Constants
    CONSTANT DATA_WIDTH : INTEGER := 32;
    CONSTANT REG_NUM    : INTEGER := 8;
    CONSTANT CLK_PERIOD : TIME := 10 ns;
    CONSTANT ZERO_DATA : STD_LOGIC_VECTOR(DATA_WIDTH-1 DOWNTO 0) := (others => '0');

    -- DUT signals
    SIGNAL clk, rst     : STD_LOGIC := '0';

    SIGNAL WrEn1, WrEn2 : STD_LOGIC := '0';
    SIGNAL WrAddr1, WrAddr2 : STD_LOGIC_VECTOR(2 DOWNTO 0) := (others => '0');
    SIGNAL WrData1, WrData2 : STD_LOGIC_VECTOR(DATA_WIDTH-1 DOWNTO 0) := (others => '0');

    SIGNAL RdAddr1, RdAddr2 : STD_LOGIC_VECTOR(2 DOWNTO 0) := (others => '0');
    SIGNAL RdData1, RdData2 : STD_LOGIC_VECTOR(DATA_WIDTH-1 DOWNTO 0);

BEGIN

    --------------------------------------------------------------------
    -- DUT Instantiation
    --------------------------------------------------------------------
    DUT : ENTITY work.register_file
        GENERIC MAP (
            Data_width => DATA_WIDTH,
            Reg_number => REG_NUM
        )
        PORT MAP (
            clk      => clk,
            rst      => rst,
            WrEn1    => WrEn1,
            WrEn2    => WrEn2,
            WrAddr1 => WrAddr1,
            WrAddr2 => WrAddr2,
            WrData1 => WrData1,
            WrData2 => WrData2,
            RdAddr1 => RdAddr1,
            RdAddr2 => RdAddr2,
            RdData1 => RdData1,
            RdData2 => RdData2
        );

    --------------------------------------------------------------------
    -- Clock Generation
    --------------------------------------------------------------------
    clk_process : PROCESS
    BEGIN
        WHILE TRUE LOOP
            clk <= '0';
            WAIT FOR CLK_PERIOD/2;
            clk <= '1';
            WAIT FOR CLK_PERIOD/2;
        END LOOP;
    END PROCESS;

    --------------------------------------------------------------------
    -- Stimulus Process
    --------------------------------------------------------------------
    stim_proc : PROCESS
    BEGIN

        ----------------------------------------------------------------
        -- Reset
        ----------------------------------------------------------------
        rst <= '1';
        WAIT FOR 2*CLK_PERIOD;
        rst <= '0';
        WAIT FOR CLK_PERIOD;

        -- Check reset
        RdAddr1 <= "000";
        WAIT FOR 1 ns;
        ASSERT RdData1 = ZERO_DATA
            REPORT "Reset failed: R0 not zero"
            SEVERITY ERROR;

        ----------------------------------------------------------------
        -- Test 1: Single write, single read
        ----------------------------------------------------------------
        WrEn1    <= '1';
        WrAddr1 <= "001"; -- R1
        WrData1 <= x"AAAAAAAA";
        WAIT FOR CLK_PERIOD;

        WrEn1 <= '0';

        RdAddr1 <= "001";
        WAIT FOR 1 ns;
        ASSERT RdData1 = x"AAAAAAAA"
            REPORT "Single write/read failed"
            SEVERITY ERROR;

        ----------------------------------------------------------------
        -- Test 2: Two simultaneous writes
        ----------------------------------------------------------------
        WrEn1    <= '1';
        WrAddr1 <= "010"; -- R2
        WrData1 <= x"11111111";

        WrEn2    <= '1';
        WrAddr2 <= "011"; -- R3
        WrData2 <= x"22222222";

        WAIT FOR CLK_PERIOD;

        WrEn1 <= '0';
        WrEn2 <= '0';

        RdAddr1 <= "010";
        RdAddr2 <= "011";
        WAIT FOR 1 ns;

        ASSERT RdData1 = x"11111111"
            REPORT "Dual write failed on R2"
            SEVERITY ERROR;

        ASSERT RdData2 = x"22222222"
            REPORT "Dual write failed on R3"
            SEVERITY ERROR;

        ----------------------------------------------------------------
        -- Test 3: Write both ports to same register
        ----------------------------------------------------------------
        WrEn1    <= '1';
        WrAddr1 <= "100"; -- R4
        WrData1 <= x"33333333";

        WrEn2    <= '1';
        WrAddr2 <= "100"; -- R4
        WrData2 <= x"44444444";

        WAIT FOR CLK_PERIOD;

        WrEn1 <= '0';
        WrEn2 <= '0';

        RdAddr1 <= "100";
        WAIT FOR 1 ns;

        ASSERT RdData1 = x"44444444"
            REPORT "Write priority error (WrEn2 should win)"
            SEVERITY ERROR;

        ----------------------------------------------------------------
        -- Test 4: Read-after-write in same cycle (async read)
        ----------------------------------------------------------------
        WrEn1    <= '1';
        WrAddr1 <= "101"; -- R5
        WrData1 <= x"55555555";

        RdAddr1 <= "101";
        WAIT FOR CLK_PERIOD;

        WrEn1 <= '0';
        WAIT FOR 1 ns;

        ASSERT RdData1 = x"55555555"
            REPORT "Read-after-write failed"
            SEVERITY ERROR;

        ----------------------------------------------------------------
        -- End simulation
        ----------------------------------------------------------------
        REPORT "REGISTER FILE TEST PASSED SUCCESSFULLY" SEVERITY NOTE;
        WAIT;
    END PROCESS;

END behavior;
