addi $sp, $0,  3072 # RAM scratch base (above song data)
addi $s2, $0,  4096 # ms timer MMIO
addi $s3, $0,  70   # 'F'
addi $s4, $0,  80   # 'P'
addi $s5, $0,  4    # N_PLUCK
addi $s6, $0,  5    # N_FRET

# wait until BTNC presse
addi $t9, $0,  4097
wait_btnc:
    lw   $t8, 0($t9)
    bne  $t8, $0,  btnc_pressed
    j    wait_btnc
btnc_pressed:
    lw   $s7, 0($s2)

# look up song start in offset table using selected (MMIO 4098)
addi $t9, $0,  4098
lw   $t8, 0($t9)
lw   $s0, 0($t8)

#set pluck memory to 0
addi $t0, $0,  0
init_ps_body:
    sll  $t1, $t0, 2
    add  $t2, $sp, $t1
    sw   $0,  0($t2)
    addi $t0, $t0, 1
    bne  $t0, $s5, init_ps_body

# init pluck servos to 52 (rest placeholder)
addi $t0, $0,  0
addi $t2, $0,  52
init_pluck_sv:
    sll  $t3, $t0, 2
    addi $t4, $0,  4100
    add  $t4, $t4, $t3
    sw   $t2, 0($t4)
    addi $t0, $t0, 1
    bne  $t0, $s5, init_pluck_sv

# init fret servos to off position per-index
#   LSB(i)=0 (frets 1/3/5): off = 90 deg = 102
#   LSB(i)=1 (frets 2/4):   off = 0  deg = 77
sll  $t6, $s5, 2
addi $t0, $0,  0
addi $t7, $0,  1
init_fret_sv:
    sll  $t3, $t0, 2
    addi $t4, $0,  4100
    add  $t4, $t4, $t6
    add  $t4, $t4, $t3          # &fret_servo[i]
    and  $t9, $t0, $t7          # LSB(i)
    bne  $t9, $0,  init_fret_zero
    addi $t2, $0,  102
    j    init_fret_store
init_fret_zero:
    addi $t2, $0,  77
init_fret_store:
    sw   $t2, 0($t4)
    addi $t0, $t0, 1
    bne  $t0, $s6, init_fret_sv

#main parse branching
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

#handle plucking
handle_P:
    addi $s0, $s0, 2
    lw   $t0, 0($s0)
    addi $t0, $t0, -48          # pluck index
    addi $s0, $s0, 1

    jal  parse_timestamp
    add  $a0, $0,  $v0
    jal  wait_until

    sll  $t1, $t0, 2
    add  $t2, $sp, $t1
    lw   $t3, 0($t2)
    addi $t9, $0,  1
    sub  $t3, $t9, $t3          # toggle 0<->1
    sw   $t3, 0($t2)

    addi $t4, $0,  4100
    add  $t4, $t4, $t1          # &pluck_servo[idx]
    bne  $t3, $0,  p_high
    addi $t5, $0,  52
    sw   $t5, 0($t4)
    j    read_note
p_high:
    addi $t5, $0,  101
    sw   $t5, 0($t4)
    j    read_note

#handle fretting
handle_F:
    addi $s0, $s0, 2

    sll  $t8, $s5, 2
    add  $t8, $sp, $t8

    addi $t0, $0,  0            # i = 0

f_read_body:
    lw   $t2, 0($s0)
    addi $t2, $t2, -48          # fret value
    addi $s0, $s0, 1
    sll  $t3, $t0, 2
    add  $t4, $t8, $t3
    sw   $t2, 0($t4)
    addi $t0, $t0, 1
    bne  $t0, $s6, f_read_body

    jal  parse_timestamp
    add  $a0, $0,  $v0
    jal  wait_until

    # fret_servo_base = 4100 + 4*N_PLUCK
    sll  $t9, $s5, 2
    addi $t6, $0,  4100
    add  $t6, $t6, $t9

    addi $t0, $0,  0

f_write_body:
    sll  $t3, $t0, 2
    add  $t4, $t8, $t3          # &fret_input[i]
    lw   $t2, 0($t4)
    add  $t5, $t6, $t3          # &fret_servo[i]
    addi $t7, $0,  1
    and  $t9, $t0, $t7          # LSB(i): 0 for frets 1/3/5, 1 for frets 2/4
    bne  $t9, $t2, f_zero_deg   # LSB != input -> 0 deg
    addi $t1, $0,  102          # LSB == input -> 90 deg
    sw   $t1, 0($t5)
    j    f_next
f_zero_deg:
    addi $t1, $0,  77
    sw   $t1, 0($t5)
f_next:
    addi $t0, $t0, 1
    bne  $t0, $s6, f_write_body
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
    add  $t6, $a0, $s7
wait_until_loop:
    lw   $t7, 0($s2)
    blt  $t7, $t6, wait_until_loop
    jr   $ra
