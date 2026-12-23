// ple_conv_batch c64-t32: every row comes from memory.
// residual[t][c] += gated[t][c] + silu(w[c][3] * x[t][c] + w[c][0] * x[t-3d][c] + w[c][1] * x[t-2d][c] + w[c][2] * x[t-d][c]); x is normed, before it history.
// SIMD8, 64 channels and 32 tokens a thread: grid (channels / 512, tokens / 32 rounded up), group 64. channels: a multiple of 512.
// Other tap counts take the slower path LAny.
L0:
(W)     mov (8|M0) r127.0<1>:ud 0x0:ud
(W)     and (1|M0) r127.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r127 null:0 0x0 0x021842FD {A@1,$0} // the arguments past the first 32 bytes
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     sync.nop null {A@1}
(W)     sync.nop null {$0.dst}
(W)     and (1|M0) r3.5<1>:ud r0.2<0;1,0>:ud 0xFF:ud
(W)     mul (1|M0) r3.3<1>:ud r0.1<0;1,0>:ud 8:uw {I@1}
(W)     add (1|M0) r3.3<1>:ud r3.3<0;1,0>:ud r3.5<0;1,0>:ud {I@1}
(W)     shl (1|M0) r3.3<1>:ud r3.3<0;1,0>:ud 6:w {I@1}
(W)     shl (1|M0) r3.4<1>:ud r3.3<0;1,0>:ud 2:w {I@1}
(W)     shl (1|M0) r3.2<1>:ud r2.2<0;1,0>:ud 2:w {I@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.3<0;1,0>:ud r2.2<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     mul (1|M0) r3.0<1>:ud r0.6<0;1,0>:ud 32:uw {I@2}
(W)     add (1|M0) r3.1<1>:ud r3.0<0;1,0>:ud 32:uw {I@1}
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
(W)     mov (4|M0) r80.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r80.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r81.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r81.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r24 r80 null:0 0x0 0x04403580 {A@1,$1} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x80:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r82.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r82.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r83.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r83.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r28 r82 null:0 0x0 0x04403580 {A@1,$2} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x100:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r84.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r84.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r85.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r85.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r32 r84 null:0 0x0 0x04403580 {A@1,$3} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x180:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r86.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r86.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r87.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r87.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r36 r86 null:0 0x0 0x04403580 {A@1,$4} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x200:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r88.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r88.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r89.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r89.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r40 r88 null:0 0x0 0x04403580 {A@1,$5} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x280:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r90.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r90.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r91.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r91.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r44 r90 null:0 0x0 0x04403580 {A@1,$6} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x300:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r92.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r92.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r93.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r93.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r48 r92 null:0 0x0 0x04403580 {A@1,$7} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x380:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r94.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r94.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r95.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r95.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r52 r94 null:0 0x0 0x04403580 {A@1,$8} // load.ugm.d32x4.a64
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
(W)     send.ugm (1|M0) r56 r18 null:0 0x0 0x0280F580 {A@1,$9} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r19.0<1>:ud r16.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r64 r19 null:0 0x0 0x0280F580 {A@1,$10} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r20.0<1>:ud r16.4<1;1,0>:ud {I@5}
(W)     send.ugm (1|M0) r72 r20 null:0 0x0 0x0280F580 {A@1,$11} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r21.0<1>:ud r16.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r80 r21 null:0 0x0 0x0280F580 {A@1,$12} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r22.0<1>:ud r17.0<1;1,0>:ud {I@5}
(W)     send.ugm (1|M0) r88 r22 null:0 0x0 0x0280F580 {A@1,$13} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r23.0<1>:ud r17.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r96 r23 null:0 0x0 0x0280F580 {A@1,$14} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r56.0<1>:f r27.0<1;1,0>:f r56.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r57.0<1>:f r31.0<1;1,0>:f r57.0<1;1,0>:f
(W)     mul (8|M0) r58.0<1>:f r35.0<1;1,0>:f r58.0<1;1,0>:f
(W)     mul (8|M0) r59.0<1>:f r39.0<1;1,0>:f r59.0<1;1,0>:f
(W)     mul (8|M0) r60.0<1>:f r43.0<1;1,0>:f r60.0<1;1,0>:f
(W)     mul (8|M0) r61.0<1>:f r47.0<1;1,0>:f r61.0<1;1,0>:f
(W)     mul (8|M0) r62.0<1>:f r51.0<1;1,0>:f r62.0<1;1,0>:f
(W)     mul (8|M0) r63.0<1>:f r55.0<1;1,0>:f r63.0<1;1,0>:f
(W)     sync.nop null {$12.dst}
(W)     mad (8|M0) r56.0<1>:f r56.0<1;0>:f r80.0<1;0>:f r24.0<1>:f {F@7}
(W)     mad (8|M0) r57.0<1>:f r57.0<1;0>:f r81.0<1;0>:f r28.0<1>:f {F@7}
(W)     mad (8|M0) r58.0<1>:f r58.0<1;0>:f r82.0<1;0>:f r32.0<1>:f {F@7}
(W)     mad (8|M0) r59.0<1>:f r59.0<1;0>:f r83.0<1;0>:f r36.0<1>:f {F@7}
(W)     mad (8|M0) r60.0<1>:f r60.0<1;0>:f r84.0<1;0>:f r40.0<1>:f {F@7}
(W)     mad (8|M0) r61.0<1>:f r61.0<1;0>:f r85.0<1;0>:f r44.0<1>:f {F@7}
(W)     mad (8|M0) r62.0<1>:f r62.0<1;0>:f r86.0<1;0>:f r48.0<1>:f {F@7}
(W)     mad (8|M0) r63.0<1>:f r63.0<1;0>:f r87.0<1;0>:f r52.0<1>:f {F@7}
(W)     sync.nop null {$13.dst}
(W)     mad (8|M0) r56.0<1>:f r56.0<1;0>:f r88.0<1;0>:f r25.0<1>:f {F@7}
(W)     mad (8|M0) r57.0<1>:f r57.0<1;0>:f r89.0<1;0>:f r29.0<1>:f {F@7}
(W)     mad (8|M0) r58.0<1>:f r58.0<1;0>:f r90.0<1;0>:f r33.0<1>:f {F@7}
(W)     mad (8|M0) r59.0<1>:f r59.0<1;0>:f r91.0<1;0>:f r37.0<1>:f {F@7}
(W)     mad (8|M0) r60.0<1>:f r60.0<1;0>:f r92.0<1;0>:f r41.0<1>:f {F@7}
(W)     mad (8|M0) r61.0<1>:f r61.0<1;0>:f r93.0<1;0>:f r45.0<1>:f {F@7}
(W)     mad (8|M0) r62.0<1>:f r62.0<1;0>:f r94.0<1;0>:f r49.0<1>:f {F@7}
(W)     mad (8|M0) r63.0<1>:f r63.0<1;0>:f r95.0<1;0>:f r53.0<1>:f {F@7}
(W)     sync.nop null {$14.dst}
(W)     mad (8|M0) r56.0<1>:f r56.0<1;0>:f r96.0<1;0>:f r26.0<1>:f {F@7}
(W)     mad (8|M0) r57.0<1>:f r57.0<1;0>:f r97.0<1;0>:f r30.0<1>:f {F@7}
(W)     mad (8|M0) r58.0<1>:f r58.0<1;0>:f r98.0<1;0>:f r34.0<1>:f {F@7}
(W)     mad (8|M0) r59.0<1>:f r59.0<1;0>:f r99.0<1;0>:f r38.0<1>:f {F@7}
(W)     mad (8|M0) r60.0<1>:f r60.0<1;0>:f r100.0<1;0>:f r42.0<1>:f {F@7}
(W)     mad (8|M0) r61.0<1>:f r61.0<1;0>:f r101.0<1;0>:f r46.0<1>:f {F@7}
(W)     mad (8|M0) r62.0<1>:f r62.0<1;0>:f r102.0<1;0>:f r50.0<1>:f {F@7}
(W)     mad (8|M0) r63.0<1>:f r63.0<1;0>:f r103.0<1;0>:f r54.0<1>:f {F@7}
(W)     sel (8|M0) (ge)f0.0 r82.0<1>:f r56.0<1;1,0>:f -105.0:f {F@7}
(W)     sel (8|M0) (ge)f0.0 r85.0<1>:f r57.0<1;1,0>:f -105.0:f {F@7}
(W)     sel (8|M0) (ge)f0.0 r88.0<1>:f r58.0<1;1,0>:f -105.0:f {F@7}
(W)     sel (8|M0) (ge)f0.0 r91.0<1>:f r59.0<1;1,0>:f -105.0:f {F@7}
(W)     sel (8|M0) (ge)f0.0 r94.0<1>:f r60.0<1;1,0>:f -105.0:f {F@7}
(W)     sel (8|M0) (ge)f0.0 r97.0<1>:f r61.0<1;1,0>:f -105.0:f {F@7}
(W)     sel (8|M0) (ge)f0.0 r100.0<1>:f r62.0<1;1,0>:f -105.0:f {F@7}
(W)     sel (8|M0) (ge)f0.0 r103.0<1>:f r63.0<1;1,0>:f -105.0:f {F@7}
(W)     mul (8|M0) r81.0<1>:f r82.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r84.0<1>:f r85.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r87.0<1>:f r88.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r90.0<1>:f r91.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r93.0<1>:f r94.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r96.0<1>:f r97.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r99.0<1>:f r100.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r102.0<1>:f r103.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     rndz (8|M0) r80.0<1>:f r81.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r83.0<1>:f r84.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r86.0<1>:f r87.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r89.0<1>:f r90.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r92.0<1>:f r93.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r95.0<1>:f r96.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r98.0<1>:f r99.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r101.0<1>:f r102.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r81.0<1>:f -r82.0<1;0>:f r80.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r84.0<1>:f -r85.0<1;0>:f r83.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r87.0<1>:f -r88.0<1;0>:f r86.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r90.0<1>:f -r91.0<1;0>:f r89.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r93.0<1>:f -r94.0<1;0>:f r92.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r96.0<1>:f -r97.0<1;0>:f r95.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r99.0<1>:f -r100.0<1;0>:f r98.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r102.0<1>:f -r103.0<1;0>:f r101.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r81.0<1>:f r81.0<1;0>:f r80.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r83.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r86.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r89.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r92.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r96.0<1>:f r96.0<1;0>:f r95.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r99.0<1>:f r99.0<1;0>:f r98.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r102.0<1>:f r102.0<1;0>:f r101.0<1;0>:f r13.1<0>:f {F@7}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     math.exp (8|M0) r80.0<1>:f r80.0<1;1,0>:f {$15}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r81.0<1>:f r81.0<1;1,0>:f {$0}
(W)     math.exp (8|M0) r83.0<1>:f r83.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$2}
(W)     math.exp (8|M0) r86.0<1>:f r86.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$4}
(W)     math.exp (8|M0) r89.0<1>:f r89.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r90.0<1>:f r90.0<1;1,0>:f {$6}
(W)     math.exp (8|M0) r92.0<1>:f r92.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r93.0<1>:f r93.0<1;1,0>:f {$8}
(W)     math.exp (8|M0) r95.0<1>:f r95.0<1;1,0>:f {$9}
(W)     sync.nop null {$10.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r96.0<1>:f r96.0<1;1,0>:f {$10}
(W)     sync.nop null {$11.dst}
(W)     math.exp (8|M0) r98.0<1>:f r98.0<1;1,0>:f {$11}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r99.0<1>:f r99.0<1;1,0>:f {$12}
(W)     math.exp (8|M0) r101.0<1>:f r101.0<1;1,0>:f {$13}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r102.0<1>:f r102.0<1;1,0>:f {$14}
(W)     sync.nop null {$15.dst}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r80.0<1;1,0>:f {$0.dst}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r83.0<1;1,0>:f {$2.dst}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r86.0<1;1,0>:f {$4.dst}
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r89.0<1;1,0>:f {$6.dst}
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r92.0<1;1,0>:f {$8.dst}
(W)     sync.nop null {$9.dst}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r95.0<1;1,0>:f {$10.dst}
(W)     sync.nop null {$11.dst}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r98.0<1;1,0>:f {$12.dst}
(W)     sync.nop null {$13.dst}
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f r101.0<1;1,0>:f {$14.dst}
(W)     add (8|M0) r81.0<1>:f r81.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r84.0<1>:f r84.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r87.0<1>:f r87.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r90.0<1>:f r90.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r93.0<1>:f r93.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r99.0<1>:f r99.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r102.0<1>:f r102.0<1;1,0>:f 1.0:f {F@7}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r81.0<1>:f r81.0<1;1,0>:f {$15}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r90.0<1>:f r90.0<1;1,0>:f {$2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r93.0<1>:f r93.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r96.0<1>:f r96.0<1;1,0>:f {$4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r99.0<1>:f r99.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r102.0<1>:f r102.0<1;1,0>:f {$6}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r56.0<1;1,0>:f {$15.dst}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r57.0<1;1,0>:f {$0.dst}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r58.0<1;1,0>:f {$1.dst}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r59.0<1;1,0>:f {$2.dst}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r60.0<1;1,0>:f {$3.dst}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r61.0<1;1,0>:f {$4.dst}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r62.0<1;1,0>:f {$5.dst}
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f r63.0<1;1,0>:f {$6.dst}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r56.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r81.0<1>:f r56.0<1;1,0>:f r81.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r57.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r84.0<1>:f r57.0<1;1,0>:f r84.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r58.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r87.0<1>:f r58.0<1;1,0>:f r87.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r59.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r90.0<1>:f r59.0<1;1,0>:f r90.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r60.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r93.0<1>:f r60.0<1;1,0>:f r93.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r61.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r96.0<1>:f r61.0<1;1,0>:f r96.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r62.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r99.0<1>:f r62.0<1;1,0>:f r99.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r63.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r102.0<1>:f r63.0<1;1,0>:f r102.0<1;1,0>:f {F@1}
(W)     add (8|M0) r64.0<1>:f r64.0<1;1,0>:f r81.0<1;1,0>:f
(W)     add (8|M0) r65.0<1>:f r65.0<1;1,0>:f r84.0<1;1,0>:f
(W)     add (8|M0) r66.0<1>:f r66.0<1;1,0>:f r87.0<1;1,0>:f
(W)     add (8|M0) r67.0<1>:f r67.0<1;1,0>:f r90.0<1;1,0>:f {F@7}
(W)     add (8|M0) r68.0<1>:f r68.0<1;1,0>:f r93.0<1;1,0>:f {F@7}
(W)     add (8|M0) r69.0<1>:f r69.0<1;1,0>:f r96.0<1;1,0>:f {F@7}
(W)     add (8|M0) r70.0<1>:f r70.0<1;1,0>:f r99.0<1;1,0>:f {F@7}
(W)     add (8|M0) r71.0<1>:f r71.0<1;1,0>:f r102.0<1;1,0>:f {F@7}
(W)     add (8|M0) r72.0<1>:f r72.0<1;1,0>:f r64.0<1;1,0>:f {F@7}
(W)     add (8|M0) r73.0<1>:f r73.0<1;1,0>:f r65.0<1;1,0>:f {F@7}
(W)     add (8|M0) r74.0<1>:f r74.0<1;1,0>:f r66.0<1;1,0>:f {F@7}
(W)     add (8|M0) r75.0<1>:f r75.0<1;1,0>:f r67.0<1;1,0>:f {F@7}
(W)     add (8|M0) r76.0<1>:f r76.0<1;1,0>:f r68.0<1;1,0>:f {F@7}
(W)     add (8|M0) r77.0<1>:f r77.0<1;1,0>:f r69.0<1;1,0>:f {F@7}
(W)     add (8|M0) r78.0<1>:f r78.0<1;1,0>:f r70.0<1;1,0>:f {F@7}
(W)     add (8|M0) r79.0<1>:f r79.0<1;1,0>:f r71.0<1;1,0>:f {F@7}
(W)     send.ugm (1|M0) null r20 r72:8 0x0 0x0200F584 {A@1,$7} // store.ugm.d32x64t.a64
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
(W)     send.ugm (1|M0) r56 r18 null:0 0x0 0x0280F580 {$8} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r64 r19 null:0 0x0 0x0280F580 {A@7,$9} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r72 r20 null:0 0x0 0x0280F580 {A@1,$10} // load.ugm.d32x64t.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r88.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r88.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r89.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r89.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r80 r88 null:0 0x0 0x04100580 {A@1,$11} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 8:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r90.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r90.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r91.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r91.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r81 r90 null:0 0x0 0x04100580 {A@1,$12} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 16:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r92.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r92.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r93.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r93.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r82 r92 null:0 0x0 0x04100580 {A@1,$13} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 24:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r94.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r94.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r95.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r95.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r83 r94 null:0 0x0 0x04100580 {A@1,$14} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 32:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r96.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r96.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r97.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r97.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r84 r96 null:0 0x0 0x04100580 {A@1,$15} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 40:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r98.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r98.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r99.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r99.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r85 r98 null:0 0x0 0x04100580 {A@1,$0} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 48:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r100.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r100.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r101.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r101.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r86 r100 null:0 0x0 0x04100580 {A@1,$1} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 56:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r102.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r102.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r103.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r103.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r87 r102 null:0 0x0 0x04100580 {A@1,$2} // load.ugm.d32.a64
(W)     sync.nop null {$8.dst}
(W)     mul (8|M0) r56.0<1>:f r80.0<1;1,0>:f r56.0<1;1,0>:f {$11.dst}
(W)     mul (8|M0) r57.0<1>:f r81.0<1;1,0>:f r57.0<1;1,0>:f {$12.dst}
(W)     mul (8|M0) r58.0<1>:f r82.0<1;1,0>:f r58.0<1;1,0>:f {$13.dst}
(W)     mul (8|M0) r59.0<1>:f r83.0<1;1,0>:f r59.0<1;1,0>:f {$14.dst}
(W)     mul (8|M0) r60.0<1>:f r84.0<1;1,0>:f r60.0<1;1,0>:f {$15.dst}
(W)     mul (8|M0) r61.0<1>:f r85.0<1;1,0>:f r61.0<1;1,0>:f {$0.dst}
(W)     mul (8|M0) r62.0<1>:f r86.0<1;1,0>:f r62.0<1;1,0>:f {$1.dst}
(W)     mul (8|M0) r63.0<1>:f r87.0<1;1,0>:f r63.0<1;1,0>:f {$2.dst}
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
(W)     send.ugm (1|M0) r80 r21 null:0 0x0 0x0280F580 {A@1,$3} // load.ugm.d32x64t.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r88.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r88.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r89.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r89.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r104 r88 null:0 0x0 0x04100580 {A@1,$4} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 8:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r90.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r90.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r91.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r91.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r105 r90 null:0 0x0 0x04100580 {A@1,$5} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 16:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r92.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r92.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r93.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r93.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r106 r92 null:0 0x0 0x04100580 {A@1,$6} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 24:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r94.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r94.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r95.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r95.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r107 r94 null:0 0x0 0x04100580 {A@1,$7} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 32:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r96.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r96.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r97.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r97.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r108 r96 null:0 0x0 0x04100580 {A@1,$8} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 40:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r98.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r98.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r99.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r99.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r109 r98 null:0 0x0 0x04100580 {A@1,$9} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 48:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r100.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r100.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r101.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r101.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r110 r100 null:0 0x0 0x04100580 {A@1,$10} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 56:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r102.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r102.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r103.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r103.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r111 r102 null:0 0x0 0x04100580 {A@1,$11} // load.ugm.d32.a64
(W)     sync.nop null {$4.dst}
(W)     mad (8|M0) r56.0<1>:f r56.0<1;0>:f r80.0<1;0>:f r104.0<1>:f {$3.dst}
(W)     mad (8|M0) r57.0<1>:f r57.0<1;0>:f r81.0<1;0>:f r105.0<1>:f {$5.dst}
(W)     mad (8|M0) r58.0<1>:f r58.0<1;0>:f r82.0<1;0>:f r106.0<1>:f {$6.dst}
(W)     mad (8|M0) r59.0<1>:f r59.0<1;0>:f r83.0<1;0>:f r107.0<1>:f {$7.dst}
(W)     mad (8|M0) r60.0<1>:f r60.0<1;0>:f r84.0<1;0>:f r108.0<1>:f {$8.dst}
(W)     mad (8|M0) r61.0<1>:f r61.0<1;0>:f r85.0<1;0>:f r109.0<1>:f {$9.dst}
(W)     mad (8|M0) r62.0<1>:f r62.0<1;0>:f r86.0<1;0>:f r110.0<1>:f {$10.dst}
(W)     mad (8|M0) r63.0<1>:f r63.0<1;0>:f r87.0<1;0>:f r111.0<1>:f {$11.dst}
(W)     add (1|M0) r6.0<1>:d r6.0<0;1,0>:d 1:w
(W)     add (1|M0) r6.1<1>:d r6.1<0;1,0>:d r2.4<0;1,0>:d {I@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r6.0<0;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LTap
(W)     sync.nop null {A@1}
LAnyOut:
(W)     sel (8|M0) (ge)f0.0 r82.0<1>:f r56.0<1;1,0>:f -105.0:f
(W)     sel (8|M0) (ge)f0.0 r85.0<1>:f r57.0<1;1,0>:f -105.0:f
(W)     sel (8|M0) (ge)f0.0 r88.0<1>:f r58.0<1;1,0>:f -105.0:f
(W)     sel (8|M0) (ge)f0.0 r91.0<1>:f r59.0<1;1,0>:f -105.0:f
(W)     sel (8|M0) (ge)f0.0 r94.0<1>:f r60.0<1;1,0>:f -105.0:f
(W)     sel (8|M0) (ge)f0.0 r97.0<1>:f r61.0<1;1,0>:f -105.0:f
(W)     sel (8|M0) (ge)f0.0 r100.0<1>:f r62.0<1;1,0>:f -105.0:f
(W)     sel (8|M0) (ge)f0.0 r103.0<1>:f r63.0<1;1,0>:f -105.0:f
(W)     mul (8|M0) r81.0<1>:f r82.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r84.0<1>:f r85.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r87.0<1>:f r88.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r90.0<1>:f r91.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r93.0<1>:f r94.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r96.0<1>:f r97.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r99.0<1>:f r100.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     mul (8|M0) r102.0<1>:f r103.0<1;1,0>:f -1.442695e+00:f {F@7}
(W)     rndz (8|M0) r80.0<1>:f r81.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r83.0<1>:f r84.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r86.0<1>:f r87.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r89.0<1>:f r90.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r92.0<1>:f r93.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r95.0<1>:f r96.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r98.0<1>:f r99.0<1;1,0>:f {F@7}
(W)     rndz (8|M0) r101.0<1>:f r102.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r81.0<1>:f -r82.0<1;0>:f r80.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r84.0<1>:f -r85.0<1;0>:f r83.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r87.0<1>:f -r88.0<1;0>:f r86.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r90.0<1>:f -r91.0<1;0>:f r89.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r93.0<1>:f -r94.0<1;0>:f r92.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r96.0<1>:f -r97.0<1;0>:f r95.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r99.0<1>:f -r100.0<1;0>:f r98.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r102.0<1>:f -r103.0<1;0>:f r101.0<1;0>:f r13.0<0>:f {F@7}
(W)     mad (8|M0) r81.0<1>:f r81.0<1;0>:f r80.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r83.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r86.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r89.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r92.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r96.0<1>:f r96.0<1;0>:f r95.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r99.0<1>:f r99.0<1;0>:f r98.0<1;0>:f r13.1<0>:f {F@7}
(W)     mad (8|M0) r102.0<1>:f r102.0<1;0>:f r101.0<1;0>:f r13.1<0>:f {F@7}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f 1.442695e+00:f {F@7}
(W)     math.exp (8|M0) r80.0<1>:f r80.0<1;1,0>:f {$12}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r81.0<1>:f r81.0<1;1,0>:f {$13}
(W)     math.exp (8|M0) r83.0<1>:f r83.0<1;1,0>:f {$14}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$15}
(W)     math.exp (8|M0) r86.0<1>:f r86.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$1}
(W)     math.exp (8|M0) r89.0<1>:f r89.0<1;1,0>:f {$2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r90.0<1>:f r90.0<1;1,0>:f {$3}
(W)     math.exp (8|M0) r92.0<1>:f r92.0<1;1,0>:f {$4}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r93.0<1>:f r93.0<1;1,0>:f {$5}
(W)     math.exp (8|M0) r95.0<1>:f r95.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r96.0<1>:f r96.0<1;1,0>:f {$7}
(W)     math.exp (8|M0) r98.0<1>:f r98.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r99.0<1>:f r99.0<1;1,0>:f {$9}
(W)     math.exp (8|M0) r101.0<1>:f r101.0<1;1,0>:f {$10}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r102.0<1>:f r102.0<1;1,0>:f {$11}
(W)     sync.nop null {$12.dst}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r80.0<1;1,0>:f {$13.dst}
(W)     sync.nop null {$14.dst}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r83.0<1;1,0>:f {$15.dst}
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r86.0<1;1,0>:f {$1.dst}
(W)     sync.nop null {$2.dst}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r89.0<1;1,0>:f {$3.dst}
(W)     sync.nop null {$4.dst}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r92.0<1;1,0>:f {$5.dst}
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r95.0<1;1,0>:f {$7.dst}
(W)     sync.nop null {$8.dst}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r98.0<1;1,0>:f {$9.dst}
(W)     sync.nop null {$10.dst}
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f r101.0<1;1,0>:f {$11.dst}
(W)     add (8|M0) r81.0<1>:f r81.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r84.0<1>:f r84.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r87.0<1>:f r87.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r90.0<1>:f r90.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r93.0<1>:f r93.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r99.0<1>:f r99.0<1;1,0>:f 1.0:f {F@7}
(W)     add (8|M0) r102.0<1>:f r102.0<1;1,0>:f 1.0:f {F@7}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r81.0<1>:f r81.0<1;1,0>:f {$12}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r84.0<1>:f r84.0<1;1,0>:f {$13}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r87.0<1>:f r87.0<1;1,0>:f {$14}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r90.0<1>:f r90.0<1;1,0>:f {$15}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r93.0<1>:f r93.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r96.0<1>:f r96.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r99.0<1>:f r99.0<1;1,0>:f {$2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r102.0<1>:f r102.0<1;1,0>:f {$3}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r56.0<1;1,0>:f {$12.dst}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r57.0<1;1,0>:f {$13.dst}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r58.0<1;1,0>:f {$14.dst}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r59.0<1;1,0>:f {$15.dst}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r60.0<1;1,0>:f {$0.dst}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r61.0<1;1,0>:f {$1.dst}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r62.0<1;1,0>:f {$2.dst}
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f r63.0<1;1,0>:f {$3.dst}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f 0x2F800000:f {F@7}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r56.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r81.0<1>:f r56.0<1;1,0>:f r81.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r57.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r84.0<1>:f r57.0<1;1,0>:f r84.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r58.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r87.0<1>:f r58.0<1;1,0>:f r87.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r59.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r90.0<1>:f r59.0<1;1,0>:f r90.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r60.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r93.0<1>:f r60.0<1;1,0>:f r93.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r61.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r96.0<1>:f r61.0<1;1,0>:f r96.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r62.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r99.0<1>:f r62.0<1;1,0>:f r99.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r63.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r102.0<1>:f r63.0<1;1,0>:f r102.0<1;1,0>:f {F@1}
(W)     add (8|M0) r64.0<1>:f r64.0<1;1,0>:f r81.0<1;1,0>:f
(W)     add (8|M0) r65.0<1>:f r65.0<1;1,0>:f r84.0<1;1,0>:f
(W)     add (8|M0) r66.0<1>:f r66.0<1;1,0>:f r87.0<1;1,0>:f
(W)     add (8|M0) r67.0<1>:f r67.0<1;1,0>:f r90.0<1;1,0>:f {F@7}
(W)     add (8|M0) r68.0<1>:f r68.0<1;1,0>:f r93.0<1;1,0>:f {F@7}
(W)     add (8|M0) r69.0<1>:f r69.0<1;1,0>:f r96.0<1;1,0>:f {F@7}
(W)     add (8|M0) r70.0<1>:f r70.0<1;1,0>:f r99.0<1;1,0>:f {F@7}
(W)     add (8|M0) r71.0<1>:f r71.0<1;1,0>:f r102.0<1;1,0>:f {F@7}
(W)     add (8|M0) r72.0<1>:f r72.0<1;1,0>:f r64.0<1;1,0>:f {F@7}
(W)     add (8|M0) r73.0<1>:f r73.0<1;1,0>:f r65.0<1;1,0>:f {F@7}
(W)     add (8|M0) r74.0<1>:f r74.0<1;1,0>:f r66.0<1;1,0>:f {F@7}
(W)     add (8|M0) r75.0<1>:f r75.0<1;1,0>:f r67.0<1;1,0>:f {F@7}
(W)     add (8|M0) r76.0<1>:f r76.0<1;1,0>:f r68.0<1;1,0>:f {F@7}
(W)     add (8|M0) r77.0<1>:f r77.0<1;1,0>:f r69.0<1;1,0>:f {F@7}
(W)     add (8|M0) r78.0<1>:f r78.0<1;1,0>:f r70.0<1;1,0>:f {F@7}
(W)     add (8|M0) r79.0<1>:f r79.0<1;1,0>:f r71.0<1;1,0>:f {F@7}
(W)     send.ugm (1|M0) null r20 r72:8 0x0 0x0200F584 {A@1,$4} // store.ugm.d32x64t.a64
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
