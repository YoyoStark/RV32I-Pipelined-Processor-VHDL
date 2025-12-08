library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_memory is
end entity;

architecture behavior of tb_memory is

    -- Parameters for simulation
    constant ADDR_WIDTH : integer := 4;   -- 16 words for test
    constant DATA_WIDTH : integer := 8;   -- 8-bit words

    -- Signals
    signal clk          : std_logic := '0';
    signal reset        : std_logic := '0';
    signal WriteAddress : std_logic_vector(ADDR_WIDTH-1 downto 0) := (others => '0');
    signal ReadAddress  : std_logic_vector(ADDR_WIDTH-1 downto 0) := (others => '0');
    signal Write_data   : std_logic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
    signal Read_data    : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal wr_en        : std_logic := '0';
    signal re_en        : std_logic := '0';

    constant clk_period : time := 10 ns;

begin

    -- Instantiate memory
    uut: entity work.memory
        generic map (
            Address_bits => ADDR_WIDTH,
            Data_width   => DATA_WIDTH
        )
        port map (
            clk          => clk,
            reset        => reset,
            WriteAddress => WriteAddress,
            ReadAddress  => ReadAddress,
            Write_data   => Write_data,
            Read_data    => Read_data,
            wr_en        => wr_en,
            re_en        => re_en
        );

    -- Clock generation
    clk_process : process
    begin
        while true loop
            clk <= '1';
            wait for clk_period/2;
            clk <= '0';
            wait for clk_period/2;
        end loop;
    end process;

    -- Stimulus process
    stim_proc : process
    begin
        -------------------------------------------------------------------
        -- Reset
        -------------------------------------------------------------------
        reset <= '1';
        wait for clk_period*2;
        reset <= '0';
        wait for clk_period;

        -------------------------------------------------------------------
        -- Write sequential data to all addresses
        -------------------------------------------------------------------
        wr_en <= '1';
        re_en <= '0';
        for i in 0 to 15 loop
            WriteAddress <= std_logic_vector(to_unsigned(i, ADDR_WIDTH));
            Write_data <= std_logic_vector(to_unsigned(i*5, DATA_WIDTH));
            wait for clk_period; -- synchronous write at rising edge
        end loop;
        wr_en <= '0';

        -------------------------------------------------------------------
        -- Read sequentially from all addresses
        -------------------------------------------------------------------
        re_en <= '1';
        for i in 0 to 15 loop
            ReadAddress <= std_logic_vector(to_unsigned(i, ADDR_WIDTH));
            wait for clk_period; -- wait for synchronous read
            report "Read addr=" & integer'image(i) &
                   " data=" & integer'image(to_integer(unsigned(Read_data)));
            assert Read_data = std_logic_vector(to_unsigned(i*5, DATA_WIDTH))
                report "Error: read mismatch at address " & integer'image(i) severity error;
        end loop;
        re_en <= '0';

        -------------------------------------------------------------------
        -- Test write disable (memory should not change)
        -------------------------------------------------------------------
        WriteAddress <= "0010";  -- address 2
        Write_data <= x"FF";
        wr_en <= '0';             -- write disabled
        re_en <= '1';
        ReadAddress <= "0010";
        wait for clk_period;
        assert Read_data = std_logic_vector(to_unsigned(10, DATA_WIDTH))
            report "Error: write-disable failed" severity error;

        -------------------------------------------------------------------
        -- Test reset clears memory
        -------------------------------------------------------------------
        reset <= '1';
        wait for clk_period*2;
        reset <= '0';
        ReadAddress <= "0000";
        wait for clk_period;
        assert Read_data = std_logic_vector(to_unsigned(0, DATA_WIDTH))
            report "Error: reset failed" severity error;

        -------------------------------------------------------------------
        -- End simulation
        -------------------------------------------------------------------
        wait;
    end process;

end architecture;
