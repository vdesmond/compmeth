	.file	"lab2.c"
	.text
	.p2align 4
	.globl	componentwise_multiply_real_scalar
	.type	componentwise_multiply_real_scalar, @function
componentwise_multiply_real_scalar:
.LFB9605:
	.cfi_startproc
	endbr64
	movq	%rdi, %r8
	movzwl	%cx, %r9d
	testw	%cx, %cx
	je	.L5
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3:
	movswl	(%r8,%rax,2), %ecx
	movswl	(%rsi,%rax,2), %edi
	imull	%edi, %ecx
	sarl	$15, %ecx
	movw	%cx, (%rdx,%rax,2)
	addq	$1, %rax
	cmpl	%eax, %r9d
	jg	.L3
.L5:
	ret
	.cfi_endproc
.LFE9605:
	.size	componentwise_multiply_real_scalar, .-componentwise_multiply_real_scalar
	.p2align 4
	.globl	componentwise_multiply_real_scalar_round
	.type	componentwise_multiply_real_scalar_round, @function
componentwise_multiply_real_scalar_round:
.LFB9606:
	.cfi_startproc
	endbr64
	movq	%rdi, %r8
	movq	%rsi, %r9
	testw	%cx, %cx
	je	.L11
	movzwl	%cx, %ecx
	leaq	(%rcx,%rcx), %rdi
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L9:
	movswl	(%r8,%rcx), %eax
	movswl	(%r9,%rcx), %esi
	imull	%esi, %eax
	addl	$16384, %eax
	sarl	$15, %eax
	movw	%ax, (%rdx,%rcx)
	addq	$2, %rcx
	cmpq	%rcx, %rdi
	jne	.L9
.L11:
	ret
	.cfi_endproc
.LFE9606:
	.size	componentwise_multiply_real_scalar_round, .-componentwise_multiply_real_scalar_round
	.p2align 4
	.globl	componentwise_multiply_real_scalar_autovec
	.type	componentwise_multiply_real_scalar_autovec, @function
componentwise_multiply_real_scalar_autovec:
.LFB9607:
	.cfi_startproc
	endbr64
	movq	%rsi, %r8
	movq	%rdx, %rsi
	movl	%ecx, %edx
	movzwl	%cx, %ecx
	testw	%dx, %dx
	je	.L41
	leal	-1(%rcx), %eax
	movl	%ecx, %r10d
	cmpl	$6, %eax
	jbe	.L23
	leaq	2(%rdi), %r11
	movq	%rsi, %r9
	subq	%r11, %r9
	cmpq	$28, %r9
	jbe	.L23
	leaq	2(%r8), %r11
	movq	%rsi, %r9
	subq	%r11, %r9
	cmpq	$28, %r9
	jbe	.L23
	cmpl	$14, %eax
	jbe	.L24
	movl	$65535, %r9d
	shrl	$4, %r10d
	xorl	%eax, %eax
	vmovd	%r9d, %xmm3
	salq	$5, %r10
	vpbroadcastd	%xmm3, %ymm3
	.p2align 4,,10
	.p2align 3
.L16:
	vmovdqu	(%rdi,%rax), %ymm4
	vpmulhw	(%r8,%rax), %ymm4, %ymm0
	vpmullw	(%r8,%rax), %ymm4, %ymm2
	vpunpcklwd	%ymm0, %ymm2, %ymm1
	vpunpckhwd	%ymm0, %ymm2, %ymm2
	vperm2i128	$32, %ymm2, %ymm1, %ymm0
	vperm2i128	$49, %ymm2, %ymm1, %ymm1
	vpsrad	$15, %ymm0, %ymm0
	vpsrad	$15, %ymm1, %ymm1
	vpand	%ymm0, %ymm3, %ymm0
	vpand	%ymm1, %ymm3, %ymm1
	vpackusdw	%ymm1, %ymm0, %ymm0
	vpermq	$216, %ymm0, %ymm0
	vmovdqu	%ymm0, (%rsi,%rax)
	addq	$32, %rax
	cmpq	%rax, %r10
	jne	.L16
	movl	%ecx, %eax
	andl	$-16, %eax
	andl	$15, %edx
	movl	%eax, %r9d
	je	.L39
	movl	%ecx, %r10d
	subl	%eax, %r10d
	leal	-1(%r10), %edx
	cmpl	$6, %edx
	jbe	.L42
	vzeroupper
.L15:
	vmovdqu	(%rdi,%rax,2), %xmm6
	movl	$65535, %edx
	vpmulhw	(%r8,%rax,2), %xmm6, %xmm2
	vpmullw	(%r8,%rax,2), %xmm6, %xmm1
	vpunpcklwd	%xmm2, %xmm1, %xmm0
	vpunpckhwd	%xmm2, %xmm1, %xmm1
	vpsrad	$15, %xmm1, %xmm2
	vpsrad	$15, %xmm0, %xmm0
	vmovd	%edx, %xmm1
	vpshufd	$0, %xmm1, %xmm1
	vpand	%xmm0, %xmm1, %xmm0
	vpand	%xmm2, %xmm1, %xmm1
	vpackusdw	%xmm1, %xmm0, %xmm0
	vmovdqu	%xmm0, (%rsi,%rax,2)
	movl	%r10d, %eax
	andl	$-8, %eax
	addl	%eax, %r9d
	andl	$7, %r10d
	je	.L41
