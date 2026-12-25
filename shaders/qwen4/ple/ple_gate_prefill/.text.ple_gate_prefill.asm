// ple_gate_prefill: ple_gate for prompt pieces from 32 tokens on, with the same bits (studio/ple_gate/README.md): half
// the threads a row, 256 registers. Below that ple_gate, with eight threads a row, is as fast or faster.
// kn = norm(key, nk), qn = norm(query, nq); gated = value * sigmoid(r(kn . qn / sqrt(width))); normed = norm(gated, nc),
// r(x) = sign(x) * sqrt(max(|x|, 1e-6)), norm(x, w) = x * rsqrt(sum(x^2) / width + epsilon) * w.
// SIMD8, 4 threads a row: grid (streams, tokens), group 32. width: a multiple of 128. Every sum keeps 128 chains, value i in chain
// i % 128; sixteen neighbours add as l + 8, 4, 2, 1, then the eight sums in order. normed may be key: a thread writes only what it alone read.
// 2,048 values have their own path; other widths take one block at a time.
L0:
(W)     mov (8|M0) r255.0<1>:ud 0x0:ud
(W)     and (1|M0) r255.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r255.2<1>:ud r255.2<0;1,0>:ud 0x0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r255 null:0 0x0 0x022843FD {A@1,$0} // the arguments past the first 32 bytes
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     sync.nop null {A@1}
(W)     sync.nop null {$0.dst}
(W)     and (1|M0) r4.7<1>:ud r0.2<0;1,0>:ud 0xFF:ud
(W)     mul (1|M0) r4.0<1>:ud r0.6<0;1,0>:ud r3.4<0;1,0>:uw {I@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r0.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r4.1<1>:ud r0.6<0;1,0>:ud {I@1}
(W)     mov (1|M0) r4.2<1>:ud r0.1<0;1,0>:ud {I@1}
(W)     mul (4|M0) r4.0<1>:ud r4.0<1;1,0>:ud r3.0<0;1,0>:uw {I@1}
(W)     shl (1|M0) r5.0<1>:ud r4.7<0;1,0>:ud 5:w {I@1}
(W)     add (4|M0) r4.0<1>:ud r4.0<1;1,0>:ud r5.0<0;1,0>:ud {I@1}
(W)     shr (4|M0) r5.0<1>:ud r4.0<1;1,0>:ud 30:w {I@1}
(W)     shl (4|M0) r4.0<1>:ud r4.0<1;1,0>:ud 2:w {I@2}
(W)     addc (1|M0) r6.0<1>:ud r4.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r6.1<1>:ud r18.0<0;0>:ud r5.0<0;0>:ud r1.1<0>:ud {I@1}
(W)     addc (1|M0) r18.0<1>:ud r4.0<0;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r6.2<1>:ud r18.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r6.3<1>:ud r18.0<0;0>:ud r5.0<0;0>:ud r1.3<0>:ud {I@1}
(W)     addc (1|M0) r18.0<1>:ud r4.1<0;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r6.4<1>:ud r18.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r6.5<1>:ud r18.0<0;0>:ud r5.1<0;0>:ud r1.5<0>:ud {I@1}
(W)     addc (1|M0) r18.0<1>:ud r4.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r6.6<1>:ud r18.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r6.7<1>:ud r18.0<0;0>:ud r5.0<0;0>:ud r1.7<0>:ud {I@1}
(W)     addc (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud r2.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r7.1<1>:ud r18.0<0;0>:ud r5.0<0;0>:ud r2.1<0>:ud {I@1}
(W)     addc (1|M0) r18.0<1>:ud r4.2<0;1,0>:ud r2.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r7.2<1>:ud r18.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r7.3<1>:ud r18.0<0;0>:ud r5.2<0;0>:ud r2.3<0>:ud {I@1}
(W)     addc (1|M0) r18.0<1>:ud r4.2<0;1,0>:ud r2.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r7.4<1>:ud r18.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r7.5<1>:ud r18.0<0;0>:ud r5.2<0;0>:ud r2.5<0>:ud {I@1}
(W)     addc (1|M0) r18.0<1>:ud r4.2<0;1,0>:ud r2.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r7.6<1>:ud r18.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r7.7<1>:ud r18.0<0;0>:ud r5.2<0;0>:ud r2.7<0>:ud {I@1}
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
(W)     mov (8|M0) r24.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r25.0<1>:ud r24.0<1;1,0>:uw {I@1}
(W)     shl (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 9:w {I@1}
(W)     addc (8|M0) r19.0<1>:ud r25.0<1;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r30.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r30.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r31.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r31.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r18.0<1>:ud r25.0<1;1,0>:ud 4096:w {I@7}
(W)     addc (8|M0) r19.0<1>:ud r18.0<1;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r32.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r32.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r33.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r33.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     addc (8|M0) r19.0<1>:ud r25.0<1;1,0>:ud r6.2<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r6.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r34.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r34.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r35.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r35.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r18.0<1>:ud r25.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r19.0<1>:ud r18.0<1;1,0>:ud r6.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r6.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r36.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r36.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r37.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r37.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     mov (2|M0) r26.0<1>:ud r30.0<1;1,0>:ud
(W)     send.ugm (1|M0) r38 r26 null:0 0x0 0x0240E580 {A@1,$3} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r27.0<1>:ud r34.0<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) r102 r27 null:0 0x0 0x0240E580 {A@1,$4} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r28.0<1>:ud r30.2<1;1,0>:ud
(W)     send.ugm (1|M0) r42 r28 null:0 0x0 0x0240E580 {A@1,$5} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r29.0<1>:ud r34.2<1;1,0>:ud
(W)     send.ugm (1|M0) r106 r29 null:0 0x0 0x0240E580 {A@1,$6} // load.ugm.d32x32t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r26.0<1>:ud r30.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r46 r26 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r27.0<1>:ud r34.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r110 r27 null:0 0x0 0x0240E580 {A@1,$8} // load.ugm.d32x32t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r28.0<1>:ud r30.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r50 r28 null:0 0x0 0x0240E580 {A@1,$9} // load.ugm.d32x32t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r29.0<1>:ud r34.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r114 r29 null:0 0x0 0x0240E580 {A@1,$10} // load.ugm.d32x32t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r26.0<1>:ud r31.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r54 r26 null:0 0x0 0x0240E580 {A@1,$11} // load.ugm.d32x32t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r27.0<1>:ud r35.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r118 r27 null:0 0x0 0x0240E580 {A@1,$12} // load.ugm.d32x32t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r28.0<1>:ud r31.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r58 r28 null:0 0x0 0x0240E580 {A@1,$13} // load.ugm.d32x32t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r29.0<1>:ud r35.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r122 r29 null:0 0x0 0x0240E580 {A@1,$14} // load.ugm.d32x32t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r26.0<1>:ud r31.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r62 r26 null:0 0x0 0x0240E580 {A@1,$15} // load.ugm.d32x32t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r27.0<1>:ud r35.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r126 r27 null:0 0x0 0x0240E580 {A@1,$0} // load.ugm.d32x32t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r28.0<1>:ud r31.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r66 r28 null:0 0x0 0x0240E580 {A@1,$1} // load.ugm.d32x32t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r29.0<1>:ud r35.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r130 r29 null:0 0x0 0x0240E580 {A@1,$2} // load.ugm.d32x32t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r26.0<1>:ud r32.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r70 r26 null:0 0x0 0x0240E580 {A@1,$3} // load.ugm.d32x32t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r27.0<1>:ud r36.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) r134 r27 null:0 0x0 0x0240E580 {A@1,$4} // load.ugm.d32x32t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r28.0<1>:ud r32.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) r74 r28 null:0 0x0 0x0240E580 {A@1,$5} // load.ugm.d32x32t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r29.0<1>:ud r36.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) r138 r29 null:0 0x0 0x0240E580 {A@1,$6} // load.ugm.d32x32t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r26.0<1>:ud r32.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) r78 r26 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r27.0<1>:ud r36.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r142 r27 null:0 0x0 0x0240E580 {A@1,$8} // load.ugm.d32x32t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r28.0<1>:ud r32.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) r82 r28 null:0 0x0 0x0240E580 {A@1,$9} // load.ugm.d32x32t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r29.0<1>:ud r36.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) r146 r29 null:0 0x0 0x0240E580 {A@1,$10} // load.ugm.d32x32t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r26.0<1>:ud r33.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) r86 r26 null:0 0x0 0x0240E580 {A@1,$11} // load.ugm.d32x32t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r27.0<1>:ud r37.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r150 r27 null:0 0x0 0x0240E580 {A@1,$12} // load.ugm.d32x32t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r28.0<1>:ud r33.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) r90 r28 null:0 0x0 0x0240E580 {A@1,$13} // load.ugm.d32x32t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r29.0<1>:ud r37.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r154 r29 null:0 0x0 0x0240E580 {A@1,$14} // load.ugm.d32x32t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r26.0<1>:ud r33.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) r94 r26 null:0 0x0 0x0240E580 {A@1,$15} // load.ugm.d32x32t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r27.0<1>:ud r37.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r158 r27 null:0 0x0 0x0240E580 {A@1,$0} // load.ugm.d32x32t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r28.0<1>:ud r33.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$1.dst}
(W)     send.ugm (1|M0) r98 r28 null:0 0x0 0x0240E580 {A@1,$1} // load.ugm.d32x32t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r29.0<1>:ud r37.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r162 r29 null:0 0x0 0x0240E580 {A@1,$2} // load.ugm.d32x32t.a64
(W)     addc (8|M0) r19.0<1>:ud r25.0<1;1,0>:ud r7.2<0;1,0>:ud {AccWrEn}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r7.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r30.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r30.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r31.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r31.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r18.0<1>:ud r25.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r19.0<1>:ud r18.0<1;1,0>:ud r7.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r7.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r32.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r32.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r33.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r33.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     addc (8|M0) r19.0<1>:ud r25.0<1;1,0>:ud r7.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r7.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r34.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r34.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r35.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r35.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r18.0<1>:ud r25.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r19.0<1>:ud r18.0<1;1,0>:ud r7.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r7.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r36.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r36.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r37.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r37.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     mul (8|M0) r10.0<1>:f r38.0<1;1,0>:f r38.0<1;1,0>:f
(W)     mul (8|M0) r11.0<1>:f r39.0<1;1,0>:f r39.0<1;1,0>:f
(W)     mul (8|M0) r12.0<1>:f r40.0<1;1,0>:f r40.0<1;1,0>:f
(W)     mul (8|M0) r13.0<1>:f r41.0<1;1,0>:f r41.0<1;1,0>:f
(W)     mul (8|M0) r14.0<1>:f r102.0<1;1,0>:f r102.0<1;1,0>:f
(W)     mul (8|M0) r15.0<1>:f r103.0<1;1,0>:f r103.0<1;1,0>:f
(W)     mul (8|M0) r16.0<1>:f r104.0<1;1,0>:f r104.0<1;1,0>:f
(W)     mul (8|M0) r17.0<1>:f r105.0<1;1,0>:f r105.0<1;1,0>:f
(W)     mov (2|M0) r26.0<1>:ud r30.0<1;1,0>:ud {$15.src}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r166 r26 null:0 0x0 0x0240E580 {A@1,$3} // load.ugm.d32x32t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r27.0<1>:ud r34.0<1;1,0>:ud {I@7}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) r170 r27 null:0 0x0 0x0240E580 {A@1,$4} // load.ugm.d32x32t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r42.0<1;0>:f r42.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r43.0<1;0>:f r43.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r44.0<1;0>:f r44.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r45.0<1;0>:f r45.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r106.0<1;0>:f r106.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r107.0<1;0>:f r107.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r108.0<1;0>:f r108.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r109.0<1;0>:f r109.0<1>:f {F@7}
(W)     mov (2|M0) r28.0<1>:ud r30.2<1;1,0>:ud {$1.src}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) r174 r28 null:0 0x0 0x0240E580 {A@1,$5} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r29.0<1>:ud r34.2<1;1,0>:ud {$2.src}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) r178 r29 null:0 0x0 0x0240E580 {A@1,$6} // load.ugm.d32x32t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r46.0<1;0>:f r46.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r47.0<1;0>:f r47.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r48.0<1;0>:f r48.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r49.0<1;0>:f r49.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r110.0<1;0>:f r110.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r111.0<1;0>:f r111.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r112.0<1;0>:f r112.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r113.0<1;0>:f r113.0<1>:f {F@7}
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r26.0<1>:ud r30.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) r182 r26 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r27.0<1>:ud r34.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r186 r27 null:0 0x0 0x0240E580 {A@1,$8} // load.ugm.d32x32t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r50.0<1;0>:f r50.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r51.0<1;0>:f r51.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r52.0<1;0>:f r52.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r53.0<1;0>:f r53.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r114.0<1;0>:f r114.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r115.0<1;0>:f r115.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r116.0<1;0>:f r116.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r117.0<1;0>:f r117.0<1>:f {F@7}
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r28.0<1>:ud r30.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) r190 r28 null:0 0x0 0x0240E580 {A@1,$9} // load.ugm.d32x32t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r29.0<1>:ud r34.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) r194 r29 null:0 0x0 0x0240E580 {A@1,$10} // load.ugm.d32x32t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r54.0<1;0>:f r54.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r55.0<1;0>:f r55.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r56.0<1;0>:f r56.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r57.0<1;0>:f r57.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r118.0<1;0>:f r118.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r119.0<1;0>:f r119.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r120.0<1;0>:f r120.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r121.0<1;0>:f r121.0<1>:f {F@7}
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r26.0<1>:ud r31.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) r198 r26 null:0 0x0 0x0240E580 {A@1,$11} // load.ugm.d32x32t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r27.0<1>:ud r35.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r202 r27 null:0 0x0 0x0240E580 {A@1,$12} // load.ugm.d32x32t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r58.0<1;0>:f r58.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r59.0<1;0>:f r59.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r60.0<1;0>:f r60.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r61.0<1;0>:f r61.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r122.0<1;0>:f r122.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r123.0<1;0>:f r123.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r124.0<1;0>:f r124.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r125.0<1;0>:f r125.0<1>:f {F@7}
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r28.0<1>:ud r31.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) r206 r28 null:0 0x0 0x0240E580 {A@1,$13} // load.ugm.d32x32t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r29.0<1>:ud r35.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r210 r29 null:0 0x0 0x0240E580 {A@1,$14} // load.ugm.d32x32t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r62.0<1;0>:f r62.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r63.0<1;0>:f r63.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r64.0<1;0>:f r64.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r65.0<1;0>:f r65.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r126.0<1;0>:f r126.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r127.0<1;0>:f r127.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r128.0<1;0>:f r128.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r129.0<1;0>:f r129.0<1>:f {F@7}
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r26.0<1>:ud r31.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) r214 r26 null:0 0x0 0x0240E580 {A@1,$15} // load.ugm.d32x32t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r27.0<1>:ud r35.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r218 r27 null:0 0x0 0x0240E580 {A@1,$0} // load.ugm.d32x32t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r66.0<1;0>:f r66.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r67.0<1;0>:f r67.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r68.0<1;0>:f r68.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r69.0<1;0>:f r69.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r130.0<1;0>:f r130.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r131.0<1;0>:f r131.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r132.0<1;0>:f r132.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r133.0<1;0>:f r133.0<1>:f {F@7}
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r28.0<1>:ud r31.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$1.dst}
(W)     send.ugm (1|M0) r222 r28 null:0 0x0 0x0240E580 {A@1,$1} // load.ugm.d32x32t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r29.0<1>:ud r35.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r226 r29 null:0 0x0 0x0240E580 {A@1,$2} // load.ugm.d32x32t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r70.0<1;0>:f r70.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r71.0<1;0>:f r71.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r72.0<1;0>:f r72.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r73.0<1;0>:f r73.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r134.0<1;0>:f r134.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r135.0<1;0>:f r135.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r136.0<1;0>:f r136.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r137.0<1;0>:f r137.0<1>:f {F@7}
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r26.0<1>:ud r32.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r230 r26 null:0 0x0 0x0240E580 {A@1,$3} // load.ugm.d32x32t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r27.0<1>:ud r36.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) r234 r27 null:0 0x0 0x0240E580 {A@1,$4} // load.ugm.d32x32t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r74.0<1;0>:f r74.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r75.0<1;0>:f r75.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r76.0<1;0>:f r76.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r77.0<1;0>:f r77.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r138.0<1;0>:f r138.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r139.0<1;0>:f r139.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r140.0<1;0>:f r140.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r141.0<1;0>:f r141.0<1>:f {F@7}
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r28.0<1>:ud r32.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) r238 r28 null:0 0x0 0x0240E580 {A@1,$5} // load.ugm.d32x32t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r29.0<1>:ud r36.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) r242 r29 null:0 0x0 0x0240E580 {A@1,$6} // load.ugm.d32x32t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r78.0<1;0>:f r78.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r79.0<1;0>:f r79.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r80.0<1;0>:f r80.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r81.0<1;0>:f r81.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r142.0<1;0>:f r142.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r143.0<1;0>:f r143.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r144.0<1;0>:f r144.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r145.0<1;0>:f r145.0<1>:f {F@7}
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r26.0<1>:ud r32.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) r246 r26 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r27.0<1>:ud r36.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r250 r27 null:0 0x0 0x0240E580 {A@1,$8} // load.ugm.d32x32t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r82.0<1;0>:f r82.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r83.0<1;0>:f r83.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r84.0<1;0>:f r84.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r85.0<1;0>:f r85.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r146.0<1;0>:f r146.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r147.0<1;0>:f r147.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r148.0<1;0>:f r148.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r149.0<1;0>:f r149.0<1>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r86.0<1;0>:f r86.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r87.0<1;0>:f r87.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r88.0<1;0>:f r88.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r89.0<1;0>:f r89.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r150.0<1;0>:f r150.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r151.0<1;0>:f r151.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r152.0<1;0>:f r152.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r153.0<1;0>:f r153.0<1>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r90.0<1;0>:f r90.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r91.0<1;0>:f r91.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r92.0<1;0>:f r92.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r93.0<1;0>:f r93.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r154.0<1;0>:f r154.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r155.0<1;0>:f r155.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r156.0<1;0>:f r156.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r157.0<1;0>:f r157.0<1>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r94.0<1;0>:f r94.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r95.0<1;0>:f r95.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r96.0<1;0>:f r96.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r97.0<1;0>:f r97.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r158.0<1;0>:f r158.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r159.0<1;0>:f r159.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r160.0<1;0>:f r160.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r161.0<1;0>:f r161.0<1>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r98.0<1;0>:f r98.0<1>:f {F@7}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r99.0<1;0>:f r99.0<1>:f {F@7}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r100.0<1;0>:f r100.0<1>:f {F@7}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r101.0<1;0>:f r101.0<1>:f {F@7}
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r162.0<1;0>:f r162.0<1>:f {F@7}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r163.0<1;0>:f r163.0<1>:f {F@7}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r164.0<1;0>:f r164.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r165.0<1;0>:f r165.0<1>:f {F@7}
(W)     add (8|M0) r18.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f {F@7}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     add (8|M0) r18.0<1>:f r12.0<1;1,0>:f r13.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r20.1<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     add (8|M0) r18.0<1>:f r14.0<1;1,0>:f r15.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r21.0<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     add (8|M0) r18.0<1>:f r16.0<1;1,0>:f r17.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r21.1<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     sync.nop null {$5.src}
(W)     shl (1|M0) r28.0<1>:ud r4.7<0;1,0>:ud 3:w {I@7}
(W)     sync.nop null {$9.dst}
(W)     send.slm (1|M0) null r28 r20:1 0x0 0x02009504 {A@1,$9} // store.slm.d32x2t.a32
(W)     sync.nop null {$9.src}
(W)     sync.nop null {$6.src}
(W)     shl (1|M0) r29.0<1>:ud r4.7<0;1,0>:ud 3:w {I@7}
(W)     add (1|M0) r29.0<1>:ud r29.0<0;1,0>:ud 32:w {I@1}
(W)     sync.nop null {$10.dst}
(W)     send.slm (1|M0) null r29 r21:1 0x0 0x02009504 {A@1,$10} // store.slm.d32x2t.a32
(W)     sync.nop null {$10.src}
(W)     sync.nop null {$11.dst}
(W)     send.slm (1|M0) r23 r0 null:0 0x0 0x0210001F {$11} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r23.0<1;1,0>:ud {$11.dst}
(W)     mov (1|M0) r23.2<1>:ud 0x0:ud
(W)     mov (2|M0) r23.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     sync.nop null {$12.dst}
(W)     send.gtwy (1|M0) null r23 null:0 0x0 0x02000004 {A@1,$12} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r22.0<1>:ud 0:uw
(W)     sync.nop null {$13.dst}
(W)     send.slm (1|M0) r20 r22 null:0 0x0 0x0220D500 {A@1,$13} // load.slm.d32x16t.a32
(W)     add (1|M0) r9.0<1>:f r20.0<0;1,0>:f 0.0:f {$13.dst}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.7<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r21.0<0;1,0>:f 0.0:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.7<0;1,0>:f {F@1}
(W)     mul (1|M0) r18.0<1>:f r9.0<0;1,0>:f 0x3A000000:f {F@1}
(W)     add (1|M0) r18.1<1>:f r18.0<0;1,0>:f r3.1<0;1,0>:f {F@1}
(W)     sync.nop null {$14.dst}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r9.2<1>:f r18.1<0;1,0>:f {$14}
(W)     sync.nop null {$14.dst}
(W)     mul (1|M0) r18.0<1>:f r9.1<0;1,0>:f 0x3A000000:f {F@1}
(W)     add (1|M0) r18.1<1>:f r18.0<0;1,0>:f r3.1<0;1,0>:f {F@1}
(W)     sync.nop null {$15.dst}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r9.3<1>:f r18.1<0;1,0>:f {$15}
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r9.2<0;1,0>:f {$15.dst}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r103.0<1>:f r103.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r104.0<1>:f r104.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r105.0<1>:f r105.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r166.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r167.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r168.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r169.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f r170.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r103.0<1>:f r103.0<1;1,0>:f r171.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r104.0<1>:f r104.0<1;1,0>:f r172.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r105.0<1>:f r105.0<1;1,0>:f r173.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r10.0<1>:f r38.0<1;1,0>:f r102.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r11.0<1>:f r39.0<1;1,0>:f r103.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r12.0<1>:f r40.0<1;1,0>:f r104.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r13.0<1>:f r41.0<1;1,0>:f r105.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r26.0<1>:ud r32.6<1;1,0>:ud {$7.src}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r166 r26 null:0 0x0 0x0240E580 {A@1,$0} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r27.0<1>:ud r36.6<1;1,0>:ud {$8.src}
(W)     sync.nop null {$1.dst}
(W)     send.ugm (1|M0) r170 r27 null:0 0x0 0x0240E580 {A@1,$1} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r106.0<1>:f r106.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r107.0<1>:f r107.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r108.0<1>:f r108.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r109.0<1>:f r109.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r174.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r175.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r176.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r177.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r106.0<1>:f r106.0<1;1,0>:f r178.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r107.0<1>:f r107.0<1;1,0>:f r179.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r108.0<1>:f r108.0<1;1,0>:f r180.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r109.0<1>:f r109.0<1;1,0>:f r181.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r42.0<1;0>:f r106.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r43.0<1;0>:f r107.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r44.0<1;0>:f r108.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r45.0<1;0>:f r109.0<1>:f {F@4}
(W)     mov (2|M0) r28.0<1>:ud r33.0<1;1,0>:ud {I@7}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r174 r28 null:0 0x0 0x0240E580 {A@1,$2} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r29.0<1>:ud r37.0<1;1,0>:ud {I@7}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r178 r29 null:0 0x0 0x0240E580 {A@1,$3} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r110.0<1>:f r110.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r111.0<1>:f r111.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r112.0<1>:f r112.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r113.0<1>:f r113.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r182.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r183.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r184.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r185.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r110.0<1>:f r110.0<1;1,0>:f r186.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r111.0<1>:f r111.0<1;1,0>:f r187.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r112.0<1>:f r112.0<1;1,0>:f r188.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r113.0<1>:f r113.0<1;1,0>:f r189.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r46.0<1;0>:f r110.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r47.0<1;0>:f r111.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r48.0<1;0>:f r112.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r49.0<1;0>:f r113.0<1>:f {F@4}
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r26.0<1>:ud r33.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) r182 r26 null:0 0x0 0x0240E580 {A@1,$4} // load.ugm.d32x32t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r27.0<1>:ud r37.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) r186 r27 null:0 0x0 0x0240E580 {A@1,$5} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r114.0<1>:f r114.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r115.0<1>:f r115.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r116.0<1>:f r116.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r117.0<1>:f r117.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r190.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r191.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r192.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r193.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r114.0<1>:f r114.0<1;1,0>:f r194.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r115.0<1>:f r115.0<1;1,0>:f r195.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r116.0<1>:f r116.0<1;1,0>:f r196.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r117.0<1>:f r117.0<1;1,0>:f r197.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r50.0<1;0>:f r114.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r51.0<1;0>:f r115.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r52.0<1;0>:f r116.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r53.0<1;0>:f r117.0<1>:f {F@4}
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r28.0<1>:ud r33.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) r190 r28 null:0 0x0 0x0240E580 {A@1,$6} // load.ugm.d32x32t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r29.0<1>:ud r37.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) r194 r29 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r118.0<1>:f r118.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r119.0<1>:f r119.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r120.0<1>:f r120.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r121.0<1>:f r121.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r198.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r199.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r200.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r201.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r118.0<1>:f r118.0<1;1,0>:f r202.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r119.0<1>:f r119.0<1;1,0>:f r203.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r120.0<1>:f r120.0<1;1,0>:f r204.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r121.0<1>:f r121.0<1;1,0>:f r205.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r54.0<1;0>:f r118.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r55.0<1;0>:f r119.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r56.0<1;0>:f r120.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r57.0<1;0>:f r121.0<1>:f {F@4}
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r26.0<1>:ud r33.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r198 r26 null:0 0x0 0x0240E580 {A@1,$8} // load.ugm.d32x32t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r27.0<1>:ud r37.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r202 r27 null:0 0x0 0x0240E580 {A@1,$9} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r122.0<1>:f r122.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r123.0<1>:f r123.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r124.0<1>:f r124.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r125.0<1>:f r125.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r206.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r207.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r208.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r209.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r122.0<1>:f r122.0<1;1,0>:f r210.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r123.0<1>:f r123.0<1;1,0>:f r211.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r124.0<1>:f r124.0<1;1,0>:f r212.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r125.0<1>:f r125.0<1;1,0>:f r213.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r58.0<1;0>:f r122.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r59.0<1;0>:f r123.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r60.0<1;0>:f r124.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r61.0<1;0>:f r125.0<1>:f {F@4}
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r126.0<1>:f r126.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r127.0<1>:f r127.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r128.0<1>:f r128.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r129.0<1>:f r129.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r214.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r215.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r216.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r217.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r126.0<1>:f r126.0<1;1,0>:f r218.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r127.0<1>:f r127.0<1;1,0>:f r219.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r128.0<1>:f r128.0<1;1,0>:f r220.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r129.0<1>:f r129.0<1;1,0>:f r221.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r62.0<1;0>:f r126.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r63.0<1;0>:f r127.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r64.0<1;0>:f r128.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r65.0<1;0>:f r129.0<1>:f {F@4}
(W)     mul (8|M0) r66.0<1>:f r66.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r67.0<1>:f r67.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r68.0<1>:f r68.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r69.0<1>:f r69.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r130.0<1>:f r130.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r131.0<1>:f r131.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r132.0<1>:f r132.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r133.0<1>:f r133.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r66.0<1>:f r66.0<1;1,0>:f r222.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r67.0<1>:f r67.0<1;1,0>:f r223.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r68.0<1>:f r68.0<1;1,0>:f r224.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r69.0<1>:f r69.0<1;1,0>:f r225.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r130.0<1>:f r130.0<1;1,0>:f r226.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r131.0<1>:f r131.0<1;1,0>:f r227.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r132.0<1>:f r132.0<1;1,0>:f r228.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r133.0<1>:f r133.0<1;1,0>:f r229.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r66.0<1;0>:f r130.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r67.0<1;0>:f r131.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r68.0<1;0>:f r132.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r69.0<1;0>:f r133.0<1>:f {F@4}
(W)     mul (8|M0) r70.0<1>:f r70.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r71.0<1>:f r71.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r72.0<1>:f r72.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r73.0<1>:f r73.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r134.0<1>:f r134.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r135.0<1>:f r135.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r136.0<1>:f r136.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r137.0<1>:f r137.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r70.0<1>:f r70.0<1;1,0>:f r230.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r71.0<1>:f r71.0<1;1,0>:f r231.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r72.0<1>:f r72.0<1;1,0>:f r232.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r73.0<1>:f r73.0<1;1,0>:f r233.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r134.0<1>:f r134.0<1;1,0>:f r234.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r135.0<1>:f r135.0<1;1,0>:f r235.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r136.0<1>:f r136.0<1;1,0>:f r236.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r137.0<1>:f r137.0<1;1,0>:f r237.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r70.0<1;0>:f r134.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r71.0<1;0>:f r135.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r72.0<1;0>:f r136.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r73.0<1;0>:f r137.0<1>:f {F@4}
(W)     mul (8|M0) r74.0<1>:f r74.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r75.0<1>:f r75.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r76.0<1>:f r76.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r77.0<1>:f r77.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r138.0<1>:f r138.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r139.0<1>:f r139.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r140.0<1>:f r140.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r141.0<1>:f r141.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r74.0<1>:f r74.0<1;1,0>:f r238.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r75.0<1>:f r75.0<1;1,0>:f r239.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r76.0<1>:f r76.0<1;1,0>:f r240.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r77.0<1>:f r77.0<1;1,0>:f r241.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r138.0<1>:f r138.0<1;1,0>:f r242.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r139.0<1>:f r139.0<1;1,0>:f r243.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r140.0<1>:f r140.0<1;1,0>:f r244.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r141.0<1>:f r141.0<1;1,0>:f r245.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r74.0<1;0>:f r138.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r75.0<1;0>:f r139.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r76.0<1;0>:f r140.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r77.0<1;0>:f r141.0<1>:f {F@4}
(W)     mul (8|M0) r78.0<1>:f r78.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r79.0<1>:f r79.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r80.0<1>:f r80.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r142.0<1>:f r142.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r143.0<1>:f r143.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r144.0<1>:f r144.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r78.0<1>:f r78.0<1;1,0>:f r246.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r79.0<1>:f r79.0<1;1,0>:f r247.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r80.0<1>:f r80.0<1;1,0>:f r248.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r249.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r142.0<1>:f r142.0<1;1,0>:f r250.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r143.0<1>:f r143.0<1;1,0>:f r251.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r144.0<1>:f r144.0<1;1,0>:f r252.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r253.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r78.0<1;0>:f r142.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r79.0<1;0>:f r143.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r80.0<1;0>:f r144.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r81.0<1;0>:f r145.0<1>:f {F@4}
(W)     mul (8|M0) r82.0<1>:f r82.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r83.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r146.0<1>:f r146.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r147.0<1>:f r147.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r149.0<1>:f r149.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r82.0<1>:f r82.0<1;1,0>:f r166.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r83.0<1>:f r83.0<1;1,0>:f r167.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r168.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r169.0<1;1,0>:f {F@7}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r146.0<1>:f r146.0<1;1,0>:f r170.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r147.0<1>:f r147.0<1;1,0>:f r171.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r172.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r149.0<1>:f r149.0<1;1,0>:f r173.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r82.0<1;0>:f r146.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r83.0<1;0>:f r147.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r84.0<1;0>:f r148.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r85.0<1;0>:f r149.0<1>:f {F@4}
(W)     mul (8|M0) r86.0<1>:f r86.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r150.0<1>:f r150.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r152.0<1>:f r152.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r153.0<1>:f r153.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$2.dst}
(W)     mul (8|M0) r86.0<1>:f r86.0<1;1,0>:f r174.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r175.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r176.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r177.0<1;1,0>:f {F@7}
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r150.0<1>:f r150.0<1;1,0>:f r178.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r179.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r152.0<1>:f r152.0<1;1,0>:f r180.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r153.0<1>:f r153.0<1;1,0>:f r181.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r86.0<1;0>:f r150.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r87.0<1;0>:f r151.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r88.0<1;0>:f r152.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r89.0<1;0>:f r153.0<1>:f {F@4}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r155.0<1>:f r155.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r156.0<1>:f r156.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r157.0<1>:f r157.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$4.dst}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r182.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r183.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r184.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r185.0<1;1,0>:f {F@7}
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r186.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r155.0<1>:f r155.0<1;1,0>:f r187.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r156.0<1>:f r156.0<1;1,0>:f r188.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r157.0<1>:f r157.0<1;1,0>:f r189.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r90.0<1;0>:f r154.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r91.0<1;0>:f r155.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r92.0<1;0>:f r156.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r93.0<1;0>:f r157.0<1>:f {F@4}
(W)     mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r158.0<1>:f r158.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r159.0<1>:f r159.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r160.0<1>:f r160.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r161.0<1>:f r161.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r190.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r191.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r192.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r193.0<1;1,0>:f {F@7}
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r158.0<1>:f r158.0<1;1,0>:f r194.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r159.0<1>:f r159.0<1;1,0>:f r195.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r160.0<1>:f r160.0<1;1,0>:f r196.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r161.0<1>:f r161.0<1;1,0>:f r197.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r94.0<1;0>:f r158.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r95.0<1;0>:f r159.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r96.0<1;0>:f r160.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r97.0<1;0>:f r161.0<1>:f {F@4}
(W)     mul (8|M0) r98.0<1>:f r98.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r100.0<1>:f r100.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r101.0<1>:f r101.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r162.0<1>:f r162.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r163.0<1>:f r163.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r164.0<1>:f r164.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r165.0<1>:f r165.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$8.dst}
(W)     mul (8|M0) r98.0<1>:f r98.0<1;1,0>:f r198.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r199.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r100.0<1>:f r100.0<1;1,0>:f r200.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r101.0<1>:f r101.0<1;1,0>:f r201.0<1;1,0>:f {F@7}
(W)     sync.nop null {$9.dst}
(W)     mul (8|M0) r162.0<1>:f r162.0<1;1,0>:f r202.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r163.0<1>:f r163.0<1;1,0>:f r203.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r164.0<1>:f r164.0<1;1,0>:f r204.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r165.0<1>:f r165.0<1;1,0>:f r205.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r98.0<1;0>:f r162.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r99.0<1;0>:f r163.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r100.0<1;0>:f r164.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r101.0<1;0>:f r165.0<1>:f {F@4}
(W)     addc (8|M0) r19.0<1>:ud r25.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r30.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r30.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r31.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r31.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r18.0<1>:ud r25.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r19.0<1>:ud r18.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r32.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r32.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r33.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r33.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     addc (8|M0) r19.0<1>:ud r25.0<1;1,0>:ud r7.6<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r7.7<0;1,0>:ud {I@1}
(W)     mov (4|M0) r34.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r34.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r35.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r35.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r18.0<1>:ud r25.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r19.0<1>:ud r18.0<1;1,0>:ud r7.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r7.7<0;1,0>:ud {I@1}
(W)     mov (4|M0) r36.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r36.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r37.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r37.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     mov (2|M0) r28.0<1>:ud r30.0<1;1,0>:ud
(W)     send.ugm (1|M0) r38 r28 null:0 0x0 0x0240E580 {A@1,$10} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r29.0<1>:ud r34.0<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) r102 r29 null:0 0x0 0x0240E580 {A@1,$11} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r26.0<1>:ud r30.2<1;1,0>:ud
(W)     sync.nop null {$12.src}
(W)     send.ugm (1|M0) r42 r26 null:0 0x0 0x0240E580 {A@1,$12} // load.ugm.d32x32t.a64
(W)     mov (2|M0) r27.0<1>:ud r34.2<1;1,0>:ud
(W)     send.ugm (1|M0) r106 r27 null:0 0x0 0x0240E580 {A@1,$13} // load.ugm.d32x32t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r28.0<1>:ud r30.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r46 r28 null:0 0x0 0x0240E580 {A@1,$14} // load.ugm.d32x32t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r29.0<1>:ud r34.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r110 r29 null:0 0x0 0x0240E580 {A@1,$15} // load.ugm.d32x32t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r26.0<1>:ud r30.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r50 r26 null:0 0x0 0x0240E580 {A@1,$0} // load.ugm.d32x32t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r27.0<1>:ud r34.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r114 r27 null:0 0x0 0x0240E580 {A@1,$1} // load.ugm.d32x32t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r28.0<1>:ud r31.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r54 r28 null:0 0x0 0x0240E580 {A@1,$2} // load.ugm.d32x32t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r29.0<1>:ud r35.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r118 r29 null:0 0x0 0x0240E580 {A@1,$3} // load.ugm.d32x32t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r26.0<1>:ud r31.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r58 r26 null:0 0x0 0x0240E580 {A@1,$4} // load.ugm.d32x32t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r27.0<1>:ud r35.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r122 r27 null:0 0x0 0x0240E580 {A@1,$5} // load.ugm.d32x32t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r28.0<1>:ud r31.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r62 r28 null:0 0x0 0x0240E580 {A@1,$6} // load.ugm.d32x32t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r29.0<1>:ud r35.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r126 r29 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r26.0<1>:ud r31.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r66 r26 null:0 0x0 0x0240E580 {A@1,$8} // load.ugm.d32x32t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r27.0<1>:ud r35.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r130 r27 null:0 0x0 0x0240E580 {A@1,$9} // load.ugm.d32x32t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r28.0<1>:ud r32.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$10.dst}
(W)     send.ugm (1|M0) r70 r28 null:0 0x0 0x0240E580 {A@1,$10} // load.ugm.d32x32t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r29.0<1>:ud r36.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$11.dst}
(W)     send.ugm (1|M0) r134 r29 null:0 0x0 0x0240E580 {A@1,$11} // load.ugm.d32x32t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r26.0<1>:ud r32.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$12.dst}
(W)     send.ugm (1|M0) r74 r26 null:0 0x0 0x0240E580 {A@1,$12} // load.ugm.d32x32t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r27.0<1>:ud r36.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$13.dst}
(W)     send.ugm (1|M0) r138 r27 null:0 0x0 0x0240E580 {A@1,$13} // load.ugm.d32x32t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r28.0<1>:ud r32.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$14.dst}
(W)     send.ugm (1|M0) r78 r28 null:0 0x0 0x0240E580 {A@1,$14} // load.ugm.d32x32t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r29.0<1>:ud r36.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$15.dst}
(W)     send.ugm (1|M0) r142 r29 null:0 0x0 0x0240E580 {A@1,$15} // load.ugm.d32x32t.a64
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r26.0<1>:ud r32.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$0.dst}
(W)     send.ugm (1|M0) r82 r26 null:0 0x0 0x0240E580 {A@1,$0} // load.ugm.d32x32t.a64
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r27.0<1>:ud r36.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$1.dst}
(W)     send.ugm (1|M0) r146 r27 null:0 0x0 0x0240E580 {A@1,$1} // load.ugm.d32x32t.a64
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r28.0<1>:ud r33.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) r86 r28 null:0 0x0 0x0240E580 {A@1,$2} // load.ugm.d32x32t.a64
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r29.0<1>:ud r37.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) r150 r29 null:0 0x0 0x0240E580 {A@1,$3} // load.ugm.d32x32t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r26.0<1>:ud r33.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) r90 r26 null:0 0x0 0x0240E580 {A@1,$4} // load.ugm.d32x32t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r27.0<1>:ud r37.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) r154 r27 null:0 0x0 0x0240E580 {A@1,$5} // load.ugm.d32x32t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r28.0<1>:ud r33.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) r94 r28 null:0 0x0 0x0240E580 {A@1,$6} // load.ugm.d32x32t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r29.0<1>:ud r37.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) r158 r29 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r26.0<1>:ud r33.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) r98 r26 null:0 0x0 0x0240E580 {A@1,$8} // load.ugm.d32x32t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r27.0<1>:ud r37.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) r162 r27 null:0 0x0 0x0240E580 {A@1,$9} // load.ugm.d32x32t.a64
(W)     addc (8|M0) r19.0<1>:ud r25.0<1;1,0>:ud r6.6<0;1,0>:ud {AccWrEn}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r6.7<0;1,0>:ud {I@1}
(W)     mov (4|M0) r30.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r30.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r31.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r31.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r18.0<1>:ud r25.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r19.0<1>:ud r18.0<1;1,0>:ud r6.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r6.7<0;1,0>:ud {I@1}
(W)     mov (4|M0) r32.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r32.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r33.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r33.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     addc (8|M0) r19.0<1>:ud r25.0<1;1,0>:ud r7.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r7.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r34.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r34.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r35.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r35.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r18.0<1>:ud r25.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r19.0<1>:ud r18.0<1;1,0>:ud r7.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r20.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r7.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r36.0<2>:ud r19.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r36.1<2>:ud r20.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r37.0<2>:ud r19.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r37.1<2>:ud r20.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r18.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {A@1}
(W)     add (8|M0) r18.0<1>:f r12.0<1;1,0>:f r13.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r20.1<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     shl (1|M0) r28.0<1>:ud r4.7<0;1,0>:ud 3:w {$6.src}
(W)     add (1|M0) r28.0<1>:ud r28.0<0;1,0>:ud 64:w {I@1}
(W)     sync.nop null {$10.dst}
(W)     send.slm (1|M0) null r28 r20:1 0x0 0x02009504 {A@1,$10} // store.slm.d32x2t.a32
(W)     sync.nop null {$10.src}
(W)     sync.nop null {$11.dst}
(W)     send.slm (1|M0) r23 r0 null:0 0x0 0x0210001F {$11} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r23.0<1;1,0>:ud {$11.dst}
(W)     mov (1|M0) r23.2<1>:ud 0x0:ud
(W)     mov (2|M0) r23.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     sync.nop null {$12.dst}
(W)     send.gtwy (1|M0) null r23 null:0 0x0 0x02000004 {A@1,$12} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r22.0<1>:ud 64:uw
(W)     sync.nop null {$13.dst}
(W)     send.slm (1|M0) r20 r22 null:0 0x0 0x0210C500 {A@1,$13} // load.slm.d32x8t.a32
(W)     add (1|M0) r9.0<1>:f r20.0<0;1,0>:f 0.0:f {$13.dst}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.7<0;1,0>:f {F@1}
(W)     mul (1|M0) r18.1<1>:f r8.7<0;1,0>:f r9.0<0;1,0>:f {F@1}
(W&f1.1) cmp (1|M0) (eq)f1.1 null<1>:f r9.0<0;1,0>:f r8.1<0;1,0>:f {F@2}
(W)     mul (1|M0) r18.2<1>:f r18.1<0;1,0>:f r8.5<0;1,0>:f {F@2}
(W&~f1.1) sel (1|M0) r18.3<1>:f r18.2<0;1,0>:f 1.0:f {F@1}
(W)     sel (1|M0) (ge)f0.0 r18.4<1>:f (abs)r18.3<0;1,0>:f 1e-06:f {F@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r18.3<0;1,0>:f 0.0:f {F@1}
(W)     cmp (1|M0) (gt)f0.1 null<1>:f r18.3<0;1,0>:f 0.0:f {F@2}
(W)     sync.nop null {$14.dst}
(W)     sync.nop null {A@1}
(W)     math.sqt (1|M0) r18.5<1>:f r18.4<0;1,0>:f {$14}
(W)     sync.nop null {$14.dst}
(W&f0.0) sel (1|M0) r18.6<1>:f -r18.5<0;1,0>:f 0.0:f {F@2}
(W&f0.1) sel (1|M0) r18.7<1>:f r18.5<0;1,0>:f r18.6<0;1,0>:f {F@1}
(W)     mul (1|M0) r19.0<1>:f r18.7<0;1,0>:f -1.442695e+00:f {F@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r18.7<0;1,0>:f 105.0:f {F@2}
(W)     cmp (1|M0) (lt)f0.1 null<1>:f r18.7<0;1,0>:f -105.0:f {F@3}
(W)     rndz (1|M0) r19.1<1>:f r19.0<0;1,0>:f {F@3}
(W)     mov (1|M0) r18.0<1>:ud 0xBF317200:ud {F@2}
(W)     mov (1|M0) r18.1<1>:ud 0xB5BFBE8E:ud {I@1}
(W)     mad (1|M0) r19.2<1>:f -r18.7<0;0>:f r18.0<0;0>:f r19.1<0>:f {A@1}
(W)     mad (1|M0) r19.3<1>:f r19.2<0;0>:f r18.1<0;0>:f r19.1<0>:f {A@1}
(W)     mul (1|M0) r19.4<1>:f r19.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     sync.nop null {$15.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r22.0<1>:f r19.1<0;1,0>:f {$15}
(W)     sync.nop null {$12.src}
(W)     sync.nop null {$0.dst}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r23.0<1>:f r19.4<0;1,0>:f {$0}
(W)     sync.nop null {$15.dst}
(W)     sync.nop null {$0.dst}
(W)     mul (1|M0) r19.5<1>:f r22.0<0;1,0>:f r23.0<0;1,0>:f {F@1}
(W)     add (1|M0) r19.6<1>:f r19.5<0;1,0>:f 1.0:f {F@1}
(W)     sync.nop null {$1.dst}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r19.7<1>:f r19.6<0;1,0>:f {$1}
(W)     sync.nop null {$1.dst}
(W&~f0.0) sel (1|M0) r9.1<1>:f r19.7<0;1,0>:f 1.0:f {F@7}
(W&~f0.1) sel (1|M0) r9.1<1>:f r9.1<0;1,0>:f 0.0:f {F@1}
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r9.1<0;1,0>:f {F@1}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r9.1<0;1,0>:f {F@2}
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r9.1<0;1,0>:f {F@3}
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r9.1<0;1,0>:f {F@4}
(W)     mul (8|M0) r10.0<1>:f r38.0<1;1,0>:f r38.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r11.0<1>:f r39.0<1;1,0>:f r39.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r12.0<1>:f r40.0<1;1,0>:f r40.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r13.0<1>:f r41.0<1;1,0>:f r41.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r29.0<1>:ud r30.0<1;1,0>:ud {$7.src}
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) null r29 r38:4 0x0 0x0200E584 {A@1,$2} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r9.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r9.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r9.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r9.1<0;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r42.0<1;0>:f r42.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r43.0<1;0>:f r43.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r44.0<1;0>:f r44.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r45.0<1;0>:f r45.0<1>:f {F@4}
(W)     mov (2|M0) r26.0<1>:ud r30.2<1;1,0>:ud {$8.src}
(W)     sync.nop null {$3.dst}
(W)     send.ugm (1|M0) null r26 r42:4 0x0 0x0200E584 {A@1,$3} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r46.0<1;0>:f r46.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r47.0<1;0>:f r47.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r48.0<1;0>:f r48.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r49.0<1;0>:f r49.0<1>:f {F@4}
(W)     mov (2|M0) r27.0<1>:ud r30.4<1;1,0>:ud {$9.src}
(W)     sync.nop null {$4.dst}
(W)     send.ugm (1|M0) null r27 r46:4 0x0 0x0200E584 {A@1,$4} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r50.0<1;0>:f r50.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r51.0<1;0>:f r51.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r52.0<1;0>:f r52.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r53.0<1;0>:f r53.0<1>:f {F@4}
(W)     mov (2|M0) r28.0<1>:ud r30.6<1;1,0>:ud {I@7}
(W)     sync.nop null {$5.dst}
(W)     send.ugm (1|M0) null r28 r50:4 0x0 0x0200E584 {A@1,$5} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r54.0<1;0>:f r54.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r55.0<1;0>:f r55.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r56.0<1;0>:f r56.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r57.0<1;0>:f r57.0<1>:f {F@4}
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r29.0<1>:ud r31.0<1;1,0>:ud {I@4}
(W)     sync.nop null {$6.dst}
(W)     send.ugm (1|M0) null r29 r54:4 0x0 0x0200E584 {A@1,$6} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r58.0<1;0>:f r58.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r59.0<1;0>:f r59.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r60.0<1;0>:f r60.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r61.0<1;0>:f r61.0<1>:f {F@4}
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r26.0<1>:ud r31.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$7.dst}
(W)     send.ugm (1|M0) null r26 r58:4 0x0 0x0200E584 {A@1,$7} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r62.0<1;0>:f r62.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r63.0<1;0>:f r63.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r64.0<1;0>:f r64.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r65.0<1;0>:f r65.0<1>:f {F@4}
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r27.0<1>:ud r31.4<1;1,0>:ud {I@4}
(W)     sync.nop null {$8.dst}
(W)     send.ugm (1|M0) null r27 r62:4 0x0 0x0200E584 {A@1,$8} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r66.0<1>:f r66.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r67.0<1>:f r67.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r68.0<1>:f r68.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r69.0<1>:f r69.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r66.0<1;0>:f r66.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r67.0<1;0>:f r67.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r68.0<1;0>:f r68.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r69.0<1;0>:f r69.0<1>:f {F@4}
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r28.0<1>:ud r31.6<1;1,0>:ud {I@4}
(W)     sync.nop null {$9.dst}
(W)     send.ugm (1|M0) null r28 r66:4 0x0 0x0200E584 {A@1,$9} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r70.0<1>:f r70.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r71.0<1>:f r71.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r72.0<1>:f r72.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r73.0<1>:f r73.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r70.0<1;0>:f r70.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r71.0<1;0>:f r71.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r72.0<1;0>:f r72.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r73.0<1;0>:f r73.0<1>:f {F@4}
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r29.0<1>:ud r32.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r29 r70:4 0x0 0x0200E584 {A@1,$10} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r74.0<1>:f r74.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r75.0<1>:f r75.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r76.0<1>:f r76.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r77.0<1>:f r77.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r74.0<1;0>:f r74.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r75.0<1;0>:f r75.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r76.0<1;0>:f r76.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r77.0<1;0>:f r77.0<1>:f {F@4}
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r26.0<1>:ud r32.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r26 r74:4 0x0 0x0200E584 {A@1,$11} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r78.0<1>:f r78.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r79.0<1>:f r79.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r80.0<1>:f r80.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r78.0<1;0>:f r78.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r79.0<1;0>:f r79.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r80.0<1;0>:f r80.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r81.0<1;0>:f r81.0<1>:f {F@4}
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r27.0<1>:ud r32.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r27 r78:4 0x0 0x0200E584 {A@1,$12} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r82.0<1>:f r82.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r83.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r82.0<1;0>:f r82.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r83.0<1;0>:f r83.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r84.0<1;0>:f r84.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r85.0<1;0>:f r85.0<1>:f {F@4}
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r28.0<1>:ud r32.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r28 r82:4 0x0 0x0200E584 {A@1,$13} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r86.0<1>:f r86.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r86.0<1;0>:f r86.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r87.0<1;0>:f r87.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r88.0<1;0>:f r88.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r89.0<1;0>:f r89.0<1>:f {F@4}
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r29.0<1>:ud r33.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r29 r86:4 0x0 0x0200E584 {A@1,$14} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r90.0<1;0>:f r90.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r91.0<1;0>:f r91.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r92.0<1;0>:f r92.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r93.0<1;0>:f r93.0<1>:f {F@4}
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r26.0<1>:ud r33.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r26 r90:4 0x0 0x0200E584 {A@1,$15} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r94.0<1;0>:f r94.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r95.0<1;0>:f r95.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r96.0<1;0>:f r96.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r97.0<1;0>:f r97.0<1>:f {F@4}
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r27.0<1>:ud r33.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r27 r94:4 0x0 0x0200E584 {A@1,$0} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r98.0<1>:f r98.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r100.0<1>:f r100.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mul (8|M0) r101.0<1>:f r101.0<1;1,0>:f r9.1<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r98.0<1;0>:f r98.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r99.0<1;0>:f r99.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r100.0<1;0>:f r100.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r101.0<1;0>:f r101.0<1>:f {F@4}
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r28.0<1>:ud r33.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r28 r98:4 0x0 0x0200E584 {A@1,$1} // store.ugm.d32x32t.a64
(W)     add (8|M0) r18.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f {F@3}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     add (8|M0) r18.0<1>:f r12.0<1;1,0>:f r13.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r20.1<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     sync.nop null {$14.src}
(W)     shl (1|M0) r29.0<1>:ud r4.7<0;1,0>:ud 3:w {I@6}
(W)     add (1|M0) r29.0<1>:ud r29.0<0;1,0>:ud 96:w {I@1}
(W)     send.slm (1|M0) null r29 r20:1 0x0 0x02009504 {A@1,$2} // store.slm.d32x2t.a32
(W)     sync.nop null {$2.src}
(W)     send.slm (1|M0) r23 r0 null:0 0x0 0x0210001F {$3} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r23.0<1;1,0>:ud {$3.dst}
(W)     mov (1|M0) r23.2<1>:ud 0x0:ud
(W)     mov (2|M0) r23.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     send.gtwy (1|M0) null r23 null:0 0x0 0x02000004 {A@1,$4} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r22.0<1>:ud 96:uw
(W)     send.slm (1|M0) r20 r22 null:0 0x0 0x0210C500 {A@1,$5} // load.slm.d32x8t.a32
(W)     add (1|M0) r9.0<1>:f r20.0<0;1,0>:f 0.0:f {$5.dst}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.7<0;1,0>:f {F@1}
(W)     mul (1|M0) r18.0<1>:f r9.0<0;1,0>:f 0x3A000000:f {F@1}
(W)     add (1|M0) r18.1<1>:f r18.0<0;1,0>:f r3.1<0;1,0>:f {F@1}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r9.2<1>:f r18.1<0;1,0>:f {$6}
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r9.2<0;1,0>:f {$6.dst}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r102.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r103.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r104.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r105.0<1;1,0>:f {F@4}
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r26.0<1>:ud r34.0<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) null r26 r38:4 0x0 0x0200E584 {A@1,$7} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r106.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r107.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r108.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r109.0<1;1,0>:f {F@4}
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r27.0<1>:ud r34.2<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) null r27 r42:4 0x0 0x0200E584 {A@1,$8} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r110.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r111.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r112.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r113.0<1;1,0>:f {F@4}
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r28.0<1>:ud r34.4<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) null r28 r46:4 0x0 0x0200E584 {A@1,$9} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r114.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r115.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r116.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r117.0<1;1,0>:f {F@4}
(W)     mov (2|M0) r29.0<1>:ud r34.6<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) null r29 r50:4 0x0 0x0200E584 {A@1,$10} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r118.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r119.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r120.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r121.0<1;1,0>:f {F@4}
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r26.0<1>:ud r35.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r26 r54:4 0x0 0x0200E584 {A@1,$11} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r122.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r123.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r124.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r125.0<1;1,0>:f {F@4}
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r27.0<1>:ud r35.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r27 r58:4 0x0 0x0200E584 {A@1,$12} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r126.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r127.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r128.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r129.0<1;1,0>:f {F@4}
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r28.0<1>:ud r35.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r28 r62:4 0x0 0x0200E584 {A@1,$13} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r66.0<1>:f r66.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r67.0<1>:f r67.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r68.0<1>:f r68.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r69.0<1>:f r69.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r66.0<1>:f r66.0<1;1,0>:f r130.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r67.0<1>:f r67.0<1;1,0>:f r131.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r68.0<1>:f r68.0<1;1,0>:f r132.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r69.0<1>:f r69.0<1;1,0>:f r133.0<1;1,0>:f {F@4}
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r29.0<1>:ud r35.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r29 r66:4 0x0 0x0200E584 {A@1,$14} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r70.0<1>:f r70.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r71.0<1>:f r71.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r72.0<1>:f r72.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r73.0<1>:f r73.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r70.0<1>:f r70.0<1;1,0>:f r134.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r71.0<1>:f r71.0<1;1,0>:f r135.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r72.0<1>:f r72.0<1;1,0>:f r136.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r73.0<1>:f r73.0<1;1,0>:f r137.0<1;1,0>:f {F@4}
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r26.0<1>:ud r36.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r26 r70:4 0x0 0x0200E584 {A@1,$15} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r74.0<1>:f r74.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r75.0<1>:f r75.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r76.0<1>:f r76.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r77.0<1>:f r77.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r74.0<1>:f r74.0<1;1,0>:f r138.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r75.0<1>:f r75.0<1;1,0>:f r139.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r76.0<1>:f r76.0<1;1,0>:f r140.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r77.0<1>:f r77.0<1;1,0>:f r141.0<1;1,0>:f {F@4}
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r27.0<1>:ud r36.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r27 r74:4 0x0 0x0200E584 {A@1,$0} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r78.0<1>:f r78.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r79.0<1>:f r79.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r80.0<1>:f r80.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r78.0<1>:f r78.0<1;1,0>:f r142.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r79.0<1>:f r79.0<1;1,0>:f r143.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r80.0<1>:f r80.0<1;1,0>:f r144.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r145.0<1;1,0>:f {F@4}
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r28.0<1>:ud r36.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r28 r78:4 0x0 0x0200E584 {A@1,$1} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r82.0<1>:f r82.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r83.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r82.0<1>:f r82.0<1;1,0>:f r146.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r83.0<1>:f r83.0<1;1,0>:f r147.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r148.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r149.0<1;1,0>:f {F@4}
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r29.0<1>:ud r36.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r29 r82:4 0x0 0x0200E584 {A@1,$2} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r86.0<1>:f r86.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r86.0<1>:f r86.0<1;1,0>:f r150.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r151.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r152.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r153.0<1;1,0>:f {F@4}
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r26.0<1>:ud r37.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r26 r86:4 0x0 0x0200E584 {A@1,$3} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r154.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r155.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r156.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r157.0<1;1,0>:f {F@4}
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r27.0<1>:ud r37.2<1;1,0>:ud {I@4}
(W)     sync.nop null {$4.src}
(W)     send.ugm (1|M0) null r27 r90:4 0x0 0x0200E584 {A@1,$4} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r158.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r159.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r160.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r161.0<1;1,0>:f {F@4}
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r28.0<1>:ud r37.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r28 r94:4 0x0 0x0200E584 {A@1,$5} // store.ugm.d32x32t.a64
(W)     mul (8|M0) r98.0<1>:f r98.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r100.0<1>:f r100.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r101.0<1>:f r101.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r98.0<1>:f r98.0<1;1,0>:f r162.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r163.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r100.0<1>:f r100.0<1;1,0>:f r164.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r101.0<1>:f r101.0<1;1,0>:f r165.0<1;1,0>:f {F@4}
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r29.0<1>:ud r37.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r29 r98:4 0x0 0x0200E584 {A@1,$6} // store.ugm.d32x32t.a64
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
(W)     mov (8|M0) r14.0<1>:ud 0x0:ud
(W)     mov (8|M0) r15.0<1>:ud 0x0:ud
(W)     mov (8|M0) r16.0<1>:ud 0x0:ud
(W)     mov (8|M0) r17.0<1>:ud 0x0:ud
(W)     mov (1|M0) r9.7<1>:ud 0x0:ud
(W)     sync.nop null {A@1}
LNorms:
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w
(W)     addc (1|M0) r26.0<1>:ud r6.0<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r26.1<1>:ud r6.1<0;1,0>:ud r18.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r38 r26 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r27.0<1>:ud r6.2<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r27.1<1>:ud r6.3<0;1,0>:ud r18.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r42 r27 null:0 0x0 0x0240E580 {A@1,$8} // load.ugm.d32x32t.a64
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r38.0<1;0>:f r38.0<1>:f {$7.dst}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r39.0<1;0>:f r39.0<1>:f
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r40.0<1;0>:f r40.0<1>:f
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r41.0<1;0>:f r41.0<1>:f
(W)     mad (8|M0) r14.0<1>:f r14.0<1;0>:f r42.0<1;0>:f r42.0<1>:f {$8.dst}
(W)     mad (8|M0) r15.0<1>:f r15.0<1;0>:f r43.0<1;0>:f r43.0<1>:f
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r44.0<1;0>:f r44.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r45.0<1;0>:f r45.0<1>:f
(W)     add (1|M0) r9.7<1>:ud r9.7<0;1,0>:ud 0x200:ud
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r9.7<0;1,0>:ud r5.6<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LNorms
(W)     add (8|M0) r18.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     add (8|M0) r18.0<1>:f r12.0<1;1,0>:f r13.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r20.1<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     add (8|M0) r18.0<1>:f r14.0<1;1,0>:f r15.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r21.0<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     add (8|M0) r18.0<1>:f r16.0<1;1,0>:f r17.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r21.1<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     shl (1|M0) r28.0<1>:ud r4.7<0;1,0>:ud 3:w
(W)     send.slm (1|M0) null r28 r20:1 0x0 0x02009504 {A@1,$9} // store.slm.d32x2t.a32
(W)     sync.nop null {$9.src}
(W)     shl (1|M0) r29.0<1>:ud r4.7<0;1,0>:ud 3:w
(W)     add (1|M0) r29.0<1>:ud r29.0<0;1,0>:ud 32:w {I@1}
(W)     send.slm (1|M0) null r29 r21:1 0x0 0x02009504 {A@1,$10} // store.slm.d32x2t.a32
(W)     sync.nop null {$10.src}
(W)     send.slm (1|M0) r23 r0 null:0 0x0 0x0210001F {$11} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r23.0<1;1,0>:ud {$11.dst}
(W)     mov (1|M0) r23.2<1>:ud 0x0:ud
(W)     mov (2|M0) r23.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     send.gtwy (1|M0) null r23 null:0 0x0 0x02000004 {A@1,$12} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r22.0<1>:ud 0:uw
(W)     send.slm (1|M0) r20 r22 null:0 0x0 0x0220D500 {A@1,$13} // load.slm.d32x16t.a32
(W)     add (1|M0) r9.0<1>:f r20.0<0;1,0>:f 0.0:f {$13.dst}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.7<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r21.0<0;1,0>:f 0.0:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r21.7<0;1,0>:f {F@1}
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     mov (1|M0) r18.2<1>:f r3.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r18.5<1>:ud 0x4F800000:ud {A@1}
(W)     and (1|M0) (eq)f0.1 null<1>:d r18.2<0;1,0>:d 8388607:d {A@1}
(W)     and (1|M0) (eq)f0.0 r18.3<1>:d r18.2<0;1,0>:d 2139095040:d {A@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r18.3<0;1,0>:ud 0x64000000:ud {A@1}
(W&f0.0) sel (1|M0) r18.4<1>:f r18.5<0;1,0>:f 1.0:f {A@1}
(W&~f0.1) cmp (1|M0) (eq)f0.1 null<1>:d r18.3<0;1,0>:d 0:w {A@1}
(W&~f1.0) sel (1|M0) r18.4<1>:f r18.4<0;1,0>:f 0x2F800000:f {A@1}
(W)     mul (1|M0) r18.3<1>:f r18.2<0;1,0>:f r18.4<0;1,0>:f {A@1}
(W)     not (1|M0) f1.0<1>:uw f0.1<0;1,0>:uw {A@1}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r18.5<1>:f r18.3<0;1,0>:f {$9}
(W)     sync.nop null {$9.dst}
(W)     mul (1|M0) r18.5<1>:f r18.5<0;1,0>:f r9.0<0;1,0>:f {A@1}
(W&f1.0) cmp (1|M0) (eq)f1.0 null<1>:f r9.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     mul (1|M0) r18.2<1>:f r18.5<0;1,0>:f r18.4<0;1,0>:f {A@1}
(W&~f1.0) sel (1|M0) r18.2<1>:f r18.2<0;1,0>:f 1.0:f {A@1}
(W)     add (1|M0) r18.2<1>:f r18.2<0;1,0>:f r3.1<0;1,0>:f {A@1}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r9.2<1>:f r18.2<0;1,0>:f {$10}
(W)     sync.nop null {$10.dst}
(W)     sync.nop null {A@1}
(W)     mov (1|M0) r18.2<1>:f r3.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r18.5<1>:ud 0x4F800000:ud {A@1}
(W)     and (1|M0) (eq)f0.1 null<1>:d r18.2<0;1,0>:d 8388607:d {A@1}
(W)     and (1|M0) (eq)f0.0 r18.3<1>:d r18.2<0;1,0>:d 2139095040:d {A@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r18.3<0;1,0>:ud 0x64000000:ud {A@1}
(W&f0.0) sel (1|M0) r18.4<1>:f r18.5<0;1,0>:f 1.0:f {A@1}
(W&~f0.1) cmp (1|M0) (eq)f0.1 null<1>:d r18.3<0;1,0>:d 0:w {A@1}
(W&~f1.0) sel (1|M0) r18.4<1>:f r18.4<0;1,0>:f 0x2F800000:f {A@1}
(W)     mul (1|M0) r18.3<1>:f r18.2<0;1,0>:f r18.4<0;1,0>:f {A@1}
(W)     not (1|M0) f1.0<1>:uw f0.1<0;1,0>:uw {A@1}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r18.5<1>:f r18.3<0;1,0>:f {$9}
(W)     sync.nop null {$9.dst}
(W)     mul (1|M0) r18.5<1>:f r18.5<0;1,0>:f r9.1<0;1,0>:f {A@1}
(W&f1.0) cmp (1|M0) (eq)f1.0 null<1>:f r9.1<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     mul (1|M0) r18.2<1>:f r18.5<0;1,0>:f r18.4<0;1,0>:f {A@1}
(W&~f1.0) sel (1|M0) r18.2<1>:f r18.2<0;1,0>:f 1.0:f {A@1}
(W)     add (1|M0) r18.2<1>:f r18.2<0;1,0>:f r3.1<0;1,0>:f {A@1}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r9.3<1>:f r18.2<0;1,0>:f {$10}
(W)     sync.nop null {$10.dst}
(W)     mov (8|M0) r10.0<1>:ud 0x0:ud
(W)     mov (8|M0) r11.0<1>:ud 0x0:ud
(W)     mov (8|M0) r12.0<1>:ud 0x0:ud
(W)     mov (8|M0) r13.0<1>:ud 0x0:ud
(W)     mov (1|M0) r9.7<1>:ud 0x0:ud
(W)     sync.nop null {A@1}
LDot:
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w
(W)     addc (1|M0) r26.0<1>:ud r6.0<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r26.1<1>:ud r6.1<0;1,0>:ud r18.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r38 r26 null:0 0x0 0x0240E580 {A@1,$14} // load.ugm.d32x32t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r27.0<1>:ud r6.2<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r27.1<1>:ud r6.3<0;1,0>:ud r18.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r42 r27 null:0 0x0 0x0240E580 {A@1,$15} // load.ugm.d32x32t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r28.0<1>:ud r7.2<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r28.1<1>:ud r7.3<0;1,0>:ud r18.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r46 r28 null:0 0x0 0x0240E580 {A@1,$0} // load.ugm.d32x32t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r29.0<1>:ud r7.4<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r29.1<1>:ud r7.5<0;1,0>:ud r18.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r50 r29 null:0 0x0 0x0240E580 {A@1,$1} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r9.2<0;1,0>:f {$14.dst}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r9.2<0;1,0>:f
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r9.3<0;1,0>:f {$15.dst}
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r9.3<0;1,0>:f
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r46.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r47.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r48.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r49.0<1;1,0>:f {F@7}
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r50.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r51.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r52.0<1;1,0>:f {F@7}
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r53.0<1;1,0>:f {F@7}
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r38.0<1;0>:f r42.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r39.0<1;0>:f r43.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r40.0<1;0>:f r44.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r41.0<1;0>:f r45.0<1>:f {F@4}
(W)     add (1|M0) r9.7<1>:ud r9.7<0;1,0>:ud 0x200:ud
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r9.7<0;1,0>:ud r5.6<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LDot
(W)     add (8|M0) r18.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     add (8|M0) r18.0<1>:f r12.0<1;1,0>:f r13.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r20.1<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     shl (1|M0) r26.0<1>:ud r4.7<0;1,0>:ud 3:w
(W)     add (1|M0) r26.0<1>:ud r26.0<0;1,0>:ud 64:w {I@1}
(W)     send.slm (1|M0) null r26 r20:1 0x0 0x02009504 {A@1,$2} // store.slm.d32x2t.a32
(W)     sync.nop null {$2.src}
(W)     send.slm (1|M0) r23 r0 null:0 0x0 0x0210001F {$3} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r23.0<1;1,0>:ud {$3.dst}
(W)     mov (1|M0) r23.2<1>:ud 0x0:ud
(W)     mov (2|M0) r23.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     send.gtwy (1|M0) null r23 null:0 0x0 0x02000004 {A@1,$4} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r22.0<1>:ud 64:uw
(W)     send.slm (1|M0) r20 r22 null:0 0x0 0x0210C500 {A@1,$5} // load.slm.d32x8t.a32
(W)     add (1|M0) r9.0<1>:f r20.0<0;1,0>:f 0.0:f {$5.dst}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.7<0;1,0>:f {F@1}
(W)     mul (1|M0) r18.1<1>:f r8.7<0;1,0>:f r9.0<0;1,0>:f {F@1}
(W&f1.1) cmp (1|M0) (eq)f1.1 null<1>:f r9.0<0;1,0>:f r8.1<0;1,0>:f {F@2}
(W)     mul (1|M0) r18.2<1>:f r18.1<0;1,0>:f r8.5<0;1,0>:f {F@2}
(W&~f1.1) sel (1|M0) r18.3<1>:f r18.2<0;1,0>:f 1.0:f {F@1}
(W)     sel (1|M0) (ge)f0.0 r18.4<1>:f (abs)r18.3<0;1,0>:f 1e-06:f {F@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r18.3<0;1,0>:f 0.0:f {F@1}
(W)     cmp (1|M0) (gt)f0.1 null<1>:f r18.3<0;1,0>:f 0.0:f {F@2}
(W)     sync.nop null {A@1}
(W)     math.sqt (1|M0) r18.5<1>:f r18.4<0;1,0>:f {$6}
(W)     sync.nop null {$6.dst}
(W&f0.0) sel (1|M0) r18.6<1>:f -r18.5<0;1,0>:f 0.0:f {F@2}
(W&f0.1) sel (1|M0) r18.7<1>:f r18.5<0;1,0>:f r18.6<0;1,0>:f {F@1}
(W)     mul (1|M0) r19.0<1>:f r18.7<0;1,0>:f -1.442695e+00:f {F@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r18.7<0;1,0>:f 105.0:f {F@2}
(W)     cmp (1|M0) (lt)f0.1 null<1>:f r18.7<0;1,0>:f -105.0:f {F@3}
(W)     rndz (1|M0) r19.1<1>:f r19.0<0;1,0>:f {F@3}
(W)     mov (1|M0) r18.0<1>:ud 0xBF317200:ud {F@2}
(W)     mov (1|M0) r18.1<1>:ud 0xB5BFBE8E:ud {I@1}
(W)     mad (1|M0) r19.2<1>:f -r18.7<0;0>:f r18.0<0;0>:f r19.1<0>:f {A@1}
(W)     mad (1|M0) r19.3<1>:f r19.2<0;0>:f r18.1<0;0>:f r19.1<0>:f {A@1}
(W)     mul (1|M0) r19.4<1>:f r19.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r22.0<1>:f r19.1<0;1,0>:f {$7}
(W)     sync.nop null {$4.src}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r23.0<1>:f r19.4<0;1,0>:f {$8}
(W)     sync.nop null {$7.dst}
(W)     sync.nop null {$8.dst}
(W)     mul (1|M0) r19.5<1>:f r22.0<0;1,0>:f r23.0<0;1,0>:f {F@1}
(W)     add (1|M0) r19.6<1>:f r19.5<0;1,0>:f 1.0:f {F@1}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r19.7<1>:f r19.6<0;1,0>:f {$9}
(W)     sync.nop null {$9.dst}
(W&~f0.0) sel (1|M0) r9.4<1>:f r19.7<0;1,0>:f 1.0:f {F@7}
(W&~f0.1) sel (1|M0) r9.4<1>:f r9.4<0;1,0>:f 0.0:f {F@1}
(W)     mov (8|M0) r10.0<1>:ud 0x0:ud
(W)     mov (8|M0) r11.0<1>:ud 0x0:ud
(W)     mov (8|M0) r12.0<1>:ud 0x0:ud
(W)     mov (8|M0) r13.0<1>:ud 0x0:ud
(W)     mov (1|M0) r9.7<1>:ud 0x0:ud {F@1}
(W)     sync.nop null {A@1}
LGated:
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w
(W)     addc (1|M0) r27.0<1>:ud r6.4<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r27.1<1>:ud r6.5<0;1,0>:ud r18.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r38 r27 null:0 0x0 0x0240E580 {A@1,$10} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r9.4<0;1,0>:f {$10.dst}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r9.4<0;1,0>:f
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r9.4<0;1,0>:f
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r9.4<0;1,0>:f
(W)     mad (8|M0) r10.0<1>:f r10.0<1;0>:f r38.0<1;0>:f r38.0<1>:f {F@4}
(W)     mad (8|M0) r11.0<1>:f r11.0<1;0>:f r39.0<1;0>:f r39.0<1>:f {F@4}
(W)     mad (8|M0) r12.0<1>:f r12.0<1;0>:f r40.0<1;0>:f r40.0<1>:f {F@4}
(W)     mad (8|M0) r13.0<1>:f r13.0<1;0>:f r41.0<1;0>:f r41.0<1>:f {F@4}
(W)     add (1|M0) r9.7<1>:ud r9.7<0;1,0>:ud 0x200:ud {F@5}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r9.7<0;1,0>:ud r5.6<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LGated
(W)     add (8|M0) r18.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     add (8|M0) r18.0<1>:f r12.0<1;1,0>:f r13.0<1;1,0>:f {F@4}
(W)     mov (4|M0) r19.0<1>:ud r18.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     add (1|M0) r19.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     add (1|M0) r19.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f {F@1}
(W)     add (1|M0) r20.1<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f {F@1}
(W)     shl (1|M0) r28.0<1>:ud r4.7<0;1,0>:ud 3:w
(W)     add (1|M0) r28.0<1>:ud r28.0<0;1,0>:ud 96:w {I@1}
(W)     send.slm (1|M0) null r28 r20:1 0x0 0x02009504 {A@1,$11} // store.slm.d32x2t.a32
(W)     sync.nop null {$11.src}
(W)     send.slm (1|M0) r23 r0 null:0 0x0 0x0210001F {$12} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r23.0<1;1,0>:ud {$12.dst}
(W)     mov (1|M0) r23.2<1>:ud 0x0:ud
(W)     mov (2|M0) r23.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     send.gtwy (1|M0) null r23 null:0 0x0 0x02000004 {A@1,$13} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r22.0<1>:ud 96:uw
(W)     send.slm (1|M0) r20 r22 null:0 0x0 0x0210C500 {A@1,$14} // load.slm.d32x8t.a32
(W)     add (1|M0) r9.0<1>:f r20.0<0;1,0>:f 0.0:f {$14.dst}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.1<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.2<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.3<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.4<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.5<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.6<0;1,0>:f {F@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r20.7<0;1,0>:f {F@1}
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     mov (1|M0) r18.2<1>:f r3.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r18.5<1>:ud 0x4F800000:ud {A@1}
(W)     and (1|M0) (eq)f0.1 null<1>:d r18.2<0;1,0>:d 8388607:d {A@1}
(W)     and (1|M0) (eq)f0.0 r18.3<1>:d r18.2<0;1,0>:d 2139095040:d {A@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r18.3<0;1,0>:ud 0x64000000:ud {A@1}
(W&f0.0) sel (1|M0) r18.4<1>:f r18.5<0;1,0>:f 1.0:f {A@1}
(W&~f0.1) cmp (1|M0) (eq)f0.1 null<1>:d r18.3<0;1,0>:d 0:w {A@1}
(W&~f1.0) sel (1|M0) r18.4<1>:f r18.4<0;1,0>:f 0x2F800000:f {A@1}
(W)     mul (1|M0) r18.3<1>:f r18.2<0;1,0>:f r18.4<0;1,0>:f {A@1}
(W)     not (1|M0) f1.0<1>:uw f0.1<0;1,0>:uw {A@1}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r18.5<1>:f r18.3<0;1,0>:f {$9}
(W)     sync.nop null {$9.dst}
(W)     mul (1|M0) r18.5<1>:f r18.5<0;1,0>:f r9.0<0;1,0>:f {A@1}
(W&f1.0) cmp (1|M0) (eq)f1.0 null<1>:f r9.0<0;1,0>:f r18.2<0;1,0>:f {A@1}
(W)     mul (1|M0) r18.2<1>:f r18.5<0;1,0>:f r18.4<0;1,0>:f {A@1}
(W&~f1.0) sel (1|M0) r18.2<1>:f r18.2<0;1,0>:f 1.0:f {A@1}
(W)     add (1|M0) r18.2<1>:f r18.2<0;1,0>:f r3.1<0;1,0>:f {A@1}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r9.2<1>:f r18.2<0;1,0>:f {$10}
(W)     sync.nop null {$10.dst}
(W)     mov (1|M0) r9.7<1>:ud 0x0:ud
(W)     sync.nop null {A@1}
LNormed:
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w
(W)     addc (1|M0) r29.0<1>:ud r6.4<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r29.1<1>:ud r6.5<0;1,0>:ud r18.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r38 r29 null:0 0x0 0x0240E580 {A@1,$15} // load.ugm.d32x32t.a64
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r26.0<1>:ud r7.6<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r26.1<1>:ud r7.7<0;1,0>:ud r18.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r46 r26 null:0 0x0 0x0240E580 {A@1,$0} // load.ugm.d32x32t.a64
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r9.4<0;1,0>:f {$15.dst}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r9.4<0;1,0>:f
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r9.4<0;1,0>:f
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r9.4<0;1,0>:f
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r27.0<1>:ud r6.6<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r27.1<1>:ud r6.7<0;1,0>:ud r18.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r27 r38:4 0x0 0x0200E584 {A@1,$1} // store.ugm.d32x32t.a64
(W)     sync.nop null {$1.src}
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r9.2<0;1,0>:f {F@4}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r9.2<0;1,0>:f {F@4}
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r9.2<0;1,0>:f {F@4}
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r9.2<0;1,0>:f {F@4}
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r46.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r47.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r48.0<1;1,0>:f {F@4}
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r49.0<1;1,0>:f {F@4}
(W)     add (1|M0) r5.5<1>:ud r9.7<0;1,0>:ud 0:w {I@4}
(W)     addc (1|M0) r28.0<1>:ud r7.0<0;1,0>:ud r5.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r18.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r28.1<1>:ud r7.1<0;1,0>:ud r18.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r28 r38:4 0x0 0x0200E584 {A@1,$2} // store.ugm.d32x32t.a64
(W)     add (1|M0) r9.7<1>:ud r9.7<0;1,0>:ud 0x200:ud {F@5}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r9.7<0;1,0>:ud r5.6<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W&f0.0) jmpi LNormed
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
