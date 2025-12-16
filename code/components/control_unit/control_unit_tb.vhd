library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_pkg.all;

entity Control_Unit_TB is
end Control_Unit_TB;

architecture tb_behavior of Control_Unit_TB is

    -- Component declaration
    component Control_Unit is
        Port ( opcode : in  STD_LOGIC_VECTOR (9 downto 0);
                reset : in std_logic;
                control_flags : out t_Control_Flags
        );
    end component;

    -- Testbench signals
    signal opcode       : std_logic_vector(9 downto 0);
    signal reset        : std_logic;
    signal control_flags : t_Control_Flags;

    -- Helper function to convert integer to std_logic
    function to_sl(val : integer) return std_logic is
    begin
        if val /= 0 then
            return '1';
        else
            return '0';
        end if;
    end function;

    -- Helper function to convert integer to 2-bit vector
    function to_slv2(val : integer) return std_logic_vector is
    begin
        return std_logic_vector(to_unsigned(val, 2));
    end function;

    -- Helper function to convert integer to 3-bit vector
    function to_slv3(val : integer) return std_logic_vector is
    begin
        return std_logic_vector(to_unsigned(val, 3));
    end function;

begin

    -- Instantiate Control Unit
    uut: Control_Unit
        port map (
            opcode => opcode,
            reset => reset,
            control_flags => control_flags
        );

    -- Testbench process
    tb_process: process
        variable pass_count : integer := 0;
        variable fail_count : integer := 0;
    begin
        -- Reset
        reset <= '1';
        opcode <= (others => '0');
        wait for 10 ns;
        reset <= '0';
        wait for 10 ns;

        -- Test 1: NOP (0b1000000101)
        opcode <= "1000000101";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "NOP: RegWrite failed" severity error;
        assert control_flags.MemRead = '0' report "NOP: MemRead failed" severity error;
        assert control_flags.MemWrite = '0' report "NOP: MemWrite failed" severity error;
        assert control_flags.SP_Write = '0' report "NOP: SP_Write failed" severity error;
        assert control_flags.Flag_Write = '0' report "NOP: Flag_Write failed" severity error;
        assert control_flags.RegDst = '0' report "NOP: RegDst failed" severity error;
        assert control_flags.AddrSrc = '0' report "NOP: AddrSrc failed" severity error;
        assert control_flags.Branch = "00" report "NOP: Branch failed" severity error;
        assert control_flags.Jump_Mem = '0' report "NOP: Jump_Mem failed" severity error;
        assert control_flags.Jump_Imm = '0' report "NOP: Jump_Imm failed" severity error;
        assert control_flags.ALUSrc = "10" report "NOP: ALUSrc failed" severity error;
        assert control_flags.MemtoReg = "00" report "NOP: MemtoReg failed" severity error;
        assert control_flags.AluOp = "101" report "NOP: ALUOp failed" severity error;
        assert control_flags.Out_Write = '0' report "NOP: Out_Write failed" severity error;
        report "NOP: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 2: HLT (0b0000000110)
        opcode <= "0000000110";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "HLT: RegWrite failed" severity error;
        assert control_flags.MemRead = '0' report "HLT: MemRead failed" severity error;
        assert control_flags.MemWrite = '0' report "HLT: MemWrite failed" severity error;
        assert control_flags.AluOp = "110" report "HLT: ALUOp failed" severity error;
        assert control_flags.Out_Write = '0' report "HLT: Out_Write failed" severity error;
        report "HLT: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 3: SETC (0b0000000101)
        opcode <= "0000000101";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "SETC: RegWrite failed" severity error;
        assert control_flags.Flag_Write = '1' report "SETC: Flag_Write failed" severity error;
        assert control_flags.AluOp = "101" report "SETC: ALUOp failed" severity error;
        report "SETC: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 4: NOT (0b0000001010)
        opcode <= "0000001010";
        wait for 10 ns;
        assert control_flags.RegWrite = '1' report "NOT: RegWrite failed" severity error;
        assert control_flags.MemRead = '0' report "NOT: MemRead failed" severity error;
        assert control_flags.Flag_Write = '1' report "NOT: Flag_Write failed" severity error;
        assert control_flags.AluOp = "010" report "NOT: ALUOp failed" severity error;
        assert control_flags.ALUSrc = "00" report "NOT: ALUSrc failed" severity error;
        assert control_flags.RegDst = '1' report "NOT: RegDst failed" severity error;
        assert control_flags.MemtoReg = "00" report "NOT: MemtoReg failed" severity error;
        report "NOT: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 5: INC (0b1000001000)
        opcode <= "1000001000";
        wait for 10 ns;
        assert control_flags.RegWrite = '1' report "INC: RegWrite failed" severity error;
        assert control_flags.Flag_Write = '1' report "INC: Flag_Write failed" severity error;
        assert control_flags.AluOp = "000" report "INC: ALUOp failed" severity error;
        assert control_flags.ALUSrc = "10" report "INC: ALUSrc failed" severity error;
        assert control_flags.RegDst = '1' report "INC: RegDst failed" severity error;
        assert control_flags.Out_Write = '0' report "INC: Out_Write failed" severity error;
        report "INC: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 6: OUT (0b0000000100)
        opcode <= "0000000100";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "OUT: RegWrite failed" severity error;
        assert control_flags.MemRead = '0' report "OUT: MemRead failed" severity error;
        assert control_flags.AluOp = "100" report "OUT: ALUOp failed" severity error;
        assert control_flags.ALUSrc = "00" report "OUT: ALUSrc failed" severity error;
        assert control_flags.Out_Write = '1' report "OUT: Out_Write failed" severity error;
        report "OUT: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 7: IN (0b0000001111)
        opcode <= "0000001111";
        wait for 10 ns;
        assert control_flags.RegWrite = '1' report "IN: RegWrite failed" severity error;
        assert control_flags.MemRead = '1' report "IN: MemRead failed" severity error;
        assert control_flags.MemtoReg = "10" report "IN: MemtoReg failed" severity error;
        assert control_flags.AluOp = "111" report "IN: ALUOp failed" severity error;
        assert control_flags.RegDst = '1' report "IN: RegDst failed" severity error;
        report "IN: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 8: MOV (0b0000001100)
        opcode <= "0000001100";
        wait for 10 ns;
        assert control_flags.RegWrite = '1' report "MOV: RegWrite failed" severity error;
        assert control_flags.ALUSrc = "00" report "MOV: ALUSrc failed" severity error;
        assert control_flags.AluOp = "100" report "MOV: ALUOp failed" severity error;
        assert control_flags.RegDst = '1' report "MOV: RegDst failed" severity error;
        assert control_flags.MemtoReg = "00" report "MOV: MemtoReg failed" severity error;
        report "MOV: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 9: SWAP (0b1000001111)
        opcode <= "1000001111";
        wait for 10 ns;
        assert control_flags.RegWrite = '1' report "SWAP: RegWrite failed" severity error;
        assert control_flags.AluOp = "111" report "SWAP: ALUOp failed" severity error;
        report "SWAP: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 10: ADD (0b0000001000)
        opcode <= "0000001000";
        wait for 10 ns;
        assert control_flags.RegWrite = '1' report "ADD: RegWrite failed" severity error;
        assert control_flags.Flag_Write = '1' report "ADD: Flag_Write failed" severity error;
        assert control_flags.AluOp = "000" report "ADD: ALUOp failed" severity error;
        assert control_flags.ALUSrc = "00" report "ADD: ALUSrc failed" severity error;
        assert control_flags.RegDst = '1' report "ADD: RegDst failed" severity error;
        assert control_flags.MemtoReg = "00" report "ADD: MemtoReg failed" severity error;
        report "ADD: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 11: SUB (0b0000001110)
        opcode <= "0000001110";
        wait for 10 ns;
        assert control_flags.RegWrite = '1' report "SUB: RegWrite failed" severity error;
        assert control_flags.Flag_Write = '1' report "SUB: Flag_Write failed" severity error;
        assert control_flags.AluOp = "110" report "SUB: ALUOp failed" severity error;
        assert control_flags.ALUSrc = "00" report "SUB: ALUSrc failed" severity error;
        assert control_flags.RegDst = '1' report "SUB: RegDst failed" severity error;
        report "SUB: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 12: AND (0b0000001001)
        opcode <= "0000001001";
        wait for 10 ns;
        assert control_flags.RegWrite = '1' report "AND: RegWrite failed" severity error;
        assert control_flags.Flag_Write = '1' report "AND: Flag_Write failed" severity error;
        assert control_flags.AluOp = "001" report "AND: ALUOp failed" severity error;
        assert control_flags.ALUSrc = "00" report "AND: ALUSrc failed" severity error;
        assert control_flags.RegDst = '1' report "AND: RegDst failed" severity error;
        report "AND: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 13: IADD (0b0100001000)
        opcode <= "0100001000";
        wait for 10 ns;
        assert control_flags.RegWrite = '1' report "IADD: RegWrite failed" severity error;
        assert control_flags.ALUSrc = "01" report "IADD: ALUSrc failed" severity error;
        assert control_flags.Flag_Write = '1' report "IADD: Flag_Write failed" severity error;
        assert control_flags.AluOp = "000" report "IADD: ALUOp failed" severity error;
        assert control_flags.RegDst = '0' report "IADD: RegDst failed" severity error;
        report "IADD: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 14: PUSH (0b0000100110)
        opcode <= "0000100110";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "PUSH: RegWrite failed" severity error;
        assert control_flags.MemWrite = '1' report "PUSH: MemWrite failed" severity error;
        assert control_flags.SP_Write = '1' report "PUSH: SP_Write failed" severity error;
        assert control_flags.AluOp = "110" report "PUSH: ALUOp failed" severity error;
        assert control_flags.ALUSrc = "10" report "PUSH: ALUSrc failed" severity error;
        assert control_flags.AddrSrc = '1' report "PUSH: AddrSrc failed" severity error;
        assert control_flags.Out_Write = '1' report "PUSH: Out_Write failed" severity error;
        report "PUSH: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 15: POP (0b0000111000)
        opcode <= "0000111000";
        wait for 10 ns;
        assert control_flags.RegWrite = '1' report "POP: RegWrite failed" severity error;
        assert control_flags.MemRead = '1' report "POP: MemRead failed" severity error;
        assert control_flags.SP_Write = '1' report "POP: SP_Write failed" severity error;
        assert control_flags.AluOp = "000" report "POP: ALUOp failed" severity error;
        assert control_flags.ALUSrc = "10" report "POP: ALUSrc failed" severity error;
        assert control_flags.RegDst = '1' report "POP: RegDst failed" severity error;
        assert control_flags.AddrSrc = '0' report "POP: AddrSrc failed" severity error;
        assert control_flags.MemtoReg = "01" report "POP: MemtoReg failed" severity error;
        report "POP: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 16: LDM (0b0100001011)
        opcode <= "0100001011";
        wait for 10 ns;
        assert control_flags.RegWrite = '1' report "LDM: RegWrite failed" severity error;
        assert control_flags.ALUSrc = "01" report "LDM: ALUSrc failed" severity error;
        assert control_flags.AluOp = "011" report "LDM: ALUOp failed" severity error;
        assert control_flags.RegDst = '0' report "LDM: RegDst failed" severity error;
        report "LDM: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 17: LDD (0b0100011000)
        opcode <= "0100011000";
        wait for 10 ns;
        assert control_flags.RegWrite = '1' report "LDD: RegWrite failed" severity error;
        assert control_flags.MemRead = '1' report "LDD: MemRead failed" severity error;
        assert control_flags.ALUSrc = "01" report "LDD: ALUSrc failed" severity error;
        assert control_flags.MemtoReg = "01" report "LDD: MemtoReg failed" severity error;
        assert control_flags.AluOp = "000" report "LDD: ALUOp failed" severity error;
        assert control_flags.RegDst = '0' report "LDD: RegDst failed" severity error;
        assert control_flags.AddrSrc = '0' report "LDD: AddrSrc failed" severity error;
        report "LDD: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 18: STD (0b0100000000)
        opcode <= "0100000000";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "STD: RegWrite failed" severity error;
        assert control_flags.MemWrite = '1' report "STD: MemWrite failed" severity error;
        assert control_flags.ALUSrc = "01" report "STD: ALUSrc failed" severity error;
        assert control_flags.AluOp = "000" report "STD: ALUOp failed" severity error;
        assert control_flags.AddrSrc = '0' report "STD: AddrSrc failed" severity error;
        report "STD: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 19: JZ (0b0011000110)
        opcode <= "0011000110";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "JZ: RegWrite failed" severity error;
        assert control_flags.Branch = "11" report "JZ: Branch failed" severity error;
        assert control_flags.AluOp = "110" report "JZ: ALUOp failed" severity error;
        report "JZ: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 20: JN (0b0010000110)
        opcode <= "0010000110";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "JN: RegWrite failed" severity error;
        assert control_flags.Branch = "10" report "JN: Branch failed" severity error;
        assert control_flags.AluOp = "110" report "JN: ALUOp failed" severity error;
        report "JN: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 21: JC (0b0001000110)
        opcode <= "0001000110";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "JC: RegWrite failed" severity error;
        assert control_flags.Branch = "01" report "JC: Branch failed" severity error;
        assert control_flags.AluOp = "110" report "JC: ALUOp failed" severity error;
        report "JC: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 22: JMP (0b1100000111)
        opcode <= "1100000111";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "JMP: RegWrite failed" severity error;
        assert control_flags.Branch = "00" report "JMP: Branch failed" severity error;
        assert control_flags.Jump_Imm = '1' report "JMP: Jump_Imm failed" severity error;
        report "JMP: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 23: CALL (0b1100100110)
        opcode <= "1100100110";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "CALL: RegWrite failed" severity error;
        assert control_flags.MemWrite = '1' report "CALL: MemWrite failed" severity error;
        assert control_flags.SP_Write = '1' report "CALL: SP_Write failed" severity error;
        assert control_flags.Jump_Imm = '1' report "CALL: Jump_Imm failed" severity error;
        report "CALL: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 24: RET (0b0100110000)
        opcode <= "0100110000";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "RET: RegWrite failed" severity error;
        assert control_flags.MemRead = '1' report "RET: MemRead failed" severity error;
        assert control_flags.SP_Write = '1' report "RET: SP_Write failed" severity error;
        assert control_flags.Jump_Mem = '1' report "RET: Jump_Mem failed" severity error;
        report "RET: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 25: INT (0b0100110110)
        opcode <= "0100110110";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "INT: RegWrite failed" severity error;
        assert control_flags.MemRead = '1' report "INT: MemRead failed" severity error;
        assert control_flags.MemWrite = '1' report "INT: MemWrite failed" severity error;
        assert control_flags.SP_Write = '1' report "INT: SP_Write failed" severity error;
        assert control_flags.Jump_Mem = '1' report "INT: Jump_Mem failed" severity error;
        report "INT: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Test 26: RTI (0b1100110000)
        opcode <= "1100110000";
        wait for 10 ns;
        assert control_flags.RegWrite = '0' report "RTI: RegWrite failed" severity error;
        assert control_flags.MemRead = '1' report "RTI: MemRead failed" severity error;
        assert control_flags.SP_Write = '1' report "RTI: SP_Write failed" severity error;
        assert control_flags.Flag_Write = '1' report "RTI: Flag_Write failed" severity error;
        assert control_flags.Jump_Mem = '1' report "RTI: Jump_Mem failed" severity error;
        report "RTI: PASSED" severity note;
        pass_count := pass_count + 1;

        -- Summary
        report "============================================" severity note;
        report "TESTBENCH COMPLETE" severity note;
        report "Tests Passed: " & integer'image(pass_count) severity note;
        report "Tests Failed: " & integer'image(fail_count) severity note;
        report "============================================" severity note;
        wait;

    end process;

end tb_behavior;
