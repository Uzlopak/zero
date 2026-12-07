// dense_q5k_m(x, weights, y, z, k, n, split, m): dense_q5k over m <= 2 tokens (the verify trunk). Each block is
// decoded once and multiplied into both tokens' sums with dense_q5k's own expressions in its order, so each
// token's result is bit-identical to dense_q5k on it alone. Rows below split go to y (m rows of split), the rest
// to z (m rows of n - split): the delta net's projection and its gate from one pass over the matrix.
// SIMD8, the native width: one row per subgroup, sixteen per group of 128, one 176-byte, 256-weight block per
// loop step (layout as dense_q5k: d and dmin, 12 bytes of packed 6-bit scales and minimums, fifth bits at 16,
// nibbles at 48). Source of truth (bootstrapped from ../dense_q5k_m.cl); stateless 64-bit addressing.
// Registers: r103 thread payload; arguments x r1.0-1 (copy r104.2-3), weights r1.2-3, y r1.4-5, z r1.6-7, k r2.0,
// n r2.1, split r2.2, m r2.3. row r104.0; blocks = k / 256 r104.1; b r105.4; the block address r105.5 (low) and
// r104.4 (high); 4 * lane r109; (m > 1) * k + 4 * lane r110/r111 (the second token's index, its own row when
// m == 1); the per-lane sums r107 (token 0) and r108 (token 1); the constants 16, 15 and 48 in r104.5-7.
L0:
// Prologue: the arguments by an oword block read.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r103.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// row = group * 16 + subgroup; rows past n leave at once.
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.4<1>:d     r103.1<0;1,0>:d   4:w               {A@1}
(W)     add (1|M0)               r104.0<1>:d   r103.8<0;1,0>:ub  r2.4<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r104.0<0;1,0>:ud  r2.1<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L6520                  L6520                
L176:
// blocks = k >> 8; block = weights + row * blocks * 176 (64-bit); no blocks: the sums stay 0.
(W)     shr (1|M0)               r104.1<1>:ud  r2.0<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r105.0<1>:w   0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r104.0<0;1,0>:ud  r104.2<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r104.0<0;1,0>:ud  r104.1<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r104.1<0;1,0>:d   0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r7.0<1>:d     r4.0<0;1,0>:d     0xB0:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0xB0:uw              {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x1:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@3}
(W)     addc (1|M0)              r106.0<1>:ud  r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r104.2<1>:d   r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r104.3<1>:d   r1.1<0;1,0>:d                   
(W)     add3 (1|M0)              r104.4<1>:ud  r9.0<0;0>:ud      r8.0<0;0>:ud      r1.3<0>:ud       {I@2}
(~f0.1) goto (8|M0)                          L472                  L472                
L432:
        mov (8|M0)               r107.0<1>:ud  0x0:ud                             
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L472                  L5816                
L472:
        join (8|M0)                          L5816                                
L488:
// Loop set-up: the second token's offset (m > 1) * k, 4 * lane, the constants, b = 0, the sums = 0.
(W)     cmp (1|M0)    (gt)f0.1   r2.4<1>:ud    r2.3<0;1,0>:ud    0x1:uw             
        shl (8|M0)               r4.0<1>:w     r105.0<1;1,0>:w   2:w              
(W)     mov (1|M0)               r104.5<1>:d   16:w                              
        mov (8|M0)               r109.0<1>:d   r4.0<1;1,0>:uw                   {I@2}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r104.6<1>:d   15:w                              
        addc (8|M0)              r110.0<1>:ud  r3.0<0;1,0>:ud    r109.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r104.7<1>:d   48:w                              
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r105.4<1>:d   0:w                              
(W)     mov (1|M0)               r105.5<1>:d   r106.0<0;1,0>:d                 
        mov (8|M0)               r111.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
// Per block b: the activation addresses of both tokens, x + (b * 256 + 4 * lane) * 4 and the second token's.
L656:
(W)     shl (1|M0)               r2.4<1>:d     r105.4<0;1,0>:d   8:w               {I@3}
(W)     mov (1|M0)               r50.0<2>:d    r105.5<0;1,0>:d                  {I@3}
        addc (8|M0)              r3.0<1>:ud    r109.0<1;1,0>:ud  r2.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r50.1<2>:d    r104.4<0;1,0>:d                 
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    r104.2<0;1,0>:ud {AccWrEn,Compacted,I@3}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
// load.ugm.d32x4t: the block's first 16 bytes, the same for every lane: d and dmin (half) in r52.0, the packed
// 6-bit scales and minimums in r52.1-3.
(W)     send.ugm (1|M0)          r52      r50     null:0  0x0            0x0210B580           {$1} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r5.0<1;0>:ud      r104.3<0>:ud     {I@1}
        addc (8|M0)              r8.0<1>:ud    r110.0<1;1,0>:ud  r2.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r57.0<2>:d    r6.0<1;1,0>:d                   
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r111.0<1;1,0>:ud
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@3}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@3}
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r104.2<0;1,0>:ud {AccWrEn,Compacted,I@3}
        or (8|M0)                r9.0<1>:d     r9.0<1;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r57.1<2>:d    r7.0<1;1,0>:d                   
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r104.3<0>:ud     {I@2}
        addc (8|M0)              r13.0<1>:ud   r6.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r59.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r11.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r59.1<2>:d    r12.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r6.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
