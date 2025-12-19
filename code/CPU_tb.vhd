library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_script_verify is
-- No ports
end tb_script_verify;

architecture Behavioral of tb_script_verify is

    -- UUT Declaration
    component cpu is
    Port ( 
        clk      : in  std_logic;
        reset    : in  std_logic;
        In_Port  : in  std_logic_vector (31 downto 0);
        Out_Port : out std_logic_vector (31 downto 0)
    );
    end component;

    -- Signals
    signal clk      : std_logic := '0';
    signal reset    : std_logic := '0';
    signal In_Port  : std_logic_vector(31 downto 0) := (others => '0');
    signal Out_Port : std_logic_vector(31 downto 0);

    -- Simulation Constants
    constant clk_period : time := 10 ns;

    -- =========================================================
    -- VHDL-2008 SIGNAL SPYING (ALIASES)
    -- =========================================================
    -- These allow us to read the Register File directly!
    -- NOTE: Check paths "Decode_Stage_Inst" and "RF" match your architecture names.
    
    -- Define the array type locally to match the DUT (assuming array of 32-bit vectors)
    type reg_array_t is array (0 to 7) of std_logic_vector(31 downto 0);
    
    -- Create an alias to the internal signal "registers" inside the Register File
    alias internal_regs is << signal .tb_script_verify.uut.Decode_Stage_Inst.RF.registers : reg_array_t >>;

begin

    uut: cpu PORT MAP (
          clk => clk,
          reset => reset,
          In_Port => In_Port,
          Out_Port => Out_Port
        );

    -- Clock Process
    clk_process :process
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;

    -- Stimulus Process
    stim_proc: process
    begin       
        reset <= '1';
        wait for clk_period*2;
        reset <= '0';
        report "Simulation Started. Waiting for .ORG FF offset..." severity note;

        -- 1. Handle .ORG FF (Address 255)
        -- The CPU must run 255 cycles of NOPs before reaching your code.
        wait for clk_period * 255; 
        
        -- Add slight padding to align with Fetch
        wait for clk_period * 2; 

        -- 2. IN R1 (Add 5)
        In_Port <= x"00000005";
        wait for clk_period * 2; -- Hold for fetch/decode

        -- 3. IN R2 (Add 19)
        In_Port <= std_logic_vector(to_unsigned(19, 32)); -- 0x13
        wait for clk_period * 2;

        -- 4. IN R3 (FFFFFFFF)
        In_Port <= x"FFFFFFFF";
        wait for clk_period * 2;

        -- 5. IN R4 (FFFFF320)
        In_Port <= x"FFFFF320";
        wait for clk_period * 2;

        -- 6. Execute Rest of Script
        -- (MOV, ADD, SUB, AND, ADDI, SWAP, ADD, ADD, IADD, AND, HLT)
        -- Approx 12 instructions. We wait 40 cycles to be safe and let pipeline finish.
        wait for clk_period * 40;
        
        report "Execution finished. Checking Registers..." severity note;

        -- =========================================================
        -- ASSERTIONS (Checking Internal Register Values)
        -- =========================================================
        
        -- R1 should be 5
        assert internal_regs(1) = x"00000005"
            report "FAILURE: R1 mismatch. Expected 5, got " & to_hstring(internal_regs(1))
            severity error;
            
        -- R2 should be 5 (After SWAP and ADD R2, R1, R2)
        assert internal_regs(2) = x"00000005"
            report "FAILURE: R2 mismatch. Expected 5, got " & to_hstring(internal_regs(2))
            severity error;

        -- R3 should be 5 (Result of AND R3, R2, R6)
        assert internal_regs(3) = x"00000005"
            report "FAILURE: R3 mismatch. Expected 5, got " & to_hstring(internal_regs(3))
            severity error;

        -- R5 should be FFFFFFFF (From MOV R5, R3)
        assert internal_regs(5) = x"FFFFFFFF"
            report "FAILURE: R5 mismatch. Expected FFFFFFFF, got " & to_hstring(internal_regs(5))
            severity error;

        -- R6 should be 0001001F (Final result of IADD)
        assert internal_regs(6) = x"0001001F"
            report "FAILURE: R6 mismatch. Expected 0001001F, got " & to_hstring(internal_regs(6))
            severity error;

        if (internal_regs(6) = x"0001001F" and internal_regs(3) = x"00000005") then
            report "SUCCESS: All Register Values Match Script Comments!" severity note;
        end if;

        wait;
    end process;

end Behavioral;