.section    .start
.global     _start

_start:

# Follow a convention
# x1 = result register 1
# x2 = result register 2
# x10 = argument 1 register
# x11 = argument 2 register
# x20 = flag register

# R-type
# Test ADD
li x10, 100         # Load argument 1 (rs1)
li x11, 200         # Load argument 2 (rs2)
add x1, x10, x11    # Execute the instruction being tested
li x20, 1           # Set the flag register to stop execution and inspect the result register
                    # Now we check that x1 contains 300

# SUB
li x10, 200
li x11, 75
sub x1, x10, x11
li x20, 2
# check x1 == 125
 
# AND
li x10, 0xFF
li x11, 0x0F
and x1, x10, x11
li x20, 3
# check x1 == 0x0F
 
# OR
li x10, 0xF0
li x11, 0x0F
or x1, x10, x11
li x20, 4
# check x1 == 0xFF
 
# XOR
li x10, 0xFF
li x11, 0x0F
xor x1, x10, x11
li x20, 5
# check x1 == 0xF0
 
# SLL
li x10, 1
li x11, 4
sll x1, x10, x11
li x20, 6
# check x1 == 16
 
# SRL
li x10, 32
li x11, 3
srl x1, x10, x11
li x20, 7
# check x1 == 4
 
# SRA
li x10, 32
li x11, 3
sra x1, x10, x11
li x20, 8
# check x1 == 4
 
# SLT true
li x10, 5
li x11, 10
slt x1, x10, x11
li x20, 9
# check x1 == 1
 
# SLT false
li x10, 10
li x11, 5
slt x1, x10, x11
li x20, 10
# check x1 == 0
 
# SLTU
li x10, 5
li x11, 10
sltu x1, x10, x11
li x20, 11
# check x1 == 1
 
# I-Type
 
# ADDI
li x10, 100
addi x1, x10, 50
li x20, 12
# check x1 == 150
 
# ANDI
li x10, 0xFF
andi x1, x10, 0x0F
li x20, 13
# check x1 == 0x0F
 
# ORI
li x10, 0xF0
ori x1, x10, 0x0F
li x20, 14
# check x1 == 0xFF
 
# XORI
li x10, 0xFF
xori x1, x10, 0x0F
li x20, 15
# check x1 == 0xF0
 
# SLTI true
li x10, 5
slti x1, x10, 10
li x20, 16
# check x1 == 1
 
# SLLI
li x10, 1
slli x1, x10, 4
li x20, 17
# check x1 == 16
 
# SRLI
li x10, 32
srli x1, x10, 3
li x20, 18
# check x1 == 4
 
# SRAI
li x10, 32
srai x1, x10, 3
li x20, 19
# check x1 == 4
 
# U-Type Tests
 
# LUI
lui x1, 0x12345
li x20, 20
# check x1 == 0x12345000
 
# AUIPC
auipc x1, 0
li x20, 21
# just check it runs, value depends on PC
 
# Branch Tests
# Test BEQ
li x2, 100          # Set an initial value of x2
beq x0, x0, branch1 # This branch should succeed and jump to branch1
li x2, 123          # This shouldn't execute, but if it does x2 becomes an undesirable value
branch1: li x1, 500 # x1 now contains 500
li x20, 2           # Set the flag register
                    # Now we check that x1 contains 500 and x2 contains 100

# BNE not taken
li x1, 42
li x10, 10
li x11, 10
bne x10, x11, bne_skip
li x1, 99
bne_skip:
li x20, 23
# check x1 == 99 (bne not taken, li x1, 99 executed)
 
# BLT taken
li x10, 5
li x11, 10
li x1, 0
blt x10, x11, blt_target
li x1, 999
blt_target:
li x2, 77
li x20, 24
# check x1 == 0, x2 == 77
 
# BGE not taken
li x10, 5
li x11, 10
li x1, 0
bge x10, x11, bge_skip
li x1, 55
bge_skip:
li x20, 25
# check x1 == 55
 
# Jump Tests
 
# JAL
jal x1, jal_target
li x2, 999
jal_target:
li x2, 77
li x20, 26
# check x2 == 77 (not 999)
 
# JALR
la x10, jalr_target
jalr x1, x10, 0
li x2, 888
jalr_target:
li x2, 33
li x20, 27
# check x2 == 33 (not 888)
 
# Memory Tests
 
# SW and LW
li x10, 0x10000000
li x11, 12345
sw x11, 0(x10)
lw x1, 0(x10)
li x20, 28
# check x1 == 12345
 
# SB and LB
li x10, 0x10000010
li x11, 0x80
sb x11, 0(x10)
lb x1, 0(x10)
li x20, 29
# check x1 == 0xFFFFFF80 sign-extended 0x80 = -128
 
# SB and LBU
li x10, 0x10000020
li x11, 0x80
sb x11, 0(x10)
lbu x1, 0(x10)
li x20, 30
# check x1 == 0x80 zero-extended
 
# SH and LH
li x10, 0x10000030
li x11, 0x8000
sh x11, 0(x10)
lh x1, 0(x10)
li x20, 31
# check x1 == 0xFFFF8000 sign-extended
 
# SH and LHU
li x10, 0x10000040
li x11, 0x8000
sh x11, 0(x10)
lhu x1, 0(x10)
li x20, 32
# check x1 == 0x8000 zero-extended
 
# Hazard Tests
 
# ALU -> ALU 
li x10, 50
addi x1, x10, 10
addi x2, x1, 5
li x20, 33
# check x1 == 60, x2 == 65
 
# ALU -> ALU
li x1, 1
addi x1, x1, 1
addi x1, x1, 1
addi x1, x1, 1
li x20, 34
# check x1 == 4
 
# MEM-> ALU
li x10, 0x10000050
li x11, 100
sw x11, 0(x10)
lw x1, 0(x10)
addi x2, x1, 5
li x20, 35
# check x1 == 100, x2 == 105
 
# ALU -> MEM
li x10, 0x10000060
li x11, 42
addi x1, x11, 8
sw x1, 0(x10)
lw x2, 0(x10)
li x20, 36
# check x1 == 50, x2 == 50
 
done: j done