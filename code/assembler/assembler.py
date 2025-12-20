# ==========================================
# CMP-style 32-bit Assembler
# Output: 32-bit binary memory image
# Supports:
# - Multiple .ORG
# - Raw hex data words
# - Binary output
# - ADDI alias for IADD
# ==========================================

# ---------- OPCODES (10 bits) ----------
OPCODES = {
    "NOP": "1000000101",
    "HLT": "0000000110",
    "SETC": "0000000101",
    "NOT": "0000001010",
    "INC": "1000001000",
    "OUT": "0000000100",
    "IN": "0000001111",
    "MOV": "0000001100",
    "SWAP": "1000001111",
    "ADD": "0000001000",
    "SUB": "0000001110",
    "AND": "0000001001",
    "IADD": "0100001000",  # ADDI alias
    "PUSH": "0000100110",
    "POP": "0000111000",
    "LDM": "0100001011",
    "LDD": "0100011000",
    "STD": "0100000000",
    "JZ": "0011000110",
    "JN": "0010000110",
    "JC": "0001000110",
    "JMP": "1100000111",
    "CALL": "1100100110",
    "RET": "0100110000",
    "INT": "0100100110",
    "RTI": "1100110000",
}

R_TYPE = {
    "ADD",
    "SUB",
    "AND",
    "NOT",
    "MOV",
    "SWAP",
    "INC",
    "IN",
    "OUT",
    "PUSH",
    "POP",
    "RET",
    "RTI",
    "NOP",
    "HLT",
    "SETC",
}

I_TYPE = {"LDD", "STD", "IADD", "LDM"}
J_TYPE = {"JZ", "JN", "JC", "JMP", "CALL", "INT"}


# ---------- HELPERS ----------
def reg_bin(reg):
    reg = reg.upper()
    if not reg.startswith("R"):
        raise ValueError(f"Invalid register {reg}")
    n = int(reg[1:])
    if not (0 <= n <= 7):
        raise ValueError(f"Register out of range: {reg}")
    return format(n, "03b")


def imm_bin(val, bits):
    return format(int(val, 16) & ((1 << bits) - 1), f"0{bits}b")


def parse_mem(op):
    imm, reg = op.split("(")
    return imm, reg[:-1]


# ---------- ENCODE ----------
def encode_line(line):
    line = line.replace(",", " ")
    tokens = line.split()

    instr = tokens[0].upper()

    # ADDI alias
    if instr == "ADDI":
        instr = "IADD"

    opcode = OPCODES[instr]

    # -------- R-TYPE --------
    if instr in R_TYPE:
        rsrc1 = rsrc2 = rdst = "000"

        if instr in {"INC", "NOT"}:
            rdst = rsrc1 = reg_bin(tokens[1])

        elif instr == "OUT":
            rsrc1 = reg_bin(tokens[1])
        elif instr in {"IN", "POP"}:
            rdst = reg_bin(tokens[1])

        elif instr == "PUSH":
            rsrc2 = reg_bin(tokens[1])

        elif instr in {"ADD", "SUB", "AND"}:
            rdst = reg_bin(tokens[1])
            rsrc1 = reg_bin(tokens[2])
            rsrc2 = reg_bin(tokens[3])

        elif instr in {"MOV"}:
            rsrc1 = reg_bin(tokens[1])
            rdst = reg_bin(tokens[2])
        elif instr in {"SWAP"}:
            rsrc1 = reg_bin(tokens[1])
            rsrc2 = reg_bin(tokens[2])

        return opcode + rsrc1 + rsrc2 + rdst + "0" * 13

    # -------- I-TYPE --------
    if instr in I_TYPE:
        rsrc1 = rsrc2 = "000"

        if instr == "IADD":
            rsrc2 = reg_bin(tokens[1])
            rsrc1 = reg_bin(tokens[2])
            imm = imm_bin(tokens[3], 16)

        elif instr == "LDM":
            rsrc2 = reg_bin(tokens[1])
            imm = imm_bin(tokens[2], 16)

        elif instr in {"LDD", "STD"}:
            imm_val, base = parse_mem(tokens[2])
            rsrc1 = reg_bin(base)
            rsrc2 = reg_bin(tokens[1])
            imm = imm_bin(imm_val, 16)

        return opcode + rsrc1 + rsrc2 + imm

    # -------- J-TYPE --------
    if instr in J_TYPE:
        addr = int(tokens[1], 16)
        if instr == "INT":
            addr += 2
        return opcode + "0000" + imm_bin(str(addr), 18)


# ---------- ASSEMBLER ----------
def assemble(asm_file, mem_file):
    memory = {}
    addr = 0

    with open(asm_file) as f:
        for raw in f:
            line = raw.split("#")[0].split(";")[0].strip()
            if not line:
                continue

            # .ORG
            if line.upper().startswith(".ORG"):
                addr = int(line.split()[1], 16)
                continue

            # RAW HEX DATA
            if all(c in "0123456789ABCDEFabcdef" for c in line):
                memory[addr] = imm_bin(line, 32)
                addr += 1
                continue

            # Instruction
            binary = encode_line(line)
            memory[addr] = binary
            addr += 1

    max_addr = max(memory.keys()) if memory else 0

    with open(mem_file, "w") as f:
        for i in range(max_addr + 1):
            f.write(memory.get(i, "0" * 32) + "\n")

    print(f"[OK] Assembly complete → {mem_file}")


# ---------- MAIN ----------
if __name__ == "__main__":
    import sys

    if len(sys.argv) != 3:
        print("Usage: python assembler.py program.asm program.mem")
        exit(1)

    assemble(sys.argv[1], sys.argv[2])
