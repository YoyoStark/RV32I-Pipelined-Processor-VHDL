; ===============================
; FULL ISA TEST FILE (26 instr)
; ===============================

NOP
SETC

LDM  R1, 10
LDM  R2, 3

ADD  R3, R1, R2
SUB  R4, R1, R2
AND  R5, R1, R2

INC  R5
NOT  R4

MOV  R3, R6
SWAP R6, R2

IADD R7, R1, 5

PUSH R7
POP  R0

STD  R0, 0, R1
LDD  R2, 0, R1

OUT  R2
IN   R3

JZ   22
JN   23
JC   24
JMP  25

CALL 26
RET

INT  1
RTI

HLT
