.option norvc
.section .text
.globl _start

_start:

# ----------------------------
# INITIALIZE REGISTERS
# ----------------------------
addi x1, x0, 10
addi x2, x0, 4
addi x3, x0, 2

# ----------------------------
# R-TYPE
# ----------------------------
add  x4, x1, x2
sub  x5, x1, x2
and  x6, x1, x2
or   x7, x1, x2
xor  x8, x1, x2
sll  x9, x2, x3
srl  x10, x9, x3
sra  x11, x9, x3
slt  x12, x2, x1
sltu x13, x2, x1

# ----------------------------
# I-TYPE
# ----------------------------
addi x14, x1, 5
andi x15, x1, 3
ori  x16, x1, 3
xori x17, x1, 3
slti x18, x2, 10
sltiu x19, x2, 10

# ----------------------------
# SHIFT
# ----------------------------
addi x20, x0, 16
slli x21, x20, 2
srli x22, x20, 2
srai x23, x20, 2

# ----------------------------
# U-TYPE
# ----------------------------
lui   x24, 0x12345
auipc x25, 0x1

# ----------------------------
# LOAD / STORE BASE
# ----------------------------
lui x20, 0x80001

# ----------------------------
# STORE
# ----------------------------
sb x1, 0(x20)
sh x2, 2(x20)
sw x3, 4(x20)

addi x26, x0, -1
sb x26, 8(x20)

# ----------------------------
# LOAD
# ----------------------------
lb  x27, 0(x20)
lbu x28, 0(x20)
lh  x29, 4(x20)
lhu x30, 4(x20)
lw  x31, 4(x20)

lb  x5, 8(x20)
lbu x6, 8(x20)

# ==================================================
# ?? BRANCH TEST (WORKING)
# ==================================================

addi x7, x0, 5
addi x8, x0, 5

beq x7, x8, label1

# ? skipped
addi x9,  x0, 111
addi x10, x0, 222
addi x11, x0, 333

label1:

# ? executed
addi x12, x0, 444
addi x13, x0, 555

# ==================================================
# ?? JAL TEST (YOUR REQUIREMENT)
# ==================================================

jal x14, jal_label   # jump ? skip next 2 instructions

# ? THESE 2 SHOULD BE SKIPPED
addi x15, x0, 111
addi x16, x0, 222

# ==================================================
jal_label:

# ? THESE 3 SHOULD EXECUTE
addi x17, x0, 333
addi x18, x0, 444
addi x19, x0, 555

# ==================================================

# ----------------------------
# END
# ----------------------------
end:
    la t0, tohost
    li t1, 1
    sw t1, 0(t0)
    ebreak

# ----------------------------
# DATA
# ----------------------------
.section .data
.align 3

.globl tohost
tohost: .word 0

.globl fromhost
fromhost: .word 0
