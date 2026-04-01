# .text
# .globl main

# main:

#     li $t1, 42
#     li $t2, 100
#     mul $t3, $t1, $t1 #a *a
#     mul $t4, $t2, $t2 #b *b
#     mul $t5, $t1, $t2 #a *b
#     li $t6, 2
#     mul $t7, $t5, $t6 #2 *a *b
#     add $t8, $t3, $t4 # a*a + b*b
#     add $t9, $t8, $t7 # a*a + b*b + 2*a*b
#     addi $v0, $zero, 1

#     add $a0, $zero, $t9
#     syscall 

#     li $v0, 10
#     syscall
    

# .text
# .globl main

# main:
#   addi $t0, $zero, 42
#   addi $t1, $zero, 100
#   mul $t2, $t0, $t0
#   mul $t3, $t1, $t1
#   add $t4, $t2, $t3
#   addi $t5, $zero, 2
#   mul $t6, $t5, $t0
#   mul $t7, $t6, $t1
#   add $t8, $t4, $t7
#   addi $v0, $zero, 1
#   move $a0, $t8
#   syscall
#   li $v0, 10
#   syscall
    


# .text
# .globl main

# main:
#   addi $t0, $zero, 10
#   addi $t1, $zero, 5
#   addi $t2, $zero, 2
#   mul $t3, $t1, $t2
#   add $t4, $t0, $t3
#   addi $t5, $zero, 2
#   div $t6, $t4, $t5
#   addi $v0, $zero, 1
#   move $a0, $t6
#   syscall
#   li $v0, 10
#   syscall


# .text
# .globl main

# main:
#   addi $t0, $zero, 10
#   addi $t1, $zero, 5
#   addi $t2, $zero, 2
#   mul $t3, $t1, $t2
#   add $t4, $t0, $t3
#   addi $t5, $zero, 2
#   div $t6, $t4, $t5
#   addi $v0, $zero, 1
#   move $a0, $t6
#   syscall
#   li $v0, 10
#   syscall

# .text
# .globl main

# main:
#   addi $t0, $zero, 20
#   addi $t1, $zero, 5
#   addi $t2, $zero, 2
#   mul $t3, $t1, $t2
#   add $t4, $t0, $t3
#   addi $t5, $zero, 2
#   div $t6, $t4, $t5
#   addi $v0, $zero, 1
#   move $a0, $t6
#   syscall
#   li $v0, 10
#   syscall


.data
temp_10: .word 0
temp_11: .word 0
temp_12: .word 0
temp_13: .word 0
temp_14: .word 0
temp_15: .word 0
temp_16: .word 0
temp_17: .word 0
temp_18: .word 0
temp_19: .word 0
temp_20: .word 0
temp_21: .word 0
temp_22: .word 0

.text
.globl main

main:
  addi $t0, $zero, 1
  addi $t1, $zero, 2
  add $t2, $t0, $t1
  addi $t3, $zero, 3
  addi $t4, $zero, 4
  add $t5, $t3, $t4
  add $t6, $t2, $t5
  addi $t7, $zero, 5
  addi $t8, $zero, 6
  add $t9, $t7, $t8
  add $v1, $t6, $t9
  sw $v1, temp_10
  addi $v1, $zero, 7
  sw $v1, temp_11
  addi $v1, $zero, 8
  sw $v1, temp_12
  lw $t8, temp_11
  lw $t9, temp_12
  add $v1, $t8, $t9
  sw $v1, temp_13
  lw $t8, temp_10
  lw $t9, temp_13
  add $v1, $t8, $t9
  sw $v1, temp_14
  addi $v1, $zero, 9
  sw $v1, temp_15
  addi $v1, $zero, 10
  sw $v1, temp_16
  lw $t8, temp_15
  lw $t9, temp_16
  add $v1, $t8, $t9
  sw $v1, temp_17
  lw $t8, temp_14
  lw $t9, temp_17
  add $v1, $t8, $t9
  sw $v1, temp_18
  addi $v1, $zero, 11
  sw $v1, temp_19
  addi $v1, $zero, 12
  sw $v1, temp_20
  lw $t8, temp_19
  lw $t9, temp_20
  add $v1, $t8, $t9
  sw $v1, temp_21
  lw $t8, temp_18
  lw $t9, temp_21
  add $v1, $t8, $t9
  sw $v1, temp_22
  lw $t8, temp_22
  addi $v0, $zero, 1
  move $a0, $t8
  syscall
  li $v0, 10
  syscall
