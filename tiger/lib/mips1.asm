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
