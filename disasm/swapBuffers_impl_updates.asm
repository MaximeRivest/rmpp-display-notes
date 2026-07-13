
../quill/vendor/libqsgepaper.so:     file format elf64-littleaarch64


Disassembly of section .text:

0000000000035760 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x160>:
   35760:	94001068 	bl	39900 <_ZN19EPFramebufferSwtconC1Ev@@Base+0xd70>
   35764:	aa1703e0 	mov	x0, x23
   35768:	97ff8b7e 	bl	18560 <_ZNK7QRegion5beginEv@plt>
   3576c:	aa0003f5 	mov	x21, x0
   35770:	aa1703e0 	mov	x0, x23
   35774:	97ff8d57 	bl	18cd0 <_ZNK7QRegion3endEv@plt>
   35778:	aa0003f6 	mov	x22, x0
   3577c:	eb0002bf 	cmp	x21, x0
   35780:	54000160 	b.eq	357ac <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x1ac>  // b.none
   35784:	d503201f 	nop
   35788:	a9400aa1 	ldp	x1, x2, [x21]
   3578c:	aa1303e0 	mov	x0, x19
   35790:	52800025 	mov	w5, #0x1                   	// #1
   35794:	528000e4 	mov	w4, #0x7                   	// #7
   35798:	52800043 	mov	w3, #0x2                   	// #2
   3579c:	97ff9315 	bl	1a3f0 <_ZN19EPFramebufferSwtcon6updateE5QRecti9PixelModei@plt>
   357a0:	910042b5 	add	x21, x21, #0x10
   357a4:	eb1502df 	cmp	x22, x21
   357a8:	54ffff01 	b.ne	35788 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x188>  // b.any
   357ac:	aa1403e0 	mov	x0, x20
   357b0:	97ff8b6c 	bl	18560 <_ZNK7QRegion5beginEv@plt>
   357b4:	aa0003f5 	mov	x21, x0
   357b8:	aa1403e0 	mov	x0, x20
   357bc:	97ff8d45 	bl	18cd0 <_ZNK7QRegion3endEv@plt>
   357c0:	aa0003f6 	mov	x22, x0
   357c4:	eb0002bf 	cmp	x21, x0
   357c8:	54000160 	b.eq	357f4 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x1f4>  // b.none
   357cc:	d503201f 	nop
   357d0:	a9400aa1 	ldp	x1, x2, [x21]
   357d4:	aa1303e0 	mov	x0, x19
   357d8:	52800025 	mov	w5, #0x1                   	// #1
   357dc:	528001e4 	mov	w4, #0xf                   	// #15
   357e0:	52800043 	mov	w3, #0x2                   	// #2
   357e4:	97ff9303 	bl	1a3f0 <_ZN19EPFramebufferSwtcon6updateE5QRecti9PixelModei@plt>
   357e8:	910042b5 	add	x21, x21, #0x10
   357ec:	eb1502df 	cmp	x22, x21
   357f0:	54ffff01 	b.ne	357d0 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x1d0>  // b.any
   357f4:	94001923 	bl	3bc80 <_ZN19EPFramebufferSwtconC1Ev@@Base+0x30f0>
   357f8:	aa1403e0 	mov	x0, x20
   357fc:	97ff8dd1 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35800:	aa1303e0 	mov	x0, x19
   35804:	97ff9167 	bl	19da0 <_ZN18EPFramebufferAcep219scheduleTModeUpdateEv@plt>
   35808:	f9408660 	ldr	x0, [x19, #264]
   3580c:	aa1403e1 	mov	x1, x20
   35810:	7901e3ff 	strh	wzr, [sp, #240]
   35814:	97fffd97 	bl	34e70 <_ZNK18EPFramebufferAcep212capabilitiesEv@@Base+0x150>
   35818:	aa1803e0 	mov	x0, x24
   3581c:	97ff8dc9 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35820:	aa1703e0 	mov	x0, x23
   35824:	97ff8dc7 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35828:	14000025 	b	358bc <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x2bc>
   3582c:	aa1503e0 	mov	x0, x21
   35830:	52800041 	mov	w1, #0x2                   	// #2
   35834:	97ff8bd7 	bl	18790 <_ZNK15EPScreenModeMap6isOnlyE12EPScreenMode@plt>
   35838:	36000540 	tbz	w0, #0, 358e0 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x2e0>
   3583c:	97fff4c9 	bl	32b60 <_ZNK12EPContentMap4dumpEv@@Base+0x4b0>
   35840:	91004001 	add	x1, x0, #0x10
   35844:	39400021 	ldrb	w1, [x1]
   35848:	72001c3f 	tst	w1, #0xff
   3584c:	54005281 	b.ne	3629c <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0xc9c>  // b.any
   35850:	9102a276 	add	x22, x19, #0xa8
   35854:	aa1603e0 	mov	x0, x22
   35858:	97ff8c92 	bl	18aa0 <_ZNK6QImage5widthEv@plt>
   3585c:	2a0003f5 	mov	w21, w0
   35860:	aa1603e0 	mov	x0, x22
   35864:	510006b5 	sub	w21, w21, #0x1
   35868:	97ff8b1a 	bl	184d0 <_ZNK6QImage6heightEv@plt>
   3586c:	d2800016 	mov	x22, #0x0                   	// #0
   35870:	51000400 	sub	w0, w0, #0x1
   35874:	b3407eb6 	bfxil	x22, x21, #0, #32
   35878:	b3607c16 	bfi	x22, x0, #32, #32
   3587c:	94001021 	bl	39900 <_ZN19EPFramebufferSwtconC1Ev@@Base+0xd70>
   35880:	aa1603e2 	mov	x2, x22
   35884:	528000e4 	mov	w4, #0x7                   	// #7
   35888:	aa1303e0 	mov	x0, x19
   3588c:	2a0403e3 	mov	w3, w4
   35890:	d2800001 	mov	x1, #0x0                   	// #0
   35894:	52800005 	mov	w5, #0x0                   	// #0
   35898:	97ff92d6 	bl	1a3f0 <_ZN19EPFramebufferSwtcon6updateE5QRecti9PixelModei@plt>
   3589c:	940018f9 	bl	3bc80 <_ZN19EPFramebufferSwtconC1Ev@@Base+0x30f0>
   358a0:	aa1303e0 	mov	x0, x19
   358a4:	97ff8e93 	bl	192f0 <_ZN18EPFramebufferAcep216delayTModeUpdateEv@plt>
   358a8:	f9408660 	ldr	x0, [x19, #264]
   358ac:	52802002 	mov	w2, #0x100                 	// #256
   358b0:	aa1403e1 	mov	x1, x20
   358b4:	7901e3e2 	strh	w2, [sp, #240]
   358b8:	97fffd6e 	bl	34e70 <_ZNK18EPFramebufferAcep212capabilitiesEv@@Base+0x150>
   358bc:	a94153f3 	ldp	x19, x20, [sp, #16]
   358c0:	a9425bf5 	ldp	x21, x22, [sp, #32]
   358c4:	a94363f7 	ldp	x23, x24, [sp, #48]
   358c8:	a9446bf9 	ldp	x25, x26, [sp, #64]
   358cc:	a94573fb 	ldp	x27, x28, [sp, #80]
   358d0:	6d4627e8 	ldp	d8, d9, [sp, #96]
   358d4:	a8d17bfd 	ldp	x29, x30, [sp], #272
   358d8:	d50323bf 	autiasp
   358dc:	d65f03c0 	ret
   358e0:	910263f9 	add	x25, sp, #0x98
   358e4:	aa1a03e1 	mov	x1, x26
   358e8:	aa1903e0 	mov	x0, x25
   358ec:	913782fa 	add	x26, x23, #0xde0
   358f0:	97ff9204 	bl	1a100 <_ZN7QRegionC1ERKS_@plt>
   358f4:	91008358 	add	x24, x26, #0x20
   358f8:	c8dfff00 	ldar	x0, [x24]
   358fc:	36002b20 	tbz	w0, #0, 35e60 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x860>
   35900:	913782f7 	add	x23, x23, #0xde0
   35904:	3940a2e0 	ldrb	w0, [x23, #40]
   35908:	bd401ae9 	ldr	s9, [x23, #24]
   3590c:	37002980 	tbnz	w0, #0, 35e3c <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x83c>
   35910:	528000a0 	mov	w0, #0x5                   	// #5
   35914:	b90087e0 	str	w0, [sp, #132]
   35918:	52800040 	mov	w0, #0x2                   	// #2
   3591c:	b90073e0 	str	w0, [sp, #112]
   35920:	aa1403e8 	mov	x8, x20
   35924:	aa1503e0 	mov	x0, x21
   35928:	52800001 	mov	w1, #0x0                   	// #0
   3592c:	97ff8d19 	bl	18d90 <_ZNK15EPScreenModeMap6regionE12EPScreenMode@plt>
   35930:	910283fa 	add	x26, sp, #0xa0
   35934:	aa1403e1 	mov	x1, x20
   35938:	aa1a03e8 	mov	x8, x26
   3593c:	aa1903e0 	mov	x0, x25
   35940:	97ff8ff0 	bl	19900 <_ZNK7QRegionanERKS_@plt>
   35944:	aa1403e0 	mov	x0, x20
   35948:	97ff8d7e 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   3594c:	aa1a03e1 	mov	x1, x26
   35950:	aa1903e0 	mov	x0, x25
   35954:	97ff9043 	bl	19a60 <_ZN7QRegionmIERKS_@plt>
   35958:	aa1403e8 	mov	x8, x20
   3595c:	aa1503e0 	mov	x0, x21
   35960:	52800041 	mov	w1, #0x2                   	// #2
   35964:	97ff8d0b 	bl	18d90 <_ZNK15EPScreenModeMap6regionE12EPScreenMode@plt>
   35968:	9102a3fc 	add	x28, sp, #0xa8
   3596c:	aa1403e1 	mov	x1, x20
   35970:	aa1c03e8 	mov	x8, x28
   35974:	aa1903e0 	mov	x0, x25
   35978:	97ff8fe2 	bl	19900 <_ZNK7QRegionanERKS_@plt>
   3597c:	aa1403e0 	mov	x0, x20
   35980:	97ff8d70 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35984:	aa1c03e1 	mov	x1, x28
   35988:	aa1903e0 	mov	x0, x25
   3598c:	97ff9035 	bl	19a60 <_ZN7QRegionmIERKS_@plt>
   35990:	aa1403e8 	mov	x8, x20
   35994:	aa1503e0 	mov	x0, x21
   35998:	52800021 	mov	w1, #0x1                   	// #1
   3599c:	97ff8cfd 	bl	18d90 <_ZNK15EPScreenModeMap6regionE12EPScreenMode@plt>
   359a0:	9102c3f7 	add	x23, sp, #0xb0
   359a4:	aa1403e1 	mov	x1, x20
   359a8:	aa1703e8 	mov	x8, x23
   359ac:	aa1903e0 	mov	x0, x25
   359b0:	97ff8fd4 	bl	19900 <_ZNK7QRegionanERKS_@plt>
   359b4:	aa1403e0 	mov	x0, x20
   359b8:	97ff8d62 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   359bc:	aa1703e1 	mov	x1, x23
   359c0:	aa1903e0 	mov	x0, x25
   359c4:	97ff9027 	bl	19a60 <_ZN7QRegionmIERKS_@plt>
   359c8:	1e282130 	fcmpe	s9, s8
   359cc:	54002609 	b.ls	35e8c <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x88c>  // b.plast
   359d0:	aa1503e0 	mov	x0, x21
   359d4:	aa1403e8 	mov	x8, x20
   359d8:	52800081 	mov	w1, #0x4                   	// #4
   359dc:	97ff8ced 	bl	18d90 <_ZNK15EPScreenModeMap6regionE12EPScreenMode@plt>
   359e0:	9102e3f8 	add	x24, sp, #0xb8
   359e4:	aa1403e1 	mov	x1, x20
   359e8:	aa1803e8 	mov	x8, x24
   359ec:	aa1903e0 	mov	x0, x25
   359f0:	97ff8fc4 	bl	19900 <_ZNK7QRegionanERKS_@plt>
   359f4:	aa1403e0 	mov	x0, x20
   359f8:	97ff8d52 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   359fc:	aa1803e1 	mov	x1, x24
   35a00:	aa1903e0 	mov	x0, x25
   35a04:	97ff9017 	bl	19a60 <_ZN7QRegionmIERKS_@plt>
   35a08:	910303f5 	add	x21, sp, #0xc0
   35a0c:	aa1903e1 	mov	x1, x25
   35a10:	aa1503e0 	mov	x0, x21
   35a14:	97ff91bb 	bl	1a100 <_ZN7QRegionC1ERKS_@plt>
   35a18:	aa1c03e0 	mov	x0, x28
   35a1c:	97ff90d5 	bl	19d70 <_ZNK7QRegion7isEmptyEv@plt>
   35a20:	37000080 	tbnz	w0, #0, 35a30 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x430>
   35a24:	aa1a03e0 	mov	x0, x26
   35a28:	97ff90d2 	bl	19d70 <_ZNK7QRegion7isEmptyEv@plt>
   35a2c:	370039a0 	tbnz	w0, #0, 36160 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0xb60>
   35a30:	90000141 	adrp	x1, 5d000 <_ZTS15QsgEpaperPlugin@@Base+0x800>
   35a34:	9113a021 	add	x1, x1, #0x4e8
   35a38:	aa1a03e0 	mov	x0, x26
   35a3c:	97fffe91 	bl	35480 <_ZN18EPFramebufferAcep215sendTModeUpdateEv@@Base+0x150>
   35a40:	90000141 	adrp	x1, 5d000 <_ZTS15QsgEpaperPlugin@@Base+0x800>
   35a44:	91144021 	add	x1, x1, #0x510
   35a48:	aa1c03e0 	mov	x0, x28
   35a4c:	97fffe8d 	bl	35480 <_ZN18EPFramebufferAcep215sendTModeUpdateEv@@Base+0x150>
   35a50:	90000141 	adrp	x1, 5d000 <_ZTS15QsgEpaperPlugin@@Base+0x800>
   35a54:	91148021 	add	x1, x1, #0x520
   35a58:	aa1703e0 	mov	x0, x23
   35a5c:	97fffe89 	bl	35480 <_ZN18EPFramebufferAcep215sendTModeUpdateEv@@Base+0x150>
   35a60:	90000141 	adrp	x1, 5d000 <_ZTS15QsgEpaperPlugin@@Base+0x800>
   35a64:	9114c021 	add	x1, x1, #0x530
   35a68:	aa1803e0 	mov	x0, x24
   35a6c:	97fffe85 	bl	35480 <_ZN18EPFramebufferAcep215sendTModeUpdateEv@@Base+0x150>
   35a70:	90000141 	adrp	x1, 5d000 <_ZTS15QsgEpaperPlugin@@Base+0x800>
   35a74:	91150021 	add	x1, x1, #0x540
   35a78:	aa1503e0 	mov	x0, x21
   35a7c:	97fffe81 	bl	35480 <_ZN18EPFramebufferAcep215sendTModeUpdateEv@@Base+0x150>
   35a80:	721f02c0 	ands	w0, w22, #0x2
   35a84:	121e02c1 	and	w1, w22, #0x4
   35a88:	528001c2 	mov	w2, #0xe                   	// #14
   35a8c:	52800040 	mov	w0, #0x2                   	// #2
   35a90:	528001a3 	mov	w3, #0xd                   	// #13
   35a94:	1a82007b 	csel	w27, w3, w2, eq	// eq = none
   35a98:	52800062 	mov	w2, #0x3                   	// #3
   35a9c:	1a820002 	csel	w2, w0, w2, eq	// eq = none
   35aa0:	7100003f 	cmp	w1, #0x0
   35aa4:	b9008be2 	str	w2, [sp, #136]
   35aa8:	52800142 	mov	w2, #0xa                   	// #10
   35aac:	1a801040 	csel	w0, w2, w0, ne	// ne = any
   35ab0:	528000a1 	mov	w1, #0x5                   	// #5
   35ab4:	b90083e0 	str	w0, [sp, #128]
   35ab8:	1a9f1420 	csinc	w0, w1, wzr, ne	// ne = any
   35abc:	b9007be0 	str	w0, [sp, #120]
   35ac0:	aa1a03e0 	mov	x0, x26
   35ac4:	36182516 	tbz	w22, #3, 35f64 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x964>
   35ac8:	97ff90aa 	bl	19d70 <_ZNK7QRegion7isEmptyEv@plt>
   35acc:	370002a0 	tbnz	w0, #0, 35b20 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x520>
   35ad0:	94000f8c 	bl	39900 <_ZN19EPFramebufferSwtconC1Ev@@Base+0xd70>
   35ad4:	aa1a03e0 	mov	x0, x26
   35ad8:	97ff8aa2 	bl	18560 <_ZNK7QRegion5beginEv@plt>
   35adc:	aa0003f6 	mov	x22, x0
   35ae0:	aa1a03e0 	mov	x0, x26
   35ae4:	97ff8c7b 	bl	18cd0 <_ZNK7QRegion3endEv@plt>
   35ae8:	aa0003fb 	mov	x27, x0
   35aec:	eb0002df 	cmp	x22, x0
   35af0:	54000160 	b.eq	35b1c <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x51c>  // b.none
   35af4:	d503201f 	nop
   35af8:	a9400ac1 	ldp	x1, x2, [x22]
   35afc:	aa1303e0 	mov	x0, x19
   35b00:	b9407be3 	ldr	w3, [sp, #120]
   35b04:	b94083e5 	ldr	w5, [sp, #128]
   35b08:	b9408be4 	ldr	w4, [sp, #136]
   35b0c:	97ff9239 	bl	1a3f0 <_ZN19EPFramebufferSwtcon6updateE5QRecti9PixelModei@plt>
   35b10:	910042d6 	add	x22, x22, #0x10
   35b14:	eb16037f 	cmp	x27, x22
   35b18:	54ffff01 	b.ne	35af8 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x4f8>  // b.any
   35b1c:	94001859 	bl	3bc80 <_ZN19EPFramebufferSwtconC1Ev@@Base+0x30f0>
   35b20:	aa1c03e0 	mov	x0, x28
   35b24:	97ff9093 	bl	19d70 <_ZNK7QRegion7isEmptyEv@plt>
   35b28:	37000280 	tbnz	w0, #0, 35b78 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x578>
   35b2c:	94000f75 	bl	39900 <_ZN19EPFramebufferSwtconC1Ev@@Base+0xd70>
   35b30:	aa1c03e0 	mov	x0, x28
   35b34:	97ff8a8b 	bl	18560 <_ZNK7QRegion5beginEv@plt>
   35b38:	aa0003f6 	mov	x22, x0
   35b3c:	aa1c03e0 	mov	x0, x28
   35b40:	97ff8c64 	bl	18cd0 <_ZNK7QRegion3endEv@plt>
   35b44:	aa0003fb 	mov	x27, x0
   35b48:	eb0002df 	cmp	x22, x0
   35b4c:	54000140 	b.eq	35b74 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x574>  // b.none
   35b50:	a9400ac1 	ldp	x1, x2, [x22]
   35b54:	528000e4 	mov	w4, #0x7                   	// #7
   35b58:	aa1303e0 	mov	x0, x19
   35b5c:	2a0403e3 	mov	w3, w4
   35b60:	52800005 	mov	w5, #0x0                   	// #0
   35b64:	97ff9223 	bl	1a3f0 <_ZN19EPFramebufferSwtcon6updateE5QRecti9PixelModei@plt>
   35b68:	910042d6 	add	x22, x22, #0x10
   35b6c:	eb16037f 	cmp	x27, x22
   35b70:	54ffff01 	b.ne	35b50 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x550>  // b.any
   35b74:	94001843 	bl	3bc80 <_ZN19EPFramebufferSwtconC1Ev@@Base+0x30f0>
   35b78:	aa1703e0 	mov	x0, x23
   35b7c:	97ff907d 	bl	19d70 <_ZNK7QRegion7isEmptyEv@plt>
   35b80:	37000280 	tbnz	w0, #0, 35bd0 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x5d0>
   35b84:	94000f5f 	bl	39900 <_ZN19EPFramebufferSwtconC1Ev@@Base+0xd70>
   35b88:	aa1703e0 	mov	x0, x23
   35b8c:	97ff8a75 	bl	18560 <_ZNK7QRegion5beginEv@plt>
   35b90:	aa0003f6 	mov	x22, x0
   35b94:	aa1703e0 	mov	x0, x23
   35b98:	97ff8c4e 	bl	18cd0 <_ZNK7QRegion3endEv@plt>
   35b9c:	aa0003fb 	mov	x27, x0
   35ba0:	eb0002df 	cmp	x22, x0
   35ba4:	54000140 	b.eq	35bcc <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x5cc>  // b.none
   35ba8:	a9400ac1 	ldp	x1, x2, [x22]
   35bac:	aa1303e0 	mov	x0, x19
   35bb0:	52800105 	mov	w5, #0x8                   	// #8
   35bb4:	528000e4 	mov	w4, #0x7                   	// #7
   35bb8:	528000a3 	mov	w3, #0x5                   	// #5
   35bbc:	97ff920d 	bl	1a3f0 <_ZN19EPFramebufferSwtcon6updateE5QRecti9PixelModei@plt>
   35bc0:	910042d6 	add	x22, x22, #0x10
   35bc4:	eb16037f 	cmp	x27, x22
   35bc8:	54ffff01 	b.ne	35ba8 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x5a8>  // b.any
   35bcc:	9400182d 	bl	3bc80 <_ZN19EPFramebufferSwtconC1Ev@@Base+0x30f0>
   35bd0:	aa1803e0 	mov	x0, x24
   35bd4:	97ff939b 	bl	1aa40 <_ZN12epimageutils14pixelsInRegionERK7QRegion@plt>
   35bd8:	aa0003f6 	mov	x22, x0
   35bdc:	aa1503e0 	mov	x0, x21
   35be0:	97ff9398 	bl	1aa40 <_ZN12epimageutils14pixelsInRegionERK7QRegion@plt>
   35be4:	eb0002df 	cmp	x22, x0
   35be8:	54001629 	b.ls	35eac <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x8ac>  // b.plast
   35bec:	aa1503e0 	mov	x0, x21
   35bf0:	97ff9060 	bl	19d70 <_ZNK7QRegion7isEmptyEv@plt>
   35bf4:	370000c0 	tbnz	w0, #0, 35c0c <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x60c>
   35bf8:	97fff3da 	bl	32b60 <_ZNK12EPContentMap4dumpEv@@Base+0x4b0>
   35bfc:	91004001 	add	x1, x0, #0x10
   35c00:	39400021 	ldrb	w1, [x1]
   35c04:	72001c3f 	tst	w1, #0xff
   35c08:	54003a01 	b.ne	36348 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0xd48>  // b.any
   35c0c:	aa1403e8 	mov	x8, x20
   35c10:	aa1503e1 	mov	x1, x21
   35c14:	aa1803e0 	mov	x0, x24
   35c18:	97ff920e 	bl	1a450 <_ZNK7QRegionplERKS_@plt>
   35c1c:	aa1403e0 	mov	x0, x20
   35c20:	97ff9054 	bl	19d70 <_ZNK7QRegion7isEmptyEv@plt>
   35c24:	370002a0 	tbnz	w0, #0, 35c78 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x678>
   35c28:	94000f36 	bl	39900 <_ZN19EPFramebufferSwtconC1Ev@@Base+0xd70>
   35c2c:	aa1403e0 	mov	x0, x20
   35c30:	97ff8a4c 	bl	18560 <_ZNK7QRegion5beginEv@plt>
   35c34:	aa0003f6 	mov	x22, x0
   35c38:	aa1403e0 	mov	x0, x20
   35c3c:	97ff8c25 	bl	18cd0 <_ZNK7QRegion3endEv@plt>
   35c40:	aa0003fb 	mov	x27, x0
   35c44:	eb0002df 	cmp	x22, x0
   35c48:	54000160 	b.eq	35c74 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x674>  // b.none
   35c4c:	d503201f 	nop
   35c50:	a9400ac1 	ldp	x1, x2, [x22]
   35c54:	aa1303e0 	mov	x0, x19
   35c58:	b94073e3 	ldr	w3, [sp, #112]
   35c5c:	52800005 	mov	w5, #0x0                   	// #0
   35c60:	528001e4 	mov	w4, #0xf                   	// #15
   35c64:	97ff91e3 	bl	1a3f0 <_ZN19EPFramebufferSwtcon6updateE5QRecti9PixelModei@plt>
   35c68:	910042d6 	add	x22, x22, #0x10
   35c6c:	eb16037f 	cmp	x27, x22
   35c70:	54ffff01 	b.ne	35c50 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x650>  // b.any
   35c74:	94001803 	bl	3bc80 <_ZN19EPFramebufferSwtconC1Ev@@Base+0x30f0>
   35c78:	aa1403e0 	mov	x0, x20
   35c7c:	97ff8cb1 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35c80:	aa1803e0 	mov	x0, x24
   35c84:	97ff903b 	bl	19d70 <_ZNK7QRegion7isEmptyEv@plt>
   35c88:	36000080 	tbz	w0, #0, 35c98 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x698>
   35c8c:	aa1503e0 	mov	x0, x21
   35c90:	97ff9038 	bl	19d70 <_ZNK7QRegion7isEmptyEv@plt>
   35c94:	37000060 	tbnz	w0, #0, 35ca0 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x6a0>
   35c98:	aa1303e0 	mov	x0, x19
   35c9c:	97ff9041 	bl	19da0 <_ZN18EPFramebufferAcep219scheduleTModeUpdateEv@plt>
   35ca0:	f9408673 	ldr	x19, [x19, #264]
   35ca4:	aa1a03e0 	mov	x0, x26
   35ca8:	97ff9032 	bl	19d70 <_ZNK7QRegion7isEmptyEv@plt>
   35cac:	52000002 	eor	w2, w0, #0x1
   35cb0:	aa1403e1 	mov	x1, x20
   35cb4:	aa1303e0 	mov	x0, x19
   35cb8:	3903c3e2 	strb	w2, [sp, #240]
   35cbc:	3903c7ff 	strb	wzr, [sp, #241]
   35cc0:	97fffc6c 	bl	34e70 <_ZNK18EPFramebufferAcep212capabilitiesEv@@Base+0x150>
   35cc4:	aa1503e0 	mov	x0, x21
   35cc8:	97ff8c9e 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35ccc:	aa1803e0 	mov	x0, x24
   35cd0:	97ff8c9c 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35cd4:	aa1703e0 	mov	x0, x23
   35cd8:	97ff8c9a 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35cdc:	aa1c03e0 	mov	x0, x28
   35ce0:	97ff8c98 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35ce4:	aa1a03e0 	mov	x0, x26
   35ce8:	97ff8c96 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35cec:	aa1903e0 	mov	x0, x25
   35cf0:	97ff8c94 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35cf4:	17fffef2 	b	358bc <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x2bc>
   35cf8:	97ff901a 	bl	19d60 <__cxa_guard_acquire@plt>
   35cfc:	34ffcb20 	cbz	w0, 35660 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x60>
   35d00:	aa1403e1 	mov	x1, x20
   35d04:	90000140 	adrp	x0, 5d000 <_ZTS15QsgEpaperPlugin@@Base+0x800>
   35d08:	910d8000 	add	x0, x0, #0x360
   35d0c:	3903c3ff 	strb	wzr, [sp, #240]
   35d10:	97ff8d64 	bl	192a0 <_Z28qEnvironmentVariableIntValuePKcPb@plt>
   35d14:	1e270000 	fmov	s0, w0
   35d18:	3943c3e1 	ldrb	w1, [sp, #240]
   35d1c:	36001c21 	tbz	w1, #0, 360a0 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0xaa0>
   35d20:	5e21d800 	scvtf	s0, s0
   35d24:	913782e1 	add	x1, x23, #0xde0
   35d28:	91004020 	add	x0, x1, #0x10
   35d2c:	bd001820 	str	s0, [x1, #24]
   35d30:	97ff90d4 	bl	1a080 <__cxa_guard_release@plt>
   35d34:	17fffe4b 	b	35660 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x60>
   35d38:	97fff38a 	bl	32b60 <_ZNK12EPContentMap4dumpEv@@Base+0x4b0>
   35d3c:	91004001 	add	x1, x0, #0x10
   35d40:	39400021 	ldrb	w1, [x1]
   35d44:	72001c3f 	tst	w1, #0xff
   35d48:	54001b81 	b.ne	360b8 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0xab8>  // b.any
   35d4c:	94000eed 	bl	39900 <_ZN19EPFramebufferSwtconC1Ev@@Base+0xd70>
   35d50:	a94c8be1 	ldp	x1, x2, [sp, #200]
   35d54:	aa1303e0 	mov	x0, x19
   35d58:	52800005 	mov	w5, #0x0                   	// #0
   35d5c:	52800224 	mov	w4, #0x11                  	// #17
   35d60:	52800043 	mov	w3, #0x2                   	// #2
   35d64:	97ff91a3 	bl	1a3f0 <_ZN19EPFramebufferSwtcon6updateE5QRecti9PixelModei@plt>
   35d68:	940017c6 	bl	3bc80 <_ZN19EPFramebufferSwtconC1Ev@@Base+0x30f0>
   35d6c:	94000ebd 	bl	39860 <_ZN19EPFramebufferSwtconC1Ev@@Base+0xcd0>
   35d70:	94000ee4 	bl	39900 <_ZN19EPFramebufferSwtconC1Ev@@Base+0xd70>
   35d74:	aa1703e0 	mov	x0, x23
   35d78:	97ff89fa 	bl	18560 <_ZNK7QRegion5beginEv@plt>
   35d7c:	aa0003f5 	mov	x21, x0
   35d80:	aa1703e0 	mov	x0, x23
   35d84:	97ff8bd3 	bl	18cd0 <_ZNK7QRegion3endEv@plt>
   35d88:	aa0003f6 	mov	x22, x0
   35d8c:	eb0002bf 	cmp	x21, x0
   35d90:	54000160 	b.eq	35dbc <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x7bc>  // b.none
   35d94:	d503201f 	nop
   35d98:	a9400aa1 	ldp	x1, x2, [x21]
   35d9c:	aa1303e0 	mov	x0, x19
   35da0:	52800025 	mov	w5, #0x1                   	// #1
   35da4:	528000e4 	mov	w4, #0x7                   	// #7
   35da8:	528000c3 	mov	w3, #0x6                   	// #6
   35dac:	97ff9191 	bl	1a3f0 <_ZN19EPFramebufferSwtcon6updateE5QRecti9PixelModei@plt>
   35db0:	910042b5 	add	x21, x21, #0x10
   35db4:	eb1502df 	cmp	x22, x21
   35db8:	54ffff01 	b.ne	35d98 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x798>  // b.any
   35dbc:	910363fb 	add	x27, sp, #0xd8
   35dc0:	910323e1 	add	x1, sp, #0xc8
   35dc4:	aa1b03e0 	mov	x0, x27
   35dc8:	52800002 	mov	w2, #0x0                   	// #0
   35dcc:	97ff8ac9 	bl	188f0 <_ZN7QRegionC1ERK5QRectNS_10RegionTypeE@plt>
   35dd0:	aa1403e8 	mov	x8, x20
   35dd4:	aa1703e1 	mov	x1, x23
   35dd8:	aa1b03e0 	mov	x0, x27
   35ddc:	97ff9271 	bl	1a7a0 <_ZNK7QRegionmiERKS_@plt>
   35de0:	aa1403e0 	mov	x0, x20
   35de4:	97ff89df 	bl	18560 <_ZNK7QRegion5beginEv@plt>
   35de8:	aa0003f5 	mov	x21, x0
   35dec:	aa1403e0 	mov	x0, x20
   35df0:	97ff8bb8 	bl	18cd0 <_ZNK7QRegion3endEv@plt>
   35df4:	aa0003f6 	mov	x22, x0
   35df8:	eb0002bf 	cmp	x21, x0
   35dfc:	54000140 	b.eq	35e24 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x824>  // b.none
   35e00:	a9400aa1 	ldp	x1, x2, [x21]
   35e04:	aa1303e0 	mov	x0, x19
   35e08:	52800025 	mov	w5, #0x1                   	// #1
   35e0c:	528001e4 	mov	w4, #0xf                   	// #15
   35e10:	528000c3 	mov	w3, #0x6                   	// #6
   35e14:	97ff9177 	bl	1a3f0 <_ZN19EPFramebufferSwtcon6updateE5QRecti9PixelModei@plt>
   35e18:	910042b5 	add	x21, x21, #0x10
   35e1c:	eb1502df 	cmp	x22, x21
   35e20:	54ffff01 	b.ne	35e00 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x800>  // b.any
   35e24:	aa1403e0 	mov	x0, x20
   35e28:	97ff8c46 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35e2c:	aa1b03e0 	mov	x0, x27
   35e30:	97ff8c44 	bl	18f40 <_ZN7QRegionD1Ev@plt>
   35e34:	94001793 	bl	3bc80 <_ZN19EPFramebufferSwtconC1Ev@@Base+0x30f0>
   35e38:	17fffe72 	b	35800 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x200>
   35e3c:	1e282130 	fcmpe	s9, s8
   35e40:	52800042 	mov	w2, #0x2                   	// #2
   35e44:	12800021 	mov	w1, #0xfffffffe            	// #-2
   35e48:	528000a0 	mov	w0, #0x5                   	// #5
   35e4c:	1a819041 	csel	w1, w2, w1, ls	// ls = plast
   35e50:	5a9f9000 	csinv	w0, w0, wzr, ls	// ls = plast
   35e54:	b90073e1 	str	w1, [sp, #112]
   35e58:	b90087e0 	str	w0, [sp, #132]
   35e5c:	17fffeb1 	b	35920 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x320>
   35e60:	aa1803e0 	mov	x0, x24
   35e64:	97ff8fbf 	bl	19d60 <__cxa_guard_acquire@plt>
   35e68:	34ffd4c0 	cbz	w0, 35900 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x300>
   35e6c:	90000140 	adrp	x0, 5d000 <_ZTS15QsgEpaperPlugin@@Base+0x800>
   35e70:	91136000 	add	x0, x0, #0x4d8
   35e74:	97ff8dbb 	bl	19560 <_Z25qEnvironmentVariableIsSetPKc@plt>
   35e78:	52000001 	eor	w1, w0, #0x1
   35e7c:	aa1803e0 	mov	x0, x24
   35e80:	3900a341 	strb	w1, [x26, #40]
   35e84:	97ff907f 	bl	1a080 <__cxa_guard_release@plt>
   35e88:	17fffe9e 	b	35900 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x300>
   35e8c:	9102e3f8 	add	x24, sp, #0xb8
   35e90:	aa1903e1 	mov	x1, x25
   35e94:	aa1803e0 	mov	x0, x24
   35e98:	97ff909a 	bl	1a100 <_ZN7QRegionC1ERKS_@plt>
   35e9c:	910303f5 	add	x21, sp, #0xc0
   35ea0:	aa1503e0 	mov	x0, x21
   35ea4:	97ff8d87 	bl	194c0 <_ZN7QRegionC1Ev@plt>
   35ea8:	17fffedc 	b	35a18 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x418>
   35eac:	aa1803e0 	mov	x0, x24
   35eb0:	97ff8fb0 	bl	19d70 <_ZNK7QRegion7isEmptyEv@plt>
   35eb4:	370002a0 	tbnz	w0, #0, 35f08 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x908>
   35eb8:	94000e92 	bl	39900 <_ZN19EPFramebufferSwtconC1Ev@@Base+0xd70>
   35ebc:	aa1803e0 	mov	x0, x24
   35ec0:	97ff89a8 	bl	18560 <_ZNK7QRegion5beginEv@plt>
   35ec4:	aa0003f6 	mov	x22, x0
   35ec8:	aa1803e0 	mov	x0, x24
   35ecc:	97ff8b81 	bl	18cd0 <_ZNK7QRegion3endEv@plt>
   35ed0:	aa0003fb 	mov	x27, x0
   35ed4:	eb0002df 	cmp	x22, x0
   35ed8:	54000160 	b.eq	35f04 <_ZN18EPFramebufferAcep216swapBuffers_implERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsIN13EPFramebuffer10UpdateFlagEE@@Base+0x904>  // b.none
   35edc:	d503201f 	nop
   35ee0:	a9400ac1 	ldp	x1, x2, [x22]
   35ee4:	aa1303e0 	mov	x0, x19
   35ee8:	b94073e3 	ldr	w3, [sp, #112]
   35eec:	52800005 	mov	w5, #0x0                   	// #0
   35ef0:	528001e4 	mov	w4, #0xf                   	// #15
   35ef4:	97ff913f 	bl	1a3f0 <_ZN19EPFramebufferSwtcon6updateE5QRecti9PixelModei@plt>
   35ef8:	910042d6 	add	x22, x22, #0x10
   35efc:	eb16037f 	cmp	x27, x22
