move_servo:
    addi $a0, $0, 52
    addi $a1, $0, 4096
    sw $a0, 0($a1)
    jal wait
    addi $a0, $0, 101
    sw $a0, 0($a1)
    jal wait
    j move_servo


wait:
    addi $t0, $0, 1
    sll $t0, $t0, 22

loop:
    addi $t0, $t0, -1
    bne $t0, $0, loop

    jr $ra
