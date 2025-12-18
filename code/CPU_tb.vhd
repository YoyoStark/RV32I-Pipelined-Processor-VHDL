library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_CPU is
end entity;

architecture Behavioral of tb_CPU is

    constant CLK_PERIOD : time := 10 ns;

    -- Top-level signals
    signal clk_tb      : std_logic := '0';
    signal rst_tb      : std_logic := '1';
    signal in_port_tb  : std_logic_vector(31 downto 0) := (others => '0');
    signal out_port_tb : std_logic_vector(31 downto 0);

    -- Internal CPU signals (must be exposed for verification)
    signal R1_reg      : std_logic_vector(31 downto 0);
    signal R2_reg      : std_logic_vector(31 downto 0);
    signal C_flag      : std_logic;
    signal N_flag      : std_logic;
    signal Z_flag      : std_logic;

begin

    -- Clock generation

    clk_process : process
    begin
        while true loop
            clk_tb <= '0';
            wait for CLK_PERIOD/2;
            clk_tb <= '1';
            wait for CLK_PERIOD/2;
        end loop;
    end process;

    
    -- Instantiate CPU
    
    UUT: entity work.CPU
        port map(
            clk      => clk_tb,
            reset      => rst_tb,
            In_Port  => in_port_tb,
            Out_Port => out_port_tb
        );

    
    -- Assertions after instructions
    
    stim_proc: process
    begin
        -- Reset
        rst_tb <= '1';
        wait for 2*CLK_PERIOD;
        rst_tb <= '0';
        wait for 2*CLK_PERIOD;

        -- Instruction 2: NOT R1
        wait for CLK_PERIOD; -- adjust if pipelined
        assert R1_reg = x"FFFFFFFF" report "Error: NOT R1 failed" severity error;
        assert N_flag = '1' report "Error: N flag after NOT R1" severity error;
        assert Z_flag = '0' report "Error: Z flag after NOT R1" severity error;

        -- Instruction 3: INC R1
        wait for CLK_PERIOD;
        assert R1_reg = x"00000000" report "Error: INC R1 failed" severity error;
        assert C_flag = '1' report "Error: C flag after INC R1" severity error;
        assert N_flag = '0' report "Error: N flag after INC R1" severity error;
        assert Z_flag = '1' report "Error: Z flag after INC R1" severity error;

        -- Instruction 4: IN R1 (5)
        wait for CLK_PERIOD;
        assert R1_reg = x"00000005" report "Error: IN R1 failed" severity error;

        -- Instruction 5: IN R2 (10)
        wait for CLK_PERIOD;
        assert R2_reg = x"0000000A" report "Error: IN R2 failed" severity error;

        -- Instruction 6: NOT R2
        wait for CLK_PERIOD;
        assert R2_reg = x"FFFFFFF5" report "Error: NOT R2 failed" severity error;
        assert N_flag = '1' report "Error: N flag after NOT R2" severity error;

        -- Instruction 7: INC R1
        wait for CLK_PERIOD;
        assert R1_reg = x"00000006" report "Error: INC R1 failed" severity error;

        -- Instruction 8: OUT R1
        wait for CLK_PERIOD;
        assert out_port_tb = x"00000006" report "Error: OUT R1 failed" severity error;

        -- Instruction 9: OUT R2
        wait for CLK_PERIOD;
        assert out_port_tb = x"FFFFFFF5" report "Error: OUT R2 failed" severity error;

        -- Instruction 10: SETC
        wait for CLK_PERIOD;
        assert C_flag = '1' report "Error: SETC failed" severity error;

        -- Instruction 11: INC R2
        wait for CLK_PERIOD;
        assert R2_reg = x"FFFFFFF6" report "Error: INC R2 failed" severity error;
        assert N_flag = '1' report "Error: N flag after INC R2" severity error;

        -- Instruction 12: OUT R2
        wait for CLK_PERIOD;
        assert out_port_tb = x"FFFFFFF6" report "Error: OUT R2 failed" severity error;

        wait;
    end process;

end architecture Behavioral;
