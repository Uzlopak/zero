// ple_accept c128-all-g256: all nine rows are loaded, then stored.
// history[r] = row r + n of the history followed by the inputs, n = step[1]; rows = (taps - 1) * dilation. In place: a thread reads every row of
// its 128 channels before it writes one. SIMD8: grid (channels / 512), group 32. channels: a multiple of 512. Nine rows have their own path.
L0:
(W)     mov (8|M0) r255.0<1>:ud 0x0:ud
(W)     and (1|M0) r255.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r255 null:0 0x0 0x021842FD {A@1,$0} // the argument past the first 32 bytes
(W)     sync.nop null {$0.dst}
(W)     and (1|M0) r3.5<1>:ud r0.2<0;1,0>:ud 0xFF:ud
(W)     mul (1|M0) r3.3<1>:ud r0.1<0;1,0>:ud 4:uw {I@1}
(W)     add (1|M0) r3.3<1>:ud r3.3<0;1,0>:ud r3.5<0;1,0>:ud {I@1}
(W)     shl (1|M0) r3.3<1>:ud r3.3<0;1,0>:ud 7:w {I@1}
(W)     shl (1|M0) r3.4<1>:ud r3.3<0;1,0>:ud 2:w {I@1}
(W)     shl (1|M0) r3.2<1>:ud r1.6<0;1,0>:ud 2:w {I@1}
(W)     mov (1|M0) r10.0<1>:ud r1.4<0;1,0>:ud
(W)     addc (1|M0) r10.0<1>:ud r1.4<0;1,0>:ud 0x4:ud {AccWrEn,I@1}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r10.1<1>:ud r1.5<0;1,0>:ud 0x0:ud {I@2}
(W)     add (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r11 r10 null:0 0x0 0x02108580 {A@1,$1} // load.ugm.d32x1t.a64
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.3<0;1,0>:ud r1.6<0;1,0>:ud {I@6}
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     sync.allwr null
(W&f0.0) jmpi LEnd
(W)     mov (1|M0) r3.0<1>:ud r11.0<0;1,0>:ud
(W)     add (1|M0) r4.3<1>:d r1.7<0;1,0>:d -1:w
(W)     mul (1|M0) r4.2<1>:ud r4.3<0;1,0>:ud r2.0<0;1,0>:uw {I@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.0<0;1,0>:ud 0x0:ud {I@3}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r1.7<0;1,0>:ud 0x0:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.2<0;1,0>:ud 0x0:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     mov (8|M0) r5.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r12.0<1>:ud r5.0<1;1,0>:uw {I@1}
(W)     mov (8|M0) r5.0<1>:ud r12.0<1;1,0>:ud {I@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r4.2<0;1,0>:ud 0x9:ud {I@4}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LAny
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud r3.0<0;1,0>:ud {I@2}
(W)     mov (8|M0) r14.0<1>:ud r1.2<0;1,0>:ud
(W)     mov (8|M0) r15.0<1>:ud r1.3<0;1,0>:ud
(W)     cmp (8|M0) (ge)f1.0 null<1>:ud r8.0<1;1,0>:ud r4.2<0;1,0>:ud {I@3}
(W)     add (8|M0) r9.0<1>:d r8.0<1;1,0>:d -r4.2<0;1,0>:d {I@4}
(W&f1.0) sel (8|M0) r8.0<1>:ud r9.0<1;1,0>:ud r8.0<1;1,0>:ud {I@1}
(W&f1.0) mov (8|M0) r14.0<1>:ud r1.0<0;1,0>:ud {I@3}
(W&f1.0) mov (8|M0) r15.0<1>:ud r1.1<0;1,0>:ud {I@4}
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
(W)     mov (4|M0) r16.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r16.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r17.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r17.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 0x100:ud {AccWrEn,I@7}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@7}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r19.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r19.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r20.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r20.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud r3.0<0;1,0>:ud
(W)     add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 8:w {I@1}
(W)     mov (8|M0) r14.0<1>:ud r1.2<0;1,0>:ud {I@7}
(W)     mov (8|M0) r15.0<1>:ud r1.3<0;1,0>:ud {I@7}
(W)     cmp (8|M0) (ge)f1.0 null<1>:ud r8.0<1;1,0>:ud r4.2<0;1,0>:ud {I@3}
(W)     add (8|M0) r9.0<1>:d r8.0<1;1,0>:d -r4.2<0;1,0>:d {I@4}
(W&f1.0) sel (8|M0) r8.0<1>:ud r9.0<1;1,0>:ud r8.0<1;1,0>:ud {I@1}
(W&f1.0) mov (8|M0) r14.0<1>:ud r1.0<0;1,0>:ud {I@3}
(W&f1.0) mov (8|M0) r15.0<1>:ud r1.1<0;1,0>:ud {I@4}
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
(W)     mov (4|M0) r18.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r18.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 0x100:ud {AccWrEn,I@6}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@6}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@5}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r21.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r21.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (2|M0) r28.0<1>:ud r16.0<1;1,0>:ud
(W)     send.ugm (1|M0) r32 r28 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r29.0<1>:ud r19.0<1;1,0>:ud
(W)     send.ugm (1|M0) r40 r29 null:0 0x0 0x0280F580 {A@1,$3} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r30.0<1>:ud r16.2<1;1,0>:ud
(W)     send.ugm (1|M0) r48 r30 null:0 0x0 0x0280F580 {A@1,$4} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r31.0<1>:ud r19.2<1;1,0>:ud
(W)     send.ugm (1|M0) r56 r31 null:0 0x0 0x0280F580 {A@1,$5} // load.ugm.d32x64t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r28.0<1>:ud r16.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r64 r28 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r29.0<1>:ud r19.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r72 r29 null:0 0x0 0x0280F580 {A@1,$7} // load.ugm.d32x64t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r30.0<1>:ud r16.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r80 r30 null:0 0x0 0x0280F580 {A@1,$8} // load.ugm.d32x64t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r31.0<1>:ud r19.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r88 r31 null:0 0x0 0x0280F580 {A@1,$9} // load.ugm.d32x64t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r28.0<1>:ud r17.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r96 r28 null:0 0x0 0x0280F580 {A@1,$10} // load.ugm.d32x64t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r29.0<1>:ud r20.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r104 r29 null:0 0x0 0x0280F580 {A@1,$11} // load.ugm.d32x64t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r30.0<1>:ud r17.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r112 r30 null:0 0x0 0x0280F580 {A@1,$12} // load.ugm.d32x64t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r31.0<1>:ud r20.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r120 r31 null:0 0x0 0x0280F580 {A@1,$13} // load.ugm.d32x64t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r28.0<1>:ud r17.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r128 r28 null:0 0x0 0x0280F580 {A@1,$14} // load.ugm.d32x64t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r29.0<1>:ud r20.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r136 r29 null:0 0x0 0x0280F580 {A@1,$15} // load.ugm.d32x64t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r30.0<1>:ud r17.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r144 r30 null:0 0x0 0x0280F580 {A@1,$0} // load.ugm.d32x64t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r31.0<1>:ud r20.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r152 r31 null:0 0x0 0x0280F580 {A@1,$1} // load.ugm.d32x64t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r28.0<1>:ud r18.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r160 r28 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r29.0<1>:ud r21.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r168 r29 null:0 0x0 0x0280F580 {A@1,$3} // load.ugm.d32x64t.a64
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud 0:w
(W)     mov (8|M0) r14.0<1>:ud r1.2<0;1,0>:ud
(W)     mov (8|M0) r15.0<1>:ud r1.3<0;1,0>:ud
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
(W)     mov (4|M0) r22.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r22.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r23.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r23.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 0x100:ud {AccWrEn,I@7}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@7}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@7}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r25.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r25.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r26.0<2>:ud r14.4<1;1,0>:ud {I@6}
(W)     mov (4|M0) r26.1<2>:ud r15.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud 8:w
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
(W)     mov (4|M0) r24.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r24.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 0x100:ud {AccWrEn,I@6}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@6}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@5}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r27.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r27.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     sync.allwr null
(W)     mov (2|M0) r30.0<1>:ud r22.0<1;1,0>:ud {$0.src}
(W)     send.ugm (1|M0) null r30 r32:8 0x0 0x0200F584 {A@1,$4} // store.ugm.d32x64t.a64
(W)     mov (2|M0) r31.0<1>:ud r25.0<1;1,0>:ud {$1.src}
(W)     send.ugm (1|M0) null r31 r40:8 0x0 0x0200F584 {A@1,$5} // store.ugm.d32x64t.a64
(W)     mov (2|M0) r28.0<1>:ud r22.2<1;1,0>:ud {$2.src}
(W)     send.ugm (1|M0) null r28 r48:8 0x0 0x0200F584 {A@1,$6} // store.ugm.d32x64t.a64
(W)     mov (2|M0) r29.0<1>:ud r25.2<1;1,0>:ud {$3.src}
(W)     send.ugm (1|M0) null r29 r56:8 0x0 0x0200F584 {A@1,$7} // store.ugm.d32x64t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r30.0<1>:ud r22.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r30 r64:8 0x0 0x0200F584 {A@1,$8} // store.ugm.d32x64t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r31.0<1>:ud r25.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r31 r72:8 0x0 0x0200F584 {A@1,$9} // store.ugm.d32x64t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r28.0<1>:ud r22.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r28 r80:8 0x0 0x0200F584 {A@1,$10} // store.ugm.d32x64t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r29.0<1>:ud r25.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r29 r88:8 0x0 0x0200F584 {A@1,$11} // store.ugm.d32x64t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r30.0<1>:ud r23.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r30 r96:8 0x0 0x0200F584 {A@1,$12} // store.ugm.d32x64t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r31.0<1>:ud r26.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r31 r104:8 0x0 0x0200F584 {A@1,$13} // store.ugm.d32x64t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r28.0<1>:ud r23.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r28 r112:8 0x0 0x0200F584 {A@1,$14} // store.ugm.d32x64t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r29.0<1>:ud r26.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r29 r120:8 0x0 0x0200F584 {A@1,$15} // store.ugm.d32x64t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r30.0<1>:ud r23.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r30 r128:8 0x0 0x0200F584 {A@1,$0} // store.ugm.d32x64t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r31.0<1>:ud r26.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r31 r136:8 0x0 0x0200F584 {A@1,$1} // store.ugm.d32x64t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r28.0<1>:ud r23.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r28 r144:8 0x0 0x0200F584 {A@1,$2} // store.ugm.d32x64t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r29.0<1>:ud r26.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r29 r152:8 0x0 0x0200F584 {A@1,$3} // store.ugm.d32x64t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r30.0<1>:ud r24.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r30 r160:8 0x0 0x0200F584 {A@1,$4} // store.ugm.d32x64t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r31.0<1>:ud r27.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r31 r168:8 0x0 0x0200F584 {A@1,$5} // store.ugm.d32x64t.a64
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     jmpi LEnd
LAny:
(W)     mov (1|M0) r4.4<1>:ud 0x0:ud
(W)     sync.nop null {A@1}
LRow:
(W)     add (1|M0) r4.5<1>:ud r4.4<0;1,0>:ud r3.0<0;1,0>:ud
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud r4.5<0;1,0>:ud {I@1}
(W)     mov (8|M0) r14.0<1>:ud r1.2<0;1,0>:ud
(W)     mov (8|M0) r15.0<1>:ud r1.3<0;1,0>:ud
(W)     cmp (8|M0) (ge)f1.0 null<1>:ud r8.0<1;1,0>:ud r4.2<0;1,0>:ud {I@3}
(W)     add (8|M0) r9.0<1>:d r8.0<1;1,0>:d -r4.2<0;1,0>:d {I@4}
(W&f1.0) sel (8|M0) r8.0<1>:ud r9.0<1;1,0>:ud r8.0<1;1,0>:ud {I@1}
(W&f1.0) mov (8|M0) r14.0<1>:ud r1.0<0;1,0>:ud {I@3}
(W&f1.0) mov (8|M0) r15.0<1>:ud r1.1<0;1,0>:ud {I@4}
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
(W)     mov (4|M0) r16.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r16.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 0x100:ud {AccWrEn,I@6}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@6}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@5}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r19.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r19.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     mov (2|M0) r28.0<1>:ud r16.0<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) r32 r28 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r29.0<1>:ud r19.0<1;1,0>:ud {I@2}
(W)     send.ugm (1|M0) r40 r29 null:0 0x0 0x0280F580 {A@1,$7} // load.ugm.d32x64t.a64
(W)     add (8|M0) r8.0<1>:ud r5.0<1;1,0>:ud r4.4<0;1,0>:ud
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
(W)     mov (4|M0) r22.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r22.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 0x100:ud {AccWrEn,I@6}
(W)     mov (8|M0) r12.0<1>:ud acc0.0<1;1,0>:ud {I@6}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 0x0:ud {I@5}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r12.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r25.0<2>:ud r14.0<1;1,0>:ud {I@4}
(W)     mov (4|M0) r25.1<2>:ud r15.0<1;1,0>:ud {I@1}
(W)     sync.allwr null
(W)     mov (2|M0) r30.0<1>:ud r22.0<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) null r30 r32:8 0x0 0x0200F584 {A@1,$8} // store.ugm.d32x64t.a64
(W)     mov (2|M0) r31.0<1>:ud r25.0<1;1,0>:ud {I@2}
(W)     send.ugm (1|M0) null r31 r40:8 0x0 0x0200F584 {A@1,$9} // store.ugm.d32x64t.a64
(W)     add (1|M0) r4.4<1>:ud r4.4<0;1,0>:ud 1:w
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r4.4<0;1,0>:ud r4.2<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W&f0.0) jmpi LRow
LEnd:
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     sync.allwr null
(W)     mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r240 null:0 0x0 0x02000010 {EOT,A@1} // end of thread
LTail:
(W)     mov (16|M0)              null<1>:ud    0xFE58AB41:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7675865A:ud                             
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
