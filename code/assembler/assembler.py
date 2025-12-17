# ==========================================
# Assembler for Custom CMP-style 32-bit ISA
# ==========================================

# ---------- OPCODES (10 bits) ----------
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

# ---------- INSTRUCTION TYPES ----------
R_TYPE = {
    "ADD","SUB","AND","NOT","MOV","SWAP",
    "INC","IN","OUT","PUSH","POP",
    "RET","RTI","NOP","HLT","SETC"
}

I_TYPE = {"LDD","STD","IADD","LDM"}
J_TYPE = {"JZ","JN","JC","JMP","CALL","INT"}

# ---------- HELPERS ----------
def reg_bin(reg):
    reg = reg.strip()
    if not reg.startswith("R"):
        raise ValueError(f"Invalid register {reg}")
    num = int(reg[1:])
    if num < 0 or num > 7:
        raise ValueError(f"Register out of range (R0–R7): {reg}")
    return format(num, "03b")

def imm_bin(val, bits):
    val = val.strip()
    return format(int(val, 16) & ((1 << bits) - 1), f"0{bits}b")

# ---------- ENCODE ONE LINE ----------
# ---------- ENCODE ONE LINE (returns hex now) ----------
def encode_line(line):
    # Remove comments
    line = line.split(";")[0].strip()
    if not line:
        return None

    # Remove commas and extra spaces, split tokens
    line = line.replace(",", " ")
    tokens = [t.strip() for t in line.split() if t.strip()]
    instr = tokens[0].upper()
    if instr not in OPCODES:
        raise ValueError(f"Unknown instruction: {instr}")

    opcode = OPCODES[instr]

    # ================= R-TYPE =================
    if instr in R_TYPE:
        rsrc1 = "000"
        rsrc2 = "000"
        rdst  = "000"

        if instr in {"NOP","HLT","SETC","RET","RTI"}:
            pass
        elif instr in {"INC","NOT"}:
            rdst = reg_bin(tokens[1])
            rsrc1 = rdst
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

        unused = "0"*13
        bin_str = opcode + rsrc1 + rsrc2 + rdst + unused
        return f"{int(bin_str,2):08X}"  # Convert binary to 8-digit hex

    # ================= I-TYPE =================
    elif instr in I_TYPE:
        rsrc1 = "000"
        rsrc2 = "000"
        imm   = "0"*16

        if instr == "IADD":
            rsrc1 = reg_bin(tokens[2])
            rsrc2 = reg_bin(tokens[1])
            imm   = imm_bin(tokens[3], 16)
        elif instr == "LDM":
            rsrc2 = reg_bin(tokens[1])
            imm   = imm_bin(tokens[2], 16)
        elif instr == "LDD":
            rsrc1 = reg_bin(tokens[3])
            rsrc2 = reg_bin(tokens[1])
            imm   = imm_bin(tokens[2], 16)
        elif instr == "STD":
            rsrc1 = reg_bin(tokens[3])
            rsrc2 = reg_bin(tokens[1])
            imm   = imm_bin(tokens[2], 16)

        bin_str = opcode + rsrc1 + rsrc2 + imm
        return f"{int(bin_str,2):08X}"  # 32-bit hex

    # ================= J-TYPE =================
    elif instr in J_TYPE:
        addr_val = int(tokens[1].strip(), 16)
        if instr == "INT":
            addr_val += 2
        addr = imm_bin(str(addr_val), 18)
        unused = "0000"
        bin_str = opcode + unused + addr
        return f"{int(bin_str,2):08X}"


# ---------- ASSEMBLER DRIVER ----------
def assemble(asm_file, mem_file):
    with open(asm_file) as f:
        lines = f.readlines()

    addr = 0
    with open(mem_file, "w") as f:
        for line in lines:

            # Strip comments FIRST
            clean = line.split("#")[0]
            clean = clean.split(";")[0]
            clean = clean.strip()

            if not clean:
                continue

            # Handle .ORG HERE
            if clean.upper().startswith(".ORG"):
                parts = clean.split()
                if len(parts) != 2:
                    raise ValueError(f"Invalid .ORG syntax: {clean}")
                addr = int(parts[1], 16)
                continue

            # Normal instruction
            encoded = encode_line(clean)
            if encoded:
                f.write(f"{addr:04X}: {encoded}\n")
                addr += 1

    print(f"[OK] Assembly complete → {mem_file}")

# ---------- MAIN ----------
if __name__ == "__main__":
    import sys
    if len(sys.argv) != 3:
        print("Usage: python assembler.py program.asm program.mem")
        exit(1)

    assemble(sys.argv[1], sys.argv[2])
