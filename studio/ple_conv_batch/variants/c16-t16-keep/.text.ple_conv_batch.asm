// ple_conv_batch c16-t16-keep: every input row is loaded once and stays in registers (dilation 3); a shorter rest takes one token at a time.
// residual[t][c] += gated[t][c] + silu(w[c][3] * x[t][c] + w[c][0] * x[t-3d][c] + w[c][1] * x[t-2d][c] + w[c][2] * x[t-d][c]); x is normed, before it history.
// SIMD8, 16 channels and 16 tokens a thread: grid (channels / 256, tokens / 16 rounded up), group 128. channels: a multiple of 256.
// Other tap counts take the slower path LAny.
L0:
(W)     mov (8|M0) r127.0<1>:ud 0x0:ud
(W)     and (1|M0) r127.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r127 null:0 0x0 0x021842FD {A@1,$0} // the arguments past the first 32 bytes
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     sync.nop null {A@1}
(W)     sync.nop null {$0.dst}
(W)     and (1|M0) r3.5<1>:ud r0.2<0;1,0>:ud 0xFF:ud
(W)     mul (1|M0) r3.3<1>:ud r0.1<0;1,0>:ud 16:uw {I@1}
(W)     add (1|M0) r3.3<1>:ud r3.3<0;1,0>:ud r3.5<0;1,0>:ud {I@1}
(W)     shl (1|M0) r3.3<1>:ud r3.3<0;1,0>:ud 4:w {I@1}
(W)     shl (1|M0) r3.4<1>:ud r3.3<0;1,0>:ud 2:w {I@1}
(W)     shl (1|M0) r3.2<1>:ud r2.2<0;1,0>:ud 2:w {I@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.3<0;1,0>:ud r2.2<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     mul (1|M0) r3.0<1>:ud r0.6<0;1,0>:ud 16:uw {I@2}
(W)     add (1|M0) r3.1<1>:ud r3.0<0;1,0>:ud 16:uw {I@1}
(W)     sel (1|M0) (lt)f0.0 r3.1<1>:ud r3.1<0;1,0>:ud r2.5<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.0<0;1,0>:ud r3.1<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.3<0;1,0>:ud 0x0:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     mul (1|M0) acc0.0<1>:ud r3.0<0;1,0>:ud r3.4<0;1,0>:uw {I@3}
(W)     mach (1|M0) r12.0<1>:ud r3.0<0;1,0>:ud r3.2<0;1,0>:ud {AccWrEn,I@4}
(W)     mov (1|M0) r11.0<1>:ud acc0.0<0;1,0>:ud
(W)     mov (1|M0) r4.0<1>:ud r11.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r4.1<1>:ud r12.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r4.3<1>:d r2.3<0;1,0>:d -1:w {I@1}
(W)     mul (1|M0) r4.2<1>:ud r4.3<0;1,0>:ud r2.8<0;1,0>:uw {I@1}
(W)     mov (1|M0) r13.0<1>:f 0xBF317200:f
(W)     mov (1|M0) r13.1<1>:f 0xB5BFBE8E:f {F@1}
(W)     mov (8|M0) r5.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r12.0<1>:ud r5.0<1;1,0>:uw {I@1}
(W)     mov (8|M0) r5.0<1>:ud r12.0<1;1,0>:ud {I@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r2.3<0;1,0>:ud 0x4:ud {I@7}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LAny
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.4<0;1,0>:ud 0x0:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LAny
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r2.4<0;1,0>:ud 0x3:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LPart
(W)     add (1|M0) r11.0<1>:d r3.1<0;1,0>:d -r3.0<0;1,0>:d {I@7}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r11.0<0;1,0>:ud 0x10:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LPart
(W)     shl (8|M0) r12.0<1>:ud r5.0<1;1,0>:ud 4:w {I@6}
(W)     shl (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud 0:w {I@1}
(W)     shl (1|M0) r11.0<1>:ud r3.3<0;1,0>:ud 4:w {I@4}
(W)     add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud r11.0<0;1,0>:ud {I@1}
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x0:ud {I@1}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@5}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r84.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r84.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r85.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r85.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r24 r84 null:0 0x0 0x04403580 {A@1,$1} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x80:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r86.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r86.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r87.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r87.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r28 r86 null:0 0x0 0x04403580 {A@1,$2} // load.ugm.d32x4.a64
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud r3.0<0;1,0>:ud
(W)     mov (8|M0) r14.0<1>:ud r1.0<0;1,0>:ud
(W)     mov (8|M0) r15.0<1>:ud r1.1<0;1,0>:ud {I@7}
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r8.0<1;1,0>:ud r4.2<0;1,0>:ud {I@3}
(W)     add (8|M0) r9.0<1>:d r8.0<1;1,0>:d -r4.2<0;1,0>:d {I@4}
(W&f1.0) sel (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud r9.0<1;1,0>:ud {I@1}
(W&f1.0) mov (8|M0) r14.0<1>:ud r1.6<0;1,0>:ud {I@3}
(W&f1.0) mov (8|M0) r15.0<1>:ud r1.7<0;1,0>:ud {I@4}
(W)     mul (8|M0) acc0.0<1>:ud r8.0<1;1,0>:ud r3.4<0;1,0>:uw {I@3}
(W)     mach (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud r3.2<0;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r8.0<1>:ud acc0.0<1;1,0>:ud {I@5}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r3.4<0;1,0>:ud {AccWrEn,I@5}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@6}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r8.0<1;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@4}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r9.0<1;1,0>:ud {I@3}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r96.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r96.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r97.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r97.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     mov (2|M0) r90.0<1>:ud r96.0<1;1,0>:ud {I@3}
(W)     send.ugm (1|M0) r32 r90 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r91.0<1>:ud r96.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r34 r91 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r92.0<1>:ud r96.4<1;1,0>:ud {I@5}
(W)     send.ugm (1|M0) r36 r92 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r93.0<1>:ud r96.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r38 r93 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r94.0<1>:ud r97.0<1;1,0>:ud {I@5}
(W)     send.ugm (1|M0) r40 r94 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r95.0<1>:ud r97.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r42 r95 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r90.0<1>:ud r97.4<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r44 r90 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r91.0<1>:ud r97.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r46 r91 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud r3.0<0;1,0>:ud
(W)     add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 8:w {I@1}
(W)     mov (8|M0) r14.0<1>:ud r1.0<0;1,0>:ud
(W)     mov (8|M0) r15.0<1>:ud r1.1<0;1,0>:ud
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r8.0<1;1,0>:ud r4.2<0;1,0>:ud {I@3}
(W)     add (8|M0) r9.0<1>:d r8.0<1;1,0>:d -r4.2<0;1,0>:d {I@4}
(W&f1.0) sel (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud r9.0<1;1,0>:ud {I@1}
(W&f1.0) mov (8|M0) r14.0<1>:ud r1.6<0;1,0>:ud {I@3}
(W&f1.0) mov (8|M0) r15.0<1>:ud r1.7<0;1,0>:ud {I@4}
(W)     mul (8|M0) acc0.0<1>:ud r8.0<1;1,0>:ud r3.4<0;1,0>:uw {I@3}
(W)     mach (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud r3.2<0;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r8.0<1>:ud acc0.0<1;1,0>:ud {I@5}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r3.4<0;1,0>:ud {AccWrEn,I@5}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@6}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r8.0<1;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@4}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r9.0<1;1,0>:ud {I@3}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r96.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r96.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r92.0<1>:ud r96.0<1;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r48 r92 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud r3.0<0;1,0>:ud {I@7}
(W)     mov (8|M0) r14.0<1>:ud r1.0<0;1,0>:ud {I@7}
(W)     mov (8|M0) r15.0<1>:ud r1.1<0;1,0>:ud {I@6}
(W)     mul (8|M0) acc0.0<1>:ud r8.0<1;1,0>:ud r3.4<0;1,0>:uw {I@3}
(W)     mach (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud r3.2<0;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r8.0<1>:ud acc0.0<1;1,0>:ud {I@5}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r3.4<0;1,0>:ud {AccWrEn,I@5}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@6}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r8.0<1;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@4}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r9.0<1;1,0>:ud {I@3}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r96.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r96.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r97.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r97.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud r3.0<0;1,0>:ud
(W)     mov (8|M0) r14.0<1>:ud r1.2<0;1,0>:ud {I@7}
(W)     mov (8|M0) r15.0<1>:ud r1.3<0;1,0>:ud {I@7}
(W)     mul (8|M0) acc0.0<1>:ud r8.0<1;1,0>:ud r3.4<0;1,0>:uw {I@3}
(W)     mach (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud r3.2<0;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r8.0<1>:ud acc0.0<1;1,0>:ud {I@5}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r3.4<0;1,0>:ud {AccWrEn,I@5}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@6}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r8.0<1;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@4}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r9.0<1;1,0>:ud {I@3}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r100.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r100.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r101.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r101.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud r3.0<0;1,0>:ud
(W)     mov (8|M0) r14.0<1>:ud r2.0<0;1,0>:ud {I@7}
(W)     mov (8|M0) r15.0<1>:ud r2.1<0;1,0>:ud {I@7}
(W)     mul (8|M0) acc0.0<1>:ud r8.0<1;1,0>:ud r3.4<0;1,0>:uw {I@3}
(W)     mach (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud r3.2<0;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r8.0<1>:ud acc0.0<1;1,0>:ud {I@5}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r3.4<0;1,0>:ud {AccWrEn,I@5}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@6}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r8.0<1;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@4}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r9.0<1;1,0>:ud {I@3}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r104.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r104.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r105.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r105.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud r3.0<0;1,0>:ud
(W)     add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 8:w {I@1}
(W)     mov (8|M0) r14.0<1>:ud r1.0<0;1,0>:ud {I@7}
(W)     mov (8|M0) r15.0<1>:ud r1.1<0;1,0>:ud {I@7}
(W)     mul (8|M0) acc0.0<1>:ud r8.0<1;1,0>:ud r3.4<0;1,0>:uw {I@3}
(W)     mach (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud r3.2<0;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r8.0<1>:ud acc0.0<1;1,0>:ud {I@5}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r3.4<0;1,0>:ud {AccWrEn,I@5}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@6}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r8.0<1;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@4}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r9.0<1;1,0>:ud {I@3}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r98.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r98.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r99.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r99.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud r3.0<0;1,0>:ud
(W)     add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 8:w {I@1}
(W)     mov (8|M0) r14.0<1>:ud r1.2<0;1,0>:ud {I@7}
(W)     mov (8|M0) r15.0<1>:ud r1.3<0;1,0>:ud {I@7}
(W)     mul (8|M0) acc0.0<1>:ud r8.0<1;1,0>:ud r3.4<0;1,0>:uw {I@3}
(W)     mach (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud r3.2<0;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r8.0<1>:ud acc0.0<1;1,0>:ud {I@5}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r3.4<0;1,0>:ud {AccWrEn,I@5}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@6}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r8.0<1;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@4}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r9.0<1;1,0>:ud {I@3}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r102.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r102.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r103.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r103.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud r3.0<0;1,0>:ud
(W)     add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 8:w {I@1}
(W)     mov (8|M0) r14.0<1>:ud r2.0<0;1,0>:ud {I@7}
(W)     mov (8|M0) r15.0<1>:ud r2.1<0;1,0>:ud {I@7}
(W)     mul (8|M0) acc0.0<1>:ud r8.0<1;1,0>:ud r3.4<0;1,0>:uw {I@3}
(W)     mach (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud r3.2<0;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r8.0<1>:ud acc0.0<1;1,0>:ud {I@5}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r3.4<0;1,0>:ud {AccWrEn,I@5}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@6}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r8.0<1;1,0>:ud {AccWrEn,I@4}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@4}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r9.0<1;1,0>:ud {I@3}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r106.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r106.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r107.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r107.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     mov (2|M0) r93.0<1>:ud r96.0<1;1,0>:ud {$6.src}
(W)     send.ugm (1|M0) r50 r93 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r94.0<1>:ud r96.2<1;1,0>:ud {$7.src}
(W)     send.ugm (1|M0) r52 r94 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r95.0<1>:ud r96.4<1;1,0>:ud {$8.src}
(W)     send.ugm (1|M0) r54 r95 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r90.0<1>:ud r96.6<1;1,0>:ud {$9.src}
(W)     send.ugm (1|M0) r56 r90 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r91.0<1>:ud r97.0<1;1,0>:ud {$10.src}
(W)     send.ugm (1|M0) r58 r91 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r92.0<1>:ud r97.2<1;1,0>:ud {$11.src}
(W)     sync.nop null {$1.dst}
(W)     send.ugm (1|M0) r60 r92 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r93.0<1>:ud r97.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r62 r93 null:0 0x0 0x0220D580 {A@1,$2} // load.ugm.d32x16t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r94.0<1>:ud r97.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r64 r94 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r95.0<1>:ud r98.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) r66 r95 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r90.0<1>:ud r98.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) r68 r90 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r91.0<1>:ud r98.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) r70 r91 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r92.0<1>:ud r98.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) r72 r92 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r93.0<1>:ud r99.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r74 r93 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r94.0<1>:ud r99.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) r76 r94 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r95.0<1>:ud r99.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) r78 r95 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r90.0<1>:ud r99.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) r80 r90 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r91.0<1>:ud r100.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r108 r91 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r92.0<1>:ud r104.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) r110 r92 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r93.0<1>:ud r100.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r112 r93 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r94.0<1>:ud r104.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) r114 r94 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r95.0<1>:ud r100.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r116 r95 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r90.0<1>:ud r104.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$1.dst}
(W)     send.ugm (1|M0) r118 r90 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r91.0<1>:ud r100.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r120 r91 null:0 0x0 0x0220D580 {A@1,$2} // load.ugm.d32x16t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r92.0<1>:ud r104.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r122 r92 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r50.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r51.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r32.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r33.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r38.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r39.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r44.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r45.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {$4.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$4}
(W)     sync.nop null {$5.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$5}
(W)     sync.nop null {$6.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$6}
(W)     sync.nop null {$7.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$7}
(W)     sync.nop null {$4.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$5.dst}
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$7.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {$8.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$8}
(W)     sync.nop null {$9.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$9}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$8.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     sync.nop null {$12.dst}
(W)     add (8|M0) r108.0<1>:f r108.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r109.0<1>:f r109.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     sync.nop null {$13.dst}
(W)     add (8|M0) r110.0<1>:f r110.0<1;1,0>:f r108.0<1;1,0>:f {F@2}
(W)     add (8|M0) r111.0<1>:f r111.0<1;1,0>:f r109.0<1;1,0>:f {F@2}
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r93.0<1>:ud r104.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) null r93 r110:2 0x0 0x0200D584 {A@1,$10} // store.ugm.d32x16t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r94.0<1>:ud r101.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) r108 r94 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r95.0<1>:ud r105.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$10.src}
(W)     send.ugm (1|M0) r110 r95 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r52.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r53.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r34.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r35.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r40.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r41.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r46.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r47.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$13}
(W)     sync.nop null {$14.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$14}
(W)     sync.nop null {$15.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$15}
(W)     sync.nop null {$0.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$0}
(W)     sync.nop null {$13.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$14.dst}
(W)     sync.nop null {$15.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$0.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {$1.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$1}
(W)     sync.nop null {$2.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$1.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$2.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r112.0<1>:f r112.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r113.0<1>:f r113.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r114.0<1>:f r114.0<1;1,0>:f r112.0<1;1,0>:f {F@2}
(W)     add (8|M0) r115.0<1>:f r115.0<1;1,0>:f r113.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r90.0<1>:ud r104.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) null r90 r114:2 0x0 0x0200D584 {A@1,$3} // store.ugm.d32x16t.a64
(W)     mov (2|M0) r91.0<1>:ud r101.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r112 r91 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r92.0<1>:ud r105.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$3.src}
(W)     send.ugm (1|M0) r114 r92 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r54.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r55.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r36.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r37.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r42.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r43.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r48.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r49.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$9}
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$7.dst}
(W)     sync.nop null {$8.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$9.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$10}
(W)     sync.nop null {$11.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$11}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$10.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$11.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r116.0<1>:f r116.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r117.0<1>:f r117.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r118.0<1>:f r118.0<1;1,0>:f r116.0<1;1,0>:f {F@2}
(W)     add (8|M0) r119.0<1>:f r119.0<1;1,0>:f r117.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r93.0<1>:ud r104.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) null r93 r118:2 0x0 0x0200D584 {A@1,$12} // store.ugm.d32x16t.a64
(W)     mov (2|M0) r94.0<1>:ud r101.4<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r116 r94 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r95.0<1>:ud r105.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$12.src}
(W)     send.ugm (1|M0) r118 r95 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r56.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r57.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r38.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r39.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r44.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r45.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r50.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r51.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$15}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$2}
(W)     sync.nop null {$15.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$0.dst}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$2.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$3}
(W)     sync.nop null {$4.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$4}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$3.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$4.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r120.0<1>:f r120.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r121.0<1>:f r121.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r122.0<1>:f r122.0<1;1,0>:f r120.0<1;1,0>:f {F@2}
(W)     add (8|M0) r123.0<1>:f r123.0<1;1,0>:f r121.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r90.0<1>:ud r104.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) null r90 r122:2 0x0 0x0200D584 {A@1,$5} // store.ugm.d32x16t.a64
(W)     mov (2|M0) r91.0<1>:ud r101.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r120 r91 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r92.0<1>:ud r105.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$5.src}
(W)     send.ugm (1|M0) r122 r92 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r58.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r59.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r40.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r41.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r46.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r47.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r52.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r53.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$9}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$10}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$11}
(W)     sync.nop null {$8.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$9.dst}
(W)     sync.nop null {$10.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$11.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$12}
(W)     sync.nop null {$13.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$13}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$12.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$13.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r108.0<1>:f r108.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r109.0<1>:f r109.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r110.0<1>:f r110.0<1;1,0>:f r108.0<1;1,0>:f {F@2}
(W)     add (8|M0) r111.0<1>:f r111.0<1;1,0>:f r109.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r93.0<1>:ud r105.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) null r93 r110:2 0x0 0x0200D584 {A@1,$14} // store.ugm.d32x16t.a64
(W)     mov (2|M0) r94.0<1>:ud r102.0<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r108 r94 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r95.0<1>:ud r106.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$14.src}
(W)     send.ugm (1|M0) r110 r95 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r60.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r61.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r42.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r43.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r48.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r49.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r54.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r55.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$4}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$2.dst}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$4.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$5}
(W)     sync.nop null {$6.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$6}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$5.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$6.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r112.0<1>:f r112.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r113.0<1>:f r113.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r114.0<1>:f r114.0<1;1,0>:f r112.0<1;1,0>:f {F@2}
(W)     add (8|M0) r115.0<1>:f r115.0<1;1,0>:f r113.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r90.0<1>:ud r105.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) null r90 r114:2 0x0 0x0200D584 {A@1,$7} // store.ugm.d32x16t.a64
(W)     mov (2|M0) r91.0<1>:ud r102.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r112 r91 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r92.0<1>:ud r106.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$7.src}
(W)     send.ugm (1|M0) r114 r92 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r62.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r63.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r44.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r45.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r50.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r51.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r56.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r57.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$10}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$11}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$12}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$13}
(W)     sync.nop null {$10.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$11.dst}
(W)     sync.nop null {$12.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$13.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$14}
(W)     sync.nop null {$15.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$15}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$14.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$15.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r116.0<1>:f r116.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r117.0<1>:f r117.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r118.0<1>:f r118.0<1;1,0>:f r116.0<1;1,0>:f {F@2}
(W)     add (8|M0) r119.0<1>:f r119.0<1;1,0>:f r117.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r93.0<1>:ud r105.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) null r93 r118:2 0x0 0x0200D584 {A@1,$0} // store.ugm.d32x16t.a64
(W)     mov (2|M0) r94.0<1>:ud r102.4<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r116 r94 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r95.0<1>:ud r106.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$0.src}
(W)     send.ugm (1|M0) r118 r95 null:0 0x0 0x0220D580 {A@1,$2} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r64.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r65.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r46.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r47.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r52.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r53.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r58.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r59.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$4}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$6}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$4.dst}
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$6.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$7}
(W)     sync.nop null {$8.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$8}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$7.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$8.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r120.0<1>:f r120.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r121.0<1>:f r121.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r122.0<1>:f r122.0<1;1,0>:f r120.0<1;1,0>:f {F@2}
(W)     add (8|M0) r123.0<1>:f r123.0<1;1,0>:f r121.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r90.0<1>:ud r105.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) null r90 r122:2 0x0 0x0200D584 {A@1,$9} // store.ugm.d32x16t.a64
(W)     mov (2|M0) r91.0<1>:ud r102.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r120 r91 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r92.0<1>:ud r106.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$9.src}
(W)     send.ugm (1|M0) r122 r92 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r66.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r67.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r48.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r49.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r54.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r55.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r60.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r61.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$12}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$13}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$14}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$15}
(W)     sync.nop null {$12.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$13.dst}
(W)     sync.nop null {$14.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$15.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$0}
(W)     sync.nop null {$1.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$1}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$0.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$1.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r108.0<1>:f r108.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r109.0<1>:f r109.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r110.0<1>:f r110.0<1;1,0>:f r108.0<1;1,0>:f {F@2}
(W)     add (8|M0) r111.0<1>:f r111.0<1;1,0>:f r109.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r93.0<1>:ud r106.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) null r93 r110:2 0x0 0x0200D584 {A@1,$2} // store.ugm.d32x16t.a64
(W)     mov (2|M0) r94.0<1>:ud r103.0<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r108 r94 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r95.0<1>:ud r107.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$2.src}
(W)     send.ugm (1|M0) r110 r95 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r68.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r69.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r50.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r51.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r56.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r57.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r62.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r63.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$8}
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$6.dst}
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$8.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$9}
(W)     sync.nop null {$10.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$10}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$10.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r112.0<1>:f r112.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r113.0<1>:f r113.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r114.0<1>:f r114.0<1;1,0>:f r112.0<1;1,0>:f {F@2}
(W)     add (8|M0) r115.0<1>:f r115.0<1;1,0>:f r113.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r90.0<1>:ud r106.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) null r90 r114:2 0x0 0x0200D584 {A@1,$11} // store.ugm.d32x16t.a64
(W)     mov (2|M0) r91.0<1>:ud r103.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r112 r91 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r92.0<1>:ud r107.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$11.src}
(W)     send.ugm (1|M0) r114 r92 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r70.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r71.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r52.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r53.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r58.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r59.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r64.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r65.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$14}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$15}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$1}
(W)     sync.nop null {$14.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$15.dst}
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$1.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$2}
(W)     sync.nop null {$3.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$3}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$2.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$3.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r116.0<1>:f r116.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r117.0<1>:f r117.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r118.0<1>:f r118.0<1;1,0>:f r116.0<1;1,0>:f {F@2}
(W)     add (8|M0) r119.0<1>:f r119.0<1;1,0>:f r117.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r93.0<1>:ud r106.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) null r93 r118:2 0x0 0x0200D584 {A@1,$4} // store.ugm.d32x16t.a64
(W)     mov (2|M0) r94.0<1>:ud r103.4<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r116 r94 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r95.0<1>:ud r107.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$4.src}
(W)     send.ugm (1|M0) r118 r95 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r72.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r73.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r54.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r55.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r60.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r61.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r66.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r67.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$9}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$10}
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$8.dst}
(W)     sync.nop null {$9.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$10.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$11}
(W)     sync.nop null {$12.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$12}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$11.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$12.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r120.0<1>:f r120.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r121.0<1>:f r121.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r122.0<1>:f r122.0<1;1,0>:f r120.0<1;1,0>:f {F@2}
(W)     add (8|M0) r123.0<1>:f r123.0<1;1,0>:f r121.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r90.0<1>:ud r106.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) null r90 r122:2 0x0 0x0200D584 {A@1,$13} // store.ugm.d32x16t.a64
(W)     mov (2|M0) r91.0<1>:ud r103.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r120 r91 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r92.0<1>:ud r107.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$13.src}
(W)     send.ugm (1|M0) r122 r92 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r74.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r75.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r56.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r57.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r62.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r63.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r68.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r69.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$3}
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$1.dst}
(W)     sync.nop null {$2.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$3.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$4}
(W)     sync.nop null {$5.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$5}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$4.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$5.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r108.0<1>:f r108.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r109.0<1>:f r109.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r110.0<1>:f r110.0<1;1,0>:f r108.0<1;1,0>:f {F@2}
(W)     add (8|M0) r111.0<1>:f r111.0<1;1,0>:f r109.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r93.0<1>:ud r107.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) null r93 r110:2 0x0 0x0200D584 {A@1,$6} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r76.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r77.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r58.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r59.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r64.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r65.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r70.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r71.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$9}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$10}
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$8.dst}
(W)     sync.nop null {$9.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$10.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$11}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$12}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$11.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$12.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r112.0<1>:f r112.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r113.0<1>:f r113.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r114.0<1>:f r114.0<1;1,0>:f r112.0<1;1,0>:f {F@2}
(W)     add (8|M0) r115.0<1>:f r115.0<1;1,0>:f r113.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r94.0<1>:ud r107.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r94 r114:2 0x0 0x0200D584 {A@1,$13} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r78.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r79.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r60.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r61.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r66.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r67.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r72.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r73.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {$14.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$14}
(W)     sync.nop null {$15.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$15}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$1}
(W)     sync.nop null {$14.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$15.dst}
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$1.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$3}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$2.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$3.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r116.0<1>:f r116.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r117.0<1>:f r117.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r118.0<1>:f r118.0<1;1,0>:f r116.0<1;1,0>:f {F@2}
(W)     add (8|M0) r119.0<1>:f r119.0<1;1,0>:f r117.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r95.0<1>:ud r107.4<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r95 r118:2 0x0 0x0200D584 {A@1,$4} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r82.0<1>:f r27.0<1;1,0>:f r80.0<1;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r31.0<1;1,0>:f r81.0<1;1,0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r62.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r63.0<1;0>:f r28.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r68.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r69.0<1;0>:f r29.0<1>:f {F@2}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r74.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r75.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r86.0<1>:f r82.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r89.0<1>:f r83.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r86.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r89.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r84.0<1>:f r85.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r87.0<1>:f r88.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f -r86.0<1;0>:f r84.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f -r89.0<1;0>:f r87.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r84.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r87.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$5}
(W)     sync.nop null {$6.src}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$8}
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r84.0<1;1,0>:f {$6.dst}
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r87.0<1;1,0>:f {$8.dst}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r85.0<1>:f r85.0<1;1,0>:f {$9}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r88.0<1>:f r88.0<1;1,0>:f {$10}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r82.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r83.0<1;1,0>:f {$10.dst}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r82.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r85.0<1>:f r82.0<1;1,0>:f r85.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r83.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r88.0<1>:f r83.0<1;1,0>:f r88.0<1;1,0>:f {F@1}
(W)     add (8|M0) r120.0<1>:f r120.0<1;1,0>:f r85.0<1;1,0>:f {F@3}
(W)     add (8|M0) r121.0<1>:f r121.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     add (8|M0) r122.0<1>:f r122.0<1;1,0>:f r120.0<1;1,0>:f {F@2}
(W)     add (8|M0) r123.0<1>:f r123.0<1;1,0>:f r121.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r90.0<1>:ud r107.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r90 r122:2 0x0 0x0200D584 {A@1,$11} // store.ugm.d32x16t.a64
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     jmpi LEnd
LPart:
(W)     mov (8|M0) r6.0<1>:ud 0x0:ud
(W)     mov (8|M0) r7.0<1>:ud 0x0:ud
(W)     mov (8|M0) r8.0<1>:ud 0x0:ud
(W)     mov (8|M0) r9.0<1>:ud 0x0:ud
(W)     mov (8|M0) r10.0<1>:ud 0x0:ud
(W)     mov (8|M0) r14.0<1>:ud 0x0:ud
(W)     mov (8|M0) r15.0<1>:ud 0x0:ud
(W)     mov (1|M0) r10.3<1>:ud r4.2<0;1,0>:ud {I@3}
(W)     add (1|M0) r10.4<1>:d r10.3<0;1,0>:d -r2.4<0;1,0>:d {I@1}
(W)     add (1|M0) r10.5<1>:d r10.4<0;1,0>:d -r2.4<0;1,0>:d {I@1}
(W)     mov (1|M0) r6.0<1>:ud r1.0<0;1,0>:ud {I@7}
(W)     mov (1|M0) r7.0<1>:ud r1.1<0;1,0>:ud {I@7}
(W)     mov (1|M0) r6.1<1>:ud r1.2<0;1,0>:ud {I@2}
(W)     mov (1|M0) r7.1<1>:ud r1.3<0;1,0>:ud {I@2}
(W)     mov (1|M0) r6.2<1>:ud r2.0<0;1,0>:ud {I@2}
(W)     mov (1|M0) r7.2<1>:ud r2.1<0;1,0>:ud {I@2}
(W)     mov (1|M0) r6.3<1>:ud r1.0<0;1,0>:ud {I@2}
(W)     mov (1|M0) r7.3<1>:ud r1.1<0;1,0>:ud {I@2}
(W)     mov (1|M0) r8.3<1>:ud r1.6<0;1,0>:ud
(W)     mov (1|M0) r9.3<1>:ud r1.7<0;1,0>:ud
(W)     mov (1|M0) r15.3<1>:ud 0xFFFFFFFF:ud
(W)     mov (1|M0) r6.4<1>:ud r1.0<0;1,0>:ud {I@5}
(W)     mov (1|M0) r7.4<1>:ud r1.1<0;1,0>:ud {I@5}
(W)     mov (1|M0) r8.4<1>:ud r1.6<0;1,0>:ud {I@5}
(W)     mov (1|M0) r9.4<1>:ud r1.7<0;1,0>:ud {I@5}
(W)     mov (1|M0) r15.4<1>:ud 0xFFFFFFFF:ud {I@5}
(W)     mov (1|M0) r6.5<1>:ud r1.0<0;1,0>:ud {I@5}
(W)     mov (1|M0) r7.5<1>:ud r1.1<0;1,0>:ud {I@5}
(W)     mov (1|M0) r8.5<1>:ud r1.6<0;1,0>:ud {I@5}
(W)     mov (1|M0) r9.5<1>:ud r1.7<0;1,0>:ud {I@5}
(W)     mov (1|M0) r15.5<1>:ud 0xFFFFFFFF:ud {I@5}
(W)     addc (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r3.4<0;1,0>:ud {AccWrEn,I@5}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 0x0:ud {I@6}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud r3.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@4}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0x0:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mul (8|M0) r14.0<1>:ud r3.2<0;1,0>:ud r10.0<16;8,2>:uw
(W)     add (8|M0) r14.0<1>:d -r14.0<1;1,0>:d 0:d {I@1}
(W)     addc (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r14.0<1;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@6}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r15.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r12.0<1>:d -r10.0<1;1,0>:d r4.2<0;1,0>:d {I@3}
(W)     mul (8|M0) r14.0<1>:ud r3.2<0;1,0>:ud r12.0<16;8,2>:uw {I@1}
(W)     addc (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud r14.0<1;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@3}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0x0:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     shl (8|M0) r12.0<1>:ud r5.0<1;1,0>:ud 4:w {I@3}
(W)     shl (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud 0:w {I@1}
(W)     shl (1|M0) r11.0<1>:ud r3.3<0;1,0>:ud 4:w
(W)     add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud r11.0<0;1,0>:ud {I@1}
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x0:ud {I@1}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@5}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r38.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r38.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r39.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r39.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r24 r38 null:0 0x0 0x04403580 {A@1,$12} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x80:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r40.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r40.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r41.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r41.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r28 r40 null:0 0x0 0x04403580 {A@1,$13} // load.ugm.d32x4.a64
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     sync.allwr null
LToken:
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r3.0<0;1,0>:ud r10.0<1;1,0>:ud
(W&f1.0) sel (8|M0) r14.0<1>:ud r8.0<1;1,0>:ud r6.0<1;1,0>:ud {I@1}
(W&f1.0) sel (8|M0) r15.0<1>:ud r9.0<1;1,0>:ud r7.0<1;1,0>:ud {I@2}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r4.0<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r4.1<0;1,0>:ud {I@3}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r16.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r16.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r17.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r17.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     mov (2|M0) r18.0<1>:ud r16.0<1;1,0>:ud {I@3}
(W)     send.ugm (1|M0) r32 r18 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r19.0<1>:ud r16.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r34 r19 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r20.0<1>:ud r16.4<1;1,0>:ud {I@5}
(W)     send.ugm (1|M0) r36 r20 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r21.0<1>:ud r16.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r38 r21 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r22.0<1>:ud r17.0<1;1,0>:ud {I@5}
(W)     send.ugm (1|M0) r40 r22 null:0 0x0 0x0220D580 {A@1,$2} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r23.0<1>:ud r17.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r42 r23 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r32.0<1>:f r27.0<1;1,0>:f r32.0<1;1,0>:f {$14.dst}
(W)     mul (8|M0) r33.0<1>:f r31.0<1;1,0>:f r33.0<1;1,0>:f
(W)     sync.nop null {$1.dst}
(W)     mad (8|M0) r32.0<1>:f r32.0<1;0>:f r38.0<1;0>:f r24.0<1>:f {F@2}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r39.0<1;0>:f r28.0<1>:f {F@2}
(W)     sync.nop null {$2.dst}
(W)     mad (8|M0) r32.0<1>:f r32.0<1;0>:f r40.0<1;0>:f r25.0<1>:f {F@2}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r41.0<1;0>:f r29.0<1>:f {F@2}
(W)     sync.nop null {$3.dst}
(W)     mad (8|M0) r32.0<1>:f r32.0<1;0>:f r42.0<1;0>:f r26.0<1>:f {F@2}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r43.0<1;0>:f r30.0<1>:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r40.0<1>:f r32.0<1;1,0>:f -105.0:f {F@2}
(W)     sel (8|M0) (ge)f0.0 r43.0<1>:f r33.0<1;1,0>:f -105.0:f {F@2}
(W)     mul (8|M0) r39.0<1>:f r40.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r42.0<1>:f r43.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r38.0<1>:f r39.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r41.0<1>:f r42.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r39.0<1>:f -r40.0<1;0>:f r38.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r42.0<1>:f -r43.0<1;0>:f r41.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r39.0<1>:f r39.0<1;0>:f r38.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r42.0<1>:f r42.0<1;0>:f r41.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r38.0<1>:f r38.0<1;1,0>:f {$4}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r39.0<1>:f r39.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r41.0<1>:f r41.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r42.0<1>:f r42.0<1;1,0>:f {$7}
(W)     sync.nop null {$4.dst}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r38.0<1;1,0>:f {$5.dst}
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r41.0<1;1,0>:f {$7.dst}
(W)     add (8|M0) r39.0<1>:f r39.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r42.0<1>:f r42.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r39.0<1>:f r39.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r42.0<1>:f r42.0<1;1,0>:f {$9}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r32.0<1;1,0>:f {$8.dst}
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r33.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r32.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r39.0<1>:f r32.0<1;1,0>:f r39.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r33.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r42.0<1>:f r33.0<1;1,0>:f r42.0<1;1,0>:f {F@1}
(W)     sync.nop null {$15.dst}
(W)     add (8|M0) r34.0<1>:f r34.0<1;1,0>:f r39.0<1;1,0>:f {F@3}
(W)     add (8|M0) r35.0<1>:f r35.0<1;1,0>:f r42.0<1;1,0>:f {F@2}
(W)     sync.nop null {$0.dst}
(W)     add (8|M0) r36.0<1>:f r36.0<1;1,0>:f r34.0<1;1,0>:f {F@2}
(W)     add (8|M0) r37.0<1>:f r37.0<1;1,0>:f r35.0<1;1,0>:f {F@2}
(W)     send.ugm (1|M0) null r20 r36:2 0x0 0x0200D584 {A@1,$10} // store.ugm.d32x16t.a64
(W)     addc (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r3.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 0x0:ud {I@2}
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r3.0<1>:d r3.0<0;1,0>:d 1:w
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.0<0;1,0>:ud r3.1<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W&f0.0) jmpi LToken
(W)     jmpi LEnd
LAny:
(W)     sync.nop null {A@1}
LAnyToken:
(W)     mov (2|M0) r8.0<1>:ud r4.0<1;1,0>:ud
(W)     addc (1|M0) r18.0<1>:ud r1.0<0;1,0>:ud r3.4<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r18.1<1>:ud r1.1<0;1,0>:ud 0x0:ud {I@2}
(W)     add (1|M0) r18.1<1>:ud r18.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r18.0<1>:ud r18.0<0;1,0>:ud r8.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud {I@4}
(W)     add (1|M0) r18.1<1>:ud r18.1<0;1,0>:ud r8.1<0;1,0>:ud {I@2}
(W)     add (1|M0) r18.1<1>:ud r18.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r19.0<1>:ud r1.2<0;1,0>:ud r3.4<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud {I@4}
(W)     add (1|M0) r19.1<1>:ud r1.3<0;1,0>:ud 0x0:ud {I@2}
(W)     add (1|M0) r19.1<1>:ud r19.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r19.0<1>:ud r19.0<0;1,0>:ud r8.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud {I@4}
(W)     add (1|M0) r19.1<1>:ud r19.1<0;1,0>:ud r8.1<0;1,0>:ud {I@2}
(W)     add (1|M0) r19.1<1>:ud r19.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r20.0<1>:ud r2.0<0;1,0>:ud r3.4<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud {I@4}
(W)     add (1|M0) r20.1<1>:ud r2.1<0;1,0>:ud 0x0:ud {I@2}
(W)     add (1|M0) r20.1<1>:ud r20.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud r8.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud {I@4}
(W)     add (1|M0) r20.1<1>:ud r20.1<0;1,0>:ud r8.1<0;1,0>:ud {I@2}
(W)     add (1|M0) r20.1<1>:ud r20.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r32 r18 null:0 0x0 0x0220D580 {$11} // load.ugm.d32x16t.a64
(W)     send.ugm (1|M0) r34 r19 null:0 0x0 0x0220D580 {A@7,$12} // load.ugm.d32x16t.a64
(W)     send.ugm (1|M0) r36 r20 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r40.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r40.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r41.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r41.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r38 r40 null:0 0x0 0x04100580 {A@1,$14} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 8:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r42.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r42.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r43.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r43.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r39 r42 null:0 0x0 0x04100580 {A@1,$15} // load.ugm.d32.a64
(W)     sync.nop null {$11.dst}
(W)     mul (8|M0) r32.0<1>:f r38.0<1;1,0>:f r32.0<1;1,0>:f {$14.dst}
(W)     mul (8|M0) r33.0<1>:f r39.0<1;1,0>:f r33.0<1;1,0>:f {$15.dst}
(W)     mov (1|M0) r6.0<1>:ud 0x0:ud
(W)     mov (1|M0) r6.1<1>:ud r3.0<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.3<0;1,0>:ud 0x0:ud
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     sync.allwr null
(W&f0.0) jmpi LAnyOut
(W)     sync.nop null {A@1}
LTap:
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r6.1<0;1,0>:ud r4.2<0;1,0>:ud
(W)     add (1|M0) r6.2<1>:d r6.1<0;1,0>:d -r4.2<0;1,0>:d
(W&f1.0) sel (1|M0) r6.2<1>:ud r6.1<0;1,0>:ud r6.2<0;1,0>:ud {I@1}
(W&f1.0) sel (1|M0) r6.4<1>:ud r1.6<0;1,0>:ud r1.0<0;1,0>:ud {I@1}
(W&f1.0) sel (1|M0) r6.5<1>:ud r1.7<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     mul (1|M0) acc0.0<1>:ud r6.2<0;1,0>:ud r3.4<0;1,0>:uw {I@1}
(W)     mach (1|M0) r12.0<1>:ud r6.2<0;1,0>:ud r3.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (1|M0) r11.0<1>:ud acc0.0<0;1,0>:ud
(W)     mov (1|M0) r8.0<1>:ud r11.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r8.1<1>:ud r12.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r21.0<1>:ud r6.4<0;1,0>:ud r3.4<0;1,0>:ud {AccWrEn,I@6}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud {I@5}
(W)     add (1|M0) r21.1<1>:ud r6.5<0;1,0>:ud 0x0:ud {I@2}
(W)     add (1|M0) r21.1<1>:ud r21.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r21.0<1>:ud r21.0<0;1,0>:ud r8.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud {I@4}
(W)     add (1|M0) r21.1<1>:ud r21.1<0;1,0>:ud r8.1<0;1,0>:ud {I@2}
(W)     add (1|M0) r21.1<1>:ud r21.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r38 r21 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r40.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r40.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r41.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r41.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r44 r40 null:0 0x0 0x04100580 {A@1,$1} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 8:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r42.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r42.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r43.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r43.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r45 r42 null:0 0x0 0x04100580 {A@1,$2} // load.ugm.d32.a64
(W)     sync.nop null {$1.dst}
(W)     mad (8|M0) r32.0<1>:f r32.0<1;0>:f r38.0<1;0>:f r44.0<1>:f {$0.dst}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r39.0<1;0>:f r45.0<1>:f {$2.dst}
(W)     add (1|M0) r6.0<1>:d r6.0<0;1,0>:d 1:w
(W)     add (1|M0) r6.1<1>:d r6.1<0;1,0>:d r2.4<0;1,0>:d {I@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r6.0<0;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LTap
(W)     sync.nop null {A@1}
LAnyOut:
(W)     sel (8|M0) (ge)f0.0 r40.0<1>:f r32.0<1;1,0>:f -105.0:f
(W)     sel (8|M0) (ge)f0.0 r43.0<1>:f r33.0<1;1,0>:f -105.0:f
(W)     mul (8|M0) r39.0<1>:f r40.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     mul (8|M0) r42.0<1>:f r43.0<1;1,0>:f -1.442695e+00:f {F@2}
(W)     rndz (8|M0) r38.0<1>:f r39.0<1;1,0>:f {F@2}
(W)     rndz (8|M0) r41.0<1>:f r42.0<1;1,0>:f {F@2}
(W)     mad (8|M0) r39.0<1>:f -r40.0<1;0>:f r38.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r42.0<1>:f -r43.0<1;0>:f r41.0<1;0>:f r13.0<0>:f {F@2}
(W)     mad (8|M0) r39.0<1>:f r39.0<1;0>:f r38.0<1;0>:f r13.1<0>:f {F@2}
(W)     mad (8|M0) r42.0<1>:f r42.0<1;0>:f r41.0<1;0>:f r13.1<0>:f {F@2}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f 1.442695e+00:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r38.0<1>:f r38.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r39.0<1>:f r39.0<1;1,0>:f {$4}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r41.0<1>:f r41.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r42.0<1>:f r42.0<1;1,0>:f {$6}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r38.0<1;1,0>:f {$4.dst}
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r41.0<1;1,0>:f {$6.dst}
(W)     add (8|M0) r39.0<1>:f r39.0<1;1,0>:f 1.0:f {F@2}
(W)     add (8|M0) r42.0<1>:f r42.0<1;1,0>:f 1.0:f {F@2}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r39.0<1>:f r39.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r42.0<1>:f r42.0<1;1,0>:f {$8}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r32.0<1;1,0>:f {$7.dst}
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r33.0<1;1,0>:f {$8.dst}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f 0x2F800000:f {F@2}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r32.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r39.0<1>:f r32.0<1;1,0>:f r39.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r33.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r42.0<1>:f r33.0<1;1,0>:f r42.0<1;1,0>:f {F@1}
(W)     add (8|M0) r34.0<1>:f r34.0<1;1,0>:f r39.0<1;1,0>:f {F@3}
(W)     add (8|M0) r35.0<1>:f r35.0<1;1,0>:f r42.0<1;1,0>:f {F@2}
(W)     add (8|M0) r36.0<1>:f r36.0<1;1,0>:f r34.0<1;1,0>:f {F@2}
(W)     add (8|M0) r37.0<1>:f r37.0<1;1,0>:f r35.0<1;1,0>:f {F@2}
(W)     send.ugm (1|M0) null r20 r36:2 0x0 0x0200D584 {A@1,$9} // store.ugm.d32x16t.a64
(W)     addc (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r3.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 0x0:ud {I@2}
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r3.0<1>:d r3.0<0;1,0>:d 1:w
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.0<0;1,0>:ud r3.1<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W&f0.0) jmpi LAnyToken
LEnd:
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     sync.allwr null
(W)     mov (8|M0) r127.0<1>:ud r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1} // end of thread
LTail:
(W)     mov (16|M0)              null<1>:ud    0xEC3A31F1:ud                             
(W)     mov (16|M0)              null<1>:ud    0x73A9CDC3:ud                             
(W)     mov (16|M0)              null<1>:ud    0x0:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1:ud                             
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
