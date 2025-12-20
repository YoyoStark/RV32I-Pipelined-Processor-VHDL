# all numbers in hex format
# we always start by reset signal
# this is a commented line
# You should ignore empty lines

# ---------- Don't forget to Reset before you start anything ---------- #

.ORG 0  #this means the the following line would be  at address  0 , and this is the reset address
A0 

.ORG A0
NOP            #No change
INC R1
INC R1
LDM R2, 5

STD R1, 200(R2) # Mem[205(hexa)]= 2
LDD R5, 200(R2)
HLT
