// gdn_accept(x4, dt, a, state4, alpha, deltas, step, heads, key_heads): applies the first step.tokens updates of a
// deferred gdn run (flags 2) to the delta-net memory, bit-identical to running gdn on the accepted tokens. Per token t:
// decay = exp(softplus(alpha[t][head] + dt[head]) * a[head]) and s = fma(k_t, delta_t[row], s * decay).
// One SIMD8 thread owns one row of 128 columns; 16 rows per group of 128, grid (8, value heads). The update has no
// sum over columns, so the state and the key stay in memory order: register n holds columns 8n..8n+7, moved by
// two 256-byte blocks each. Written by hand from the log1p variant; stateless 64-bit addressing.
// r1 x4, dt, a, state4 (inline); r2 alpha, deltas, step, heads (r2.6), key_heads (r2.7); r4.0 tokens, r4.1 t;
// r5 rate, r6 bias, r9.0 the carry of an address (acc0 is only good for a mov), r7.0-2 the key, alpha and delta strides; r32-47 the state, r80-81 its addresses.
// r48-63 the key, r18 alpha, r19 delta, r10-13 their addresses (key columns 0 and 64, alpha, delta).
// r64-79, r20-21, r14-17 and r84-99, r104-105, r100-103 the same for the next two tokens, already loading.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // oword aligned block read x2: the arguments
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// rowid = head * 128 + group * 16 + subgroup; the state row is at rowid * 512 bytes, its delta at rowid * 4.
(W)     shl (1|M0) r8.0<1>:ud r0.6<0;1,0>:ud 2:w
(W)     shl (1|M0) r8.1<1>:ud r0.6<0;1,0>:ud 7:w
(W)     shl (1|M0) r8.2<1>:ud r0.1<0;1,0>:ud 4:w
(W)     mov (1|M0) r8.3<1>:ud r0.8<0;1,0>:ub
(W)     add (1|M0) r8.1<1>:ud r8.1<0;1,0>:ud r8.2<0;1,0>:ud {I@2}
(W)     add (1|M0) r8.1<1>:ud r8.1<0;1,0>:ud r8.3<0;1,0>:ud {I@1}
(W)     shl (1|M0) r8.4<1>:ud r8.1<0;1,0>:ud 9:w {I@1}
(W)     shl (1|M0) r8.5<1>:ud r8.1<0;1,0>:ud 2:w {I@2}
(W)     mov (1|M0) r8.6<1>:ud 256:w
(W)     mov (1|M0) r8.7<1>:ud 4:w
(W)     addc (1|M0) r80.0<1>:ud r1.6<0;1,0>:ud r8.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r80.1<1>:ud r9.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     addc (1|M0) r81.0<1>:ud r80.0<0;1,0>:ud r8.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r81.1<1>:ud r9.0<0;1,0>:ud r80.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r82.0<1>:ud r1.4<0;1,0>:ud r8.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r82.1<1>:ud r9.0<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     addc (1|M0) r83.0<1>:ud r1.2<0;1,0>:ud r8.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r83.1<1>:ud r9.0<0;1,0>:ud r1.3<0;1,0>:ud {I@1}
        sync.nop null {$0.dst}
