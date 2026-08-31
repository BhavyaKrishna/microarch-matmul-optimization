	.arch armv8-a+sve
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
	ble	.L26
	stp	x29, x30, [sp, -128]!
	.cfi_def_cfa_offset 128
	.cfi_offset 29, -128
	.cfi_offset 30, -120
	mov	x29, sp
	stp	x25, x26, [sp, 64]
	.cfi_offset 25, -64
	.cfi_offset 26, -56
	mov	w25, w3
	sxtw	x26, w3
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -112
	.cfi_offset 20, -104
	sbfiz	x19, x3, 3, 32
	mov	w20, w4
	mov	x3, x2
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -96
	.cfi_offset 22, -88
	mov	x22, x2
	stp	x23, x24, [sp, 48]
	.cfi_offset 23, -80
	.cfi_offset 24, -72
	mov	x24, x0
	mov	x23, x1
	stp	x27, x28, [sp, 80]
	.cfi_offset 27, -48
	.cfi_offset 28, -40
	ubfiz	x27, x25, 3, 32
	mov	w21, 0
.L5:
	mov	x0, x3
	mov	x2, x27
	mov	w1, 0
	add	w21, w21, 1
	bl	memset
	add	x3, x0, x19
	cmp	w25, w21
	bne	.L5
	mul	w7, w20, w21
	cntb	x1
	sbfiz	x30, x20, 3, 32
	sxtw	x8, w20
	mul	x4, x26, x1
	mov	x26, x30
	sxtw	x11, w7
	mov	w3, 0
	mov	x2, 0
	mov	w1, 0
	mov	w12, 0
	cntd	x5
	asr	x0, x19, 3
	ptrue	p1.b, all
	index	z3.d, #0, x0
.L4:
	mov	w27, w12
	add	w12, w12, w20
	cmp	w12, w1
	ble	.L13
	add	x9, x24, w3, sxtw 3
	add	x28, x22, x2, lsl 3
	mov	w16, w20
	mov	w13, w1
	mov	x10, x2
	mov	x6, x11
	mov	x25, 0
	mov	w0, 0
.L15:
	cmp	w0, w16
	bge	.L11
	mov	x11, x9
	mov	w15, w20
	mov	x30, x9
	str	w0, [sp, 108]
	mov	x0, x10
	mov	x10, x8
	mov	w1, 0
	mov	w14, 0
.L14:
	add	x18, x25, w1, sxtw
	mov	x9, x11
	mov	x17, x28
	mov	w2, w27
	add	x18, x23, x18, lsl 3
	str	x11, [sp, 112]
	mov	x11, x10
	stp	w21, w27, [sp, 120]
	sub	w8, w15, w14
	whilelo	p2.d, xzr, x8
	.p2align 3,,7
.L12:
	mov	x27, x18
	mov	x21, x25
	str	w2, [sp, 104]
	.p2align 3,,7
.L9:
	ldr	d2, [x17, x21, lsl 3]
	cmp	w14, w15
	bge	.L7
	mov	x10, x27
	mov	x2, 0
	mov	p0.b, p2.b
	mov	z0.d, #0
	.p2align 3,,7
.L8:
	ld1d	z4.d, p0/z, [x9, x2, lsl 3]
	ld1d	z1.d, p0/z, [x10, z3.d, lsl 3]
	add	x2, x2, x5
	fmla	z0.d, p0/m, z1.d, z4.d
	add	x10, x10, x4
	whilelo	p0.d, x2, x8
	b.any	.L8
	faddv	d0, p1, z0.d
	fadd	d2, d2, d0
.L7:
	str	d2, [x17, x21, lsl 3]
	add	x21, x21, 1
	add	x27, x27, 8
	cmp	w16, w21
	bgt	.L9
	ldr	w2, [sp, 104]
	add	x17, x17, x19
	add	x9, x9, x19
	add	w2, w2, 1
	cmp	w2, w12
	bne	.L12
	mov	x10, x11
	add	w14, w14, w20
	ldr	x11, [sp, 112]
	add	w15, w15, w20
	ldp	w21, w27, [sp, 120]
	add	w1, w1, w7
	add	x11, x11, x26
	cmp	w14, w21
	blt	.L14
	mov	x8, x10
	mov	x10, x0
	ldr	w0, [sp, 108]
	mov	x9, x30
.L11:
	add	w0, w0, w20
	add	w16, w16, w20
	add	x25, x25, x8
	cmp	w0, w21
	blt	.L15
	mov	w1, w13
	mov	x2, x10
	mov	x11, x6
.L13:
	add	w1, w1, w20
	add	x2, x2, x11
	add	w3, w3, w7
	cmp	w21, w12
	bgt	.L4
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x23, x24, [sp, 48]
	ldp	x25, x26, [sp, 64]
	ldp	x27, x28, [sp, 80]
	ldp	x29, x30, [sp], 128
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
.L26:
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
	bgt	.L40
	mov	w22, 32
	stp	x19, x20, [sp, 16]
	.cfi_offset 20, -24
	.cfi_offset 19, -32
.L28:
	mov	x0, 2097152
	bl	malloc
	mov	x20, x0
	mov	x0, 2097152
	bl	malloc
	mov	x19, x0
	mov	x0, 2097152
	bl	malloc
	mov	x21, x0
	mov	x1, 0
	cntd	x3
	mov	w2, 262144
	fmov	z1.d, #1.0e+0
	whilelo	p0.d, wzr, w2
	fmov	z0.d, #2.0e+0
	.p2align 3,,7
.L31:
	st1d	z1.d, p0, [x20, x1, lsl 3]
	st1d	z0.d, p0, [x19, x1, lsl 3]
	add	x1, x1, x3
	whilelo	p0.d, w1, w2
	b.any	.L31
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
.L27:
	ldp	x21, x22, [sp, 32]
	ldp	x29, x30, [sp], 48
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 21
	.cfi_restore 22
	.cfi_def_cfa_offset 0
	ret
.L40:
	.cfi_restore_state
	ldr	x0, [x1, 8]
	mov	w2, 10
	mov	x1, 0
	bl	strtol
	mov	x4, x0
	mov	w22, w0
	cmp	w0, 0
	ble	.L29
	mov	w2, 512
	sdiv	w1, w2, w0
	msub	w1, w1, w0, w2
	cbz	w1, .L39
.L29:
	adrp	x5, :got:stderr
	ldr	x5, [x5, :got_lo12:stderr]
	adrp	x2, .LC0
	mov	w3, 512
	add	x2, x2, :lo12:.LC0
	mov	w1, 2
	ldr	x0, [x5]
	bl	__fprintf_chk
	mov	w0, 1
	b	.L27
.L39:
	stp	x19, x20, [sp, 16]
	.cfi_offset 20, -24
	.cfi_offset 19, -32
	b	.L28
	.cfi_endproc
.LFE40:
	.size	main, .-main
	.ident	"GCC: (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0"
	.section	.note.GNU-stack,"",@progbits
