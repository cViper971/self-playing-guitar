    addi $s0, $0, 0             # song pointer (RAM byte index)
    addi $s1, $0, 4096          # servo duty MMIO
    addi $s2, $0, 4100          # ms timer MMIO
    addi $s3, $0, 70            # 'F'
    addi $s4, $0, 80            # 'P'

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

handle_F:
    addi $s0, $s0, 1
    jal  parse_timestamp
    add  $a0, $0,  $v0
    jal  wait_until
    addi $a0, $0,  52
    sw   $a0, 0($s1)
    j    read_note

handle_P:
    addi $s0, $s0, 1            # skip 'P'
    jal  parse_timestamp
    add  $a0, $0,  $v0
    jal  wait_until
    addi $a0, $0,  101          # P duty
    sw   $a0, 0($s1)
    j    read_note

done:
    j    done


parse_timestamp:
    addi $v0, $0,  0
    addi $s0, $s0, 1
    addi $t2, $0,  10           # '\n'
    addi $t5, $0,  48           # '0'
pt_loop:
    lw   $t1, 0($s0)
    bne  $t1, $t2, pt_digit
    j    pt_done
pt_digit:
    sll  $t3, $v0, 3
    sll  $t4, $v0, 1
    add  $v0, $t3, $t4
    sub  $t1, $t1, $t5
    add  $v0, $v0, $t1
    addi $s0, $s0, 1
    j    pt_loop
pt_done:
    addi $s0, $s0, 1
    jr   $ra

wait_until:
    lw   $t7, 0($s2)
    blt  $t7, $a0, wait_until
    jr   $ra
