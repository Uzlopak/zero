// DFlash 2's candidate walk. For each row p and each state s (the previous row's candidate s; the anchor for row 0):
//   total[s][k] = scores[p][k] + sum_r (pred[prev][r] * gates[p][r]) * succ[id[p][k]][r],  k = 0..15
// the product fused into the sum, r ascending; the pick is the first of the highest totals or, with draws[p] >= 0, the
// first candidate whose running share passes the draw; its confidence is its softmax share. Then the picks are followed
// from the anchor, and row p writes its id and confidence to out_ids[p], out_conf[p]. rows <= 8, rank 256, BF16
// codebooks of [vocab][256].
//
// Group 128, SIMD16: 8 threads, thread t takes row min(t, rows - 1), so that every thread runs the same code (a
// thread past the rows repeats the last one). The lanes are the 16 candidates. A chunk is 8 of the 256 terms: a gather
// of 16 bytes of the pred row of each state, one of the succ row of each candidate (both through 32-bit surface
// offsets), and 32 bytes of the gate row; the next chunk is asked for before this one's sums. The sums are kept in
// registers, two states at a time in acc0-3. Then each thread works out every state's pick and confidence, leaves its
// ids, confidences and picks (4 bits a state) in SLM, and after the barrier every thread walks the chain in registers;
// thread 0 stores.
//
// Payload: r4.0 ids, r4.2 scores, r4.4 gates, r4.6 pred (64 bits each); r5.0 succ, r5.2 anchor, r5.4 out_ids,
// r5.6 out_conf, r6.0 draws (64 bits), r6.2 rows, r6.3 gates, r6.4 pred, r6.5 succ (surface offsets).
// Phase 1: r7.0 p, r7.1 t, r7.2 chunk, r7.4-7.5 the next chunk and its offset, r7.7 the gate row's offset.
// r10 ids[p], r12 the previous row's ids, r14 scores[p], r16 / r18 row offsets in pred / succ per lane, r20 / r22 those
// plus the chunk, r26.0 the gate chunk's offset. r32 + 2s the sums of state s. r64 + 2r pred * gate of term r, r81 + 2r
// the succ values (odd, so that no mad reads three registers of one parity). Loads: r98 pred, r106 succ, r114 gates.
// Phase 2 takes the states in pairs from r32 and r34 and moves the file down by two states after each.
L0:
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     and (1|M0)               r7.1<1>:ud    r0.4<0;1,0>:uw    0xFF:uw               {I@1}
(W)     mov (8|M0)               r24.0<1>:uw   0x76543210:uv
(W)     add (8|M0)               r24.8<1>:uw   r24.0<1;1,0>:uw   8:uw                  {I@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     add (1|M0)               r7.0<1>:d     r6.2<0;1,0>:d     -1:w
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:d     r7.0<0;1,0>:d     r7.1<0;1,0>:d         {I@1}
// The row's ids, the previous row's (the anchor for row 0), its scores and draw.
(W)     sel (1|M0)    (ge)f0.0   r8.1<1>:d     r7.0<0;1,0>:d     1:w                   {I@1}
(W)     shl (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    6:uw                  {I@2}
(W)     add (1|M0)               r8.2<1>:d     r8.1<0;1,0>:d     -1:w                  {I@2}
(W)     shl (1|M0)               r8.3<1>:ud    r7.0<0;1,0>:ud    2:uw                  {A@1}
(W)     shl (1|M0)               r8.2<1>:ud    r8.2<0;1,0>:ud    6:uw                  {I@2}
(W)     addc (1|M0)              r20.0<1>:ud   r4.0<0;1,0>:ud    r8.0<0;1,0>:ud        {AccWrEn,I@4}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                        {I@1}
(W)     addc (1|M0)              r21.0<1>:ud   r4.0<0;1,0>:ud    r8.2<0;1,0>:ud        {AccWrEn,I@3}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                        {I@1}
(W)     addc (1|M0)              r22.0<1>:ud   r4.2<0;1,0>:ud    r8.0<0;1,0>:ud        {AccWrEn,I@7}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                        {I@1}
(W)     addc (1|M0)              r23.0<1>:ud   r6.0<0;1,0>:ud    r8.3<0;1,0>:ud        {AccWrEn,I@7}
(W)     mov (1|M0)               r28.0<1>:ud   acc0.0<0;1,0>:ud                        {I@1}
(W)     add (1|M0)               r20.1<1>:ud   r4.1<0;1,0>:ud    r25.0<0;1,0>:ud       {I@7}
(W)     add (1|M0)               r21.1<1>:ud   r4.1<0;1,0>:ud    r26.0<0;1,0>:ud       {I@6}
(W)     add (1|M0)               r22.1<1>:ud   r4.3<0;1,0>:ud    r27.0<0;1,0>:ud       {I@5}
(W)     add (1|M0)               r23.1<1>:ud   r6.1<0;1,0>:ud    r28.0<0;1,0>:ud       {I@4}
(W)     mov (2|M0)               r29.0<1>:ud   r5.2<1;1,0>:ud
(W)     send.ugm (1|M0)          r10      r20     null:0  0x0            0x0228D580           {A@1,$4} // load.ugm.d32x16t.a64.ca.ca
(W)     send.ugm (1|M0)          r12      r21     null:0  0x0            0x0228D580           {$5} // load.ugm.d32x16t.a64.ca.ca
(W)     send.ugm (1|M0)          r14      r22     null:0  0x0            0x0228D580           {$6} // load.ugm.d32x16t.a64.ca.ca
(W)     send.ugm (1|M0)          r28      r23     null:0  0x0            0x02188580           {$7} // load.ugm.d32x1t.a64.ca.ca
(W)     send.ugm (1|M0)          r31      r29     null:0  0x0            0x02188580           {$8} // load.ugm.d32x1t.a64.ca.ca
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r7.0<0;1,0>:d     0:w
(W)     shl (1|M0)               r7.7<1>:ud    r7.0<0;1,0>:ud    10:uw
        sync.allwr                           ($4,$5,$6,$7,$8)
(f0.0)  mov (16|M0)              r12.0<1>:ud   r31.0<0;1,0>:ud                         {A@1}
(W)     shl (16|M0)              r18.0<1>:ud   r10.0<1;1,0>:ud   9:uw                  {A@1}
(W)     shl (16|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   9:uw                  {I@2}
(W)     mov (1|M0)               r26.0<1>:ud   r7.7<0;1,0>:ud
(W)     mov (16|M0)              r32.0<1>:f    0.0:f
(W)     mov (16|M0)              r34.0<1>:f    0.0:f
(W)     mov (16|M0)              r36.0<1>:f    0.0:f
(W)     mov (16|M0)              r38.0<1>:f    0.0:f
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:ud                          {A@1}
(W)     send.ugm (16|M0)         r98      r16     null:0  a0.0        0x24883500           {ExBSO,A@1,$1} // load.ugm.d32x4.a32.ca.ca.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:ud                          {A@1}
(W)     send.ugm (16|M0)         r106     r18     null:0  a0.0        0x24883500           {ExBSO,A@1,$2} // load.ugm.d32x4.a32.ca.ca.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:ud                          {A@1}
(W)     send.ugm (1|M0)          r114     r26     null:0  a0.0        0x2218C500           {ExBSO,A@1,$3} // load.ugm.d32x8t.a32.ca.ca.bss[a0.0]
(W)     mov (16|M0)              r40.0<1>:f    0.0:f
(W)     mov (16|M0)              r42.0<1>:f    0.0:f
(W)     mov (16|M0)              r44.0<1>:f    0.0:f
(W)     mov (16|M0)              r46.0<1>:f    0.0:f
(W)     mov (16|M0)              r48.0<1>:f    0.0:f
(W)     mov (16|M0)              r50.0<1>:f    0.0:f
(W)     mov (16|M0)              r52.0<1>:f    0.0:f
(W)     mov (16|M0)              r54.0<1>:f    0.0:f
(W)     mov (16|M0)              r56.0<1>:f    0.0:f
(W)     mov (16|M0)              r58.0<1>:f    0.0:f
(W)     mov (16|M0)              r60.0<1>:f    0.0:f
(W)     mov (16|M0)              r62.0<1>:f    0.0:f
(W)     mov (1|M0)               r7.2<1>:ud    0x0:ud
LChunk:
        sync.allwr                           ($1,$2,$3)
// The pred values of the states, widened (a BF16 is a float's high half), then times the gate of their term.
(W)     shl (16|M0)              r64.0<1>:ud   r98.0<1;1,0>:ud   16:uw                 {A@1}
(W)     and (16|M0)              r66.0<1>:ud   r98.0<1;1,0>:ud   0xFFFF0000:ud
(W)     shl (16|M0)              r68.0<1>:ud   r100.0<1;1,0>:ud  16:uw
(W)     and (16|M0)              r70.0<1>:ud   r100.0<1;1,0>:ud  0xFFFF0000:ud
(W)     shl (16|M0)              r72.0<1>:ud   r102.0<1;1,0>:ud  16:uw
(W)     and (16|M0)              r74.0<1>:ud   r102.0<1;1,0>:ud  0xFFFF0000:ud
(W)     shl (16|M0)              r76.0<1>:ud   r104.0<1;1,0>:ud  16:uw
(W)     and (16|M0)              r78.0<1>:ud   r104.0<1;1,0>:ud  0xFFFF0000:ud
// The succ values of the candidates.
(W)     shl (16|M0)              r81.0<1>:ud   r106.0<1;1,0>:ud  16:uw
(W)     and (16|M0)              r83.0<1>:ud   r106.0<1;1,0>:ud  0xFFFF0000:ud
(W)     shl (16|M0)              r85.0<1>:ud   r108.0<1;1,0>:ud  16:uw
(W)     and (16|M0)              r87.0<1>:ud   r108.0<1;1,0>:ud  0xFFFF0000:ud
(W)     shl (16|M0)              r89.0<1>:ud   r110.0<1;1,0>:ud  16:uw
(W)     and (16|M0)              r91.0<1>:ud   r110.0<1;1,0>:ud  0xFFFF0000:ud
(W)     shl (16|M0)              r93.0<1>:ud   r112.0<1;1,0>:ud  16:uw
(W)     and (16|M0)              r95.0<1>:ud   r112.0<1;1,0>:ud  0xFFFF0000:ud
(W)     mul (16|M0)              r64.0<1>:f    r64.0<1;1,0>:f    r114.0<0;1,0>:f       {A@1}
(W)     mul (16|M0)              r66.0<1>:f    r66.0<1;1,0>:f    r114.1<0;1,0>:f
(W)     mul (16|M0)              r68.0<1>:f    r68.0<1;1,0>:f    r114.2<0;1,0>:f
(W)     mul (16|M0)              r70.0<1>:f    r70.0<1;1,0>:f    r114.3<0;1,0>:f
(W)     mul (16|M0)              r72.0<1>:f    r72.0<1;1,0>:f    r114.4<0;1,0>:f
(W)     mul (16|M0)              r74.0<1>:f    r74.0<1;1,0>:f    r114.5<0;1,0>:f
(W)     mul (16|M0)              r76.0<1>:f    r76.0<1;1,0>:f    r114.6<0;1,0>:f
(W)     mul (16|M0)              r78.0<1>:f    r78.0<1;1,0>:f    r114.7<0;1,0>:f
// The next chunk (the last one again after it).
(W)     add (1|M0)               r7.4<1>:ud    r7.2<0;1,0>:ud    1:uw
(W)     sel (1|M0)    (lt)f0.0   r7.4<1>:ud    r7.4<0;1,0>:ud    31:uw                 {I@1}
(W)     shl (1|M0)               r7.5<1>:ud    r7.4<0;1,0>:ud    4:uw                  {I@1}
(W)     shl (1|M0)               r7.6<1>:ud    r7.4<0;1,0>:ud    5:uw                  {I@2}
(W)     add (16|M0)              r20.0<1>:ud   r16.0<1;1,0>:ud   r7.5<0;1,0>:ud        {I@2}
(W)     add (1|M0)               r26.0<1>:ud   r7.7<0;1,0>:ud    r7.6<0;1,0>:ud        {I@2}
(W)     add (16|M0)              r22.0<1>:ud   r18.0<1;1,0>:ud   r7.5<0;1,0>:ud        {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:ud                          {A@1}
(W)     send.ugm (16|M0)         r98      r20     null:0  a0.0        0x24883500           {ExBSO,A@1,$1} // load.ugm.d32x4.a32.ca.ca.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:ud                          {A@1}
(W)     send.ugm (16|M0)         r106     r22     null:0  a0.0        0x24883500           {ExBSO,A@1,$2} // load.ugm.d32x4.a32.ca.ca.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:ud                          {A@1}
(W)     send.ugm (1|M0)          r114     r26     null:0  a0.0        0x2218C500           {ExBSO,A@1,$3} // load.ugm.d32x8t.a32.ca.ca.bss[a0.0]
// pair[s][k] += (pred[s][r] * gate[r]) * succ[k][r], two states at a time in acc0:1 and acc2:3. State s: W[r].s, of
// register 64 + 2r for s < 8 and 65 + 2r from there.
(W)     mov (16|M0)              acc0.0<1>:f   r32.0<1;1,0>:f                          {A@1}
(W)     mov (16|M0)              acc2.0<1>:f   r34.0<1;1,0>:f                          {A@1}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<0;0>:f      r81.0<1>:f       {A@1}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r64.1<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.0<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r66.1<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r68.0<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r68.1<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.0<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r70.1<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r72.0<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r72.1<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r74.0<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r74.1<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r76.0<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r76.1<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r78.0<0;0>:f      r95.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r78.1<0;0>:f      r95.0<1>:f       {F@2}
(W)     mov (16|M0)              r32.0<1>:f    acc0.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              r34.0<1>:f    acc2.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              acc0.0<1>:f   r36.0<1;1,0>:f
(W)     mov (16|M0)              acc2.0<1>:f   r38.0<1;1,0>:f
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.2<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r64.3<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.2<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r66.3<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r68.2<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r68.3<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.2<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r70.3<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r72.2<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r72.3<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r74.2<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r74.3<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r76.2<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r76.3<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r78.2<0;0>:f      r95.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r78.3<0;0>:f      r95.0<1>:f       {F@2}
(W)     mov (16|M0)              r36.0<1>:f    acc0.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              r38.0<1>:f    acc2.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              acc0.0<1>:f   r40.0<1;1,0>:f
(W)     mov (16|M0)              acc2.0<1>:f   r42.0<1;1,0>:f
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.4<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r64.5<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.4<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r66.5<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r68.4<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r68.5<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.4<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r70.5<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r72.4<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r72.5<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r74.4<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r74.5<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r76.4<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r76.5<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r78.4<0;0>:f      r95.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r78.5<0;0>:f      r95.0<1>:f       {F@2}
(W)     mov (16|M0)              r40.0<1>:f    acc0.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              r42.0<1>:f    acc2.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              acc0.0<1>:f   r44.0<1;1,0>:f
(W)     mov (16|M0)              acc2.0<1>:f   r46.0<1;1,0>:f
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.6<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r64.7<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.6<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r66.7<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r68.6<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r68.7<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.6<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r70.7<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r72.6<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r72.7<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r74.6<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r74.7<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r76.6<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r76.7<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r78.6<0;0>:f      r95.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r78.7<0;0>:f      r95.0<1>:f       {F@2}
(W)     mov (16|M0)              r44.0<1>:f    acc0.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              r46.0<1>:f    acc2.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              acc0.0<1>:f   r48.0<1;1,0>:f
(W)     mov (16|M0)              acc2.0<1>:f   r50.0<1;1,0>:f
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r65.0<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r65.1<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r67.0<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r67.1<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r69.0<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r69.1<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r71.0<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r71.1<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r73.0<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r73.1<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r75.0<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r75.1<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r77.0<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r77.1<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r79.0<0;0>:f      r95.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r79.1<0;0>:f      r95.0<1>:f       {F@2}
(W)     mov (16|M0)              r48.0<1>:f    acc0.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              r50.0<1>:f    acc2.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              acc0.0<1>:f   r52.0<1;1,0>:f
(W)     mov (16|M0)              acc2.0<1>:f   r54.0<1;1,0>:f
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r65.2<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r65.3<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r67.2<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r67.3<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r69.2<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r69.3<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r71.2<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r71.3<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r73.2<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r73.3<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r75.2<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r75.3<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r77.2<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r77.3<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r79.2<0;0>:f      r95.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r79.3<0;0>:f      r95.0<1>:f       {F@2}
(W)     mov (16|M0)              r52.0<1>:f    acc0.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              r54.0<1>:f    acc2.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              acc0.0<1>:f   r56.0<1;1,0>:f
(W)     mov (16|M0)              acc2.0<1>:f   r58.0<1;1,0>:f
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r65.4<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r65.5<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r67.4<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r67.5<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r69.4<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r69.5<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r71.4<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r71.5<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r73.4<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r73.5<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r75.4<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r75.5<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r77.4<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r77.5<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r79.4<0;0>:f      r95.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r79.5<0;0>:f      r95.0<1>:f       {F@2}
(W)     mov (16|M0)              r56.0<1>:f    acc0.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              r58.0<1>:f    acc2.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              acc0.0<1>:f   r60.0<1;1,0>:f
(W)     mov (16|M0)              acc2.0<1>:f   r62.0<1;1,0>:f
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r65.6<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r65.7<0;0>:f      r81.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r67.6<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r67.7<0;0>:f      r83.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r69.6<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r69.7<0;0>:f      r85.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r71.6<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r71.7<0;0>:f      r87.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r73.6<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r73.7<0;0>:f      r89.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r75.6<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r75.7<0;0>:f      r91.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r77.6<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r77.7<0;0>:f      r93.0<1>:f       {F@2}
(W)     mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r79.6<0;0>:f      r95.0<1>:f       {F@2}
(W)     mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r79.7<0;0>:f      r95.0<1>:f       {F@2}
(W)     mov (16|M0)              r60.0<1>:f    acc0.0<1;1,0>:f                         {F@2}
(W)     mov (16|M0)              r62.0<1>:f    acc2.0<1;1,0>:f                         {F@2}
(W)     add (1|M0)               r7.2<1>:ud    r7.2<0;1,0>:ud    1:uw
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r7.2<0;1,0>:ud    32:uw                 {I@1}
(W&f0.0) jmpi                                 LChunk
        sync.allwr                           ($1,$2,$3)
// total = scores + pair. r120 holds the scores again: the sums of state 7 are on r14's bank.
(W)     mov (16|M0)              r120.0<1>:f   r14.0<1;1,0>:f                          {A@1}
(W)     add (16|M0)              r32.0<1>:f    r32.0<1;1,0>:f    r14.0<1;1,0>:f        {A@1}
(W)     add (16|M0)              r34.0<1>:f    r34.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r36.0<1>:f    r36.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r38.0<1>:f    r38.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r40.0<1>:f    r40.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r42.0<1>:f    r42.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r44.0<1>:f    r44.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r46.0<1>:f    r46.0<1;1,0>:f    r120.0<1;1,0>:f
(W)     add (16|M0)              r48.0<1>:f    r48.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r50.0<1>:f    r50.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r52.0<1>:f    r52.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r54.0<1>:f    r54.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r56.0<1>:f    r56.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r58.0<1>:f    r58.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r60.0<1>:f    r60.0<1;1,0>:f    r14.0<1;1,0>:f
(W)     add (16|M0)              r62.0<1>:f    r62.0<1;1,0>:f    r14.0<1;1,0>:f
// Constants of exp (its argument split off a whole number of ln 2 in two parts, then exp2 of both), the states' bits
// and the picks' shift register.
(W)     mov (1|M0)               r122.0<1>:f   0xBF317200:f
(W)     mov (1|M0)               r122.1<1>:f   0xB5BFBE8E:f
(W)     mov (1|M0)               r122.2<1>:f   -105.0:f
(W)     mov (1|M0)               r7.3<1>:ud    0x1:ud
(W)     mov (1|M0)               r7.6<1>:ud    0x1:ud
(W)     mov (1|M0)               r7.7<1>:ud    0x2:ud
(W)     mov (2|M0)               r118.0<1>:ud  0x0:ud
(W)     mov (1|M0)               r7.2<1>:ud    0x0:ud
LStates:
// ---- State A in r32 (temporaries r64-87), state B in r34 (r88-111). The highest total, the first lane that holds it
// (lane 0 where its total is a NaN, as a serial scan would keep it).
(W)     mov (8|M0)               r66.0<1>:f    r33.0<1;1,0>:f                          {A@1}
(W)     mov (8|M0)               r90.0<1>:f    r35.0<1;1,0>:f
(W)     sel (8|M0)    (ge)f0.0   r67.0<1>:f    r32.0<1;1,0>:f    r66.0<1;1,0>:f        {F@2}
(W)     sel (8|M0)    (ge)f1.0   r91.0<1>:f    r34.0<1;1,0>:f    r90.0<1;1,0>:f        {F@2}
(W)     mov (4|M0)               r68.0<1>:ud   r67.4<1;1,0>:ud                         {A@1}
(W)     mov (4|M0)               r92.0<1>:ud   r91.4<1;1,0>:ud                         {A@1}
(W)     sel (4|M0)    (ge)f0.0   r69.0<1>:f    r67.0<1;1,0>:f    r68.0<1;1,0>:f        {A@1}
(W)     sel (4|M0)    (ge)f1.0   r93.0<1>:f    r91.0<1;1,0>:f    r92.0<1;1,0>:f        {A@1}
(W)     mov (2|M0)               r70.0<1>:ud   r69.2<1;1,0>:ud                         {A@1}
(W)     mov (2|M0)               r94.0<1>:ud   r93.2<1;1,0>:ud                         {A@1}
(W)     sel (2|M0)    (ge)f0.0   r71.0<1>:f    r69.0<1;1,0>:f    r70.0<1;1,0>:f        {A@1}
(W)     sel (2|M0)    (ge)f1.0   r95.0<1>:f    r93.0<1;1,0>:f    r94.0<1;1,0>:f        {A@1}
(W)     sel (1|M0)    (ge)f0.0   r72.0<1>:f    r71.0<0;1,0>:f    r71.1<0;1,0>:f        {F@2}
(W)     sel (1|M0)    (ge)f1.0   r96.0<1>:f    r95.0<0;1,0>:f    r95.1<0;1,0>:f        {F@2}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r32.0<1;1,0>:f    r72.0<0;1,0>:f        {F@2}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:f     r34.0<1;1,0>:f    r96.0<0;1,0>:f        {F@2}
(W)     cmp (1|M0)    (ne)f0.1   null<1>:f     r32.0<0;1,0>:f    r32.0<0;1,0>:f
(W)     cmp (1|M0)    (ne)f1.1   null<1>:f     r34.0<0;1,0>:f    r34.0<0;1,0>:f
(W)     mov (1|M0)               r73.0<1>:ud   f0.0<0;1,0>:uw                          {A@1}
(W)     mov (1|M0)               r97.0<1>:ud   f1.0<0;1,0>:uw                          {A@1}
(W&f0.1) mov (1|M0)              r73.0<1>:ud   0x1:ud                                  {A@1}
(W&f1.1) mov (1|M0)              r97.0<1>:ud   0x1:ud                                  {A@1}
(W)     mov (1|M0)               r73.1<1>:d    -r73.0<0;1,0>:d                         {I@2}
(W)     mov (1|M0)               r97.1<1>:d    -r97.0<0;1,0>:d                         {I@2}
(W)     and (1|M0)               r73.0<1>:ud   r73.0<0;1,0>:ud   r73.1<0;1,0>:ud       {I@2}
(W)     and (1|M0)               r97.0<1>:ud   r97.0<0;1,0>:ud   r97.1<0;1,0>:ud       {I@2}
(W)     fbl (1|M0)               r74.0<1>:ud   r73.0<0;1,0>:ud                         {I@2}
(W)     fbl (1|M0)               r98.0<1>:ud   r97.0<0;1,0>:ud                         {I@2}
(W&f0.1) mov (1|M0)              r72.0<1>:f    r32.0<0;1,0>:f                          {A@1}
(W&f1.1) mov (1|M0)              r96.0<1>:f    r34.0<0;1,0>:f                          {A@1}
// exp(total - best) = exp2(n) * exp2((v - n * ln 2) * log2 e) with n = trunc(v * log2 e); 0 below -105.
(W)     add (16|M0)              r75.0<1>:f    r32.0<1;1,0>:f    -r72.0<0;1,0>:f       {A@1}
(W)     add (16|M0)              r99.0<1>:f    r34.0<1;1,0>:f    -r96.0<0;1,0>:f       {A@1}
(W)     mul (16|M0)              r77.0<1>:f    r75.0<1;1,0>:f    1.442695e+00:f        {F@2}
(W)     mul (16|M0)              r101.0<1>:f   r99.0<1;1,0>:f    1.442695e+00:f        {F@2}
(W)     rndz (16|M0)             r80.0<1>:f    r77.0<1;1,0>:f                          {F@2}
(W)     rndz (16|M0)             r104.0<1>:f   r101.0<1;1,0>:f                         {F@2}
(W)     mad (16|M0)              r77.0<1>:f    r75.0<1;0>:f      r80.0<1;0>:f      r122.0<0>:f       {F@2}
(W)     mad (16|M0)              r101.0<1>:f   r99.0<1;0>:f      r104.0<1;0>:f     r122.0<0>:f       {F@2}
(W)     mad (16|M0)              r77.0<1>:f    r77.0<1;0>:f      r80.0<1;0>:f      r122.1<0>:f       {F@2}
(W)     mad (16|M0)              r101.0<1>:f   r101.0<1;0>:f     r104.0<1;0>:f     r122.1<0>:f       {F@2}
(W)     mul (16|M0)              r64.0<1>:f    r77.0<1;1,0>:f    1.442695e+00:f        {F@2}
(W)     mul (16|M0)              r88.0<1>:f    r101.0<1;1,0>:f   1.442695e+00:f        {F@2}
        sync.nop                             null                             {A@1}
(W)     math.exp (16|M0)         r66.0<1>:f    r80.0<1;1,0>:f                          {$9}
(W)     math.exp (16|M0)         r90.0<1>:f    r104.0<1;1,0>:f                         {$11}
(W)     math.exp (16|M0)         r82.0<1>:f    r64.0<1;1,0>:f                          {$10}
(W)     math.exp (16|M0)         r106.0<1>:f   r88.0<1;1,0>:f                          {$12}
        sync.allwr                           ($9,$10,$11,$12)
(W)     mul (16|M0)              r82.0<1>:f    r66.0<1;1,0>:f    r82.0<1;1,0>:f        {A@1}
(W)     mul (16|M0)              r106.0<1>:f   r90.0<1;1,0>:f    r106.0<1;1,0>:f
(W)     cmp (16|M0)   (lt)f0.0   null<1>:f     r75.0<1;1,0>:f    r122.2<0;1,0>:f       {A@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:f     r99.0<1;1,0>:f    r122.2<0;1,0>:f
(f0.0)  mov (16|M0)              r82.0<1>:ud   0x0:ud                                  {A@1}
(f1.0)  mov (16|M0)              r106.0<1>:ud  0x0:ud                                  {A@1}
// The running sums, one after the other: r84.k = e.0 + ... + e.k.
(W)     mov (16|M0)              r84.0<1>:f    r82.0<1;1,0>:f                          {A@1}
(W)     mov (16|M0)              r108.0<1>:f   r106.0<1;1,0>:f                         {A@1}
(W)     add (1|M0)               r84.1<1>:f    r84.0<0;1,0>:f    r82.1<0;1,0>:f        {A@1}
(W)     add (1|M0)               r108.1<1>:f   r108.0<0;1,0>:f   r106.1<0;1,0>:f       {A@1}
(W)     add (1|M0)               r84.2<1>:f    r84.1<0;1,0>:f    r82.2<0;1,0>:f        {F@2}
(W)     add (1|M0)               r108.2<1>:f   r108.1<0;1,0>:f   r106.2<0;1,0>:f       {F@2}
(W)     add (1|M0)               r84.3<1>:f    r84.2<0;1,0>:f    r82.3<0;1,0>:f        {F@2}
(W)     add (1|M0)               r108.3<1>:f   r108.2<0;1,0>:f   r106.3<0;1,0>:f       {F@2}
(W)     add (1|M0)               r84.4<1>:f    r84.3<0;1,0>:f    r82.4<0;1,0>:f        {F@2}
(W)     add (1|M0)               r108.4<1>:f   r108.3<0;1,0>:f   r106.4<0;1,0>:f       {F@2}
(W)     add (1|M0)               r84.5<1>:f    r84.4<0;1,0>:f    r82.5<0;1,0>:f        {F@2}
(W)     add (1|M0)               r108.5<1>:f   r108.4<0;1,0>:f   r106.5<0;1,0>:f       {F@2}
(W)     add (1|M0)               r84.6<1>:f    r84.5<0;1,0>:f    r82.6<0;1,0>:f        {F@2}
(W)     add (1|M0)               r108.6<1>:f   r108.5<0;1,0>:f   r106.6<0;1,0>:f       {F@2}
(W)     add (1|M0)               r84.7<1>:f    r84.6<0;1,0>:f    r82.7<0;1,0>:f        {F@2}
(W)     add (1|M0)               r108.7<1>:f   r108.6<0;1,0>:f   r106.7<0;1,0>:f       {F@2}
(W)     add (1|M0)               r85.0<1>:f    r84.7<0;1,0>:f    r83.0<0;1,0>:f        {F@2}
(W)     add (1|M0)               r109.0<1>:f   r108.7<0;1,0>:f   r107.0<0;1,0>:f       {F@2}
(W)     add (1|M0)               r85.1<1>:f    r85.0<0;1,0>:f    r83.1<0;1,0>:f        {F@2}
(W)     add (1|M0)               r109.1<1>:f   r109.0<0;1,0>:f   r107.1<0;1,0>:f       {F@2}
(W)     add (1|M0)               r85.2<1>:f    r85.1<0;1,0>:f    r83.2<0;1,0>:f        {F@2}
(W)     add (1|M0)               r109.2<1>:f   r109.1<0;1,0>:f   r107.2<0;1,0>:f       {F@2}
(W)     add (1|M0)               r85.3<1>:f    r85.2<0;1,0>:f    r83.3<0;1,0>:f        {F@2}
(W)     add (1|M0)               r109.3<1>:f   r109.2<0;1,0>:f   r107.3<0;1,0>:f       {F@2}
(W)     add (1|M0)               r85.4<1>:f    r85.3<0;1,0>:f    r83.4<0;1,0>:f        {F@2}
(W)     add (1|M0)               r109.4<1>:f   r109.3<0;1,0>:f   r107.4<0;1,0>:f       {F@2}
(W)     add (1|M0)               r85.5<1>:f    r85.4<0;1,0>:f    r83.5<0;1,0>:f        {F@2}
(W)     add (1|M0)               r109.5<1>:f   r109.4<0;1,0>:f   r107.5<0;1,0>:f       {F@2}
(W)     add (1|M0)               r85.6<1>:f    r85.5<0;1,0>:f    r83.6<0;1,0>:f        {F@2}
(W)     add (1|M0)               r109.6<1>:f   r109.5<0;1,0>:f   r107.6<0;1,0>:f       {F@2}
(W)     add (1|M0)               r85.7<1>:f    r85.6<0;1,0>:f    r83.7<0;1,0>:f        {F@2}
(W)     add (1|M0)               r109.7<1>:f   r109.6<0;1,0>:f   r107.7<0;1,0>:f       {F@2}
// Sampled: the first lane whose running sum passes draw * sum, the last where none does.
(W)     mul (1|M0)               r87.0<1>:f    r28.0<0;1,0>:f    r85.7<0;1,0>:f        {F@2}
(W)     mul (1|M0)               r111.0<1>:f   r28.0<0;1,0>:f    r109.7<0;1,0>:f       {F@2}
(W)     mov (1|M0)               r76.0<1>:ud   r85.7<0;1,0>:ud                         {F@3}
(W)     mov (1|M0)               r100.0<1>:ud  r109.7<0;1,0>:ud                        {F@3}
(W)     math.inv (1|M0)          r76.0<1>:f    r76.0<0;1,0>:f                          {@2,$13}
(W)     math.inv (1|M0)          r100.0<1>:f   r100.0<0;1,0>:f                         {@1,$14}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r84.0<1;1,0>:f    r87.0<0;1,0>:f        {A@1}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:f     r108.0<1;1,0>:f   r111.0<0;1,0>:f       {A@1}
(W)     mov (1|M0)               r73.0<1>:ud   f0.0<0;1,0>:uw                          {A@1}
(W)     mov (1|M0)               r97.0<1>:ud   f1.0<0;1,0>:uw                          {A@1}
(W)     or (1|M0)                r73.0<1>:ud   r73.0<0;1,0>:ud   0x8000:uw             {I@2}
(W)     or (1|M0)                r97.0<1>:ud   r97.0<0;1,0>:ud   0x8000:uw             {I@2}
(W)     fbl (1|M0)               r74.1<1>:ud   r73.0<0;1,0>:ud                         {I@2}
(W)     fbl (1|M0)               r98.1<1>:ud   r97.0<0;1,0>:ud                         {I@2}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:f     r28.0<0;1,0>:f    0.0:f
(W)     cmp (1|M0)    (ge)f1.0   null<1>:f     r28.0<0;1,0>:f    0.0:f
(W&f0.0) mov (1|M0)              r74.0<1>:ud   r74.1<0;1,0>:ud                         {A@1}
(W&f1.0) mov (1|M0)              r98.0<1>:ud   r98.1<0;1,0>:ud                         {A@1}
// The pick's e, by an OR over the lanes with all others zero.
(W)     shl (1|M0)               r73.2<1>:ud   r7.3<0;1,0>:ud    r74.0<0;1,0>:ud       {A@1}
(W)     shl (1|M0)               r97.2<1>:ud   r7.3<0;1,0>:ud    r98.0<0;1,0>:ud       {A@1}
(W)     mov (1|M0)               f0.0<1>:uw    r73.4<0;1,0>:uw                         {I@2}
(W)     mov (1|M0)               f1.0<1>:uw    r97.4<0;1,0>:uw                         {I@2}
(W)     mov (16|M0)              r64.0<1>:ud   0x0:ud                                  {A@1}
(W)     mov (16|M0)              r88.0<1>:ud   0x0:ud                                  {A@1}
(W&f0.0) mov (16|M0)             r64.0<1>:ud   r82.0<1;1,0>:ud                         {A@1}
(W&f1.0) mov (16|M0)             r88.0<1>:ud   r106.0<1;1,0>:ud                        {A@1}
(W)     mov (8|M0)               r66.0<1>:ud   r65.0<1;1,0>:ud                         {I@2}
(W)     mov (8|M0)               r90.0<1>:ud   r89.0<1;1,0>:ud                         {I@2}
(W)     or (8|M0)                r67.0<1>:ud   r64.0<1;1,0>:ud   r66.0<1;1,0>:ud       {I@2}
(W)     or (8|M0)                r91.0<1>:ud   r88.0<1;1,0>:ud   r90.0<1;1,0>:ud       {I@2}
(W)     or (4|M0)                r68.0<1>:ud   r67.0<1;1,0>:ud   r67.4<1;1,0>:ud       {I@2}
(W)     or (4|M0)                r92.0<1>:ud   r91.0<1;1,0>:ud   r91.4<1;1,0>:ud       {I@2}
(W)     or (2|M0)                r69.0<1>:ud   r68.0<1;1,0>:ud   r68.2<1;1,0>:ud       {I@2}
(W)     or (2|M0)                r93.0<1>:ud   r92.0<1;1,0>:ud   r92.2<1;1,0>:ud       {I@2}
(W)     or (1|M0)                r87.1<1>:ud   r69.0<0;1,0>:ud   r69.1<0;1,0>:ud       {I@2}
(W)     or (1|M0)                r111.1<1>:ud  r93.0<0;1,0>:ud   r93.1<0;1,0>:ud       {I@2}
// Confidence = e * (1 / sum), 1 where e is the whole sum.
        sync.allwr                           ($13,$14)
(W)     mul (1|M0)               r87.3<1>:f    r76.0<0;1,0>:f    r87.1<0;1,0>:f        {A@1}
(W)     mul (1|M0)               r111.3<1>:f   r100.0<0;1,0>:f   r111.1<0;1,0>:f       {A@1}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:f     r87.1<0;1,0>:f    r85.7<0;1,0>:f        {A@1}
(W)     cmp (1|M0)    (eq)f1.0   null<1>:f     r111.1<0;1,0>:f   r109.7<0;1,0>:f
(W&f0.0) mov (1|M0)              r87.3<1>:f    1.0:f                                   {A@1}
(W&f1.0) mov (1|M0)              r111.3<1>:f   1.0:f                                   {A@1}
// The confidences in lane = state, and the picks 4 bits a state: state 0 ends in the lowest bits of r118.0.
(W)     mov (1|M0)               f0.0<1>:uw    r7.12<0;1,0>:uw                         {A@1}
(W)     mov (1|M0)               f1.0<1>:uw    r7.14<0;1,0>:uw
(W&f0.0) mov (16|M0)             r116.0<1>:f   r87.3<0;1,0>:f                          {A@1}
(W&f1.0) mov (16|M0)             r116.0<1>:f   r111.3<0;1,0>:f                         {A@1}
(W)     shl (1|M0)               r7.6<1>:ud    r7.6<0;1,0>:ud    2:uw                  {A@1}
(W)     shl (1|M0)               r7.7<1>:ud    r7.7<0;1,0>:ud    2:uw
(W)     shr (1|M0)               r118.0<1>:ud  r118.0<0;1,0>:ud  4:uw
(W)     shl (1|M0)               r118.2<1>:ud  r118.1<0;1,0>:ud  28:uw
(W)     shr (1|M0)               r118.1<1>:ud  r118.1<0;1,0>:ud  4:uw                  {I@1}
(W)     or (1|M0)                r118.0<1>:ud  r118.0<0;1,0>:ud  r118.2<0;1,0>:ud      {I@2}
(W)     shl (1|M0)               r118.2<1>:ud  r74.0<0;1,0>:ud   28:uw                 {A@1}
(W)     or (1|M0)                r118.1<1>:ud  r118.1<0;1,0>:ud  r118.2<0;1,0>:ud      {I@1}
(W)     shr (1|M0)               r118.0<1>:ud  r118.0<0;1,0>:ud  4:uw                  {I@2}
(W)     shl (1|M0)               r118.2<1>:ud  r118.1<0;1,0>:ud  28:uw                 {I@2}
(W)     shr (1|M0)               r118.1<1>:ud  r118.1<0;1,0>:ud  4:uw                  {I@1}
(W)     or (1|M0)                r118.0<1>:ud  r118.0<0;1,0>:ud  r118.2<0;1,0>:ud      {I@2}
(W)     shl (1|M0)               r118.2<1>:ud  r98.0<0;1,0>:ud   28:uw                 {A@1}
(W)     or (1|M0)                r118.1<1>:ud  r118.1<0;1,0>:ud  r118.2<0;1,0>:ud      {I@1}
// The next pair of states.
(W)     mov (16|M0)              r32.0<1>:ud   r36.0<1;1,0>:ud                         {A@1}
(W)     mov (16|M0)              r34.0<1>:ud   r38.0<1;1,0>:ud
(W)     mov (16|M0)              r36.0<1>:ud   r40.0<1;1,0>:ud                         {I@2}
(W)     mov (16|M0)              r38.0<1>:ud   r42.0<1;1,0>:ud                         {I@2}
(W)     mov (16|M0)              r40.0<1>:ud   r44.0<1;1,0>:ud                         {I@2}
(W)     mov (16|M0)              r42.0<1>:ud   r46.0<1;1,0>:ud                         {I@2}
(W)     mov (16|M0)              r44.0<1>:ud   r48.0<1;1,0>:ud                         {I@2}
(W)     mov (16|M0)              r46.0<1>:ud   r50.0<1;1,0>:ud                         {I@2}
(W)     mov (16|M0)              r48.0<1>:ud   r52.0<1;1,0>:ud                         {I@2}
(W)     mov (16|M0)              r50.0<1>:ud   r54.0<1;1,0>:ud                         {I@2}
(W)     mov (16|M0)              r52.0<1>:ud   r56.0<1;1,0>:ud                         {I@2}
(W)     mov (16|M0)              r54.0<1>:ud   r58.0<1;1,0>:ud                         {I@2}
(W)     mov (16|M0)              r56.0<1>:ud   r60.0<1;1,0>:ud                         {I@2}
(W)     mov (16|M0)              r58.0<1>:ud   r62.0<1;1,0>:ud                         {I@2}
(W)     add (1|M0)               r7.2<1>:ud    r7.2<0;1,0>:ud    1:uw
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r7.2<0;1,0>:ud    8:uw                  {I@1}
(W&f0.0) jmpi                                 LStates
// This row's ids, confidences and picks into SLM: ids at 64 t, confidences at 512 + 64 t, picks at 1024 + 8 t.
(W)     shl (1|M0)               r123.0<1>:ud  r7.1<0;1,0>:ud    6:uw                  {A@1}
(W)     shl (1|M0)               r125.0<1>:ud  r7.1<0;1,0>:ud    3:uw
(W)     add (1|M0)               r124.0<1>:ud  r123.0<0;1,0>:ud  512:uw                {I@2}
(W)     add (1|M0)               r125.0<1>:ud  r125.0<0;1,0>:ud  1024:uw               {I@2}
(W)     send.slm (1|M0)          null     r123    r10:2   0x0            0x0200D504           {A@1,$4} // store.slm.d32x16t.a32
(W)     send.slm (1|M0)          null     r124    r116:2  0x0            0x0200D504           {A@1,$5} // store.slm.d32x16t.a32
(W)     send.slm (1|M0)          null     r125    r118:1  0x0            0x02009504           {A@1,$6} // store.slm.d32x2t.a32
(W)     send.slm (1|M0)          r126     r0      null:0  0x0            0x0210001F           {A@1,$7} // fence.slm.none.group
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     mov (2|M0)               r127.10<1>:ub r0.11<0;1,0>:ub                         {I@1}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000004           {A@1} // signal barrier
(W)     sync.bar                             null
// The walk: r40-41 the picks of rows 0-7 (lo, hi); r44.p the state before row p, so r44.(p + 1) its pick.
(W)     mov (1|M0)               r125.0<1>:ud  1024:uw
(W)     send.slm (1|M0)          r40      r125    null:0  0x0            0x0220D500           {A@1,$4} // load.slm.d32x16t.a32
(W)     mov (1|M0)               r44.0<1>:ud   0x0:ud
        sync.nop                             null                             {Compacted,$4.dst}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r44.0<0;1,0>:ud   8:uw                  {A@1}
(W)     shl (1|M0)               r43.0<1>:ud   r44.0<0;1,0>:ud   2:uw
(f0.0)  sel (1|M0)               r43.1<1>:ud   r40.0<0;1,0>:ud   r40.1<0;1,0>:ud       {A@1}
(W)     shr (1|M0)               r43.2<1>:ud   r43.1<0;1,0>:ud   r43.0<0;1,0>:ud       {I@1}
(W)     and (1|M0)               r44.1<1>:ud   r43.2<0;1,0>:ud   0xF:uw                {I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r44.1<0;1,0>:ud   8:uw                  {I@1}
(W)     shl (1|M0)               r43.0<1>:ud   r44.1<0;1,0>:ud   2:uw                  {I@2}
(f0.0)  sel (1|M0)               r43.1<1>:ud   r40.2<0;1,0>:ud   r40.3<0;1,0>:ud       {A@1}
(W)     shr (1|M0)               r43.2<1>:ud   r43.1<0;1,0>:ud   r43.0<0;1,0>:ud       {I@1}
(W)     and (1|M0)               r44.2<1>:ud   r43.2<0;1,0>:ud   0xF:uw                {I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r44.2<0;1,0>:ud   8:uw                  {I@1}
(W)     shl (1|M0)               r43.0<1>:ud   r44.2<0;1,0>:ud   2:uw                  {I@2}
(f0.0)  sel (1|M0)               r43.1<1>:ud   r40.4<0;1,0>:ud   r40.5<0;1,0>:ud       {A@1}
(W)     shr (1|M0)               r43.2<1>:ud   r43.1<0;1,0>:ud   r43.0<0;1,0>:ud       {I@1}
(W)     and (1|M0)               r44.3<1>:ud   r43.2<0;1,0>:ud   0xF:uw                {I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r44.3<0;1,0>:ud   8:uw                  {I@1}
(W)     shl (1|M0)               r43.0<1>:ud   r44.3<0;1,0>:ud   2:uw                  {I@2}
(f0.0)  sel (1|M0)               r43.1<1>:ud   r40.6<0;1,0>:ud   r40.7<0;1,0>:ud       {A@1}
(W)     shr (1|M0)               r43.2<1>:ud   r43.1<0;1,0>:ud   r43.0<0;1,0>:ud       {I@1}
(W)     and (1|M0)               r44.4<1>:ud   r43.2<0;1,0>:ud   0xF:uw                {I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r44.4<0;1,0>:ud   8:uw                  {I@1}
(W)     shl (1|M0)               r43.0<1>:ud   r44.4<0;1,0>:ud   2:uw                  {I@2}
(f0.0)  sel (1|M0)               r43.1<1>:ud   r41.0<0;1,0>:ud   r41.1<0;1,0>:ud       {A@1}
(W)     shr (1|M0)               r43.2<1>:ud   r43.1<0;1,0>:ud   r43.0<0;1,0>:ud       {I@1}
(W)     and (1|M0)               r44.5<1>:ud   r43.2<0;1,0>:ud   0xF:uw                {I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r44.5<0;1,0>:ud   8:uw                  {I@1}
(W)     shl (1|M0)               r43.0<1>:ud   r44.5<0;1,0>:ud   2:uw                  {I@2}
(f0.0)  sel (1|M0)               r43.1<1>:ud   r41.2<0;1,0>:ud   r41.3<0;1,0>:ud       {A@1}
(W)     shr (1|M0)               r43.2<1>:ud   r43.1<0;1,0>:ud   r43.0<0;1,0>:ud       {I@1}
(W)     and (1|M0)               r44.6<1>:ud   r43.2<0;1,0>:ud   0xF:uw                {I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r44.6<0;1,0>:ud   8:uw                  {I@1}
(W)     shl (1|M0)               r43.0<1>:ud   r44.6<0;1,0>:ud   2:uw                  {I@2}
(f0.0)  sel (1|M0)               r43.1<1>:ud   r41.4<0;1,0>:ud   r41.5<0;1,0>:ud       {A@1}
(W)     shr (1|M0)               r43.2<1>:ud   r43.1<0;1,0>:ud   r43.0<0;1,0>:ud       {I@1}
(W)     and (1|M0)               r44.7<1>:ud   r43.2<0;1,0>:ud   0xF:uw                {I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r44.7<0;1,0>:ud   8:uw                  {I@1}
(W)     shl (1|M0)               r43.0<1>:ud   r44.7<0;1,0>:ud   2:uw                  {I@2}
(f0.0)  sel (1|M0)               r43.1<1>:ud   r41.6<0;1,0>:ud   r41.7<0;1,0>:ud       {A@1}
(W)     shr (1|M0)               r43.2<1>:ud   r43.1<0;1,0>:ud   r43.0<0;1,0>:ud       {I@1}
(W)     and (1|M0)               r45.0<1>:ud   r43.2<0;1,0>:ud   0xF:uw                {I@1}
// Lanes 0-7: the confidence of row p under its state; lanes 8-15: its pick's id.
(W)     mov (8|M0)               r46.0<1>:ud   r44.0<1;1,0>:ud                         {I@2}
(W)     mov (8|M0)               r47.0<1>:ud   r44.1<1;1,0>:ud                         {I@2}
(W)     mov (8|M0)               r50.0<1>:ud   r24.0<1;1,0>:uw                         {A@1}
(W)     shl (8|M0)               r46.0<1>:ud   r46.0<1;1,0>:ud   2:uw                  {I@3}
(W)     shl (8|M0)               r47.0<1>:ud   r47.0<1;1,0>:ud   2:uw                  {I@3}
(W)     shl (8|M0)               r51.0<1>:ud   r50.0<1;1,0>:ud   6:uw                  {I@3}
(W)     add (8|M0)               r48.0<1>:ud   r46.0<1;1,0>:ud   r51.0<1;1,0>:ud       {I@1}
(W)     add (8|M0)               r49.0<1>:ud   r47.0<1;1,0>:ud   r51.0<1;1,0>:ud       {I@2}
(W)     add (8|M0)               r48.0<1>:ud   r48.0<1;1,0>:ud   512:uw                {I@2}
(W)     send.slm (16|M0)         r52      r48     null:0  0x0            0x04200500           {A@1,$5} // load.slm.d32.a32
// out_ids[p] and out_conf[p] for p < rows, from thread 0.
(W)     shl (1|M0)               r43.0<1>:ud   r7.3<0;1,0>:ud    r6.2<0;1,0>:ud
(W)     add (1|M0)               r43.0<1>:ud   r43.0<0;1,0>:ud   -1:w                  {I@1}
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r7.1<0;1,0>:ud    0:uw
(W&f0.0) mov (1|M0)              r43.0<1>:ud   0x0:ud                                  {A@1}
(W)     shl (8|M0)               r55.0<1>:ud   r50.0<1;1,0>:ud   2:uw
(W)     addc (8|M0)              r56.0<1>:ud   r5.4<0;1,0>:ud    r55.0<1;1,0>:ud       {AccWrEn,I@1}
(W)     mov (8|M0)               r57.0<1>:ud   acc0.0<1;1,0>:ud                        {I@1}
(W)     addc (8|M0)              r62.0<1>:ud   r5.6<0;1,0>:ud    r55.0<1;1,0>:ud       {AccWrEn,I@3}
(W)     mov (8|M0)               r63.0<1>:ud   acc0.0<1;1,0>:ud                        {I@1}
(W)     add (8|M0)               r57.0<1>:ud   r57.0<1;1,0>:ud   r5.5<0;1,0>:ud        {I@3}
(W)     add (8|M0)               r63.0<1>:ud   r63.0<1;1,0>:ud   r5.7<0;1,0>:ud        {I@2}
// Qword addresses, the low halves in the even words.
(W)     mov (8|M0)               r58.0<2>:ud   r56.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r60.0<2>:ud   r62.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r58.1<2>:ud   r57.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r60.1<2>:ud   r63.0<1;1,0>:ud                         {A@1}
(W)     mov (1|M0)               f1.0<1>:uw    r43.0<0;1,0>:uw                         {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
(W&f1.0) send.ugm (8|M0)         null     r58     r53:1   0x0            0x04000584           {A@1,$8} // store.ugm.d32.a64
(W&f1.0) send.ugm (8|M0)         null     r60     r52:1   0x0            0x04000584           {A@1,$9} // store.ugm.d32.a64
        sync.allwr                           ($8,$9)
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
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
        illegal
