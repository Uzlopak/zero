// gdn_accept(x4, dt, a, state4, alpha, deltas, step, heads, key_heads): applies the first step.tokens updates of a
// deferred gdn run (flags 2) to the delta-net memory, bit-identical to running gdn on the accepted tokens. Per token t:
// decay = exp(softplus(alpha[t][head] + dt[head]) * a[head]) and s = fma(k_t, delta_t[row], s * decay).
// One SIMD8 thread owns 4 adjacent rows of 128 columns, which share the key and the decay; 64 rows per group of 128,
// grid (2, value heads). The update has no sum over columns, so the state and the key stay in memory order:
// register n of a row holds columns 8n..8n+7, moved by two 256-byte blocks a row. Stateless 64-bit addressing.
// r1 x4, dt, a, state4 (inline); r2 alpha, deltas, step, heads (r2.6), key_heads (r2.7); r3.0-1 the first state
// address; r4.0 tokens, r4.1 t; r5 rate, r6 bias, r7.0-2 the key, alpha and delta strides; r9.0 the carry of an address
// (acc0 is only good for a mov); r32-95 the state; r112-119 its addresses outside the loop.
// Token t: r96-111 the key, r18 alpha, r19 the 4 deltas, r10-13 their addresses.
// Token t + 1: r112-127 the key, r20 alpha, r21 the 4 deltas, r14-17 their addresses.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // oword aligned block read x2: the arguments
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// rowid = head * 128 + (group * 16 + subgroup) * 4; the state row is at rowid * 512 bytes, its delta at rowid * 4.
(W)     shl (1|M0) r8.0<1>:ud r0.6<0;1,0>:ud 2:w
(W)     shl (1|M0) r8.1<1>:ud r0.6<0;1,0>:ud 7:w
(W)     shl (1|M0) r8.2<1>:ud r0.1<0;1,0>:ud 4:w
(W)     mov (1|M0) r8.3<1>:ud r0.8<0;1,0>:ub
(W)     add (1|M0) r8.2<1>:ud r8.2<0;1,0>:ud r8.3<0;1,0>:ud {I@1}
(W)     shl (1|M0) r8.2<1>:ud r8.2<0;1,0>:ud 2:w {I@1}
(W)     add (1|M0) r8.1<1>:ud r8.1<0;1,0>:ud r8.2<0;1,0>:ud {I@1}
(W)     shl (1|M0) r8.4<1>:ud r8.1<0;1,0>:ud 9:w {I@1}
(W)     shl (1|M0) r8.5<1>:ud r8.1<0;1,0>:ud 2:w
(W)     mov (1|M0) r8.6<1>:ud 256:w
(W)     mov (1|M0) r8.7<1>:ud 4:w
(W)     addc (1|M0) r5.0<1>:ud r1.4<0;1,0>:ud r8.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r5.1<1>:ud r9.0<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     addc (1|M0) r6.0<1>:ud r1.2<0;1,0>:ud r8.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r6.1<1>:ud r9.0<0;1,0>:ud r1.3<0;1,0>:ud {I@1}
        sync.nop null {$0.dst}
