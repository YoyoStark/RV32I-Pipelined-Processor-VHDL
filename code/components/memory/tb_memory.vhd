library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_memory is
end entity;

architecture sim of tb_memory is

    constant Address_bits : integer := 18;
    constant Data_width   : integer := 32;

    -- DUT ports
    signal clk      : std_logic := '0';
    signal reset    : std_logic := '0';

    signal addr     : std_logic_vector(Address_bits - 1 downto 0);
    signal data_in  : std_logic_vector(Data_width - 1 downto 0);
    signal data_out : std_logic_vector(Data_width - 1 downto 0);

    signal rw       : std_logic;  -- 1 = write, 0 = read

begin

    -------------------------------------------------------------------
    -- CLOCK: 10 ns period
    -------------------------------------------------------------------
    clk <= not clk after 5 ns;

    -------------------------------------------------------------------
    -- DUT INSTANTIATION
    -------------------------------------------------------------------
    DUT : entity work.memory
        generic map (
            Address_bits => Address_bits,
            Data_width   => Data_width
        )
        port map (
            clk      => clk,
            reset    => reset,
            addr     => addr,
            data_in  => data_in,
            data_out => data_out,
            rw       => rw
        );

    -------------------------------------------------------------------
    -- STIMULUS
    -------------------------------------------------------------------
    process
    begin
        
        -------------------------------------------------------------------
        -- RESET
        -------------------------------------------------------------------
        reset <= '1';
        addr      <= (others => '0');
        data_in   <= (others => '0');
        rw        <= '0';
        wait for 20 ns;

        reset <= '0';
        wait for 10 ns;

        -------------------------------------------------------------------
        -- WRITE TO ADDRESS 10
        -------------------------------------------------------------------
        addr    <= std_logic_vector(to_unsigned(10, Address_bits));
        data_in <= x"AAAA5555";
        rw      <= '1';  -- WRITE
        wait until rising_edge(clk);

        -------------------------------------------------------------------
        -- WRITE TO ADDRESS 12
        -------------------------------------------------------------------
        addr    <= std_logic_vector(to_unsigned(12, Address_bits));
        data_in <= x"1234ABCD";
        rw      <= '1';  -- WRITE
        wait until rising_edge(clk);

        -------------------------------------------------------------------
        -- READ BACK ADDRESS 10  (dual-edge read)
        -------------------------------------------------------------------
        addr <= std_logic_vector(to_unsigned(10, Address_bits));
        rw   <= '0';

        wait until rising_edge(clk);  -- read happens here
        wait until falling_edge(clk); -- also happens here (latest)

        -------------------------------------------------------------------
        -- READ BACK ADDRESS 12
        -------------------------------------------------------------------
        addr <= std_logic_vector(to_unsigned(12, Address_bits));
        rw   <= '0';

        wait until rising_edge(clk);
        wait until falling_edge(clk);

        -------------------------------------------------------------------
        -- END SIMULATION
        -------------------------------------------------------------------
        wait for 50 ns;
        assert false report "Simulation finished" severity failure;

    end process;

end architecture;
