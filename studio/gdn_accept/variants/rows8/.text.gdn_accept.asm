// gdn_accept(x4, dt, a, state4, alpha, deltas, step, heads, key_heads): applies the first step.tokens updates of a
// deferred gdn run (flags 2) to the delta-net memory, bit-identical to running gdn on the accepted tokens. Per token t:
// decay = exp(softplus(alpha[t][head] + dt[head]) * a[head]) and s = fma(k_t, delta_t[row], s * decay).
// One SIMD8 thread owns 8 adjacent rows of 128 columns, which share the key and the decay; 128 rows per group of 128,
// grid (1, value heads). The update has no sum over columns, so the state and the key stay in memory order:
// register n of a row holds columns 8n..8n+7, moved by two 256-byte blocks a row. Stateless 64-bit addressing.
// r1 x4, dt, a, state4 (inline); r2 alpha, deltas, step, heads (r2.6), key_heads (r2.7); r3.0-1 the first state
// address; r4.0 tokens, r4.1 t; r5 rate, r6 bias, r7.0-2 the key, alpha and delta strides; r9.0 the carry of an address
// (acc0 is only good for a mov); r32-159 the state; r208-223 its addresses.
// Token t: r160-175 the key, r18 alpha, r19 the 8 deltas, r10-13 their addresses.
// Token t + 1: r176-191 the key, r20 alpha, r21 the 8 deltas, r14-17 their addresses.
// Token t + 2: r192-207 the key, r228 alpha, r229 the 8 deltas, r224-227 their addresses.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // oword aligned block read x2: the arguments
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// rowid = head * 128 + (group * 16 + subgroup) * 8; the state row is at rowid * 512 bytes, its delta at rowid * 4.
(W)     shl (1|M0) r8.0<1>:ud r0.6<0;1,0>:ud 2:w
(W)     shl (1|M0) r8.1<1>:ud r0.6<0;1,0>:ud 7:w
(W)     shl (1|M0) r8.2<1>:ud r0.1<0;1,0>:ud 4:w
(W)     mov (1|M0) r8.3<1>:ud r0.8<0;1,0>:ub
(W)     add (1|M0) r8.2<1>:ud r8.2<0;1,0>:ud r8.3<0;1,0>:ud {I@1}
(W)     shl (1|M0) r8.2<1>:ud r8.2<0;1,0>:ud 3:w {I@1}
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
(W)     add (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud 2048:w {I@1}
(W)     addc (8|M0) r22.0<1>:ud r26.0<1;1,0>:ud r3.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r23.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r23.0<1>:ud r23.0<1;1,0>:ud r3.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r208.0<1>:ud r22.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r208.1<1>:ud r23.0<0;1,0>:ud
(W)     mov (1|M0) r209.0<1>:ud r22.1<0;1,0>:ud
(W)     mov (1|M0) r209.1<1>:ud r23.1<0;1,0>:ud
(W)     mov (1|M0) r210.0<1>:ud r22.2<0;1,0>:ud
(W)     mov (1|M0) r210.1<1>:ud r23.2<0;1,0>:ud
(W)     mov (1|M0) r211.0<1>:ud r22.3<0;1,0>:ud
(W)     mov (1|M0) r211.1<1>:ud r23.3<0;1,0>:ud
(W)     mov (1|M0) r212.0<1>:ud r22.4<0;1,0>:ud
(W)     mov (1|M0) r212.1<1>:ud r23.4<0;1,0>:ud
(W)     mov (1|M0) r213.0<1>:ud r22.5<0;1,0>:ud
(W)     mov (1|M0) r213.1<1>:ud r23.5<0;1,0>:ud
(W)     mov (1|M0) r214.0<1>:ud r22.6<0;1,0>:ud
(W)     mov (1|M0) r214.1<1>:ud r23.6<0;1,0>:ud
(W)     mov (1|M0) r215.0<1>:ud r22.7<0;1,0>:ud
(W)     mov (1|M0) r215.1<1>:ud r23.7<0;1,0>:ud
(W)     addc (8|M0) r22.0<1>:ud r27.0<1;1,0>:ud r3.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r23.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r23.0<1>:ud r23.0<1;1,0>:ud r3.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r216.0<1>:ud r22.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r216.1<1>:ud r23.0<0;1,0>:ud
(W)     mov (1|M0) r217.0<1>:ud r22.1<0;1,0>:ud
(W)     mov (1|M0) r217.1<1>:ud r23.1<0;1,0>:ud
(W)     mov (1|M0) r218.0<1>:ud r22.2<0;1,0>:ud
(W)     mov (1|M0) r218.1<1>:ud r23.2<0;1,0>:ud
(W)     mov (1|M0) r219.0<1>:ud r22.3<0;1,0>:ud
(W)     mov (1|M0) r219.1<1>:ud r23.3<0;1,0>:ud
(W)     mov (1|M0) r220.0<1>:ud r22.4<0;1,0>:ud
(W)     mov (1|M0) r220.1<1>:ud r23.4<0;1,0>:ud
(W)     mov (1|M0) r221.0<1>:ud r22.5<0;1,0>:ud
(W)     mov (1|M0) r221.1<1>:ud r23.5<0;1,0>:ud
(W)     mov (1|M0) r222.0<1>:ud r22.6<0;1,0>:ud
(W)     mov (1|M0) r222.1<1>:ud r23.6<0;1,0>:ud
(W)     mov (1|M0) r223.0<1>:ud r22.7<0;1,0>:ud
(W)     mov (1|M0) r223.1<1>:ud r23.7<0;1,0>:ud
(W)     send.ugm (1|M0) r32 r208 null:0 0x0 0x0280F580 {A@1,$8} // load.ugm.d32x64t.a64: the state
(W)     send.ugm (1|M0) r40 r209 null:0 0x0 0x0280F580 {$9} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r48 r210 null:0 0x0 0x0280F580 {$10} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r56 r211 null:0 0x0 0x0280F580 {$11} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r64 r212 null:0 0x0 0x0280F580 {$12} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r72 r213 null:0 0x0 0x0280F580 {$13} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r80 r214 null:0 0x0 0x0280F580 {$14} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r88 r215 null:0 0x0 0x0280F580 {$15} // load.ugm.d32x64t.a64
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
(W)     send.ugm (1|M0) r160 r10 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r168 r11 null:0 0x0 0x0280F580 {$3} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r18 r12 null:0 0x0 0x02108580 {$4} // load.ugm.d32x1t.a64
(W)     send.ugm (1|M0) r19 r13 null:0 0x0 0x0210C580 {$5} // load.ugm.d32x8t.a64
        sync.allwr ($8,$9,$10,$11,$12,$13,$14,$15)
(W)     send.ugm (1|M0) r96 r216 null:0 0x0 0x0280F580 {$8} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r104 r217 null:0 0x0 0x0280F580 {$9} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r112 r218 null:0 0x0 0x0280F580 {$10} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r120 r219 null:0 0x0 0x0280F580 {$11} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r128 r220 null:0 0x0 0x0280F580 {$12} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r136 r221 null:0 0x0 0x0280F580 {$13} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r144 r222 null:0 0x0 0x0280F580 {$14} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r152 r223 null:0 0x0 0x0280F580 {$15} // load.ugm.d32x64t.a64
// No tokens: nothing to apply; the thread ends without a store.
        sync.allwr ($1,$6,$7)
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.0<0;1,0>:ud 0:w
(W&f0.0) jmpi Lempty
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
(W)     send.ugm (1|M0) r176 r14 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r184 r15 null:0 0x0 0x0280F580 {$7} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r20 r16 null:0 0x0 0x02108580 {$0} // load.ugm.d32x1t.a64
(W)     send.ugm (1|M0) r21 r17 null:0 0x0 0x0210C580 {$1} // load.ugm.d32x8t.a64
(W&f1.0) jmpi Lone
(W)     addc (1|M0) r224.0<1>:ud r14.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r224.1<1>:ud r9.0<0;1,0>:ud r14.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r225.0<1>:ud r15.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r225.1<1>:ud r9.0<0;1,0>:ud r15.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r226.0<1>:ud r16.0<0;1,0>:ud r7.1<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r226.1<1>:ud r9.0<0;1,0>:ud r16.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r227.0<1>:ud r17.0<0;1,0>:ud r7.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r227.1<1>:ud r9.0<0;1,0>:ud r17.1<0;1,0>:ud {I@1}
        sync.allwr ($12,$13,$14,$15)
(W)     send.ugm (1|M0) r192 r224 null:0 0x0 0x0280F580 {A@1,$12} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r200 r225 null:0 0x0 0x0280F580 {$13} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r228 r226 null:0 0x0 0x02108580 {$14} // load.ugm.d32x1t.a64
(W)     send.ugm (1|M0) r229 r227 null:0 0x0 0x0210C580 {$15} // load.ugm.d32x8t.a64
Lone:
// Each pointer set moves 3 tokens at a time.
(W)     mul (4|M0) r7.0<1>:d r7.0<1;1,0>:d 3:w {I@1}
        sync.allwr ($8,$9,$10,$11)
(W&~f1.0) jmpi Lfirst
        sync.allwr ($12,$13,$14,$15)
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
// decay = exp2(softplus * log2 e * rate); s = fma(k, delta, s * decay), 8 registers a pass:
// all the accumulators of a thread with 256 registers.
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r5.0<0;1,0>:f {F@1}
(W)     math.exp (1|M0) r30.0<1>:f r29.0<0;1,0>:f {@1,$8}
        sync.allwr ($8,$2,$3,$5)
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r36.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r37.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r38.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r39.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r19.0<0>:f
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r19.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r19.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r163.0<1;0>:f r19.0<0>:f
        mad (8|M0) r36.0<1>:f acc4.0<1;0>:f r164.0<1;0>:f r19.0<0>:f
        mad (8|M0) r37.0<1>:f acc5.0<1;0>:f r165.0<1;0>:f r19.0<0>:f
        mad (8|M0) r38.0<1>:f acc6.0<1;0>:f r166.0<1;0>:f r19.0<0>:f
        mad (8|M0) r39.0<1>:f acc7.0<1;0>:f r167.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r44.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r45.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r46.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r19.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r19.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r19.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r171.0<1;0>:f r19.0<0>:f
        mad (8|M0) r44.0<1>:f acc4.0<1;0>:f r172.0<1;0>:f r19.0<0>:f
        mad (8|M0) r45.0<1>:f acc5.0<1;0>:f r173.0<1;0>:f r19.0<0>:f
        mad (8|M0) r46.0<1>:f acc6.0<1;0>:f r174.0<1;0>:f r19.0<0>:f
        mad (8|M0) r47.0<1>:f acc7.0<1;0>:f r175.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r52.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r53.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r19.1<0>:f
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r19.1<0>:f
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r19.1<0>:f
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r163.0<1;0>:f r19.1<0>:f
        mad (8|M0) r52.0<1>:f acc4.0<1;0>:f r164.0<1;0>:f r19.1<0>:f
        mad (8|M0) r53.0<1>:f acc5.0<1;0>:f r165.0<1;0>:f r19.1<0>:f
        mad (8|M0) r54.0<1>:f acc6.0<1;0>:f r166.0<1;0>:f r19.1<0>:f
        mad (8|M0) r55.0<1>:f acc7.0<1;0>:f r167.0<1;0>:f r19.1<0>:f
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r60.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r61.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r62.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r63.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r19.1<0>:f
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r19.1<0>:f
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r19.1<0>:f
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r171.0<1;0>:f r19.1<0>:f
        mad (8|M0) r60.0<1>:f acc4.0<1;0>:f r172.0<1;0>:f r19.1<0>:f
        mad (8|M0) r61.0<1>:f acc5.0<1;0>:f r173.0<1;0>:f r19.1<0>:f
        mad (8|M0) r62.0<1>:f acc6.0<1;0>:f r174.0<1;0>:f r19.1<0>:f
        mad (8|M0) r63.0<1>:f acc7.0<1;0>:f r175.0<1;0>:f r19.1<0>:f
        mul (8|M0) acc0.0<1>:f r64.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r65.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r66.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r67.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r68.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r69.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r70.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r71.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r64.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r19.2<0>:f
        mad (8|M0) r65.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r19.2<0>:f
        mad (8|M0) r66.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r19.2<0>:f
        mad (8|M0) r67.0<1>:f acc3.0<1;0>:f r163.0<1;0>:f r19.2<0>:f
        mad (8|M0) r68.0<1>:f acc4.0<1;0>:f r164.0<1;0>:f r19.2<0>:f
        mad (8|M0) r69.0<1>:f acc5.0<1;0>:f r165.0<1;0>:f r19.2<0>:f
        mad (8|M0) r70.0<1>:f acc6.0<1;0>:f r166.0<1;0>:f r19.2<0>:f
        mad (8|M0) r71.0<1>:f acc7.0<1;0>:f r167.0<1;0>:f r19.2<0>:f
        mul (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r73.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r74.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r75.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r76.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r77.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r78.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r79.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r72.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r19.2<0>:f
        mad (8|M0) r73.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r19.2<0>:f
        mad (8|M0) r74.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r19.2<0>:f
        mad (8|M0) r75.0<1>:f acc3.0<1;0>:f r171.0<1;0>:f r19.2<0>:f
        mad (8|M0) r76.0<1>:f acc4.0<1;0>:f r172.0<1;0>:f r19.2<0>:f
        mad (8|M0) r77.0<1>:f acc5.0<1;0>:f r173.0<1;0>:f r19.2<0>:f
        mad (8|M0) r78.0<1>:f acc6.0<1;0>:f r174.0<1;0>:f r19.2<0>:f
        mad (8|M0) r79.0<1>:f acc7.0<1;0>:f r175.0<1;0>:f r19.2<0>:f
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r81.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r82.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r83.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r84.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r85.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r86.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r87.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r80.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r19.3<0>:f
        mad (8|M0) r81.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r19.3<0>:f
        mad (8|M0) r82.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r19.3<0>:f
        mad (8|M0) r83.0<1>:f acc3.0<1;0>:f r163.0<1;0>:f r19.3<0>:f
        mad (8|M0) r84.0<1>:f acc4.0<1;0>:f r164.0<1;0>:f r19.3<0>:f
        mad (8|M0) r85.0<1>:f acc5.0<1;0>:f r165.0<1;0>:f r19.3<0>:f
        mad (8|M0) r86.0<1>:f acc6.0<1;0>:f r166.0<1;0>:f r19.3<0>:f
        mad (8|M0) r87.0<1>:f acc7.0<1;0>:f r167.0<1;0>:f r19.3<0>:f
        mul (8|M0) acc0.0<1>:f r88.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r89.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r90.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r91.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r92.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r93.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r94.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r95.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r88.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r19.3<0>:f
        mad (8|M0) r89.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r19.3<0>:f
        mad (8|M0) r90.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r19.3<0>:f
        mad (8|M0) r91.0<1>:f acc3.0<1;0>:f r171.0<1;0>:f r19.3<0>:f
        mad (8|M0) r92.0<1>:f acc4.0<1;0>:f r172.0<1;0>:f r19.3<0>:f
        mad (8|M0) r93.0<1>:f acc5.0<1;0>:f r173.0<1;0>:f r19.3<0>:f
        mad (8|M0) r94.0<1>:f acc6.0<1;0>:f r174.0<1;0>:f r19.3<0>:f
        mad (8|M0) r95.0<1>:f acc7.0<1;0>:f r175.0<1;0>:f r19.3<0>:f
        mul (8|M0) acc0.0<1>:f r96.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r97.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r98.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r99.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r100.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r101.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r102.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r103.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r96.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r19.4<0>:f
        mad (8|M0) r97.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r19.4<0>:f
        mad (8|M0) r98.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r19.4<0>:f
        mad (8|M0) r99.0<1>:f acc3.0<1;0>:f r163.0<1;0>:f r19.4<0>:f
        mad (8|M0) r100.0<1>:f acc4.0<1;0>:f r164.0<1;0>:f r19.4<0>:f
        mad (8|M0) r101.0<1>:f acc5.0<1;0>:f r165.0<1;0>:f r19.4<0>:f
        mad (8|M0) r102.0<1>:f acc6.0<1;0>:f r166.0<1;0>:f r19.4<0>:f
        mad (8|M0) r103.0<1>:f acc7.0<1;0>:f r167.0<1;0>:f r19.4<0>:f
        mul (8|M0) acc0.0<1>:f r104.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r105.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r106.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r107.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r108.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r109.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r110.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r111.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r104.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r19.4<0>:f
        mad (8|M0) r105.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r19.4<0>:f
        mad (8|M0) r106.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r19.4<0>:f
        mad (8|M0) r107.0<1>:f acc3.0<1;0>:f r171.0<1;0>:f r19.4<0>:f
        mad (8|M0) r108.0<1>:f acc4.0<1;0>:f r172.0<1;0>:f r19.4<0>:f
        mad (8|M0) r109.0<1>:f acc5.0<1;0>:f r173.0<1;0>:f r19.4<0>:f
        mad (8|M0) r110.0<1>:f acc6.0<1;0>:f r174.0<1;0>:f r19.4<0>:f
        mad (8|M0) r111.0<1>:f acc7.0<1;0>:f r175.0<1;0>:f r19.4<0>:f
        mul (8|M0) acc0.0<1>:f r112.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r113.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r114.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r115.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r116.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r117.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r118.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r119.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r112.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r19.5<0>:f
        mad (8|M0) r113.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r19.5<0>:f
        mad (8|M0) r114.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r19.5<0>:f
        mad (8|M0) r115.0<1>:f acc3.0<1;0>:f r163.0<1;0>:f r19.5<0>:f
        mad (8|M0) r116.0<1>:f acc4.0<1;0>:f r164.0<1;0>:f r19.5<0>:f
        mad (8|M0) r117.0<1>:f acc5.0<1;0>:f r165.0<1;0>:f r19.5<0>:f
        mad (8|M0) r118.0<1>:f acc6.0<1;0>:f r166.0<1;0>:f r19.5<0>:f
        mad (8|M0) r119.0<1>:f acc7.0<1;0>:f r167.0<1;0>:f r19.5<0>:f
        mul (8|M0) acc0.0<1>:f r120.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r121.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r122.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r124.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r125.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r126.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r127.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r120.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r19.5<0>:f
        mad (8|M0) r121.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r19.5<0>:f
        mad (8|M0) r122.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r19.5<0>:f
        mad (8|M0) r123.0<1>:f acc3.0<1;0>:f r171.0<1;0>:f r19.5<0>:f
        mad (8|M0) r124.0<1>:f acc4.0<1;0>:f r172.0<1;0>:f r19.5<0>:f
        mad (8|M0) r125.0<1>:f acc5.0<1;0>:f r173.0<1;0>:f r19.5<0>:f
        mad (8|M0) r126.0<1>:f acc6.0<1;0>:f r174.0<1;0>:f r19.5<0>:f
        mad (8|M0) r127.0<1>:f acc7.0<1;0>:f r175.0<1;0>:f r19.5<0>:f
        mul (8|M0) acc0.0<1>:f r128.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r129.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r130.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r131.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r132.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r133.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r134.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r135.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r128.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r19.6<0>:f
        mad (8|M0) r129.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r19.6<0>:f
        mad (8|M0) r130.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r19.6<0>:f
        mad (8|M0) r131.0<1>:f acc3.0<1;0>:f r163.0<1;0>:f r19.6<0>:f
        mad (8|M0) r132.0<1>:f acc4.0<1;0>:f r164.0<1;0>:f r19.6<0>:f
        mad (8|M0) r133.0<1>:f acc5.0<1;0>:f r165.0<1;0>:f r19.6<0>:f
        mad (8|M0) r134.0<1>:f acc6.0<1;0>:f r166.0<1;0>:f r19.6<0>:f
        mad (8|M0) r135.0<1>:f acc7.0<1;0>:f r167.0<1;0>:f r19.6<0>:f
        mul (8|M0) acc0.0<1>:f r136.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r137.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r138.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r139.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r140.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r141.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r142.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r143.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r136.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r19.6<0>:f
        mad (8|M0) r137.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r19.6<0>:f
        mad (8|M0) r138.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r19.6<0>:f
        mad (8|M0) r139.0<1>:f acc3.0<1;0>:f r171.0<1;0>:f r19.6<0>:f
        mad (8|M0) r140.0<1>:f acc4.0<1;0>:f r172.0<1;0>:f r19.6<0>:f
        mad (8|M0) r141.0<1>:f acc5.0<1;0>:f r173.0<1;0>:f r19.6<0>:f
        mad (8|M0) r142.0<1>:f acc6.0<1;0>:f r174.0<1;0>:f r19.6<0>:f
        mad (8|M0) r143.0<1>:f acc7.0<1;0>:f r175.0<1;0>:f r19.6<0>:f
        mul (8|M0) acc0.0<1>:f r144.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r145.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r146.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r147.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r148.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r149.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r150.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r151.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r144.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r19.7<0>:f
        mad (8|M0) r145.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r19.7<0>:f
        mad (8|M0) r146.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r19.7<0>:f
        mad (8|M0) r147.0<1>:f acc3.0<1;0>:f r163.0<1;0>:f r19.7<0>:f
        mad (8|M0) r148.0<1>:f acc4.0<1;0>:f r164.0<1;0>:f r19.7<0>:f
        mad (8|M0) r149.0<1>:f acc5.0<1;0>:f r165.0<1;0>:f r19.7<0>:f
        mad (8|M0) r150.0<1>:f acc6.0<1;0>:f r166.0<1;0>:f r19.7<0>:f
        mad (8|M0) r151.0<1>:f acc7.0<1;0>:f r167.0<1;0>:f r19.7<0>:f
        mul (8|M0) acc0.0<1>:f r152.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r153.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r154.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r155.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r156.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r157.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r158.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r159.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r152.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r19.7<0>:f
        mad (8|M0) r153.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r19.7<0>:f
        mad (8|M0) r154.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r19.7<0>:f
        mad (8|M0) r155.0<1>:f acc3.0<1;0>:f r171.0<1;0>:f r19.7<0>:f
        mad (8|M0) r156.0<1>:f acc4.0<1;0>:f r172.0<1;0>:f r19.7<0>:f
        mad (8|M0) r157.0<1>:f acc5.0<1;0>:f r173.0<1;0>:f r19.7<0>:f
        mad (8|M0) r158.0<1>:f acc6.0<1;0>:f r174.0<1;0>:f r19.7<0>:f
        mad (8|M0) r159.0<1>:f acc7.0<1;0>:f r175.0<1;0>:f r19.7<0>:f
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
(W)     send.ugm (1|M0) r160 r10 null:0 0x0 0x0280F580 {A@1,$2} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r168 r11 null:0 0x0 0x0280F580 {$3} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r18 r12 null:0 0x0 0x02108580 {$4} // load.ugm.d32x1t.a64
(W)     send.ugm (1|M0) r19 r13 null:0 0x0 0x0210C580 {$5} // load.ugm.d32x8t.a64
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
// decay = exp2(softplus * log2 e * rate); s = fma(k, delta, s * decay), 8 registers a pass:
// all the accumulators of a thread with 256 registers.
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r5.0<0;1,0>:f {F@1}
(W)     math.exp (1|M0) r30.0<1>:f r29.0<0;1,0>:f {@1,$8}
        sync.allwr ($8,$6,$7,$1)
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r36.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r37.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r38.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r39.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r21.0<0>:f
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r21.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r21.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r179.0<1;0>:f r21.0<0>:f
        mad (8|M0) r36.0<1>:f acc4.0<1;0>:f r180.0<1;0>:f r21.0<0>:f
        mad (8|M0) r37.0<1>:f acc5.0<1;0>:f r181.0<1;0>:f r21.0<0>:f
        mad (8|M0) r38.0<1>:f acc6.0<1;0>:f r182.0<1;0>:f r21.0<0>:f
        mad (8|M0) r39.0<1>:f acc7.0<1;0>:f r183.0<1;0>:f r21.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r44.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r45.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r46.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r21.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r21.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r21.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r187.0<1;0>:f r21.0<0>:f
        mad (8|M0) r44.0<1>:f acc4.0<1;0>:f r188.0<1;0>:f r21.0<0>:f
        mad (8|M0) r45.0<1>:f acc5.0<1;0>:f r189.0<1;0>:f r21.0<0>:f
        mad (8|M0) r46.0<1>:f acc6.0<1;0>:f r190.0<1;0>:f r21.0<0>:f
        mad (8|M0) r47.0<1>:f acc7.0<1;0>:f r191.0<1;0>:f r21.0<0>:f
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r52.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r53.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r21.1<0>:f
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r21.1<0>:f
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r21.1<0>:f
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r179.0<1;0>:f r21.1<0>:f
        mad (8|M0) r52.0<1>:f acc4.0<1;0>:f r180.0<1;0>:f r21.1<0>:f
        mad (8|M0) r53.0<1>:f acc5.0<1;0>:f r181.0<1;0>:f r21.1<0>:f
        mad (8|M0) r54.0<1>:f acc6.0<1;0>:f r182.0<1;0>:f r21.1<0>:f
        mad (8|M0) r55.0<1>:f acc7.0<1;0>:f r183.0<1;0>:f r21.1<0>:f
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r60.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r61.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r62.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r63.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r21.1<0>:f
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r21.1<0>:f
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r21.1<0>:f
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r187.0<1;0>:f r21.1<0>:f
        mad (8|M0) r60.0<1>:f acc4.0<1;0>:f r188.0<1;0>:f r21.1<0>:f
        mad (8|M0) r61.0<1>:f acc5.0<1;0>:f r189.0<1;0>:f r21.1<0>:f
        mad (8|M0) r62.0<1>:f acc6.0<1;0>:f r190.0<1;0>:f r21.1<0>:f
        mad (8|M0) r63.0<1>:f acc7.0<1;0>:f r191.0<1;0>:f r21.1<0>:f
        mul (8|M0) acc0.0<1>:f r64.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r65.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r66.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r67.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r68.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r69.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r70.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r71.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r64.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r21.2<0>:f
        mad (8|M0) r65.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r21.2<0>:f
        mad (8|M0) r66.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r21.2<0>:f
        mad (8|M0) r67.0<1>:f acc3.0<1;0>:f r179.0<1;0>:f r21.2<0>:f
        mad (8|M0) r68.0<1>:f acc4.0<1;0>:f r180.0<1;0>:f r21.2<0>:f
        mad (8|M0) r69.0<1>:f acc5.0<1;0>:f r181.0<1;0>:f r21.2<0>:f
        mad (8|M0) r70.0<1>:f acc6.0<1;0>:f r182.0<1;0>:f r21.2<0>:f
        mad (8|M0) r71.0<1>:f acc7.0<1;0>:f r183.0<1;0>:f r21.2<0>:f
        mul (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r73.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r74.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r75.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r76.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r77.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r78.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r79.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r72.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r21.2<0>:f
        mad (8|M0) r73.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r21.2<0>:f
        mad (8|M0) r74.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r21.2<0>:f
        mad (8|M0) r75.0<1>:f acc3.0<1;0>:f r187.0<1;0>:f r21.2<0>:f
        mad (8|M0) r76.0<1>:f acc4.0<1;0>:f r188.0<1;0>:f r21.2<0>:f
        mad (8|M0) r77.0<1>:f acc5.0<1;0>:f r189.0<1;0>:f r21.2<0>:f
        mad (8|M0) r78.0<1>:f acc6.0<1;0>:f r190.0<1;0>:f r21.2<0>:f
        mad (8|M0) r79.0<1>:f acc7.0<1;0>:f r191.0<1;0>:f r21.2<0>:f
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r81.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r82.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r83.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r84.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r85.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r86.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r87.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r80.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r21.3<0>:f
        mad (8|M0) r81.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r21.3<0>:f
        mad (8|M0) r82.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r21.3<0>:f
        mad (8|M0) r83.0<1>:f acc3.0<1;0>:f r179.0<1;0>:f r21.3<0>:f
        mad (8|M0) r84.0<1>:f acc4.0<1;0>:f r180.0<1;0>:f r21.3<0>:f
        mad (8|M0) r85.0<1>:f acc5.0<1;0>:f r181.0<1;0>:f r21.3<0>:f
        mad (8|M0) r86.0<1>:f acc6.0<1;0>:f r182.0<1;0>:f r21.3<0>:f
        mad (8|M0) r87.0<1>:f acc7.0<1;0>:f r183.0<1;0>:f r21.3<0>:f
        mul (8|M0) acc0.0<1>:f r88.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r89.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r90.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r91.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r92.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r93.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r94.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r95.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r88.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r21.3<0>:f
        mad (8|M0) r89.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r21.3<0>:f
        mad (8|M0) r90.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r21.3<0>:f
        mad (8|M0) r91.0<1>:f acc3.0<1;0>:f r187.0<1;0>:f r21.3<0>:f
        mad (8|M0) r92.0<1>:f acc4.0<1;0>:f r188.0<1;0>:f r21.3<0>:f
        mad (8|M0) r93.0<1>:f acc5.0<1;0>:f r189.0<1;0>:f r21.3<0>:f
        mad (8|M0) r94.0<1>:f acc6.0<1;0>:f r190.0<1;0>:f r21.3<0>:f
        mad (8|M0) r95.0<1>:f acc7.0<1;0>:f r191.0<1;0>:f r21.3<0>:f
        mul (8|M0) acc0.0<1>:f r96.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r97.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r98.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r99.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r100.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r101.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r102.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r103.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r96.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r21.4<0>:f
        mad (8|M0) r97.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r21.4<0>:f
        mad (8|M0) r98.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r21.4<0>:f
        mad (8|M0) r99.0<1>:f acc3.0<1;0>:f r179.0<1;0>:f r21.4<0>:f
        mad (8|M0) r100.0<1>:f acc4.0<1;0>:f r180.0<1;0>:f r21.4<0>:f
        mad (8|M0) r101.0<1>:f acc5.0<1;0>:f r181.0<1;0>:f r21.4<0>:f
        mad (8|M0) r102.0<1>:f acc6.0<1;0>:f r182.0<1;0>:f r21.4<0>:f
        mad (8|M0) r103.0<1>:f acc7.0<1;0>:f r183.0<1;0>:f r21.4<0>:f
        mul (8|M0) acc0.0<1>:f r104.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r105.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r106.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r107.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r108.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r109.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r110.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r111.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r104.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r21.4<0>:f
        mad (8|M0) r105.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r21.4<0>:f
        mad (8|M0) r106.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r21.4<0>:f
        mad (8|M0) r107.0<1>:f acc3.0<1;0>:f r187.0<1;0>:f r21.4<0>:f
        mad (8|M0) r108.0<1>:f acc4.0<1;0>:f r188.0<1;0>:f r21.4<0>:f
        mad (8|M0) r109.0<1>:f acc5.0<1;0>:f r189.0<1;0>:f r21.4<0>:f
        mad (8|M0) r110.0<1>:f acc6.0<1;0>:f r190.0<1;0>:f r21.4<0>:f
        mad (8|M0) r111.0<1>:f acc7.0<1;0>:f r191.0<1;0>:f r21.4<0>:f
        mul (8|M0) acc0.0<1>:f r112.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r113.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r114.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r115.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r116.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r117.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r118.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r119.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r112.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r21.5<0>:f
        mad (8|M0) r113.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r21.5<0>:f
        mad (8|M0) r114.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r21.5<0>:f
        mad (8|M0) r115.0<1>:f acc3.0<1;0>:f r179.0<1;0>:f r21.5<0>:f
        mad (8|M0) r116.0<1>:f acc4.0<1;0>:f r180.0<1;0>:f r21.5<0>:f
        mad (8|M0) r117.0<1>:f acc5.0<1;0>:f r181.0<1;0>:f r21.5<0>:f
        mad (8|M0) r118.0<1>:f acc6.0<1;0>:f r182.0<1;0>:f r21.5<0>:f
        mad (8|M0) r119.0<1>:f acc7.0<1;0>:f r183.0<1;0>:f r21.5<0>:f
        mul (8|M0) acc0.0<1>:f r120.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r121.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r122.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r124.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r125.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r126.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r127.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r120.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r21.5<0>:f
        mad (8|M0) r121.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r21.5<0>:f
        mad (8|M0) r122.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r21.5<0>:f
        mad (8|M0) r123.0<1>:f acc3.0<1;0>:f r187.0<1;0>:f r21.5<0>:f
        mad (8|M0) r124.0<1>:f acc4.0<1;0>:f r188.0<1;0>:f r21.5<0>:f
        mad (8|M0) r125.0<1>:f acc5.0<1;0>:f r189.0<1;0>:f r21.5<0>:f
        mad (8|M0) r126.0<1>:f acc6.0<1;0>:f r190.0<1;0>:f r21.5<0>:f
        mad (8|M0) r127.0<1>:f acc7.0<1;0>:f r191.0<1;0>:f r21.5<0>:f
        mul (8|M0) acc0.0<1>:f r128.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r129.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r130.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r131.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r132.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r133.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r134.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r135.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r128.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r21.6<0>:f
        mad (8|M0) r129.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r21.6<0>:f
        mad (8|M0) r130.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r21.6<0>:f
        mad (8|M0) r131.0<1>:f acc3.0<1;0>:f r179.0<1;0>:f r21.6<0>:f
        mad (8|M0) r132.0<1>:f acc4.0<1;0>:f r180.0<1;0>:f r21.6<0>:f
        mad (8|M0) r133.0<1>:f acc5.0<1;0>:f r181.0<1;0>:f r21.6<0>:f
        mad (8|M0) r134.0<1>:f acc6.0<1;0>:f r182.0<1;0>:f r21.6<0>:f
        mad (8|M0) r135.0<1>:f acc7.0<1;0>:f r183.0<1;0>:f r21.6<0>:f
        mul (8|M0) acc0.0<1>:f r136.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r137.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r138.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r139.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r140.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r141.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r142.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r143.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r136.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r21.6<0>:f
        mad (8|M0) r137.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r21.6<0>:f
        mad (8|M0) r138.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r21.6<0>:f
        mad (8|M0) r139.0<1>:f acc3.0<1;0>:f r187.0<1;0>:f r21.6<0>:f
        mad (8|M0) r140.0<1>:f acc4.0<1;0>:f r188.0<1;0>:f r21.6<0>:f
        mad (8|M0) r141.0<1>:f acc5.0<1;0>:f r189.0<1;0>:f r21.6<0>:f
        mad (8|M0) r142.0<1>:f acc6.0<1;0>:f r190.0<1;0>:f r21.6<0>:f
        mad (8|M0) r143.0<1>:f acc7.0<1;0>:f r191.0<1;0>:f r21.6<0>:f
        mul (8|M0) acc0.0<1>:f r144.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r145.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r146.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r147.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r148.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r149.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r150.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r151.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r144.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r21.7<0>:f
        mad (8|M0) r145.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r21.7<0>:f
        mad (8|M0) r146.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r21.7<0>:f
        mad (8|M0) r147.0<1>:f acc3.0<1;0>:f r179.0<1;0>:f r21.7<0>:f
        mad (8|M0) r148.0<1>:f acc4.0<1;0>:f r180.0<1;0>:f r21.7<0>:f
        mad (8|M0) r149.0<1>:f acc5.0<1;0>:f r181.0<1;0>:f r21.7<0>:f
        mad (8|M0) r150.0<1>:f acc6.0<1;0>:f r182.0<1;0>:f r21.7<0>:f
        mad (8|M0) r151.0<1>:f acc7.0<1;0>:f r183.0<1;0>:f r21.7<0>:f
        mul (8|M0) acc0.0<1>:f r152.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r153.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r154.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r155.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r156.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r157.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r158.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r159.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r152.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r21.7<0>:f
        mad (8|M0) r153.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r21.7<0>:f
        mad (8|M0) r154.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r21.7<0>:f
        mad (8|M0) r155.0<1>:f acc3.0<1;0>:f r187.0<1;0>:f r21.7<0>:f
        mad (8|M0) r156.0<1>:f acc4.0<1;0>:f r188.0<1;0>:f r21.7<0>:f
        mad (8|M0) r157.0<1>:f acc5.0<1;0>:f r189.0<1;0>:f r21.7<0>:f
        mad (8|M0) r158.0<1>:f acc6.0<1;0>:f r190.0<1;0>:f r21.7<0>:f
        mad (8|M0) r159.0<1>:f acc7.0<1;0>:f r191.0<1;0>:f r21.7<0>:f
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
(W)     send.ugm (1|M0) r176 r14 null:0 0x0 0x0280F580 {A@1,$6} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r184 r15 null:0 0x0 0x0280F580 {$7} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r20 r16 null:0 0x0 0x02108580 {$0} // load.ugm.d32x1t.a64
(W)     send.ugm (1|M0) r21 r17 null:0 0x0 0x0210C580 {$1} // load.ugm.d32x8t.a64
Lthird:
// softplus: biased above 20, else log1p(e) = log(w) * e / (w - 1), w = 1 + e: the digits lost in w cancel. e where w is 1.
(W)     add (1|M0) r22.0<1>:f r228.0<0;1,0>:f r6.0<0;1,0>:f {$14.dst}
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
// decay = exp2(softplus * log2 e * rate); s = fma(k, delta, s * decay), 8 registers a pass:
// all the accumulators of a thread with 256 registers.
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r29.0<1>:f r29.0<0;1,0>:f r5.0<0;1,0>:f {F@1}
(W)     math.exp (1|M0) r30.0<1>:f r29.0<0;1,0>:f {@1,$8}
        sync.allwr ($8,$12,$13,$15)
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r36.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r37.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r38.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r39.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r229.0<0>:f
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r193.0<1;0>:f r229.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r229.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r195.0<1;0>:f r229.0<0>:f
        mad (8|M0) r36.0<1>:f acc4.0<1;0>:f r196.0<1;0>:f r229.0<0>:f
        mad (8|M0) r37.0<1>:f acc5.0<1;0>:f r197.0<1;0>:f r229.0<0>:f
        mad (8|M0) r38.0<1>:f acc6.0<1;0>:f r198.0<1;0>:f r229.0<0>:f
        mad (8|M0) r39.0<1>:f acc7.0<1;0>:f r199.0<1;0>:f r229.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r44.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r45.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r46.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r229.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r201.0<1;0>:f r229.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r229.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r203.0<1;0>:f r229.0<0>:f
        mad (8|M0) r44.0<1>:f acc4.0<1;0>:f r204.0<1;0>:f r229.0<0>:f
        mad (8|M0) r45.0<1>:f acc5.0<1;0>:f r205.0<1;0>:f r229.0<0>:f
        mad (8|M0) r46.0<1>:f acc6.0<1;0>:f r206.0<1;0>:f r229.0<0>:f
        mad (8|M0) r47.0<1>:f acc7.0<1;0>:f r207.0<1;0>:f r229.0<0>:f
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r52.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r53.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r229.1<0>:f
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r193.0<1;0>:f r229.1<0>:f
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r229.1<0>:f
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r195.0<1;0>:f r229.1<0>:f
        mad (8|M0) r52.0<1>:f acc4.0<1;0>:f r196.0<1;0>:f r229.1<0>:f
        mad (8|M0) r53.0<1>:f acc5.0<1;0>:f r197.0<1;0>:f r229.1<0>:f
        mad (8|M0) r54.0<1>:f acc6.0<1;0>:f r198.0<1;0>:f r229.1<0>:f
        mad (8|M0) r55.0<1>:f acc7.0<1;0>:f r199.0<1;0>:f r229.1<0>:f
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r60.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r61.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r62.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r63.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r229.1<0>:f
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r201.0<1;0>:f r229.1<0>:f
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r229.1<0>:f
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r203.0<1;0>:f r229.1<0>:f
        mad (8|M0) r60.0<1>:f acc4.0<1;0>:f r204.0<1;0>:f r229.1<0>:f
        mad (8|M0) r61.0<1>:f acc5.0<1;0>:f r205.0<1;0>:f r229.1<0>:f
        mad (8|M0) r62.0<1>:f acc6.0<1;0>:f r206.0<1;0>:f r229.1<0>:f
        mad (8|M0) r63.0<1>:f acc7.0<1;0>:f r207.0<1;0>:f r229.1<0>:f
        mul (8|M0) acc0.0<1>:f r64.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r65.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r66.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r67.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r68.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r69.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r70.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r71.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r64.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r229.2<0>:f
        mad (8|M0) r65.0<1>:f acc1.0<1;0>:f r193.0<1;0>:f r229.2<0>:f
        mad (8|M0) r66.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r229.2<0>:f
        mad (8|M0) r67.0<1>:f acc3.0<1;0>:f r195.0<1;0>:f r229.2<0>:f
        mad (8|M0) r68.0<1>:f acc4.0<1;0>:f r196.0<1;0>:f r229.2<0>:f
        mad (8|M0) r69.0<1>:f acc5.0<1;0>:f r197.0<1;0>:f r229.2<0>:f
        mad (8|M0) r70.0<1>:f acc6.0<1;0>:f r198.0<1;0>:f r229.2<0>:f
        mad (8|M0) r71.0<1>:f acc7.0<1;0>:f r199.0<1;0>:f r229.2<0>:f
        mul (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r73.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r74.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r75.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r76.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r77.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r78.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r79.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r72.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r229.2<0>:f
        mad (8|M0) r73.0<1>:f acc1.0<1;0>:f r201.0<1;0>:f r229.2<0>:f
        mad (8|M0) r74.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r229.2<0>:f
        mad (8|M0) r75.0<1>:f acc3.0<1;0>:f r203.0<1;0>:f r229.2<0>:f
        mad (8|M0) r76.0<1>:f acc4.0<1;0>:f r204.0<1;0>:f r229.2<0>:f
        mad (8|M0) r77.0<1>:f acc5.0<1;0>:f r205.0<1;0>:f r229.2<0>:f
        mad (8|M0) r78.0<1>:f acc6.0<1;0>:f r206.0<1;0>:f r229.2<0>:f
        mad (8|M0) r79.0<1>:f acc7.0<1;0>:f r207.0<1;0>:f r229.2<0>:f
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r81.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r82.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r83.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r84.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r85.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r86.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r87.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r80.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r229.3<0>:f
        mad (8|M0) r81.0<1>:f acc1.0<1;0>:f r193.0<1;0>:f r229.3<0>:f
        mad (8|M0) r82.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r229.3<0>:f
        mad (8|M0) r83.0<1>:f acc3.0<1;0>:f r195.0<1;0>:f r229.3<0>:f
        mad (8|M0) r84.0<1>:f acc4.0<1;0>:f r196.0<1;0>:f r229.3<0>:f
        mad (8|M0) r85.0<1>:f acc5.0<1;0>:f r197.0<1;0>:f r229.3<0>:f
        mad (8|M0) r86.0<1>:f acc6.0<1;0>:f r198.0<1;0>:f r229.3<0>:f
        mad (8|M0) r87.0<1>:f acc7.0<1;0>:f r199.0<1;0>:f r229.3<0>:f
        mul (8|M0) acc0.0<1>:f r88.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r89.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r90.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r91.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r92.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r93.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r94.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r95.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r88.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r229.3<0>:f
        mad (8|M0) r89.0<1>:f acc1.0<1;0>:f r201.0<1;0>:f r229.3<0>:f
        mad (8|M0) r90.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r229.3<0>:f
        mad (8|M0) r91.0<1>:f acc3.0<1;0>:f r203.0<1;0>:f r229.3<0>:f
        mad (8|M0) r92.0<1>:f acc4.0<1;0>:f r204.0<1;0>:f r229.3<0>:f
        mad (8|M0) r93.0<1>:f acc5.0<1;0>:f r205.0<1;0>:f r229.3<0>:f
        mad (8|M0) r94.0<1>:f acc6.0<1;0>:f r206.0<1;0>:f r229.3<0>:f
        mad (8|M0) r95.0<1>:f acc7.0<1;0>:f r207.0<1;0>:f r229.3<0>:f
        mul (8|M0) acc0.0<1>:f r96.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r97.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r98.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r99.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r100.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r101.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r102.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r103.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r96.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r229.4<0>:f
        mad (8|M0) r97.0<1>:f acc1.0<1;0>:f r193.0<1;0>:f r229.4<0>:f
        mad (8|M0) r98.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r229.4<0>:f
        mad (8|M0) r99.0<1>:f acc3.0<1;0>:f r195.0<1;0>:f r229.4<0>:f
        mad (8|M0) r100.0<1>:f acc4.0<1;0>:f r196.0<1;0>:f r229.4<0>:f
        mad (8|M0) r101.0<1>:f acc5.0<1;0>:f r197.0<1;0>:f r229.4<0>:f
        mad (8|M0) r102.0<1>:f acc6.0<1;0>:f r198.0<1;0>:f r229.4<0>:f
        mad (8|M0) r103.0<1>:f acc7.0<1;0>:f r199.0<1;0>:f r229.4<0>:f
        mul (8|M0) acc0.0<1>:f r104.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r105.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r106.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r107.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r108.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r109.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r110.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r111.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r104.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r229.4<0>:f
        mad (8|M0) r105.0<1>:f acc1.0<1;0>:f r201.0<1;0>:f r229.4<0>:f
        mad (8|M0) r106.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r229.4<0>:f
        mad (8|M0) r107.0<1>:f acc3.0<1;0>:f r203.0<1;0>:f r229.4<0>:f
        mad (8|M0) r108.0<1>:f acc4.0<1;0>:f r204.0<1;0>:f r229.4<0>:f
        mad (8|M0) r109.0<1>:f acc5.0<1;0>:f r205.0<1;0>:f r229.4<0>:f
        mad (8|M0) r110.0<1>:f acc6.0<1;0>:f r206.0<1;0>:f r229.4<0>:f
        mad (8|M0) r111.0<1>:f acc7.0<1;0>:f r207.0<1;0>:f r229.4<0>:f
        mul (8|M0) acc0.0<1>:f r112.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r113.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r114.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r115.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r116.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r117.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r118.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r119.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r112.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r229.5<0>:f
        mad (8|M0) r113.0<1>:f acc1.0<1;0>:f r193.0<1;0>:f r229.5<0>:f
        mad (8|M0) r114.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r229.5<0>:f
        mad (8|M0) r115.0<1>:f acc3.0<1;0>:f r195.0<1;0>:f r229.5<0>:f
        mad (8|M0) r116.0<1>:f acc4.0<1;0>:f r196.0<1;0>:f r229.5<0>:f
        mad (8|M0) r117.0<1>:f acc5.0<1;0>:f r197.0<1;0>:f r229.5<0>:f
        mad (8|M0) r118.0<1>:f acc6.0<1;0>:f r198.0<1;0>:f r229.5<0>:f
        mad (8|M0) r119.0<1>:f acc7.0<1;0>:f r199.0<1;0>:f r229.5<0>:f
        mul (8|M0) acc0.0<1>:f r120.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r121.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r122.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r124.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r125.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r126.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r127.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r120.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r229.5<0>:f
        mad (8|M0) r121.0<1>:f acc1.0<1;0>:f r201.0<1;0>:f r229.5<0>:f
        mad (8|M0) r122.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r229.5<0>:f
        mad (8|M0) r123.0<1>:f acc3.0<1;0>:f r203.0<1;0>:f r229.5<0>:f
        mad (8|M0) r124.0<1>:f acc4.0<1;0>:f r204.0<1;0>:f r229.5<0>:f
        mad (8|M0) r125.0<1>:f acc5.0<1;0>:f r205.0<1;0>:f r229.5<0>:f
        mad (8|M0) r126.0<1>:f acc6.0<1;0>:f r206.0<1;0>:f r229.5<0>:f
        mad (8|M0) r127.0<1>:f acc7.0<1;0>:f r207.0<1;0>:f r229.5<0>:f
        mul (8|M0) acc0.0<1>:f r128.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r129.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r130.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r131.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r132.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r133.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r134.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r135.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r128.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r229.6<0>:f
        mad (8|M0) r129.0<1>:f acc1.0<1;0>:f r193.0<1;0>:f r229.6<0>:f
        mad (8|M0) r130.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r229.6<0>:f
        mad (8|M0) r131.0<1>:f acc3.0<1;0>:f r195.0<1;0>:f r229.6<0>:f
        mad (8|M0) r132.0<1>:f acc4.0<1;0>:f r196.0<1;0>:f r229.6<0>:f
        mad (8|M0) r133.0<1>:f acc5.0<1;0>:f r197.0<1;0>:f r229.6<0>:f
        mad (8|M0) r134.0<1>:f acc6.0<1;0>:f r198.0<1;0>:f r229.6<0>:f
        mad (8|M0) r135.0<1>:f acc7.0<1;0>:f r199.0<1;0>:f r229.6<0>:f
        mul (8|M0) acc0.0<1>:f r136.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r137.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r138.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r139.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r140.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r141.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r142.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r143.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r136.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r229.6<0>:f
        mad (8|M0) r137.0<1>:f acc1.0<1;0>:f r201.0<1;0>:f r229.6<0>:f
        mad (8|M0) r138.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r229.6<0>:f
        mad (8|M0) r139.0<1>:f acc3.0<1;0>:f r203.0<1;0>:f r229.6<0>:f
        mad (8|M0) r140.0<1>:f acc4.0<1;0>:f r204.0<1;0>:f r229.6<0>:f
        mad (8|M0) r141.0<1>:f acc5.0<1;0>:f r205.0<1;0>:f r229.6<0>:f
        mad (8|M0) r142.0<1>:f acc6.0<1;0>:f r206.0<1;0>:f r229.6<0>:f
        mad (8|M0) r143.0<1>:f acc7.0<1;0>:f r207.0<1;0>:f r229.6<0>:f
        mul (8|M0) acc0.0<1>:f r144.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r145.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r146.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r147.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r148.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r149.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r150.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r151.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r144.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r229.7<0>:f
        mad (8|M0) r145.0<1>:f acc1.0<1;0>:f r193.0<1;0>:f r229.7<0>:f
        mad (8|M0) r146.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r229.7<0>:f
        mad (8|M0) r147.0<1>:f acc3.0<1;0>:f r195.0<1;0>:f r229.7<0>:f
        mad (8|M0) r148.0<1>:f acc4.0<1;0>:f r196.0<1;0>:f r229.7<0>:f
        mad (8|M0) r149.0<1>:f acc5.0<1;0>:f r197.0<1;0>:f r229.7<0>:f
        mad (8|M0) r150.0<1>:f acc6.0<1;0>:f r198.0<1;0>:f r229.7<0>:f
        mad (8|M0) r151.0<1>:f acc7.0<1;0>:f r199.0<1;0>:f r229.7<0>:f
        mul (8|M0) acc0.0<1>:f r152.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r153.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r154.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r155.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r156.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r157.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r158.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r159.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r152.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r229.7<0>:f
        mad (8|M0) r153.0<1>:f acc1.0<1;0>:f r201.0<1;0>:f r229.7<0>:f
        mad (8|M0) r154.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r229.7<0>:f
        mad (8|M0) r155.0<1>:f acc3.0<1;0>:f r203.0<1;0>:f r229.7<0>:f
        mad (8|M0) r156.0<1>:f acc4.0<1;0>:f r204.0<1;0>:f r229.7<0>:f
        mad (8|M0) r157.0<1>:f acc5.0<1;0>:f r205.0<1;0>:f r229.7<0>:f
        mad (8|M0) r158.0<1>:f acc6.0<1;0>:f r206.0<1;0>:f r229.7<0>:f
        mad (8|M0) r159.0<1>:f acc7.0<1;0>:f r207.0<1;0>:f r229.7<0>:f
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 1:w
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r4.1<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r4.2<1>:ud r4.1<0;1,0>:ud 2:w
(W&f0.0) jmpi Lstore
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r4.2<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W&f1.0) jmpi Lfirst
(W)     addc (1|M0) r224.0<1>:ud r224.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r224.1<1>:ud r9.0<0;1,0>:ud r224.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r225.0<1>:ud r225.0<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r225.1<1>:ud r9.0<0;1,0>:ud r225.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r226.0<1>:ud r226.0<0;1,0>:ud r7.1<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r226.1<1>:ud r9.0<0;1,0>:ud r226.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r227.0<1>:ud r227.0<0;1,0>:ud r7.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r227.1<1>:ud r9.0<0;1,0>:ud r227.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r192 r224 null:0 0x0 0x0280F580 {A@1,$12} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r200 r225 null:0 0x0 0x0280F580 {$13} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0) r228 r226 null:0 0x0 0x02108580 {$14} // load.ugm.d32x1t.a64
(W)     send.ugm (1|M0) r229 r227 null:0 0x0 0x0210C580 {$15} // load.ugm.d32x8t.a64
(W)     jmpi Lfirst
Lstore:
(W)     send.ugm (1|M0) null r208 r32:8 0x0 0x0200F584 {A@1,$0} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r209 r40:8 0x0 0x0200F584 {$1} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r210 r48:8 0x0 0x0200F584 {$2} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r211 r56:8 0x0 0x0200F584 {$3} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r212 r64:8 0x0 0x0200F584 {$4} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r213 r72:8 0x0 0x0200F584 {$5} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r214 r80:8 0x0 0x0200F584 {$6} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r215 r88:8 0x0 0x0200F584 {$7} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r216 r96:8 0x0 0x0200F584 {$8} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r217 r104:8 0x0 0x0200F584 {$9} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r218 r112:8 0x0 0x0200F584 {$10} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r219 r120:8 0x0 0x0200F584 {$11} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r220 r128:8 0x0 0x0200F584 {$12} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r221 r136:8 0x0 0x0200F584 {$13} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r222 r144:8 0x0 0x0200F584 {$14} // store.ugm.d32x64t.a64
(W)     send.ugm (1|M0) null r223 r152:8 0x0 0x0200F584 {$15} // store.ugm.d32x64t.a64
(W)     jmpi Ldone
// The loads must land before the thread ends.
Lempty:
        sync.allwr ($2,$3,$4,$5,$8,$9,$10,$11,$12,$13,$14,$15)
Ldone:
// Exit: the thread ends.
(W)     mov (8|M0)               r240.0<1>:f   r0.0<1;1,0>:f                   {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r240    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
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