(W)     addc (1|M0) r4.0<1>:ud r2.4<0;1,0>:ud r8.7<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r4.1<1>:ud r9.0<0;1,0>:ud r2.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r4 r4 null:0 0x0 0x02108580 {A@1,$1} // load.ugm.d32x1t.a64: tokens = step[1]
(W)     send.ugm (1|M0) r5 r5 null:0 0x0 0x02108580 {$6} // load.ugm.d32x1t.a64: rate = a[head]
(W)     send.ugm (1|M0) r6 r6 null:0 0x0 0x02108580 {$7} // load.ugm.d32x1t.a64: bias = dt[head]
(W)     addc (1|M0) r3.0<1>:ud r1.6<0;1,0>:ud r8.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r3.1<1>:ud r9.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
// The addresses of the state's 256-byte blocks: base r3 plus 256 a block, the carries through acc0.
(W)     mov (8|M0) r24.0<1>:uw 0x76543210:v
(W)     shl (8|M0) r26.0<1>:ud r24.0<1;1,0>:uw 8:w {I@1}
(W)     addc (8|M0) r22.0<1>:ud r26.0<1;1,0>:ud r3.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r23.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r23.0<1>:ud r23.0<1;1,0>:ud r3.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r112.0<1>:ud r22.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r112.1<1>:ud r23.0<0;1,0>:ud
(W)     mov (1|M0) r113.0<1>:ud r22.1<0;1,0>:ud
(W)     mov (1|M0) r113.1<1>:ud r23.1<0;1,0>:ud
(W)     mov (1|M0) r114.0<1>:ud r22.2<0;1,0>:ud
(W)     mov (1|M0) r114.1<1>:ud r23.2<0;1,0>:ud
(W)     mov (1|M0) r115.0<1>:ud r22.3<0;1,0>:ud
(W)     mov (1|M0) r115.1<1>:ud r23.3<0;1,0>:ud
(W)     mov (1|M0) r116.0<1>:ud r22.4<0;1,0>:ud
(W)     mov (1|M0) r116.1<1>:ud r23.4<0;1,0>:ud
(W)     mov (1|M0) r117.0<1>:ud r22.5<0;1,0>:ud
(W)     mov (1|M0) r117.1<1>:ud r23.5<0;1,0>:ud
(W)     mov (1|M0) r118.0<1>:ud r22.6<0;1,0>:ud
(W)     mov (1|M0) r118.1<1>:ud r23.6<0;1,0>:ud
(W)     mov (1|M0) r119.0<1>:ud r22.7<0;1,0>:ud
(W)     mov (1|M0) r119.1<1>:ud r23.7<0;1,0>:ud
(W)     send.ugm (1|M0) r32 r112 null:0 0x0 0x0280F580 {A@1,$8} // load.ugm.d32x64t.a64: the state
(W)     send.ugm (1|M0) r40 r113 null:0 0x0 0x0280F580 {$9} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r48 r114 null:0 0x0 0x0280F580 {$10} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r56 r115 null:0 0x0 0x0280F580 {$11} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r64 r116 null:0 0x0 0x0280F580 {$12} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r72 r117 null:0 0x0 0x0280F580 {$13} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r80 r118 null:0 0x0 0x0280F580 {$14} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r88 r119 null:0 0x0 0x0280F580 {$15} // load.ugm.d32x64t.a64
// key = head % key_heads: the quotient by a float reciprocal is at most one off, which the two compares repair.
(W)     mov (1|M0) r22.0<1>:f r0.6<0;1,0>:ud
(W)     mov (1|M0) r23.0<1>:f r2.7<0;1,0>:ud
(W)     math.inv (1|M0) r24.0<1>:f r23.0<0;1,0>:f {@1,$0}
(W)     mul (1|M0) r25.0<1>:f r22.0<0;1,0>:f r24.0<0;1,0>:f {$0.dst}
(W)     mov (1|M0) r26.0<1>:ud r25.0<0;1,0>:f {A@1}
(W)     mul (1|M0) r26.0<1>:d r26.0<0;1,0>:d r2.14<0;1,0>:uw {A@1}
(W)     add (1|M0) r26.0<1>:d r0.6<0;1,0>:d -r26.0<0;1,0>:d {I@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:d r26.0<0;1,0>:d 0:w {I@1}
(W&f0.0) add (1|M0) r26.0<1>:d r26.0<0;1,0>:d r2.7<0;1,0>:d {I@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:d r26.0<0;1,0>:d r2.7<0;1,0>:d {I@1}
(W&f0.0) add (1|M0) r26.0<1>:d r26.0<0;1,0>:d -r2.7<0;1,0>:d {I@1}
// A token is key_heads queries, key_heads keys and heads values of 512 bytes; the key is at (key_heads + key) * 512.
(W)     add (1|M0) r26.0<1>:d r26.0<0;1,0>:d r2.7<0;1,0>:d {I@1}
(W)     shl (1|M0) r26.0<1>:ud r26.0<0;1,0>:ud 9:w {I@1}
(W)     shl (1|M0) r7.2<1>:ud r2.6<0;1,0>:ud 9:w
(W)     shl (1|M0) r7.0<1>:ud r2.7<0;1,0>:ud 10:w
(W)     shl (1|M0) r7.1<1>:ud r2.6<0;1,0>:ud 2:w
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud r7.2<0;1,0>:ud {I@2}
(W)     addc (1|M0) r10.0<1>:ud r1.0<0;1,0>:ud r26.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r10.1<1>:ud r9.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r11.0<1>:ud r10.0<0;1,0>:ud r8.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r11.1<1>:ud r9.0<0;1,0>:ud r10.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r12.0<1>:ud r2.0<0;1,0>:ud r8.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r12.1<1>:ud r9.0<0;1,0>:ud r2.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r13.0<1>:ud r2.2<0;1,0>:ud r8.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r13.1<1>:ud r9.0<0;1,0>:ud r2.3<0;1,0>:ud {I@1}
// Token 0 is there even when none is accepted.
(W)     send.ugm (1|M0) r96 r10 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r104 r11 null:0 0x0 0x0280F580 {$3} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r18 r12 null:0 0x0 0x02108580 {$4} // load.ugm.d32x1t.a64
(W)     send.ugm (1|M0) r19 r13 null:0 0x0 0x0210B580 {$5} // load.ugm.d32x4t.a64
// No tokens: nothing to apply; the thread ends without a store.
        sync.allwr ($1,$6,$7)
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.0<0;1,0>:ud 0:w
(W&f0.0) jmpi Lempty
(W)     mov (1|M0) r4.1<1>:ud 0:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.0<0;1,0>:ud 1:w
// The state sends have read their addresses before the second key lands on them.
        sync.allrd ($8,$9,$10,$11,$12,$13,$14,$15)
// Addresses and loads only of tokens there are.
(W&f0.0) jmpi Lone
(W)     addc (1|M0) r14.0<1>:ud r10.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r14.1<1>:ud r9.0<0;1,0>:ud r10.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r15.0<1>:ud r11.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r15.1<1>:ud r9.0<0;1,0>:ud r11.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r16.0<1>:ud r12.0<0;1,0>:ud r7.1<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r16.1<1>:ud r9.0<0;1,0>:ud r12.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r17.0<1>:ud r13.0<0;1,0>:ud r7.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r17.1<1>:ud r9.0<0;1,0>:ud r13.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r112 r14 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r120 r15 null:0 0x0 0x0280F580 {$7} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r20 r16 null:0 0x0 0x02108580 {$0} // load.ugm.d32x1t.a64
(W)     send.ugm (1|M0) r21 r17 null:0 0x0 0x0210B580 {$1} // load.ugm.d32x4t.a64
Lone:
// Each pointer set moves 2 tokens at a time.
(W)     mul (4|M0) r7.0<1>:d r7.0<1;1,0>:d 2:w {I@1}
        sync.allwr ($8,$9,$10,$11,$12,$13,$14,$15)
Lfirst:
// softplus: biased above 20, else log1p(e) = log(w) * e / (w - 1), w = 1 + e: the digits lost in w cancel. e where w is 1.
(W)     add (1|M0) r22.0<1>:f r18.0<0;1,0>:f r6.0<0;1,0>:f {$4.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r22.0<0;1,0>:f 20.0:f {F@1}
(W)     mul (1|M0) r23.0<1>:f r22.0<0;1,0>:f 1.442695e+00:f
(W)     math.exp (1|M0) r24.0<1>:f r23.0<0;1,0>:f {@1,$8}
(W)     add (1|M0) r25.0<1>:f r24.0<0;1,0>:f 1.0:f {$8.dst}
(W)     math.log (1|M0) r26.0<1>:f r25.0<0;1,0>:f {@1,$9}
(W)     add (1|M0) r27.0<1>:f r25.0<0;1,0>:f -1.0:f
(W)     cmp (1|M0) (eq)f1.0 null<1>:f r27.0<0;1,0>:f 0.0:f {F@1}
(W)     math.inv (1|M0) r28.0<1>:f r27.0<0;1,0>:f {@2,$8}
(W)     mul (1|M0) r29.0<1>:f r26.0<0;1,0>:f r24.0<0;1,0>:f {$9.dst}
        sync.nop null {$8.dst}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r28.0<0;1,0>:f {F@1}
(W&f1.0) mov (1|M0) r29.0<1>:f r24.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 6.931472e-01:f {F@1}
(W&f0.0) mov (1|M0) r29.0<1>:f r22.0<0;1,0>:f {F@1}
// decay = exp2(softplus * log2 e * rate); s = fma(k, delta, s * decay), 4 registers a pass:
// all the accumulators of a thread with 128 registers.
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r5.0<0;1,0>:f {F@1}
(W)     math.exp (1|M0) r30.0<1>:f r29.0<0;1,0>:f {@1,$8}
        sync.allwr ($8,$2,$3,$5)
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r19.0<0>:f
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r19.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r19.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r36.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r37.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r38.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r36.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r19.0<0>:f
        mad (8|M0) r37.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r19.0<0>:f
        mad (8|M0) r38.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r19.0<0>:f
        mad (8|M0) r39.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r19.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r19.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r19.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r45.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r46.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r44.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r19.0<0>:f
        mad (8|M0) r45.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r19.0<0>:f
        mad (8|M0) r46.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r19.0<0>:f
        mad (8|M0) r47.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r19.1<0>:f
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r19.1<0>:f
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r19.1<0>:f
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r19.1<0>:f
        mul (8|M0) acc0.0<1>:f r52.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r53.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r52.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r19.1<0>:f
        mad (8|M0) r53.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r19.1<0>:f
        mad (8|M0) r54.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r19.1<0>:f
        mad (8|M0) r55.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r19.1<0>:f
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r19.1<0>:f
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r19.1<0>:f
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r19.1<0>:f
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r19.1<0>:f
        mul (8|M0) acc0.0<1>:f r60.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r61.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r62.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r60.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r19.1<0>:f
        mad (8|M0) r61.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r19.1<0>:f
        mad (8|M0) r62.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r19.1<0>:f
        mad (8|M0) r63.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r19.1<0>:f
        mul (8|M0) acc0.0<1>:f r64.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r65.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r66.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r67.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r64.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r19.2<0>:f
        mad (8|M0) r65.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r19.2<0>:f
        mad (8|M0) r66.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r19.2<0>:f
        mad (8|M0) r67.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r19.2<0>:f
        mul (8|M0) acc0.0<1>:f r68.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r69.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r70.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r71.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r68.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r19.2<0>:f
        mad (8|M0) r69.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r19.2<0>:f
        mad (8|M0) r70.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r19.2<0>:f
        mad (8|M0) r71.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r19.2<0>:f
        mul (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r73.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r74.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r75.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r72.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r19.2<0>:f
        mad (8|M0) r73.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r19.2<0>:f
        mad (8|M0) r74.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r19.2<0>:f
        mad (8|M0) r75.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r19.2<0>:f
        mul (8|M0) acc0.0<1>:f r76.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r77.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r78.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r79.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r76.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r19.2<0>:f
        mad (8|M0) r77.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r19.2<0>:f
        mad (8|M0) r78.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r19.2<0>:f
        mad (8|M0) r79.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r19.2<0>:f
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r81.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r82.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r83.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r80.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r19.3<0>:f
        mad (8|M0) r81.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r19.3<0>:f
        mad (8|M0) r82.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r19.3<0>:f
        mad (8|M0) r83.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r19.3<0>:f
        mul (8|M0) acc0.0<1>:f r84.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r85.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r86.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r84.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r19.3<0>:f
        mad (8|M0) r85.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r19.3<0>:f
        mad (8|M0) r86.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r19.3<0>:f
        mad (8|M0) r87.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r19.3<0>:f
        mul (8|M0) acc0.0<1>:f r88.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r89.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r90.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r91.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r88.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r19.3<0>:f
        mad (8|M0) r89.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r19.3<0>:f
        mad (8|M0) r90.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r19.3<0>:f
        mad (8|M0) r91.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r19.3<0>:f
        mul (8|M0) acc0.0<1>:f r92.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r93.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r94.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r95.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r92.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r19.3<0>:f
        mad (8|M0) r93.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r19.3<0>:f
        mad (8|M0) r94.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r19.3<0>:f
        mad (8|M0) r95.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r19.3<0>:f
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 1:w
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r4.1<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r4.2<1>:ud r4.1<0;1,0>:ud 1:w
(W&f0.0) jmpi Lstore
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r4.2<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W&f1.0) jmpi Lsecond
(W)     addc (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r10.1<1>:ud r9.0<0;1,0>:ud r10.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r11.1<1>:ud r9.0<0;1,0>:ud r11.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud r7.1<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r12.1<1>:ud r9.0<0;1,0>:ud r12.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r7.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r13.1<1>:ud r9.0<0;1,0>:ud r13.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r96 r10 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r104 r11 null:0 0x0 0x0280F580 {$3} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r18 r12 null:0 0x0 0x02108580 {$4} // load.ugm.d32x1t.a64
(W)     send.ugm (1|M0) r19 r13 null:0 0x0 0x0210B580 {$5} // load.ugm.d32x4t.a64
Lsecond:
// softplus: biased above 20, else log1p(e) = log(w) * e / (w - 1), w = 1 + e: the digits lost in w cancel. e where w is 1.
(W)     add (1|M0) r22.0<1>:f r20.0<0;1,0>:f r6.0<0;1,0>:f {$0.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r22.0<0;1,0>:f 20.0:f {F@1}
(W)     mul (1|M0) r23.0<1>:f r22.0<0;1,0>:f 1.442695e+00:f
(W)     math.exp (1|M0) r24.0<1>:f r23.0<0;1,0>:f {@1,$8}
(W)     add (1|M0) r25.0<1>:f r24.0<0;1,0>:f 1.0:f {$8.dst}
(W)     math.log (1|M0) r26.0<1>:f r25.0<0;1,0>:f {@1,$9}
(W)     add (1|M0) r27.0<1>:f r25.0<0;1,0>:f -1.0:f
(W)     cmp (1|M0) (eq)f1.0 null<1>:f r27.0<0;1,0>:f 0.0:f {F@1}
(W)     math.inv (1|M0) r28.0<1>:f r27.0<0;1,0>:f {@2,$8}
(W)     mul (1|M0) r29.0<1>:f r26.0<0;1,0>:f r24.0<0;1,0>:f {$9.dst}
        sync.nop null {$8.dst}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r28.0<0;1,0>:f {F@1}
(W&f1.0) mov (1|M0) r29.0<1>:f r24.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 6.931472e-01:f {F@1}
(W&f0.0) mov (1|M0) r29.0<1>:f r22.0<0;1,0>:f {F@1}
// decay = exp2(softplus * log2 e * rate); s = fma(k, delta, s * decay), 4 registers a pass:
// all the accumulators of a thread with 128 registers.
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r5.0<0;1,0>:f {F@1}
(W)     math.exp (1|M0) r30.0<1>:f r29.0<0;1,0>:f {@1,$8}
        sync.allwr ($8,$6,$7,$1)
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r21.0<0>:f
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r21.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r114.0<1;0>:f r21.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r115.0<1;0>:f r21.0<0>:f
        mul (8|M0) acc0.0<1>:f r36.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r37.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r38.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r36.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r21.0<0>:f
        mad (8|M0) r37.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r21.0<0>:f
        mad (8|M0) r38.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r21.0<0>:f
        mad (8|M0) r39.0<1>:f acc3.0<1;0>:f r119.0<1;0>:f r21.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r21.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r21.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r122.0<1;0>:f r21.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r123.0<1;0>:f r21.0<0>:f
        mul (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r45.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r46.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r44.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r21.0<0>:f
        mad (8|M0) r45.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r21.0<0>:f
        mad (8|M0) r46.0<1>:f acc2.0<1;0>:f r126.0<1;0>:f r21.0<0>:f
        mad (8|M0) r47.0<1>:f acc3.0<1;0>:f r127.0<1;0>:f r21.0<0>:f
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r21.1<0>:f
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r21.1<0>:f
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r114.0<1;0>:f r21.1<0>:f
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r115.0<1;0>:f r21.1<0>:f
        mul (8|M0) acc0.0<1>:f r52.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r53.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r52.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r21.1<0>:f
        mad (8|M0) r53.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r21.1<0>:f
        mad (8|M0) r54.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r21.1<0>:f
        mad (8|M0) r55.0<1>:f acc3.0<1;0>:f r119.0<1;0>:f r21.1<0>:f
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r21.1<0>:f
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r21.1<0>:f
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r122.0<1;0>:f r21.1<0>:f
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r123.0<1;0>:f r21.1<0>:f
        mul (8|M0) acc0.0<1>:f r60.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r61.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r62.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r60.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r21.1<0>:f
        mad (8|M0) r61.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r21.1<0>:f
        mad (8|M0) r62.0<1>:f acc2.0<1;0>:f r126.0<1;0>:f r21.1<0>:f
        mad (8|M0) r63.0<1>:f acc3.0<1;0>:f r127.0<1;0>:f r21.1<0>:f
        mul (8|M0) acc0.0<1>:f r64.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r65.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r66.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r67.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r64.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r21.2<0>:f
        mad (8|M0) r65.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r21.2<0>:f
        mad (8|M0) r66.0<1>:f acc2.0<1;0>:f r114.0<1;0>:f r21.2<0>:f
        mad (8|M0) r67.0<1>:f acc3.0<1;0>:f r115.0<1;0>:f r21.2<0>:f
        mul (8|M0) acc0.0<1>:f r68.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r69.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r70.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r71.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r68.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r21.2<0>:f
        mad (8|M0) r69.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r21.2<0>:f
        mad (8|M0) r70.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r21.2<0>:f
        mad (8|M0) r71.0<1>:f acc3.0<1;0>:f r119.0<1;0>:f r21.2<0>:f
        mul (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r73.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r74.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r75.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r72.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r21.2<0>:f
        mad (8|M0) r73.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r21.2<0>:f
        mad (8|M0) r74.0<1>:f acc2.0<1;0>:f r122.0<1;0>:f r21.2<0>:f
        mad (8|M0) r75.0<1>:f acc3.0<1;0>:f r123.0<1;0>:f r21.2<0>:f
        mul (8|M0) acc0.0<1>:f r76.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r77.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r78.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r79.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r76.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r21.2<0>:f
        mad (8|M0) r77.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r21.2<0>:f
        mad (8|M0) r78.0<1>:f acc2.0<1;0>:f r126.0<1;0>:f r21.2<0>:f
        mad (8|M0) r79.0<1>:f acc3.0<1;0>:f r127.0<1;0>:f r21.2<0>:f
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r81.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r82.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r83.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r80.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r21.3<0>:f
        mad (8|M0) r81.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r21.3<0>:f
        mad (8|M0) r82.0<1>:f acc2.0<1;0>:f r114.0<1;0>:f r21.3<0>:f
        mad (8|M0) r83.0<1>:f acc3.0<1;0>:f r115.0<1;0>:f r21.3<0>:f
        mul (8|M0) acc0.0<1>:f r84.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r85.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r86.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r84.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r21.3<0>:f
        mad (8|M0) r85.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r21.3<0>:f
        mad (8|M0) r86.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r21.3<0>:f
        mad (8|M0) r87.0<1>:f acc3.0<1;0>:f r119.0<1;0>:f r21.3<0>:f
        mul (8|M0) acc0.0<1>:f r88.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r89.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r90.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r91.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r88.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r21.3<0>:f
        mad (8|M0) r89.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r21.3<0>:f
        mad (8|M0) r90.0<1>:f acc2.0<1;0>:f r122.0<1;0>:f r21.3<0>:f
        mad (8|M0) r91.0<1>:f acc3.0<1;0>:f r123.0<1;0>:f r21.3<0>:f
        mul (8|M0) acc0.0<1>:f r92.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r93.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r94.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r95.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r92.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r21.3<0>:f
        mad (8|M0) r93.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r21.3<0>:f
        mad (8|M0) r94.0<1>:f acc2.0<1;0>:f r126.0<1;0>:f r21.3<0>:f
        mad (8|M0) r95.0<1>:f acc3.0<1;0>:f r127.0<1;0>:f r21.3<0>:f
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 1:w
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r4.1<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r4.2<1>:ud r4.1<0;1,0>:ud 1:w
(W&f0.0) jmpi Lstore
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r4.2<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W&f1.0) jmpi Lfirst
(W)     addc (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r14.1<1>:ud r9.0<0;1,0>:ud r14.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r15.1<1>:ud r9.0<0;1,0>:ud r15.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r16.0<1>:ud r16.0<0;1,0>:ud r7.1<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r16.1<1>:ud r9.0<0;1,0>:ud r16.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r17.0<1>:ud r17.0<0;1,0>:ud r7.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r17.1<1>:ud r9.0<0;1,0>:ud r17.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r112 r14 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r120 r15 null:0 0x0 0x0280F580 {$7} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r20 r16 null:0 0x0 0x02108580 {$0} // load.ugm.d32x1t.a64
(W)     send.ugm (1|M0) r21 r17 null:0 0x0 0x0210B580 {$1} // load.ugm.d32x4t.a64
(W)     jmpi Lfirst
Lstore:
// The addresses of the state's 256-byte blocks: base r3 plus 256 a block, the carries through acc0.
(W)     mov (8|M0) r24.0<1>:uw 0x76543210:v
(W)     shl (8|M0) r26.0<1>:ud r24.0<1;1,0>:uw 8:w {I@1}
(W)     addc (8|M0) r22.0<1>:ud r26.0<1;1,0>:ud r3.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r23.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r23.0<1>:ud r23.0<1;1,0>:ud r3.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r112.0<1>:ud r22.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r112.1<1>:ud r23.0<0;1,0>:ud
(W)     mov (1|M0) r113.0<1>:ud r22.1<0;1,0>:ud
(W)     mov (1|M0) r113.1<1>:ud r23.1<0;1,0>:ud
(W)     mov (1|M0) r114.0<1>:ud r22.2<0;1,0>:ud
(W)     mov (1|M0) r114.1<1>:ud r23.2<0;1,0>:ud
(W)     mov (1|M0) r115.0<1>:ud r22.3<0;1,0>:ud
(W)     mov (1|M0) r115.1<1>:ud r23.3<0;1,0>:ud
(W)     mov (1|M0) r116.0<1>:ud r22.4<0;1,0>:ud
(W)     mov (1|M0) r116.1<1>:ud r23.4<0;1,0>:ud
(W)     mov (1|M0) r117.0<1>:ud r22.5<0;1,0>:ud
(W)     mov (1|M0) r117.1<1>:ud r23.5<0;1,0>:ud
(W)     mov (1|M0) r118.0<1>:ud r22.6<0;1,0>:ud
(W)     mov (1|M0) r118.1<1>:ud r23.6<0;1,0>:ud
(W)     mov (1|M0) r119.0<1>:ud r22.7<0;1,0>:ud
(W)     mov (1|M0) r119.1<1>:ud r23.7<0;1,0>:ud
(W)     send.ugm (1|M0) null r112 r32:8 0x0 0x0200F584 {A@1,$0} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r113 r40:8 0x0 0x0200F584 {$1} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r114 r48:8 0x0 0x0200F584 {$2} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r115 r56:8 0x0 0x0200F584 {$3} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r116 r64:8 0x0 0x0200F584 {$4} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r117 r72:8 0x0 0x0200F584 {$5} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r118 r80:8 0x0 0x0200F584 {$6} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r119 r88:8 0x0 0x0200F584 {$7} // store.ugm.d32x64t.a64
(W)     jmpi Ldone
// The loads must land before the thread ends.
Lempty:
        sync.allwr ($2,$3,$4,$5,$8,$9,$10,$11,$12,$13,$14,$15)
Ldone:
// Exit: the thread ends.
(W)     mov (8|M0)               r127.0<1>:f   r0.0<1;1,0>:f                   {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3240:
(W)     mov (16|M0)              null<1>:ud    0xA0DA8FE2:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC4966FE5:ud                             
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
