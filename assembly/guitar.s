    addi $s0, $0, 0         # song pointer (word address, starts at RAM[0])
    addi $s1, $0, 4096      # servo MMIO address
    addi $s3, $0, 0x46      # 'F'
    addi $s4, $0, 0x50      # 'P'

read_note:
    lw   $t0, 0($s0)
    beq  $t0, $0,  done     # 0x00 word = end of song
    beq  $t0, $s3, play_F
    beq  $t0, $s4, play_P
    addi $s0, $s0, 1        # skip space / digit / newline
    j    read_note

play_F:
    addi $a0, $0, 52
    sw   $a0, 0($s1)
    jal  wait
    addi $s0, $s0, 1
    j    read_note

play_P:
    addi $a0, $0, 101
    sw   $a0, 0($s1)
    jal  wait
    addi $s0, $s0, 1
    j    read_note

done:
    j    done


wait:
    addi $t0, $0, 1
    sll  $t0, $t0, 22

loop:
    addi $t0, $t0, -1
    bne  $t0, $0, loop

    jr   $ra
