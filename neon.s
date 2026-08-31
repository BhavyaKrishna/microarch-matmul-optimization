	.arch armv8-a
	.file	"matmul_blocked.c"
	.text
	.align	2
	.p2align 4,,11
	.global	matmul_blocked
	.type	matmul_blocked, %function
matmul_blocked:
.LFB39:
	.cfi_startproc
	cmp	w3, 0
	ble	.L29
	stp	x29, x30, [sp, -224]!
	.cfi_def_cfa_offset 224
	.cfi_offset 29, -224
	.cfi_offset 30, -216
	mov	w10, 0
	mov	x29, sp
	stp	x23, x24, [sp, 48]
	.cfi_offset 23, -176
	.cfi_offset 24, -168
	mov	w24, w3
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -208
	.cfi_offset 20, -200
	mov	x19, x2
	ubfiz	x20, x24, 3, 32
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -192
	.cfi_offset 22, -184
	mov	w21, w10
	mov	w22, w4
	stp	x25, x26, [sp, 64]
	.cfi_offset 25, -160
	.cfi_offset 26, -152
	sbfiz	x25, x3, 3, 32
	mov	x26, x0
	stp	x27, x28, [sp, 80]
	.cfi_offset 27, -144
	.cfi_offset 28, -136
	sxtw	x27, w3
	mov	x28, x1
	mov	x3, x2
.L5:
	mov	x0, x3
	mov	x2, x20
	mov	w1, 0
	add	w21, w21, 1
	bl	memset
	add	x3, x0, x25
	cmp	w24, w21
	bne	.L5
	sxtw	x6, w22
	mov	w23, 0
	mov	w10, w21
	mov	x8, x6
	sbfiz	x0, x6, 3, 32
	str	x0, [sp, 128]
	mul	w13, w6, w24
	mov	x0, x26
	sbfiz	x4, x24, 4, 32
	mov	x26, x25
	mov	w30, w23
	mov	x25, x0
	sxtw	x7, w13
	mov	w2, 0
	mov	x3, 0
	mov	w5, 0
	str	wzr, [sp, 124]
.L4:
	str	w30, [sp, 144]
	add	w30, w30, w8
	cmp	w30, w5
	ble	.L16
	add	x0, x19, x3, lsl 3
	add	x9, x25, w2, sxtw 3
	mov	w12, w8
	str	w30, [sp, 116]
	mov	w30, w24
	str	x0, [sp, 136]
	mov	w0, w8
	mov	w1, 0
	str	xzr, [sp, 104]
	str	w5, [sp, 148]
	stp	x3, x7, [sp, 152]
.L18:
	cmp	w1, w12
	bge	.L14
	mov	x3, x9
	mov	w7, w0
	mov	w5, 0
	mov	w11, 0
	stp	x9, x6, [sp, 168]
	str	x19, [sp, 184]
	str	w1, [sp, 192]
.L17:
	sub	w15, w7, w11
	ldr	w21, [sp, 144]
	ldr	x1, [sp, 104]
	sub	w14, w15, #1
	and	w22, w15, -2
	cmp	w14, 2
	add	w22, w22, w11
	lsr	w23, w15, 1
	csel	w22, w11, w22, ls
	add	x1, x1, w5, sxtw
	add	w17, w22, 2
	add	w16, w22, 1
	ldr	x6, [sp, 136]
	add	x24, x28, x1, lsl 3
	mul	w18, w22, w30
	ldr	w1, [sp, 124]
	mul	w20, w30, w17
	lsl	x23, x23, 4
	madd	w19, w22, w30, w30
	and	w15, w15, 1
	mov	x9, x3
	str	w22, [sp, 120]
	str	w5, [sp, 196]
	str	x3, [sp, 200]
	stp	w10, w13, [sp, 208]
	stp	w2, w0, [sp, 216]
	.p2align 3,,7
.L15:
	ldr	w0, [sp, 120]
	add	w13, w16, w1
	add	w22, w1, w17
	add	x5, x9, x23
	add	w10, w0, w1
	add	x13, x25, w13, sxtw 3
	ldr	x3, [sp, 104]
	add	x22, x25, w22, sxtw 3
	mov	x8, x24
	add	x10, x25, w10, sxtw 3
	.p2align 3,,7
.L12:
	ldr	d2, [x6, x3, lsl 3]
	cmp	w11, w7
	bge	.L7
	cmp	w14, 2
	bls	.L8
	movi	v1.2d, 0
	mov	x2, x9
	mov	x0, x8
	.p2align 3,,7
.L9:
	ldr	d3, [x0, x27, lsl 3]
	ldr	d0, [x0]
	add	x0, x0, x4
	ldr	q4, [x2], 16
	ins	v0.d[1], v3.d[0]
	fmla	v1.2d, v0.2d, v4.2d
	cmp	x5, x2
	bne	.L9
	faddp	d1, v1.2d
	fadd	d2, d2, d1
	cbz	w15, .L7
.L8:
	add	w0, w18, w3
	ldr	d1, [x10]
	ldr	d0, [x28, w0, sxtw 3]
	fmadd	d2, d1, d0, d2
	cmp	w16, w7
	bge	.L7
	add	w0, w19, w3
	ldr	d0, [x13]
	ldr	d1, [x28, w0, sxtw 3]
	fmadd	d2, d1, d0, d2
	cmp	w17, w7
	bge	.L7
	add	w2, w3, w20
	ldr	d0, [x22]
	ldr	d1, [x28, w2, sxtw 3]
	fmadd	d2, d1, d0, d2
