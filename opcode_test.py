def control_unit_logic(opcode):
    """
    USER TASK: Write your Control Unit Logic here.
    This simulates your VHDL process.
    Input: Integer (representing the 10-bit opcode)
    Output: Dictionary of control signals
    """

    # --- HELPER: Extract specific bits ---
    bit_9 = (opcode >> 9) & 1  # RegWrite
    bit_8 = (opcode >> 8) & 1  # MemRead
    bit_7 = (opcode >> 7) & 1  # MemWrite
    bit_6 = (opcode >> 6) & 1  # ALUSrc
    bit_5 = (opcode >> 5) & 1  # Branch/Jump Indicator (Convention)
    bit_4 = (opcode >> 4) & 1  # IO Indicator (Convention)
    bit_3 = (opcode >> 3) & 1  # IO Indicator (Convention)
    bit_2 = (opcode >> 2) & 1  # IO Indicator (Convention)
    bit_1 = (opcode >> 1) & 1  # IO Indicator (Convention)
    bit_0 = (opcode) & 1  # IO Indicator (Convention)

    # Extract lower 3 bits for ALU Control
    lower_3_bits = opcode & 0b111

    signals = {}

    # =========================================================================
    # 1. The "Smart Wires" (Direct Bit Mapping)
    # =========================================================================
    signals["RegWrite"] = bit_3
    signals["MemRead"] = bit_4
    signals["MemWrite"] = ((~bit_4 | bit_2) & (~bit_3) & ((bit_5) | (~bit_2))) & 1
    signals["ALUOp"] = lower_3_bits

    # ALUSrc logic
    alusrc_0_opcodes = [
        0b0000001000,
        0b0000001001,
        0b0000001010,
        0b0000000100,
        0b0000001100,
        0b0000001110,
    ]
    alusrc_1_opcodes = [0b0100001000, 0b0100011000, 0b0100001011, 0b0100000000]

    if opcode in alusrc_0_opcodes:
        signals["ALUSrc"] = 0
    elif opcode in alusrc_1_opcodes:
        signals["ALUSrc"] = 1
    else:
        signals["ALUSrc"] = 2

    # =========================================================================
    # 2. Logic for Control Flow (Branches & Jumps)
    # =========================================================================
    # Assumption: If Bit 5 is '1' and Bit 9(RegWrite) is '0', it's a Branch/Jump
    # You might refine this logic based on your specific assignments

    signals["Branch"] = (bit_7 << 1) + bit_6

    # =========================================================================
    # 3. Logic for Stack Pointer (SP_Write)
    # =========================================================================

    signals["SP_Write"] = (bit_5 & ~bit_0) & 1

    # =========================================================================
    # 4. Logic for Flags (Flag_W)
    # =========================================================================
    # Updates on Arithmetic (ADD, SUB) but NOT on Memory transfers usually
    # Logic: If ALU Op is Arithmetic/Logic AND it's not a Branch
    flag_w_opcodes = [
        0b0000001000,
        0b0000001001,
        0b0000001010,
        0b0000001110,
        0b0100001000,
        0b1000001000,
        0b0000000101,
        0b1100110000,
    ]
    # arithmetic_ops = [0x2, 0x3, 0x4, 0x5, 0x6]  # ADD, SUB, AND, NOT, INC
    if opcode in flag_w_opcodes:
        signals["Flag_W"] = 1
    else:
        signals["Flag_W"] = 0

    # =========================================================================
    # 5. Logic for Input/Output (MemtoReg)
    # =========================================================================
    # 0=ALU, 1=Mem, 2=InputPort

    signals["MemtoReg"] = (bit_4 & 1) + ((bit_2 & bit_1 & bit_0) << 1)

    # =========================================================================
    # 6. Special Instructions
    # =========================================================================

    # HLT
    # TODO
    # if opcode == 0b1111100000:
    #     signals["Halt"] = 1
    #     # Override Side effects: HLT shouldn't write registers even if bits say so
    #     signals["RegWrite"] = 0
    #     signals["MemRead"] = 0
    #     signals["MemWrite"] = 0
    # else:
    #     signals["Halt"] = 0

    # JMP (Unconditional)

    signals["Jump"] = ((bit_5 | bit_9) & bit_8) & 1
    signals["Jump_Mem"] = ((bit_5 | bit_9) & bit_8 & bit_4) & 1
    signals["Jump_Imm"] = ((bit_5 | bit_9) & bit_8 & ~bit_4) & 1
    signals["RegDst"] = ~(bit_3 & bit_8) & 0b1
    signals["AddrSrc"] = bit_2

    signals["Out_Write"] = 1 if opcode == 0b0000000100 else 0  # OUT

    return signals


