.section .data
    b64_alphabet: # lookup table
        .ascii "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

.section .text
.global b64_encode_block

# a0 -> input of 3 bytes
# a1 -> output of 4 bytes
# a2 -> the number of bytes to encode
b64_encode_block:

    la t0, b64_alphabet

    # a1[0] = a0[0] >> 2                       -  İlk 6 bit

    lb t1, 0(a0)
    srli t1, t1, 2
    
    add t1, t0, t1  # Offset olarak kullan
    lb t1, 0(t1)

    sb t1, 0(a1)    # a1[0]'a yaz
    
    # a1[1] = (a0[0] & 3) << 4 | a0[1] >> 4    -  Son 2 bit ile İlk 4 bit

    lb t1, 0(a0)    # a0[0]
    andi t1, t1, 3  # & 3
    slli t1, t1, 4  # << 4
    
    lb t2, 1(a0)    # a0[1]
    srli t2, t2, 4  # >> 4

    or t1, t1, t2   # sol | sağ

    add t1, t0, t1  # Offset olarak kullan
    lb t1, 0(t1)

    sb t1, 1(a1)    # a1[1]'e yaz

    # Bitti mi?
    addi a2, a2, -1
    beqz a2, b64_encode_block_padding1

    # a1[2] = (a0[1] & 15) << 2 | a0[2] >> 6   -  Son 4 bit ile İlk 2 bit

    lb t1, 1(a0)   # a0[1]
    andi t1, t1, 15 # & 15
    slli t1, t1, 2 # << 2

    lb t2, 2(a0)   # a0[1]
    srli t2, t2, 6 # >> 6

    or t1, t1, t2

    add t1, t0, t1  # Offset olarak kullan
    lb t1, 0(t1)

    sb t1, 2(a1)    # a1[2]'ye yaz

    # Bitti mi?
    addi a2, a2, -1
    beqz a2, b64_encode_block_padding2

    # a1[3] = a0[2] & 63                       -  Son 6 bit

    lb t1, 2(a0)    # a0[2]
    andi t1, t1, 63 # & 63

    add t1, t0, t1  # Offset olarak kullan
    lb t1, 0(t1)

    sb t1, 3(a1)    # a1[3]'e yaz

    ret

b64_encode_block_padding1:
    li t1, '='
    sb t1, 2(a1)

b64_encode_block_padding2:
    li t1, '='
    sb t1, 3(a1)

    ret