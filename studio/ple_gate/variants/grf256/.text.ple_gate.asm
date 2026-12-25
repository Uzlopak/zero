// ple_gate: the key and query norms, the gate and the convolution norm in one kernel. Baseline ../ple_gate.cl.
// kn = norm(key, nk), qn = norm(query, nq); gated = value * sigmoid(r(kn . qn / sqrt(width))); normed = norm(gated, nc),
// r(x) = sign(x) * sqrt(max(|x|, 1e-6)), norm(x, w) = x * rsqrt(sum(x^2) / width + epsilon) * w.
// SIMD8, 8 threads a row: grid (streams, tokens), group 64. width: a multiple of 128. Every sum keeps 128 chains, value i in chain
// i % 128; sixteen neighbours add as l + 8, 4, 2, 1, then the eight sums in order. normed may be key: a thread writes only what it alone read.
// 2,048 values have their own path; other widths take one block at a time.
L0:
(W)     mov (8|M0) r127.0<1>:ud 0x0:ud
(W)     and (1|M0) r127.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r127.2<1>:ud r127.2<0;1,0>:ud 0x0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r127 null:0 0x0 0x022843FD {A@1,$0} // the arguments past the first 32 bytes
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     sync.nop null {A@1}
(W)     sync.nop null {$0.dst}
(W)     and (1|M0) r4.7<1>:ud r0.2<0;1,0>:ud 0xFF:ud
(W)     mul (1|M0) r4.0<1>:ud r0.6<0;1,0>:ud r3.4<0;1,0>:uw {I@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r0.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r4.1<1>:ud r0.6<0;1,0>:ud {I@1}
(W)     mov (1|M0) r4.2<1>:ud r0.1<0;1,0>:ud {I@1}
(W)     mul (4|M0) r4.0<1>:ud r4.0<1;1,0>:ud r3.0<0;1,0>:uw {I@1}
(W)     shl (1|M0) r5.0<1>:ud r4.7<0;1,0>:ud 4:w {I@1}
(W)     add (4|M0) r4.0<1>:ud r4.0<1;1,0>:ud r5.0<0;1,0>:ud {I@1}
(W)     shr (4|M0) r5.0<1>:ud r4.0<1;1,0>:ud 30:w {I@1}
(W)     shl (4|M0) r4.0<1>:ud r4.0<1;1,0>:ud 2:w {I@2}
(W)     addc (1|M0) r6.0<1>:ud r4.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r6.1<1>:ud r14.0<0;0>:ud r5.0<0;0>:ud r1.1<0>:ud {I@1}
(W)     addc (1|M0) r14.0<1>:ud r4.0<0;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r6.2<1>:ud r14.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r6.3<1>:ud r14.0<0;0>:ud r5.0<0;0>:ud r1.3<0>:ud {I@1}
(W)     addc (1|M0) r14.0<1>:ud r4.1<0;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r6.4<1>:ud r14.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r6.5<1>:ud r14.0<0;0>:ud r5.1<0;0>:ud r1.5<0>:ud {I@1}
(W)     addc (1|M0) r14.0<1>:ud r4.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r6.6<1>:ud r14.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r6.7<1>:ud r14.0<0;0>:ud r5.0<0;0>:ud r1.7<0>:ud {I@1}
(W)     addc (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud r2.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r7.1<1>:ud r14.0<0;0>:ud r5.0<0;0>:ud r2.1<0>:ud {I@1}
(W)     addc (1|M0) r14.0<1>:ud r4.2<0;1,0>:ud r2.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r7.2<1>:ud r14.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r7.3<1>:ud r14.0<0;0>:ud r5.2<0;0>:ud r2.3<0>:ud {I@1}
(W)     addc (1|M0) r14.0<1>:ud r4.2<0;1,0>:ud r2.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r7.4<1>:ud r14.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r7.5<1>:ud r14.0<0;0>:ud r5.2<0;0>:ud r2.5<0>:ud {I@1}
(W)     addc (1|M0) r14.0<1>:ud r4.2<0;1,0>:ud r2.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r7.6<1>:ud r14.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r7.7<1>:ud r14.0<0;0>:ud r5.2<0;0>:ud r2.7<0>:ud {I@1}
(W)     mov (1|M0) r8.0<1>:f r3.0<0;1,0>:ud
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
(W)     cmp (1|M0) (ne)f1.0 null<1>:ud r3.0<0;1,0>:ud 0x800:ud
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     sync.allwr null
(W&f1.0) jmpi LAny
(W)     mov (8|M0) r20.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r21.0<1>:ud r20.0<1;1,0>:uw {I@1}
(W)     shl (8|M0) r21.0<1>:ud r21.0<1;1,0>:ud 9:w {I@1}
(W)     addc (8|M0) r15.0<1>:ud r21.0<1;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r26.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r26.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r27.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r27.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w {I@7}
(W)     addc (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r28.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r28.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r29.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r29.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     addc (8|M0) r15.0<1>:ud r21.0<1;1,0>:ud r6.2<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r30.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r30.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r31.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r31.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud r6.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r32.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r32.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r33.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r33.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     mov (2|M0) r22.0<1>:ud r26.0<1;1,0>:ud
(W)     send.ugm (1|M0) r34 r22 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r23.0<1>:ud r30.0<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) r66 r23 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r24.0<1>:ud r26.2<1;1,0>:ud
(W)     send.ugm (1|M0) r36 r24 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r25.0<1>:ud r30.2<1;1,0>:ud
(W)     send.ugm (1|M0) r68 r25 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r22.0<1>:ud r26.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r38 r22 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r23.0<1>:ud r30.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r70 r23 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r24.0<1>:ud r26.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r40 r24 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r25.0<1>:ud r30.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r72 r25 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r22.0<1>:ud r27.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r42 r22 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r23.0<1>:ud r31.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r74 r23 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r24.0<1>:ud r27.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r44 r24 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r25.0<1>:ud r31.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r76 r25 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r22.0<1>:ud r27.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r46 r22 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r23.0<1>:ud r31.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r78 r23 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r24.0<1>:ud r27.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r48 r24 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r25.0<1>:ud r31.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r80 r25 null:0 0x0 0x0220D580 {A@1,$2} // load.ugm.d32x16t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r22.0<1>:ud r28.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r50 r22 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r23.0<1>:ud r32.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) r82 r23 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r24.0<1>:ud r28.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) r52 r24 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r25.0<1>:ud r32.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) r84 r25 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r22.0<1>:ud r28.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) r54 r22 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r23.0<1>:ud r32.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r86 r23 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r24.0<1>:ud r28.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) r56 r24 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r25.0<1>:ud r32.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) r88 r25 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r22.0<1>:ud r29.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) r58 r22 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r23.0<1>:ud r33.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r90 r23 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r24.0<1>:ud r29.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) r60 r24 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r25.0<1>:ud r33.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r92 r25 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r22.0<1>:ud r29.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) r62 r22 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r23.0<1>:ud r33.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r94 r23 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r24.0<1>:ud r29.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$1.dst}
(W)     send.ugm (1|M0) r64 r24 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r25.0<1>:ud r33.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r96 r25 null:0 0x0 0x0220D580 {A@1,$2} // load.ugm.d32x16t.a64
(W)     addc (8|M0) r15.0<1>:ud r21.0<1;1,0>:ud r7.2<0;1,0>:ud {AccWrEn}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r7.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r26.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r26.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r27.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r27.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud r7.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r7.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r28.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r28.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r29.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r29.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     addc (8|M0) r15.0<1>:ud r21.0<1;1,0>:ud r7.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r7.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r30.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r30.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r31.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r31.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud r7.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r7.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r32.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r32.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r33.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r33.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     mul (8|M0) r10.0<1>:f r34.0<1;1,0>:f r34.0<1;1,0>:f
(W)     mul (8|M0) r11.0<1>:f r35.0<1;1,0>:f r35.0<1;1,0>:f
(W)     mul (8|M0) r12.0<1>:f r66.0<1;1,0>:f r66.0<1;1,0>:f
(W)     mul (8|M0) r13.0<1>:f r67.0<1;1,0>:f r67.0<1;1,0>:f
(W)     mov (2|M0) r22.0<1>:ud r26.0<1;1,0>:ud {$15.src}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r98 r22 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r23.0<1>:ud r30.0<1;1,0>:ud {I@7}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) r100 r23 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r36.0<1;0>:f r36.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r37.0<1;0>:f r37.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r68.0<1;0>:f r68.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r69.0<1;0>:f r69.0<1>:f {F@4}
(W)     mov (2|M0) r24.0<1>:ud r26.2<1;1,0>:ud {$1.src}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) r102 r24 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r25.0<1>:ud r30.2<1;1,0>:ud {$2.src}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) r104 r25 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r38.0<1;0>:f r38.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r39.0<1;0>:f r39.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r70.0<1;0>:f r70.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r71.0<1;0>:f r71.0<1>:f {F@4}
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r22.0<1>:ud r26.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) r106 r22 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r23.0<1>:ud r30.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r108 r23 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r40.0<1;0>:f r40.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r41.0<1;0>:f r41.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r72.0<1;0>:f r72.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r73.0<1;0>:f r73.0<1>:f {F@4}
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r24.0<1>:ud r26.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) r110 r24 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r25.0<1>:ud r30.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) r112 r25 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r42.0<1;0>:f r42.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r43.0<1;0>:f r43.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r74.0<1;0>:f r74.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r75.0<1;0>:f r75.0<1>:f {F@4}
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r22.0<1>:ud r27.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) r114 r22 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r23.0<1>:ud r31.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r116 r23 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r44.0<1;0>:f r44.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r45.0<1;0>:f r45.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r76.0<1;0>:f r76.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r77.0<1;0>:f r77.0<1>:f {F@4}
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r24.0<1>:ud r27.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) r118 r24 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r25.0<1>:ud r31.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r120 r25 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r46.0<1;0>:f r46.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r47.0<1;0>:f r47.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r78.0<1;0>:f r78.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r79.0<1;0>:f r79.0<1>:f {F@4}
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r22.0<1>:ud r27.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) r122 r22 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r23.0<1>:ud r31.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r124 r23 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r48.0<1;0>:f r48.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r49.0<1;0>:f r49.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r80.0<1;0>:f r80.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r81.0<1;0>:f r81.0<1>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r50.0<1;0>:f r50.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r51.0<1;0>:f r51.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r82.0<1;0>:f r82.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r83.0<1;0>:f r83.0<1>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r52.0<1;0>:f r52.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r53.0<1;0>:f r53.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r84.0<1;0>:f r84.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r85.0<1;0>:f r85.0<1>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r54.0<1;0>:f r54.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r55.0<1;0>:f r55.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r86.0<1;0>:f r86.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r87.0<1;0>:f r87.0<1>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r56.0<1;0>:f r56.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r57.0<1;0>:f r57.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r88.0<1;0>:f r88.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r89.0<1;0>:f r89.0<1>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r58.0<1;0>:f r58.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r59.0<1;0>:f r59.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r90.0<1;0>:f r90.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r91.0<1;0>:f r91.0<1>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r60.0<1;0>:f r60.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r61.0<1;0>:f r61.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r92.0<1;0>:f r92.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r93.0<1;0>:f r93.0<1>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r62.0<1;0>:f r62.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r63.0<1;0>:f r63.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r94.0<1;0>:f r94.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r95.0<1;0>:f r95.0<1>:f {F@4}
(W)     sync.nop null {$1.dst}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r64.0<1;0>:f r64.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r65.0<1;0>:f r65.0<1>:f {F@4}
(W)     sync.nop null {$2.dst}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r96.0<1;0>:f r96.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r97.0<1;0>:f r97.0<1>:f {F@4}
(W)     add (8|M0) r14.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f {F@3}
(W)     mov (4|M0) r15.0<1>:ud r14.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r14.0<1>:f r14.0<1;1,0>:f r15.0<1;1,0>:f {A@1}
(W)     add (1|M0) r15.0<1>:f r14.0<0;1,0>:f r14.2<0;1,0>:f {A@1}
(W)     add (1|M0) r15.1<1>:f r14.1<0;1,0>:f r14.3<0;1,0>:f {F@1}
(W)     add (1|M0) r16.0<1>:f r15.0<0;1,0>:f r15.1<0;1,0>:f {F@1}
(W)     add (8|M0) r14.0<1>:f r12.0<1;1,0>:f r13.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r15.0<1>:ud r14.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r14.0<1>:f r14.0<1;1,0>:f r15.0<1;1,0>:f {A@1}
(W)     add (1|M0) r15.0<1>:f r14.0<0;1,0>:f r14.2<0;1,0>:f {A@1}
(W)     add (1|M0) r15.1<1>:f r14.1<0;1,0>:f r14.3<0;1,0>:f {F@1}
(W)     add (1|M0) r17.0<1>:f r15.0<0;1,0>:f r15.1<0;1,0>:f {F@1}
(W)     sync.nop null {$13.src}
(W)     shl (1|M0) r24.0<1>:ud r4.7<0;1,0>:ud 2:w {I@6}
(W)     send.slm (1|M0) null r24 r16:1 0x0 0x02008504 {A@1,$1} // store.slm.d32x1t.a32
(W)     sync.nop null {$1.src}
(W)     sync.nop null {$14.src}
(W)     shl (1|M0) r25.0<1>:ud r4.7<0;1,0>:ud 2:w {I@6}
(W)     add (1|M0) r25.0<1>:ud r25.0<0;1,0>:ud 32:w {I@1}
(W)     send.slm (1|M0) null r25 r17:1 0x0 0x02008504 {A@1,$2} // store.slm.d32x1t.a32
(W)     sync.nop null {$2.src}
(W)     sync.nop null {$3.dst}
(W)     send.slm (1|M0) r19 r0 null:0 0x0 0x0210001F {$3} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r19.0<1;1,0>:ud {$3.dst}
(W)     mov (1|M0) r19.2<1>:ud 0x0:ud
(W)     mov (2|M0) r19.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     sync.nop null {$4.dst}
(W)     send.gtwy (1|M0) null r19 null:0 0x0 0x02000004 {A@1,$4} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r18.0<1>:ud 0:uw
(W)     sync.nop null {$5.dst}
(W)     send.slm (1|M0) r16 r18 null:0 0x0 0x0220D500 {A@1,$5} // load.slm.d32x16t.a32
(W)     add (1|M0) r9.0<1>:f r16.0<0;1,0>:f 0.0:f {$5.dst}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.7<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r17.0<0;1,0>:f 0.0:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.7<0;1,0>:f {F@1}
(W)     mul (1|M0) r14.0<1>:f r9.0<0;1,0>:f 0x3A000000:f {F@1}
(W)     add (1|M0) r14.1<1>:f r14.0<0;1,0>:f r3.1<0;1,0>:f {F@1}
(W)     sync.nop null {$6.dst}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r9.2<1>:f r14.1<0;1,0>:f {$6}
(W)     sync.nop null {$6.dst}
(W)     mul (1|M0) r14.0<1>:f r9.1<0;1,0>:f 0x3A000000:f {F@1}
(W)     add (1|M0) r14.1<1>:f r14.0<0;1,0>:f r3.1<0;1,0>:f {F@1}
(W)     sync.nop null {$7.dst}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r9.3<1>:f r14.1<0;1,0>:f {$7}
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r9.2<0;1,0>:f {$7.dst}
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r66.0<1>:f r66.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r67.0<1>:f r67.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r98.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r99.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r66.0<1>:f r66.0<1;1,0>:f r100.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r67.0<1>:f r67.0<1;1,0>:f r101.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r10.0<1>:f r34.0<1;1,0>:f r66.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r11.0<1>:f r35.0<1;1,0>:f r67.0<1;1,0>:f {F@2}
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r22.0<1>:ud r27.6<1;1,0>:ud {I@7}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r98 r22 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r23.0<1>:ud r31.6<1;1,0>:ud {I@7}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) r100 r23 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r36.0<1>:f r36.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r37.0<1>:f r37.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r68.0<1>:f r68.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r69.0<1>:f r69.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r36.0<1>:f r36.0<1;1,0>:f r102.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r37.0<1>:f r37.0<1;1,0>:f r103.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r68.0<1>:f r68.0<1;1,0>:f r104.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r69.0<1>:f r69.0<1;1,0>:f r105.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r36.0<1;0>:f r68.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r37.0<1;0>:f r69.0<1>:f {F@2}
(W)     mov (2|M0) r24.0<1>:ud r28.0<1;1,0>:ud {I@7}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) r102 r24 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r25.0<1>:ud r32.0<1;1,0>:ud {I@7}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) r104 r25 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r70.0<1>:f r70.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r71.0<1>:f r71.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r106.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r107.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r70.0<1>:f r70.0<1;1,0>:f r108.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r71.0<1>:f r71.0<1;1,0>:f r109.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r38.0<1;0>:f r70.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r39.0<1;0>:f r71.0<1>:f {F@2}
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r22.0<1>:ud r28.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r106 r22 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r23.0<1>:ud r32.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) r108 r23 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r72.0<1>:f r72.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r73.0<1>:f r73.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r110.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r111.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r72.0<1>:f r72.0<1;1,0>:f r112.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r73.0<1>:f r73.0<1;1,0>:f r113.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r40.0<1;0>:f r72.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r41.0<1;0>:f r73.0<1>:f {F@2}
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r24.0<1>:ud r28.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r110 r24 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r25.0<1>:ud r32.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) r112 r25 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r74.0<1>:f r74.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r75.0<1>:f r75.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r114.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r115.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r74.0<1>:f r74.0<1;1,0>:f r116.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r75.0<1>:f r75.0<1;1,0>:f r117.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r42.0<1;0>:f r74.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r43.0<1;0>:f r75.0<1>:f {F@2}
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r22.0<1>:ud r28.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r114 r22 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r23.0<1>:ud r32.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r116 r23 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r76.0<1>:f r76.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r77.0<1>:f r77.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r118.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r119.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r76.0<1>:f r76.0<1;1,0>:f r120.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r77.0<1>:f r77.0<1;1,0>:f r121.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r44.0<1;0>:f r76.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r45.0<1;0>:f r77.0<1>:f {F@2}
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r24.0<1>:ud r29.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r118 r24 null:0 0x0 0x0220D580 {A@1,$2} // load.ugm.d32x16t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r25.0<1>:ud r33.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r120 r25 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r78.0<1>:f r78.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r79.0<1>:f r79.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r122.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r123.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r78.0<1>:f r78.0<1;1,0>:f r124.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r79.0<1>:f r79.0<1;1,0>:f r125.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r46.0<1;0>:f r78.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r47.0<1;0>:f r79.0<1>:f {F@2}
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r22.0<1>:ud r29.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$4.src}
(W)     send.ugm (1|M0) r122 r22 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r23.0<1>:ud r33.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r124 r23 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r80.0<1>:f r80.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$8.dst}
(W)     mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r98.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r99.0<1;1,0>:f {F@4}
(W)     sync.nop null {$9.dst}
(W)     mul (8|M0) r80.0<1>:f r80.0<1;1,0>:f r100.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r101.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r48.0<1;0>:f r80.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r49.0<1;0>:f r81.0<1>:f {F@2}
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r24.0<1>:ud r29.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r98 r24 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r25.0<1>:ud r33.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r100 r25 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r82.0<1>:f r82.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r83.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$10.dst}
(W)     mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r102.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r103.0<1;1,0>:f {F@4}
(W)     sync.nop null {$11.dst}
(W)     mul (8|M0) r82.0<1>:f r82.0<1;1,0>:f r104.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r83.0<1>:f r83.0<1;1,0>:f r105.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r50.0<1;0>:f r82.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r51.0<1;0>:f r83.0<1>:f {F@2}
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r22.0<1>:ud r29.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r102 r22 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r23.0<1>:ud r33.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r104 r23 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$12.dst}
(W)     mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r106.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r107.0<1;1,0>:f {F@4}
(W)     sync.nop null {$13.dst}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r108.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r109.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r52.0<1;0>:f r84.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r53.0<1;0>:f r85.0<1>:f {F@2}
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r86.0<1>:f r86.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$14.dst}
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r110.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r111.0<1;1,0>:f {F@4}
(W)     sync.nop null {$15.dst}
(W)     mul (8|M0) r86.0<1>:f r86.0<1;1,0>:f r112.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r113.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r54.0<1;0>:f r86.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r55.0<1;0>:f r87.0<1>:f {F@2}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r114.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r115.0<1;1,0>:f {F@4}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r116.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r117.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r56.0<1;0>:f r88.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r57.0<1;0>:f r89.0<1>:f {F@2}
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$2.dst}
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r118.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r119.0<1;1,0>:f {F@4}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r120.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r121.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r58.0<1;0>:f r90.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r59.0<1;0>:f r91.0<1>:f {F@2}
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$4.dst}
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r122.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r123.0<1;1,0>:f {F@4}
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r124.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r125.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r60.0<1;0>:f r92.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r61.0<1;0>:f r93.0<1>:f {F@2}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r98.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r99.0<1;1,0>:f {F@4}
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r100.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r101.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r62.0<1;0>:f r94.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r63.0<1;0>:f r95.0<1>:f {F@2}
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$8.dst}
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r102.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r103.0<1;1,0>:f {F@4}
(W)     sync.nop null {$9.dst}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r104.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r105.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r64.0<1;0>:f r96.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r65.0<1;0>:f r97.0<1>:f {F@2}
(W)     addc (8|M0) r15.0<1>:ud r21.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r26.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r26.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r27.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r27.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r28.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r28.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r29.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r29.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     addc (8|M0) r15.0<1>:ud r21.0<1;1,0>:ud r7.6<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r7.7<0;1,0>:ud {I@1}
(W)     mov (4|M0) r30.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r30.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r31.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r31.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud r7.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r7.7<0;1,0>:ud {I@1}
(W)     mov (4|M0) r32.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r32.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r33.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r33.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     mov (2|M0) r24.0<1>:ud r26.0<1;1,0>:ud
(W)     send.ugm (1|M0) r34 r24 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r25.0<1>:ud r30.0<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) r66 r25 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r22.0<1>:ud r26.2<1;1,0>:ud
(W)     send.ugm (1|M0) r36 r22 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r23.0<1>:ud r30.2<1;1,0>:ud
(W)     send.ugm (1|M0) r68 r23 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r24.0<1>:ud r26.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r38 r24 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r25.0<1>:ud r30.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r70 r25 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r22.0<1>:ud r26.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r40 r22 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r23.0<1>:ud r30.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r72 r23 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r24.0<1>:ud r27.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r42 r24 null:0 0x0 0x0220D580 {A@1,$2} // load.ugm.d32x16t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r25.0<1>:ud r31.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r74 r25 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r22.0<1>:ud r27.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r44 r22 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r23.0<1>:ud r31.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r76 r23 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r24.0<1>:ud r27.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r46 r24 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r25.0<1>:ud r31.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r78 r25 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r22.0<1>:ud r27.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r48 r22 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r23.0<1>:ud r31.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r80 r23 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r24.0<1>:ud r28.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) r50 r24 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r25.0<1>:ud r32.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) r82 r25 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r22.0<1>:ud r28.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r52 r22 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r23.0<1>:ud r32.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) r84 r23 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r24.0<1>:ud r28.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r54 r24 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r25.0<1>:ud r32.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) r86 r25 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r22.0<1>:ud r28.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r56 r22 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r23.0<1>:ud r32.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$1.dst}
(W)     send.ugm (1|M0) r88 r23 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r24.0<1>:ud r29.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r58 r24 null:0 0x0 0x0220D580 {A@1,$2} // load.ugm.d32x16t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r25.0<1>:ud r33.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r90 r25 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r22.0<1>:ud r29.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) r60 r22 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r23.0<1>:ud r33.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) r92 r23 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r24.0<1>:ud r29.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) r62 r24 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r25.0<1>:ud r33.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) r94 r25 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r22.0<1>:ud r29.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r64 r22 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r23.0<1>:ud r33.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) r96 r23 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64
(W)     addc (8|M0) r15.0<1>:ud r21.0<1;1,0>:ud r6.6<0;1,0>:ud {AccWrEn}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.7<0;1,0>:ud {I@1}
(W)     mov (4|M0) r26.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r26.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r27.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r27.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud r6.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.7<0;1,0>:ud {I@1}
(W)     mov (4|M0) r28.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r28.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r29.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r29.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     addc (8|M0) r15.0<1>:ud r21.0<1;1,0>:ud r7.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r7.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r30.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r30.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r31.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r31.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r14.0<1>:ud r21.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud r7.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r7.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r32.0<2>:ud r15.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r32.1<2>:ud r16.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r33.0<2>:ud r15.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r33.1<2>:ud r16.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r14.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r15.0<1>:ud r14.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r14.0<1>:f r14.0<1;1,0>:f r15.0<1;1,0>:f {A@1}
(W)     add (1|M0) r15.0<1>:f r14.0<0;1,0>:f r14.2<0;1,0>:f {A@1}
(W)     add (1|M0) r15.1<1>:f r14.1<0;1,0>:f r14.3<0;1,0>:f {F@1}
(W)     add (1|M0) r16.0<1>:f r15.0<0;1,0>:f r15.1<0;1,0>:f {A@1}
(W)     shl (1|M0) r24.0<1>:ud r4.7<0;1,0>:ud 2:w {$6.src}
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 64:w {I@1}
(W)     sync.nop null {$10.dst}
(W)     send.slm (1|M0) null r24 r16:1 0x0 0x02008504 {A@1,$10} // store.slm.d32x1t.a32
(W)     sync.nop null {$10.src}
(W)     sync.nop null {$11.dst}
(W)     send.slm (1|M0) r19 r0 null:0 0x0 0x0210001F {$11} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r19.0<1;1,0>:ud {$11.dst}
(W)     mov (1|M0) r19.2<1>:ud 0x0:ud
(W)     mov (2|M0) r19.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     sync.nop null {$12.dst}
(W)     send.gtwy (1|M0) null r19 null:0 0x0 0x02000004 {A@1,$12} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r18.0<1>:ud 64:uw
(W)     sync.nop null {$13.dst}
(W)     send.slm (1|M0) r16 r18 null:0 0x0 0x0210C500 {A@1,$13} // load.slm.d32x8t.a32
(W)     add (1|M0) r9.0<1>:f r16.0<0;1,0>:f 0.0:f {$13.dst}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.7<0;1,0>:f {F@1}
(W)     mul (1|M0) r14.1<1>:f r8.7<0;1,0>:f r9.0<0;1,0>:f {F@1}
(W&f1.1) cmp (1|M0) (eq)f1.1 null<1>:f r9.0<0;1,0>:f r8.1<0;1,0>:f {F@2}
(W)     mul (1|M0) r14.2<1>:f r14.1<0;1,0>:f r8.5<0;1,0>:f {F@2}
(W&~f1.1) sel (1|M0) r14.3<1>:f r14.2<0;1,0>:f 1.0:f {F@1}
(W)     sel (1|M0) (ge)f0.0 r14.4<1>:f (abs)r14.3<0;1,0>:f 1e-06:f {F@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r14.3<0;1,0>:f 0.0:f {F@1}
(W)     cmp (1|M0) (gt)f0.1 null<1>:f r14.3<0;1,0>:f 0.0:f {F@2}
(W)     sync.nop null {$14.dst}
(W)     sync.nop null {A@1}
(W)     math.sqt (1|M0) r14.5<1>:f r14.4<0;1,0>:f {$14}
(W)     sync.nop null {$14.dst}
(W&f0.0) sel (1|M0) r14.6<1>:f -r14.5<0;1,0>:f 0.0:f {F@2}
(W&f0.1) sel (1|M0) r14.7<1>:f r14.5<0;1,0>:f r14.6<0;1,0>:f {F@1}
(W)     mul (1|M0) r15.0<1>:f r14.7<0;1,0>:f -1.442695e+00:f {F@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r14.7<0;1,0>:f 105.0:f {F@2}
(W)     cmp (1|M0) (lt)f0.1 null<1>:f r14.7<0;1,0>:f -105.0:f {F@3}
(W)     rndz (1|M0) r15.1<1>:f r15.0<0;1,0>:f {F@3}
(W)     mov (1|M0) r14.0<1>:ud 0xBF317200:ud {F@2}
(W)     mov (1|M0) r14.1<1>:ud 0xB5BFBE8E:ud {I@1}
(W)     mad (1|M0) r15.2<1>:f -r14.7<0;0>:f r14.0<0;0>:f r15.1<0>:f {A@1}
(W)     mad (1|M0) r15.3<1>:f r15.2<0;0>:f r14.1<0;0>:f r15.1<0>:f {A@1}
(W)     mul (1|M0) r15.4<1>:f r15.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     sync.nop null {$15.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r18.0<1>:f r15.1<0;1,0>:f {$15}
(W)     sync.nop null {$12.src}
(W)     sync.nop null {$0.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r19.0<1>:f r15.4<0;1,0>:f {$0}
(W)     sync.nop null {$15.dst}
(W)     sync.nop null {$0.dst}
(W)     mul (1|M0) r15.5<1>:f r18.0<0;1,0>:f r19.0<0;1,0>:f {F@1}
(W)     add (1|M0) r15.6<1>:f r15.5<0;1,0>:f 1.0:f {F@1}
(W)     sync.nop null {$1.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r15.7<1>:f r15.6<0;1,0>:f {$1}
(W)     sync.nop null {$1.dst}
(W&~f0.0) sel (1|M0) r9.1<1>:f r15.7<0;1,0>:f 1.0:f {F@7}
(W&~f0.1) sel (1|M0) r9.1<1>:f r9.1<0;1,0>:f 0.0:f {F@1}
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r9.1<0;1,0>:f {F@1}
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r9.1<0;1,0>:f {F@2}
(W)     mul (8|M0) r10.0<1>:f r34.0<1;1,0>:f r34.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r11.0<1>:f r35.0<1;1,0>:f r35.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r25.0<1>:ud r26.0<1;1,0>:ud {$7.src}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) null r25 r34:2 0x0 0x0200D584 {A@1,$2} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r36.0<1>:f r36.0<1;1,0>:f r9.1<0;1,0>:f {F@5}
(W)     mul (8|M0) r37.0<1>:f r37.0<1;1,0>:f r9.1<0;1,0>:f {F@6}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r36.0<1;0>:f r36.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r37.0<1;0>:f r37.0<1>:f {F@2}
(W)     mov (2|M0) r22.0<1>:ud r26.2<1;1,0>:ud {$8.src}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) null r22 r36:2 0x0 0x0200D584 {A@1,$3} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r9.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r9.1<0;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r38.0<1;0>:f r38.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r39.0<1;0>:f r39.0<1>:f {F@2}
(W)     mov (2|M0) r23.0<1>:ud r26.4<1;1,0>:ud {$9.src}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) null r23 r38:2 0x0 0x0200D584 {A@1,$4} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r40.0<1;0>:f r40.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r41.0<1;0>:f r41.0<1>:f {F@2}
(W)     mov (2|M0) r24.0<1>:ud r26.6<1;1,0>:ud {I@7}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) null r24 r40:2 0x0 0x0200D584 {A@1,$5} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r42.0<1;0>:f r42.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r43.0<1;0>:f r43.0<1>:f {F@2}
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r25.0<1>:ud r27.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) null r25 r42:2 0x0 0x0200D584 {A@1,$6} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r44.0<1;0>:f r44.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r45.0<1;0>:f r45.0<1>:f {F@2}
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r22.0<1>:ud r27.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) null r22 r44:2 0x0 0x0200D584 {A@1,$7} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r46.0<1;0>:f r46.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r47.0<1;0>:f r47.0<1>:f {F@2}
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r23.0<1>:ud r27.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) null r23 r46:2 0x0 0x0200D584 {A@1,$8} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r48.0<1;0>:f r48.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r49.0<1;0>:f r49.0<1>:f {F@2}
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r24.0<1>:ud r27.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) null r24 r48:2 0x0 0x0200D584 {A@1,$9} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r50.0<1;0>:f r50.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r51.0<1;0>:f r51.0<1>:f {F@2}
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r25.0<1>:ud r28.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r25 r50:2 0x0 0x0200D584 {A@1,$10} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r52.0<1;0>:f r52.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r53.0<1;0>:f r53.0<1>:f {F@2}
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r22.0<1>:ud r28.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r22 r52:2 0x0 0x0200D584 {A@1,$11} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r54.0<1;0>:f r54.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r55.0<1;0>:f r55.0<1>:f {F@2}
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r23.0<1>:ud r28.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r23 r54:2 0x0 0x0200D584 {A@1,$12} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r56.0<1;0>:f r56.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r57.0<1;0>:f r57.0<1>:f {F@2}
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r24.0<1>:ud r28.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r24 r56:2 0x0 0x0200D584 {A@1,$13} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r58.0<1;0>:f r58.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r59.0<1;0>:f r59.0<1>:f {F@2}
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r25.0<1>:ud r29.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r25 r58:2 0x0 0x0200D584 {A@1,$14} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r60.0<1;0>:f r60.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r61.0<1;0>:f r61.0<1>:f {F@2}
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r22.0<1>:ud r29.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r22 r60:2 0x0 0x0200D584 {A@1,$15} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r62.0<1;0>:f r62.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r63.0<1;0>:f r63.0<1>:f {F@2}
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r23.0<1>:ud r29.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r23 r62:2 0x0 0x0200D584 {A@1,$0} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r64.0<1;0>:f r64.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r65.0<1;0>:f r65.0<1>:f {F@2}
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r24.0<1>:ud r29.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r24 r64:2 0x0 0x0200D584 {A@1,$1} // store.ugm.d32x16t.a64
(W)     add (8|M0) r14.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f {F@1}
(W)     mov (4|M0) r15.0<1>:ud r14.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r14.0<1>:f r14.0<1;1,0>:f r15.0<1;1,0>:f {A@1}
(W)     add (1|M0) r15.0<1>:f r14.0<0;1,0>:f r14.2<0;1,0>:f {A@1}
(W)     add (1|M0) r15.1<1>:f r14.1<0;1,0>:f r14.3<0;1,0>:f {F@1}
(W)     add (1|M0) r16.0<1>:f r15.0<0;1,0>:f r15.1<0;1,0>:f {F@1}
(W)     sync.nop null {$14.src}
(W)     shl (1|M0) r25.0<1>:ud r4.7<0;1,0>:ud 2:w {I@5}
(W)     add (1|M0) r25.0<1>:ud r25.0<0;1,0>:ud 96:w {I@1}
(W)     send.slm (1|M0) null r25 r16:1 0x0 0x02008504 {A@1,$2} // store.slm.d32x1t.a32
(W)     sync.nop null {$2.src}
(W)     send.slm (1|M0) r19 r0 null:0 0x0 0x0210001F {$3} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r19.0<1;1,0>:ud {$3.dst}
(W)     mov (1|M0) r19.2<1>:ud 0x0:ud
(W)     mov (2|M0) r19.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     send.gtwy (1|M0) null r19 null:0 0x0 0x02000004 {A@1,$4} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r18.0<1>:ud 96:uw
(W)     send.slm (1|M0) r16 r18 null:0 0x0 0x0210C500 {A@1,$5} // load.slm.d32x8t.a32
(W)     add (1|M0) r9.0<1>:f r16.0<0;1,0>:f 0.0:f {$5.dst}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.7<0;1,0>:f {F@1}
(W)     mul (1|M0) r14.0<1>:f r9.0<0;1,0>:f 0x3A000000:f {F@1}
(W)     add (1|M0) r14.1<1>:f r14.0<0;1,0>:f r3.1<0;1,0>:f {F@1}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r9.2<1>:f r14.1<0;1,0>:f {$6}
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r9.2<0;1,0>:f {$6.dst}
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r66.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r67.0<1;1,0>:f {F@2}
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r22.0<1>:ud r30.0<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) null r22 r34:2 0x0 0x0200D584 {A@1,$7} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r36.0<1>:f r36.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r37.0<1>:f r37.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r36.0<1>:f r36.0<1;1,0>:f r68.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r37.0<1>:f r37.0<1;1,0>:f r69.0<1;1,0>:f {F@2}
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r23.0<1>:ud r30.2<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) null r23 r36:2 0x0 0x0200D584 {A@1,$8} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r70.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r71.0<1;1,0>:f {F@2}
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r24.0<1>:ud r30.4<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) null r24 r38:2 0x0 0x0200D584 {A@1,$9} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r72.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r73.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r25.0<1>:ud r30.6<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) null r25 r40:2 0x0 0x0200D584 {A@1,$10} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r74.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r75.0<1;1,0>:f {F@2}
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r22.0<1>:ud r31.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r22 r42:2 0x0 0x0200D584 {A@1,$11} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r76.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r77.0<1;1,0>:f {F@2}
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r23.0<1>:ud r31.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r23 r44:2 0x0 0x0200D584 {A@1,$12} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r78.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r79.0<1;1,0>:f {F@2}
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r24.0<1>:ud r31.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r24 r46:2 0x0 0x0200D584 {A@1,$13} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r80.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r81.0<1;1,0>:f {F@2}
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r25.0<1>:ud r31.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r25 r48:2 0x0 0x0200D584 {A@1,$14} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r82.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r83.0<1;1,0>:f {F@2}
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r22.0<1>:ud r32.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r22 r50:2 0x0 0x0200D584 {A@1,$15} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r84.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r85.0<1;1,0>:f {F@2}
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r23.0<1>:ud r32.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r23 r52:2 0x0 0x0200D584 {A@1,$0} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r86.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r87.0<1;1,0>:f {F@2}
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r24.0<1>:ud r32.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r24 r54:2 0x0 0x0200D584 {A@1,$1} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r89.0<1;1,0>:f {F@2}
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r25.0<1>:ud r32.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r25 r56:2 0x0 0x0200D584 {A@1,$2} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r90.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r91.0<1;1,0>:f {F@2}
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r22.0<1>:ud r33.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r22 r58:2 0x0 0x0200D584 {A@1,$3} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r92.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r93.0<1;1,0>:f {F@2}
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r23.0<1>:ud r33.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$4.src}
(W)     send.ugm (1|M0) null r23 r60:2 0x0 0x0200D584 {A@1,$4} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r94.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r95.0<1;1,0>:f {F@2}
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r24.0<1>:ud r33.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r24 r62:2 0x0 0x0200D584 {A@1,$5} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r96.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r97.0<1;1,0>:f {F@2}
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r25.0<1>:ud r33.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r25 r64:2 0x0 0x0200D584 {A@1,$6} // store.ugm.d32x16t.a64
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     jmpi LEnd
LAny:
(W)     shr (1|M0) r5.6<1>:ud r3.0<0;1,0>:ud 7:w
(W)     shl (1|M0) r5.6<1>:ud r5.6<0;1,0>:ud 9:w {I@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.6<0;1,0>:ud 0x0:ud {I@1} // no whole block: nothing to do
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     mov (8|M0) r10.0<1>:ud 0x0:ud
(W)     mov (8|M0) r11.0<1>:ud 0x0:ud
(W)     mov (8|M0) r12.0<1>:ud 0x0:ud
(W)     mov (8|M0) r13.0<1>:ud 0x0:ud
(W)     mov (1|M0) r9.7<1>:ud 0x0:ud
(W)     sync.nop null {A@1}
LNorms:
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w
(W)     addc (1|M0) r22.0<1>:ud r6.0<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r22.1<1>:ud r6.1<0;1,0>:ud r14.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r34 r22 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r23.0<1>:ud r6.2<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r23.1<1>:ud r6.3<0;1,0>:ud r14.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r36 r23 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r34.0<1;0>:f r34.0<1>:f {$7.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r35.0<1;0>:f r35.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r36.0<1;0>:f r36.0<1>:f {$8.dst}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r37.0<1;0>:f r37.0<1>:f
(W)     add (1|M0) r9.7<1>:ud r9.7<0;1,0>:ud 0x200:ud
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r9.7<0;1,0>:ud r5.6<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LNorms
(W)     add (8|M0) r14.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f
(W)     mov (4|M0) r15.0<1>:ud r14.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r14.0<1>:f r14.0<1;1,0>:f r15.0<1;1,0>:f {A@1}
(W)     add (1|M0) r15.0<1>:f r14.0<0;1,0>:f r14.2<0;1,0>:f {A@1}
(W)     add (1|M0) r15.1<1>:f r14.1<0;1,0>:f r14.3<0;1,0>:f {F@1}
(W)     add (1|M0) r16.0<1>:f r15.0<0;1,0>:f r15.1<0;1,0>:f {F@1}
(W)     add (8|M0) r14.0<1>:f r12.0<1;1,0>:f r13.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r15.0<1>:ud r14.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r14.0<1>:f r14.0<1;1,0>:f r15.0<1;1,0>:f {A@1}
(W)     add (1|M0) r15.0<1>:f r14.0<0;1,0>:f r14.2<0;1,0>:f {A@1}
(W)     add (1|M0) r15.1<1>:f r14.1<0;1,0>:f r14.3<0;1,0>:f {F@1}
(W)     add (1|M0) r17.0<1>:f r15.0<0;1,0>:f r15.1<0;1,0>:f {F@1}
(W)     shl (1|M0) r24.0<1>:ud r4.7<0;1,0>:ud 2:w
(W)     send.slm (1|M0) null r24 r16:1 0x0 0x02008504 {A@1,$9} // store.slm.d32x1t.a32
(W)     sync.nop null {$9.src}
(W)     shl (1|M0) r25.0<1>:ud r4.7<0;1,0>:ud 2:w
(W)     add (1|M0) r25.0<1>:ud r25.0<0;1,0>:ud 32:w {I@1}
(W)     send.slm (1|M0) null r25 r17:1 0x0 0x02008504 {A@1,$10} // store.slm.d32x1t.a32
(W)     sync.nop null {$10.src}
(W)     send.slm (1|M0) r19 r0 null:0 0x0 0x0210001F {$11} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r19.0<1;1,0>:ud {$11.dst}
(W)     mov (1|M0) r19.2<1>:ud 0x0:ud
(W)     mov (2|M0) r19.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     send.gtwy (1|M0) null r19 null:0 0x0 0x02000004 {A@1,$12} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r18.0<1>:ud 0:uw
(W)     send.slm (1|M0) r16 r18 null:0 0x0 0x0220D500 {A@1,$13} // load.slm.d32x16t.a32
(W)     add (1|M0) r9.0<1>:f r16.0<0;1,0>:f 0.0:f {$13.dst}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.7<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r17.0<0;1,0>:f 0.0:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r17.7<0;1,0>:f {F@1}
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     mov (1|M0) r14.2<1>:f r3.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r14.5<1>:ud 0x4F800000:ud {A@1}
(W)     and (1|M0) (eq)f0.1 null<1>:d r14.2<0;1,0>:d 8388607:d {A@1}
(W)     and (1|M0) (eq)f0.0 r14.3<1>:d r14.2<0;1,0>:d 2139095040:d {A@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r14.3<0;1,0>:ud 0x64000000:ud {A@1}
(W&f0.0) sel (1|M0) r14.4<1>:f r14.5<0;1,0>:f 1.0:f {A@1}
(W&~f0.1) cmp (1|M0) (eq)f0.1 null<1>:d r14.3<0;1,0>:d 0:w {A@1}
(W&~f1.0) sel (1|M0) r14.4<1>:f r14.4<0;1,0>:f 0x2F800000:f {A@1}
(W)     mul (1|M0) r14.3<1>:f r14.2<0;1,0>:f r14.4<0;1,0>:f {A@1}
(W)     not (1|M0) f1.0<1>:uw f0.1<0;1,0>:uw {A@1}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r14.5<1>:f r14.3<0;1,0>:f {$9}
(W)     sync.nop null {$9.dst}
(W)     mul (1|M0) r14.5<1>:f r14.5<0;1,0>:f r9.0<0;1,0>:f {A@1}
(W&f1.0) cmp (1|M0) (eq)f1.0 null<1>:f r9.0<0;1,0>:f r14.2<0;1,0>:f {A@1}
(W)     mul (1|M0) r14.2<1>:f r14.5<0;1,0>:f r14.4<0;1,0>:f {A@1}
(W&~f1.0) sel (1|M0) r14.2<1>:f r14.2<0;1,0>:f 1.0:f {A@1}
(W)     add (1|M0) r14.2<1>:f r14.2<0;1,0>:f r3.1<0;1,0>:f {A@1}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r9.2<1>:f r14.2<0;1,0>:f {$10}
(W)     sync.nop null {$10.dst}
(W)     sync.nop null {A@1}
(W)     mov (1|M0) r14.2<1>:f r3.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r14.5<1>:ud 0x4F800000:ud {A@1}
(W)     and (1|M0) (eq)f0.1 null<1>:d r14.2<0;1,0>:d 8388607:d {A@1}
(W)     and (1|M0) (eq)f0.0 r14.3<1>:d r14.2<0;1,0>:d 2139095040:d {A@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r14.3<0;1,0>:ud 0x64000000:ud {A@1}
(W&f0.0) sel (1|M0) r14.4<1>:f r14.5<0;1,0>:f 1.0:f {A@1}
(W&~f0.1) cmp (1|M0) (eq)f0.1 null<1>:d r14.3<0;1,0>:d 0:w {A@1}
(W&~f1.0) sel (1|M0) r14.4<1>:f r14.4<0;1,0>:f 0x2F800000:f {A@1}
(W)     mul (1|M0) r14.3<1>:f r14.2<0;1,0>:f r14.4<0;1,0>:f {A@1}
(W)     not (1|M0) f1.0<1>:uw f0.1<0;1,0>:uw {A@1}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r14.5<1>:f r14.3<0;1,0>:f {$9}
(W)     sync.nop null {$9.dst}
(W)     mul (1|M0) r14.5<1>:f r14.5<0;1,0>:f r9.1<0;1,0>:f {A@1}
(W&f1.0) cmp (1|M0) (eq)f1.0 null<1>:f r9.1<0;1,0>:f r14.2<0;1,0>:f {A@1}
(W)     mul (1|M0) r14.2<1>:f r14.5<0;1,0>:f r14.4<0;1,0>:f {A@1}
(W&~f1.0) sel (1|M0) r14.2<1>:f r14.2<0;1,0>:f 1.0:f {A@1}
(W)     add (1|M0) r14.2<1>:f r14.2<0;1,0>:f r3.1<0;1,0>:f {A@1}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r9.3<1>:f r14.2<0;1,0>:f {$10}
(W)     sync.nop null {$10.dst}
(W)     mov (8|M0) r10.0<1>:ud 0x0:ud
(W)     mov (8|M0) r11.0<1>:ud 0x0:ud
(W)     mov (1|M0) r9.7<1>:ud 0x0:ud
(W)     sync.nop null {A@1}
LDot:
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w
(W)     addc (1|M0) r22.0<1>:ud r6.0<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r22.1<1>:ud r6.1<0;1,0>:ud r14.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r34 r22 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r23.0<1>:ud r6.2<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r23.1<1>:ud r6.3<0;1,0>:ud r14.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r36 r23 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r24.0<1>:ud r7.2<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r24.1<1>:ud r7.3<0;1,0>:ud r14.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r38 r24 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r25.0<1>:ud r7.4<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r25.1<1>:ud r7.5<0;1,0>:ud r14.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r40 r25 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r9.2<0;1,0>:f {$14.dst}
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r36.0<1>:f r36.0<1;1,0>:f r9.3<0;1,0>:f {$15.dst}
(W)     mul (8|M0) r37.0<1>:f r37.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r38.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r39.0<1;1,0>:f {F@4}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r36.0<1>:f r36.0<1;1,0>:f r40.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r37.0<1>:f r37.0<1;1,0>:f r41.0<1;1,0>:f {F@4}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r34.0<1;0>:f r36.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r35.0<1;0>:f r37.0<1>:f {F@2}
(W)     add (1|M0) r9.7<1>:ud r9.7<0;1,0>:ud 0x200:ud {F@7}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r9.7<0;1,0>:ud r5.6<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LDot
(W)     add (8|M0) r14.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f
(W)     mov (4|M0) r15.0<1>:ud r14.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r14.0<1>:f r14.0<1;1,0>:f r15.0<1;1,0>:f {A@1}
(W)     add (1|M0) r15.0<1>:f r14.0<0;1,0>:f r14.2<0;1,0>:f {A@1}
(W)     add (1|M0) r15.1<1>:f r14.1<0;1,0>:f r14.3<0;1,0>:f {F@1}
(W)     add (1|M0) r16.0<1>:f r15.0<0;1,0>:f r15.1<0;1,0>:f {F@1}
(W)     shl (1|M0) r22.0<1>:ud r4.7<0;1,0>:ud 2:w
(W)     add (1|M0) r22.0<1>:ud r22.0<0;1,0>:ud 64:w {I@1}
(W)     send.slm (1|M0) null r22 r16:1 0x0 0x02008504 {A@1,$2} // store.slm.d32x1t.a32
(W)     sync.nop null {$2.src}
(W)     send.slm (1|M0) r19 r0 null:0 0x0 0x0210001F {$3} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r19.0<1;1,0>:ud {$3.dst}
(W)     mov (1|M0) r19.2<1>:ud 0x0:ud
(W)     mov (2|M0) r19.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     send.gtwy (1|M0) null r19 null:0 0x0 0x02000004 {A@1,$4} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r18.0<1>:ud 64:uw
(W)     send.slm (1|M0) r16 r18 null:0 0x0 0x0210C500 {A@1,$5} // load.slm.d32x8t.a32
(W)     add (1|M0) r9.0<1>:f r16.0<0;1,0>:f 0.0:f {$5.dst}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.7<0;1,0>:f {F@1}
(W)     mul (1|M0) r14.1<1>:f r8.7<0;1,0>:f r9.0<0;1,0>:f {F@1}
(W&f1.1) cmp (1|M0) (eq)f1.1 null<1>:f r9.0<0;1,0>:f r8.1<0;1,0>:f {F@2}
(W)     mul (1|M0) r14.2<1>:f r14.1<0;1,0>:f r8.5<0;1,0>:f {F@2}
(W&~f1.1) sel (1|M0) r14.3<1>:f r14.2<0;1,0>:f 1.0:f {F@1}
(W)     sel (1|M0) (ge)f0.0 r14.4<1>:f (abs)r14.3<0;1,0>:f 1e-06:f {F@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r14.3<0;1,0>:f 0.0:f {F@1}
(W)     cmp (1|M0) (gt)f0.1 null<1>:f r14.3<0;1,0>:f 0.0:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.sqt (1|M0) r14.5<1>:f r14.4<0;1,0>:f {$6}
(W)     sync.nop null {$6.dst}
(W&f0.0) sel (1|M0) r14.6<1>:f -r14.5<0;1,0>:f 0.0:f {F@2}
(W&f0.1) sel (1|M0) r14.7<1>:f r14.5<0;1,0>:f r14.6<0;1,0>:f {F@1}
(W)     mul (1|M0) r15.0<1>:f r14.7<0;1,0>:f -1.442695e+00:f {F@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r14.7<0;1,0>:f 105.0:f {F@2}
(W)     cmp (1|M0) (lt)f0.1 null<1>:f r14.7<0;1,0>:f -105.0:f {F@3}
(W)     rndz (1|M0) r15.1<1>:f r15.0<0;1,0>:f {F@3}
(W)     mov (1|M0) r14.0<1>:ud 0xBF317200:ud {F@2}
(W)     mov (1|M0) r14.1<1>:ud 0xB5BFBE8E:ud {I@1}
(W)     mad (1|M0) r15.2<1>:f -r14.7<0;0>:f r14.0<0;0>:f r15.1<0>:f {A@1}
(W)     mad (1|M0) r15.3<1>:f r15.2<0;0>:f r14.1<0;0>:f r15.1<0>:f {A@1}
(W)     mul (1|M0) r15.4<1>:f r15.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r18.0<1>:f r15.1<0;1,0>:f {$7}
(W)     sync.nop null {$4.src}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r19.0<1>:f r15.4<0;1,0>:f {$8}
(W)     sync.nop null {$7.dst}
(W)     sync.nop null {$8.dst}
(W)     mul (1|M0) r15.5<1>:f r18.0<0;1,0>:f r19.0<0;1,0>:f {F@1}
(W)     add (1|M0) r15.6<1>:f r15.5<0;1,0>:f 1.0:f {F@1}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r15.7<1>:f r15.6<0;1,0>:f {$9}
(W)     sync.nop null {$9.dst}
(W&~f0.0) sel (1|M0) r9.4<1>:f r15.7<0;1,0>:f 1.0:f {F@7}
(W&~f0.1) sel (1|M0) r9.4<1>:f r9.4<0;1,0>:f 0.0:f {F@1}
(W)     mov (8|M0) r10.0<1>:ud 0x0:ud
(W)     mov (8|M0) r11.0<1>:ud 0x0:ud
(W)     mov (1|M0) r9.7<1>:ud 0x0:ud {F@1}
(W)     sync.nop null {A@1}
LGated:
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w
(W)     addc (1|M0) r23.0<1>:ud r6.4<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r23.1<1>:ud r6.5<0;1,0>:ud r14.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r34 r23 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r9.4<0;1,0>:f {$10.dst}
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r9.4<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r34.0<1;0>:f r34.0<1>:f {F@2}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r35.0<1;0>:f r35.0<1>:f {F@2}
(W)     add (1|M0) r9.7<1>:ud r9.7<0;1,0>:ud 0x200:ud {F@3}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r9.7<0;1,0>:ud r5.6<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LGated
(W)     add (8|M0) r14.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f
(W)     mov (4|M0) r15.0<1>:ud r14.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r14.0<1>:f r14.0<1;1,0>:f r15.0<1;1,0>:f {A@1}
(W)     add (1|M0) r15.0<1>:f r14.0<0;1,0>:f r14.2<0;1,0>:f {A@1}
(W)     add (1|M0) r15.1<1>:f r14.1<0;1,0>:f r14.3<0;1,0>:f {F@1}
(W)     add (1|M0) r16.0<1>:f r15.0<0;1,0>:f r15.1<0;1,0>:f {F@1}
(W)     shl (1|M0) r24.0<1>:ud r4.7<0;1,0>:ud 2:w
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 96:w {I@1}
(W)     send.slm (1|M0) null r24 r16:1 0x0 0x02008504 {A@1,$11} // store.slm.d32x1t.a32
(W)     sync.nop null {$11.src}
(W)     send.slm (1|M0) r19 r0 null:0 0x0 0x0210001F {$12} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r19.0<1;1,0>:ud {$12.dst}
(W)     mov (1|M0) r19.2<1>:ud 0x0:ud
(W)     mov (2|M0) r19.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     send.gtwy (1|M0) null r19 null:0 0x0 0x02000004 {A@1,$13} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r18.0<1>:ud 96:uw
(W)     send.slm (1|M0) r16 r18 null:0 0x0 0x0210C500 {A@1,$14} // load.slm.d32x8t.a32
(W)     add (1|M0) r9.0<1>:f r16.0<0;1,0>:f 0.0:f {$14.dst}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r16.7<0;1,0>:f {F@1}
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     mov (1|M0) r14.2<1>:f r3.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r14.5<1>:ud 0x4F800000:ud {A@1}
(W)     and (1|M0) (eq)f0.1 null<1>:d r14.2<0;1,0>:d 8388607:d {A@1}
(W)     and (1|M0) (eq)f0.0 r14.3<1>:d r14.2<0;1,0>:d 2139095040:d {A@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r14.3<0;1,0>:ud 0x64000000:ud {A@1}
(W&f0.0) sel (1|M0) r14.4<1>:f r14.5<0;1,0>:f 1.0:f {A@1}
(W&~f0.1) cmp (1|M0) (eq)f0.1 null<1>:d r14.3<0;1,0>:d 0:w {A@1}
(W&~f1.0) sel (1|M0) r14.4<1>:f r14.4<0;1,0>:f 0x2F800000:f {A@1}
(W)     mul (1|M0) r14.3<1>:f r14.2<0;1,0>:f r14.4<0;1,0>:f {A@1}
(W)     not (1|M0) f1.0<1>:uw f0.1<0;1,0>:uw {A@1}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r14.5<1>:f r14.3<0;1,0>:f {$9}
(W)     sync.nop null {$9.dst}
(W)     mul (1|M0) r14.5<1>:f r14.5<0;1,0>:f r9.0<0;1,0>:f {A@1}
(W&f1.0) cmp (1|M0) (eq)f1.0 null<1>:f r9.0<0;1,0>:f r14.2<0;1,0>:f {A@1}
(W)     mul (1|M0) r14.2<1>:f r14.5<0;1,0>:f r14.4<0;1,0>:f {A@1}
(W&~f1.0) sel (1|M0) r14.2<1>:f r14.2<0;1,0>:f 1.0:f {A@1}
(W)     add (1|M0) r14.2<1>:f r14.2<0;1,0>:f r3.1<0;1,0>:f {A@1}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r9.2<1>:f r14.2<0;1,0>:f {$10}
(W)     sync.nop null {$10.dst}
(W)     mov (1|M0) r9.7<1>:ud 0x0:ud
(W)     sync.nop null {A@1}
LNormed:
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w
(W)     addc (1|M0) r25.0<1>:ud r6.4<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r25.1<1>:ud r6.5<0;1,0>:ud r14.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r34 r25 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r22.0<1>:ud r7.6<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r22.1<1>:ud r7.7<0;1,0>:ud r14.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r38 r22 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r9.4<0;1,0>:f {$15.dst}
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r9.4<0;1,0>:f
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r23.0<1>:ud r6.6<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r23.1<1>:ud r6.7<0;1,0>:ud r14.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r23 r34:2 0x0 0x0200D584 {A@1,$1} // store.ugm.d32x16t.a64
(W)     sync.nop null {$1.src}
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r9.2<0;1,0>:f {F@2}
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r9.2<0;1,0>:f {F@2}
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r38.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r39.0<1;1,0>:f {F@2}
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r24.0<1>:ud r7.0<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r14.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r24.1<1>:ud r7.1<0;1,0>:ud r14.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r24 r34:2 0x0 0x0200D584 {A@1,$2} // store.ugm.d32x16t.a64
(W)     add (1|M0) r9.7<1>:ud r9.7<0;1,0>:ud 0x200:ud {F@3}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r9.7<0;1,0>:ud r5.6<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W&f0.0) jmpi LNormed
LEnd:
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     sync.allwr null
(W)     mov (8|M0) r127.0<1>:ud r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1} // end of thread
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
