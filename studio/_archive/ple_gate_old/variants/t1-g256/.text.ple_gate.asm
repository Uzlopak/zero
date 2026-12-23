// ple_gate variant t1-g256: one thread with 256 registers, no barrier and no shared memory.
// gated[t][s] = value[t] * sigmoid(r(key[t][s] . query[t][s] / sqrt(width))), r(x) = sign(x) * sqrt(max(|x|, 1e-6)).
// SIMD8, 1 thread a row: grid (streams, tokens), group 8. width: a multiple of 128. The sum keeps 128 chains, value i in chain
// i % 128; sixteen neighbours add as l + 8, 4, 2, 1, then the eight sums in order. 2,048 values have their own path.
L0:
(W)     mov (8|M0) r255.0<1>:ud 0x0:ud
(W)     and (1|M0) r255.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r255.2<1>:ud r255.2<0;1,0>:ud 0x0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r255 null:0 0x0 0x021842FD {A@1,$0} // the arguments past the first 32 bytes
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     sync.nop null {A@1}
(W)     sync.nop null {$0.dst}
(W)     and (1|M0) r4.7<1>:ud r0.2<0;1,0>:ud 0xFF:ud
(W)     mul (1|M0) r4.0<1>:ud r0.6<0;1,0>:ud r2.2<0;1,0>:uw {I@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r0.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r4.1<1>:ud r0.6<0;1,0>:ud {I@1}
(W)     mov (1|M0) r4.2<1>:ud r0.1<0;1,0>:ud {I@1}
(W)     mul (4|M0) r4.0<1>:ud r4.0<1;1,0>:ud r2.0<0;1,0>:uw {I@1}
(W)     shr (4|M0) r5.0<1>:ud r4.0<1;1,0>:ud 30:w {I@1}
(W)     shl (4|M0) r4.0<1>:ud r4.0<1;1,0>:ud 2:w {I@2}
(W)     addc (1|M0) r6.0<1>:ud r4.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r26.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r6.1<1>:ud r26.0<0;0>:ud r5.0<0;0>:ud r1.1<0>:ud {I@1}
(W)     addc (1|M0) r6.2<1>:ud r4.0<0;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r26.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r6.3<1>:ud r26.0<0;0>:ud r5.0<0;0>:ud r1.3<0>:ud {I@1}
(W)     addc (1|M0) r6.4<1>:ud r4.1<0;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r26.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r6.5<1>:ud r26.0<0;0>:ud r5.1<0;0>:ud r1.5<0>:ud {I@1}
(W)     addc (1|M0) r6.6<1>:ud r4.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r26.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r6.7<1>:ud r26.0<0;0>:ud r5.0<0;0>:ud r1.7<0>:ud {I@1}
(W)     mov (1|M0) r8.0<1>:f r2.0<0;1,0>:ud
(W)     sync.nop null {A@1}
(W)     math.sqt (1|M0) r8.1<1>:f r8.0<0;1,0>:f {$1}
(W)     and (1|M0) (eq)f0.1 r8.2<1>:d r8.1<0;1,0>:d 2139095040:d {$1.dst}
(W)     mov (1|M0) r8.3<1>:ud 0x4F800000:ud {I@1}
(W&f0.1) sel (1|M0) r8.4<1>:f r8.3<0;1,0>:f 1.0:f {I@1}
(W)     cmp (1|M0) (ge)f0.1 null<1>:ud r8.2<0;1,0>:ud 0x64000000:ud {A@1}
(W&~f0.1) sel (1|M0) r8.5<1>:f r8.4<0;1,0>:f 0x2F800000:f {A@1}
(W)     and (1|M0) (eq)f0.1 null<1>:d r8.1<0;1,0>:d 8388607:d {A@1}
(W&~f0.1) cmp (1|M0) (eq)f0.1 null<1>:d r8.2<0;1,0>:d 0:w {A@1}
(W)     mul (1|M0) r8.6<1>:f r8.1<0;1,0>:f r8.5<0;1,0>:f {A@1}
(W)     not (1|M0) f1.1<1>:uw f0.1<0;1,0>:uw {I@1}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r8.7<1>:f r8.6<0;1,0>:f {$2}
(W)     cmp (1|M0) (ne)f1.0 null<1>:ud r2.0<0;1,0>:ud 0x800:ud
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     sync.allwr null
(W&f1.0) jmpi LAny
(W)     mov (8|M0) r32.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r33.0<1>:ud r32.0<1;1,0>:uw {I@1}
(W)     shl (8|M0) r33.0<1>:ud r33.0<1;1,0>:ud 8:w {I@1}
(W)     addc (8|M0) r27.0<1>:ud r33.0<1;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r38.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r38.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r39.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r39.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:ud r33.0<1;1,0>:ud 2048:w {I@7}
(W)     addc (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r40.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r40.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r41.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r41.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:ud r33.0<1;1,0>:ud 4096:w {I@7}
(W)     addc (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r42.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r42.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r43.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r43.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:ud r33.0<1;1,0>:ud 6144:w {I@7}
(W)     addc (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r44.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r44.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r45.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r45.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     addc (8|M0) r27.0<1>:ud r33.0<1;1,0>:ud r6.2<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r46.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r46.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r47.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r47.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:ud r33.0<1;1,0>:ud 2048:w
(W)     addc (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud r6.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r48.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r48.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r49.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r49.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:ud r33.0<1;1,0>:ud 4096:w {I@7}
(W)     addc (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud r6.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r50.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r50.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r51.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r51.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:ud r33.0<1;1,0>:ud 6144:w {I@7}
(W)     addc (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud r6.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r52.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r52.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r53.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r53.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     mov (2|M0) r34.0<1>:ud r38.0<1;1,0>:ud
(W)     send.ugm (1|M0) r54 r34 null:0 0x0 0x0280F580 {A@1,$3} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r35.0<1>:ud r46.0<1;1,0>:ud
(W)     send.ugm (1|M0) r62 r35 null:0 0x0 0x0280F580 {A@1,$4} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r36.0<1>:ud r38.2<1;1,0>:ud
(W)     send.ugm (1|M0) r70 r36 null:0 0x0 0x0280F580 {A@1,$5} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r37.0<1>:ud r46.2<1;1,0>:ud
(W)     send.ugm (1|M0) r78 r37 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r34.0<1>:ud r38.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r86 r34 null:0 0x0 0x0280F580 {A@1,$7} // load.ugm.d32x64t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r35.0<1>:ud r46.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r94 r35 null:0 0x0 0x0280F580 {A@1,$8} // load.ugm.d32x64t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r36.0<1>:ud r38.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r102 r36 null:0 0x0 0x0280F580 {A@1,$9} // load.ugm.d32x64t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r37.0<1>:ud r46.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r110 r37 null:0 0x0 0x0280F580 {A@1,$10} // load.ugm.d32x64t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r34.0<1>:ud r39.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r118 r34 null:0 0x0 0x0280F580 {A@1,$11} // load.ugm.d32x64t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r35.0<1>:ud r47.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r126 r35 null:0 0x0 0x0280F580 {A@1,$12} // load.ugm.d32x64t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r36.0<1>:ud r39.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r134 r36 null:0 0x0 0x0280F580 {A@1,$13} // load.ugm.d32x64t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r37.0<1>:ud r47.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r142 r37 null:0 0x0 0x0280F580 {A@1,$14} // load.ugm.d32x64t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r34.0<1>:ud r39.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r150 r34 null:0 0x0 0x0280F580 {A@1,$15} // load.ugm.d32x64t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r35.0<1>:ud r47.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r158 r35 null:0 0x0 0x0280F580 {A@1,$0} // load.ugm.d32x64t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r36.0<1>:ud r39.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r166 r36 null:0 0x0 0x0280F580 {A@1,$1} // load.ugm.d32x64t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r37.0<1>:ud r47.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r174 r37 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     sync.nop null {$4.dst}
(W)     mul (8|M0) r10.0<1>:f r54.0<1;1,0>:f r62.0<1;1,0>:f {$3.dst}
(W)     mul (8|M0) r11.0<1>:f r55.0<1;1,0>:f r63.0<1;1,0>:f
(W)     mul (8|M0) r12.0<1>:f r56.0<1;1,0>:f r64.0<1;1,0>:f
(W)     mul (8|M0) r13.0<1>:f r57.0<1;1,0>:f r65.0<1;1,0>:f
(W)     mul (8|M0) r14.0<1>:f r58.0<1;1,0>:f r66.0<1;1,0>:f
(W)     mul (8|M0) r15.0<1>:f r59.0<1;1,0>:f r67.0<1;1,0>:f
(W)     mul (8|M0) r16.0<1>:f r60.0<1;1,0>:f r68.0<1;1,0>:f
(W)     mul (8|M0) r17.0<1>:f r61.0<1;1,0>:f r69.0<1;1,0>:f
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r34.0<1>:ud r40.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r54 r34 null:0 0x0 0x0280F580 {A@1,$3} // load.ugm.d32x64t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r35.0<1>:ud r48.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r62 r35 null:0 0x0 0x0280F580 {A@1,$4} // load.ugm.d32x64t.a64
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r18.0<1>:f r70.0<1;1,0>:f r78.0<1;1,0>:f {$5.dst}
(W)     mul (8|M0) r19.0<1>:f r71.0<1;1,0>:f r79.0<1;1,0>:f
(W)     mul (8|M0) r20.0<1>:f r72.0<1;1,0>:f r80.0<1;1,0>:f
(W)     mul (8|M0) r21.0<1>:f r73.0<1;1,0>:f r81.0<1;1,0>:f
(W)     mul (8|M0) r22.0<1>:f r74.0<1;1,0>:f r82.0<1;1,0>:f
(W)     mul (8|M0) r23.0<1>:f r75.0<1;1,0>:f r83.0<1;1,0>:f
(W)     mul (8|M0) r24.0<1>:f r76.0<1;1,0>:f r84.0<1;1,0>:f
(W)     mul (8|M0) r25.0<1>:f r77.0<1;1,0>:f r85.0<1;1,0>:f
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r36.0<1>:ud r40.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r70 r36 null:0 0x0 0x0280F580 {A@1,$5} // load.ugm.d32x64t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r37.0<1>:ud r48.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r78 r37 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     sync.nop null {$8.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r86.0<1;0>:f r94.0<1>:f {$7.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r87.0<1;0>:f r95.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r88.0<1;0>:f r96.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r89.0<1;0>:f r97.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r90.0<1;0>:f r98.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r91.0<1;0>:f r99.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r92.0<1;0>:f r100.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r93.0<1;0>:f r101.0<1>:f
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r34.0<1>:ud r40.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r86 r34 null:0 0x0 0x0280F580 {A@1,$7} // load.ugm.d32x64t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r35.0<1>:ud r48.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r94 r35 null:0 0x0 0x0280F580 {A@1,$8} // load.ugm.d32x64t.a64
(W)     sync.nop null {$10.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r102.0<1;0>:f r110.0<1>:f {$9.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r103.0<1;0>:f r111.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r104.0<1;0>:f r112.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r105.0<1;0>:f r113.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r106.0<1;0>:f r114.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r107.0<1;0>:f r115.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r108.0<1;0>:f r116.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r109.0<1;0>:f r117.0<1>:f
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r36.0<1>:ud r40.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r102 r36 null:0 0x0 0x0280F580 {A@1,$9} // load.ugm.d32x64t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r37.0<1>:ud r48.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r110 r37 null:0 0x0 0x0280F580 {A@1,$10} // load.ugm.d32x64t.a64
(W)     sync.nop null {$12.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r118.0<1;0>:f r126.0<1>:f {$11.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r119.0<1;0>:f r127.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r120.0<1;0>:f r128.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r121.0<1;0>:f r129.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r122.0<1;0>:f r130.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r123.0<1;0>:f r131.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r124.0<1;0>:f r132.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r125.0<1;0>:f r133.0<1>:f
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r34.0<1>:ud r41.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r118 r34 null:0 0x0 0x0280F580 {A@1,$11} // load.ugm.d32x64t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r35.0<1>:ud r49.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r126 r35 null:0 0x0 0x0280F580 {A@1,$12} // load.ugm.d32x64t.a64
(W)     sync.nop null {$14.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r134.0<1;0>:f r142.0<1>:f {$13.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r135.0<1;0>:f r143.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r136.0<1;0>:f r144.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r137.0<1;0>:f r145.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r138.0<1;0>:f r146.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r139.0<1;0>:f r147.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r140.0<1;0>:f r148.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r141.0<1;0>:f r149.0<1>:f
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r36.0<1>:ud r41.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r134 r36 null:0 0x0 0x0280F580 {A@1,$13} // load.ugm.d32x64t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r37.0<1>:ud r49.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r142 r37 null:0 0x0 0x0280F580 {A@1,$14} // load.ugm.d32x64t.a64
(W)     sync.nop null {$0.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r150.0<1;0>:f r158.0<1>:f {$15.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r151.0<1;0>:f r159.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r152.0<1;0>:f r160.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r153.0<1;0>:f r161.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r154.0<1;0>:f r162.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r155.0<1;0>:f r163.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r156.0<1;0>:f r164.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r157.0<1;0>:f r165.0<1>:f
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r34.0<1>:ud r41.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r150 r34 null:0 0x0 0x0280F580 {A@1,$15} // load.ugm.d32x64t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r35.0<1>:ud r49.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r158 r35 null:0 0x0 0x0280F580 {A@1,$0} // load.ugm.d32x64t.a64
(W)     sync.nop null {$2.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r166.0<1;0>:f r174.0<1>:f {$1.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r167.0<1;0>:f r175.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r168.0<1;0>:f r176.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r169.0<1;0>:f r177.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r170.0<1;0>:f r178.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r171.0<1;0>:f r179.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r172.0<1;0>:f r180.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r173.0<1;0>:f r181.0<1>:f
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r36.0<1>:ud r41.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r166 r36 null:0 0x0 0x0280F580 {A@1,$1} // load.ugm.d32x64t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r37.0<1>:ud r49.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r174 r37 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     sync.nop null {$4.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r54.0<1;0>:f r62.0<1>:f {$3.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r55.0<1;0>:f r63.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r56.0<1;0>:f r64.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r57.0<1;0>:f r65.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r58.0<1;0>:f r66.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r59.0<1;0>:f r67.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r60.0<1;0>:f r68.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r61.0<1;0>:f r69.0<1>:f
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r34.0<1>:ud r42.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r54 r34 null:0 0x0 0x0280F580 {A@1,$3} // load.ugm.d32x64t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r35.0<1>:ud r50.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r62 r35 null:0 0x0 0x0280F580 {A@1,$4} // load.ugm.d32x64t.a64
(W)     sync.nop null {$6.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r70.0<1;0>:f r78.0<1>:f {$5.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r71.0<1;0>:f r79.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r72.0<1;0>:f r80.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r73.0<1;0>:f r81.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r74.0<1;0>:f r82.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r75.0<1;0>:f r83.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r76.0<1;0>:f r84.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r77.0<1;0>:f r85.0<1>:f
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r36.0<1>:ud r42.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r70 r36 null:0 0x0 0x0280F580 {A@1,$5} // load.ugm.d32x64t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r37.0<1>:ud r50.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r78 r37 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     sync.nop null {$8.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r86.0<1;0>:f r94.0<1>:f {$7.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r87.0<1;0>:f r95.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r88.0<1;0>:f r96.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r89.0<1;0>:f r97.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r90.0<1;0>:f r98.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r91.0<1;0>:f r99.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r92.0<1;0>:f r100.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r93.0<1;0>:f r101.0<1>:f
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r34.0<1>:ud r42.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r86 r34 null:0 0x0 0x0280F580 {A@1,$7} // load.ugm.d32x64t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r35.0<1>:ud r50.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r94 r35 null:0 0x0 0x0280F580 {A@1,$8} // load.ugm.d32x64t.a64
(W)     sync.nop null {$10.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r102.0<1;0>:f r110.0<1>:f {$9.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r103.0<1;0>:f r111.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r104.0<1;0>:f r112.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r105.0<1;0>:f r113.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r106.0<1;0>:f r114.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r107.0<1;0>:f r115.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r108.0<1;0>:f r116.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r109.0<1;0>:f r117.0<1>:f
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r36.0<1>:ud r42.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r102 r36 null:0 0x0 0x0280F580 {A@1,$9} // load.ugm.d32x64t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r37.0<1>:ud r50.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r110 r37 null:0 0x0 0x0280F580 {A@1,$10} // load.ugm.d32x64t.a64
(W)     sync.nop null {$12.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r118.0<1;0>:f r126.0<1>:f {$11.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r119.0<1;0>:f r127.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r120.0<1;0>:f r128.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r121.0<1;0>:f r129.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r122.0<1;0>:f r130.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r123.0<1;0>:f r131.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r124.0<1;0>:f r132.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r125.0<1;0>:f r133.0<1>:f
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r34.0<1>:ud r43.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r118 r34 null:0 0x0 0x0280F580 {A@1,$11} // load.ugm.d32x64t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r35.0<1>:ud r51.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r126 r35 null:0 0x0 0x0280F580 {A@1,$12} // load.ugm.d32x64t.a64
(W)     sync.nop null {$14.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r134.0<1;0>:f r142.0<1>:f {$13.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r135.0<1;0>:f r143.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r136.0<1;0>:f r144.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r137.0<1;0>:f r145.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r138.0<1;0>:f r146.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r139.0<1;0>:f r147.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r140.0<1;0>:f r148.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r141.0<1;0>:f r149.0<1>:f
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r36.0<1>:ud r43.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r134 r36 null:0 0x0 0x0280F580 {A@1,$13} // load.ugm.d32x64t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r37.0<1>:ud r51.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r142 r37 null:0 0x0 0x0280F580 {A@1,$14} // load.ugm.d32x64t.a64
(W)     sync.nop null {$0.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r150.0<1;0>:f r158.0<1>:f {$15.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r151.0<1;0>:f r159.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r152.0<1;0>:f r160.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r153.0<1;0>:f r161.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r154.0<1;0>:f r162.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r155.0<1;0>:f r163.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r156.0<1;0>:f r164.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r157.0<1;0>:f r165.0<1>:f
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r34.0<1>:ud r43.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r150 r34 null:0 0x0 0x0280F580 {A@1,$15} // load.ugm.d32x64t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r35.0<1>:ud r51.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r158 r35 null:0 0x0 0x0280F580 {A@1,$0} // load.ugm.d32x64t.a64
(W)     sync.nop null {$2.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r166.0<1;0>:f r174.0<1>:f {$1.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r167.0<1;0>:f r175.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r168.0<1;0>:f r176.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r169.0<1;0>:f r177.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r170.0<1;0>:f r178.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r171.0<1;0>:f r179.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r172.0<1;0>:f r180.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r173.0<1;0>:f r181.0<1>:f
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r36.0<1>:ud r43.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r166 r36 null:0 0x0 0x0280F580 {A@1,$1} // load.ugm.d32x64t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r37.0<1>:ud r51.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r174 r37 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     sync.nop null {$4.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r54.0<1;0>:f r62.0<1>:f {$3.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r55.0<1;0>:f r63.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r56.0<1;0>:f r64.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r57.0<1;0>:f r65.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r58.0<1;0>:f r66.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r59.0<1;0>:f r67.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r60.0<1;0>:f r68.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r61.0<1;0>:f r69.0<1>:f
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r34.0<1>:ud r44.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r54 r34 null:0 0x0 0x0280F580 {A@1,$3} // load.ugm.d32x64t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r35.0<1>:ud r52.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r62 r35 null:0 0x0 0x0280F580 {A@1,$4} // load.ugm.d32x64t.a64
(W)     sync.nop null {$6.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r70.0<1;0>:f r78.0<1>:f {$5.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r71.0<1;0>:f r79.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r72.0<1;0>:f r80.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r73.0<1;0>:f r81.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r74.0<1;0>:f r82.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r75.0<1;0>:f r83.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r76.0<1;0>:f r84.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r77.0<1;0>:f r85.0<1>:f
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r36.0<1>:ud r44.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r70 r36 null:0 0x0 0x0280F580 {A@1,$5} // load.ugm.d32x64t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r37.0<1>:ud r52.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r78 r37 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     sync.nop null {$8.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r86.0<1;0>:f r94.0<1>:f {$7.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r87.0<1;0>:f r95.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r88.0<1;0>:f r96.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r89.0<1;0>:f r97.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r90.0<1;0>:f r98.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r91.0<1;0>:f r99.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r92.0<1;0>:f r100.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r93.0<1;0>:f r101.0<1>:f
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r34.0<1>:ud r44.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r86 r34 null:0 0x0 0x0280F580 {A@1,$7} // load.ugm.d32x64t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r35.0<1>:ud r52.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r94 r35 null:0 0x0 0x0280F580 {A@1,$8} // load.ugm.d32x64t.a64
(W)     sync.nop null {$10.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r102.0<1;0>:f r110.0<1>:f {$9.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r103.0<1;0>:f r111.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r104.0<1;0>:f r112.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r105.0<1;0>:f r113.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r106.0<1;0>:f r114.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r107.0<1;0>:f r115.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r108.0<1;0>:f r116.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r109.0<1;0>:f r117.0<1>:f
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r36.0<1>:ud r44.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r102 r36 null:0 0x0 0x0280F580 {A@1,$9} // load.ugm.d32x64t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r37.0<1>:ud r52.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r110 r37 null:0 0x0 0x0280F580 {A@1,$10} // load.ugm.d32x64t.a64
(W)     sync.nop null {$12.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r118.0<1;0>:f r126.0<1>:f {$11.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r119.0<1;0>:f r127.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r120.0<1;0>:f r128.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r121.0<1;0>:f r129.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r122.0<1;0>:f r130.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r123.0<1;0>:f r131.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r124.0<1;0>:f r132.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r125.0<1;0>:f r133.0<1>:f
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r34.0<1>:ud r45.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r118 r34 null:0 0x0 0x0280F580 {A@1,$11} // load.ugm.d32x64t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r35.0<1>:ud r53.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r126 r35 null:0 0x0 0x0280F580 {A@1,$12} // load.ugm.d32x64t.a64
(W)     sync.nop null {$14.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r134.0<1;0>:f r142.0<1>:f {$13.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r135.0<1;0>:f r143.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r136.0<1;0>:f r144.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r137.0<1;0>:f r145.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r138.0<1;0>:f r146.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r139.0<1;0>:f r147.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r140.0<1;0>:f r148.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r141.0<1;0>:f r149.0<1>:f
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r36.0<1>:ud r45.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r134 r36 null:0 0x0 0x0280F580 {A@1,$13} // load.ugm.d32x64t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r37.0<1>:ud r53.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r142 r37 null:0 0x0 0x0280F580 {A@1,$14} // load.ugm.d32x64t.a64
(W)     sync.nop null {$0.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r150.0<1;0>:f r158.0<1>:f {$15.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r151.0<1;0>:f r159.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r152.0<1;0>:f r160.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r153.0<1;0>:f r161.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r154.0<1;0>:f r162.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r155.0<1;0>:f r163.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r156.0<1;0>:f r164.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r157.0<1;0>:f r165.0<1>:f
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r34.0<1>:ud r45.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r150 r34 null:0 0x0 0x0280F580 {A@1,$15} // load.ugm.d32x64t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r35.0<1>:ud r53.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r158 r35 null:0 0x0 0x0280F580 {A@1,$0} // load.ugm.d32x64t.a64
(W)     sync.nop null {$2.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r166.0<1;0>:f r174.0<1>:f {$1.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r167.0<1;0>:f r175.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r168.0<1;0>:f r176.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r169.0<1;0>:f r177.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r170.0<1;0>:f r178.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r171.0<1;0>:f r179.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r172.0<1;0>:f r180.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r173.0<1;0>:f r181.0<1>:f
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r36.0<1>:ud r45.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r166 r36 null:0 0x0 0x0280F580 {A@1,$1} // load.ugm.d32x64t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r37.0<1>:ud r53.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r174 r37 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     sync.nop null {$4.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r54.0<1;0>:f r62.0<1>:f {$3.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r55.0<1;0>:f r63.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r56.0<1;0>:f r64.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r57.0<1;0>:f r65.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r58.0<1;0>:f r66.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r59.0<1;0>:f r67.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r60.0<1;0>:f r68.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r61.0<1;0>:f r69.0<1>:f
(W)     sync.nop null {$6.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r70.0<1;0>:f r78.0<1>:f {$5.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r71.0<1;0>:f r79.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r72.0<1;0>:f r80.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r73.0<1;0>:f r81.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r74.0<1;0>:f r82.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r75.0<1;0>:f r83.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r76.0<1;0>:f r84.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r77.0<1;0>:f r85.0<1>:f
(W)     sync.nop null {$8.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r86.0<1;0>:f r94.0<1>:f {$7.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r87.0<1;0>:f r95.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r88.0<1;0>:f r96.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r89.0<1;0>:f r97.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r90.0<1;0>:f r98.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r91.0<1;0>:f r99.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r92.0<1;0>:f r100.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r93.0<1;0>:f r101.0<1>:f
(W)     sync.nop null {$10.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r102.0<1;0>:f r110.0<1>:f {$9.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r103.0<1;0>:f r111.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r104.0<1;0>:f r112.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r105.0<1;0>:f r113.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r106.0<1;0>:f r114.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r107.0<1;0>:f r115.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r108.0<1;0>:f r116.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r109.0<1;0>:f r117.0<1>:f
(W)     sync.nop null {$12.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r118.0<1;0>:f r126.0<1>:f {$11.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r119.0<1;0>:f r127.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r120.0<1;0>:f r128.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r121.0<1;0>:f r129.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r122.0<1;0>:f r130.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r123.0<1;0>:f r131.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r124.0<1;0>:f r132.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r125.0<1;0>:f r133.0<1>:f
(W)     sync.nop null {$14.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r134.0<1;0>:f r142.0<1>:f {$13.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r135.0<1;0>:f r143.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r136.0<1;0>:f r144.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r137.0<1;0>:f r145.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r138.0<1;0>:f r146.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r139.0<1;0>:f r147.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r140.0<1;0>:f r148.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r141.0<1;0>:f r149.0<1>:f
(W)     sync.nop null {$0.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r150.0<1;0>:f r158.0<1>:f {$15.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r151.0<1;0>:f r159.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r152.0<1;0>:f r160.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r153.0<1;0>:f r161.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r154.0<1;0>:f r162.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r155.0<1;0>:f r163.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r156.0<1;0>:f r164.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r157.0<1;0>:f r165.0<1>:f
(W)     sync.nop null {$2.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r166.0<1;0>:f r174.0<1>:f {$1.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r167.0<1;0>:f r175.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r168.0<1;0>:f r176.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r169.0<1;0>:f r177.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r170.0<1;0>:f r178.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r171.0<1;0>:f r179.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r172.0<1;0>:f r180.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r173.0<1;0>:f r181.0<1>:f
(W)     addc (8|M0) r27.0<1>:ud r33.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r38.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r38.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r39.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r39.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:ud r33.0<1;1,0>:ud 2048:w
(W)     addc (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r40.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r40.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r41.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r41.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:ud r33.0<1;1,0>:ud 4096:w {I@7}
(W)     addc (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r42.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r42.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r43.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r43.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:ud r33.0<1;1,0>:ud 6144:w {I@7}
(W)     addc (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r44.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r44.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r45.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r45.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     mov (2|M0) r34.0<1>:ud r38.0<1;1,0>:ud
(W)     send.ugm (1|M0) r54 r34 null:0 0x0 0x0280F580 {A@1,$3} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r35.0<1>:ud r38.2<1;1,0>:ud
(W)     send.ugm (1|M0) r62 r35 null:0 0x0 0x0280F580 {A@1,$4} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r36.0<1>:ud r38.4<1;1,0>:ud
(W)     send.ugm (1|M0) r70 r36 null:0 0x0 0x0280F580 {A@1,$5} // load.ugm.d32x64t.a64
(W)     mov (2|M0) r37.0<1>:ud r38.6<1;1,0>:ud
(W)     send.ugm (1|M0) r78 r37 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r34.0<1>:ud r39.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r86 r34 null:0 0x0 0x0280F580 {A@1,$7} // load.ugm.d32x64t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r35.0<1>:ud r39.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r94 r35 null:0 0x0 0x0280F580 {A@1,$8} // load.ugm.d32x64t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r36.0<1>:ud r39.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r102 r36 null:0 0x0 0x0280F580 {A@1,$9} // load.ugm.d32x64t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r37.0<1>:ud r39.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r110 r37 null:0 0x0 0x0280F580 {A@1,$10} // load.ugm.d32x64t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r34.0<1>:ud r40.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r118 r34 null:0 0x0 0x0280F580 {A@1,$11} // load.ugm.d32x64t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r35.0<1>:ud r40.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r126 r35 null:0 0x0 0x0280F580 {A@1,$12} // load.ugm.d32x64t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r36.0<1>:ud r40.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r134 r36 null:0 0x0 0x0280F580 {A@1,$13} // load.ugm.d32x64t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r37.0<1>:ud r40.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r142 r37 null:0 0x0 0x0280F580 {A@1,$14} // load.ugm.d32x64t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r34.0<1>:ud r41.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r150 r34 null:0 0x0 0x0280F580 {A@1,$15} // load.ugm.d32x64t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r35.0<1>:ud r41.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r158 r35 null:0 0x0 0x0280F580 {A@1,$0} // load.ugm.d32x64t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r36.0<1>:ud r41.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r166 r36 null:0 0x0 0x0280F580 {A@1,$1} // load.ugm.d32x64t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r37.0<1>:ud r41.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r174 r37 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     addc (8|M0) r27.0<1>:ud r33.0<1;1,0>:ud r6.6<0;1,0>:ud {AccWrEn}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.7<0;1,0>:ud {I@1}
(W)     mov (4|M0) r46.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r46.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r47.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r47.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:ud r33.0<1;1,0>:ud 2048:w
(W)     addc (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud r6.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.7<0;1,0>:ud {I@1}
(W)     mov (4|M0) r48.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r48.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r49.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r49.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:ud r33.0<1;1,0>:ud 4096:w {I@7}
(W)     addc (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud r6.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.7<0;1,0>:ud {I@1}
(W)     mov (4|M0) r50.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r50.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r51.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r51.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:ud r33.0<1;1,0>:ud 6144:w {I@7}
(W)     addc (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud r6.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r28.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud r6.7<0;1,0>:ud {I@1}
(W)     mov (4|M0) r52.0<2>:ud r27.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r52.1<2>:ud r28.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r53.0<2>:ud r27.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r53.1<2>:ud r28.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f {I@7}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.0<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {A@1}
(W)     add (8|M0) r26.0<1>:f r12.0<1;1,0>:f r13.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.1<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r14.0<1;1,0>:f r15.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.2<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r16.0<1;1,0>:f r17.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.3<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.4<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r20.0<1;1,0>:f r21.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.5<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r22.0<1;1,0>:f r23.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.6<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r24.0<1;1,0>:f r25.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.7<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r28.0<0;1,0>:f 0.0:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.7<0;1,0>:f {F@1}
(W)     mul (1|M0) r26.1<1>:f r8.7<0;1,0>:f r9.0<0;1,0>:f {F@1}
(W&f1.1) cmp (1|M0) (eq)f1.1 null<1>:f r9.0<0;1,0>:f r8.1<0;1,0>:f {F@2}
(W)     mul (1|M0) r26.2<1>:f r26.1<0;1,0>:f r8.5<0;1,0>:f {F@2}
(W&~f1.1) sel (1|M0) r26.3<1>:f r26.2<0;1,0>:f 1.0:f {F@1}
(W)     sel (1|M0) (ge)f0.0 r26.4<1>:f (abs)r26.3<0;1,0>:f 1e-06:f {F@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r26.3<0;1,0>:f 0.0:f {F@1}
(W)     cmp (1|M0) (gt)f0.1 null<1>:f r26.3<0;1,0>:f 0.0:f {F@2}
(W)     sync.nop null {$3.dst}
(W)     sync.nop null {A@1}
(W)     math.sqt (1|M0) r26.5<1>:f r26.4<0;1,0>:f {$3}
(W)     sync.nop null {$3.dst}
(W&f0.0) sel (1|M0) r26.6<1>:f -r26.5<0;1,0>:f 0.0:f {F@2}
(W&f0.1) sel (1|M0) r26.7<1>:f r26.5<0;1,0>:f r26.6<0;1,0>:f {F@1}
(W)     mul (1|M0) r27.0<1>:f r26.7<0;1,0>:f -1.442695e+00:f {F@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r26.7<0;1,0>:f 105.0:f {F@2}
(W)     cmp (1|M0) (lt)f0.1 null<1>:f r26.7<0;1,0>:f -105.0:f {F@3}
(W)     rndz (1|M0) r27.1<1>:f r27.0<0;1,0>:f {F@3}
(W)     mov (1|M0) r26.0<1>:ud 0xBF317200:ud {F@2}
(W)     mov (1|M0) r26.1<1>:ud 0xB5BFBE8E:ud {I@1}
(W)     mad (1|M0) r27.2<1>:f -r26.7<0;0>:f r26.0<0;0>:f r27.1<0>:f {A@1}
(W)     mad (1|M0) r27.3<1>:f r27.2<0;0>:f r26.1<0;0>:f r27.1<0>:f {A@1}
(W)     mul (1|M0) r27.4<1>:f r27.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     sync.nop null {$4.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r30.0<1>:f r27.1<0;1,0>:f {$4}
(W)     sync.nop null {$5.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r31.0<1>:f r27.4<0;1,0>:f {$5}
(W)     sync.nop null {$4.dst}
(W)     sync.nop null {$5.dst}
(W)     mul (1|M0) r27.5<1>:f r30.0<0;1,0>:f r31.0<0;1,0>:f {F@1}
(W)     add (1|M0) r27.6<1>:f r27.5<0;1,0>:f 1.0:f {F@1}
(W)     sync.nop null {$6.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r27.7<1>:f r27.6<0;1,0>:f {$6}
(W)     sync.nop null {$6.dst}
(W&~f0.0) sel (1|M0) r9.1<1>:f r27.7<0;1,0>:f 1.0:f {F@7}
(W&~f0.1) sel (1|M0) r9.1<1>:f r9.1<0;1,0>:f 0.0:f {F@1}
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r9.1<0;1,0>:f {F@1}
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r9.1<0;1,0>:f {F@2}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r9.1<0;1,0>:f {F@3}
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r9.1<0;1,0>:f {F@4}
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r9.1<0;1,0>:f {F@5}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r9.1<0;1,0>:f {F@6}
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r9.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r9.1<0;1,0>:f {F@7}
(W)     mov (2|M0) r34.0<1>:ud r46.0<1;1,0>:ud {$15.src}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) null r34 r54:8 0x0 0x0200F584 {A@1,$7} // store.ugm.d32x64t.a64
(W)     mov (2|M0) r35.0<1>:ud r42.0<1;1,0>:ud {$0.src}
(W)     sync.nop null {$7.src}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r54 r35 null:0 0x0 0x0280F580 {A@1,$8} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r9.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r9.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r9.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r9.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r66.0<1>:f r66.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r67.0<1>:f r67.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r68.0<1>:f r68.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r69.0<1>:f r69.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r36.0<1>:ud r46.2<1;1,0>:ud {$1.src}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) null r36 r62:8 0x0 0x0200F584 {A@1,$9} // store.ugm.d32x64t.a64
(W)     mov (2|M0) r37.0<1>:ud r42.2<1;1,0>:ud {$2.src}
(W)     sync.nop null {$9.src}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) r62 r37 null:0 0x0 0x0280F580 {A@1,$10} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r70.0<1>:f r70.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r71.0<1>:f r71.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r72.0<1>:f r72.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r73.0<1>:f r73.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r74.0<1>:f r74.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r75.0<1>:f r75.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r76.0<1>:f r76.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r77.0<1>:f r77.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r34.0<1>:ud r46.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) null r34 r70:8 0x0 0x0200F584 {A@1,$11} // store.ugm.d32x64t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r35.0<1>:ud r42.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$11.src}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r70 r35 null:0 0x0 0x0280F580 {A@1,$12} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r78.0<1>:f r78.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r79.0<1>:f r79.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r80.0<1>:f r80.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r82.0<1>:f r82.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r83.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r36.0<1>:ud r46.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) null r36 r78:8 0x0 0x0200F584 {A@1,$13} // store.ugm.d32x64t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r37.0<1>:ud r42.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$13.src}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r78 r37 null:0 0x0 0x0280F580 {A@1,$14} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r86.0<1>:f r86.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r34.0<1>:ud r47.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) null r34 r86:8 0x0 0x0200F584 {A@1,$15} // store.ugm.d32x64t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r35.0<1>:ud r43.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$15.src}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r86 r35 null:0 0x0 0x0280F580 {A@1,$0} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r98.0<1>:f r98.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r100.0<1>:f r100.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r101.0<1>:f r101.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r36.0<1>:ud r47.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$1.dst}
(W)     send.ugm (1|M0) null r36 r94:8 0x0 0x0200F584 {A@1,$1} // store.ugm.d32x64t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r37.0<1>:ud r43.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$1.src}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r94 r37 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r103.0<1>:f r103.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r104.0<1>:f r104.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r105.0<1>:f r105.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r106.0<1>:f r106.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r107.0<1>:f r107.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r108.0<1>:f r108.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r109.0<1>:f r109.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r34.0<1>:ud r47.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r34 r102:8 0x0 0x0200F584 {A@1,$3} // store.ugm.d32x64t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r35.0<1>:ud r43.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$3.src}
(W)     send.ugm (1|M0) r102 r35 null:0 0x0 0x0280F580 {A@1,$4} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r110.0<1>:f r110.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r111.0<1>:f r111.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r112.0<1>:f r112.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r113.0<1>:f r113.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r114.0<1>:f r114.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r115.0<1>:f r115.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r116.0<1>:f r116.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r117.0<1>:f r117.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r36.0<1>:ud r47.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r36 r110:8 0x0 0x0200F584 {A@1,$5} // store.ugm.d32x64t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r37.0<1>:ud r43.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$5.src}
(W)     send.ugm (1|M0) r110 r37 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r118.0<1>:f r118.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r119.0<1>:f r119.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r120.0<1>:f r120.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r121.0<1>:f r121.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r122.0<1>:f r122.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r123.0<1>:f r123.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r124.0<1>:f r124.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r125.0<1>:f r125.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r34.0<1>:ud r48.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r34 r118:8 0x0 0x0200F584 {A@1,$7} // store.ugm.d32x64t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r35.0<1>:ud r44.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$7.src}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r118 r35 null:0 0x0 0x0280F580 {A@1,$8} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r126.0<1>:f r126.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r127.0<1>:f r127.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r128.0<1>:f r128.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r129.0<1>:f r129.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r130.0<1>:f r130.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r131.0<1>:f r131.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r132.0<1>:f r132.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r133.0<1>:f r133.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r36.0<1>:ud r48.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r36 r126:8 0x0 0x0200F584 {A@1,$9} // store.ugm.d32x64t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r37.0<1>:ud r44.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$9.src}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) r126 r37 null:0 0x0 0x0280F580 {A@1,$10} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r134.0<1>:f r134.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r135.0<1>:f r135.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r136.0<1>:f r136.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r137.0<1>:f r137.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r138.0<1>:f r138.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r139.0<1>:f r139.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r140.0<1>:f r140.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r141.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r34.0<1>:ud r48.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r34 r134:8 0x0 0x0200F584 {A@1,$11} // store.ugm.d32x64t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r35.0<1>:ud r44.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$11.src}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r134 r35 null:0 0x0 0x0280F580 {A@1,$12} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r142.0<1>:f r142.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r143.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r144.0<1>:f r144.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r146.0<1>:f r146.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r147.0<1>:f r147.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r149.0<1>:f r149.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r36.0<1>:ud r48.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r36 r142:8 0x0 0x0200F584 {A@1,$13} // store.ugm.d32x64t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r37.0<1>:ud r44.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$13.src}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r142 r37 null:0 0x0 0x0280F580 {A@1,$14} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r150.0<1>:f r150.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r152.0<1>:f r152.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r153.0<1>:f r153.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r155.0<1>:f r155.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r156.0<1>:f r156.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r157.0<1>:f r157.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r34.0<1>:ud r49.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r34 r150:8 0x0 0x0200F584 {A@1,$15} // store.ugm.d32x64t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r35.0<1>:ud r45.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$15.src}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r150 r35 null:0 0x0 0x0280F580 {A@1,$0} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r158.0<1>:f r158.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r159.0<1>:f r159.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r160.0<1>:f r160.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r161.0<1>:f r161.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r162.0<1>:f r162.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r163.0<1>:f r163.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r164.0<1>:f r164.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r165.0<1>:f r165.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r36.0<1>:ud r49.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r36 r158:8 0x0 0x0200F584 {A@1,$1} // store.ugm.d32x64t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r37.0<1>:ud r45.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$1.src}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r158 r37 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r166.0<1>:f r166.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r167.0<1>:f r167.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r168.0<1>:f r168.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r169.0<1>:f r169.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r170.0<1>:f r170.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r171.0<1>:f r171.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r172.0<1>:f r172.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r173.0<1>:f r173.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r34.0<1>:ud r49.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r34 r166:8 0x0 0x0200F584 {A@1,$3} // store.ugm.d32x64t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r35.0<1>:ud r45.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$3.src}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) r166 r35 null:0 0x0 0x0280F580 {A@1,$4} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r174.0<1>:f r174.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r175.0<1>:f r175.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r176.0<1>:f r176.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r177.0<1>:f r177.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r178.0<1>:f r178.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r179.0<1>:f r179.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r180.0<1>:f r180.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r181.0<1>:f r181.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r36.0<1>:ud r49.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r36 r174:8 0x0 0x0200F584 {A@1,$5} // store.ugm.d32x64t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r37.0<1>:ud r45.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$5.src}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) r174 r37 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r34.0<1>:ud r50.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r34 r54:8 0x0 0x0200F584 {A@1,$7} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r66.0<1>:f r66.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r67.0<1>:f r67.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r68.0<1>:f r68.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r69.0<1>:f r69.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r35.0<1>:ud r50.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) null r35 r62:8 0x0 0x0200F584 {A@1,$8} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r70.0<1>:f r70.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r71.0<1>:f r71.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r72.0<1>:f r72.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r73.0<1>:f r73.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r74.0<1>:f r74.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r75.0<1>:f r75.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r76.0<1>:f r76.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r77.0<1>:f r77.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mov (2|M0) r36.0<1>:ud r50.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r36 r70:8 0x0 0x0200F584 {A@1,$9} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r78.0<1>:f r78.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r79.0<1>:f r79.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r80.0<1>:f r80.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r82.0<1>:f r82.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r83.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r37.0<1>:ud r50.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) null r37 r78:8 0x0 0x0200F584 {A@1,$10} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r86.0<1>:f r86.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r34.0<1>:ud r51.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r34 r86:8 0x0 0x0200F584 {A@1,$11} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r98.0<1>:f r98.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r100.0<1>:f r100.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r101.0<1>:f r101.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r35.0<1>:ud r51.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) null r35 r94:8 0x0 0x0200F584 {A@1,$12} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r103.0<1>:f r103.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r104.0<1>:f r104.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r105.0<1>:f r105.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r106.0<1>:f r106.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r107.0<1>:f r107.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r108.0<1>:f r108.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r109.0<1>:f r109.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r36.0<1>:ud r51.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r36 r102:8 0x0 0x0200F584 {A@1,$13} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r110.0<1>:f r110.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r111.0<1>:f r111.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r112.0<1>:f r112.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r113.0<1>:f r113.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r114.0<1>:f r114.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r115.0<1>:f r115.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r116.0<1>:f r116.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r117.0<1>:f r117.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r37.0<1>:ud r51.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) null r37 r110:8 0x0 0x0200F584 {A@1,$14} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r118.0<1>:f r118.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r119.0<1>:f r119.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r120.0<1>:f r120.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r121.0<1>:f r121.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r122.0<1>:f r122.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r123.0<1>:f r123.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r124.0<1>:f r124.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r125.0<1>:f r125.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r34.0<1>:ud r52.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r34 r118:8 0x0 0x0200F584 {A@1,$15} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r126.0<1>:f r126.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r127.0<1>:f r127.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r128.0<1>:f r128.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r129.0<1>:f r129.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r130.0<1>:f r130.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r131.0<1>:f r131.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r132.0<1>:f r132.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r133.0<1>:f r133.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r35.0<1>:ud r52.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) null r35 r126:8 0x0 0x0200F584 {A@1,$0} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r134.0<1>:f r134.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r135.0<1>:f r135.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r136.0<1>:f r136.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r137.0<1>:f r137.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r138.0<1>:f r138.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r139.0<1>:f r139.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r140.0<1>:f r140.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r141.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r36.0<1>:ud r52.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r36 r134:8 0x0 0x0200F584 {A@1,$1} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r142.0<1>:f r142.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r143.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r144.0<1>:f r144.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r146.0<1>:f r146.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r147.0<1>:f r147.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r149.0<1>:f r149.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r37.0<1>:ud r52.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) null r37 r142:8 0x0 0x0200F584 {A@1,$2} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r150.0<1>:f r150.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r152.0<1>:f r152.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r153.0<1>:f r153.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r155.0<1>:f r155.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r156.0<1>:f r156.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r157.0<1>:f r157.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r34.0<1>:ud r53.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r34 r150:8 0x0 0x0200F584 {A@1,$3} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r158.0<1>:f r158.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r159.0<1>:f r159.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r160.0<1>:f r160.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r161.0<1>:f r161.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r162.0<1>:f r162.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r163.0<1>:f r163.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r164.0<1>:f r164.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r165.0<1>:f r165.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r35.0<1>:ud r53.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) null r35 r158:8 0x0 0x0200F584 {A@1,$4} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r166.0<1>:f r166.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r167.0<1>:f r167.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r168.0<1>:f r168.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r169.0<1>:f r169.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r170.0<1>:f r170.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r171.0<1>:f r171.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r172.0<1>:f r172.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r173.0<1>:f r173.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r36.0<1>:ud r53.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r36 r166:8 0x0 0x0200F584 {A@1,$5} // store.ugm.d32x64t.a64
(W)     mul (8|M0) r174.0<1>:f r174.0<1;1,0>:f r9.1<0;1,0>:f {$6.dst}
(W)     mul (8|M0) r175.0<1>:f r175.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r176.0<1>:f r176.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r177.0<1>:f r177.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r178.0<1>:f r178.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r179.0<1>:f r179.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r180.0<1>:f r180.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r181.0<1>:f r181.0<1;1,0>:f r9.1<0;1,0>:f
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r37.0<1>:ud r53.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r37 r174:8 0x0 0x0200F584 {A@1,$6} // store.ugm.d32x64t.a64
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     jmpi LEnd
LAny:
(W)     shr (1|M0) r5.6<1>:ud r2.0<0;1,0>:ud 7:w
(W)     shl (1|M0) r5.6<1>:ud r5.6<0;1,0>:ud 9:w {I@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.6<0;1,0>:ud 0x0:ud {I@1} // no whole block: nothing to do
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     mov (8|M0) r10.0<1>:ud 0x0:ud
(W)     mov (8|M0) r11.0<1>:ud 0x0:ud
(W)     mov (8|M0) r12.0<1>:ud 0x0:ud
(W)     mov (8|M0) r13.0<1>:ud 0x0:ud
(W)     mov (8|M0) r14.0<1>:ud 0x0:ud
(W)     mov (8|M0) r15.0<1>:ud 0x0:ud
(W)     mov (8|M0) r16.0<1>:ud 0x0:ud
(W)     mov (8|M0) r17.0<1>:ud 0x0:ud
(W)     mov (8|M0) r18.0<1>:ud 0x0:ud
(W)     mov (8|M0) r19.0<1>:ud 0x0:ud
(W)     mov (8|M0) r20.0<1>:ud 0x0:ud
(W)     mov (8|M0) r21.0<1>:ud 0x0:ud
(W)     mov (8|M0) r22.0<1>:ud 0x0:ud
(W)     mov (8|M0) r23.0<1>:ud 0x0:ud
(W)     mov (8|M0) r24.0<1>:ud 0x0:ud
(W)     mov (8|M0) r25.0<1>:ud 0x0:ud
(W)     mov (1|M0) r9.7<1>:ud 0x0:ud
(W)     sync.nop null {A@1}
LDot:
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w
(W)     addc (1|M0) r34.0<1>:ud r6.0<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r26.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r34.1<1>:ud r6.1<0;1,0>:ud r26.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r54 r34 null:0 0x0 0x0280F580 {A@1,$7} // load.ugm.d32x64t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 256:w {I@4}
(W)     addc (1|M0) r35.0<1>:ud r6.0<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r26.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r35.1<1>:ud r6.1<0;1,0>:ud r26.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r62 r35 null:0 0x0 0x0280F580 {A@1,$8} // load.ugm.d32x64t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r36.0<1>:ud r6.2<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r26.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r36.1<1>:ud r6.3<0;1,0>:ud r26.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r70 r36 null:0 0x0 0x0280F580 {A@1,$9} // load.ugm.d32x64t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 256:w {I@4}
(W)     addc (1|M0) r37.0<1>:ud r6.2<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r26.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r37.1<1>:ud r6.3<0;1,0>:ud r26.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r78 r37 null:0 0x0 0x0280F580 {A@1,$10} // load.ugm.d32x64t.a64
(W)     sync.nop null {$9.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r54.0<1;0>:f r70.0<1>:f {$7.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r55.0<1;0>:f r71.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r56.0<1;0>:f r72.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r57.0<1;0>:f r73.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r58.0<1;0>:f r74.0<1>:f
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r59.0<1;0>:f r75.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r60.0<1;0>:f r76.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r61.0<1;0>:f r77.0<1>:f
(W)     sync.nop null {$10.dst}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r62.0<1;0>:f r78.0<1>:f {$8.dst}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r63.0<1;0>:f r79.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r64.0<1;0>:f r80.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r65.0<1;0>:f r81.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r66.0<1;0>:f r82.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r67.0<1;0>:f r83.0<1>:f
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r68.0<1;0>:f r84.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r69.0<1;0>:f r85.0<1>:f
(W)     add (1|M0) r9.7<1>:ud r9.7<0;1,0>:ud 0x200:ud
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r9.7<0;1,0>:ud r5.6<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LDot
(W)     add (8|M0) r26.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.0<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r12.0<1;1,0>:f r13.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.1<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r14.0<1;1,0>:f r15.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.2<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r16.0<1;1,0>:f r17.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.3<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.4<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r20.0<1;1,0>:f r21.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.5<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r22.0<1;1,0>:f r23.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.6<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (8|M0) r26.0<1>:f r24.0<1;1,0>:f r25.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r27.0<1>:ud r26.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r27.0<1;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f {A@1}
(W)     add (1|M0) r27.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f {F@1}
(W)     add (1|M0) r28.7<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r28.0<0;1,0>:f 0.0:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r28.7<0;1,0>:f {F@1}
(W)     mul (1|M0) r26.1<1>:f r8.7<0;1,0>:f r9.0<0;1,0>:f {F@1}
(W&f1.1) cmp (1|M0) (eq)f1.1 null<1>:f r9.0<0;1,0>:f r8.1<0;1,0>:f {F@2}
(W)     mul (1|M0) r26.2<1>:f r26.1<0;1,0>:f r8.5<0;1,0>:f {F@2}
(W&~f1.1) sel (1|M0) r26.3<1>:f r26.2<0;1,0>:f 1.0:f {F@1}
(W)     sel (1|M0) (ge)f0.0 r26.4<1>:f (abs)r26.3<0;1,0>:f 1e-06:f {F@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r26.3<0;1,0>:f 0.0:f {F@1}
(W)     cmp (1|M0) (gt)f0.1 null<1>:f r26.3<0;1,0>:f 0.0:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.sqt (1|M0) r26.5<1>:f r26.4<0;1,0>:f {$11}
(W)     sync.nop null {$11.dst}
(W&f0.0) sel (1|M0) r26.6<1>:f -r26.5<0;1,0>:f 0.0:f {F@2}
(W&f0.1) sel (1|M0) r26.7<1>:f r26.5<0;1,0>:f r26.6<0;1,0>:f {F@1}
(W)     mul (1|M0) r27.0<1>:f r26.7<0;1,0>:f -1.442695e+00:f {F@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r26.7<0;1,0>:f 105.0:f {F@2}
(W)     cmp (1|M0) (lt)f0.1 null<1>:f r26.7<0;1,0>:f -105.0:f {F@3}
(W)     rndz (1|M0) r27.1<1>:f r27.0<0;1,0>:f {F@3}
(W)     mov (1|M0) r26.0<1>:ud 0xBF317200:ud {F@2}
(W)     mov (1|M0) r26.1<1>:ud 0xB5BFBE8E:ud {I@1}
(W)     mad (1|M0) r27.2<1>:f -r26.7<0;0>:f r26.0<0;0>:f r27.1<0>:f {A@1}
(W)     mad (1|M0) r27.3<1>:f r27.2<0;0>:f r26.1<0;0>:f r27.1<0>:f {A@1}
(W)     mul (1|M0) r27.4<1>:f r27.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r30.0<1>:f r27.1<0;1,0>:f {$12}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r31.0<1>:f r27.4<0;1,0>:f {$13}
(W)     sync.nop null {$12.dst}
(W)     sync.nop null {$13.dst}
(W)     mul (1|M0) r27.5<1>:f r30.0<0;1,0>:f r31.0<0;1,0>:f {F@1}
(W)     add (1|M0) r27.6<1>:f r27.5<0;1,0>:f 1.0:f {F@1}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r27.7<1>:f r27.6<0;1,0>:f {$14}
(W)     sync.nop null {$14.dst}
(W&~f0.0) sel (1|M0) r9.1<1>:f r27.7<0;1,0>:f 1.0:f {F@7}
(W&~f0.1) sel (1|M0) r9.1<1>:f r9.1<0;1,0>:f 0.0:f {F@1}
(W)     mov (1|M0) r9.7<1>:ud 0x0:ud {F@1}
(W)     sync.nop null {A@1}
LGate:
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w
(W)     addc (1|M0) r34.0<1>:ud r6.4<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r26.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r34.1<1>:ud r6.5<0;1,0>:ud r26.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r54 r34 null:0 0x0 0x0280F580 {A@1,$15} // load.ugm.d32x64t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 256:w {I@4}
(W)     addc (1|M0) r35.0<1>:ud r6.4<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r26.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r35.1<1>:ud r6.5<0;1,0>:ud r26.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r62 r35 null:0 0x0 0x0280F580 {A@1,$0} // load.ugm.d32x64t.a64
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r9.1<0;1,0>:f {$15.dst}
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r9.1<0;1,0>:f {$0.dst}
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r66.0<1>:f r66.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r67.0<1>:f r67.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r68.0<1>:f r68.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r69.0<1>:f r69.0<1;1,0>:f r9.1<0;1,0>:f
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r36.0<1>:ud r6.6<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r26.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r36.1<1>:ud r6.7<0;1,0>:ud r26.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r36 r54:8 0x0 0x0200F584 {A@1,$1} // store.ugm.d32x64t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 256:w {I@4}
(W)     addc (1|M0) r37.0<1>:ud r6.6<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r26.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r37.1<1>:ud r6.7<0;1,0>:ud r26.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r37 r62:8 0x0 0x0200F584 {A@1,$2} // store.ugm.d32x64t.a64
(W)     add (1|M0) r9.7<1>:ud r9.7<0;1,0>:ud 0x200:ud {F@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r9.7<0;1,0>:ud r5.6<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W&f0.0) jmpi LGate
LEnd:
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     sync.allwr null
(W)     mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r240 null:0 0x0 0x02000010 {EOT,A@1} // end of thread
LTail:
(W)     mov (16|M0)              null<1>:ud    0xECBF922A:ud                             
(W)     mov (16|M0)              null<1>:ud    0x2B104B4E:ud                             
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
        illegal                
        illegal                
        illegal                
