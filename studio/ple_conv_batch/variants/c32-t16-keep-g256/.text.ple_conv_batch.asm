// ple_conv_batch c32-t16-keep-g256: every input row is loaded once and stays in registers (dilation 3); a shorter rest takes one token at a time.
// residual[t][c] += gated[t][c] + silu(w[c][3] * x[t][c] + w[c][0] * x[t-3d][c] + w[c][1] * x[t-2d][c] + w[c][2] * x[t-d][c]); x is normed, before it history.
// SIMD8, 32 channels and 16 tokens a thread: grid (channels / 256, tokens / 16 rounded up), group 64. channels: a multiple of 256.
// Other tap counts take the slower path LAny.
L0:
(W)     mov (8|M0) r255.0<1>:ud 0x0:ud
(W)     and (1|M0) r255.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r255 null:0 0x0 0x021842FD {A@1,$0} // the arguments past the first 32 bytes
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     sync.nop null {A@1}
(W)     sync.nop null {$0.dst}
(W)     and (1|M0) r3.5<1>:ud r0.2<0;1,0>:ud 0xFF:ud
(W)     mul (1|M0) r3.3<1>:ud r0.1<0;1,0>:ud 8:uw {I@1}
(W)     add (1|M0) r3.3<1>:ud r3.3<0;1,0>:ud r3.5<0;1,0>:ud {I@1}
(W)     shl (1|M0) r3.3<1>:ud r3.3<0;1,0>:ud 5:w {I@1}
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
(W)     mov (4|M0) r144.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r144.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r145.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r145.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r24 r144 null:0 0x0 0x04403580 {A@1,$1} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x80:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r146.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r146.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r147.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r147.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r28 r146 null:0 0x0 0x04403580 {A@1,$2} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x100:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r148.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r148.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r149.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r149.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r32 r148 null:0 0x0 0x04403580 {A@1,$3} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x180:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r150.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r150.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r151.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r151.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r36 r150 null:0 0x0 0x04403580 {A@1,$4} // load.ugm.d32x4.a64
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
(W)     mov (4|M0) r162.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r162.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r163.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r163.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     mov (2|M0) r156.0<1>:ud r162.0<1;1,0>:ud {I@3}
(W)     send.ugm (1|M0) r40 r156 null:0 0x0 0x0240E580 {A@1,$5} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r157.0<1>:ud r162.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r44 r157 null:0 0x0 0x0240E580 {A@1,$6} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r158.0<1>:ud r162.4<1;1,0>:ud {I@5}
(W)     send.ugm (1|M0) r48 r158 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r159.0<1>:ud r162.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r52 r159 null:0 0x0 0x0240E580 {A@1,$8} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r160.0<1>:ud r163.0<1;1,0>:ud {I@5}
(W)     send.ugm (1|M0) r56 r160 null:0 0x0 0x0240E580 {A@1,$9} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r161.0<1>:ud r163.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r60 r161 null:0 0x0 0x0240E580 {A@1,$10} // load.ugm.d32x32t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r156.0<1>:ud r163.4<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r64 r156 null:0 0x0 0x0240E580 {A@1,$11} // load.ugm.d32x32t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r157.0<1>:ud r163.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r68 r157 null:0 0x0 0x0240E580 {A@1,$12} // load.ugm.d32x32t.a64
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
(W)     mov (4|M0) r162.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r162.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r158.0<1>:ud r162.0<1;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r72 r158 null:0 0x0 0x0240E580 {A@1,$13} // load.ugm.d32x32t.a64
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
(W)     mov (4|M0) r162.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r162.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r163.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r163.1<2>:ud r15.4<1;1,0>:ud {I@1}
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
(W)     mov (4|M0) r166.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r166.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r167.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r167.1<2>:ud r15.4<1;1,0>:ud {I@1}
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
(W)     mov (4|M0) r170.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r170.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r171.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r171.1<2>:ud r15.4<1;1,0>:ud {I@1}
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
(W)     mov (4|M0) r164.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r164.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r165.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r165.1<2>:ud r15.4<1;1,0>:ud {I@1}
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
(W)     mov (4|M0) r168.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r168.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r169.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r169.1<2>:ud r15.4<1;1,0>:ud {I@1}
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
(W)     mov (4|M0) r172.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r172.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r173.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r173.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     mov (2|M0) r159.0<1>:ud r162.0<1;1,0>:ud {$8.src}
(W)     send.ugm (1|M0) r76 r159 null:0 0x0 0x0240E580 {A@1,$14} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r160.0<1>:ud r162.2<1;1,0>:ud {$9.src}
(W)     send.ugm (1|M0) r80 r160 null:0 0x0 0x0240E580 {A@1,$15} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r161.0<1>:ud r162.4<1;1,0>:ud {$10.src}
(W)     send.ugm (1|M0) r84 r161 null:0 0x0 0x0240E580 {A@1,$0} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r156.0<1>:ud r162.6<1;1,0>:ud {$11.src}
(W)     sync.nop null {$1.dst}
(W)     send.ugm (1|M0) r88 r156 null:0 0x0 0x0240E580 {A@1,$1} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r157.0<1>:ud r163.0<1;1,0>:ud {$12.src}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r92 r157 null:0 0x0 0x0240E580 {A@1,$2} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r158.0<1>:ud r163.2<1;1,0>:ud {$13.src}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r96 r158 null:0 0x0 0x0240E580 {A@1,$3} // load.ugm.d32x32t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r159.0<1>:ud r163.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) r100 r159 null:0 0x0 0x0240E580 {A@1,$4} // load.ugm.d32x32t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r160.0<1>:ud r163.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) r104 r160 null:0 0x0 0x0240E580 {A@1,$5} // load.ugm.d32x32t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r161.0<1>:ud r164.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) r108 r161 null:0 0x0 0x0240E580 {A@1,$6} // load.ugm.d32x32t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r156.0<1>:ud r164.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) r112 r156 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r157.0<1>:ud r164.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r116 r157 null:0 0x0 0x0240E580 {A@1,$8} // load.ugm.d32x32t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r158.0<1>:ud r164.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) r120 r158 null:0 0x0 0x0240E580 {A@1,$9} // load.ugm.d32x32t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r159.0<1>:ud r165.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) r124 r159 null:0 0x0 0x0240E580 {A@1,$10} // load.ugm.d32x32t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r160.0<1>:ud r165.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) r128 r160 null:0 0x0 0x0240E580 {A@1,$11} // load.ugm.d32x32t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r161.0<1>:ud r165.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r132 r161 null:0 0x0 0x0240E580 {A@1,$12} // load.ugm.d32x32t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r156.0<1>:ud r165.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) r136 r156 null:0 0x0 0x0240E580 {A@1,$13} // load.ugm.d32x32t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r157.0<1>:ud r166.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r174 r157 null:0 0x0 0x0240E580 {A@1,$14} // load.ugm.d32x32t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r158.0<1>:ud r170.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) r178 r158 null:0 0x0 0x0240E580 {A@1,$15} // load.ugm.d32x32t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r159.0<1>:ud r166.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r182 r159 null:0 0x0 0x0240E580 {A@1,$0} // load.ugm.d32x32t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r160.0<1>:ud r170.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$1.dst}
(W)     send.ugm (1|M0) r186 r160 null:0 0x0 0x0240E580 {A@1,$1} // load.ugm.d32x32t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r161.0<1>:ud r166.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r190 r161 null:0 0x0 0x0240E580 {A@1,$2} // load.ugm.d32x32t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r156.0<1>:ud r170.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r194 r156 null:0 0x0 0x0240E580 {A@1,$3} // load.ugm.d32x32t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r157.0<1>:ud r166.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) r198 r157 null:0 0x0 0x0240E580 {A@1,$4} // load.ugm.d32x32t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r158.0<1>:ud r170.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) r202 r158 null:0 0x0 0x0240E580 {A@1,$5} // load.ugm.d32x32t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r159.0<1>:ud r167.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) r206 r159 null:0 0x0 0x0240E580 {A@1,$6} // load.ugm.d32x32t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r160.0<1>:ud r171.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) r210 r160 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r161.0<1>:ud r167.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r214 r161 null:0 0x0 0x0240E580 {A@1,$8} // load.ugm.d32x32t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r156.0<1>:ud r171.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) r218 r156 null:0 0x0 0x0240E580 {A@1,$9} // load.ugm.d32x32t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r157.0<1>:ud r167.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) r222 r157 null:0 0x0 0x0240E580 {A@1,$10} // load.ugm.d32x32t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r158.0<1>:ud r171.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) r226 r158 null:0 0x0 0x0240E580 {A@1,$11} // load.ugm.d32x32t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r159.0<1>:ud r167.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r230 r159 null:0 0x0 0x0240E580 {A@1,$12} // load.ugm.d32x32t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r160.0<1>:ud r171.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) r234 r160 null:0 0x0 0x0240E580 {A@1,$13} // load.ugm.d32x32t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r161.0<1>:ud r168.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r238 r161 null:0 0x0 0x0240E580 {A@1,$14} // load.ugm.d32x32t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r156.0<1>:ud r172.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) r242 r156 null:0 0x0 0x0240E580 {A@1,$15} // load.ugm.d32x32t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r157.0<1>:ud r168.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r246 r157 null:0 0x0 0x0240E580 {A@1,$0} // load.ugm.d32x32t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r158.0<1>:ud r172.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$1.dst}
(W)     send.ugm (1|M0) r250 r158 null:0 0x0 0x0240E580 {A@1,$1} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r76.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r77.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r78.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r79.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r40.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r41.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r42.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r43.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r52.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r53.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r54.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r55.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r64.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r65.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r66.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r67.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     sync.nop null {$2.dst}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$2}
(W)     sync.nop null {$3.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$3}
(W)     sync.nop null {$4.dst}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$4}
(W)     sync.nop null {$5.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$5}
(W)     sync.nop null {$6.dst}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$6}
(W)     sync.nop null {$7.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$7}
(W)     sync.nop null {$8.dst}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$8}
(W)     sync.nop null {$9.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$9}
(W)     sync.nop null {$2.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$3.dst}
(W)     sync.nop null {$4.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$5.dst}
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$7.dst}
(W)     sync.nop null {$8.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$9.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {$10.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$10}
(W)     sync.nop null {$11.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$11}
(W)     sync.nop null {$12.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$12}
(W)     sync.nop null {$13.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$13}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$10.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$11.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$12.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$13.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r174.0<1>:f r174.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r175.0<1>:f r175.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r176.0<1>:f r176.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r177.0<1>:f r177.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r178.0<1>:f r178.0<1;1,0>:f r174.0<1;1,0>:f {F@4}
(W)     add (8|M0) r179.0<1>:f r179.0<1;1,0>:f r175.0<1;1,0>:f {F@4}
(W)     add (8|M0) r180.0<1>:f r180.0<1;1,0>:f r176.0<1;1,0>:f {F@4}
(W)     add (8|M0) r181.0<1>:f r181.0<1;1,0>:f r177.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r159.0<1>:ud r170.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) null r159 r178:4 0x0 0x0200E584 {A@1,$14} // store.ugm.d32x32t.a64
(W)     mov (2|M0) r160.0<1>:ud r168.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) r174 r160 null:0 0x0 0x0240E580 {A@1,$15} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r161.0<1>:ud r172.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$14.src}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r178 r161 null:0 0x0 0x0240E580 {A@1,$0} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r80.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r81.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r82.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r83.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r44.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r45.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r46.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r47.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r56.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r57.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r58.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r59.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r68.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r69.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r70.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r71.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     sync.nop null {$1.dst}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$2}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$4}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$6}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$8}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$2.dst}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$4.dst}
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$6.dst}
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$8.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$9}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$10}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$11}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$12}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$10.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$11.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$12.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r182.0<1>:f r182.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r183.0<1>:f r183.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r184.0<1>:f r184.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r185.0<1>:f r185.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r186.0<1>:f r186.0<1;1,0>:f r182.0<1;1,0>:f {F@4}
(W)     add (8|M0) r187.0<1>:f r187.0<1;1,0>:f r183.0<1;1,0>:f {F@4}
(W)     add (8|M0) r188.0<1>:f r188.0<1;1,0>:f r184.0<1;1,0>:f {F@4}
(W)     add (8|M0) r189.0<1>:f r189.0<1;1,0>:f r185.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r156.0<1>:ud r170.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r156 r186:4 0x0 0x0200E584 {A@1,$13} // store.ugm.d32x32t.a64
(W)     mov (2|M0) r157.0<1>:ud r168.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r182 r157 null:0 0x0 0x0240E580 {A@1,$14} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r158.0<1>:ud r172.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$13.src}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) r186 r158 null:0 0x0 0x0240E580 {A@1,$15} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r84.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r85.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r86.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r87.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r48.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r49.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r50.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r51.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r60.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r61.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r62.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r63.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r72.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r73.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r74.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r75.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     sync.nop null {$0.dst}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$1}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$3}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$4}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$5}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$7}
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$1.dst}
(W)     sync.nop null {$2.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$3.dst}
(W)     sync.nop null {$4.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$5.dst}
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$7.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$9}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$10}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$11}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$8.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$10.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$11.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r190.0<1>:f r190.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r191.0<1>:f r191.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r192.0<1>:f r192.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r193.0<1>:f r193.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r194.0<1>:f r194.0<1;1,0>:f r190.0<1;1,0>:f {F@4}
(W)     add (8|M0) r195.0<1>:f r195.0<1;1,0>:f r191.0<1;1,0>:f {F@4}
(W)     add (8|M0) r196.0<1>:f r196.0<1;1,0>:f r192.0<1;1,0>:f {F@4}
(W)     add (8|M0) r197.0<1>:f r197.0<1;1,0>:f r193.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r159.0<1>:ud r170.4<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r159 r194:4 0x0 0x0200E584 {A@1,$12} // store.ugm.d32x32t.a64
(W)     mov (2|M0) r160.0<1>:ud r169.0<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r190 r160 null:0 0x0 0x0240E580 {A@1,$13} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r161.0<1>:ud r173.0<1;1,0>:ud {I@6}
(W)     sync.nop null {$12.src}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r194 r161 null:0 0x0 0x0240E580 {A@1,$14} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r88.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r89.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r90.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r91.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r52.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r53.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r54.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r55.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r64.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r65.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r66.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r67.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r76.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r77.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r78.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r79.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     sync.nop null {$15.dst}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$15}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$0}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$2}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$4}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$6}
(W)     sync.nop null {$15.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$0.dst}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$2.dst}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$4.dst}
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$6.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$9}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$10}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$7.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$8.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$10.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r198.0<1>:f r198.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r199.0<1>:f r199.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r200.0<1>:f r200.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r201.0<1>:f r201.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r202.0<1>:f r202.0<1;1,0>:f r198.0<1;1,0>:f {F@4}
(W)     add (8|M0) r203.0<1>:f r203.0<1;1,0>:f r199.0<1;1,0>:f {F@4}
(W)     add (8|M0) r204.0<1>:f r204.0<1;1,0>:f r200.0<1;1,0>:f {F@4}
(W)     add (8|M0) r205.0<1>:f r205.0<1;1,0>:f r201.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r156.0<1>:ud r170.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r156 r202:4 0x0 0x0200E584 {A@1,$11} // store.ugm.d32x32t.a64
(W)     mov (2|M0) r157.0<1>:ud r169.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r198 r157 null:0 0x0 0x0240E580 {A@1,$12} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r158.0<1>:ud r173.2<1;1,0>:ud {I@6}
(W)     sync.nop null {$11.src}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) r202 r158 null:0 0x0 0x0240E580 {A@1,$13} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r92.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r93.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r94.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r95.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r56.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r57.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r58.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r59.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r68.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r69.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r70.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r71.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r80.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r81.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r82.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r83.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     sync.nop null {$14.dst}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$14}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$15}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$1}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$3}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$4}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$5}
(W)     sync.nop null {$14.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$15.dst}
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$1.dst}
(W)     sync.nop null {$2.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$3.dst}
(W)     sync.nop null {$4.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$5.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$9}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$6.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$7.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$8.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r206.0<1>:f r206.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r207.0<1>:f r207.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r208.0<1>:f r208.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r209.0<1>:f r209.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r210.0<1>:f r210.0<1;1,0>:f r206.0<1;1,0>:f {F@4}
(W)     add (8|M0) r211.0<1>:f r211.0<1;1,0>:f r207.0<1;1,0>:f {F@4}
(W)     add (8|M0) r212.0<1>:f r212.0<1;1,0>:f r208.0<1;1,0>:f {F@4}
(W)     add (8|M0) r213.0<1>:f r213.0<1;1,0>:f r209.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r159.0<1>:ud r171.0<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r159 r210:4 0x0 0x0200E584 {A@1,$10} // store.ugm.d32x32t.a64
(W)     mov (2|M0) r160.0<1>:ud r169.4<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r206 r160 null:0 0x0 0x0240E580 {A@1,$11} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r161.0<1>:ud r173.4<1;1,0>:ud {I@6}
(W)     sync.nop null {$10.src}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r210 r161 null:0 0x0 0x0240E580 {A@1,$12} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r96.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r97.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r98.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r99.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r60.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r61.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r62.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r63.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r72.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r73.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r74.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r75.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r84.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r85.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r86.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r87.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     sync.nop null {$13.dst}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$13}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$14}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$15}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$0}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$2}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$4}
(W)     sync.nop null {$13.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$14.dst}
(W)     sync.nop null {$15.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$0.dst}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$2.dst}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$4.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$8}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$5.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$6.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$7.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$8.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r214.0<1>:f r214.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r215.0<1>:f r215.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r216.0<1>:f r216.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r217.0<1>:f r217.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r218.0<1>:f r218.0<1;1,0>:f r214.0<1;1,0>:f {F@4}
(W)     add (8|M0) r219.0<1>:f r219.0<1;1,0>:f r215.0<1;1,0>:f {F@4}
(W)     add (8|M0) r220.0<1>:f r220.0<1;1,0>:f r216.0<1;1,0>:f {F@4}
(W)     add (8|M0) r221.0<1>:f r221.0<1;1,0>:f r217.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r156.0<1>:ud r171.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r156 r218:4 0x0 0x0200E584 {A@1,$9} // store.ugm.d32x32t.a64
(W)     mov (2|M0) r157.0<1>:ud r169.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r214 r157 null:0 0x0 0x0240E580 {A@1,$10} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r158.0<1>:ud r173.6<1;1,0>:ud {I@6}
(W)     sync.nop null {$9.src}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) r218 r158 null:0 0x0 0x0240E580 {A@1,$11} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r100.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r101.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r102.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r103.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r64.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r65.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r66.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r67.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r76.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r77.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r78.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r79.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r88.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r89.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r90.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r91.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     sync.nop null {$12.dst}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$12}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$13}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$14}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$15}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$1}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$3}
(W)     sync.nop null {$12.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$13.dst}
(W)     sync.nop null {$14.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$15.dst}
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$1.dst}
(W)     sync.nop null {$2.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$3.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$7}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$4.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$5.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$6.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$7.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r222.0<1>:f r222.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r223.0<1>:f r223.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r224.0<1>:f r224.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r225.0<1>:f r225.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r226.0<1>:f r226.0<1;1,0>:f r222.0<1;1,0>:f {F@4}
(W)     add (8|M0) r227.0<1>:f r227.0<1;1,0>:f r223.0<1;1,0>:f {F@4}
(W)     add (8|M0) r228.0<1>:f r228.0<1;1,0>:f r224.0<1;1,0>:f {F@4}
(W)     add (8|M0) r229.0<1>:f r229.0<1;1,0>:f r225.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r159.0<1>:ud r171.4<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r159 r226:4 0x0 0x0200E584 {A@1,$8} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r104.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r105.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r106.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r107.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r68.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r69.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r70.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r71.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r80.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r81.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r82.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r83.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r92.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r93.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r94.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r95.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$9}
(W)     sync.nop null {$10.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$10}
(W)     sync.nop null {$11.dst}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$11}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$12}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$13}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$14}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$15}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$0}
(W)     sync.nop null {$9.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$10.dst}
(W)     sync.nop null {$11.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$12.dst}
(W)     sync.nop null {$13.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$14.dst}
(W)     sync.nop null {$15.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$0.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$1.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$2.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$3.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$4.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r230.0<1>:f r230.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r231.0<1>:f r231.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r232.0<1>:f r232.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r233.0<1>:f r233.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r234.0<1>:f r234.0<1;1,0>:f r230.0<1;1,0>:f {F@4}
(W)     add (8|M0) r235.0<1>:f r235.0<1;1,0>:f r231.0<1;1,0>:f {F@4}
(W)     add (8|M0) r236.0<1>:f r236.0<1;1,0>:f r232.0<1;1,0>:f {F@4}
(W)     add (8|M0) r237.0<1>:f r237.0<1;1,0>:f r233.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r160.0<1>:ud r171.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r160 r234:4 0x0 0x0200E584 {A@1,$5} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r108.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r109.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r110.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r111.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r72.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r73.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r74.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r75.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r84.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r85.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r86.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r87.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r96.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r97.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r98.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r99.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$7}
(W)     sync.nop null {$8.src}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$9}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$10}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$11}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$12}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$13}
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$7.dst}
(W)     sync.nop null {$8.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$9.dst}
(W)     sync.nop null {$10.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$11.dst}
(W)     sync.nop null {$12.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$13.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$14}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$15}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$1}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$14.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$15.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$0.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$1.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r238.0<1>:f r238.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r240.0<1>:f r240.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r241.0<1>:f r241.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r242.0<1>:f r242.0<1;1,0>:f r238.0<1;1,0>:f {F@4}
(W)     add (8|M0) r243.0<1>:f r243.0<1;1,0>:f r239.0<1;1,0>:f {F@4}
(W)     add (8|M0) r244.0<1>:f r244.0<1;1,0>:f r240.0<1;1,0>:f {F@4}
(W)     add (8|M0) r245.0<1>:f r245.0<1;1,0>:f r241.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r161.0<1>:ud r172.0<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r161 r242:4 0x0 0x0200E584 {A@1,$2} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r112.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r113.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r114.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r115.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r76.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r77.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r78.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r79.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r88.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r89.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r90.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r91.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r100.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r101.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r102.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r103.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$4}
(W)     sync.nop null {$5.src}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$6}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$8}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$9}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$10}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$4.dst}
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$6.dst}
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$8.dst}
(W)     sync.nop null {$9.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$10.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$11}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$12}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$13}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$14}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$11.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$12.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$13.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$14.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r246.0<1>:f r246.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r247.0<1>:f r247.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r248.0<1>:f r248.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r249.0<1>:f r249.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r250.0<1>:f r250.0<1;1,0>:f r246.0<1;1,0>:f {F@4}
(W)     add (8|M0) r251.0<1>:f r251.0<1;1,0>:f r247.0<1;1,0>:f {F@4}
(W)     add (8|M0) r252.0<1>:f r252.0<1;1,0>:f r248.0<1;1,0>:f {F@4}
(W)     add (8|M0) r253.0<1>:f r253.0<1;1,0>:f r249.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r156.0<1>:ud r172.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r156 r250:4 0x0 0x0200E584 {A@1,$15} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r116.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r117.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r118.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r119.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r80.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r81.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r82.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r83.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r92.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r93.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r94.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r95.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r104.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r105.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r106.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r107.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$1}
(W)     sync.nop null {$2.src}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$2}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$3}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$4}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$5}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$7}
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$1.dst}
(W)     sync.nop null {$2.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$3.dst}
(W)     sync.nop null {$4.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$5.dst}
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$7.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$9}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$10}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$11}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$8.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$10.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$11.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r174.0<1>:f r174.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r175.0<1>:f r175.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r176.0<1>:f r176.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r177.0<1>:f r177.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r178.0<1>:f r178.0<1;1,0>:f r174.0<1;1,0>:f {F@4}
(W)     add (8|M0) r179.0<1>:f r179.0<1;1,0>:f r175.0<1;1,0>:f {F@4}
(W)     add (8|M0) r180.0<1>:f r180.0<1;1,0>:f r176.0<1;1,0>:f {F@4}
(W)     add (8|M0) r181.0<1>:f r181.0<1;1,0>:f r177.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r157.0<1>:ud r172.4<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r157 r178:4 0x0 0x0200E584 {A@1,$12} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r120.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r121.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r122.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r123.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r84.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r85.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r86.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r87.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r96.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r97.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r98.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r99.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r108.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r109.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r110.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r111.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$13}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$14}
(W)     sync.nop null {$15.src}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$15}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$0}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$2}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$4}
(W)     sync.nop null {$13.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$14.dst}
(W)     sync.nop null {$15.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$0.dst}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$2.dst}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$4.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$8}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$5.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$6.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$7.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$8.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r182.0<1>:f r182.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r183.0<1>:f r183.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r184.0<1>:f r184.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r185.0<1>:f r185.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r186.0<1>:f r186.0<1;1,0>:f r182.0<1;1,0>:f {F@4}
(W)     add (8|M0) r187.0<1>:f r187.0<1;1,0>:f r183.0<1;1,0>:f {F@4}
(W)     add (8|M0) r188.0<1>:f r188.0<1;1,0>:f r184.0<1;1,0>:f {F@4}
(W)     add (8|M0) r189.0<1>:f r189.0<1;1,0>:f r185.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r158.0<1>:ud r172.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r158 r186:4 0x0 0x0200E584 {A@1,$9} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r124.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r125.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r126.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r127.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r88.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r89.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r90.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r91.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r100.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r101.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r102.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r103.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r112.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r113.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r114.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r115.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$10}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$11}
(W)     sync.nop null {$12.src}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$12}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$13}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$14}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$15}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$1}
(W)     sync.nop null {$10.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$11.dst}
(W)     sync.nop null {$12.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$13.dst}
(W)     sync.nop null {$14.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$15.dst}
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$1.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$2}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$5}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$2.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$3.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$4.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$5.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r190.0<1>:f r190.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r191.0<1>:f r191.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r192.0<1>:f r192.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r193.0<1>:f r193.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r194.0<1>:f r194.0<1;1,0>:f r190.0<1;1,0>:f {F@4}
(W)     add (8|M0) r195.0<1>:f r195.0<1;1,0>:f r191.0<1;1,0>:f {F@4}
(W)     add (8|M0) r196.0<1>:f r196.0<1;1,0>:f r192.0<1;1,0>:f {F@4}
(W)     add (8|M0) r197.0<1>:f r197.0<1;1,0>:f r193.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r159.0<1>:ud r173.0<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r159 r194:4 0x0 0x0200E584 {A@1,$6} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r128.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r129.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r130.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r131.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r92.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r93.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r94.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r95.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r104.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r105.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r106.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r107.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r116.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r117.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r118.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r119.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$8}
(W)     sync.nop null {$9.src}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$9}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$10}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$11}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$12}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$13}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$14}
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$8.dst}
(W)     sync.nop null {$9.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$10.dst}
(W)     sync.nop null {$11.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$12.dst}
(W)     sync.nop null {$13.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$14.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$15}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$2}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$15.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$0.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$1.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$2.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r198.0<1>:f r198.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r199.0<1>:f r199.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r200.0<1>:f r200.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r201.0<1>:f r201.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r202.0<1>:f r202.0<1;1,0>:f r198.0<1;1,0>:f {F@4}
(W)     add (8|M0) r203.0<1>:f r203.0<1;1,0>:f r199.0<1;1,0>:f {F@4}
(W)     add (8|M0) r204.0<1>:f r204.0<1;1,0>:f r200.0<1;1,0>:f {F@4}
(W)     add (8|M0) r205.0<1>:f r205.0<1;1,0>:f r201.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r160.0<1>:ud r173.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r160 r202:4 0x0 0x0200E584 {A@1,$3} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r132.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r133.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r134.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r135.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r96.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r97.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r98.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r99.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r108.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r109.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r110.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r111.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r120.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r121.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r122.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r123.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$4}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$5}
(W)     sync.nop null {$6.src}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$6}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$7}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$9}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$10}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$11}
(W)     sync.nop null {$4.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$5.dst}
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$7.dst}
(W)     sync.nop null {$8.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$9.dst}
(W)     sync.nop null {$10.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$11.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$12}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$13}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$14}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$15}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$12.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$13.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$14.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$15.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r206.0<1>:f r206.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r207.0<1>:f r207.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r208.0<1>:f r208.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r209.0<1>:f r209.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r210.0<1>:f r210.0<1;1,0>:f r206.0<1;1,0>:f {F@4}
(W)     add (8|M0) r211.0<1>:f r211.0<1;1,0>:f r207.0<1;1,0>:f {F@4}
(W)     add (8|M0) r212.0<1>:f r212.0<1;1,0>:f r208.0<1;1,0>:f {F@4}
(W)     add (8|M0) r213.0<1>:f r213.0<1;1,0>:f r209.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r161.0<1>:ud r173.4<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r161 r210:4 0x0 0x0200E584 {A@1,$0} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r140.0<1>:f r27.0<1;1,0>:f r136.0<1;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r31.0<1;1,0>:f r137.0<1;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r35.0<1;1,0>:f r138.0<1;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r39.0<1;1,0>:f r139.0<1;1,0>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r100.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r101.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r102.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r103.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r112.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r113.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r114.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r115.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r124.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r125.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r126.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r127.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r146.0<1>:f r140.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r149.0<1>:f r141.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r152.0<1>:f r142.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r155.0<1>:f r143.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r152.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r155.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r144.0<1>:f r145.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r147.0<1>:f r148.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r150.0<1>:f r151.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r153.0<1>:f r154.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f -r146.0<1;0>:f r144.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f -r149.0<1;0>:f r147.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f -r152.0<1;0>:f r150.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f -r155.0<1;0>:f r153.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r144.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r147.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r150.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r153.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     math.exp (8|M0) r144.0<1>:f r144.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$2}
(W)     sync.nop null {$3.src}
(W)     math.exp (8|M0) r147.0<1>:f r147.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$4}
(W)     math.exp (8|M0) r150.0<1>:f r150.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$6}
(W)     math.exp (8|M0) r153.0<1>:f r153.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$8}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r144.0<1;1,0>:f {$2.dst}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r147.0<1;1,0>:f {$4.dst}
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r150.0<1;1,0>:f {$6.dst}
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r153.0<1;1,0>:f {$8.dst}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r145.0<1>:f r145.0<1;1,0>:f {$9}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r148.0<1>:f r148.0<1;1,0>:f {$10}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r151.0<1>:f r151.0<1;1,0>:f {$11}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r154.0<1>:f r154.0<1;1,0>:f {$12}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r140.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r141.0<1;1,0>:f {$10.dst}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r142.0<1;1,0>:f {$11.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r143.0<1;1,0>:f {$12.dst}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r140.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r145.0<1>:f r140.0<1;1,0>:f r145.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r141.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r148.0<1>:f r141.0<1;1,0>:f r148.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r142.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r151.0<1>:f r142.0<1;1,0>:f r151.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r143.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r154.0<1>:f r143.0<1;1,0>:f r154.0<1;1,0>:f {F@1}
(W)     add (8|M0) r214.0<1>:f r214.0<1;1,0>:f r145.0<1;1,0>:f {F@7}
(W)     add (8|M0) r215.0<1>:f r215.0<1;1,0>:f r148.0<1;1,0>:f {F@6}
(W)     add (8|M0) r216.0<1>:f r216.0<1;1,0>:f r151.0<1;1,0>:f {F@5}
(W)     add (8|M0) r217.0<1>:f r217.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     add (8|M0) r218.0<1>:f r218.0<1;1,0>:f r214.0<1;1,0>:f {F@4}
(W)     add (8|M0) r219.0<1>:f r219.0<1;1,0>:f r215.0<1;1,0>:f {F@4}
(W)     add (8|M0) r220.0<1>:f r220.0<1;1,0>:f r216.0<1;1,0>:f {F@4}
(W)     add (8|M0) r221.0<1>:f r221.0<1;1,0>:f r217.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r156.0<1>:ud r173.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) null r156 r218:4 0x0 0x0200E584 {A@1,$13} // store.ugm.d32x32t.a64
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
(W)     mov (4|M0) r52.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r52.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r53.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r53.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r24 r52 null:0 0x0 0x04403580 {A@1,$14} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x80:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r54.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r54.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r55.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r55.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r28 r54 null:0 0x0 0x04403580 {A@1,$15} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x100:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r56.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r56.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r57.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r57.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r32 r56 null:0 0x0 0x04403580 {A@1,$0} // load.ugm.d32x4.a64
(W)     add (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 0x180:ud {I@7}
(W)     addc (8|M0) r11.0<1>:ud r15.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r58.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r58.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r59.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r59.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r36 r58 null:0 0x0 0x04403580 {A@1,$1} // load.ugm.d32x4.a64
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
(W)     send.ugm (1|M0) r40 r18 null:0 0x0 0x0240E580 {A@1,$2} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r19.0<1>:ud r16.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r44 r19 null:0 0x0 0x0240E580 {A@1,$3} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r20.0<1>:ud r16.4<1;1,0>:ud {I@5}
(W)     send.ugm (1|M0) r48 r20 null:0 0x0 0x0240E580 {A@1,$4} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r21.0<1>:ud r16.6<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r52 r21 null:0 0x0 0x0240E580 {A@1,$5} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r22.0<1>:ud r17.0<1;1,0>:ud {I@5}
(W)     send.ugm (1|M0) r56 r22 null:0 0x0 0x0240E580 {A@1,$6} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r23.0<1>:ud r17.2<1;1,0>:ud {I@6}
(W)     send.ugm (1|M0) r60 r23 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r40.0<1>:f r27.0<1;1,0>:f r40.0<1;1,0>:f {$2.dst}
(W)     mul (8|M0) r41.0<1>:f r31.0<1;1,0>:f r41.0<1;1,0>:f
(W)     mul (8|M0) r42.0<1>:f r35.0<1;1,0>:f r42.0<1;1,0>:f
(W)     mul (8|M0) r43.0<1>:f r39.0<1;1,0>:f r43.0<1;1,0>:f
(W)     sync.nop null {$5.dst}
(W)     mad (8|M0) r40.0<1>:f r40.0<1;0>:f r52.0<1;0>:f r24.0<1>:f {F@4}
(W)     mad (8|M0) r41.0<1>:f r41.0<1;0>:f r53.0<1;0>:f r28.0<1>:f {F@4}
(W)     mad (8|M0) r42.0<1>:f r42.0<1;0>:f r54.0<1;0>:f r32.0<1>:f {F@4}
(W)     mad (8|M0) r43.0<1>:f r43.0<1;0>:f r55.0<1;0>:f r36.0<1>:f {F@4}
(W)     sync.nop null {$6.dst}
(W)     mad (8|M0) r40.0<1>:f r40.0<1;0>:f r56.0<1;0>:f r25.0<1>:f {F@4}
(W)     mad (8|M0) r41.0<1>:f r41.0<1;0>:f r57.0<1;0>:f r29.0<1>:f {F@4}
(W)     mad (8|M0) r42.0<1>:f r42.0<1;0>:f r58.0<1;0>:f r33.0<1>:f {F@4}
(W)     mad (8|M0) r43.0<1>:f r43.0<1;0>:f r59.0<1;0>:f r37.0<1>:f {F@4}
(W)     sync.nop null {$7.dst}
(W)     mad (8|M0) r40.0<1>:f r40.0<1;0>:f r60.0<1;0>:f r26.0<1>:f {F@4}
(W)     mad (8|M0) r41.0<1>:f r41.0<1;0>:f r61.0<1;0>:f r30.0<1>:f {F@4}
(W)     mad (8|M0) r42.0<1>:f r42.0<1;0>:f r62.0<1;0>:f r34.0<1>:f {F@4}
(W)     mad (8|M0) r43.0<1>:f r43.0<1;0>:f r63.0<1;0>:f r38.0<1>:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r54.0<1>:f r40.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r57.0<1>:f r41.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r60.0<1>:f r42.0<1;1,0>:f -105.0:f {F@4}
(W)     sel (8|M0) (ge)f0.0 r63.0<1>:f r43.0<1;1,0>:f -105.0:f {F@4}
(W)     mul (8|M0) r53.0<1>:f r54.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r56.0<1>:f r57.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r59.0<1>:f r60.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r62.0<1>:f r63.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r52.0<1>:f r53.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r55.0<1>:f r56.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r58.0<1>:f r59.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r61.0<1>:f r62.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r53.0<1>:f -r54.0<1;0>:f r52.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r56.0<1>:f -r57.0<1;0>:f r55.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r59.0<1>:f -r60.0<1;0>:f r58.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r62.0<1>:f -r63.0<1;0>:f r61.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r53.0<1>:f r53.0<1;0>:f r52.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r56.0<1>:f r56.0<1;0>:f r55.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r59.0<1>:f r59.0<1;0>:f r58.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r62.0<1>:f r62.0<1;0>:f r61.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     math.exp (8|M0) r52.0<1>:f r52.0<1;1,0>:f {$8}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r53.0<1>:f r53.0<1;1,0>:f {$9}
(W)     math.exp (8|M0) r55.0<1>:f r55.0<1;1,0>:f {$10}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r56.0<1>:f r56.0<1;1,0>:f {$11}
(W)     math.exp (8|M0) r58.0<1>:f r58.0<1;1,0>:f {$12}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r59.0<1>:f r59.0<1;1,0>:f {$13}
(W)     math.exp (8|M0) r61.0<1>:f r61.0<1;1,0>:f {$14}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r62.0<1>:f r62.0<1;1,0>:f {$15}
(W)     sync.nop null {$8.dst}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r52.0<1;1,0>:f {$9.dst}
(W)     sync.nop null {$10.dst}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r55.0<1;1,0>:f {$11.dst}
(W)     sync.nop null {$12.dst}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r58.0<1;1,0>:f {$13.dst}
(W)     sync.nop null {$14.dst}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r61.0<1;1,0>:f {$15.dst}
(W)     add (8|M0) r53.0<1>:f r53.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r56.0<1>:f r56.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r59.0<1>:f r59.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r62.0<1>:f r62.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r53.0<1>:f r53.0<1;1,0>:f {$0}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r56.0<1>:f r56.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r59.0<1>:f r59.0<1;1,0>:f {$2}
(W)     sync.nop null {$3.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r62.0<1>:f r62.0<1;1,0>:f {$3}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r40.0<1;1,0>:f {$0.dst}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r41.0<1;1,0>:f {$1.dst}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r42.0<1;1,0>:f {$2.dst}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r43.0<1;1,0>:f {$3.dst}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r40.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r53.0<1>:f r40.0<1;1,0>:f r53.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r41.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r56.0<1>:f r41.0<1;1,0>:f r56.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r42.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r59.0<1>:f r42.0<1;1,0>:f r59.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r43.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r62.0<1>:f r43.0<1;1,0>:f r62.0<1;1,0>:f {F@1}
(W)     add (8|M0) r44.0<1>:f r44.0<1;1,0>:f r53.0<1;1,0>:f {F@7}
(W)     add (8|M0) r45.0<1>:f r45.0<1;1,0>:f r56.0<1;1,0>:f {F@6}
(W)     add (8|M0) r46.0<1>:f r46.0<1;1,0>:f r59.0<1;1,0>:f {F@5}
(W)     add (8|M0) r47.0<1>:f r47.0<1;1,0>:f r62.0<1;1,0>:f {F@4}
(W)     sync.nop null {$4.dst}
(W)     add (8|M0) r48.0<1>:f r48.0<1;1,0>:f r44.0<1;1,0>:f {F@4}
(W)     add (8|M0) r49.0<1>:f r49.0<1;1,0>:f r45.0<1;1,0>:f {F@4}
(W)     add (8|M0) r50.0<1>:f r50.0<1;1,0>:f r46.0<1;1,0>:f {F@4}
(W)     add (8|M0) r51.0<1>:f r51.0<1;1,0>:f r47.0<1;1,0>:f {F@4}
(W)     send.ugm (1|M0) null r20 r48:4 0x0 0x0200E584 {A@1,$4} // store.ugm.d32x32t.a64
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
(W)     send.ugm (1|M0) r40 r18 null:0 0x0 0x0240E580 {$5} // load.ugm.d32x32t.a64
(W)     send.ugm (1|M0) r44 r19 null:0 0x0 0x0240E580 {A@7,$6} // load.ugm.d32x32t.a64
(W)     send.ugm (1|M0) r48 r20 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r56.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r56.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r57.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r57.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r52 r56 null:0 0x0 0x04100580 {A@1,$8} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 8:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r58.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r58.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r59.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r59.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r53 r58 null:0 0x0 0x04100580 {A@1,$9} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 16:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r60.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r60.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r61.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r61.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r54 r60 null:0 0x0 0x04100580 {A@1,$10} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 24:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r62.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r62.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r63.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r63.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r55 r62 null:0 0x0 0x04100580 {A@1,$11} // load.ugm.d32.a64
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r40.0<1>:f r52.0<1;1,0>:f r40.0<1;1,0>:f {$8.dst}
(W)     mul (8|M0) r41.0<1>:f r53.0<1;1,0>:f r41.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r42.0<1>:f r54.0<1;1,0>:f r42.0<1;1,0>:f {$10.dst}
(W)     mul (8|M0) r43.0<1>:f r55.0<1;1,0>:f r43.0<1;1,0>:f {$11.dst}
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
(W)     send.ugm (1|M0) r52 r21 null:0 0x0 0x0240E580 {A@1,$12} // load.ugm.d32x32t.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r56.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r56.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r57.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r57.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r64 r56 null:0 0x0 0x04100580 {A@1,$13} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 8:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r58.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r58.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r59.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r59.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r65 r58 null:0 0x0 0x04100580 {A@1,$14} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 16:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r60.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r60.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r61.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r61.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r66 r60 null:0 0x0 0x04100580 {A@1,$15} // load.ugm.d32.a64
(W)     add (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud r3.3<0;1,0>:ud {I@7}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 24:w {I@1}
(W)     mul (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 2:w {I@1}
(W)     addc (8|M0) r11.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r62.0<2>:ud r11.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r62.1<2>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r63.0<2>:ud r11.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r63.1<2>:ud r12.4<1;1,0>:ud {I@1}
(W)     send.ugm (8|M0) r67 r62 null:0 0x0 0x04100580 {A@1,$0} // load.ugm.d32.a64
(W)     sync.nop null {$13.dst}
(W)     mad (8|M0) r40.0<1>:f r40.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {$12.dst}
(W)     mad (8|M0) r41.0<1>:f r41.0<1;0>:f r53.0<1;0>:f r65.0<1>:f {$14.dst}
(W)     mad (8|M0) r42.0<1>:f r42.0<1;0>:f r54.0<1;0>:f r66.0<1>:f {$15.dst}
(W)     mad (8|M0) r43.0<1>:f r43.0<1;0>:f r55.0<1;0>:f r67.0<1>:f {$0.dst}
(W)     add (1|M0) r6.0<1>:d r6.0<0;1,0>:d 1:w
(W)     add (1|M0) r6.1<1>:d r6.1<0;1,0>:d r2.4<0;1,0>:d {I@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r6.0<0;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LTap
(W)     sync.nop null {A@1}
LAnyOut:
(W)     sel (8|M0) (ge)f0.0 r54.0<1>:f r40.0<1;1,0>:f -105.0:f
(W)     sel (8|M0) (ge)f0.0 r57.0<1>:f r41.0<1;1,0>:f -105.0:f
(W)     sel (8|M0) (ge)f0.0 r60.0<1>:f r42.0<1;1,0>:f -105.0:f
(W)     sel (8|M0) (ge)f0.0 r63.0<1>:f r43.0<1;1,0>:f -105.0:f
(W)     mul (8|M0) r53.0<1>:f r54.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r56.0<1>:f r57.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r59.0<1>:f r60.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (8|M0) r62.0<1>:f r63.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     rndz (8|M0) r52.0<1>:f r53.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r55.0<1>:f r56.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r58.0<1>:f r59.0<1;1,0>:f {F@4}
(W)     rndz (8|M0) r61.0<1>:f r62.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r53.0<1>:f -r54.0<1;0>:f r52.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r56.0<1>:f -r57.0<1;0>:f r55.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r59.0<1>:f -r60.0<1;0>:f r58.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r62.0<1>:f -r63.0<1;0>:f r61.0<1;0>:f r13.0<0>:f {F@4}
(W)     mad (8|M0) r53.0<1>:f r53.0<1;0>:f r52.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r56.0<1>:f r56.0<1;0>:f r55.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r59.0<1>:f r59.0<1;0>:f r58.0<1;0>:f r13.1<0>:f {F@4}
(W)     mad (8|M0) r62.0<1>:f r62.0<1;0>:f r61.0<1;0>:f r13.1<0>:f {F@4}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f 1.442695e+00:f {F@4}
(W)     math.exp (8|M0) r52.0<1>:f r52.0<1;1,0>:f {$1}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r53.0<1>:f r53.0<1;1,0>:f {$2}
(W)     math.exp (8|M0) r55.0<1>:f r55.0<1;1,0>:f {$3}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r56.0<1>:f r56.0<1;1,0>:f {$4}
(W)     math.exp (8|M0) r58.0<1>:f r58.0<1;1,0>:f {$5}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r59.0<1>:f r59.0<1;1,0>:f {$6}
(W)     math.exp (8|M0) r61.0<1>:f r61.0<1;1,0>:f {$7}
(W)     sync.nop null {A@1}
(W)     math.exp (8|M0) r62.0<1>:f r62.0<1;1,0>:f {$8}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r52.0<1;1,0>:f {$2.dst}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r55.0<1;1,0>:f {$4.dst}
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r58.0<1;1,0>:f {$6.dst}
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r61.0<1;1,0>:f {$8.dst}
(W)     add (8|M0) r53.0<1>:f r53.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r56.0<1>:f r56.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r59.0<1>:f r59.0<1;1,0>:f 1.0:f {F@4}
(W)     add (8|M0) r62.0<1>:f r62.0<1;1,0>:f 1.0:f {F@4}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r53.0<1>:f r53.0<1;1,0>:f {$9}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r56.0<1>:f r56.0<1;1,0>:f {$10}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r59.0<1>:f r59.0<1;1,0>:f {$11}
(W)     sync.nop null {A@1}
(W)     math.inv (8|M0) r62.0<1>:f r62.0<1;1,0>:f {$12}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r40.0<1;1,0>:f {$9.dst}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r41.0<1;1,0>:f {$10.dst}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r42.0<1;1,0>:f {$11.dst}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r43.0<1;1,0>:f {$12.dst}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f 0x2F800000:f {F@4}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r40.0<1;1,0>:f 105.0:f
(W&f0.1) sel (8|M0) r53.0<1>:f r40.0<1;1,0>:f r53.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r41.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r56.0<1>:f r41.0<1;1,0>:f r56.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r42.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r59.0<1>:f r42.0<1;1,0>:f r59.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r43.0<1;1,0>:f 105.0:f {F@2}
(W&f0.1) sel (8|M0) r62.0<1>:f r43.0<1;1,0>:f r62.0<1;1,0>:f {F@1}
(W)     add (8|M0) r44.0<1>:f r44.0<1;1,0>:f r53.0<1;1,0>:f {F@7}
(W)     add (8|M0) r45.0<1>:f r45.0<1;1,0>:f r56.0<1;1,0>:f {F@6}
(W)     add (8|M0) r46.0<1>:f r46.0<1;1,0>:f r59.0<1;1,0>:f {F@5}
(W)     add (8|M0) r47.0<1>:f r47.0<1;1,0>:f r62.0<1;1,0>:f {F@4}
(W)     add (8|M0) r48.0<1>:f r48.0<1;1,0>:f r44.0<1;1,0>:f {F@4}
(W)     add (8|M0) r49.0<1>:f r49.0<1;1,0>:f r45.0<1;1,0>:f {F@4}
(W)     add (8|M0) r50.0<1>:f r50.0<1;1,0>:f r46.0<1;1,0>:f {F@4}
(W)     add (8|M0) r51.0<1>:f r51.0<1;1,0>:f r47.0<1;1,0>:f {F@4}
(W)     send.ugm (1|M0) null r20 r48:4 0x0 0x0200E584 {A@1,$13} // store.ugm.d32x32t.a64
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
(W)     mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r240 null:0 0x0 0x02000010 {EOT,A@1} // end of thread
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