// load.ugm.d32x4 (sixteen, one per sub-block j and token): xs[t][j], floats b * 256 + 32j + 4 * lane .. + 3 of
// each token's x, all issued before the decoding so the loads overlap it. The addresses are 128 bytes apart.
        send.ugm (8|M0)          r61      r57     null:0  0x0            0x04403580           {$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r11.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r65      r59     null:0  0x0            0x04403580           {A@5,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r6.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        add (8|M0)               r69.1<2>:ud   r14.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r23.0<1>:ud   r11.0<1;1,0>:ud   0x180:ud              {AccWrEn,Compacted}
        add (8|M0)               r71.1<2>:ud   r16.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r25.0<1>:ud   r6.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r69.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r27.0<1>:ud   r11.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r71.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r29.0<1>:ud   r6.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r73      r69     null:0  0x0            0x04403580           {A@6,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r31.0<1>:ud   r11.0<1;1,0>:ud   0x280:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r77      r71     null:0  0x0            0x04403580           {A@5,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r33.0<1>:ud   r6.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        add (8|M0)               r81.1<2>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r35.0<1>:ud   r11.0<1;1,0>:ud   0x300:ud              {AccWrEn,Compacted}
        add (8|M0)               r83.1<2>:ud   r20.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r37.0<1>:ud   r6.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        mov (8|M0)               r81.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r39.0<1>:ud   r11.0<1;1,0>:ud   0x380:ud              {AccWrEn,Compacted}
        mov (8|M0)               r83.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r41.0<1>:ud   r105.5<0;1,0>:ud  0x30:ud              {AccWrEn}
        send.ugm (8|M0)          r85      r81     null:0  0x0            0x04403580           {A@6,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r42.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r43.0<1>:ud   r105.5<0;1,0>:ud  0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r46.0<2>:f    r41.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r44.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r45.0<2>:f    r43.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r45.1<2>:ud   r44.0<0;1,0>:ud   r104.4<0;1,0>:ud {I@1}
(W)     add (1|M0)               r46.1<2>:ud   r42.0<0;1,0>:ud   r104.4<0;1,0>:ud
(W)     mov (2|M0)               r47.0<1>:f    r45.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (2|M0)               r51.0<1>:f    r46.0<1;1,0>:f                   {Compacted,I@1}
// load.ugm.d32x8t: the 32 fifth-bit bytes as eight words (r48): lane l takes word l (bytes 4l..4l+3, bit j of
// byte i the fifth bit of value 4l + i of sub-block j). load.ugm.d32x32t: the 128 nibble bytes, r53-r56: lane l
// takes word 8p + l of r53 + p, bytes 4l..4l+3 of the 32 for sub-blocks 2p (low nibbles) and 2p + 1 (high).
(W)     send.ugm (1|M0)          r48      r47     null:0  0x0            0x0210C580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     send.ugm (1|M0)          r53      r51     null:0  0x0            0x0240E580           {A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        send.ugm (8|M0)          r89      r83     null:0  0x0            0x04403580           {$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r93.1<2>:ud   r22.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r95.1<2>:ud   r24.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r93.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r95.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (8|M0)          r97      r93     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r3       r95     null:0  0x0            0x04403580           {A@1,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r8.1<2>:ud    r26.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r10.1<2>:ud   r28.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r8.0<2>:d     r25.0<1;1,0>:d                  
        mov (8|M0)               r10.0<2>:d    r27.0<1;1,0>:d                  
        send.ugm (8|M0)          r13      r8      null:0  0x0            0x04403580           {A@2,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r17      r10     null:0  0x0            0x04403580           {A@1,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r21.1<2>:ud   r30.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r23.1<2>:ud   r32.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r21.0<2>:d    r29.0<1;1,0>:d                  
        mov (8|M0)               r23.0<2>:d    r31.0<1;1,0>:d                  
        send.ugm (8|M0)          r25      r21     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r29      r23     null:0  0x0            0x04403580           {A@1,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r43.1<2>:ud   r36.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r41.1<2>:ud   r34.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r43.0<2>:d    r35.0<1;1,0>:d                  
        mov (8|M0)               r41.0<2>:d    r33.0<1;1,0>:d                  
        send.ugm (8|M0)          r69      r43     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r57      r41     null:0  0x0            0x04403580           {A@1,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r81.1<2>:ud   r38.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted,$6.src}
        add (8|M0)               r83.1<2>:ud   r40.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted,$9.src}
        mov (8|M0)               r81.0<2>:d    r37.0<1;1,0>:d                  
        mov (8|M0)               r83.0<2>:d    r39.0<1;1,0>:d                  
        send.ugm (8|M0)          r93      r81     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r7       r83     null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Scalar, once per block for all lanes: the eight sub-blocks' 6-bit scales and minimums (j < 4 from bytes j and
// j + 4; later ones add two high bits from earlier bytes), converted and multiplied into d * scale and
// -dmin * minimum. Per lane, interleaved: the four nibbles of each sub-block (shift, and 15) and the fifth bit as
// 16 (shift, and 16), joined by bfn (s0 & 15 | s1) and converted to float; values = q * (d * scale) - dmin *
// minimum (mad); then dot(values, xs[t][j]) folded into each token's partial sums (mad), sub-block by sub-block.
        sync.nop                             null                             {Compacted,$14.src}
(W)     and (2|M0)               r21.0<1>:d    r52.1<1;1,0>:d    63:w               {Compacted,$1.dst}
(W)     shr (1|M0)               r23.0<1>:ud   r52.1<0;1,0>:ud   8:w               {$15.src}
(W)     shr (1|M0)               r24.0<1>:ud   r52.2<0;1,0>:ud   8:w              
(W)     shr (1|M0)               r45.0<1>:ud   r52.2<0;1,0>:ud   16:w              
(W)     shr (1|M0)               r44.0<1>:ud   r52.1<0;1,0>:ud   16:w               {$0.src}
(W)     mov (1|M0)               r37.0<1>:f    r52.0<0;1,0>:hf                 
(W)     mov (1|M0)               r39.0<1>:f    r52.1<0;1,0>:hf                 
(W)     mov (1|M0)               r36.0<1>:f    r21.0<0;1,0>:ud                  {Compacted,I@5}
(W)     mov (1|M0)               r38.0<1>:f    r21.1<0;1,0>:ud                  {Compacted}
(W)     and (1|M0)               r40.0<1>:d    r23.0<0;1,0>:d    63:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$1.src}
(W)     and (1|M0)               r41.0<1>:d    r24.0<0;1,0>:d    63:w               {Compacted,I@4}
(W)     and (1|M0)               r21.0<1>:d    r45.0<0;1,0>:d    63:w               {Compacted,A@2}
(W)     mul (1|M0)               r52.4<1>:f    r37.0<0;1,0>:f    r36.0<0;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mul (1|M0)               r81.0<1>:f    r39.0<0;1,0>:f    -r38.0<0;1,0>:f  {Compacted,F@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r84.0<1>:f    r40.0<0;1,0>:ud                  {Compacted,I@3}
(W)     mov (1|M0)               r101.0<1>:f   r41.0<0;1,0>:ud                  {Compacted,I@2}
(W)     shr (1|M0)               r24.0<1>:ud   r52.1<0;1,0>:ud   24:w              
        sync.nop                             null                             {Compacted,$13.src}
        shr (8|M0)               r11.0<1>:ud   r48.0<1;1,0>:ud   20:w               {$7.dst}
        shr (8|M0)               r22.0<1>:ud   r48.0<1;1,0>:ud   12:w              
        shr (8|M0)               acc0.0<1>:ud  r53.0<1;1,0>:ud   24:w               {$8.dst}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted,I@3}
        shr (8|M0)               r35.0<1>:ud   r48.0<1;1,0>:ud   4:w              
        shr (8|M0)               r42.0<1>:ud   r48.0<1;1,0>:ud   13:w              
        shr (8|M0)               r43.0<1>:ud   r48.0<1;1,0>:ud   21:w              
        shr (8|M0)               r46.0<1>:ud   r48.0<1;1,0>:ud   22:w              
        shr (8|M0)               r33.0<1>:ud   r53.0<1;1,0>:ud   16:w              
        shr (8|M0)               acc2.0<1>:ud  r53.0<1;1,0>:ud   28:w              
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r11.0<1>:ud   acc0.0<1;0>:ud    r104.6<0;0>:ud    r11.0<1>:ud      {I@7} // s0&s1|s2
        shl (8|M0)               r50.0<1>:d    r48.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               r82.0<1>:ud   r48.0<1;1,0>:ud   5:w              
        shr (8|M0)               r23.0<1>:ud   r48.0<1;1,0>:ud   14:w              
        shr (8|M0)               acc0.0<1>:ud  r53.0<1;1,0>:ud   8:w              
        shr (8|M0)               r49.0<1>:ud   r53.0<1;1,0>:ud   20:w              
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xEA (8|M0)          r83.0<1>:ud   acc2.0<1;0>:ud    r43.0<1;0>:ud     r104.5<0>:ud     // s0|s1&s2
        bfn.0xF8 (8|M0)          r22.0<1>:ud   r33.0<1;0>:ud     r104.6<0;0>:ud    r22.0<1>:ud      {I@7} // s0&s1|s2
(W)     and (1|M0)               r12.0<1>:d    r44.0<0;1,0>:d    63:w               {Compacted}
        mov (8|M0)               r51.0<1>:f    r11.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r54.0<1;1,0>:ud   24:w              
(W)     mov (1|M0)               r52.5<1>:f    r21.0<0;1,0>:ud                  {Compacted}
        shl (8|M0)               r40.0<1>:d    r48.0<1;1,0>:d    3:w               {Compacted,F@4}
        shr (8|M0)               r45.0<1>:ud   r54.0<1;1,0>:ud   16:w              
        and (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xF8 (8|M0)          r35.0<1>:ud   acc0.0<1;0>:ud    r104.6<0;0>:ud    r35.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r42.0<1>:ud   r49.0<1;0>:ud     r104.6<0;0>:ud    r42.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r34.0<1>:ud   r53.0<1;1,0>:ud   12:w              
(W)     mul (1|M0)               r43.0<1>:f    r37.0<0;1,0>:f    r84.0<0;1,0>:f   {Compacted}
(W)     shr (1|M0)               r33.0<1>:ud   r52.2<0;1,0>:ud   24:w              
        mov (8|M0)               r41.0<1>:f    r83.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r36.0<1>:f    r22.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r44.0<1>:f    r39.0<0;1,0>:f    -r101.0<0;1,0>:f {Compacted,A@6}
        mad (8|M0)               acc0.0<1>:f   r81.0<0;0>:f      r51.0<1;0>:f      r52.4<0>:f       {Compacted,A@4}
        bfn.0xF8 (8|M0)          r46.0<1>:ud   acc2.0<1;0>:ud    r104.6<0;0>:ud    r46.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r49.0<1>:ud   r48.0<1;1,0>:ud   6:w              
(W)     mov (1|M0)               r51.0<1>:f    r12.0<0;1,0>:ud                  {Compacted}
(W)     and (1|M0)               r81.1<1>:d    r24.0<0;1,0>:d    63:w               {Compacted}
(W)     mul (1|M0)               r43.1<1>:f    r39.0<0;1,0>:f    -r52.5<0;1,0>:f  {F@7}
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xF8 (8|M0)          r50.0<1>:ud   r53.0<1;0>:ud     r104.6<0;0>:ud    r50.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r47.0<1>:ud   r54.0<1;1,0>:ud   28:w              
        bfn.0xF8 (8|M0)          r23.0<1>:ud   r45.0<1;0>:ud     r104.6<0;0>:ud    r23.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r84.0<1>:ud   r48.0<1;1,0>:ud   15:w               {F@7}
        bfn.0xF8 (8|M0)          r82.0<1>:ud   r34.0<1;0>:ud     r104.6<0;0>:ud    r82.0<1>:ud      {I@7} // s0&s1|s2
(W)     and (1|M0)               r83.0<1>:d    r33.0<0;1,0>:d    63:w               {Compacted,A@6}
        shr (8|M0)               r101.0<1>:ud  r48.0<1;1,0>:ud   23:w               {F@4}
        mad (8|M0)               acc1.0<1>:f   r81.0<0;0>:f      r36.0<1;0>:f      r52.4<0>:f       {Compacted}
        shr (8|M0)               r11.0<1>:ud   r53.0<1;1,0>:ud   4:w              
        mul (8|M0)               r22.0<1>:f    acc0.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted,$2.dst}
        mov (8|M0)               r12.0<1>:f    r35.0<1;1,0>:ud                  {Compacted}
        and (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    16:w               {Compacted,I@7}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   r68.0<1;1,0>:f   {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   r44.0<0;0>:f      r41.0<1;0>:f      r43.0<0>:f       {Compacted}
        mov (8|M0)               r33.0<1>:f    r42.0<1;1,0>:ud                  {Compacted,I@4}
        shr (8|M0)               acc2.0<1>:ud  r54.0<1;1,0>:ud   8:w              
        shl (8|M0)               r38.0<1>:d    r48.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r41.0<1>:f    r46.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r42.0<1>:f    r37.0<0;1,0>:f    r51.0<0;1,0>:f   {Compacted,F@7}
        shr (8|M0)               r45.0<1>:ud   r48.0<1;1,0>:ud   7:w              
        and (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    16:w               {Compacted}
        shr (8|M0)               r36.0<1>:ud   r54.0<1;1,0>:ud   20:w               {F@7}
        bfn.0xF8 (8|M0)          r40.0<1>:ud   r11.0<1;0>:ud     r104.6<0;0>:ud    r40.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r49.0<1>:ud   acc2.0<1;0>:ud    r104.6<0;0>:ud    r49.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xEA (8|M0)          r46.0<1>:ud   r47.0<1;0>:ud     r101.0<1;0>:ud    r104.5<0>:ud     {F@2} // s0|s1&s2
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     mov (1|M0)               r51.0<1>:f    r83.0<0;1,0>:ud                  {Compacted}
        mad (8|M0)               r102.0<1>:f   r43.1<0;0>:f      r41.0<1;0>:f      r42.0<0>:f       {Compacted,F@2}
(W)     mov (1|M0)               r47.0<1>:f    r81.1<0;1,0>:ud                  {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   r81.0<0;0>:f      r12.0<1;0>:f      r52.4<0>:f       {Compacted}
        mov (8|M0)               r83.0<1>:f    r50.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r12.0<1>:f    r22.0<1;0>:f      acc1.0<1;0>:f     r63.0<1>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r24.0<1;0>:f      acc1.0<1;0>:f     r67.0<1>:f       {Compacted}
        mov (8|M0)               r22.0<1>:f    r82.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               acc1.0<1>:f   r44.0<0;0>:f      r33.0<1;0>:f      r43.0<0>:f       {Compacted}
        mov (8|M0)               r82.0<1>:f    r23.0<1;1,0>:ud                  {Compacted}
        mul (8|M0)               r33.0<1>:f    acc0.0<1;1,0>:f   r76.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r34.0<1>:f    acc0.0<1;1,0>:f   r80.0<1;1,0>:f   {Compacted,$5.dst}
        and (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r11.0<1>:d    r48.0<1;1,0>:d    1:w               {Compacted}
        bfn.0xF8 (8|M0)          r84.0<1>:ud   r36.0<1;0>:ud     r104.6<0;0>:ud    r84.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r38.0<1>:ud   r54.0<1;0>:ud     r104.6<0;0>:ud    r38.0<1>:ud      {I@4} // s0&s1|s2
(W)     mul (1|M0)               r35.0<1>:f    r37.0<0;1,0>:f    r47.0<0;1,0>:f   {Compacted,F@7}
        shr (8|M0)               r50.0<1>:ud   r54.0<1;1,0>:ud   12:w               {F@7}
        mad (8|M0)               acc0.0<1>:f   r81.0<0;0>:f      r83.0<1;0>:f      r52.4<0>:f       {Compacted}
        mov (8|M0)               r23.0<1>:f    r46.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r36.0<1>:f    r39.0<0;1,0>:f    -r51.0<0;1,0>:f  {Compacted,I@3}
        mad (8|M0)               acc2.0<1>:f   r44.0<0;0>:f      r22.0<1;0>:f      r43.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r46.0<1>:f    r12.0<1;0>:f      acc3.0<1;0>:f     r62.0<1>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r21.0<1;0>:f      acc3.0<1;0>:f     r66.0<1>:f       {Compacted}
        mov (8|M0)               r51.0<1>:f    r40.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               acc3.0<1>:f   r43.1<0;0>:f      r82.0<1;0>:f      r42.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r83.0<1>:f    r33.0<1;0>:f      acc1.0<1;0>:f     r75.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r101.0<1>:f   r34.0<1;0>:f      acc1.0<1;0>:f     r79.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r21.0<1>:f    r49.0<1;1,0>:ud                  {Compacted}
        mul (8|M0)               r24.0<1>:f    r102.0<1;1,0>:f   r88.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r33.0<1>:f    r102.0<1;1,0>:f   r92.0<1;1,0>:f   {Compacted,$9.dst}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xF8 (8|M0)          r45.0<1>:ud   r50.0<1;0>:ud     r104.6<0;0>:ud    r45.0<1>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               r12.0<1>:ud   r54.0<1;1,0>:ud   4:w               {F@7}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      acc0.0<1;0>:f     r61.0<1>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      acc0.0<1;0>:f     r65.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r44.0<0;0>:f      r51.0<1;0>:f      r43.0<0>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r43.1<0;0>:f      r21.0<1;0>:f      r42.0<0>:f       {Compacted,F@6}
        mad (8|M0)               r63.0<1>:f    r24.0<1;0>:f      acc3.0<1;0>:f     r87.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r64.0<1>:f    r33.0<1;0>:f      acc3.0<1;0>:f     r91.0<1>:f       {Compacted,F@6}
        mov (8|M0)               r61.0<1>:f    r38.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r50.0<1>:f    r83.0<1;0>:f      acc2.0<1;0>:f     r74.0<1>:f       {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   r101.0<1;0>:f     acc2.0<1;0>:f     r78.0<1>:f       {Compacted}
(W)     shr (1|M0)               r88.0<1>:ud   r52.2<0;1,0>:ud   2:w              
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r12.0<1;0>:ud     r104.6<0;0>:ud    r11.0<1>:ud      {I@2} // s0&s1|s2
(W)     shr (1|M0)               r87.0<1>:ud   r52.1<0;1,0>:ud   2:w               {F@5}
        mad (8|M0)               acc3.0<1>:f   r43.1<0;0>:f      r61.0<1;0>:f      r42.0<0>:f       {Compacted,F@3}
        mad (8|M0)               r73.0<1>:f    r50.0<1;0>:f      acc0.0<1;0>:f     r73.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r74.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r77.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r63.0<1;0>:f      acc1.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r64.0<1;0>:f      acc1.0<1;0>:f     r90.0<1>:f       {Compacted}
(W)     shr (1|M0)               r2.4<1>:ud    r52.2<0;1,0>:ud   10:w              
        mov (8|M0)               r34.0<1>:f    r84.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r92.0<1>:ud   r48.0<1;1,0>:ud   24:w              
        mov (8|M0)               r65.0<1>:f    r45.0<1;1,0>:ud                  {Compacted}
(W)     shr (1|M0)               r101.0<1>:ud  r52.1<0;1,0>:ud   10:w               {F@7}
(W)     and (1|M0)               r91.0<1>:d    r88.0<0;1,0>:d    48:w               {Compacted,I@6}
        mov (8|M0)               r78.0<1>:f    r11.0<1;1,0>:ud                  {Compacted,I@6}
(W)     shr (1|M0)               r90.0<1>:ud   r52.3<0;1,0>:ud   4:w               {F@4}
        mad (8|M0)               r82.0<1>:f    acc2.0<1;0>:f     acc3.0<1;0>:f     r85.0<1>:f      
        mad (8|M0)               r83.0<1>:f    acc1.0<1;0>:f     acc3.0<1;0>:f     r89.0<1>:f      
(W)     and (1|M0)               r89.0<1>:d    r87.0<0;1,0>:d    48:w               {Compacted,A@1}
        mad (8|M0)               acc3.0<1>:f   r36.0<0;0>:f      r23.0<1;0>:f      r35.0<0>:f       {Compacted}
        add (8|M0)               r67.0<1>:f    r107.0<1;1,0>:f   r46.0<1;1,0>:f   {Compacted}
        add (8|M0)               r68.0<1>:f    r108.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted}
        shr (8|M0)               r22.0<1>:ud   r48.0<1;1,0>:ud   16:w              
(W)     shr (1|M0)               r33.0<1>:ud   r52.3<0;1,0>:ud   12:w              
        mad (8|M0)               acc0.0<1>:f   r36.0<0;0>:f      r34.0<1;0>:f      r35.0<0>:f       {Compacted}
        and (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    16:w               {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   r36.0<0;0>:f      r65.0<1;0>:f      r35.0<0>:f       {Compacted}
(W)     and (1|M0)               r24.0<1>:d    r101.0<0;1,0>:d   48:w               {Compacted,I@7}
        shr (8|M0)               r11.0<1>:ud   r55.0<1;1,0>:ud   24:w              
        mad (8|M0)               r84.0<1>:f    r36.0<0;0>:f      r78.0<1;0>:f      r35.0<0>:f       {Compacted}
(W)     bfn.0xF8 (1|M0)          r21.0<1>:ud   r90.0<0;0>:ud     r104.6<0;0>:ud    r91.0<0>:ud      {I@7} // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r12.0<1>:ud   r52.3<0;0>:ud     r104.6<0;0>:ud    r89.0<0>:ud      {I@7} // s0&s1|s2
(W)     shr (1|M0)               r23.0<1>:ud   r52.3<0;1,0>:ud   8:w               {F@6}
(W)     and (1|M0)               r34.0<1>:d    r2.4<0;1,0>:d     48:w               {Compacted,F@3}
(W)     shr (1|M0)               r35.0<1>:ud   r52.1<0;1,0>:ud   18:w               {F@1}
(W)     shr (1|M0)               r36.0<1>:ud   r52.2<0;1,0>:ud   18:w              
(W)     shr (1|M0)               r52.4<1>:ud   r52.3<0;1,0>:ud   20:w              
        shr (8|M0)               r41.0<1>:ud   r55.0<1;1,0>:ud   28:w              
        shr (8|M0)               r38.0<1>:ud   r55.0<1;1,0>:ud   16:w              
        shr (8|M0)               r42.0<1>:ud   r48.0<1;1,0>:ud   8:w              
        shr (8|M0)               r49.0<1>:ud   r48.0<1;1,0>:ud   25:w              
(W)     shr (1|M0)               r50.0<1>:ud   r52.3<0;1,0>:ud   16:w              
        shr (8|M0)               r62.0<1>:ud   r48.0<1;1,0>:ud   26:w              
(W)     shr (1|M0)               r63.0<1>:ud   r52.1<0;1,0>:ud   26:w              
        add (8|M0)               acc1.0<1>:f   r67.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        shr (8|M0)               r47.0<1>:ud   r48.0<1;1,0>:ud   17:w              
        add (8|M0)               r81.0<1>:f    r68.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xF8 (8|M0)          r92.0<1>:ud   r11.0<1;0>:ud     r104.6<0;0>:ud    r92.0<1>:ud      // s0&s1|s2
(W)     mov (1|M0)               r44.0<1>:f    r21.0<0;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r43.0<1>:f    r12.0<0;1,0>:ud                  {Compacted}
(W)     bfn.0xF8 (1|M0)          r45.0<1>:ud   r23.0<0;0>:ud     r104.6<0;0>:ud    r24.0<0>:ud      // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r46.0<1>:ud   r33.0<0;0>:ud     r104.6<0;0>:ud    r34.0<0>:ud      // s0&s1|s2
(W)     and (1|M0)               r51.0<1>:d    r35.0<0;1,0>:d    48:w               {Compacted}
(W)     and (1|M0)               r61.0<1>:d    r36.0<0;1,0>:d    48:w               {Compacted}
        shr (8|M0)               r64.0<1>:ud   r55.0<1;1,0>:ud   8:w              
(W)     shr (1|M0)               r88.0<1>:ud   r52.3<0;1,0>:ud   28:w              
        shr (8|M0)               r65.0<1>:ud   r55.0<1;1,0>:ud   20:w              
        shr (8|M0)               r78.0<1>:ud   r56.0<1;1,0>:ud   24:w              
(W)     shr (1|M0)               r89.0<1>:ud   r52.2<0;1,0>:ud   26:w              
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xEA (8|M0)          r75.0<1>:ud   r41.0<1;0>:ud     r49.0<1;0>:ud     r104.5<0>:ud     // s0|s1&s2
        and (8|M0)               r62.0<1>:d    r62.0<1;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r87.0<1>:d    r63.0<0;1,0>:d    48:w               {Compacted}
        add (8|M0)               r85.0<1>:f    acc1.0<1;1,0>:f   r82.0<1;1,0>:f   {Compacted}
        shr (8|M0)               r74.0<1>:ud   r48.0<1;1,0>:ud   9:w               {F@4}
        and (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    16:w               {Compacted}
        add (8|M0)               r86.0<1>:f    r81.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted}
        bfn.0xF8 (8|M0)          r22.0<1>:ud   r38.0<1;0>:ud     r104.6<0;0>:ud    r22.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r67.0<1>:f    r92.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r73.0<1>:f    r39.0<0;1,0>:f    -r44.0<0;1,0>:f  {Compacted,F@5}
(W)     mul (1|M0)               r68.0<1>:f    r37.0<0;1,0>:f    r43.0<0;1,0>:f   {Compacted,F@5}
(W)     mov (1|M0)               r76.0<1>:f    r45.0<0;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r77.0<1>:f    r46.0<0;1,0>:ud                  {Compacted}
(W)     bfn.0xF8 (1|M0)          r80.0<1>:ud   r50.0<0;0>:ud     r104.6<0;0>:ud    r51.0<0>:ud      // s0&s1|s2
        shr (8|M0)               r82.0<1>:ud   r48.0<1;1,0>:ud   18:w               {F@7}
(W)     bfn.0xF8 (1|M0)          r81.0<1>:ud   r52.4<0;0>:ud     r104.6<0;0>:ud    r61.0<0>:ud      {F@6} // s0&s1|s2
(W)     shr (1|M0)               r83.0<1>:ud   r52.3<0;1,0>:ud   24:w              
        and (8|M0)               r101.0<1>:d   r48.0<1;1,0>:d    16:w               {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r100.0<1;1,0>:f  {Compacted,$10.dst}
        mul (8|M0)               r91.0<1>:f    acc3.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,$11.dst}
        shr (8|M0)               r21.0<1>:ud   r48.0<1;1,0>:ud   1:w              
        shr (8|M0)               r33.0<1>:ud   r56.0<1;1,0>:ud   16:w              
        shr (8|M0)               r34.0<1>:ud   r56.0<1;1,0>:ud   28:w              
        shr (8|M0)               r35.0<1>:ud   r48.0<1;1,0>:ud   10:w              
(W)     bfn.0xEA (1|M0)          r39.1<1>:ud   r88.0<0;0>:ud     r89.0<0;0>:ud     r104.7<0>:ud     // s0|s1&s2
        bfn.0xF8 (8|M0)          r42.0<1>:ud   r64.0<1;0>:ud     r104.6<0;0>:ud    r42.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r41.0<1>:ud   r48.0<1;1,0>:ud   27:w              
        bfn.0xF8 (8|M0)          r62.0<1>:ud   r78.0<1;0>:ud     r104.6<0;0>:ud    r62.0<1>:ud      // s0&s1|s2
        and (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xF8 (8|M0)          r47.0<1>:ud   r65.0<1;0>:ud     r104.6<0;0>:ud    r47.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r92.0<1>:ud   r55.0<1;1,0>:ud   12:w               {F@7}
        mov (8|M0)               r11.0<1>:f    r22.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               acc3.0<1>:f   r73.0<0;0>:f      r67.0<1;0>:f      r68.0<0>:f       {Compacted,F@6}
(W)     mul (1|M0)               r23.0<1>:f    r37.0<0;1,0>:f    r76.0<0;1,0>:f   {Compacted,F@6}
(W)     mul (1|M0)               r24.0<1>:f    r39.0<0;1,0>:f    -r77.0<0;1,0>:f  {Compacted,F@6}
(W)     mov (1|M0)               r36.0<1>:f    r80.0<0;1,0>:ud                  {Compacted}
        and (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    16:w               {Compacted}
(W)     mov (1|M0)               r37.1<1>:f    r81.0<0;1,0>:ud                  {Compacted}
(W)     bfn.0xF8 (1|M0)          r38.0<1>:ud   r83.0<0;0>:ud     r104.6<0;0>:ud    r87.0<0>:ud      // s0&s1|s2
        shr (8|M0)               r40.0<1>:ud   r48.0<1;1,0>:ud   19:w              
        mov (8|M0)               r22.0<1>:f    r75.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r63.0<1>:ud   r56.0<1;1,0>:ud   8:w              
        shr (8|M0)               r45.0<1>:ud   r55.0<1;1,0>:ud   4:w              
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r55.0<1;0>:ud     r104.6<0;0>:ud    r101.0<1>:ud     // s0&s1|s2
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r99.0<1>:f      
        mad (8|M0)               r44.0<1>:f    r91.0<1;0>:f      acc0.0<1;0>:f     r5.0<1>:f        {Compacted,F@7}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    16:w               {Compacted}
        shr (8|M0)               r64.0<1>:ud   r56.0<1;1,0>:ud   20:w              
        mov (8|M0)               r46.0<1>:f    r42.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r78.0<1>:f    r39.1<0;1,0>:ud                  {Compacted}
        shr (8|M0)               r65.0<1>:ud   r48.0<1;1,0>:ud   2:w              
        mov (8|M0)               r52.0<1>:f    r47.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r74.0<1>:ud   r92.0<1;0>:ud     r104.6<0;0>:ud    r74.0<1>:ud      {I@7} // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   r73.0<0;0>:f      r11.0<1;0>:f      r68.0<0>:f       {Compacted}
        mul (8|M0)               r50.0<1>:f    acc3.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r51.0<1>:f    acc3.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,$13.dst}
        bfn.0xEA (8|M0)          r76.0<1>:ud   r34.0<1;0>:ud     r41.0<1;0>:ud     r104.5<0>:ud     // s0|s1&s2
(W)     mul (1|M0)               r67.0<1>:f    r37.0<0;1,0>:f    r36.0<0;1,0>:f   {Compacted,F@7}
        bfn.0xF8 (8|M0)          r82.0<1>:ud   r33.0<1;0>:ud     r104.6<0;0>:ud    r82.0<1>:ud      // s0&s1|s2
(W)     mul (1|M0)               r68.1<1>:f    r39.0<0;1,0>:f    -r37.1<0;1,0>:f  {F@7}
(W)     mov (1|M0)               r77.0<1>:f    r38.0<0;1,0>:ud                  {Compacted}
        shr (8|M0)               r75.0<1>:ud   r48.0<1;1,0>:ud   11:w              
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r24.0<0;0>:f      r22.0<1;0>:f      r23.0<0>:f       {Compacted}
        mov (8|M0)               r66.0<1>:f    r62.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r83.0<1>:f    r101.0<1;1,0>:ud                 {Compacted,I@7}
        mad (8|M0)               r80.0<1>:f    acc1.0<1;0>:f     acc2.0<1;0>:f     r98.0<1>:f      
        mad (8|M0)               r81.0<1>:f    r44.0<1;0>:f      acc2.0<1;0>:f     r4.0<1>:f        {Compacted}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r45.0<1;0>:ud     r104.6<0;0>:ud    r21.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r35.0<1>:ud   r63.0<1;0>:ud     r104.6<0;0>:ud    r35.0<1>:ud      {I@7} // s0&s1|s2
        mad (8|M0)               acc2.0<1>:f   r73.0<0;0>:f      r46.0<1;0>:f      r68.0<0>:f       {Compacted}
        and (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    16:w               {Compacted,I@7}
        mad (8|M0)               r91.0<1>:f    r24.0<0;0>:f      r52.0<1;0>:f      r23.0<0>:f       {Compacted}
        mov (8|M0)               r90.0<1>:f    r74.0<1;1,0>:ud                  {Compacted,I@7}
        shr (8|M0)               r11.0<1>:ud   r56.0<1;1,0>:ud   12:w              
        mad (8|M0)               r88.0<1>:f    r50.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r51.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mov (8|M0)               r34.0<1>:f    r76.0<1;1,0>:ud                  {Compacted,I@7}
        shr (8|M0)               r33.0<1>:ud   r48.0<1;1,0>:ud   3:w              
        mov (8|M0)               r12.0<1>:f    r82.0<1;1,0>:ud                  {Compacted,I@7}
(W)     mul (1|M0)               r36.0<1>:f    r37.0<0;1,0>:f    r77.0<0;1,0>:f   {Compacted}
        and (8|M0)               r75.0<1>:d    r75.0<1;1,0>:d    16:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r40.0<1>:ud   r64.0<1;0>:ud     r104.6<0;0>:ud    r40.0<1>:ud      {I@7} // s0&s1|s2
        mul (8|M0)               r92.0<1>:f    acc3.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r101.0<1>:f   acc3.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   r68.1<0;0>:f      r66.0<1;0>:f      r67.0<0>:f       {Compacted}
(W)     mul (1|M0)               r37.0<1>:f    r39.0<0;1,0>:f    -r78.0<0;1,0>:f  {Compacted}
        mad (8|M0)               acc3.0<1>:f   r73.0<0;0>:f      r83.0<1;0>:f      r68.0<0>:f       {Compacted}
        mov (8|M0)               r44.0<1>:f    r21.0<1;1,0>:ud                  {Compacted,I@7}
        bfn.0xF8 (8|M0)          r65.0<1>:ud   r56.0<1;0>:ud     r104.6<0;0>:ud    r65.0<1>:ud      {I@5} // s0&s1|s2
        mad (8|M0)               r45.0<1>:f    r24.0<0;0>:f      r90.0<1;0>:f      r23.0<0>:f       {Compacted}
        mov (8|M0)               r49.0<1>:f    r35.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r42.0<1>:f    r88.0<1;0>:f      acc2.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r89.0<1;0>:f      acc2.0<1;0>:f     r18.0<1>:f       {Compacted}
        shr (8|M0)               r48.0<1>:ud   r56.0<1;1,0>:ud   4:w              
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    16:w               {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   r68.1<0;0>:f      r12.0<1;0>:f      r67.0<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r75.0<1>:ud   r11.0<1;0>:ud     r104.6<0;0>:ud    r75.0<1>:ud      {I@5} // s0&s1|s2
        mov (8|M0)               r53.0<1>:f    r40.0<1;1,0>:ud                  {Compacted,I@5}
        mad (8|M0)               r46.0<1>:f    r92.0<1;0>:f      r91.0<1;0>:f      r27.0<1>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r101.0<1;0>:f     r91.0<1;0>:f      r31.0<1>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r80.0<1;0>:f      r84.0<1;0>:f      r97.0<1>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r81.0<1;0>:f      r84.0<1;0>:f      r3.0<1>:f        {Compacted}
        mul (8|M0)               r51.0<1>:f    acc0.0<1;1,0>:f   r60.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r52.0<1>:f    acc0.0<1;1,0>:f   r72.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   r37.0<0;0>:f      r34.0<1;0>:f      r36.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r24.0<0;0>:f      r44.0<1;0>:f      r23.0<0>:f       {Compacted}
        mov (8|M0)               r73.0<1>:f    r65.0<1;1,0>:ud                  {Compacted,I@4}
        mad (8|M0)               r74.0<1>:f    r68.1<0;0>:f      r49.0<1;0>:f      r67.0<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r42.0<1;0>:f      acc3.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r43.0<1;0>:f      acc3.0<1;0>:f     r17.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r33.0<1>:ud   r48.0<1;0>:ud     r104.6<0;0>:ud    r33.0<1>:ud      {I@2} // s0&s1|s2
        mov (8|M0)               r78.0<1>:f    r75.0<1;1,0>:ud                  {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   r37.0<0;0>:f      r53.0<1;0>:f      r36.0<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r46.0<1;0>:f      r45.0<1;0>:f      r26.0<1>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r47.0<1;0>:f      r45.0<1;0>:f      r30.0<1>:f       {Compacted}
        add (8|M0)               r55.0<1>:f    r85.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               r56.0<1>:f    r86.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r76.0<1>:f    r51.0<1;0>:f      acc2.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r52.0<1;0>:f      acc2.0<1;0>:f     r71.0<1>:f       {Compacted}
        mul (8|M0)               r80.0<1>:f    acc0.0<1;1,0>:f   r96.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r81.0<1>:f    acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r105.4<1>:d   r105.4<0;1,0>:d   1:w              
        mov (8|M0)               r89.0<1>:f    r33.0<1;1,0>:ud                  {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   r37.0<0;0>:f      r78.0<1;0>:f      r36.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r84.0<1>:f    r64.0<1;0>:f      acc1.0<1;0>:f     r25.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r85.0<1>:f    r66.0<1;0>:f      acc1.0<1;0>:f     r29.0<1>:f       {Compacted,F@7}
        add (8|M0)               r82.0<1>:f    r55.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r86.0<1>:f    r68.1<0;0>:f      r73.0<1;0>:f      r67.0<0>:f       {Compacted}
        add (8|M0)               r83.0<1>:f    r56.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r87.0<1>:f    r76.0<1;0>:f      r74.0<1;0>:f      r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r88.0<1>:f    r77.0<1;0>:f      r74.0<1;0>:f      r70.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r91.0<1>:f    r80.0<1;0>:f      acc3.0<1;0>:f     r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r92.0<1>:f    r81.0<1;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted,F@7}
// b += 1; the next block address (block + 176 into r112, the carry added to the high dword r104.4); loop while
// b < blocks.
(W)     addc (1|M0)              r112.0<1>:ud  r105.5<0;1,0>:ud  0xB0:ud              {AccWrEn,F@7}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r105.4<0;1,0>:ud  r104.1<0;1,0>:ud {I@2}
        mad (8|M0)               acc3.0<1>:f   r37.0<0;0>:f      r89.0<1;0>:f      r36.0<0>:f       {Compacted}
        add (8|M0)               r97.0<1>:f    r82.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r98.0<1>:f    r83.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r99.0<1>:f    r87.0<1;0>:f      r86.0<1;0>:f      r57.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r100.0<1>:f   r88.0<1;0>:f      r86.0<1;0>:f      r69.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r91.0<1;0>:f      acc2.0<1;0>:f     r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r4.0<1>:f     r92.0<1;0>:f      acc2.0<1;0>:f     r8.0<1>:f        {Compacted,F@7}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (8|M0)               acc0.0<1>:f   r97.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               acc1.0<1>:f   r98.0<1;1,0>:f    r100.0<1;1,0>:f  {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   r3.0<1;0>:f       acc3.0<1;0>:f     r93.0<1>:f       {Compacted,F@4}
        mad (8|M0)               acc3.0<1>:f   r4.0<1;0>:f       acc3.0<1;0>:f     r7.0<1>:f        {Compacted,F@4}
(W)     add (1|M0)               r104.4<1>:ud  r13.0<0;1,0>:ud   r104.4<0;1,0>:ud
        add (8|M0)               r107.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r108.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L5816                  L5816                
L5784:
(W)     mov (1|M0)               r105.5<1>:d   r112.0<0;1,0>:d                 
(W)     jmpi                                 L656                                
L5816:
        join (8|M0)                          L6520                                
// Epilogue. Token 0: sub_group_reduce_add of r107 (halved in place to r114); the destination by row < split:
// y + row * 4 or z + (row - split) * 4 (r105.6-7), and the stride, split or n - split (r106.1). m == 0 stores
// nothing.
L5832:
(W)     shl (1|M0)               r2.4<1>:d     r104.0<0;1,0>:d   2:w               {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r104.0<0;1,0>:d   -r2.2<0;1,0>:d   {Compacted,F@3}
(W)     mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
(W)     cmp (8|M0)    (ne)f1.0   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     addc (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,A@2}
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@3}
        mov (8|M0)               r14.0<1>:f    r107.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (4|M0)               r15.0<1>:ud   r14.4<1;1,0>:ud                  {F@1}
(W)     shr (1|M0)               r3.0<1>:ud    r104.0<0;1,0>:ud  30:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r104.0<0;1,0>:ud  r2.2<0;1,0>:ud  
(W)     shr (1|M0)               r9.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:w     r105.0<1;1,0>:w   0:w              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r16.0<1>:f    r14.0<1;1,0>:f    r15.0<1;1,0>:f   {I@6}
(W)     add (1|M0)               r13.0<1>:d    r2.1<0;1,0>:d     -r2.2<0;1,0>:d  
(W)     add3 (1|M0)              r6.0<1>:ud    r5.0<0;0>:ud      r3.0<0;0>:ud      r1.5<0>:ud       {I@6}
(W)     add3 (1|M0)              r12.0<1>:ud   r11.0<0;0>:ud     r9.0<0;0>:ud      r1.7<0>:ud       {I@3}
(W)     add (1|M0)               r17.0<1>:f    r16.0<0;1,0>:f    r16.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r17.1<1>:f    r16.1<0;1,0>:f    r16.3<0;1,0>:f  
(W&f1.1) sel (1|M0)              r105.6<1>:d   r4.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.1) sel (1|M0)              r106.1<1>:d   r2.2<0;1,0>:d     r13.0<0;1,0>:d   {I@4}
(W&f1.1) sel (1|M0)              r105.7<1>:d   r6.0<0;1,0>:d     r12.0<0;1,0>:d   {I@3}
(W)     add (1|M0)               r114.0<1>:f   r17.0<0;1,0>:f    r17.1<0;1,0>:f   {Compacted,F@1}
(~f1.0) goto (8|M0)                          L6224                  L6224                
// store.ugm.d32x1t: lane 0 stores token 0's row.
L6176:
(W)     mov (1|M0)               r4.0<2>:d     r105.6<0;1,0>:d                  {I@4}
(W)     mov (1|M0)               r4.1<2>:d     r105.7<0;1,0>:d                  {I@3}
(W)     send.ugm (1|M0)          null     r4      r114:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6224:
        join (8|M0)                          L6520                                
// Token 1: the reduction of r108 (r116); stored only when m > 1, at the destination + stride * 4.
L6240:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r105.0<1;1,0>:w   0:w              
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
(W)     mov (1|M0)               r7.0<1>:uw    0x1:uw                             
        mov (8|M0)               r3.0<1>:f     r108.0<1;1,0>:f                  {Compacted}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r7.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (8|M0)               r9.0<1>:uw    r7.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
        and (8|M0)    (ne)f0.1   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@2}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r116.0<1>:f   r6.0<0;1,0>:f     r6.1<0;1,0>:f    {Compacted,F@1}
(~f0.1) goto (8|M0)                          L6520                  L6520                
L6424:
(W)     shl (1|M0)               r2.4<1>:d     r106.1<0;1,0>:d   2:w              
(W)     shr (1|M0)               r3.0<1>:ud    r106.1<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r105.6<0;1,0>:ud  r2.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
// store.ugm.d32x1t: lane 0 stores token 1's row.
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r105.7<0;0>:ud    r3.0<0>:ud       {A@1}
(W)     send.ugm (1|M0)          null     r6      r116:1  0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
// Exit: the thread ends.
L6520:
        join (8|M0)                          L6536                                
L6536:
(W)     mov (8|M0)               r127.0<1>:f   r103.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6560:
(W)     mov (16|M0)              null<1>:ud    0x1F24ABDE:ud                             
(W)     mov (16|M0)              null<1>:ud    0xBBC15126:ud                             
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
