library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_pkg.all;

entity Control_Unit is
    Port ( opcode : in  STD_LOGIC_VECTOR (9 downto 0);
            reset : in std_logic;
            control_flags : out t_Control_Flags
    );
end Control_Unit;

architecture arch_control_unit of Control_Unit is

    

BEGIN

    

    -- Decode Logic
    process(reset, opcode)
    variable bit_0, bit_1, bit_2, bit_3, bit_4, bit_5 : std_logic;
    variable bit_6, bit_7, bit_8, bit_9 : std_logic;
    variable new_flags : t_Control_Flags;

    begin
        -- Extract bits from opcode
        bit_0 := opcode(0);
        bit_1 := opcode(1);
        bit_2 := opcode(2);
        bit_3 := opcode(3);
        bit_4 := opcode(4);
        bit_5 := opcode(5);
        bit_6 := opcode(6);
        bit_7 := opcode(7);
        bit_8 := opcode(8);
        bit_9 := opcode(9);
        
        new_flags := C_CONTROL_RESET;
        if reset = '1' then
        else
            -- RegWrite = bit_3
            new_flags.RegWrite := bit_3;

            -- MemRead = bit_4
            new_flags.MemRead := bit_4;

            -- MemWrite = ((~bit_4 | bit_2) & (~bit_3) & ((bit_5) | (~bit_2))) & 1
            new_flags.MemWrite := ((not bit_4 or bit_2) and (not bit_3) and (bit_5 or not bit_2));

            -- ALUOp = lower_3_bits
            new_flags.AluOp := opcode(2 downto 0);

            -- ALUSrc Logic
            case opcode is
                -- ALUSrc = 0 for these opcodes
                when "0000100110" | "0000111000" | "1000001000" | "1100100110" | "0100110000" | "0100100110" | "1100110000" =>
                    new_flags.ALUSrc := "10";
                -- ALUSrc = 1 for these opcodes
                when "0100001000" | "0100011000" | "0100001011" | "0100000000" =>
                    new_flags.ALUSrc := "01";
                -- ALUSrc = 2 for everything else
                when others =>
                    new_flags.ALUSrc := "00";
            end case;

            -- Branch = (bit_7 << 1) + bit_6
            new_flags.Branch := bit_7 & bit_6;

            -- SP_Write = (bit_5 & ~bit_0) & 1
            new_flags.SP_Write := bit_5 and (not bit_0);

            -- Flag_W Logic
            case opcode is
                when "0000001000" | "0000001001" | "0000001010" | "0000001110" | "0100001000" | "1000001000" | "0000000101" | "1100110000" =>
                    new_flags.Flag_Write := '1';
                when others =>
                    new_flags.Flag_Write := '0';
            end case;

            -- MemtoReg = (bit_4 & 1) + ((bit_2 & bit_1 & bit_0) << 1)
            new_flags.MemtoReg := ((bit_2 and bit_1 and bit_0) & (bit_4));


            -- Jump_Mem = ((bit_5 | bit_9) & bit_8 & bit_4) & 1
            new_flags.Jump_Mem := (bit_5 or bit_9) and bit_8 and bit_4;

            -- Jump_Imm = ((bit_5 | bit_9) & bit_8 & ~bit_4) & 1
            new_flags.Jump_Imm := (bit_5 or bit_9) and bit_8 and (not bit_4);

            -- RegDst = ~(bit_3 & bit_8) & 0b1
            new_flags.RegDst := not (bit_3 and bit_8);

            -- AddrSrc = bit_2
            new_flags.AddrSrc := bit_2;

            -- Out_Write = '1' for OUT opcode (0000000100), else '0'
            if opcode = "0000000100" then
                new_flags.Out_Write := '1';
            else
                new_flags.Out_Write := '0';
            end if;

            -- SWAP
            if opcode = "1000001111" then
                new_flags.Swap := '1';
                new_flags.RegWrite2 := '1';
            else
                new_flags.Swap := '0';
                new_flags.RegWrite2 := '0';
            end if;

        end if;
        control_flags <= new_flags;
    end process;

end architecture arch_control_unit;
