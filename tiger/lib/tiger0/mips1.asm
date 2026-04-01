
.text
.globl main

main:
  addi $t0, $zero, 10
  addi $t1, $zero, 3
  add $t2, $t0, $t1
  addi $t3, $zero, 0
  addi $t4, $zero, 10
  sub $t5, $t3, $t4
  mul $t6, $t2, $t5
  addi $v0, $zero, 1
  move $a0, $t6
  syscall
  li $v0, 10
  syscall
