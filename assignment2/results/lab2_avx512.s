	.file	"lab2.c"
	.text
	.p2align 4
	.globl	componentwise_multiply_real_scalar
	.type	componentwise_multiply_real_scalar, @function
componentwise_multiply_real_scalar:
.LFB9596:
	.cfi_startproc
	endbr64
	movzwl	%cx, %r9d
	testw	%cx, %cx
	je	.L5
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3:
	movswl	(%rdi,%rax,2), %ecx
	movswl	(%rsi,%rax,2), %r8d
	imull	%r8d, %ecx
	sarl	$15, %ecx
	movw	%cx, (%rdx,%rax,2)
	addq	$1, %rax
	cmpl	%eax, %r9d
	jg	.L3
.L5:
	ret
	.cfi_endproc
.LFE9596:
	.size	componentwise_multiply_real_scalar, .-componentwise_multiply_real_scalar
	.p2align 4
	.globl	componentwise_multiply_real_scalar_round
	.type	componentwise_multiply_real_scalar_round, @function
componentwise_multiply_real_scalar_round:
.LFB9597:
	.cfi_startproc
	endbr64
	testw	%cx, %cx
	je	.L11
	movzwl	%cx, %ecx
	leaq	(%rcx,%rcx), %r9
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L9:
	movswl	(%rdi,%rcx), %eax
	movswl	(%rsi,%rcx), %r8d
	imull	%r8d, %eax
	addl	$16384, %eax
	sarl	$15, %eax
	movw	%ax, (%rdx,%rcx)
	addq	$2, %rcx
	cmpq	%rcx, %r9
	jne	.L9
.L11:
	ret
	.cfi_endproc
.LFE9597:
	.size	componentwise_multiply_real_scalar_round, .-componentwise_multiply_real_scalar_round
	.p2align 4
	.globl	componentwise_multiply_real_scalar_autovec
	.type	componentwise_multiply_real_scalar_autovec, @function
componentwise_multiply_real_scalar_autovec:
.LFB9598:
	.cfi_startproc
	endbr64
	movq	%rdi, %r8
	movq	%rsi, %rdi
	movq	%rdx, %rsi
	movl	%ecx, %edx
	movzwl	%cx, %ecx
	testw	%dx, %dx
	je	.L55
	leal	-1(%rcx), %eax
	movl	%ecx, %r10d
	cmpl	$14, %eax
	jbe	.L23
	leaq	2(%rdi), %r11
	movq	%rsi, %r9
	subq	%r11, %r9
	cmpq	$60, %r9
	jbe	.L23
	leaq	2(%r8), %r11
	movq	%rsi, %r9
	subq	%r11, %r9
	cmpq	$60, %r9
	jbe	.L23
	cmpl	$30, %eax
	jbe	.L24
	vmovdqa64	.LC0(%rip), %zmm3
	movl	%ecx, %r9d
	xorl	%eax, %eax
	shrl	$5, %r9d
	salq	$6, %r9
	.p2align 4,,10
	.p2align 3
.L16:
	vpmovsxwd	(%rdi,%rax), %zmm0
	vpmovsxwd	(%r8,%rax), %zmm1
	vmovdqu16	(%r8,%rax), %zmm6
	vmovdqu16	(%rdi,%rax), %zmm7
	vpmulld	%zmm0, %zmm1, %zmm1
	vextracti64x4	$0x1, %zmm7, %ymm2
	vextracti64x4	$0x1, %zmm6, %ymm0
	vpmovsxwd	%ymm0, %zmm0
	vpmovsxwd	%ymm2, %zmm2
	vpmulld	%zmm2, %zmm0, %zmm0
	vpsrad	$15, %zmm1, %zmm1
	vpsrad	$15, %zmm0, %zmm0
	vpermt2w	%zmm0, %zmm3, %zmm1
	vmovdqu16	%zmm1, (%rsi,%rax)
	addq	$64, %rax
	cmpq	%rax, %r9
	jne	.L16
	movl	%ecx, %r9d
	andl	$-32, %r9d
	andl	$31, %edx
	movl	%r9d, %r11d
	je	.L54
	movl	%ecx, %r10d
	subl	%r9d, %r10d
	leal	-1(%r10), %eax
	cmpl	$14, %eax
	jbe	.L18
