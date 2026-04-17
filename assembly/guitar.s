    addi $s0, $0, 0
    addi $s1, $0, 4096
    addi $s3, $0, 70        # 'F'
    addi $s4, $0, 80        # 'P'

read_note:
    lw   $t0, 0($s0)
    bne  $t0, $0,  not_done
    j    done
not_done:
    bne  $t0, $s3, not_F
    j    play_F
not_F:
    bne  $t0, $s4, not_P
    j    play_P
not_P:
    addi $s0, $s0, 1
    j    read_note

play_F:
    addi $a0, $0, 52
    sw   $a0, 0($s1)
    addi $s0, $s0, 1
    jal  parse_duration
    add  $a0, $0, $v0
    jal  wait
    j    read_note

play_P:
    addi $a0, $0, 101
    sw   $a0, 0($s1)
    addi $s0, $s0, 1
    jal  parse_duration
    add  $a0, $0, $v0
    jal  wait
    j    read_note

done:
    j    done


parse_duration:
    addi $v0, $0, 0
    addi $s0, $s0, 1        # skip space
    addi $t2, $0, 10        # '\n'
    addi $t5, $0, 48        # '0'
pd_loop:
    lw   $t1, 0($s0)
    bne  $t1, $t2, pd_digit
    j    pd_done
pd_digit:
    sll  $t3, $v0, 3
    sll  $t4, $v0, 1
    add  $v0, $t3, $t4
    sub  $t1, $t1, $t5
    add  $v0, $v0, $t1
    addi $s0, $s0, 1
    j    pd_loop
pd_done:
    addi $s0, $s0, 1
    jr   $ra


wait:
    sll  $t0, $a0, 14

loop:
    addi $t0, $t0, -1
    bne  $t0, $0, loop

    jr   $ra