.L18:
	movslq	%r9d, %r10
	movswl	(%rdi,%r10,2), %edx
	movswl	(%r8,%r10,2), %r11d
	leaq	(%r10,%r10), %rax
	imull	%r11d, %edx
	sarl	$15, %edx
	movw	%dx, (%rsi,%r10,2)
	leal	1(%r9), %edx
	cmpl	%edx, %ecx
	jle	.L41
	movswl	2(%rdi,%rax), %edx
	movswl	2(%r8,%rax), %r10d
	imull	%r10d, %edx
	sarl	$15, %edx
	movw	%dx, 2(%rsi,%rax)
	leal	2(%r9), %edx
	cmpl	%edx, %ecx
	jle	.L41
	movswl	4(%r8,%rax), %edx
	movswl	4(%rdi,%rax), %r10d
	imull	%r10d, %edx
	sarl	$15, %edx
	movw	%dx, 4(%rsi,%rax)
	leal	3(%r9), %edx
	cmpl	%edx, %ecx
	jle	.L41
	movswl	6(%rdi,%rax), %edx
	movswl	6(%r8,%rax), %r10d
	imull	%r10d, %edx
	sarl	$15, %edx
	movw	%dx, 6(%rsi,%rax)
	leal	4(%r9), %edx
	cmpl	%edx, %ecx
	jle	.L41
	movswl	8(%rdi,%rax), %edx
	movswl	8(%r8,%rax), %r10d
	imull	%r10d, %edx
	sarl	$15, %edx
	movw	%dx, 8(%rsi,%rax)
	leal	5(%r9), %edx
	cmpl	%edx, %ecx
	jle	.L41
	movswl	10(%rdi,%rax), %edx
	movswl	10(%r8,%rax), %r10d
	addl	$6, %r9d
	imull	%r10d, %edx
	sarl	$15, %edx
	movw	%dx, 10(%rsi,%rax)
	cmpl	%r9d, %ecx
	jle	.L41
	movswl	12(%rdi,%rax), %edx
	movswl	12(%r8,%rax), %ecx
	imull	%ecx, %edx
	sarl	$15, %edx
	movw	%dx, 12(%rsi,%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L23:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L20:
	movswl	(%rdi,%rax,2), %edx
	movswl	(%r8,%rax,2), %r9d
	imull	%r9d, %edx
	sarl	$15, %edx
	movw	%dx, (%rsi,%rax,2)
	addq	$1, %rax
	cmpl	%eax, %ecx
	jg	.L20
	ret
.L39:
	vzeroupper
.L41:
	ret
.L24:
	xorl	%eax, %eax
	xorl	%r9d, %r9d
	jmp	.L15
.L42:
	vzeroupper
	jmp	.L18
	.cfi_endproc
.LFE9607:
	.size	componentwise_multiply_real_scalar_autovec, .-componentwise_multiply_real_scalar_autovec
	.p2align 4
	.globl	componentwise_multiply_real_avx512
	.type	componentwise_multiply_real_avx512, @function
componentwise_multiply_real_avx512:
.LFB9612:
	.cfi_startproc
	endbr64
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register 6
	andq	$-64, %rsp
	subq	$256, %rsp
	movq	%fs:40, %rax
	movq	%rax, 248(%rsp)
	xorl	%eax, %eax
	shrw	$5, %cx
	je	.L43
	movq	%rsi, %r8
	movq	%rdx, %rsi
	movl	$16384, %edx
	movzwl	%cx, %r9d
	vmovd	%edx, %xmm3
	movl	$65535, %edx
	salq	$6, %r9
	vmovd	%edx, %xmm2
	vpbroadcastd	%xmm3, %ymm3
	vpbroadcastd	%xmm2, %ymm2
	.p2align 4,,10
	.p2align 3
.L45:
	leaq	(%r8,%rax), %rdx
	vmovdqa	(%rdx), %ymm0
	vmovdqa	32(%rdx), %ymm7
	leaq	(%rdi,%rax), %rdx
	vmovdqa	(%rdx), %ymm1
	vmovdqa	32(%rdx), %ymm6
	vpmullw	%ymm0, %ymm1, %ymm4
	vpmulhw	%ymm0, %ymm1, %ymm1
	vpunpcklwd	%ymm1, %ymm4, %ymm0
	vpunpckhwd	%ymm1, %ymm4, %ymm4
	vperm2i128	$32, %ymm4, %ymm0, %ymm1
	vperm2i128	$49, %ymm4, %ymm0, %ymm0
	vpaddd	%ymm1, %ymm3, %ymm1
	vpaddd	%ymm0, %ymm3, %ymm0
	vpsrad	$15, %ymm1, %ymm1
	vpsrad	$15, %ymm0, %ymm0
	vpand	%ymm1, %ymm2, %ymm1
	vpand	%ymm0, %ymm2, %ymm0
	vpackusdw	%ymm0, %ymm1, %ymm0
	vpmulhw	%ymm7, %ymm6, %ymm1
	vpermq	$216, %ymm0, %ymm5
	vmovdqa	%ymm5, 32(%rsp)
	movq	32(%rsp), %rcx
	movq	40(%rsp), %rdx
	vmovdqa	32(%rsp), %ymm5
	vmovq	%rcx, %xmm4
	vmovdqa	%ymm5, 128(%rsp)
	vpmullw	%ymm7, %ymm6, %ymm5
	vpinsrq	$1, %rdx, %xmm4, %xmm4
	vmovdqa	%xmm4, (%rsi,%rax)
	vpunpcklwd	%ymm1, %ymm5, %ymm0
	vpunpckhwd	%ymm1, %ymm5, %ymm5
	vperm2i128	$32, %ymm5, %ymm0, %ymm1
	vperm2i128	$49, %ymm5, %ymm0, %ymm0
	vpaddd	%ymm1, %ymm3, %ymm1
	vpaddd	%ymm0, %ymm3, %ymm0
	vpsrad	$15, %ymm1, %ymm1
	vpsrad	$15, %ymm0, %ymm0
	vpand	%ymm1, %ymm2, %ymm1
	vpand	%ymm0, %ymm2, %ymm0
	vpackusdw	%ymm0, %ymm1, %ymm0
	vpermq	$216, %ymm0, %ymm6
	vmovdqa	%ymm6, 32(%rsp)
	movq	32(%rsp), %rdx
	movq	40(%rsp), %rcx
	vmovdqa	32(%rsp), %ymm6
	vmovq	%rdx, %xmm7
	vmovdqa	%ymm6, 160(%rsp)
	vpinsrq	$1, %rcx, %xmm7, %xmm0
	vmovdqa	176(%rsp), %xmm6
	vmovdqa	144(%rsp), %xmm7
	vmovdqa	%xmm0, 32(%rsi,%rax)
	vmovdqa	%xmm7, 16(%rsi,%rax)
	vmovdqa	%xmm6, 48(%rsi,%rax)
	addq	$64, %rax
	cmpq	%r9, %rax
	jne	.L45
	vzeroupper
.L43:
	movq	248(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L53
	leave
	.cfi_remember_state
	.cfi_def_cfa 7, 8
	ret
.L53:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE9612:
	.size	componentwise_multiply_real_avx512, .-componentwise_multiply_real_avx512
	.p2align 4
	.globl	componentwise_multiply_real_avx512_unroll4
	.type	componentwise_multiply_real_avx512_unroll4, @function
componentwise_multiply_real_avx512_unroll4:
.LFB9613:
	.cfi_startproc
	endbr64
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	shrw	$5, %cx
	movq	%rdi, %r9
	movq	%rsi, %r10
	movq	%rdx, %rdi
	movq	%rsp, %rbp
	.cfi_def_cfa_register 6
	pushq	%r12
	pushq	%rbx
	.cfi_offset 12, -24
	.cfi_offset 3, -32
	movzwl	%cx, %ebx
	andq	$-64, %rsp
	subq	$704, %rsp
	movq	%fs:40, %rax
	movq	%rax, 696(%rsp)
	xorl	%eax, %eax
	cmpw	$3, %cx
	jbe	.L59
	leal	-4(%rbx), %r11d
	movq	%rsi, %rdx
	movq	%r9, %rcx
	movq	%rdi, %rax
	shrl	$2, %r11d
	movl	%r11d, %esi
	salq	$8, %rsi
	leaq	256(%r10,%rsi), %r8
	movl	$16384, %esi
	vmovd	%esi, %xmm1
	movl	$65535, %esi
	vmovd	%esi, %xmm0
	vpbroadcastd	%xmm1, %ymm1
	vpbroadcastd	%xmm0, %ymm0
	.p2align 4,,10
	.p2align 3
.L56:
	vmovdqa	(%rcx), %ymm5
	vpmulhw	(%rdx), %ymm5, %ymm3
	vpmullw	(%rdx), %ymm5, %ymm4
	vpunpcklwd	%ymm3, %ymm4, %ymm2
	vpunpckhwd	%ymm3, %ymm4, %ymm4
	vmovdqa	32(%rdx), %ymm7
	vmovdqa	32(%rcx), %ymm6
	addq	$256, %rdx
	vperm2i128	$32, %ymm4, %ymm2, %ymm3
	vperm2i128	$49, %ymm4, %ymm2, %ymm2
	addq	$256, %rcx
	addq	$256, %rax
	vpaddd	%ymm3, %ymm1, %ymm3
	vpaddd	%ymm2, %ymm1, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vpand	%ymm3, %ymm0, %ymm3
	vpand	%ymm2, %ymm0, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpmulhw	%ymm7, %ymm6, %ymm3
	vpermq	$216, %ymm2, %ymm4
	vmovdqa	%ymm4, 32(%rsp)
	movq	32(%rsp), %r12
	movq	40(%rsp), %rsi
	vmovdqa	32(%rsp), %ymm5
	vmovq	%r12, %xmm4
	vmovdqa	%ymm5, 576(%rsp)
	vpmullw	%ymm7, %ymm6, %ymm5
	vpinsrq	$1, %rsi, %xmm4, %xmm4
	vmovdqa	%xmm4, -256(%rax)
	vmovdqa	%xmm4, 256(%rsp)
	vpunpcklwd	%ymm3, %ymm5, %ymm2
	vpunpckhwd	%ymm3, %ymm5, %ymm5
	vperm2i128	$32, %ymm5, %ymm2, %ymm3
	vperm2i128	$49, %ymm5, %ymm2, %ymm2
	vmovdqa	592(%rsp), %xmm5
	vpaddd	%ymm3, %ymm1, %ymm3
	vpaddd	%ymm2, %ymm1, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vmovdqa	%xmm5, -240(%rax)
	vpand	%ymm3, %ymm0, %ymm3
	vpand	%ymm2, %ymm0, %ymm2
	vmovdqa	%xmm5, 272(%rsp)
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpermq	$216, %ymm2, %ymm7
	vmovdqa	%ymm7, 32(%rsp)
	movq	32(%rsp), %rsi
	movq	40(%rsp), %r12
	vmovdqa	32(%rsp), %ymm7
	vmovq	%rsi, %xmm6
	vmovdqa	%ymm7, 608(%rsp)
	vpinsrq	$1, %r12, %xmm6, %xmm2
	vmovdqa	624(%rsp), %xmm3
	vmovdqa	%xmm2, -224(%rax)
	vmovdqa	%xmm3, -208(%rax)
	vmovdqa	-192(%rcx), %ymm5
	vmovdqa	-192(%rcx), %ymm4
	vpmullw	-192(%rdx), %ymm4, %ymm4
	vmovdqa	-160(%rdx), %ymm7
	vmovdqa	-160(%rcx), %ymm6
	vmovdqa	%xmm2, 288(%rsp)
	vmovdqa	%xmm3, 304(%rsp)
	vpmulhw	-192(%rdx), %ymm5, %ymm3
	vpunpcklwd	%ymm3, %ymm4, %ymm2
	vpunpckhwd	%ymm3, %ymm4, %ymm4
	vperm2i128	$32, %ymm4, %ymm2, %ymm3
	vperm2i128	$49, %ymm4, %ymm2, %ymm2
	vpaddd	%ymm3, %ymm1, %ymm3
	vpaddd	%ymm2, %ymm1, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vpand	%ymm3, %ymm0, %ymm3
	vpand	%ymm2, %ymm0, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpmulhw	%ymm7, %ymm6, %ymm3
	vpermq	$216, %ymm2, %ymm4
	vmovdqa	%ymm4, 32(%rsp)
	movq	32(%rsp), %r12
	movq	40(%rsp), %rsi
	vmovq	%r12, %xmm5
	vpinsrq	$1, %rsi, %xmm5, %xmm4
	vmovdqa	32(%rsp), %ymm5
	vmovdqa	%xmm4, -192(%rax)
	vmovdqa	%ymm5, 576(%rsp)
	vpmullw	%ymm7, %ymm6, %ymm5
	vmovdqa	%xmm4, 192(%rsp)
	vpunpcklwd	%ymm3, %ymm5, %ymm2
	vpunpckhwd	%ymm3, %ymm5, %ymm5
	vperm2i128	$32, %ymm5, %ymm2, %ymm3
	vperm2i128	$49, %ymm5, %ymm2, %ymm2
	vmovdqa	592(%rsp), %xmm5
	vpaddd	%ymm3, %ymm1, %ymm3
	vpaddd	%ymm2, %ymm1, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vmovdqa	%xmm5, -176(%rax)
	vpand	%ymm3, %ymm0, %ymm3
	vpand	%ymm2, %ymm0, %ymm2
	vmovdqa	%xmm5, 208(%rsp)
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpermq	$216, %ymm2, %ymm6
	vmovdqa	%ymm6, 32(%rsp)
	movq	32(%rsp), %rsi
	movq	40(%rsp), %r12
	vmovdqa	32(%rsp), %ymm6
	vmovq	%rsi, %xmm7
	vmovdqa	%ymm6, 608(%rsp)
	vpinsrq	$1, %r12, %xmm7, %xmm2
	vmovdqa	624(%rsp), %xmm3
	vmovdqa	%xmm2, -160(%rax)
	vmovdqa	%xmm3, -144(%rax)
	vmovdqa	-128(%rcx), %ymm5
	vmovdqa	-128(%rcx), %ymm4
	vpmullw	-128(%rdx), %ymm4, %ymm4
	vmovdqa	%xmm2, 224(%rsp)
	vmovdqa	-96(%rdx), %ymm7
	vmovdqa	-96(%rcx), %ymm6
	vmovdqa	%xmm3, 240(%rsp)
	vpmulhw	-128(%rdx), %ymm5, %ymm3
	vpunpcklwd	%ymm3, %ymm4, %ymm2
	vpunpckhwd	%ymm3, %ymm4, %ymm4
	vperm2i128	$32, %ymm4, %ymm2, %ymm3
	vperm2i128	$49, %ymm4, %ymm2, %ymm2
	vpaddd	%ymm3, %ymm1, %ymm3
	vpaddd	%ymm2, %ymm1, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vpand	%ymm3, %ymm0, %ymm3
	vpand	%ymm2, %ymm0, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpmulhw	%ymm7, %ymm6, %ymm3
	vpermq	$216, %ymm2, %ymm4
	vmovdqa	%ymm4, 32(%rsp)
	movq	32(%rsp), %r12
	movq	40(%rsp), %rsi
	vmovdqa	32(%rsp), %ymm5
	vmovq	%r12, %xmm4
	vmovdqa	%ymm5, 576(%rsp)
	vpmullw	%ymm7, %ymm6, %ymm5
	vpinsrq	$1, %rsi, %xmm4, %xmm4
	vpunpcklwd	%ymm3, %ymm5, %ymm2
	vpunpckhwd	%ymm3, %ymm5, %ymm5
	vperm2i128	$32, %ymm5, %ymm2, %ymm3
	vperm2i128	$49, %ymm5, %ymm2, %ymm2
	vpaddd	%ymm3, %ymm1, %ymm3
	vpaddd	%ymm2, %ymm1, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vpand	%ymm3, %ymm0, %ymm3
	vpand	%ymm2, %ymm0, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpermq	$216, %ymm2, %ymm7
	vmovdqa	%ymm7, 32(%rsp)
	movq	32(%rsp), %rsi
	movq	40(%rsp), %r12
	vmovdqa	32(%rsp), %ymm7
	vmovdqa	%xmm4, -128(%rax)
	vmovdqa	592(%rsp), %xmm5
	vmovdqa	%xmm4, 128(%rsp)
	vmovq	%rsi, %xmm6
	vmovdqa	%ymm7, 608(%rsp)
	vpinsrq	$1, %r12, %xmm6, %xmm2
	vmovdqa	624(%rsp), %xmm3
	vmovdqa	%xmm2, -96(%rax)
	vmovdqa	%xmm5, -112(%rax)
	vmovdqa	%xmm3, -80(%rax)
	vmovdqa	-64(%rcx), %ymm4
	vpmullw	-64(%rdx), %ymm4, %ymm4
	vmovdqa	-32(%rdx), %ymm7
	vmovdqa	%xmm5, 144(%rsp)
	vmovdqa	-64(%rcx), %ymm5
	vmovdqa	-32(%rcx), %ymm6
	vmovdqa	%xmm2, 160(%rsp)
	vmovdqa	%xmm3, 176(%rsp)
	vpmulhw	-64(%rdx), %ymm5, %ymm3
	vpunpcklwd	%ymm3, %ymm4, %ymm2
	vpunpckhwd	%ymm3, %ymm4, %ymm4
	vperm2i128	$32, %ymm4, %ymm2, %ymm3
	vperm2i128	$49, %ymm4, %ymm2, %ymm2
	vpaddd	%ymm3, %ymm1, %ymm3
	vpaddd	%ymm2, %ymm1, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vpand	%ymm3, %ymm0, %ymm3
	vpand	%ymm2, %ymm0, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpmulhw	%ymm7, %ymm6, %ymm3
	vpermq	$216, %ymm2, %ymm4
	vmovdqa	%ymm4, 32(%rsp)
	movq	32(%rsp), %r12
	movq	40(%rsp), %rsi
	vmovq	%r12, %xmm5
	vpinsrq	$1, %rsi, %xmm5, %xmm4
	vmovdqa	32(%rsp), %ymm5
	vmovdqa	%xmm4, 64(%rsp)
	vmovdqa	%ymm5, 576(%rsp)
	vpmullw	%ymm7, %ymm6, %ymm5
	vpunpcklwd	%ymm3, %ymm5, %ymm2
	vpunpckhwd	%ymm3, %ymm5, %ymm5
	vperm2i128	$32, %ymm5, %ymm2, %ymm3
	vperm2i128	$49, %ymm5, %ymm2, %ymm2
	vmovdqa	592(%rsp), %xmm5
	vpaddd	%ymm3, %ymm1, %ymm3
	vpaddd	%ymm2, %ymm1, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vmovdqa	%xmm5, 80(%rsp)
	vpand	%ymm3, %ymm0, %ymm3
	vpand	%ymm2, %ymm0, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpermq	$216, %ymm2, %ymm6
	vmovdqa	%ymm6, 32(%rsp)
	movq	32(%rsp), %rsi
	movq	40(%rsp), %r12
	vmovdqa	32(%rsp), %ymm6
	vmovq	%rsi, %xmm7
	vmovdqa	%ymm6, 608(%rsp)
	vpinsrq	$1, %r12, %xmm7, %xmm2
	vmovdqa	%xmm2, 96(%rsp)
	vmovdqa	624(%rsp), %xmm3
	vmovdqa	%xmm4, -64(%rax)
	vmovdqa	%xmm5, -48(%rax)
	vmovdqa	%xmm2, -32(%rax)
	vmovdqa	%xmm3, -16(%rax)
	vmovdqa	%xmm3, 112(%rsp)
	cmpq	%r8, %rdx
	jne	.L56
	leal	4(,%r11,4), %edx
.L55:
	cmpl	%edx, %ebx
	jle	.L54
	movslq	%edx, %rax
	salq	$6, %rax
	leaq	(%r10,%rax), %rcx
	vmovdqa	(%rcx), %ymm1
	vmovdqa	32(%rcx), %ymm7
	leaq	(%r9,%rax), %rcx
	vmovdqa	(%rcx), %ymm0
	vmovdqa	32(%rcx), %ymm6
	movl	$16384, %ecx
	vpmullw	%ymm1, %ymm0, %ymm2
	vpmulhw	%ymm1, %ymm0, %ymm0
	vpunpcklwd	%ymm0, %ymm2, %ymm1
	vpunpckhwd	%ymm0, %ymm2, %ymm2
	vmovd	%ecx, %xmm0
	movl	$65535, %ecx
	vpbroadcastd	%xmm0, %ymm0
	vperm2i128	$32, %ymm2, %ymm1, %ymm3
	vperm2i128	$49, %ymm2, %ymm1, %ymm2
	vpaddd	%ymm3, %ymm0, %ymm3
	vmovd	%ecx, %xmm1
	vpaddd	%ymm2, %ymm0, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vpbroadcastd	%xmm1, %ymm1
	vpand	%ymm3, %ymm1, %ymm3
	vpand	%ymm2, %ymm1, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpmulhw	%ymm7, %ymm6, %ymm3
	vpermq	$216, %ymm2, %ymm4
	vmovdqa	%ymm4, 32(%rsp)
	movq	32(%rsp), %rsi
	movq	40(%rsp), %rcx
	vmovdqa	32(%rsp), %ymm5
	vmovq	%rsi, %xmm4
	vmovdqa	%ymm5, 576(%rsp)
	vpmullw	%ymm7, %ymm6, %ymm5
	vpinsrq	$1, %rcx, %xmm4, %xmm4
	vmovdqa	%xmm4, (%rdi,%rax)
	vpunpcklwd	%ymm3, %ymm5, %ymm2
	vpunpckhwd	%ymm3, %ymm5, %ymm5
	vperm2i128	$32, %ymm5, %ymm2, %ymm3
	vperm2i128	$49, %ymm5, %ymm2, %ymm2
	vpaddd	%ymm3, %ymm0, %ymm3
	vpaddd	%ymm2, %ymm0, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vpand	%ymm3, %ymm1, %ymm3
	vpand	%ymm2, %ymm1, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpermq	$216, %ymm2, %ymm7
	vmovdqa	%ymm7, 32(%rsp)
	movq	32(%rsp), %rcx
	movq	40(%rsp), %rsi
	vmovdqa	32(%rsp), %ymm7
	vmovq	%rcx, %xmm6
	leal	1(%rdx), %ecx
	vmovdqa	%ymm7, 608(%rsp)
	vpinsrq	$1, %rsi, %xmm6, %xmm2
	vmovdqa	624(%rsp), %xmm7
	vmovdqa	592(%rsp), %xmm6
	vmovdqa	%xmm2, 32(%rdi,%rax)
	vmovdqa	%xmm6, 16(%rdi,%rax)
	vmovdqa	%xmm7, 48(%rdi,%rax)
	cmpl	%ecx, %ebx
	jle	.L54
	leaq	64(%rax), %rcx
	leaq	(%r10,%rcx), %rsi
	vmovdqa	32(%rsi), %ymm7
	vmovdqa	(%rsi), %ymm2
	leaq	(%r9,%rcx), %rsi
	leal	2(%rdx), %ecx
	vmovdqa	(%rsi), %ymm3
	vmovdqa	32(%rsi), %ymm6
	vpmullw	%ymm2, %ymm3, %ymm4
	vpmulhw	%ymm2, %ymm3, %ymm3
	vpunpcklwd	%ymm3, %ymm4, %ymm2
	vpunpckhwd	%ymm3, %ymm4, %ymm4
	vperm2i128	$32, %ymm4, %ymm2, %ymm3
	vperm2i128	$49, %ymm4, %ymm2, %ymm2
	vpaddd	%ymm3, %ymm0, %ymm3
	vpaddd	%ymm2, %ymm0, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vpand	%ymm3, %ymm1, %ymm3
	vpand	%ymm2, %ymm1, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpmulhw	%ymm7, %ymm6, %ymm3
	vpermq	$216, %ymm2, %ymm4
	vmovdqa	%ymm4, 32(%rsp)
	movq	32(%rsp), %r8
	movq	40(%rsp), %rsi
	vmovdqa	32(%rsp), %ymm5
	vmovq	%r8, %xmm4
	vmovdqa	%ymm5, 576(%rsp)
	vpmullw	%ymm7, %ymm6, %ymm5
	vpinsrq	$1, %rsi, %xmm4, %xmm4
	vmovdqa	%xmm4, 64(%rdi,%rax)
	vpunpcklwd	%ymm3, %ymm5, %ymm2
	vpunpckhwd	%ymm3, %ymm5, %ymm5
	vperm2i128	$32, %ymm5, %ymm2, %ymm3
	vperm2i128	$49, %ymm5, %ymm2, %ymm2
	vpaddd	%ymm3, %ymm0, %ymm3
	vpaddd	%ymm2, %ymm0, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vpand	%ymm3, %ymm1, %ymm3
	vpand	%ymm2, %ymm1, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpermq	$216, %ymm2, %ymm6
	vmovdqa	%ymm6, 32(%rsp)
	movq	32(%rsp), %rsi
	movq	40(%rsp), %r8
	vmovdqa	32(%rsp), %ymm6
	vmovq	%rsi, %xmm7
	vmovdqa	%ymm6, 608(%rsp)
	vpinsrq	$1, %r8, %xmm7, %xmm2
	vmovdqa	624(%rsp), %xmm6
	vmovdqa	592(%rsp), %xmm7
	vmovdqa	%xmm2, 96(%rdi,%rax)
	vmovdqa	%xmm7, 80(%rdi,%rax)
	vmovdqa	%xmm6, 112(%rdi,%rax)
	cmpl	%ecx, %ebx
	jle	.L54
	leaq	128(%rax), %rcx
	addl	$3, %edx
	leaq	(%r10,%rcx), %rsi
	vmovdqa	32(%rsi), %ymm7
	vmovdqa	(%rsi), %ymm2
	leaq	(%r9,%rcx), %rsi
	vmovdqa	(%rsi), %ymm3
	vmovdqa	32(%rsi), %ymm6
	vpmullw	%ymm2, %ymm3, %ymm4
	vpmulhw	%ymm2, %ymm3, %ymm3
	vpunpcklwd	%ymm3, %ymm4, %ymm2
	vpunpckhwd	%ymm3, %ymm4, %ymm4
	vperm2i128	$32, %ymm4, %ymm2, %ymm3
	vperm2i128	$49, %ymm4, %ymm2, %ymm2
	vpaddd	%ymm3, %ymm0, %ymm3
	vpaddd	%ymm2, %ymm0, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vpand	%ymm3, %ymm1, %ymm3
	vpand	%ymm2, %ymm1, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpmulhw	%ymm7, %ymm6, %ymm3
	vpermq	$216, %ymm2, %ymm4
	vmovdqa	%ymm4, 32(%rsp)
	movq	32(%rsp), %r8
	movq	40(%rsp), %rsi
	vmovdqa	32(%rsp), %ymm5
	vmovq	%r8, %xmm4
	vmovdqa	%ymm5, 576(%rsp)
	vpmullw	%ymm7, %ymm6, %ymm5
	vpinsrq	$1, %rsi, %xmm4, %xmm4
	vmovdqa	%xmm4, 128(%rdi,%rax)
	vpunpcklwd	%ymm3, %ymm5, %ymm2
	vpunpckhwd	%ymm3, %ymm5, %ymm5
	vperm2i128	$32, %ymm5, %ymm2, %ymm3
	vperm2i128	$49, %ymm5, %ymm2, %ymm2
	vpaddd	%ymm3, %ymm0, %ymm3
	vpaddd	%ymm2, %ymm0, %ymm2
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vpand	%ymm3, %ymm1, %ymm3
	vpand	%ymm2, %ymm1, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpermq	$216, %ymm2, %ymm7
	vmovdqa	%ymm7, 32(%rsp)
	movq	32(%rsp), %rsi
	movq	40(%rsp), %r8
	vmovdqa	32(%rsp), %ymm6
	vmovq	%rsi, %xmm7
	vmovdqa	%ymm6, 608(%rsp)
	vpinsrq	$1, %r8, %xmm7, %xmm2
	vmovdqa	624(%rsp), %xmm6
	vmovdqa	592(%rsp), %xmm7
	vmovdqa	%xmm2, 160(%rdi,%rax)
	vmovdqa	%xmm7, 144(%rdi,%rax)
	vmovdqa	%xmm6, 176(%rdi,%rax)
	cmpl	%edx, %ebx
	jle	.L54
	leaq	192(%rax), %rdx
	addq	%rdx, %r10
	addq	%rdx, %r9
	vmovdqa	(%r10), %ymm2
	vmovdqa	(%r9), %ymm3
	vmovdqa	32(%r9), %ymm5
	vmovdqa	32(%r10), %ymm6
	vpmullw	%ymm2, %ymm3, %ymm4
	vpmulhw	%ymm2, %ymm3, %ymm3
	vpunpcklwd	%ymm3, %ymm4, %ymm2
	vpunpckhwd	%ymm3, %ymm4, %ymm4
	vperm2i128	$32, %ymm4, %ymm2, %ymm3
	vperm2i128	$49, %ymm4, %ymm2, %ymm2
	vpaddd	%ymm3, %ymm0, %ymm3
	vpaddd	%ymm2, %ymm0, %ymm2
	vpmullw	%ymm6, %ymm5, %ymm4
	vpsrad	$15, %ymm3, %ymm3
	vpsrad	$15, %ymm2, %ymm2
	vpand	%ymm3, %ymm1, %ymm3
	vpand	%ymm2, %ymm1, %ymm2
	vpackusdw	%ymm2, %ymm3, %ymm2
	vpermq	$216, %ymm2, %ymm7
	vpmulhw	%ymm6, %ymm5, %ymm2
	vmovdqa	%ymm7, 32(%rsp)
	movq	32(%rsp), %rsi
	movq	40(%rsp), %rcx
	vmovq	%rsi, %xmm7
	vpinsrq	$1, %rcx, %xmm7, %xmm3
	vmovdqa	32(%rsp), %ymm7
	vmovdqa	%xmm3, 192(%rdi,%rax)
	vpunpcklwd	%ymm2, %ymm4, %ymm5
	vpunpckhwd	%ymm2, %ymm4, %ymm4
	vmovdqa	%ymm7, 576(%rsp)
	vperm2i128	$32, %ymm4, %ymm5, %ymm2
	vperm2i128	$49, %ymm4, %ymm5, %ymm5
	vpaddd	%ymm2, %ymm0, %ymm2
	vpaddd	%ymm5, %ymm0, %ymm0
	vpsrad	$15, %ymm0, %ymm0
	vpsrad	$15, %ymm2, %ymm2
	vpand	%ymm2, %ymm1, %ymm2
	vpand	%ymm0, %ymm1, %ymm1
	vpackusdw	%ymm1, %ymm2, %ymm0
	vpermq	$216, %ymm0, %ymm1
	vmovdqa	%ymm1, 32(%rsp)
	movq	32(%rsp), %rcx
	movq	40(%rsp), %rsi
	vmovq	%rcx, %xmm1
	vpinsrq	$1, %rsi, %xmm1, %xmm0
	vmovdqa	32(%rsp), %ymm1
	vmovdqa	%xmm0, 32(%rdi,%rdx)
	vmovdqa	%ymm1, 608(%rsp)
	vmovdqa	592(%rsp), %xmm1
	vmovdqa	624(%rsp), %xmm0
	vmovdqa	%xmm1, 16(%rdi,%rdx)
	vmovdqa	%xmm0, 48(%rdi,%rdx)
.L54:
	movq	696(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L63
	vzeroupper
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%r12
	popq	%rbp
	.cfi_remember_state
	.cfi_def_cfa 7, 8
	ret
.L59:
	.cfi_restore_state
	xorl	%edx, %edx
	jmp	.L55
.L63:
	vzeroupper
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE9613:
	.size	componentwise_multiply_real_avx512_unroll4, .-componentwise_multiply_real_avx512_unroll4
	.p2align 4
	.globl	componentwise_multiply_real_sse4
	.type	componentwise_multiply_real_sse4, @function
componentwise_multiply_real_sse4:
.LFB9608:
	.cfi_startproc
	endbr64
	shrw	$3, %cx
	je	.L71
	movzwl	%cx, %ecx
	xorl	%eax, %eax
	salq	$4, %rcx
	.p2align 4,,10
	.p2align 3
.L66:
	vmovdqa	(%rdi,%rax), %xmm1
	vpmulhrsw	(%rsi,%rax), %xmm1, %xmm0
	vmovdqa	%xmm0, (%rdx,%rax)
	addq	$16, %rax
	cmpq	%rax, %rcx
	jne	.L66
.L71:
	ret
	.cfi_endproc
.LFE9608:
	.size	componentwise_multiply_real_sse4, .-componentwise_multiply_real_sse4
	.p2align 4
	.globl	componentwise_multiply_real_sse4_unroll4
	.type	componentwise_multiply_real_sse4_unroll4, @function
componentwise_multiply_real_sse4_unroll4:
.LFB9609:
	.cfi_startproc
	endbr64
	shrw	$3, %cx
	movq	%rdi, %r9
	movq	%rdx, %r8
	movq	%rsi, %rdi
	movzwl	%cx, %r10d
	cmpw	$3, %cx
	jbe	.L76
	leal	-4(%r10), %r11d
	movq	%rsi, %rax
	movq	%r9, %rcx
	shrl	$2, %r11d
	movl	%r11d, %esi
	salq	$6, %rsi
	leaq	64(%rdi,%rsi), %rsi
	.p2align 4,,10
	.p2align 3
.L74:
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
	jne	.L74
	leal	4(,%r11,4), %edx
.L73:
	cmpl	%edx, %r10d
	jle	.L78
	movslq	%edx, %rax
	leal	1(%rdx), %ecx
	salq	$4, %rax
	vmovdqa	(%r9,%rax), %xmm5
	vpmulhrsw	(%rdi,%rax), %xmm5, %xmm0
	vmovdqa	%xmm0, (%r8,%rax)
	cmpl	%ecx, %r10d
	jle	.L78
	leal	2(%rdx), %ecx
	vmovdqa	16(%r9,%rax), %xmm6
	vpmulhrsw	16(%rdi,%rax), %xmm6, %xmm0
	vmovdqa	%xmm0, 16(%r8,%rax)
	cmpl	%ecx, %r10d
	jle	.L78
	addl	$3, %edx
	vmovdqa	32(%r9,%rax), %xmm7
	vpmulhrsw	32(%rdi,%rax), %xmm7, %xmm0
	vmovdqa	%xmm0, 32(%r8,%rax)
	cmpl	%r10d, %edx
	jge	.L78
	vmovdqa	48(%r9,%rax), %xmm0
	vpmulhrsw	48(%rdi,%rax), %xmm0, %xmm0
	vmovdqa	%xmm0, 48(%r8,%rax)
.L78:
	ret
	.p2align 4,,10
	.p2align 3
.L76:
	xorl	%edx, %edx
	jmp	.L73
	.cfi_endproc
.LFE9609:
	.size	componentwise_multiply_real_sse4_unroll4, .-componentwise_multiply_real_sse4_unroll4
	.p2align 4
	.globl	componentwise_multiply_real_avx2
	.type	componentwise_multiply_real_avx2, @function
componentwise_multiply_real_avx2:
.LFB9610:
	.cfi_startproc
	endbr64
	shrw	$4, %cx
	je	.L86
	movzwl	%cx, %ecx
	xorl	%eax, %eax
	salq	$5, %rcx
	.p2align 4,,10
	.p2align 3
.L81:
	vmovdqa	(%rdi,%rax), %ymm1
	vpmulhrsw	(%rsi,%rax), %ymm1, %ymm0
	vmovdqa	%ymm0, (%rdx,%rax)
	addq	$32, %rax
	cmpq	%rax, %rcx
	jne	.L81
	vzeroupper
.L86:
	ret
	.cfi_endproc
.LFE9610:
	.size	componentwise_multiply_real_avx2, .-componentwise_multiply_real_avx2
	.p2align 4
	.globl	componentwise_multiply_real_avx2_unroll4
	.type	componentwise_multiply_real_avx2_unroll4, @function
componentwise_multiply_real_avx2_unroll4:
.LFB9611:
	.cfi_startproc
	endbr64
	shrw	$4, %cx
	movq	%rdi, %r9
	movq	%rdx, %r8
	movq	%rsi, %rdi
	movzwl	%cx, %r10d
	cmpw	$3, %cx
	jbe	.L91
	leal	-4(%r10), %r11d
	movq	%rsi, %rax
	movq	%r9, %rcx
	shrl	$2, %r11d
	movl	%r11d, %esi
	salq	$7, %rsi
	leaq	128(%rdi,%rsi), %rsi
	.p2align 4,,10
	.p2align 3
.L89:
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
	jne	.L89
	leal	4(,%r11,4), %edx
.L88:
	cmpl	%edx, %r10d
	jle	.L93
	movslq	%edx, %rax
	leal	1(%rdx), %ecx
	salq	$5, %rax
	vmovdqa	(%r9,%rax), %ymm5
	vpmulhrsw	(%rdi,%rax), %ymm5, %ymm0
	vmovdqa	%ymm0, (%r8,%rax)
	cmpl	%ecx, %r10d
	jle	.L93
	leal	2(%rdx), %ecx
	vmovdqa	32(%r9,%rax), %ymm6
	vpmulhrsw	32(%rdi,%rax), %ymm6, %ymm0
	vmovdqa	%ymm0, 32(%r8,%rax)
	cmpl	%ecx, %r10d
	jle	.L93
	addl	$3, %edx
	vmovdqa	64(%r9,%rax), %ymm7
	vpmulhrsw	64(%rdi,%rax), %ymm7, %ymm0
	vmovdqa	%ymm0, 64(%r8,%rax)
	cmpl	%r10d, %edx
	jge	.L93
	vmovdqa	96(%r9,%rax), %ymm0
	vpmulhrsw	96(%rdi,%rax), %ymm0, %ymm0
	vmovdqa	%ymm0, 96(%r8,%rax)
.L93:
	vzeroupper
	ret
	.p2align 4,,10
	.p2align 3
.L91:
	xorl	%edx, %edx
	jmp	.L88
	.cfi_endproc
.LFE9611:
	.size	componentwise_multiply_real_avx2_unroll4, .-componentwise_multiply_real_avx2_unroll4
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC4:
	.string	"allocation failed\n"
.LC7:
	.string	"scalar"
.LC8:
	.string	"scalar_round"
.LC9:
	.string	"scalar_autovec"
.LC10:
	.string	"sse4"
.LC11:
	.string	"sse4_unroll4"
.LC12:
	.string	"avx2"
.LC13:
	.string	"avx2_unroll4"
.LC14:
	.string	"avx512"
.LC15:
	.string	"avx512_unroll4"
.LC16:
	.string	"N must be between 1 and %d\n"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC17:
	.string	"Unknown method '%s'. Available:\n"
	.section	.rodata.str1.1
.LC18:
	.string	"  %s\n"
	.section	.rodata.str1.8
	.align 8
.LC19:
	.string	"Ran %s with N=%d for 1000 iterations\n"
	.align 8
.LC20:
	.string	"method,N,avg_cycles,max_cycles"
	.section	.rodata.str1.1
.LC23:
	.string	"%s,%d,%d,%d\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB9614:
	.cfi_startproc
	endbr64
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register 6
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-32, %rsp
	subq	$384, %rsp
	.cfi_offset 15, -24
	.cfi_offset 14, -32
	.cfi_offset 13, -40
	.cfi_offset 12, -48
	.cfi_offset 3, -56
	movl	%edi, 88(%rsp)
	movl	$64, %edi
	movq	%rsi, 80(%rsp)
	movl	$131072, %esi
	movq	%fs:40, %rax
	movq	%rax, 376(%rsp)
	xorl	%eax, %eax
	call	aligned_alloc@PLT
	movl	$131072, %esi
	movl	$64, %edi
	movq	%rax, %r14
	call	aligned_alloc@PLT
	movl	$131072, %esi
	movl	$64, %edi
	movq	%rax, %r12
	call	aligned_alloc@PLT
	testq	%r14, %r14
	movq	%rax, %r15
	sete	%al
	testq	%r12, %r12
	sete	%dl
	orb	%dl, %al
	jne	.L120
	testq	%r15, %r15
	movq	80(%rsp), %r8
	je	.L120
	movl	$16, %edx
	vmovdqa	.LC3(%rip), %ymm3
	xorl	%eax, %eax
	vmovd	%edx, %xmm5
	movl	$8, %edx
	vmovd	%edx, %xmm4
	movl	$65535, %edx
	vpbroadcastd	%xmm5, %ymm5
	vmovd	%edx, %xmm2
	vpbroadcastd	%xmm4, %ymm4
	vpbroadcastd	%xmm2, %ymm2
.L95:
	vmovdqa	%ymm3, %ymm0
	vpaddd	%ymm5, %ymm3, %ymm3
	vpaddd	%ymm4, %ymm0, %ymm1
	vpand	%ymm0, %ymm2, %ymm0
	vpand	%ymm1, %ymm2, %ymm1
	vpackusdw	%ymm1, %ymm0, %ymm0
	vpermq	$216, %ymm0, %ymm0
	vpsllw	$8, %ymm0, %ymm1
	vpsubw	%ymm0, %ymm1, %ymm1
	vmovdqa	%ymm1, (%r14,%rax)
	vpsllw	$1, %ymm0, %ymm1
	vpaddw	%ymm0, %ymm1, %ymm1
	vpsllw	$2, %ymm1, %ymm1
	vpaddw	%ymm0, %ymm1, %ymm0
	vmovdqa	%ymm0, (%r12,%rax)
	addq	$32, %rax
	cmpq	$131072, %rax
	jne	.L95
	leaq	componentwise_multiply_real_scalar(%rip), %rax
	leaq	.LC7(%rip), %rcx
	cmpl	$3, 88(%rsp)
	movl	$16, 176(%rsp)
	movq	%rax, 168(%rsp)
	leaq	componentwise_multiply_real_scalar_round(%rip), %rax
	leaq	.LC8(%rip), %rbx
	movq	%rax, 192(%rsp)
	leaq	componentwise_multiply_real_scalar_autovec(%rip), %rax
	leaq	.LC9(%rip), %r13
	movq	%rax, 216(%rsp)
	leaq	.LC10(%rip), %rax
	movq	%rax, 232(%rsp)
	leaq	componentwise_multiply_real_sse4(%rip), %rax
	movq	%rax, 240(%rsp)
	leaq	.LC11(%rip), %rax
	movq	%rax, 256(%rsp)
	leaq	componentwise_multiply_real_sse4_unroll4(%rip), %rax
	movq	%rax, 264(%rsp)
	leaq	.LC12(%rip), %rax
	movq	%rax, 280(%rsp)
	leaq	componentwise_multiply_real_avx2(%rip), %rax
	movq	%rax, 288(%rsp)
	leaq	.LC13(%rip), %rax
	movq	%rax, 304(%rsp)
	leaq	componentwise_multiply_real_avx2_unroll4(%rip), %rax
	movq	%rax, 312(%rsp)
	leaq	.LC14(%rip), %rax
	movq	%rax, 328(%rsp)
	leaq	componentwise_multiply_real_avx512(%rip), %rax
	movq	%rax, 336(%rsp)
	leaq	.LC15(%rip), %rax
	movq	%rax, 352(%rsp)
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
	movq	%rax, 360(%rsp)
	movl	$128, 368(%rsp)
	je	.L133
	leaq	.LC20(%rip), %rdi
	vzeroupper
	leaq	144(%rsp), %r13
	call	puts@PLT
	movq	%r13, 8(%rsp)
	leaq	96(%rsp), %rax
	movq	%r14, %r13
	vmovdqa	.LC21(%rip), %ymm0
	leaq	160(%rsp), %rsi
	movq	%rax, %rbx
	movq	%rsi, 16(%rsp)
	leaq	376(%rsp), %rsi
	vmovdqa	%ymm0, 96(%rsp)
	vmovdqa	.LC22(%rip), %xmm0
	movq	%rsi, 40(%rsp)
	vmovdqa	%xmm0, 128(%rsp)
	vzeroupper
.L110:
	movl	(%rbx), %eax
	movq	16(%rsp), %r10
	movq	%rbx, 24(%rsp)
	movq	%r13, %r14
	movl	%eax, 52(%rsp)
	movzwl	%ax, %eax
	movl	%eax, 88(%rsp)
	jmp	.L109
	.p2align 4,,10
	.p2align 3
.L106:
	addq	$24, %r10
	cmpq	%r10, 40(%rsp)
	je	.L134
.L109:
	movl	52(%rsp), %eax
	cmpl	%eax, 16(%r10)
	jg	.L106
	movq	%r10, 80(%rsp)
	movq	8(%r10), %r13
	movl	$100, %ebx
	.p2align 4,,10
	.p2align 3
.L107:
	movl	88(%rsp), %ecx
	movq	%r15, %rdx
	movq	%r12, %rsi
	movq	%r14, %rdi
	call	*%r13
	subl	$1, %ebx
	jne	.L107
	movq	80(%rsp), %r10
	movq	%r15, 64(%rsp)
	xorl	%r9d, %r9d
	xorl	%ecx, %ecx
	movl	$10000, %eax
	movq	%r13, 56(%rsp)
	movq	%r9, %r13
	movq	%r10, 32(%rsp)
	movq	%r14, 80(%rsp)
	movq	%rcx, %r14
	movq	%r12, 72(%rsp)
	movl	%eax, %r12d
	.p2align 4,,10
	.p2align 3
.L108:
#APP
# 27 "time_meas.h" 1
	rdtsc
# 0 "" 2
#NO_APP
	movl	88(%rsp), %ecx
	movq	72(%rsp), %rsi
	movq	%rdx, %rbx
	movq	%rax, %r15
	movq	64(%rsp), %rdx
	movq	80(%rsp), %rdi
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
	jne	.L108
	movq	%r14, %rcx
	movq	32(%rsp), %r10
	movq	%r13, %r9
	movl	$2, %edi
	movabsq	$3777893186295716171, %rax
	movq	80(%rsp), %r14
	movq	72(%rsp), %r12
	leaq	.LC23(%rip), %rsi
	imulq	%rcx
	sarq	$63, %rcx
	xorl	%eax, %eax
	movq	%r10, 80(%rsp)
	movq	64(%rsp), %r15
	sarq	$11, %rdx
	movq	%rdx, %r8
	movq	(%r10), %rdx
	subl	%ecx, %r8d
	movl	52(%rsp), %ecx
	call	__printf_chk@PLT
	movq	80(%rsp), %r10
	addq	$24, %r10
	cmpq	%r10, 40(%rsp)
	jne	.L109
.L134:
	movq	24(%rsp), %rbx
	movq	8(%rsp), %rax
	movq	%r14, %r13
	addq	$4, %rbx
	cmpq	%rax, %rbx
	jne	.L110
.L132:
	movq	%r14, %rdi
	call	free@PLT
	movq	%r12, %rdi
	call	free@PLT
	movq	%r15, %rdi
	call	free@PLT
	xorl	%eax, %eax
.L94:
	movq	376(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L135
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
.L133:
	.cfi_restore_state
	movq	8(%r8), %rax
	movq	16(%r8), %rdi
	xorl	%esi, %esi
	movl	$10, %edx
	movq	%rax, 80(%rsp)
	vzeroupper
	call	strtol@PLT
	leaq	.LC7(%rip), %rcx
	movq	%rax, 72(%rsp)
	subl	$1, %eax
	cmpl	$65535, %eax
	ja	.L136
	movq	80(%rsp), %rsi
	movq	%rcx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L101
	movq	80(%rsp), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L113
	movq	80(%rsp), %rbx
	movq	%r13, %rdi
	movq	%rbx, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L114
	movq	%rbx, %rsi
	leaq	.LC10(%rip), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L115
	movq	%rbx, %rsi
	leaq	.LC11(%rip), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L116
	movq	%rbx, %rsi
	leaq	.LC12(%rip), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L117
	movq	%rbx, %rsi
	leaq	.LC13(%rip), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L118
	movq	%rbx, %rsi
	leaq	.LC14(%rip), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L119
	movq	%rbx, %rsi
	leaq	.LC15(%rip), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L137
	movq	80(%rsp), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC17(%rip), %rdx
	xorl	%eax, %eax
	movl	$2, %esi
	leaq	160(%rsp), %rbx
	leaq	376(%rsp), %r13
	call	__fprintf_chk@PLT
	leaq	.LC18(%rip), %r12
.L104:
	movq	(%rbx), %rcx
	movq	stderr(%rip), %rdi
	movq	%r12, %rdx
	xorl	%eax, %eax
	movl	$2, %esi
	addq	$24, %rbx
	call	__fprintf_chk@PLT
	cmpq	%rbx, %r13
	jne	.L104
	jmp	.L97
.L113:
	movl	$1, %eax
.L101:
	cltq
	movzwl	72(%rsp), %r13d
	movl	$1000, %ebx
	imulq	$24, %rax, %rax
	movq	168(%rsp,%rax), %rax
	movq	%rax, 88(%rsp)
.L103:
	movq	88(%rsp), %rax
	movl	%r13d, %ecx
	movq	%r15, %rdx
	movq	%r12, %rsi
	movq	%r14, %rdi
	call	*%rax
	subl	$1, %ebx
	jne	.L103
	movl	72(%rsp), %ecx
	movq	80(%rsp), %rdx
	movl	$2, %edi
	xorl	%eax, %eax
	leaq	.LC19(%rip), %rsi
	call	__printf_chk@PLT
	jmp	.L132
.L136:
	movq	stderr(%rip), %rdi
	movl	$65536, %ecx
	leaq	.LC16(%rip), %rdx
	xorl	%eax, %eax
	movl	$2, %esi
	call	__fprintf_chk@PLT
.L97:
	movl	$1, %eax
	jmp	.L94
.L118:
	movl	$6, %eax
	jmp	.L101
.L114:
	movl	$2, %eax
	jmp	.L101
.L116:
	movl	$4, %eax
	jmp	.L101
.L115:
	movl	$3, %eax
	jmp	.L101
.L120:
	movq	stderr(%rip), %rcx
	movl	$18, %edx
	movl	$1, %esi
	leaq	.LC4(%rip), %rdi
	call	fwrite@PLT
	jmp	.L97
.L135:
	call	__stack_chk_fail@PLT
.L117:
	movl	$5, %eax
	jmp	.L101
.L137:
	movl	$8, %eax
	jmp	.L101
.L119:
	movl	$7, %eax
	jmp	.L101
	.cfi_endproc
.LFE9614:
	.size	main, .-main
	.section	.rodata.cst32,"aM",@progbits,32
	.align 32
.LC3:
	.long	0
	.long	1
	.long	2
	.long	3
	.long	4
	.long	5
	.long	6
	.long	7
	.align 32
.LC21:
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
.LC22:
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