(W)     addc (1|M0) r3.0<1>:ud r2.4<0;1,0>:ud r8.7<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r3.1<1>:ud r9.0<0;1,0>:ud r2.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r4 r3 null:0 0x0 0x02108580 {A@1,$1} // load.ugm.d32x1t.a64: tokens = step[1]
(W)     send.ugm (1|M0) r32 r80 null:0 0x0 0x0280F580 {$10} // load.ugm.d32x64t.a64: state columns 0-63
(W)     send.ugm (1|M0) r40 r81 null:0 0x0 0x0280F580 {$11} // columns 64-127
(W)     send.ugm (1|M0) r5 r82 null:0 0x0 0x02108580 {$12} // rate = a[head]
(W)     send.ugm (1|M0) r6 r83 null:0 0x0 0x02108580 {$13} // bias = dt[head]
// key = head % key_heads: the quotient by a float reciprocal is at most one off, which the two compares repair.
(W)     mov (1|M0) r22.0<1>:f r0.6<0;1,0>:ud
(W)     mov (1|M0) r23.0<1>:f r2.7<0;1,0>:ud
(W)     math.inv (1|M0) r24.0<1>:f r23.0<0;1,0>:f {@1,$14}
(W)     mul (1|M0) r25.0<1>:f r22.0<0;1,0>:f r24.0<0;1,0>:f {$14.dst}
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
// No tokens: nothing to apply; the thread ends without a store.
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.0<0;1,0>:ud 0:w {$1.dst}
(W&f0.0) jmpi Lempty
(W)     send.ugm (1|M0) r48 r10 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64: key columns 0-63
(W)     send.ugm (1|M0) r56 r11 null:0 0x0 0x0280F580 {$3} // columns 64-127
(W)     send.ugm (1|M0) r18 r12 null:0 0x0 0x02108580 {$4} // load.ugm.d32x1t.a64: alpha[t][head]
(W)     send.ugm (1|M0) r19 r13 null:0 0x0 0x02108580 {$5} // deltas[t][head][row]
(W)     mov (1|M0) r4.1<1>:ud 0:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.0<0;1,0>:ud 1:w
(W)     cmp (1|M0) (le)f1.0 null<1>:ud r4.0<0;1,0>:ud 2:w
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
(W)     send.ugm (1|M0) r64 r14 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64: key columns 0-63
(W)     send.ugm (1|M0) r72 r15 null:0 0x0 0x0280F580 {$7} // columns 64-127
(W)     send.ugm (1|M0) r20 r16 null:0 0x0 0x02108580 {$8} // load.ugm.d32x1t.a64: alpha[t][head]
(W)     send.ugm (1|M0) r21 r17 null:0 0x0 0x02108580 {$9} // deltas[t][head][row]
(W&f1.0) jmpi Lone
(W)     addc (1|M0) r100.0<1>:ud r14.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r100.1<1>:ud r9.0<0;1,0>:ud r14.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r101.0<1>:ud r15.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r101.1<1>:ud r9.0<0;1,0>:ud r15.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r102.0<1>:ud r16.0<0;1,0>:ud r7.1<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r102.1<1>:ud r9.0<0;1,0>:ud r16.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r103.0<1>:ud r17.0<0;1,0>:ud r7.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r103.1<1>:ud r9.0<0;1,0>:ud r17.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r84 r100 null:0 0x0 0x0280F580 {A@1,$14} // load.ugm.d32x64t.a64: key columns 0-63
(W)     send.ugm (1|M0) r92 r101 null:0 0x0 0x0280F580 {$15} // columns 64-127
(W)     send.ugm (1|M0) r104 r102 null:0 0x0 0x02108580 {$0} // load.ugm.d32x1t.a64: alpha[t][head]
(W)     send.ugm (1|M0) r105 r103 null:0 0x0 0x02108580 {$1} // deltas[t][head][row]
Lone:
// Each pointer set moves three tokens at a time.
(W)     mul (4|M0) r7.0<1>:d r7.0<1;1,0>:d 3:w {I@1}
        sync.allwr ($10,$11,$12,$13)
