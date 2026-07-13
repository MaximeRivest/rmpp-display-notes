
../quill/vendor/libqsgepaper.so:     file format elf64-littleaarch64


Disassembly of section .text:

000000000005c4f0 <Decompress@@Base>:
   5c4f0:	34000761 	cbz	w1, 5c5dc <Decompress@@Base+0xec>
   5c4f4:	2a1f03e8 	mov	w8, wzr
   5c4f8:	52a0020c 	mov	w12, #0x100000              	// #1048576
   5c4fc:	d2c00029 	mov	x9, #0x100000000           	// #4294967296
   5c500:	2a0803ea 	mov	w10, w8
   5c504:	b240014d 	orr	x13, x10, #0x1
   5c508:	b27f014f 	orr	x15, x10, #0x2
   5c50c:	386a680b 	ldrb	w11, [x0, x10]
   5c510:	b240054a 	orr	x10, x10, #0x3
   5c514:	386d680e 	ldrb	w14, [x0, x13]
   5c518:	6b01015f 	cmp	w10, w1
   5c51c:	386f680d 	ldrb	w13, [x0, x15]
   5c520:	54000401 	b.ne	5c5a0 <Decompress@@Base+0xb0>  // b.any
   5c524:	2a1f03ea 	mov	w10, wzr
   5c528:	d360fd8f 	lsr	x15, x12, #32
   5c52c:	3400040d 	cbz	w13, 5c5ac <Decompress@@Base+0xbc>
   5c530:	b3781dcb 	bfi	x11, x14, #8, #8
   5c534:	cb0b01ee 	sub	x14, x15, x11
   5c538:	aa0c03eb 	mov	x11, x12
   5c53c:	d360fd6f 	lsr	x15, x11, #32
   5c540:	6b0c01ff 	cmp	w15, w12
   5c544:	54000462 	b.cs	5c5d0 <Decompress@@Base+0xe0>  // b.hs, b.nlast
   5c548:	386e4850 	ldrb	w16, [x2, w14, uxtw]
   5c54c:	8b09016b 	add	x11, x11, x9
   5c550:	910005ce 	add	x14, x14, #0x1
   5c554:	f10005ad 	subs	x13, x13, #0x1
   5c558:	382f6850 	strb	w16, [x2, x15]
   5c55c:	54ffff01 	b.ne	5c53c <Decompress@@Base+0x4c>  // b.any
   5c560:	11001108 	add	w8, w8, #0x4
   5c564:	6b01011f 	cmp	w8, w1
   5c568:	540000c2 	b.cs	5c580 <Decompress@@Base+0x90>  // b.hs, b.nlast
   5c56c:	d360fd6c 	lsr	x12, x11, #32
   5c570:	6b0b019f 	cmp	w12, w11
   5c574:	540002e2 	b.cs	5c5d0 <Decompress@@Base+0xe0>  // b.hs, b.nlast
   5c578:	8b09016b 	add	x11, x11, x9
   5c57c:	382c684a 	strb	w10, [x2, x12]
   5c580:	6b01011f 	cmp	w8, w1
   5c584:	540001e1 	b.ne	5c5c0 <Decompress@@Base+0xd0>  // b.any
   5c588:	d360fd6c 	lsr	x12, x11, #32
   5c58c:	6b0b019f 	cmp	w12, w11
   5c590:	54000202 	b.cs	5c5d0 <Decompress@@Base+0xe0>  // b.hs, b.nlast
   5c594:	8b09016b 	add	x11, x11, x9
   5c598:	382c684a 	strb	w10, [x2, x12]
   5c59c:	14000009 	b	5c5c0 <Decompress@@Base+0xd0>
   5c5a0:	386a680a 	ldrb	w10, [x0, x10]
   5c5a4:	d360fd8f 	lsr	x15, x12, #32
   5c5a8:	35fffc4d 	cbnz	w13, 5c530 <Decompress@@Base+0x40>
   5c5ac:	6b0c01ff 	cmp	w15, w12
   5c5b0:	54000102 	b.cs	5c5d0 <Decompress@@Base+0xe0>  // b.hs, b.nlast
   5c5b4:	8b09018b 	add	x11, x12, x9
   5c5b8:	11001108 	add	w8, w8, #0x4
   5c5bc:	382f684a 	strb	w10, [x2, x15]
   5c5c0:	aa0b03ec 	mov	x12, x11
   5c5c4:	6b01011f 	cmp	w8, w1
   5c5c8:	54fff9c3 	b.cc	5c500 <Decompress@@Base+0x10>  // b.lo, b.ul, b.last
   5c5cc:	14000005 	b	5c5e0 <Decompress@@Base+0xf0>
   5c5d0:	b0000060 	adrp	x0, 69000 <_ZTSNSt6thread11_State_implINS_8_InvokerISt5tupleIJM10WorkerPoolFvvEPS3_EEEEEE@@Base+0x198>
   5c5d4:	910a4c00 	add	x0, x0, #0x293
   5c5d8:	17fef2ca 	b	19100 <puts@plt>
   5c5dc:	52a0020b 	mov	w11, #0x100000              	// #1048576
   5c5e0:	d360fd68 	lsr	x8, x11, #32
   5c5e4:	b9000068 	str	w8, [x3]
   5c5e8:	d65f03c0 	ret
   5c5ec:	d503201f 	nop