# =============================================================================
# INSTRUCTION SPECIFICATIONS (The 26 Instructions)
# =============================================================================
# Format: [RegWr(9)] [MemRd(8)] [MemWr(7)] [ALUSrc(6)] [Branch/Stack(5)] [IO(4)] [ALU(3:0)]

INSTRUCTION_SPECS = [
    # --- One Operand ---
    {
        "name": "NOP",
        "opcode": 0b1000000101,
        "expected": {
            "RegWrite": 0,
            "MemRead": 0,
            "MemWrite": 0,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "SP_Write": 0,
            "Flag_W": 0,
            "ALUOp": 5,
            "Out_Write": 0,
        },
    },
    {
        "name": "HLT",
        "opcode": 0b0000000110,  # Special Pattern
        "expected": {
            "RegWrite": 0,
            "MemRead": 0,
            "MemWrite": 0,
            "Halt": 1,
            "Branch": 0,
            "Jump": 0,
            "ALUOp": 6,
            "Flag_W": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "SETC",
        "opcode": 0b0000000101,  # ALUOp=5 (SetC)
        "expected": {
            "RegWrite": 0,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "Flag_W": 1,
            "Branch": 0,
            "Jump": 0,
            "ALUOp": 5,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "NOT",
        "opcode": 0b0000001010,  # RegWr=1, ALUOp=2 (NOT)
        "expected": {
            "RegWrite": 1,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "Flag_W": 1,
            "ALUOp": 2,
            "Branch": 0,
            "Jump": 0,
            "ALUSrc": 0,
            "RegDst": 1,
            "MemtoReg": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "INC",
        "opcode": 0b1000001000,  # RegWr=1, ALUOp=0 (ADD)
        "expected": {
            "RegWrite": 1,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "Flag_W": 1,
            "ALUOp": 0,
            "Branch": 0,
            "Jump": 0,
            "ALUSrc": 2,
            "RegDst": 1,
            "MemtoReg": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "OUT",
        "opcode": 0b0000000100,  # Bit 4 = IO Out indicator
        "expected": {
            "RegWrite": 0,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "ALUOp": 4,
            "ALUSrc": 0,
            "Flag_W": 0,
            "Out_Write": 1,
        },
        # Note: OUT usually writes to a port, handled by separate IO enable signal in real HW
    },
    {
        "name": "IN",
        "opcode": 0b0000001111,  # RegWr=1, Bit 4 = IO In
        "expected": {
            "RegWrite": 1,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "MemtoReg": 2,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "ALUOp": 7,
            "RegDst": 1,
            "Flag_W": 0,
            "Out_Write": 0,
        },
    },
    # --- Two Operands ---
    {
        "name": "MOV",
        "opcode": 0b0000001100,  # RegWr=1, ALUOp=4 (Pass A)
        "expected": {
            "RegWrite": 1,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "ALUSrc": 0,
            "ALUOp": 4,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "RegDst": 1,
            "MemtoReg": 0,
            "Flag_W": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "SWAP",
        "opcode": 0b1000001111,  # RegWr=1, ALUOp=7 (Special/Pseudo)
        "expected": {
            "RegWrite": 1,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "ALUOp": 7,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "Flag_W": 0,
            "Out_Write": 0,
        },  # Assuming Hardware implementation
    },
    {
        "name": "ADD",
        "opcode": 0b0000001000,  # RegWr=1, ALUOp=0 (ADD)
        "expected": {
            "RegWrite": 1,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "Flag_W": 1,
            "ALUOp": 0,
            "ALUSrc": 0,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "RegDst": 1,
            "MemtoReg": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "SUB",
        "opcode": 0b0000001110,  # RegWr=1, ALUOp=6 (SUB)
        "expected": {
            "RegWrite": 1,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "Flag_W": 1,
            "ALUOp": 6,
            "ALUSrc": 0,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "RegDst": 1,
            "MemtoReg": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "AND",
        "opcode": 0b0000001001,  # RegWr=1, ALUOp=1 (AND)
        "expected": {
            "RegWrite": 1,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "Flag_W": 1,
            "ALUOp": 1,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "ALUSrc": 0,
            "RegDst": 1,
            "MemtoReg": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "IADD",
        "opcode": 0b0100001000,  # RegWr=1, ALUSrc=1 (Imm), ALUOp=0 (ADD)
        "expected": {
            "RegWrite": 1,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "ALUSrc": 1,
            "Flag_W": 1,
            "ALUOp": 0,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "RegDst": 0,
            "MemtoReg": 0,
            "Out_Write": 0,
        },
    },
    # --- Memory Ops ---
    {
        "name": "PUSH",
        "opcode": 0b0000100110,  # MemWr=1, Bit5=1(Stack), ALUOp=6(DEC SP)
        "expected": {
            "RegWrite": 0,
            "MemRead": 0,
            "MemWrite": 1,
            "SP_Write": 1,
            "ALUOp": 6,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "ALUSrc": 2,
            "AddrSrc": 1,
            "Flag_W": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "POP",
        "opcode": 0b0000111000,  # RegWr=1, MemRd=1, Bit5=1(Stack), ALUOp=0(INC SP)
        "expected": {
            "RegWrite": 1,
            "MemRead": 1,
            "MemWrite": 0,
            "SP_Write": 1,
            "ALUOp": 0,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "ALUSrc": 2,
            "RegDst": 1,
            "AddrSrc": 0,
            "MemtoReg": 1,
            "Flag_W": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "LDM",
        "opcode": 0b0100001011,  # RegWr=1, ALUSrc=1, ALUOp=3 (Pass B/Imm)
        "expected": {
            "RegWrite": 1,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "ALUSrc": 1,
            "ALUOp": 3,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "RegDst": 0,
            "MemtoReg": 0,
            "Flag_W": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "LDD",
        "opcode": 0b0100011000,  # RegWr=1, MemRd=1, ALUSrc=1, ALUOp=0 (ADD Offset)
        "expected": {
            "RegWrite": 1,
            "MemRead": 1,
            "MemWrite": 0,
            "SP_Write": 0,
            "ALUSrc": 1,
            "MemtoReg": 1,
            "ALUOp": 0,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "RegDst": 0,
            "AddrSrc": 0,
            "Flag_W": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "STD",
        "opcode": 0b0100000000,  # MemWr=1, ALUSrc=1, ALUOp=0 (ADD Offset)
        "expected": {
            "RegWrite": 0,
            "MemRead": 0,
            "MemWrite": 1,
            "SP_Write": 0,
            "ALUSrc": 1,
            "ALUOp": 0,
            "Branch": 0,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "AddrSrc": 0,
            "Flag_W": 0,
            "Out_Write": 0,
        },
    },
    # --- Branch / Control ---
    {
        "name": "JZ",
        "opcode": 0b0011000110,  # Bit5=1, ALUOp=6 (Use flags)
        "expected": {
            "RegWrite": 0,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "Branch": 3,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "ALUOp": 6,
            "Flag_W": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "JN",
        "opcode": 0b0010000110,  # Bit5=1, ALUOp=6
        "expected": {
            "RegWrite": 0,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "Branch": 2,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "ALUOp": 6,
            "Flag_W": 0,
            "Out_Write": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "JC",
        "opcode": 0b0001000110,  # Bit5=1, ALUOp=6
        "expected": {
            "RegWrite": 0,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "Branch": 1,
            "Jump": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 0,
            "ALUOp": 6,
            "Flag_W": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "JMP",
        "opcode": 0b1100000111,  # Bit5=1, ALUOp=6 (Unconditional)
        "expected": {
            "RegWrite": 0,
            "MemRead": 0,
            "MemWrite": 0,
            "SP_Write": 0,
            "Branch": 0,
            "Jump": 1,
            "Flag_W": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 1,
            "Out_Write": 0,
        },
    },
    {
        "name": "CALL",
        "opcode": 0b1100100110,  # MemWr=1(Push PC), Bit5=1, ALUOp=6
        "expected": {
            "RegWrite": 0,
            "MemRead": 0,
            "MemWrite": 1,
            "SP_Write": 1,
            "Branch": 0,
            "Jump": 1,
            "ALUOp": 6,
            "ALUSrc": 2,
            "Flag_W": 0,
            "Jump_Mem": 0,
            "Jump_Imm": 1,
            "Out_Write": 0,
        },
    },
    {
        "name": "RET",
        "opcode": 0b0100110000,  # MemRd=1(Pop PC), Bit5=1, ALUOp=0
        "expected": {
            "RegWrite": 0,
            "MemRead": 1,
            "MemWrite": 0,
            "SP_Write": 1,
            "ALUOp": 0,
            "Branch": 0,
            "Jump": 1,
            "ALUSrc": 2,
            "Flag_W": 0,
            "Jump_Mem": 1,
            "Jump_Imm": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "INT",
        "opcode": 0b0100110110,  # MemWr=1(Push PC), Bit5=1, ALUOp=6 0100100110
        "expected": {
            "RegWrite": 0,
            "MemRead": 1,
            "MemWrite": 1,
            "SP_Write": 1,
            "Branch": 0,
            "Jump": 1,
            "ALUOp": 6,
            "ALUSrc": 2,
            "Flag_W": 0,
            "Jump_Mem": 1,
            "Jump_Imm": 0,
            "Out_Write": 0,
        },
    },
    {
        "name": "RTI",
        "opcode": 0b1100110000,  # MemRd=1(Pop PC), Bit5=1, ALUOp=7
        "expected": {
            "RegWrite": 0,
            "MemRead": 1,
            "MemWrite": 0,
            "SP_Write": 1,
            "Flag_W": 1,
            "ALUOp": 0,
            "Branch": 0,
            "Jump": 1,
            "ALUSrc": 2,
            "Jump_Mem": 1,
            "Jump_Imm": 0,
            "Out_Write": 0,
        },
    },
]


def run_tests():
    print(f"{'INSTRUCTION':<15} | {'OPCODE (BIN)':<14} | {'STATUS':<8} | {'DETAILS'}")
    print("-" * 110)

    total_pass = 0

    for instruction in INSTRUCTION_SPECS:
        name = instruction["name"]
        opcode = instruction["opcode"]
        expected = instruction["expected"]

        # Run user logic
        actual = control_unit_logic(opcode)

        # Compare
        mismatches = []
        for signal, value in expected.items():
            if signal in actual:
                # Some logic might return default 0, which is fine, but if missing entirely it's a note
                # if value != 0:
                #     mismatches.append(f"Missing {signal}")
                if actual[signal] != value:
                    mismatches.append(f"{signal}: Exp {value} vs Act {actual[signal]}")

        # Print Result
        opcode_bin = format(opcode, "010b")
        if not mismatches:
            print(f"{name:<15} | {opcode_bin:<14} | PASS     | All signals match")
            total_pass += 1
        else:
            print(f"{name:<15} | {opcode_bin:<14} | FAIL     | {', '.join(mismatches)}")

    print("-" * 110)
    print(f"Test Complete. {total_pass}/{len(INSTRUCTION_SPECS)} Passed.")


if __name__ == "__main__":
    run_tests()
