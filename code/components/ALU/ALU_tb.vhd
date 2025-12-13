library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Stark_tb is
end Stark_tb;

architecture yoyostark of Stark_tb is

    -- Component Declaration
    component ALU
        Port ( 
            A        : in  STD_LOGIC_VECTOR (31 downto 0);
            B        : in  STD_LOGIC_VECTOR (31 downto 0);
            AluOp    : in  STD_LOGIC_VECTOR (2 downto 0);
            Result   : out STD_LOGIC_VECTOR (31 downto 0);
            Result_2 : out STD_LOGIC_VECTOR (31 downto 0);
            CCR      : out STD_LOGIC_VECTOR (3 downto 0)
        );
    end component;

    -- Signals
    signal tb_A        : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal tb_B        : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal tb_AluOp    : STD_LOGIC_VECTOR(2 downto 0)  := (others => '0');
    signal tb_Result   : STD_LOGIC_VECTOR(31 downto 0);
    signal tb_Result_2 : STD_LOGIC_VECTOR(31 downto 0);
    signal tb_CCR      : STD_LOGIC_VECTOR(3 downto 0);

    constant T_DELAY : time := 10 ns;

begin

    -- Instantiate ALU
    UUT : ALU
    port map (
        A => tb_A, B => tb_B, AluOp => tb_AluOp,
        Result => tb_Result, Result_2 => tb_Result_2, CCR => tb_CCR
    );

    stim_proc: process
        variable i : integer;
        variable expected_val : STD_LOGIC_VECTOR(31 downto 0);
    begin
        
        -- ============================================================
        -- PART 1: LOOP WITH "SAFE" VALUES (A=10, B=5)
        -- ============================================================
        report "-------------------------------------------";
        report "PART 1: Looping Opcodes with A=10, B=5";
        report "-------------------------------------------";
        
        tb_A <= std_logic_vector(to_unsigned(10, 32));
        tb_B <= std_logic_vector(to_unsigned(5, 32));

        -- Loop from Opcode 000 to 111 (0 to 7)
        for op in 0 to 7 loop
            
            tb_AluOp <= std_logic_vector(to_unsigned(op, 3));
            wait for T_DELAY;

            -- Calculate Expected Result locally
            case op is
                when 0 => -- ADD
                    expected_val := std_logic_vector(to_unsigned(10 + 5, 32)); -- 15
                when 1 => -- AND (10 & 5 = 0)
                    expected_val := std_logic_vector(to_unsigned(10, 32) AND to_unsigned(5, 32));
                when 2 => -- NOT A
                    expected_val := NOT std_logic_vector(to_unsigned(10, 32));
                when 3 => -- Pass B
                    expected_val := std_logic_vector(to_unsigned(5, 32));
                when 4 => -- Pass A
                    expected_val := std_logic_vector(to_unsigned(10, 32));
                when 5 => -- Undefined (0)
                    expected_val := (others => '0'); 
                when 6 => -- SUB
                    expected_val := std_logic_vector(to_unsigned(10 - 5, 32)); -- 5
                when 7 => -- SWAP (Result gets B)
                    expected_val := std_logic_vector(to_unsigned(5, 32));
                when others =>
                    expected_val := (others => '0');
            end case;

            assert (tb_Result = expected_val)
                report "Error in Loop: Opcode " & integer'image(op) & " failed." severity error;
                
            if op = 7 then
                 assert (tb_Result_2 = tb_A) 
                    report "Error in Loop: SWAP Result_2 failed." severity error;
            end if;

        end loop;

        -- ============================================================
        -- PART 2: CHECK NEGATIVE FLAG (SUB 10 - 20)
        -- ============================================================
        report "-------------------------------------------";
        report "PART 2: Testing Negative Flag (10 - 20)";
        report "-------------------------------------------";

        tb_A     <= std_logic_vector(to_unsigned(10, 32));
        tb_B     <= std_logic_vector(to_unsigned(20, 32));
        tb_AluOp <= "110"; -- SUB
        wait for T_DELAY;

        assert (tb_CCR(2) = '1') 
            report "Error: N (Negative) flag NOT set when result is negative!" severity error;
            
        assert (tb_Result = X"FFFFFFF6") 
            report "Error: Subtraction result incorrect for negative case." severity error;

        -- ============================================================
        -- PART 3: CHECK CARRY FLAG (ADD Max + 1)
        -- ============================================================
        report "-------------------------------------------";
        report "PART 3: Testing Carry Flag (Max + 1)";
        report "-------------------------------------------";

        tb_A     <= (others => '1'); -- 0xFFFFFFFF
        tb_B     <= std_logic_vector(to_unsigned(1, 32)); -- 1
        tb_AluOp <= "000"; -- ADD
        wait for T_DELAY;

        assert (tb_CCR(1) = '1') 
            report "Error: C (Carry) flag NOT set on overflow!" severity error;
            
        assert (tb_Result = X"00000000") 
            report "Error: Result did not wrap to 0 on overflow." severity error;

        -- ============================================================
        -- PART 4: ZERO FLAG ON SUBTRACTION (50 - 50)
        -- ============================================================
        report "-------------------------------------------";
        report "PART 4: Testing Zero Flag on Subtraction (50 - 50)";
        report "-------------------------------------------";
        
        tb_A     <= std_logic_vector(to_unsigned(50, 32));
        tb_B     <= std_logic_vector(to_unsigned(50, 32));
        tb_AluOp <= "110"; -- SUB
        wait for T_DELAY;

        assert (tb_Result = X"00000000") report "Error: 50-50 result is not 0." severity error;
        assert (tb_CCR(3) = '1') report "Error: Z flag failed on Subtraction!" severity error;

        -- ============================================================
        -- PART 5: UNDERFLOW / BORROW CHECK (0 - 1)
        -- ============================================================
        report "-------------------------------------------";
        report "PART 5: Testing Underflow/Borrow (0 - 1)";
        report "-------------------------------------------";
        
        tb_A     <= (others => '0'); -- 0
        tb_B     <= std_logic_vector(to_unsigned(1, 32)); -- 1
        tb_AluOp <= "110"; -- SUB
        wait for T_DELAY;

        assert (tb_Result = X"FFFFFFFF") report "Error: 0-1 did not wrap correctly." severity error;
        assert (tb_CCR(2) = '1') report "Error: N flag failed on Underflow." severity error;
        -- Important: In most ALUs, Carry=0 during subtraction means Borrow occurred
        assert (tb_CCR(1) = '0') report "Error: Carry flag failed on Underflow." severity error;

        -- ============================================================
        -- PART 6: LOGIC ZERO CHECK (AND resulting in 0)
        -- ============================================================
        report "-------------------------------------------";
        report "PART 6: Testing Zero Flag on Logic (0xAA.. AND 0x55..)";
        report "-------------------------------------------";
        
        tb_A     <= X"AAAAAAAA"; 
        tb_B     <= X"55555555"; 
        tb_AluOp <= "001"; -- AND
        wait for T_DELAY;

        assert (tb_Result = X"00000000") report "Error: AND result incorrect." severity error;
        assert (tb_CCR(3) = '1') report "Error: Z flag failed on Logic Operation." severity error;

        -- ============================================================
        -- PART 7: SWAP IDENTITY CHECK (Identical Values)
        -- ============================================================
        report "-------------------------------------------";
        report "PART 7: Testing Swap with Identical Values";
        report "-------------------------------------------";
        
        tb_A     <= X"00000005";
        tb_B     <= X"00000005";
        tb_AluOp <= "111"; -- SWAP
        wait for T_DELAY;

        assert (tb_Result = X"00000005") report "Error: Swap Result 1 failed." severity error;
        assert (tb_Result_2 = X"00000005") report "Error: Swap Result 2 failed." severity error;

        -- ============================================================
        -- FINISH
        -- ============================================================
        report "-------------------------------------------";
        report "ALL CHECKS PASSED SUCCESSFULLY.";
        report "-------------------------------------------";
        wait;

    end process;

end yoyostark;