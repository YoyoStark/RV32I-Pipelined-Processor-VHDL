library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity cpu_tb is
    -- Testbench has no ports
end cpu_tb;

architecture behavior of cpu_tb is

    -- Component Declaration for the Unit Under Test (UUT)
    component cpu
    Port ( 
        clk : in  std_logic;
        reset : in  std_logic;
        In_Port: in  std_logic_vector (31 downto 0);
        Out_Port: out  std_logic_vector (31 downto 0)
    );
    end component;

    -- Inputs
    signal clk : std_logic := '0';
    signal reset : std_logic := '0';
    signal In_Port : std_logic_vector(31 downto 0) := (others => '0');

    -- Outputs
    signal Out_Port : std_logic_vector(31 downto 0);

    -- Clock period definitions
    constant clk_period : time := 10 ns;

begin

    -- Instantiate the Unit Under Test (UUT)
    uut: cpu PORT MAP (
        clk => clk,
        reset => reset,
        In_Port => In_Port,
        Out_Port => Out_Port
    );

    -- Clock process definitions
    clk_process :process
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;

    -- Stimulus process
    stim_proc: process
    begin		
        -- 1. Hold Reset state for 100 ns.
        In_Port <= (others => '0'); -- Initialize In_Port
        wait for 100 ns;	

        reset <= '0';
        wait for clk_period * 10;

        -- End of simulation
        assert false report "Simulation Finished" severity failure;
        wait;
    end process;

end behavior;