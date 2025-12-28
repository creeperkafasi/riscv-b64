.section .text
.global add
.global add_vector
.global dot
.global mat_mul

add:
    add a0, a0, a1
    ret

# a0 -> int* a
# a1 -> int* b
# a2 -> int len
add_vector:
    lw t0, 0(a0)
    lw t1, 0(a1)

    add t0, t0, t1
    sw t0, 0(a0)

    addi a0, a0, 4  # a pointer'ı 1 ileri
    addi a1, a1, 4  # b pointer'ı 1 ileri
    addi a2, a2, -1 # counter -= 1
    bgtz a2, add_vector # counter 0 değilse yukarı atla
    ret

# a0 -> int* a
# a1 -> int* b
# a2 -> int len
dot:
    li t2, 0
dot_loop:
    lw t0, 0(a0)
    lw t1, 0(a1)

    mul t0, t0, t1
    add t2, t2, t0

    addi a0, a0, 4
    addi a1, a1, 4
    addi a2, a2, -1
    bgtz a2, dot_loop
    
    mv a0, t2
    ret

# a0 -> int* mat1
# a1, a2 -> w1, h1
# a3 -> int* mat2
# a4, a5 -> w2, h2
# a6 -> out
mat_mul:
    mul t0, a2, a4 # counter = h1 * w2

    li t2, 0 # t2 = i
    li t3, 0 # t3 = j
    
    beq a1, a5, mat_mul_loop1 # if w1 == h2 then continue
    # otherwise we return an error
    li a0, 1 # dimension error
    ret

mat_mul_loop1: # c_ij, t0 times
    # i will use k (a1) as the counter and reset it using h2 (a5)
    li a1, 0
    # c[i*w+ j] = for k in 0..n: a[i,k] * b[k,j]

    li t1, 0 # c_ij = 0
mat_mul_loop2:
    # a[i,k] = mat1 + i*w1 + k
    mul t4, t2, a5 # i*w1 (w1 == h2)
    add t4, t4, a1 # +k
    slli t4, t4, 2 # <<2 = *4 = sizeof(int)
    add t4, t4, a0 # +mat1
    lw t4, 0(t4)
    
    # b[k,j] = mat2 + k*w2 + j
    mul t5, a1, a4 # k*w2
    add t5, t5, t3 # +j
    slli t5, t5, 2 # <<2 = *4 = sizeof(int)
    add t5, t5, a3 # +mat2
    lw t5, 0(t5)

    # a_ik * b_kj
    mul t4, t4, t5

    # accumulate to t1
    add t1, t1, t4

    # end loop2
    addi a1, a1, 1
    blt a1, a5, mat_mul_loop2

    sw t1, 0(a6) # store in the out pointer
    addi a6, a6, 4 # move the out pointer to next c_ij value

    # inc j
    addi t3, t3, 1

    # maybe wrap j and inc i
    blt t3, a4, dont_wrap_j
    li t3, 0
    addi t2, t2, 1
dont_wrap_j:

    # end loop1
    addi t0, t0, -1
    bnez t0, mat_mul_loop1

    li a0, 0 # no error
    ret