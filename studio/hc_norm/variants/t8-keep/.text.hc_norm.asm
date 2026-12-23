// hc_norm variant t8-keep: eight threads keep their 256 values of x and load w before the barrier.
// y[g][i] = x[g][i] * rsqrt(sum(x[g]^2) / width + epsilon) * w[g % streams][i]. SIMD8, 8 threads a row g: grid (rows), group 64. width: a multiple of 128.
// The sum keeps 128 chains, value i in chain i % 128; sixteen neighbours add as l + 8, 4, 2, 1, then the eight sums in order.
// 2,048 values have their own path; other widths take one block at a time.
L0:
(W)     mov (8|M0) r127.0<1>:ud 0x0:ud
(W)     and (1|M0) r127.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r127.2<1>:ud r127.2<0;1,0>:ud 0x0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r127 null:0 0x0 0x021842FD {A@1,$0} // the arguments past the first 32 bytes
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     sync.nop null {A@1}
(W)     sync.nop null {$0.dst}
(W)     mov (1|M0) r8.0<1>:f r0.1<0;1,0>:ud
(W)     mov (1|M0) r9.0<1>:f r2.0<0;1,0>:ud
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r10.0<1>:f r9.0<0;1,0>:f {$1}
(W)     sync.nop null {$1.dst}
(W)     mul (1|M0) r11.0<1>:f r8.0<0;1,0>:f r10.0<0;1,0>:f {F@2}
(W)     mov (1|M0) r12.0<1>:ud r11.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r13.0<1>:d r12.0<0;1,0>:d r2.0<0;1,0>:uw {I@1}
(W)     add (1|M0) r13.0<1>:d r0.1<0;1,0>:d -r13.0<0;1,0>:d {I@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:d r13.0<0;1,0>:d 0:w {I@1}
(W&f0.0) add (1|M0) r13.0<1>:d r13.0<0;1,0>:d r2.0<0;1,0>:d {I@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:d r13.0<0;1,0>:d r2.0<0;1,0>:d {I@1}
(W&f0.0) add (1|M0) r13.0<1>:d r13.0<0;1,0>:d -r2.0<0;1,0>:d {I@1}
(W)     and (1|M0) r3.2<1>:ud r0.2<0;1,0>:ud 0xFF:ud
(W)     mul (1|M0) r3.0<1>:ud r0.1<0;1,0>:ud r1.12<0;1,0>:uw {I@1}
(W)     mul (1|M0) r3.1<1>:ud r13.0<0;1,0>:ud r1.12<0;1,0>:uw {I@1}
(W)     shl (1|M0) r3.3<1>:ud r3.2<0;1,0>:ud 4:w {I@1}
(W)     add (2|M0) r3.0<1>:ud r3.0<1;1,0>:ud r3.3<0;1,0>:ud {I@1}
(W)     shr (2|M0) r3.4<1>:ud r3.0<1;1,0>:ud 30:w {I@1}
(W)     shl (2|M0) r3.0<1>:ud r3.0<1;1,0>:ud 2:w {I@1}
(W)     addc (1|M0) r4.0<1>:ud r3.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r5.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r4.1<1>:ud r5.0<0;0>:ud r3.4<0;0>:ud r1.1<0>:ud {I@1}
(W)     addc (1|M0) r4.2<1>:ud r3.1<0;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r5.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r4.3<1>:ud r5.0<0;0>:ud r3.5<0;0>:ud r1.3<0>:ud {I@1}
(W)     addc (1|M0) r4.4<1>:ud r3.0<0;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r5.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add3 (1|M0) r4.5<1>:ud r5.0<0;0>:ud r3.4<0;0>:ud r1.5<0>:ud {I@1}
(W)     cmp (1|M0) (ne)f1.0 null<1>:ud r1.6<0;1,0>:ud 0x800:ud
(W)     sync.nop null {A@1}
(W&f1.0) jmpi LAny
(W)     mov (8|M0) r14.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r15.0<1>:ud r14.0<1;1,0>:uw {I@1}
(W)     shl (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 9:w {I@1}
(W)     addc (8|M0) r9.0<1>:ud r15.0<1;1,0>:ud r4.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (8|M0) r10.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r4.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r20.0<2>:ud r9.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r20.1<2>:ud r10.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r21.0<2>:ud r9.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r21.1<2>:ud r10.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r8.0<1>:ud r15.0<1;1,0>:ud 4096:w {A@1}
(W)     addc (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud r4.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r10.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r4.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r22.0<2>:ud r9.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r22.1<2>:ud r10.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r23.0<2>:ud r9.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r23.1<2>:ud r10.4<1;1,0>:ud {I@1}
(W)     addc (8|M0) r9.0<1>:ud r15.0<1;1,0>:ud r4.2<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r10.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r24.0<2>:ud r9.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r24.1<2>:ud r10.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r25.0<2>:ud r9.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r25.1<2>:ud r10.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r8.0<1>:ud r15.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud r4.2<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r10.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r4.3<0;1,0>:ud {I@1}
(W)     mov (4|M0) r26.0<2>:ud r9.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r26.1<2>:ud r10.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r27.0<2>:ud r9.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r27.1<2>:ud r10.4<1;1,0>:ud {I@1}
(W)     mov (2|M0) r16.0<1>:ud r20.0<1;1,0>:ud
(W)     send.ugm (1|M0) r28 r16 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r17.0<1>:ud r20.2<1;1,0>:ud
(W)     send.ugm (1|M0) r30 r17 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r18.0<1>:ud r20.4<1;1,0>:ud
(W)     send.ugm (1|M0) r32 r18 null:0 0x0 0x0220D580 {A@1,$2} // load.ugm.d32x16t.a64
(W)     mov (2|M0) r19.0<1>:ud r20.6<1;1,0>:ud
(W)     send.ugm (1|M0) r34 r19 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r16.0<1>:ud r21.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r36 r16 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r17.0<1>:ud r21.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r38 r17 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r18.0<1>:ud r21.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r40 r18 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r19.0<1>:ud r21.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r42 r19 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r16.0<1>:ud r22.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r44 r16 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r17.0<1>:ud r22.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r46 r17 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r18.0<1>:ud r22.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r48 r18 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r19.0<1>:ud r22.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r50 r19 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r16.0<1>:ud r23.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r52 r16 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r17.0<1>:ud r23.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r54 r17 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r18.0<1>:ud r23.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r56 r18 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r19.0<1>:ud r23.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r58 r19 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     mul (8|M0) r6.0<1>:f r28.0<1;1,0>:f r28.0<1;1,0>:f {$0.dst}
(W)     mul (8|M0) r7.0<1>:f r29.0<1;1,0>:f r29.0<1;1,0>:f
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r16.0<1>:ud r24.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r60 r16 null:0 0x0 0x0220D580 {A@1,$0} // load.ugm.d32x16t.a64
(W)     sync.nop null {$1.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r30.0<1;0>:f r30.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r31.0<1;0>:f r31.0<1>:f {F@2}
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r17.0<1>:ud r24.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r62 r17 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     sync.nop null {$2.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r32.0<1;0>:f r32.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r33.0<1;0>:f r33.0<1>:f {F@2}
(W)     sync.nop null {$14.src}
(W)     mov (2|M0) r18.0<1>:ud r24.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r64 r18 null:0 0x0 0x0220D580 {A@1,$2} // load.ugm.d32x16t.a64
(W)     sync.nop null {$3.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r34.0<1;0>:f r34.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r35.0<1;0>:f r35.0<1>:f {F@2}
(W)     sync.nop null {$15.src}
(W)     mov (2|M0) r19.0<1>:ud r24.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r66 r19 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     sync.nop null {$4.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r36.0<1;0>:f r36.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r37.0<1;0>:f r37.0<1>:f {F@2}
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r16.0<1>:ud r25.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r68 r16 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64
(W)     sync.nop null {$5.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r38.0<1;0>:f r38.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r39.0<1;0>:f r39.0<1>:f {F@2}
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r17.0<1>:ud r25.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r70 r17 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64
(W)     sync.nop null {$6.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r40.0<1;0>:f r40.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r41.0<1;0>:f r41.0<1>:f {F@2}
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r18.0<1>:ud r25.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r72 r18 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64
(W)     sync.nop null {$7.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r42.0<1;0>:f r42.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r43.0<1;0>:f r43.0<1>:f {F@2}
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r19.0<1>:ud r25.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r74 r19 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64
(W)     sync.nop null {$8.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r44.0<1;0>:f r44.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r45.0<1;0>:f r45.0<1>:f {F@2}
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r16.0<1>:ud r26.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r76 r16 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64
(W)     sync.nop null {$9.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r46.0<1;0>:f r46.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r47.0<1;0>:f r47.0<1>:f {F@2}
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r17.0<1>:ud r26.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r78 r17 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64
(W)     sync.nop null {$10.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r48.0<1;0>:f r48.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r49.0<1;0>:f r49.0<1>:f {F@2}
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r18.0<1>:ud r26.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r80 r18 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64
(W)     sync.nop null {$11.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r50.0<1;0>:f r50.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r51.0<1;0>:f r51.0<1>:f {F@2}
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r19.0<1>:ud r26.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r82 r19 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64
(W)     sync.nop null {$12.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r52.0<1;0>:f r52.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r53.0<1;0>:f r53.0<1>:f {F@2}
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r16.0<1>:ud r27.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r84 r16 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64
(W)     sync.nop null {$13.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r54.0<1;0>:f r54.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r55.0<1;0>:f r55.0<1>:f {F@2}
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r17.0<1>:ud r27.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r86 r17 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64
(W)     sync.nop null {$14.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r56.0<1;0>:f r56.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r57.0<1;0>:f r57.0<1>:f {F@2}
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r18.0<1>:ud r27.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r88 r18 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64
(W)     sync.nop null {$15.dst}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r58.0<1;0>:f r58.0<1>:f {F@2}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r59.0<1;0>:f r59.0<1>:f {F@2}
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r19.0<1>:ud r27.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) r90 r19 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64
(W)     add (8|M0) r8.0<1>:f r6.0<1;1,0>:f r7.0<1;1,0>:f {F@1}
(W)     mov (4|M0) r9.0<1>:ud r8.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r8.0<1>:f r8.0<1;1,0>:f r9.0<1;1,0>:f {A@1}
(W)     add (1|M0) r9.0<1>:f r8.0<0;1,0>:f r8.2<0;1,0>:f {A@1}
(W)     add (1|M0) r9.1<1>:f r8.1<0;1,0>:f r8.3<0;1,0>:f {F@1}
(W)     add (1|M0) r10.0<1>:f r9.0<0;1,0>:f r9.1<0;1,0>:f {F@1}
(W)     shl (1|M0) r11.0<1>:ud r3.2<0;1,0>:ud 2:w
(W)     sync.nop null {$14.dst}
(W)     send.slm (1|M0) null r11 r10:1 0x0 0x02008504 {A@1,$14} // store.slm.d32x1t.a32
(W)     sync.nop null {$14.src}
(W)     send.slm (1|M0) r12 r0 null:0 0x0 0x0210001F {$14} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r12.0<1;1,0>:ud {$14.dst}
(W)     mov (1|M0) r12.2<1>:ud 0x0:ud
(W)     mov (2|M0) r12.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     send.gtwy (1|M0) null r12 null:0 0x0 0x02000004 {A@1,$14} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r11.0<1>:ud 0x0:ud {I@4}
(W)     sync.nop null {$14.src}
(W)     send.slm (1|M0) r10 r11 null:0 0x0 0x0210C500 {A@1,$14} // load.slm.d32x8t.a32
(W)     add (1|M0) r5.1<1>:f r10.0<0;1,0>:f 0.0:f {$14.dst}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.1<0;1,0>:f {F@1}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.2<0;1,0>:f {F@1}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.3<0;1,0>:f {F@1}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.4<0;1,0>:f {F@1}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.5<0;1,0>:f {F@1}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.6<0;1,0>:f {F@1}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.7<0;1,0>:f {F@1}
(W)     mul (1|M0) r5.2<1>:f r5.1<0;1,0>:f 0x3A000000:f {F@1}
(W)     add (1|M0) r5.2<1>:f r5.2<0;1,0>:f r1.7<0;1,0>:f {F@1}
(W)     sync.nop null {$15.dst}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r5.0<1>:f r5.2<0;1,0>:f {$15}
(W)     addc (8|M0) r9.0<1>:ud r15.0<1;1,0>:ud r4.4<0;1,0>:ud {AccWrEn,F@7}
(W)     mov (8|M0) r10.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r4.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r20.0<2>:ud r9.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r20.1<2>:ud r10.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r21.0<2>:ud r9.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r21.1<2>:ud r10.4<1;1,0>:ud {I@1}
(W)     add (8|M0) r8.0<1>:ud r15.0<1;1,0>:ud 4096:w
(W)     addc (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud r4.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r10.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r4.5<0;1,0>:ud {I@1}
(W)     mov (4|M0) r22.0<2>:ud r9.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r22.1<2>:ud r10.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r23.0<2>:ud r9.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r23.1<2>:ud r10.4<1;1,0>:ud {I@1}
(W)     mul (8|M0) r28.0<1>:f r28.0<1;1,0>:f r5.0<0;1,0>:f {$15.dst}
(W)     mul (8|M0) r29.0<1>:f r29.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$0.dst}
(W)     mul (8|M0) r28.0<1>:f r28.0<1;1,0>:f r60.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r29.0<1>:f r29.0<1;1,0>:f r61.0<1;1,0>:f {F@2}
(W)     sync.nop null {$12.src}
(W)     mov (2|M0) r16.0<1>:ud r20.0<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) null r16 r28:2 0x0 0x0200D584 {A@1,$0} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r30.0<1>:f r30.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r31.0<1>:f r31.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$1.dst}
(W)     mul (8|M0) r30.0<1>:f r30.0<1;1,0>:f r62.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r31.0<1>:f r31.0<1;1,0>:f r63.0<1;1,0>:f {F@2}
(W)     sync.nop null {$13.src}
(W)     mov (2|M0) r17.0<1>:ud r20.2<1;1,0>:ud {I@7}
(W)     send.ugm (1|M0) null r17 r30:2 0x0 0x0200D584 {A@1,$1} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r32.0<1>:f r32.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r33.0<1>:f r33.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$2.dst}
(W)     mul (8|M0) r32.0<1>:f r32.0<1;1,0>:f r64.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r33.0<1>:f r33.0<1;1,0>:f r65.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r18.0<1>:ud r20.4<1;1,0>:ud
(W)     send.ugm (1|M0) null r18 r32:2 0x0 0x0200D584 {A@1,$2} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r66.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r67.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r19.0<1>:ud r20.6<1;1,0>:ud
(W)     send.ugm (1|M0) null r19 r34:2 0x0 0x0200D584 {A@1,$3} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r36.0<1>:f r36.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r37.0<1>:f r37.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$4.dst}
(W)     mul (8|M0) r36.0<1>:f r36.0<1;1,0>:f r68.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r37.0<1>:f r37.0<1;1,0>:f r69.0<1;1,0>:f {F@2}
(W)     sync.nop null {$0.src}
(W)     mov (2|M0) r16.0<1>:ud r21.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r16 r36:2 0x0 0x0200D584 {A@1,$4} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$5.dst}
(W)     mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r70.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r71.0<1;1,0>:f {F@2}
(W)     sync.nop null {$1.src}
(W)     mov (2|M0) r17.0<1>:ud r21.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r17 r38:2 0x0 0x0200D584 {A@1,$5} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$6.dst}
(W)     mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r72.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r73.0<1;1,0>:f {F@2}
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r18.0<1>:ud r21.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r18 r40:2 0x0 0x0200D584 {A@1,$6} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$7.dst}
(W)     mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r74.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r75.0<1;1,0>:f {F@2}
(W)     sync.nop null {$3.src}
(W)     mov (2|M0) r19.0<1>:ud r21.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r19 r42:2 0x0 0x0200D584 {A@1,$7} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$8.dst}
(W)     mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r76.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r77.0<1;1,0>:f {F@2}
(W)     sync.nop null {$4.src}
(W)     mov (2|M0) r16.0<1>:ud r22.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r16 r44:2 0x0 0x0200D584 {A@1,$8} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$9.dst}
(W)     mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r78.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r79.0<1;1,0>:f {F@2}
(W)     sync.nop null {$5.src}
(W)     mov (2|M0) r17.0<1>:ud r22.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r17 r46:2 0x0 0x0200D584 {A@1,$9} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$10.dst}
(W)     mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r80.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r81.0<1;1,0>:f {F@2}
(W)     sync.nop null {$6.src}
(W)     mov (2|M0) r18.0<1>:ud r22.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r18 r48:2 0x0 0x0200D584 {A@1,$10} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$11.dst}
(W)     mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r82.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r83.0<1;1,0>:f {F@2}
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r19.0<1>:ud r22.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r19 r50:2 0x0 0x0200D584 {A@1,$11} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$12.dst}
(W)     mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r84.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r85.0<1;1,0>:f {F@2}
(W)     sync.nop null {$8.src}
(W)     mov (2|M0) r16.0<1>:ud r23.0<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r16 r52:2 0x0 0x0200D584 {A@1,$12} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$13.dst}
(W)     mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r86.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r87.0<1;1,0>:f {F@2}
(W)     sync.nop null {$9.src}
(W)     mov (2|M0) r17.0<1>:ud r23.2<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r17 r54:2 0x0 0x0200D584 {A@1,$13} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r88.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r89.0<1;1,0>:f {F@2}
(W)     sync.nop null {$10.src}
(W)     mov (2|M0) r18.0<1>:ud r23.4<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r18 r56:2 0x0 0x0200D584 {A@1,$14} // store.ugm.d32x16t.a64
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r5.0<0;1,0>:f
(W)     mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r90.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r91.0<1;1,0>:f {F@2}
(W)     sync.nop null {$11.src}
(W)     mov (2|M0) r19.0<1>:ud r23.6<1;1,0>:ud {I@4}
(W)     send.ugm (1|M0) null r19 r58:2 0x0 0x0200D584 {A@1,$15} // store.ugm.d32x16t.a64
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     jmpi LEnd
LAny:
(W)     mov (2|M0) r3.6<1>:ud r4.0<1;1,0>:ud
(W)     shr (1|M0) r3.5<1>:ud r1.6<0;1,0>:ud 7:w {I@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 0x0:ud {I@1}  // no whole block: nothing to do
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     mov (8|M0) r6.0<1>:ud 0x0:ud
(W)     mov (8|M0) r7.0<1>:ud 0x0:ud
(W)     sync.nop null {A@1}
LSquare:
(W)     mov (2|M0) r16.0<1>:ud r4.0<1;1,0>:ud
(W)     send.ugm (1|M0) r28 r16 null:0 0x0 0x0220D580 {A@1,$1}
(W)     mad (8|M0) r6.0<1>:f r6.0<1;0>:f r28.0<1;0>:f r28.0<1>:f {$1.dst}
(W)     mad (8|M0) r7.0<1>:f r7.0<1;0>:f r29.0<1;0>:f r29.0<1>:f
(W)     addc (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 0x200:ud {AccWrEn}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r3.5<1>:d r3.5<0;1,0>:d -1:w {I@2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r3.5<0;1,0>:d 0:w {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LSquare
(W)     add (8|M0) r8.0<1>:f r6.0<1;1,0>:f r7.0<1;1,0>:f
(W)     mov (4|M0) r9.0<1>:ud r8.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r8.0<1>:f r8.0<1;1,0>:f r9.0<1;1,0>:f {A@1}
(W)     add (1|M0) r9.0<1>:f r8.0<0;1,0>:f r8.2<0;1,0>:f {A@1}
(W)     add (1|M0) r9.1<1>:f r8.1<0;1,0>:f r8.3<0;1,0>:f {F@1}
(W)     add (1|M0) r10.0<1>:f r9.0<0;1,0>:f r9.1<0;1,0>:f {F@1}
(W)     shl (1|M0) r11.0<1>:ud r3.2<0;1,0>:ud 2:w
(W)     send.slm (1|M0) null r11 r10:1 0x0 0x02008504 {A@1,$14} // store.slm.d32x1t.a32
(W)     sync.nop null {$14.src}
(W)     send.slm (1|M0) r12 r0 null:0 0x0 0x0210001F {$14} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r12.0<1;1,0>:ud {$14.dst}
(W)     mov (1|M0) r12.2<1>:ud 0x0:ud
(W)     mov (2|M0) r12.10<1>:ub r0.11<0;1,0>:ub {I@1}
(W)     send.gtwy (1|M0) null r12 null:0 0x0 0x02000004 {A@1,$14} // signal barrier
(W)     sync.bar null
(W)     mov (1|M0) r11.0<1>:ud 0x0:ud {I@4}
(W)     sync.nop null {$14.src}
(W)     send.slm (1|M0) r10 r11 null:0 0x0 0x0210C500 {A@1,$14} // load.slm.d32x8t.a32
(W)     add (1|M0) r5.1<1>:f r10.0<0;1,0>:f 0.0:f {$14.dst}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.1<0;1,0>:f {F@1}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.2<0;1,0>:f {F@1}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.3<0;1,0>:f {F@1}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.4<0;1,0>:f {F@1}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.5<0;1,0>:f {F@1}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.6<0;1,0>:f {F@1}
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r10.7<0;1,0>:f {F@1}
(W)     sync.nop null {A@1}
(W)     mov (1|M0) r8.2<1>:f r1.6<0;1,0>:ud {A@1}
(W)     mov (1|M0) r8.5<1>:ud 0x4F800000:ud {A@1}
(W)     and (1|M0) (eq)f0.1 null<1>:d r8.2<0;1,0>:d 8388607:d {A@1}
(W)     and (1|M0) (eq)f1.0 r8.3<1>:d r8.2<0;1,0>:d 2139095040:d {A@1}
(W)     cmp (1|M0) (ge)f1.1 null<1>:ud r8.3<0;1,0>:ud 0x64000000:ud {A@1}
(W&f1.0) sel (1|M0) r8.4<1>:f r8.5<0;1,0>:f 1.0:f {A@1}
(W&~f0.1) cmp (1|M0) (eq)f0.1 null<1>:d r8.3<0;1,0>:d 0:w {A@1}
(W&~f1.1) sel (1|M0) r8.4<1>:f r8.4<0;1,0>:f 0x2F800000:f {A@1}
(W)     mul (1|M0) r8.3<1>:f r8.2<0;1,0>:f r8.4<0;1,0>:f {A@1}
(W)     not (1|M0) f1.1<1>:uw f0.1<0;1,0>:uw {A@1}
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r8.5<1>:f r8.3<0;1,0>:f {$9}
(W)     sync.nop null {$9.dst}
(W)     mul (1|M0) r8.5<1>:f r8.5<0;1,0>:f r5.1<0;1,0>:f {A@1}
(W&f1.1) cmp (1|M0) (eq)f1.1 null<1>:f r5.1<0;1,0>:f r8.2<0;1,0>:f {A@1}
(W)     mul (1|M0) r8.2<1>:f r8.5<0;1,0>:f r8.4<0;1,0>:f {A@1}
(W&~f1.1) sel (1|M0) r8.2<1>:f r8.2<0;1,0>:f 1.0:f {A@1}
(W)     add (1|M0) r8.2<1>:f r8.2<0;1,0>:f r1.7<0;1,0>:f {A@1}
(W)     sync.nop null {A@1}
(W)     math.rsqt (1|M0) r5.0<1>:f r8.2<0;1,0>:f {$10}
(W)     sync.nop null {$10.dst}
(W)     mov (2|M0) r4.0<1>:ud r3.6<1;1,0>:ud
(W)     shr (1|M0) r3.5<1>:ud r1.6<0;1,0>:ud 7:w
(W)     sync.nop null {A@1}
LScale:
(W)     mov (2|M0) r16.0<1>:ud r4.0<1;1,0>:ud
(W)     send.ugm (1|M0) r28 r16 null:0 0x0 0x0220D580 {A@1,$2}
(W)     sync.nop null {$2.src}
(W)     mov (2|M0) r16.0<1>:ud r4.2<1;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r44 r16 null:0 0x0 0x0220D580 {A@1,$3}
(W)     mul (8|M0) r28.0<1>:f r28.0<1;1,0>:f r5.0<0;1,0>:f {$2.dst}
(W)     mul (8|M0) r29.0<1>:f r29.0<1;1,0>:f r5.0<0;1,0>:f
(W)     sync.nop null {$3.dst}
(W)     mul (8|M0) r28.0<1>:f r28.0<1;1,0>:f r44.0<1;1,0>:f {F@2}
(W)     mul (8|M0) r29.0<1>:f r29.0<1;1,0>:f r45.0<1;1,0>:f {F@2}
(W)     mov (2|M0) r18.0<1>:ud r4.4<1;1,0>:ud
(W)     send.ugm (1|M0) null r18 r28:2 0x0 0x0200D584 {A@1,$4}
(W)     addc (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 0x200:ud {AccWrEn}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r4.2<1>:ud r4.2<0;1,0>:ud 0x200:ud {AccWrEn,I@1}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r4.3<1>:ud r4.3<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r4.4<1>:ud r4.4<0;1,0>:ud 0x200:ud {AccWrEn,I@1}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r4.5<1>:ud r4.5<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r3.5<1>:d r3.5<0;1,0>:d -1:w {I@2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r3.5<0;1,0>:d 0:w {I@1}
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W&f0.0) jmpi LScale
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