.L15:
	vmovdqu16	(%r8,%r9,2), %ymm4
	vpmulhw	(%rdi,%r9,2), %ymm4, %ymm0
	vpmullw	(%rdi,%r9,2), %ymm4, %ymm2
	vpunpcklwd	%ymm0, %ymm2, %ymm1
	vpunpckhwd	%ymm0, %ymm2, %ymm2
	movl	$65535, %eax
	vperm2i128	$32, %ymm2, %ymm1, %ymm0
	vperm2i128	$49, %ymm2, %ymm1, %ymm1
	vpsrad	$15, %ymm1, %ymm2
	vpsrad	$15, %ymm0, %ymm0
	vmovd	%eax, %xmm1
	movl	%r10d, %eax
	vpbroadcastd	%xmm1, %ymm1
	andl	$-16, %eax
	vpand	%ymm0, %ymm1, %ymm0
	vpand	%ymm2, %ymm1, %ymm1
	addl	%eax, %r11d
	andl	$15, %r10d
	vpackusdw	%ymm1, %ymm0, %ymm0
	vpermq	$216, %ymm0, %ymm0
	vmovdqu16	%ymm0, (%rsi,%r9,2)
	je	.L54
.L18:
	movslq	%r11d, %rdx
	movswl	(%r8,%rdx,2), %r9d
	movswl	(%rdi,%rdx,2), %r10d
	leaq	(%rdx,%rdx), %rax
	imull	%r10d, %r9d
	sarl	$15, %r9d
	movw	%r9w, (%rsi,%rdx,2)
	leal	1(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	2(%r8,%rax), %edx
	movswl	2(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 2(%rsi,%rax)
	leal	2(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	4(%r8,%rax), %edx
	movswl	4(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 4(%rsi,%rax)
	leal	3(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	6(%r8,%rax), %edx
	movswl	6(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 6(%rsi,%rax)
	leal	4(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	8(%r8,%rax), %edx
	movswl	8(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 8(%rsi,%rax)
	leal	5(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	10(%r8,%rax), %edx
	movswl	10(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 10(%rsi,%rax)
	leal	6(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	12(%r8,%rax), %edx
	movswl	12(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 12(%rsi,%rax)
	leal	7(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	14(%r8,%rax), %edx
	movswl	14(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 14(%rsi,%rax)
	leal	8(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	16(%r8,%rax), %edx
	movswl	16(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 16(%rsi,%rax)
	leal	9(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	18(%r8,%rax), %edx
	movswl	18(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 18(%rsi,%rax)
	leal	10(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	20(%r8,%rax), %edx
	movswl	20(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 20(%rsi,%rax)
	leal	11(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	22(%r8,%rax), %edx
	movswl	22(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 22(%rsi,%rax)
	leal	12(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	24(%r8,%rax), %edx
	movswl	24(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 24(%rsi,%rax)
	leal	13(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	26(%r8,%rax), %edx
	movswl	26(%rdi,%rax), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, 26(%rsi,%rax)
	leal	14(%r11), %edx
	cmpl	%edx, %ecx
	jle	.L54
	movswl	28(%r8,%rax), %edx
	movswl	28(%rdi,%rax), %ecx
	imull	%ecx, %edx
	sarl	$15, %edx
	movw	%dx, 28(%rsi,%rax)
	vzeroupper
	ret
	.p2align 4,,10
	.p2align 3
.L23:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L20:
	movswl	(%r8,%rax,2), %edx
	movswl	(%rdi,%rax,2), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, (%rsi,%rax,2)
	addq	$1, %rax
	cmpl	%eax, %ecx
	jg	.L20
	ret
	.p2align 4,,10
	.p2align 3
.L54:
	vzeroupper
.L55:
	ret
.L24:
	xorl	%r9d, %r9d
	xorl	%r11d, %r11d
	jmp	.L15
	.cfi_endproc
.LFE9598:
	.size	componentwise_multiply_real_scalar_autovec, .-componentwise_multiply_real_scalar_autovec
	.p2align 4
	.globl	componentwise_multiply_real_sse4
	.type	componentwise_multiply_real_sse4, @function
componentwise_multiply_real_sse4:
.LFB9599:
	.cfi_startproc
	endbr64
	shrw	$3, %cx
	je	.L63
	movzwl	%cx, %ecx
	xorl	%eax, %eax
	salq	$4, %rcx
	.p2align 4,,10
	.p2align 3
.L58:
	vmovdqa	(%rdi,%rax), %xmm1
	vpmulhrsw	(%rsi,%rax), %xmm1, %xmm0
	vmovdqa	%xmm0, (%rdx,%rax)
	addq	$16, %rax
	cmpq	%rax, %rcx
	jne	.L58
.L63:
	ret
	.cfi_endproc
.LFE9599:
	.size	componentwise_multiply_real_sse4, .-componentwise_multiply_real_sse4
	.p2align 4
	.globl	componentwise_multiply_real_sse4_unroll4
	.type	componentwise_multiply_real_sse4_unroll4, @function
componentwise_multiply_real_sse4_unroll4:
.LFB9600:
	.cfi_startproc
	endbr64
	shrw	$3, %cx
	movq	%rdi, %r9
	movq	%rdx, %r8
	movq	%rsi, %rdi
	movzwl	%cx, %r10d
	cmpw	$3, %cx
	jbe	.L68
	leal	-4(%r10), %r11d
	movq	%rsi, %rax
	movq	%r9, %rcx
	shrl	$2, %r11d
	movl	%r11d, %esi
	salq	$6, %rsi
	leaq	64(%rdi,%rsi), %rsi
	.p2align 4,,10
	.p2align 3
.L66:
	vmovdqa	(%rcx), %xmm1
	addq	$64, %rax
	addq	$64, %rcx
	addq	$64, %rdx
	vpmulhrsw	-64(%rax), %xmm1, %xmm0
	vmovdqa	%xmm0, -64(%rdx)
	vmovdqa	-48(%rcx), %xmm2
	vpmulhrsw	-48(%rax), %xmm2, %xmm0
	vmovdqa	%xmm0, -48(%rdx)
	vmovdqa	-32(%rcx), %xmm3
	vpmulhrsw	-32(%rax), %xmm3, %xmm0
	vmovdqa	%xmm0, -32(%rdx)
	vmovdqa	-16(%rcx), %xmm4
	vpmulhrsw	-16(%rax), %xmm4, %xmm0
	vmovdqa	%xmm0, -16(%rdx)
	cmpq	%rsi, %rax
	jne	.L66
	leal	4(,%r11,4), %edx
.L65:
	cmpl	%edx, %r10d
	jle	.L70
	movslq	%edx, %rax
	leal	1(%rdx), %ecx
	salq	$4, %rax
	vmovdqa	(%r9,%rax), %xmm5
	vpmulhrsw	(%rdi,%rax), %xmm5, %xmm0
	vmovdqa	%xmm0, (%r8,%rax)
	cmpl	%ecx, %r10d
	jle	.L70
	leal	2(%rdx), %ecx
	vmovdqa	16(%r9,%rax), %xmm6
	vpmulhrsw	16(%rdi,%rax), %xmm6, %xmm0
	vmovdqa	%xmm0, 16(%r8,%rax)
	cmpl	%ecx, %r10d
	jle	.L70
	addl	$3, %edx
	vmovdqa	32(%r9,%rax), %xmm7
	vpmulhrsw	32(%rdi,%rax), %xmm7, %xmm0
	vmovdqa	%xmm0, 32(%r8,%rax)
	cmpl	%r10d, %edx
	jge	.L70
	vmovdqa	48(%r9,%rax), %xmm0
	vpmulhrsw	48(%rdi,%rax), %xmm0, %xmm0
	vmovdqa	%xmm0, 48(%r8,%rax)
.L70:
	ret
	.p2align 4,,10
	.p2align 3
.L68:
	xorl	%edx, %edx
	jmp	.L65
	.cfi_endproc
.LFE9600:
	.size	componentwise_multiply_real_sse4_unroll4, .-componentwise_multiply_real_sse4_unroll4
	.p2align 4
	.globl	componentwise_multiply_real_avx2
	.type	componentwise_multiply_real_avx2, @function
componentwise_multiply_real_avx2:
.LFB9601:
	.cfi_startproc
	endbr64
	shrw	$4, %cx
	je	.L78
	movzwl	%cx, %ecx
	xorl	%eax, %eax
	salq	$5, %rcx
	.p2align 4,,10
	.p2align 3
.L73:
	vmovdqa	(%rdi,%rax), %ymm1
	vpmulhrsw	(%rsi,%rax), %ymm1, %ymm0
	vmovdqa	%ymm0, (%rdx,%rax)
	addq	$32, %rax
	cmpq	%rax, %rcx
	jne	.L73
	vzeroupper
.L78:
	ret
	.cfi_endproc
.LFE9601:
	.size	componentwise_multiply_real_avx2, .-componentwise_multiply_real_avx2
	.p2align 4
	.globl	componentwise_multiply_real_avx2_unroll4
	.type	componentwise_multiply_real_avx2_unroll4, @function
componentwise_multiply_real_avx2_unroll4:
.LFB9602:
	.cfi_startproc
	endbr64
	shrw	$4, %cx
	movq	%rdi, %r9
	movq	%rdx, %r8
	movq	%rsi, %rdi
	movzwl	%cx, %r10d
	cmpw	$3, %cx
	jbe	.L83
	leal	-4(%r10), %r11d
	movq	%rsi, %rax
	movq	%r9, %rcx
	shrl	$2, %r11d
	movl	%r11d, %esi
	salq	$7, %rsi
	leaq	128(%rdi,%rsi), %rsi
	.p2align 4,,10
	.p2align 3
.L81:
	vmovdqa	(%rcx), %ymm1
	subq	$-128, %rax
	subq	$-128, %rcx
	subq	$-128, %rdx
	vpmulhrsw	-128(%rax), %ymm1, %ymm0
	vmovdqa	%ymm0, -128(%rdx)
	vmovdqa	-96(%rcx), %ymm2
	vpmulhrsw	-96(%rax), %ymm2, %ymm0
	vmovdqa	%ymm0, -96(%rdx)
	vmovdqa	-64(%rcx), %ymm3
	vpmulhrsw	-64(%rax), %ymm3, %ymm0
	vmovdqa	%ymm0, -64(%rdx)
	vmovdqa	-32(%rcx), %ymm4
	vpmulhrsw	-32(%rax), %ymm4, %ymm0
	vmovdqa	%ymm0, -32(%rdx)
	cmpq	%rsi, %rax
	jne	.L81
	leal	4(,%r11,4), %edx
.L80:
	cmpl	%edx, %r10d
	jle	.L85
	movslq	%edx, %rax
	leal	1(%rdx), %ecx
	salq	$5, %rax
	vmovdqa	(%r9,%rax), %ymm5
	vpmulhrsw	(%rdi,%rax), %ymm5, %ymm0
	vmovdqa	%ymm0, (%r8,%rax)
	cmpl	%ecx, %r10d
	jle	.L85
	leal	2(%rdx), %ecx
	vmovdqa	32(%r9,%rax), %ymm6
	vpmulhrsw	32(%rdi,%rax), %ymm6, %ymm0
	vmovdqa	%ymm0, 32(%r8,%rax)
	cmpl	%ecx, %r10d
	jle	.L85
	addl	$3, %edx
	vmovdqa	64(%r9,%rax), %ymm7
	vpmulhrsw	64(%rdi,%rax), %ymm7, %ymm0
	vmovdqa	%ymm0, 64(%r8,%rax)
	cmpl	%r10d, %edx
	jge	.L85
	vmovdqa	96(%r9,%rax), %ymm0
	vpmulhrsw	96(%rdi,%rax), %ymm0, %ymm0
	vmovdqa	%ymm0, 96(%r8,%rax)
.L85:
	vzeroupper
	ret
	.p2align 4,,10
	.p2align 3
.L83:
	xorl	%edx, %edx
	jmp	.L80
	.cfi_endproc
.LFE9602:
	.size	componentwise_multiply_real_avx2_unroll4, .-componentwise_multiply_real_avx2_unroll4
	.p2align 4
	.globl	componentwise_multiply_real_avx512
	.type	componentwise_multiply_real_avx512, @function
componentwise_multiply_real_avx512:
.LFB9603:
	.cfi_startproc
	endbr64
	shrw	$5, %cx
	je	.L93
	movzwl	%cx, %ecx
	xorl	%eax, %eax
	salq	$6, %rcx
	.p2align 4,,10
	.p2align 3
.L88:
	vmovdqa64	(%rdi,%rax), %zmm1
	vpmulhrsw	(%rsi,%rax), %zmm1, %zmm0
	vmovdqa64	%zmm0, (%rdx,%rax)
	addq	$64, %rax
	cmpq	%rax, %rcx
	jne	.L88
	vzeroupper
.L93:
	ret
	.cfi_endproc
.LFE9603:
	.size	componentwise_multiply_real_avx512, .-componentwise_multiply_real_avx512
	.p2align 4
	.globl	componentwise_multiply_real_avx512_unroll4
	.type	componentwise_multiply_real_avx512_unroll4, @function
componentwise_multiply_real_avx512_unroll4:
.LFB9604:
	.cfi_startproc
	endbr64
	shrw	$5, %cx
	movq	%rdi, %r9
	movq	%rdx, %r8
	movq	%rsi, %rdi
	movzwl	%cx, %r10d
	cmpw	$3, %cx
	jbe	.L98
	leal	-4(%r10), %r11d
	movq	%rsi, %rax
	movq	%r9, %rcx
	shrl	$2, %r11d
	movl	%r11d, %esi
	salq	$8, %rsi
	leaq	256(%rdi,%rsi), %rsi
	.p2align 4,,10
	.p2align 3
.L96:
	vmovdqa64	(%rcx), %zmm1
	addq	$256, %rax
	vpmulhrsw	-256(%rax), %zmm1, %zmm0
	vmovdqa64	%zmm0, (%rdx)
	vmovdqa64	64(%rcx), %zmm2
	addq	$256, %rdx
	vpmulhrsw	-192(%rax), %zmm2, %zmm0
	vmovdqa64	%zmm0, -192(%rdx)
	vmovdqa64	128(%rcx), %zmm3
	vpmulhrsw	-128(%rax), %zmm3, %zmm0
	vmovdqa64	%zmm0, -128(%rdx)
	vmovdqa64	192(%rcx), %zmm4
	addq	$256, %rcx
	vpmulhrsw	-64(%rax), %zmm4, %zmm0
	vmovdqa64	%zmm0, -64(%rdx)
	cmpq	%rsi, %rax
	jne	.L96
	leal	4(,%r11,4), %edx
.L95:
	cmpl	%edx, %r10d
	jle	.L100
	movslq	%edx, %rax
	leal	1(%rdx), %ecx
	salq	$6, %rax
	vmovdqa64	(%r9,%rax), %zmm5
	vpmulhrsw	(%rdi,%rax), %zmm5, %zmm0
	vmovdqa64	%zmm0, (%r8,%rax)
	cmpl	%ecx, %r10d
	jle	.L100
	leal	2(%rdx), %ecx
	vmovdqa64	64(%r9,%rax), %zmm6
	vpmulhrsw	64(%rdi,%rax), %zmm6, %zmm0
	vmovdqa64	%zmm0, 64(%r8,%rax)
	cmpl	%ecx, %r10d
	jle	.L100
	vmovdqa64	128(%r9,%rax), %zmm7
	addl	$3, %edx
	vpmulhrsw	128(%rdi,%rax), %zmm7, %zmm0
	vmovdqa64	%zmm0, 128(%r8,%rax)
	cmpl	%r10d, %edx
	jge	.L100
	vmovdqa64	192(%r9,%rax), %zmm7
	vpmulhrsw	192(%rdi,%rax), %zmm7, %zmm0
	vmovdqa64	%zmm0, 192(%r8,%rax)
.L100:
	vzeroupper
	ret
	.p2align 4,,10
	.p2align 3
.L98:
	xorl	%edx, %edx
	jmp	.L95
	.cfi_endproc
.LFE9604:
	.size	componentwise_multiply_real_avx512_unroll4, .-componentwise_multiply_real_avx512_unroll4
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC3:
	.string	"allocation failed\n"
.LC6:
	.string	"scalar"
.LC7:
	.string	"scalar_round"
.LC8:
	.string	"scalar_autovec"
.LC9:
	.string	"sse4"
.LC10:
	.string	"sse4_unroll4"
.LC11:
	.string	"avx2"
.LC12:
	.string	"avx2_unroll4"
.LC13:
	.string	"avx512"
.LC14:
	.string	"avx512_unroll4"
.LC15:
	.string	"N must be between 1 and %d\n"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC16:
	.string	"Unknown method '%s'. Available:\n"
	.section	.rodata.str1.1
.LC17:
	.string	"  %s\n"
	.section	.rodata.str1.8
	.align 8
.LC18:
	.string	"Ran %s with N=%d for 1000 iterations\n"
	.align 8
.LC19:
	.string	"method,N,avg_cycles,max_cycles"
	.section	.rodata.str1.1
.LC22:
	.string	"%s,%d,%d,%d\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB9605:
	.cfi_startproc
	endbr64
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register 6
	pushq	%r15
	.cfi_offset 15, -24
	movl	%edi, %r15d
	movl	$64, %edi
	pushq	%r14
	.cfi_offset 14, -32
	movq	%rsi, %r14
	movl	$131072, %esi
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$384, %rsp
	.cfi_offset 13, -40
	.cfi_offset 12, -48
	.cfi_offset 3, -56
	movq	%fs:40, %rax
	movq	%rax, 376(%rsp)
	xorl	%eax, %eax
	call	aligned_alloc@PLT
	movl	$131072, %esi
	movl	$64, %edi
	movq	%rax, 88(%rsp)
	call	aligned_alloc@PLT
	movl	$131072, %esi
	movl	$64, %edi
	movq	%rax, 72(%rsp)
	call	aligned_alloc@PLT
	cmpq	$0, 88(%rsp)
	movq	%rax, 80(%rsp)
	sete	%al
	cmpq	$0, 72(%rsp)
	sete	%dl
	orb	%dl, %al
	jne	.L127
	cmpq	$0, 80(%rsp)
	je	.L127
	movl	$32, %edx
	movq	72(%rsp), %rcx
	xorl	%eax, %eax
	vmovdqa32	.LC2(%rip), %zmm2
	vmovdqa64	.LC0(%rip), %zmm5
	vpbroadcastd	%edx, %zmm4
	movl	$16, %edx
	vpbroadcastd	%edx, %zmm3
	movq	88(%rsp), %rdx
.L102:
	vmovdqa32	%zmm2, %zmm0
	vpaddd	%zmm4, %zmm2, %zmm2
	vpaddd	%zmm3, %zmm0, %zmm1
	vpermt2w	%zmm1, %zmm5, %zmm0
	vpsllw	$8, %zmm0, %zmm1
	vpsubw	%zmm0, %zmm1, %zmm1
	vmovdqa64	%zmm1, (%rdx,%rax)
	vpsllw	$1, %zmm0, %zmm1
	vpaddw	%zmm0, %zmm1, %zmm1
	vpsllw	$2, %zmm1, %zmm1
	vpaddw	%zmm0, %zmm1, %zmm0
	vmovdqa64	%zmm0, (%rcx,%rax)
	addq	$64, %rax
	cmpq	$131072, %rax
	jne	.L102
	leaq	componentwise_multiply_real_scalar(%rip), %rax
	leaq	.LC6(%rip), %rcx
	movl	$16, 176(%rsp)
	movq	%rax, 168(%rsp)
	leaq	componentwise_multiply_real_scalar_round(%rip), %rax
	leaq	.LC7(%rip), %rbx
	movq	%rax, 192(%rsp)
	leaq	componentwise_multiply_real_scalar_autovec(%rip), %rax
	leaq	.LC8(%rip), %r13
	movq	%rax, 216(%rsp)
	leaq	.LC9(%rip), %rax
	leaq	.LC14(%rip), %r12
	movq	%rax, 232(%rsp)
	leaq	componentwise_multiply_real_sse4(%rip), %rax
	movq	%rax, 240(%rsp)
	leaq	.LC10(%rip), %rax
	movq	%rax, 256(%rsp)
	leaq	componentwise_multiply_real_sse4_unroll4(%rip), %rax
	movq	%rax, 264(%rsp)
	leaq	.LC11(%rip), %rax
	movq	%rax, 280(%rsp)
	leaq	componentwise_multiply_real_avx2(%rip), %rax
	movq	%rax, 288(%rsp)
	leaq	.LC12(%rip), %rax
	movq	%rax, 304(%rsp)
	leaq	componentwise_multiply_real_avx2_unroll4(%rip), %rax
	movq	%rax, 312(%rsp)
	leaq	.LC13(%rip), %rax
	movq	%rax, 328(%rsp)
	leaq	componentwise_multiply_real_avx512(%rip), %rax
	movq	%rax, 336(%rsp)
	leaq	componentwise_multiply_real_avx512_unroll4(%rip), %rax
	movq	%rcx, 160(%rsp)
	movq	%rbx, 184(%rsp)
	movl	$16, 200(%rsp)
	movq	%r13, 208(%rsp)
	movl	$16, 224(%rsp)
	movl	$8, 248(%rsp)
	movl	$32, 272(%rsp)
	movl	$16, 296(%rsp)
	movl	$64, 320(%rsp)
	movl	$32, 344(%rsp)
	movq	%r12, 352(%rsp)
	movq	%rax, 360(%rsp)
	movl	$128, 368(%rsp)
	cmpl	$3, %r15d
	je	.L140
	leaq	.LC19(%rip), %rdi
	vzeroupper
	leaq	160(%rsp), %r14
	call	puts@PLT
	movq	%r14, 8(%rsp)
	leaq	96(%rsp), %r12
	vmovdqa	.LC20(%rip), %ymm0
	leaq	144(%rsp), %r13
	leaq	376(%rsp), %rax
	movq	%r12, %r14
	vmovdqa	%ymm0, 96(%rsp)
	vmovdqa	.LC21(%rip), %xmm0
	movq	%rax, 40(%rsp)
	movq	%r13, 16(%rsp)
	vmovdqa	%xmm0, 128(%rsp)
	vzeroupper
.L117:
	movl	(%r14), %eax
	movq	8(%rsp), %r10
	movq	%r14, 24(%rsp)
	movl	%eax, 52(%rsp)
	movzwl	%ax, %eax
	movl	%eax, 64(%rsp)
	jmp	.L116
	.p2align 4,,10
	.p2align 3
.L113:
	addq	$24, %r10
	cmpq	%r10, 40(%rsp)
	je	.L141
.L116:
	movl	52(%rsp), %eax
	cmpl	%eax, 16(%r10)
	jg	.L113
	movq	%r10, 56(%rsp)
	movq	8(%r10), %r13
	movl	$100, %ebx
	movq	72(%rsp), %r12
	movq	80(%rsp), %r14
	movl	64(%rsp), %r15d
	.p2align 4,,10
	.p2align 3
.L114:
	movq	88(%rsp), %rdi
	movl	%r15d, %ecx
	movq	%r14, %rdx
	movq	%r12, %rsi
	call	*%r13
	subl	$1, %ebx
	jne	.L114
	movq	56(%rsp), %r10
	xorl	%r15d, %r15d
	movq	%r13, 56(%rsp)
	xorl	%r14d, %r14d
	movl	$10000, %r12d
	movq	%r15, %r13
	movq	%r10, 32(%rsp)
	.p2align 4,,10
	.p2align 3
.L115:
#APP
# 27 "time_meas.h" 1
	rdtsc
# 0 "" 2
#NO_APP
	movl	64(%rsp), %ecx
	movq	72(%rsp), %rsi
	movq	%rdx, %rbx
	movq	%rax, %r15
	movq	80(%rsp), %rdx
	movq	88(%rsp), %rdi
	movq	56(%rsp), %rax
	call	*%rax
#APP
# 27 "time_meas.h" 1
	rdtsc
# 0 "" 2
#NO_APP
	salq	$32, %rdx
	salq	$32, %rbx
	orq	%rax, %rdx
	orq	%r15, %rbx
	movq	%rdx, %rax
	subq	%rbx, %rax
	addq	%rax, %r14
	cmpq	%rax, %r13
	cmovl	%rax, %r13
	subl	$1, %r12d
	jne	.L115
	movq	32(%rsp), %r10
	movq	%r14, %rcx
	movl	%r13d, %r9d
	movl	$2, %edi
	movabsq	$3777893186295716171, %rax
	sarq	$63, %rcx
	leaq	.LC22(%rip), %rsi
	imulq	%r14
	xorl	%eax, %eax
	movq	%r10, 56(%rsp)
	sarq	$11, %rdx
	movq	%rdx, %r8
	movq	(%r10), %rdx
	subl	%ecx, %r8d
	movl	52(%rsp), %ecx
	call	__printf_chk@PLT
	movq	56(%rsp), %r10
	addq	$24, %r10
	cmpq	%r10, 40(%rsp)
	jne	.L116
.L141:
	movq	24(%rsp), %r14
	movq	16(%rsp), %rax
	addq	$4, %r14
	cmpq	%rax, %r14
	jne	.L117
.L139:
	movq	88(%rsp), %rdi
	call	free@PLT
	movq	72(%rsp), %rdi
	call	free@PLT
	movq	80(%rsp), %rdi
	call	free@PLT
	xorl	%eax, %eax
.L101:
	movq	376(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L142
	leaq	-40(%rbp), %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_remember_state
	.cfi_def_cfa 7, 8
	ret
.L140:
	.cfi_restore_state
	movq	16(%r14), %rdi
	xorl	%esi, %esi
	movl	$10, %edx
	movq	8(%r14), %r15
	vzeroupper
	call	strtol@PLT
	leaq	.LC6(%rip), %rcx
	movq	%rax, %r14
	leal	-1(%rax), %eax
	cmpl	$65535, %eax
	ja	.L143
	movq	%r15, %rsi
	movq	%rcx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L108
	movq	%r15, %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L120
	movq	%r15, %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L121
	movq	%r15, %rsi
	leaq	.LC9(%rip), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L122
	movq	%r15, %rsi
	leaq	.LC10(%rip), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L123
	movq	%r15, %rsi
	leaq	.LC11(%rip), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L124
	movq	%r15, %rsi
	leaq	.LC12(%rip), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L125
	movq	%r15, %rsi
	leaq	.LC13(%rip), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L126
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L144
	movq	stderr(%rip), %rdi
	movq	%r15, %rcx
	movl	$2, %esi
	xorl	%eax, %eax
	leaq	.LC16(%rip), %rdx
	leaq	160(%rsp), %rbx
	call	__fprintf_chk@PLT
	leaq	376(%rsp), %r13
	leaq	.LC17(%rip), %r12
.L111:
	movq	(%rbx), %rcx
	movq	stderr(%rip), %rdi
	movq	%r12, %rdx
	xorl	%eax, %eax
	movl	$2, %esi
	addq	$24, %rbx
	call	__fprintf_chk@PLT
	cmpq	%rbx, %r13
	jne	.L111
	jmp	.L104
.L120:
	movl	$1, %eax
.L108:
	cltq
	movq	%r15, 64(%rsp)
	movzwl	%r14w, %r13d
	movq	72(%rsp), %r15
	imulq	$24, %rax, %rax
	movq	%r14, 56(%rsp)
	movq	88(%rsp), %r14
	movl	$1000, %ebx
	movq	168(%rsp,%rax), %r12
.L110:
	movq	80(%rsp), %rdx
	movl	%r13d, %ecx
	movq	%r15, %rsi
	movq	%r14, %rdi
	call	*%r12
	subl	$1, %ebx
	jne	.L110
	movq	64(%rsp), %r15
	movq	56(%rsp), %r14
	leaq	.LC18(%rip), %rsi
	xorl	%eax, %eax
	movl	$2, %edi
	movl	%r14d, %ecx
	movq	%r15, %rdx
	call	__printf_chk@PLT
	jmp	.L139
.L143:
	movq	stderr(%rip), %rdi
	movl	$65536, %ecx
	leaq	.LC15(%rip), %rdx
	xorl	%eax, %eax
	movl	$2, %esi
	call	__fprintf_chk@PLT
.L104:
	movl	$1, %eax
	jmp	.L101
.L125:
	movl	$6, %eax
	jmp	.L108
.L121:
	movl	$2, %eax
	jmp	.L108
.L123:
	movl	$4, %eax
	jmp	.L108
.L122:
	movl	$3, %eax
	jmp	.L108
.L127:
	movq	stderr(%rip), %rcx
	movl	$18, %edx
	movl	$1, %esi
	leaq	.LC3(%rip), %rdi
	call	fwrite@PLT
	jmp	.L104
.L142:
	call	__stack_chk_fail@PLT
.L124:
	movl	$5, %eax
	jmp	.L108
.L144:
	movl	$8, %eax
	jmp	.L108
.L126:
	movl	$7, %eax
	jmp	.L108
	.cfi_endproc
.LFE9605:
	.size	main, .-main
	.section	.rodata
	.align 64
.LC0:
	.value	0
	.value	2
	.value	4
	.value	6
	.value	8
	.value	10
	.value	12
	.value	14
	.value	16
	.value	18
	.value	20
	.value	22
	.value	24
	.value	26
	.value	28
	.value	30
	.value	32
	.value	34
	.value	36
	.value	38
	.value	40
	.value	42
	.value	44
	.value	46
	.value	48
	.value	50
	.value	52
	.value	54
	.value	56
	.value	58
	.value	60
	.value	62
	.align 64
.LC2:
	.long	0
	.long	1
	.long	2
	.long	3
	.long	4
	.long	5
	.long	6
	.long	7
	.long	8
	.long	9
	.long	10
	.long	11
	.long	12
	.long	13
	.long	14
	.long	15
	.section	.rodata.cst32,"aM",@progbits,32
	.align 32
.LC20:
	.long	16
	.long	32
	.long	64
	.long	128
	.long	256
	.long	512
	.long	1024
	.long	2048
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC21:
	.long	4096
	.long	8192
	.long	16384
	.long	32768
	.ident	"GCC: (Ubuntu 12.4.0-2ubuntu1~24.04.1) 12.4.0"
	.section	.note.GNU-stack,"",@progbits
	.section	.note.gnu.property,"a"
	.align 8
	.long	1f - 0f
	.long	4f - 1f
	.long	5
0:
	.string	"GNU"
1:
	.align 8
	.long	0xc0000002
	.long	3f - 2f
2:
	.long	0x3
3:
	.align 8
4:
