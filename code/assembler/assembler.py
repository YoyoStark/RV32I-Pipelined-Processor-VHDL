# ==========================================
# Assembler for Custom CMP-style 32-bit ISA
# RAW memory image output (one word per line)
# ==========================================

OPCODES = {
    "NOP":  "1000000101",
    "HLT":  "0000000110",
    "SETC": "0000000101",
    "NOT":  "0000001010",
    "INC":  "1000001000",
    "OUT":  "0000000100",
    "IN":   "0000001111",

    "MOV":  "0000001100",
    "SWAP": "1000001111",
    "ADD":  "0000001000",
    "SUB":  "0000001110",
    "AND":  "0000001001",
    "IADD": "0100001000",

    "PUSH": "0000100110",
    "POP":  "0000111000",
    "LDM":  "0100001011",
    "LDD":  "0100011000",
    "STD":  "0100000000",

    "JZ":   "0011000110",
    "JN":   "0010000110",
    "JC":   "0001000110",
    "JMP":  "1100000111",
    "CALL": "1100100110",
    "RET":  "0100110000",
    "INT":  "0100100110",
    "RTI":  "1100110000",
}

R_TYPE = {
    "ADD","SUB","AND","NOT","MOV","SWAP",
    "INC","IN","OUT","PUSH","POP",
    "RET","RTI","NOP","HLT","SETC"
}

I_TYPE = {"LDD","STD","IADD","LDM"}
J_TYPE = {"JZ","JN","JC","JMP","CALL","INT"}

# ---------- HELPERS ----------
def reg_bin(reg):
    reg = reg.strip().upper()
    if not reg.startswith("R"):
        raise ValueError(f"Invalid register {reg}")
    num = int(reg[1:])
    if not (0 <= num <= 7):
        raise ValueError(f"Register out of range (R0–R7): {reg}")
    return format(num, "03b")

def imm_bin(val, bits):
    return format(int(val, 16) & ((1 << bits) - 1), f"0{bits}b")

def parse_mem_operand(op):
    if "(" not in op or not op.endswith(")"):
        raise ValueError(f"Invalid memory operand: {op}")
    imm, reg = op.split("(")
    return imm, reg[:-1]

# ---------- ENCODE ----------
def encode_line(line):
    line = line.split("#")[0].split(";")[0].strip()
    if not line:
        return None

    line = line.replace(",", " ")
    tokens = [t for t in line.split() if t]

    instr = tokens[0].upper()
    opcode = OPCODES[instr]

    # -------- R-TYPE --------
    if instr in R_TYPE:
        rsrc1 = rsrc2 = rdst = "000"

        if instr in {"INC","NOT"}:
            rdst = rsrc1 = reg_bin(tokens[1])

        elif instr in {"IN","OUT","POP"}:
            rdst = reg_bin(tokens[1])

        elif instr == "PUSH":
            rsrc2 = reg_bin(tokens[1])

        elif instr in {"ADD","SUB","AND"}:
            rdst  = reg_bin(tokens[1])
            rsrc1 = reg_bin(tokens[2])
            rsrc2 = reg_bin(tokens[3])

        elif instr in {"MOV","SWAP"}:
            rsrc1 = reg_bin(tokens[1])
            rdst  = reg_bin(tokens[2])

        bin_str = opcode + rsrc1 + rsrc2 + rdst + ("0" * 13)
        return f"{int(bin_str, 2):08X}"

    # -------- I-TYPE --------
    elif instr in I_TYPE:
        rsrc1 = rsrc2 = "000"
        imm = "0" * 16

        if instr == "IADD":
            rsrc2 = reg_bin(tokens[1])
            rsrc1 = reg_bin(tokens[2])
            imm = imm_bin(tokens[3], 16)

        elif instr == "LDM":
            rsrc2 = reg_bin(tokens[1])
            imm = imm_bin(tokens[2], 16)

        elif instr in {"LDD","STD"}:
            imm_val, base = parse_mem_operand(tokens[2])
            rsrc1 = reg_bin(base)
            rsrc2 = reg_bin(tokens[1])
            imm = imm_bin(imm_val, 16)

        bin_str = opcode + rsrc1 + rsrc2 + imm
        return f"{int(bin_str, 2):08X}"

    # -------- J-TYPE --------
    elif instr in J_TYPE:
        addr = int(tokens[1], 16)
        if instr == "INT":
            addr += 2
        bin_str = opcode + "0000" + imm_bin(str(addr), 18)
        return f"{int(bin_str, 2):08X}"

# ---------- ASSEMBLER ----------
def assemble(asm_file, mem_file):
    mem = []  # list of memory words

    with open(asm_file) as f:
        for line in f:
            clean = line.strip()
            if not clean:
                continue

            # Handle .ORG
            if clean.upper().startswith(".ORG"):
                new_addr = int(clean.split()[1], 16)
                if new_addr < len(mem):
                    raise ValueError(".ORG cannot go backwards")
                while len(mem) < new_addr:
                    mem.append("00000000")
                continue

            encoded = encode_line(clean)
            if encoded:
                mem.append(encoded)

    with open(mem_file, "w") as f:
        for word in mem:
            f.write(word + "\n")

    print(f"[OK] Assembly complete → {mem_file}")

# ---------- MAIN ----------
if __name__ == "__main__":
    import sys
    if len(sys.argv) != 3:
        print("Usage: python assembler.py program.asm program.mem")
        exit(1)

    assemble(sys.argv[1], sys.argv[2])