Lfirst:
// softplus: biased above 20, else log1p(e) = log(w) * e / (w - 1), w = 1 + e: the digits lost in w cancel. e where w is 1.
(W)     add (1|M0) r22.0<1>:f r18.0<0;1,0>:f r6.0<0;1,0>:f {$4.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r22.0<0;1,0>:f 20.0:f {F@1}
(W)     mul (1|M0) r23.0<1>:f r22.0<0;1,0>:f 1.442695e+00:f
(W)     math.exp (1|M0) r24.0<1>:f r23.0<0;1,0>:f {@1,$10}
(W)     add (1|M0) r25.0<1>:f r24.0<0;1,0>:f 1.0:f {$10.dst}
(W)     math.log (1|M0) r26.0<1>:f r25.0<0;1,0>:f {@1,$11}
(W)     add (1|M0) r27.0<1>:f r25.0<0;1,0>:f -1.0:f
(W)     cmp (1|M0) (eq)f1.0 null<1>:f r27.0<0;1,0>:f 0.0:f {F@1}
(W)     math.inv (1|M0) r28.0<1>:f r27.0<0;1,0>:f {@2,$12}
(W)     mul (1|M0) r29.0<1>:f r26.0<0;1,0>:f r24.0<0;1,0>:f {$11.dst}
        sync.nop null {$12.dst}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r28.0<0;1,0>:f {F@1}
(W&f1.0) mov (1|M0) r29.0<1>:f r24.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 6.931472e-01:f {F@1}
(W&f0.0) mov (1|M0) r29.0<1>:f r22.0<0;1,0>:f {F@1}
// decay = exp2(softplus * log2 e * rate); s = fma(k, delta, s * decay), four registers a pass:
// a thread with 128 registers has only acc0..3.
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r5.0<0;1,0>:f {F@1}
(W)     math.exp (1|M0) r30.0<1>:f r29.0<0;1,0>:f {@1,$13}
        sync.allwr ($13,$2,$3,$5)
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r19.0<0>:f
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r49.0<1;0>:f r19.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r50.0<1;0>:f r19.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r51.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r36.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r37.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r38.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r36.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r19.0<0>:f
        mad (8|M0) r37.0<1>:f acc1.0<1;0>:f r53.0<1;0>:f r19.0<0>:f
        mad (8|M0) r38.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r19.0<0>:f
        mad (8|M0) r39.0<1>:f acc3.0<1;0>:f r55.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r56.0<1;0>:f r19.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r57.0<1;0>:f r19.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r19.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r59.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r45.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r46.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r44.0<1>:f acc0.0<1;0>:f r60.0<1;0>:f r19.0<0>:f
        mad (8|M0) r45.0<1>:f acc1.0<1;0>:f r61.0<1;0>:f r19.0<0>:f
        mad (8|M0) r46.0<1>:f acc2.0<1;0>:f r62.0<1;0>:f r19.0<0>:f
        mad (8|M0) r47.0<1>:f acc3.0<1;0>:f r63.0<1;0>:f r19.0<0>:f
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 1:w
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r4.1<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r4.2<1>:ud r4.1<0;1,0>:ud 2:w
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
(W)     send.ugm (1|M0) r48 r10 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64: key columns 0-63
(W)     send.ugm (1|M0) r56 r11 null:0 0x0 0x0280F580 {$3} // columns 64-127
(W)     send.ugm (1|M0) r18 r12 null:0 0x0 0x02108580 {$4} // load.ugm.d32x1t.a64: alpha[t][head]
(W)     send.ugm (1|M0) r19 r13 null:0 0x0 0x02108580 {$5} // deltas[t][head][row]
Lsecond:
// softplus: biased above 20, else log1p(e) = log(w) * e / (w - 1), w = 1 + e: the digits lost in w cancel. e where w is 1.
(W)     add (1|M0) r22.0<1>:f r20.0<0;1,0>:f r6.0<0;1,0>:f {$8.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r22.0<0;1,0>:f 20.0:f {F@1}
(W)     mul (1|M0) r23.0<1>:f r22.0<0;1,0>:f 1.442695e+00:f
(W)     math.exp (1|M0) r24.0<1>:f r23.0<0;1,0>:f {@1,$10}
(W)     add (1|M0) r25.0<1>:f r24.0<0;1,0>:f 1.0:f {$10.dst}
(W)     math.log (1|M0) r26.0<1>:f r25.0<0;1,0>:f {@1,$11}
(W)     add (1|M0) r27.0<1>:f r25.0<0;1,0>:f -1.0:f
(W)     cmp (1|M0) (eq)f1.0 null<1>:f r27.0<0;1,0>:f 0.0:f {F@1}
(W)     math.inv (1|M0) r28.0<1>:f r27.0<0;1,0>:f {@2,$12}
(W)     mul (1|M0) r29.0<1>:f r26.0<0;1,0>:f r24.0<0;1,0>:f {$11.dst}
        sync.nop null {$12.dst}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r28.0<0;1,0>:f {F@1}
(W&f1.0) mov (1|M0) r29.0<1>:f r24.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 6.931472e-01:f {F@1}
(W&f0.0) mov (1|M0) r29.0<1>:f r22.0<0;1,0>:f {F@1}
// decay = exp2(softplus * log2 e * rate); s = fma(k, delta, s * decay), four registers a pass:
// a thread with 128 registers has only acc0..3.
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r5.0<0;1,0>:f {F@1}
(W)     math.exp (1|M0) r30.0<1>:f r29.0<0;1,0>:f {@1,$13}
        sync.allwr ($13,$6,$7,$9)
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r64.0<1;0>:f r21.0<0>:f
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r65.0<1;0>:f r21.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r66.0<1;0>:f r21.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r67.0<1;0>:f r21.0<0>:f
        mul (8|M0) acc0.0<1>:f r36.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r37.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r38.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r36.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r21.0<0>:f
        mad (8|M0) r37.0<1>:f acc1.0<1;0>:f r69.0<1;0>:f r21.0<0>:f
        mad (8|M0) r38.0<1>:f acc2.0<1;0>:f r70.0<1;0>:f r21.0<0>:f
        mad (8|M0) r39.0<1>:f acc3.0<1;0>:f r71.0<1;0>:f r21.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r21.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r73.0<1;0>:f r21.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r74.0<1;0>:f r21.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r75.0<1;0>:f r21.0<0>:f
        mul (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r45.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r46.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r44.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r21.0<0>:f
        mad (8|M0) r45.0<1>:f acc1.0<1;0>:f r77.0<1;0>:f r21.0<0>:f
        mad (8|M0) r46.0<1>:f acc2.0<1;0>:f r78.0<1;0>:f r21.0<0>:f
        mad (8|M0) r47.0<1>:f acc3.0<1;0>:f r79.0<1;0>:f r21.0<0>:f
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 1:w
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r4.1<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r4.2<1>:ud r4.1<0;1,0>:ud 2:w
(W&f0.0) jmpi Lstore
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r4.2<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W&f1.0) jmpi Lthird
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
(W)     send.ugm (1|M0) r64 r14 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64: key columns 0-63
(W)     send.ugm (1|M0) r72 r15 null:0 0x0 0x0280F580 {$7} // columns 64-127
(W)     send.ugm (1|M0) r20 r16 null:0 0x0 0x02108580 {$8} // load.ugm.d32x1t.a64: alpha[t][head]
(W)     send.ugm (1|M0) r21 r17 null:0 0x0 0x02108580 {$9} // deltas[t][head][row]
Lthird:
// softplus: biased above 20, else log1p(e) = log(w) * e / (w - 1), w = 1 + e: the digits lost in w cancel. e where w is 1.
(W)     add (1|M0) r22.0<1>:f r104.0<0;1,0>:f r6.0<0;1,0>:f {$0.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r22.0<0;1,0>:f 20.0:f {F@1}
(W)     mul (1|M0) r23.0<1>:f r22.0<0;1,0>:f 1.442695e+00:f
(W)     math.exp (1|M0) r24.0<1>:f r23.0<0;1,0>:f {@1,$10}
(W)     add (1|M0) r25.0<1>:f r24.0<0;1,0>:f 1.0:f {$10.dst}
(W)     math.log (1|M0) r26.0<1>:f r25.0<0;1,0>:f {@1,$11}
(W)     add (1|M0) r27.0<1>:f r25.0<0;1,0>:f -1.0:f
(W)     cmp (1|M0) (eq)f1.0 null<1>:f r27.0<0;1,0>:f 0.0:f {F@1}
(W)     math.inv (1|M0) r28.0<1>:f r27.0<0;1,0>:f {@2,$12}
(W)     mul (1|M0) r29.0<1>:f r26.0<0;1,0>:f r24.0<0;1,0>:f {$11.dst}
        sync.nop null {$12.dst}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r28.0<0;1,0>:f {F@1}
(W&f1.0) mov (1|M0) r29.0<1>:f r24.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 6.931472e-01:f {F@1}
(W&f0.0) mov (1|M0) r29.0<1>:f r22.0<0;1,0>:f {F@1}
// decay = exp2(softplus * log2 e * rate); s = fma(k, delta, s * decay), four registers a pass:
// a thread with 128 registers has only acc0..3.
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r5.0<0;1,0>:f {F@1}
(W)     math.exp (1|M0) r30.0<1>:f r29.0<0;1,0>:f {@1,$13}
        sync.allwr ($13,$14,$15,$1)
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r105.0<0>:f
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r105.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r105.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r105.0<0>:f
        mul (8|M0) acc0.0<1>:f r36.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r37.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r38.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r36.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r105.0<0>:f
        mad (8|M0) r37.0<1>:f acc1.0<1;0>:f r89.0<1;0>:f r105.0<0>:f
        mad (8|M0) r38.0<1>:f acc2.0<1;0>:f r90.0<1;0>:f r105.0<0>:f
        mad (8|M0) r39.0<1>:f acc3.0<1;0>:f r91.0<1;0>:f r105.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r105.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r93.0<1;0>:f r105.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r94.0<1;0>:f r105.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r95.0<1;0>:f r105.0<0>:f
        mul (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r45.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r46.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r44.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r105.0<0>:f
        mad (8|M0) r45.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r105.0<0>:f
        mad (8|M0) r46.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r105.0<0>:f
        mad (8|M0) r47.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r105.0<0>:f
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 1:w
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r4.1<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r4.2<1>:ud r4.1<0;1,0>:ud 2:w
(W&f0.0) jmpi Lstore
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r4.2<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W&f1.0) jmpi Lfirst
(W)     addc (1|M0) r100.0<1>:ud r100.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r100.1<1>:ud r9.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r101.0<1>:ud r101.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r101.1<1>:ud r9.0<0;1,0>:ud r101.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r102.0<1>:ud r102.0<0;1,0>:ud r7.1<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r102.1<1>:ud r9.0<0;1,0>:ud r102.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r103.0<1>:ud r103.0<0;1,0>:ud r7.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r103.1<1>:ud r9.0<0;1,0>:ud r103.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r84 r100 null:0 0x0 0x0280F580 {A@1,$14} // load.ugm.d32x64t.a64: key columns 0-63
(W)     send.ugm (1|M0) r92 r101 null:0 0x0 0x0280F580 {$15} // columns 64-127
(W)     send.ugm (1|M0) r104 r102 null:0 0x0 0x02108580 {$0} // load.ugm.d32x1t.a64: alpha[t][head]
(W)     send.ugm (1|M0) r105 r103 null:0 0x0 0x02108580 {$1} // deltas[t][head][row]
(W)     jmpi Lfirst
Lstore:
(W)     send.ugm (1|M0) null r80 r32:8 0x0 0x0200F584 {A@1,$0} // store.ugm.d32x64t.a64: state columns 0-63
(W)     send.ugm (1|M0) null r81 r40:8 0x0 0x0200F584 {A@1,$1} // columns 64-127
(W)     jmpi Ldone
// The loads must land before the thread ends.
Lempty:
        sync.allwr ($10,$11,$12,$13)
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