.L7:
	str	d2, [x6, x3, lsl 3]
	add	x3, x3, 1
	add	x8, x8, 8
	cmp	w12, w3
	bgt	.L12
	ldr	w0, [sp, 116]
	add	w21, w21, 1
	add	x6, x6, x26
	add	w1, w1, w30
	add	x9, x9, x26
	cmp	w21, w0
	bne	.L15
	ldp	w2, w0, [sp, 216]
	ldr	x1, [sp, 128]
	add	w11, w11, w0
	ldr	x3, [sp, 200]
	add	w7, w7, w0
	ldp	w10, w13, [sp, 208]
	add	x3, x3, x1
	ldr	w5, [sp, 196]
	add	w5, w5, w13
	cmp	w11, w10
	blt	.L17
	ldp	x9, x6, [sp, 168]
	ldr	x19, [sp, 184]
	ldr	w1, [sp, 192]
.L14:
	ldr	x3, [sp, 104]
	add	w1, w1, w0
	add	w12, w12, w0
	add	x3, x3, x6
	str	x3, [sp, 104]
	cmp	w1, w10
	blt	.L18
	ldp	x3, x7, [sp, 152]
	mov	w24, w30
	ldr	w5, [sp, 148]
	mov	w8, w0
	ldr	w30, [sp, 116]
.L16:
	ldr	w0, [sp, 124]
	add	w5, w5, w8
	add	x3, x3, x7
	add	w2, w2, w13
	add	w0, w0, w13
	str	w0, [sp, 124]
	cmp	w10, w30
	bgt	.L4
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x23, x24, [sp, 48]
	ldp	x25, x26, [sp, 64]
	ldp	x27, x28, [sp, 80]
	ldp	x29, x30, [sp], 224
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 27
	.cfi_restore 28
	.cfi_restore 25
	.cfi_restore 26
	.cfi_restore 23
	.cfi_restore 24
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
.L29:
	ret
	.cfi_endproc
.LFE39:
	.size	matmul_blocked, .-matmul_blocked
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align	3
.LC0:
	.string	"block size must be a positive divisor of %d (got %d)\n"
	.align	3
.LC1:
	.string	"block=%d C[0]=%f C[last]=%f\n"
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB40:
	.cfi_startproc
	stp	x29, x30, [sp, -48]!
	.cfi_def_cfa_offset 48
	.cfi_offset 29, -48
	.cfi_offset 30, -40
	mov	x29, sp
	stp	x21, x22, [sp, 32]
	cmp	w0, 1
	.cfi_offset 21, -16
	.cfi_offset 22, -8
	bgt	.L46
	mov	w22, 32
	stp	x19, x20, [sp, 16]
	.cfi_offset 20, -24
	.cfi_offset 19, -32
.L34:
	mov	x0, 2097152
	bl	malloc
	mov	x20, x0
	mov	x0, 2097152
	bl	malloc
	mov	x19, x0
	mov	x0, 2097152
	bl	malloc
	mov	x21, x0
	fmov	v1.2d, 1.0e+0
	mov	x1, 0
	fmov	v0.2d, 2.0e+0
	.p2align 3,,7
.L37:
	str	q1, [x20, x1]
	str	q0, [x19, x1]
	add	x1, x1, 16
	cmp	x1, 2097152
	bne	.L37
	mov	w4, w22
	mov	x1, x19
	mov	x0, x20
	mov	x2, x21
	mov	w3, 512
	bl	matmul_blocked
	add	x3, x21, 2064384
	ldr	d0, [x21]
	mov	w2, w22
	adrp	x1, .LC1
	add	x1, x1, :lo12:.LC1
	mov	w0, 2
	ldr	d1, [x3, 32760]
	bl	__printf_chk
	mov	x0, x20
	bl	free
	mov	x0, x19
	bl	free
	mov	x0, x21
	bl	free
	ldp	x19, x20, [sp, 16]
	.cfi_restore 20
	.cfi_restore 19
	mov	w0, 0
.L33:
	ldp	x21, x22, [sp, 32]
	ldp	x29, x30, [sp], 48
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 21
	.cfi_restore 22
	.cfi_def_cfa_offset 0
	ret
.L46:
	.cfi_restore_state
	ldr	x0, [x1, 8]
	mov	w2, 10
	mov	x1, 0
	bl	strtol
	mov	x4, x0
	mov	w22, w0
	cmp	w0, 0
	ble	.L35
	mov	w2, 512
	sdiv	w1, w2, w0
	msub	w1, w1, w0, w2
	cbz	w1, .L45
.L35:
	adrp	x5, :got:stderr
	ldr	x5, [x5, :got_lo12:stderr]
	adrp	x2, .LC0
	mov	w3, 512
	add	x2, x2, :lo12:.LC0
	mov	w1, 2
	ldr	x0, [x5]
	bl	__fprintf_chk
	mov	w0, 1
	b	.L33
.L45:
	stp	x19, x20, [sp, 16]
	.cfi_offset 20, -24
	.cfi_offset 19, -32
	b	.L34
	.cfi_endproc
.LFE40:
	.size	main, .-main
	.ident	"GCC: (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0"
	.section	.note.GNU-stack,"",@progbits
