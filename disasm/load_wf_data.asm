
../quill/vendor/libqsgepaper.so:     file format elf64-littleaarch64


Disassembly of section .text:

000000000005bbf8 <load_wf_data@@Base>:
   5bbf8:	f81b0ffb 	str	x27, [sp, #-80]!
   5bbfc:	a90167fa 	stp	x26, x25, [sp, #16]
   5bc00:	a9025ff8 	stp	x24, x23, [sp, #32]
   5bc04:	a90357f6 	stp	x22, x21, [sp, #48]
   5bc08:	a9044ff4 	stp	x20, x19, [sp, #64]
   5bc0c:	f00001a9 	adrp	x9, 92000 <_ZZNSt8__detail18__waiter_pool_base6_S_forEPKvE3__w@@Base+0x180>
   5bc10:	f00001aa 	adrp	x10, 92000 <_ZZNSt8__detail18__waiter_pool_base6_S_forEPKvE3__w@@Base+0x180>
   5bc14:	f00001ab 	adrp	x11, 92000 <_ZZNSt8__detail18__waiter_pool_base6_S_forEPKvE3__w@@Base+0x180>
   5bc18:	d000006d 	adrp	x13, 69000 <_ZTSNSt6thread11_State_implINS_8_InvokerISt5tupleIJM10WorkerPoolFvvEPS3_EEEEEE@@Base+0x198>
   5bc1c:	2a1f03e8 	mov	w8, wzr
   5bc20:	5280064c 	mov	w12, #0x32                  	// #50
   5bc24:	f9479929 	ldr	x9, [x9, #3888]
   5bc28:	910ad1ad 	add	x13, x13, #0x2b4
   5bc2c:	b94f394a 	ldr	w10, [x10, #3896]
   5bc30:	b94f3d6b 	ldr	w11, [x11, #3900]
   5bc34:	39409530 	ldrb	w16, [x9, #37]
   5bc38:	14000006 	b	5bc50 <load_wf_data@@Base+0x58>
   5bc3c:	3940992e 	ldrb	w14, [x9, #38]
   5bc40:	1100050f 	add	w15, w8, #0x1
   5bc44:	6b0e011f 	cmp	w8, w14
   5bc48:	2a0f03e8 	mov	w8, w15
   5bc4c:	54001522 	b.cs	5bef0 <load_wf_data@@Base+0x2f8>  // b.hs, b.nlast
   5bc50:	7100c91f 	cmp	w8, #0x32
   5bc54:	aa1f03ee 	mov	x14, xzr
   5bc58:	1a8c310f 	csel	w15, w8, w12, cc	// cc = lo, ul, last
   5bc5c:	0aaf7def 	bic	w15, w15, w15, asr #31
   5bc60:	14000006 	b	5bc78 <load_wf_data@@Base+0x80>
   5bc64:	39409530 	ldrb	w16, [x9, #37]
   5bc68:	910005d1 	add	x17, x14, #0x1
   5bc6c:	eb1001df 	cmp	x14, x16
   5bc70:	aa1103ee 	mov	x14, x17
   5bc74:	54fffe42 	b.cs	5bc3c <load_wf_data@@Base+0x44>  // b.hs, b.nlast
   5bc78:	b9402131 	ldr	w17, [x9, #32]
   5bc7c:	12001e10 	and	w16, w16, #0xff
   5bc80:	11000610 	add	w16, w16, #0x1
   5bc84:	1b0f3a10 	madd	w16, w16, w15, w14
   5bc88:	92405e31 	and	x17, x17, #0xffffff
   5bc8c:	8b110131 	add	x17, x9, x17
   5bc90:	b86e7a21 	ldr	w1, [x17, x14, lsl #2]
   5bc94:	d37df211 	lsl	x17, x16, #3
   5bc98:	f8716802 	ldr	x2, [x0, x17]
   5bc9c:	92405c21 	and	x1, x1, #0xffffff
   5bca0:	8b010121 	add	x1, x9, x1
   5bca4:	b86f7821 	ldr	w1, [x1, x15, lsl #2]
   5bca8:	3900004f 	strb	w15, [x2]
   5bcac:	f8716803 	ldr	x3, [x0, x17]
   5bcb0:	92405c21 	and	x1, x1, #0xffffff
   5bcb4:	8b010122 	add	x2, x9, x1
   5bcb8:	7900047f 	strh	wzr, [x3, #2]
   5bcbc:	3940a121 	ldrb	w1, [x9, #40]
   5bcc0:	39400043 	ldrb	w3, [x2]
   5bcc4:	6b01007f 	cmp	w3, w1
   5bcc8:	54fffce0 	b.eq	5bc64 <load_wf_data@@Base+0x6c>  // b.none
   5bccc:	2a1f03e1 	mov	w1, wzr
   5bcd0:	14000006 	b	5bce8 <load_wf_data@@Base+0xf0>
   5bcd4:	91000842 	add	x2, x2, #0x2
   5bcd8:	39400043 	ldrb	w3, [x2]
   5bcdc:	3940a124 	ldrb	w4, [x9, #40]
   5bce0:	6b04007f 	cmp	w3, w4
   5bce4:	54fffc00 	b.eq	5bc64 <load_wf_data@@Base+0x6c>  // b.none
   5bce8:	3940a524 	ldrb	w4, [x9, #41]
   5bcec:	12001c74 	and	w20, w3, #0xff
   5bcf0:	6b04029f 	cmp	w20, w4
   5bcf4:	54000821 	b.ne	5bdf8 <load_wf_data@@Base+0x200>  // b.any
   5bcf8:	39400443 	ldrb	w3, [x2, #1]
   5bcfc:	91000842 	add	x2, x2, #0x2
   5bd00:	6b14007f 	cmp	w3, w20
   5bd04:	54000621 	b.ne	5bdc8 <load_wf_data@@Base+0x1d0>  // b.any
   5bd08:	17fffff4 	b	5bcd8 <load_wf_data@@Base+0xe0>
   5bd0c:	f8716806 	ldr	x6, [x0, x17]
   5bd10:	92400467 	and	x7, x3, #0x3
   5bd14:	11000833 	add	w19, w1, #0x2
   5bd18:	52800074 	mov	w20, #0x3                   	// #3
   5bd1c:	8b24ccc4 	add	x4, x6, w4, sxtw #3
   5bd20:	386769a6 	ldrb	w6, [x13, x7]
   5bd24:	11000427 	add	w7, w1, #0x1
   5bd28:	f9400484 	ldr	x4, [x4, #8]
   5bd2c:	3825c886 	strb	w6, [x4, w5, sxtw]
   5bd30:	1acb08e4 	udiv	w4, w7, w11
   5bd34:	f8716805 	ldr	x5, [x0, x17]
   5bd38:	d3420c66 	ubfx	x6, x3, #2, #2
   5bd3c:	386669a6 	ldrb	w6, [x13, x6]
   5bd40:	1b0b9c87 	msub	w7, w4, w11, w7
   5bd44:	790004a4 	strh	w4, [x5, #2]
   5bd48:	f8716805 	ldr	x5, [x0, x17]
   5bd4c:	8b24cca5 	add	x5, x5, w4, sxtw #3
   5bd50:	1acb0a64 	udiv	w4, w19, w11
   5bd54:	f94004a5 	ldr	x5, [x5, #8]
   5bd58:	3827c8a6 	strb	w6, [x5, w7, sxtw]
   5bd5c:	1b0bcc85 	msub	w5, w4, w11, w19
   5bd60:	f8716815 	ldr	x21, [x0, x17]
   5bd64:	52800086 	mov	w6, #0x4                   	// #4
   5bd68:	528000c7 	mov	w7, #0x6                   	// #6
   5bd6c:	53041473 	ubfx	w19, w3, #4, #2
   5bd70:	790006a4 	strh	w4, [x21, #2]
   5bd74:	f8716815 	ldr	x21, [x0, x17]
   5bd78:	0b140034 	add	w20, w1, w20
   5bd7c:	387349b3 	ldrb	w19, [x13, w19, uxtw]
   5bd80:	9ac72463 	lsr	x3, x3, x7
   5bd84:	0b060021 	add	w1, w1, w6
   5bd88:	386369a3 	ldrb	w3, [x13, x3]
   5bd8c:	8b24cea4 	add	x4, x21, w4, sxtw #3
   5bd90:	f9400484 	ldr	x4, [x4, #8]
   5bd94:	3825c893 	strb	w19, [x4, w5, sxtw]
   5bd98:	1acb0a84 	udiv	w4, w20, w11
   5bd9c:	f8716805 	ldr	x5, [x0, x17]
   5bda0:	790004a4 	strh	w4, [x5, #2]
   5bda4:	f8716805 	ldr	x5, [x0, x17]
   5bda8:	8b24cca5 	add	x5, x5, w4, sxtw #3
   5bdac:	1b0bd084 	msub	w4, w4, w11, w20
   5bdb0:	f94004a5 	ldr	x5, [x5, #8]
   5bdb4:	3824c8a3 	strb	w3, [x5, w4, sxtw]
   5bdb8:	38401443 	ldrb	w3, [x2], #1
   5bdbc:	3940a524 	ldrb	w4, [x9, #41]
   5bdc0:	6b04007f 	cmp	w3, w4
   5bdc4:	54fff8a0 	b.eq	5bcd8 <load_wf_data@@Base+0xe0>  // b.none
   5bdc8:	1acb0824 	udiv	w4, w1, w11
   5bdcc:	f8707806 	ldr	x6, [x0, x16, lsl #3]
   5bdd0:	12001c63 	and	w3, w3, #0xff
   5bdd4:	7100115f 	cmp	w10, #0x4
   5bdd8:	1b0b8485 	msub	w5, w4, w11, w1
   5bddc:	790004c4 	strh	w4, [x6, #2]
   5bde0:	54fff961 	b.ne	5bd0c <load_wf_data@@Base+0x114>  // b.any
   5bde4:	12000c73 	and	w19, w3, #0xf
   5bde8:	52800046 	mov	w6, #0x2                   	// #2
   5bdec:	52800087 	mov	w7, #0x4                   	// #4
   5bdf0:	52800034 	mov	w20, #0x1                   	// #1
   5bdf4:	17ffffe0 	b	5bd74 <load_wf_data@@Base+0x17c>
   5bdf8:	39400447 	ldrb	w7, [x2, #1]
   5bdfc:	92400683 	and	x3, x20, #0x3
   5be00:	12000e86 	and	w6, w20, #0xf
   5be04:	d3420e84 	ubfx	x4, x20, #2, #2
   5be08:	53047e85 	lsr	w5, w20, #4
   5be0c:	53041693 	ubfx	w19, w20, #4, #2
   5be10:	53067e94 	lsr	w20, w20, #6
   5be14:	110004e7 	add	w7, w7, #0x1
   5be18:	1400002b 	b	5bec4 <load_wf_data@@Base+0x2cc>
   5be1c:	f8716817 	ldr	x23, [x0, x17]
   5be20:	11000438 	add	w24, w1, #0x1
   5be24:	11000839 	add	w25, w1, #0x2
   5be28:	2a1303fa 	mov	w26, w19
   5be2c:	8b36cef6 	add	x22, x23, w22, sxtw #3
   5be30:	386369b7 	ldrb	w23, [x13, x3]
   5be34:	f94006d6 	ldr	x22, [x22, #8]
   5be38:	3835cad7 	strb	w23, [x22, w21, sxtw]
   5be3c:	1acb0b15 	udiv	w21, w24, w11
   5be40:	f8716816 	ldr	x22, [x0, x17]
   5be44:	386469b7 	ldrb	w23, [x13, x4]
   5be48:	790006d5 	strh	w21, [x22, #2]
   5be4c:	f8716816 	ldr	x22, [x0, x17]
   5be50:	8b35ced6 	add	x22, x22, w21, sxtw #3
   5be54:	1b0be2b5 	msub	w21, w21, w11, w24
   5be58:	f94006d8 	ldr	x24, [x22, #8]
   5be5c:	1acb0b36 	udiv	w22, w25, w11
   5be60:	3835cb17 	strb	w23, [x24, w21, sxtw]
   5be64:	1b0be6d5 	msub	w21, w22, w11, w25
   5be68:	f871681b 	ldr	x27, [x0, x17]
   5be6c:	52800097 	mov	w23, #0x4                   	// #4
   5be70:	52800078 	mov	w24, #0x3                   	// #3
   5be74:	2a1403f9 	mov	w25, w20
   5be78:	79000776 	strh	w22, [x27, #2]
   5be7c:	f871681b 	ldr	x27, [x0, x17]
   5be80:	0b180038 	add	w24, w1, w24
   5be84:	387a49ba 	ldrb	w26, [x13, w26, uxtw]
   5be88:	0b170021 	add	w1, w1, w23
   5be8c:	387949b9 	ldrb	w25, [x13, w25, uxtw]
   5be90:	710004e7 	subs	w7, w7, #0x1
   5be94:	8b36cf76 	add	x22, x27, w22, sxtw #3
   5be98:	f94006d6 	ldr	x22, [x22, #8]
   5be9c:	3835cada 	strb	w26, [x22, w21, sxtw]
   5bea0:	1acb0b15 	udiv	w21, w24, w11
   5bea4:	f8716816 	ldr	x22, [x0, x17]
   5bea8:	790006d5 	strh	w21, [x22, #2]
   5beac:	f8716816 	ldr	x22, [x0, x17]
   5beb0:	8b35ced6 	add	x22, x22, w21, sxtw #3
   5beb4:	1b0be2b5 	msub	w21, w21, w11, w24
   5beb8:	f94006d6 	ldr	x22, [x22, #8]
   5bebc:	3835cad9 	strb	w25, [x22, w21, sxtw]
   5bec0:	54fff0a0 	b.eq	5bcd4 <load_wf_data@@Base+0xdc>  // b.none
   5bec4:	1acb0836 	udiv	w22, w1, w11
   5bec8:	f8707817 	ldr	x23, [x0, x16, lsl #3]
   5becc:	7100115f 	cmp	w10, #0x4
   5bed0:	1b0b86d5 	msub	w21, w22, w11, w1
   5bed4:	790006f6 	strh	w22, [x23, #2]
   5bed8:	54fffa21 	b.ne	5be1c <load_wf_data@@Base+0x224>  // b.any
   5bedc:	52800057 	mov	w23, #0x2                   	// #2
   5bee0:	52800038 	mov	w24, #0x1                   	// #1
   5bee4:	2a0603fa 	mov	w26, w6
   5bee8:	2a0503f9 	mov	w25, w5
   5beec:	17ffffe4 	b	5be7c <load_wf_data@@Base+0x284>
   5bef0:	a9444ff4 	ldp	x20, x19, [sp, #64]
   5bef4:	2a1f03e0 	mov	w0, wzr
   5bef8:	a94357f6 	ldp	x22, x21, [sp, #48]
   5befc:	a9425ff8 	ldp	x24, x23, [sp, #32]
   5bf00:	a94167fa 	ldp	x26, x25, [sp, #16]
   5bf04:	f84507fb 	ldr	x27, [sp], #80
   5bf08:	d65f03c0 	ret
   5bf0c:	d503201f 	nop
