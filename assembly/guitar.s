addi $s0, $0,  0            # song pointer
addi $s2, $0,  4096         # ms timer MMIO
addi $s3, $0,  70           # 'F'
addi $s4, $0,  80           # 'P'
addi $s5, $0,  0            # pluck 0 state
addi $s6, $0,  0            # pluck 1 state

# Initialize all four servos to 52
addi $t0, $0,  52
sw   $t0, 4100($0)
sw   $t0, 4104($0)
sw   $t0, 4108($0)
sw   $t0, 4112($0)

read_note:
    lw   $t0, 0($s0)
    bne  $t0, $0,  not_done
    j    done
not_done:
    bne  $t0, $s3, not_F
    j    handle_F
not_F:
    bne  $t0, $s4, not_P
    j    handle_P
not_P:
    addi $s0, $s0, 1
    j    read_note

handle_P:
    addi $s0, $s0, 2
    lw   $t0, 0($s0)
    addi $t0, $t0, -48
    addi $s0, $s0, 1

    jal  parse_timestamp
    add  $a0, $0,  $v0
    jal  wait_until

    bne  $t0, $0,  flip_p1
    addi $t9, $0,  1
    sub  $s5, $t9, $s5
    add  $t6, $0,  $s5
    addi $t8, $0,  4100
    j    p_emit
flip_p1:
    addi $t9, $0,  1
    sub  $s6, $t9, $s6
    add  $t6, $0,  $s6
    addi $t8, $0,  4104
p_emit:
    bne  $t6, $0,  p_high
    addi $t1, $0,  52
    sw   $t1, 0($t8)
    j    read_note
p_high:
    addi $t1, $0,  101
    sw   $t1, 0($t8)
    j    read_note

handle_F:
    addi $s0, $s0, 2
    lw   $t0, 0($s0)
    addi $t0, $t0, -48
    addi $s0, $s0, 1
    lw   $t6, 0($s0)
    addi $t6, $t6, -48
    addi $s0, $s0, 1

    jal  parse_timestamp
    add  $a0, $0,  $v0
    jal  wait_until

    bne  $t0, $0,  f0_high
    addi $t1, $0,  52
    sw   $t1, 4108($0)
    j    f1_emit
f0_high:
    addi $t1, $0,  101
    sw   $t1, 4108($0)
f1_emit:
    bne  $t6, $0,  f1_high
    addi $t1, $0,  52
    sw   $t1, 4112($0)
    j    read_note
f1_high:
    addi $t1, $0,  101
    sw   $t1, 4112($0)
    j    read_note

done:
    j    done

parse_timestamp:
    addi $v0, $0,  0
    addi $t5, $0,  48           # '0'
    addi $t2, $0,  32           # ' '
pt_skip:
    lw   $t1, 0($s0)
    bne  $t1, $t2, pt_loop
    addi $s0, $s0, 1
    j    pt_skip
pt_loop:
    lw   $t1, 0($s0)
    blt  $t1, $t5, pt_done
    sll  $t3, $v0, 3
    sll  $t4, $v0, 1
    add  $v0, $t3, $t4
    sub  $t1, $t1, $t5
    add  $v0, $v0, $t1
    addi $s0, $s0, 1
    j    pt_loop
pt_done:
    jr   $ra

wait_until:
    lw   $t7, 0($s2)
    blt  $t7, $a0, wait_until
    jr   $ra