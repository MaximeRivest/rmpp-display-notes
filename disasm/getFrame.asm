
../quill/vendor/libqsgepaper.so:     file format elf64-littleaarch64


Disassembly of section .text:

000000000005ba08 <getFrame@@Base>:
   5ba08:	f00001a8 	adrp	x8, 92000 <_ZZNSt8__detail18__waiter_pool_base6_S_forEPKvE3__w@@Base+0x180>
   5ba0c:	f947990a 	ldr	x10, [x8, #3888]
   5ba10:	b9402148 	ldr	w8, [x10, #32]
   5ba14:	92405d08 	and	x8, x8, #0xffffff
   5ba18:	8b080148 	add	x8, x10, x8
   5ba1c:	b860d908 	ldr	w8, [x8, w0, sxtw #2]
   5ba20:	92405d08 	and	x8, x8, #0xffffff
   5ba24:	8b080148 	add	x8, x10, x8
   5ba28:	b861d908 	ldr	w8, [x8, w1, sxtw #2]
   5ba2c:	92405d08 	and	x8, x8, #0xffffff
   5ba30:	8b08014f 	add	x15, x10, x8
   5ba34:	3940a148 	ldrb	w8, [x10, #40]
   5ba38:	394001f0 	ldrb	w16, [x15]
   5ba3c:	6b08021f 	cmp	w16, w8
   5ba40:	54000061 	b.ne	5ba4c <getFrame@@Base+0x44>  // b.any
   5ba44:	2a1f03e0 	mov	w0, wzr
   5ba48:	d65f03c0 	ret
   5ba4c:	f00001ab 	adrp	x11, 92000 <_ZZNSt8__detail18__waiter_pool_base6_S_forEPKvE3__w@@Base+0x180>
   5ba50:	f00001ad 	adrp	x13, 92000 <_ZZNSt8__detail18__waiter_pool_base6_S_forEPKvE3__w@@Base+0x180>
   5ba54:	5280008c 	mov	w12, #0x4                   	// #4
   5ba58:	5280004e 	mov	w14, #0x2                   	// #2
   5ba5c:	3940a54a 	ldrb	w10, [x10, #41]
   5ba60:	2a1f03e0 	mov	w0, wzr
   5ba64:	b94f396b 	ldr	w11, [x11, #3896]
   5ba68:	2a1f03e9 	mov	w9, wzr
   5ba6c:	7100117f 	cmp	w11, #0x4
   5ba70:	1a8c01cb 	csel	w11, w14, w12, eq	// eq = none
   5ba74:	b94f3dac 	ldr	w12, [x13, #3900]
   5ba78:	5280006d 	mov	w13, #0x3                   	// #3
   5ba7c:	4b0b03ee 	neg	w14, w11
   5ba80:	1a9f15ad 	csinc	w13, w13, wzr, ne	// ne = any
   5ba84:	1400000b 	b	5bab0 <getFrame@@Base+0xa8>
   5ba88:	394005f0 	ldrb	w16, [x15, #1]
   5ba8c:	910009ef 	add	x15, x15, #0x2
   5ba90:	11000611 	add	w17, w16, #0x1
   5ba94:	1b102570 	madd	w16, w11, w16, w9
   5ba98:	1b112569 	madd	w9, w11, w17, w9
   5ba9c:	0b1001b0 	add	w16, w13, w16
   5baa0:	1acc0a00 	udiv	w0, w16, w12
   5baa4:	394001f0 	ldrb	w16, [x15]
   5baa8:	6b08021f 	cmp	w16, w8
   5baac:	540001a0 	b.eq	5bae0 <getFrame@@Base+0xd8>  // b.none
   5bab0:	6b30015f 	cmp	w10, w16, uxtb
   5bab4:	54fffea1 	b.ne	5ba88 <getFrame@@Base+0x80>  // b.any
   5bab8:	394005f0 	ldrb	w16, [x15, #1]
   5babc:	910009ef 	add	x15, x15, #0x2
   5bac0:	6b0a021f 	cmp	w16, w10
   5bac4:	54ffff00 	b.eq	5baa4 <getFrame@@Base+0x9c>  // b.none
   5bac8:	384015f0 	ldrb	w16, [x15], #1
   5bacc:	0b0b0129 	add	w9, w9, w11
   5bad0:	6b0a021f 	cmp	w16, w10
   5bad4:	54ffffa1 	b.ne	5bac8 <getFrame@@Base+0xc0>  // b.any
   5bad8:	0b0901d0 	add	w16, w14, w9
   5badc:	17fffff0 	b	5ba9c <getFrame@@Base+0x94>
   5bae0:	d65f03c0 	ret
   5bae4:	d503201f 	nop
