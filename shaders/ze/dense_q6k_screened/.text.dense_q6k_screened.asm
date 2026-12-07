// dense_q6k_screened(x, weights, y, screen, best, k, n, margin): dense_q6k for the draft head's screened greedy
// choice. Row r is scored only when the 2-bit screen ranks it within margin of its best
// (screen[r] >= screen[best[0]] - margin); every other row's logit is -inf, as is every row's when best[0] < 0.
// A kept row runs dense_q6k's own code (the block loop below is dense_q6k's), so its logit equals the full
// head's. Native SIMD8, one row per subgroup, 16 per group of 128; stateless 64-bit addressing. Baseline
// ../dense_q6k_screened.cl. Lane l reads bytes 4l..4l+3 of each 32-byte stretch of the block itself (transposed
// loads: one message per stretch for the subgroup), so nothing is shuffled.
// Registers: arguments x r1.0-1, weights r1.2-3, y r1.4-5, screen r1.6-7, best r2.0-1, k r2.2, n r2.3,
// margin r2.4; row r108.0; blocks = k / 256 r108.3, the block index r108.6.
L0:
// Prologue: the arguments by an oword block read.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r69.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// row = group * 16 + subgroup; a subgroup past the last row stops here.
(W)     shl (1|M0)               r2.5<1>:d     r69.1<0;1,0>:d    4:w               {A@1}
(W)     add (1|M0)               r108.0<1>:d   r69.8<0;1,0>:ub   r2.5<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r108.0<0;1,0>:ud  r2.3<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L4608                  L4608                
// load.ugm.d32x1t: pick = best[0]; pick < 0 masks the row.
L176:
(W)     mov (2|M0)               r3.0<1>:f     r2.0<1;1,0>:f                    {Compacted}
(W)     mov (8|M0)               r109.0<1>:w   0x76543210:v                              
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r110     r3      null:0  0x0            0x02108580           {$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r110.0<0;1,0>:d   0:w               {$1.dst}
(f0.0)  goto (8|M0)                          L480                  L480                
// load.ugm.d32x1t of screen[pick] and of screen[row]; the row is kept if screen[row] >= screen[pick] - margin
// (an unordered compare fails, so a NaN masks it).
L256:
(W)     shl (1|M0)               r108.1<1>:d   r108.0<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r110.0<0;1,0>:d   2:w               {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r108.1<0;1,0>:ud  r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r110.0<0;1,0>:ud  30:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r4.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@4}
(W)     shr (1|M0)               r108.2<1>:ud  r108.0<0;1,0>:ud  30:w              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r10.0<0;0>:ud     r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r14.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add3 (1|M0)              r14.1<2>:ud   r6.0<0;0>:ud      r108.2<0;0>:ud    r1.7<0>:ud      
(W)     send.ugm (1|M0)          r15      r14     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r16.0<1>:f    r13.0<0;1,0>:f    -r2.4<0;1,0>:f   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     cmp (8|M0)    (ge)f1.1   null<1>:f     r15.0<0;1,0>:f    r16.0<0;1,0>:f   {F@1}
(f1.1)  goto (8|M0)                          L480                  L640                
// A masked row: lane 0 stores -inf to y[row] (store.ugm.d32x1t) and the thread ends.
L480:
        join (8|M0)                          L640                                
L496:
        cmp (8|M0)    (eq)f1.0   null<1>:w     r109.0<1;1,0>:w   0:w              
(~f1.0) goto (8|M0)                          L640                  L4608                
L528:
(W)     shl (1|M0)               r2.5<1>:d     r108.0<0;1,0>:d   2:w               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r108.0<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r2.5<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:f     -inf:f                               {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r9:1    0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (8|M0)                          L640                  L4608                
// A kept row: the row's first block, the lane's byte offsets; no blocks skips the loop (sum 0).
L640:
        join (8|M0)                          L4608                                
L656:
(W)     shr (1|M0)               r108.3<1>:ud  r2.2<0;1,0>:ud    8:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r108.0<0;1,0>:ud  r108.6<0;1,0>:uw {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r108.0<0;1,0>:ud  r108.3<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r108.3<0;1,0>:d   0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r7.0<1>:d     r4.0<0;1,0>:d     0xD4:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r10.0<1>:d    r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r111.0<1>:ud  r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r108.4<1>:ud  r11.0<0;0>:ud     r10.0<0;0>:ud     r1.3<0>:ud       {I@1}
(~f0.1) goto (8|M0)                          L872                  L872                
L848:
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L872                  L4400                
L872:
        join (8|M0)                          L4400                                
L888:
        shl (8|M0)               r3.0<1>:d     r109.0<1;1,0>:uw  1:w              
        shl (8|M0)               r4.0<1>:d     r109.0<1;1,0>:uw  4:w              
        and (8|M0)               r113.0<1>:d   r3.0<1;1,0>:d     24:w               {Compacted,I@2}
        addc (8|M0)              r114.0<1>:ud  r1.0<0;1,0>:ud    r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r108.5<1>:f   0xF0F0F0F:f                              
(W)     mov (1|M0)               r108.6<1>:d   0:w                              
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r108.7<1>:d   r111.0<0;1,0>:d                 
        xor (8|M0)               r116.0<1>:d   r113.0<1;1,0>:d   16:w               {Compacted,I@4}
        add (8|M0)               r115.0<1>:ud  acc0.0<1;1,0>:ud  r1.1<0;1,0>:ud  
// Loop over the k / 256 blocks of the row.
L1016:
(W)     shl (1|M0)               r2.5<1>:d     r108.6<0;1,0>:d   8:w               {I@4}
(W)     mov (1|M0)               r31.0<2>:d    r108.7<0;1,0>:d                  {I@4}
(W)     shl (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r4.0<1>:ud    r2.5<0;1,0>:ud    30:w              
        addc (8|M0)              r5.0<1>:ud    r114.0<1;1,0>:ud  r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r31.1<2>:d    r108.4<0;1,0>:d                 
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r115.0<1;0>:ud    r4.0<0>:ud       {I@3}
        addc (8|M0)              r7.0<1>:ud    r5.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@3}
(W)     mov (2|M0)               r34.0<1>:f    r31.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M0)              r9.0<1>:ud    r5.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,F@1}
// load.ugm.d32x16t: 64 low-nibble bytes of half 0 (ql), words l and l + 8 per lane.
(W)     send.ugm (1|M0)          r38      r34     null:0  0x0            0x0220D580           {$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r5.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        mov (8|M0)               r48.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r5.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r48.1<2>:d    r6.0<1;1,0>:d                    {I@7}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r5.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
// load.ugm.d32x4 (two): 4 values of x each, x[b * 256 + 32i + 4l .. + 3], two of the lane's 8 float4.
        send.ugm (8|M0)          r50      r48     null:0  0x0            0x04403580           {A@3,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r5.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        add (8|M0)               r54.1<2>:ud   r8.0<1;1,0>:ud    r6.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r5.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        mov (8|M0)               r54.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r108.7<0;1,0>:ud  0xD0:ud              {AccWrEn}
        send.ugm (8|M0)          r58      r54     null:0  0x0            0x04403580           {A@3,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r23.0<1>:ud   r108.7<0;1,0>:ud  0xC0:ud              {AccWrEn}
        add (8|M0)               r63.1<2>:ud   r10.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r25.0<1>:ud   r108.7<0;1,0>:ud  0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r56.0<2>:f    r23.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r27.0<2>:f    r25.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r27.1<2>:ud   r26.0<0;1,0>:ud   r108.4<0;1,0>:ud {I@1}
(W)     addc (1|M0)              r29.0<1>:ud   r108.7<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     mov (2|M0)               r28.0<1>:f    r27.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (1|M0)               r32.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// load.ugm.d32x8t (two): 32 top-bit bytes of each half (qh + 32h), word l per lane; load.ugm.d32x16t: the 64
// low-nibble bytes of half 1.
(W)     send.ugm (1|M0)          r30      r28     null:0  0x0            0x0210C580           {$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     addc (1|M0)              r33.0<1>:ud   r108.7<0;1,0>:ud  0xA0:ud              {AccWrEn}
(W)     mov (1|M0)               r43.0<2>:f    r29.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r35.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r40.0<2>:f    r33.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r40.1<2>:ud   r35.0<0;1,0>:ud   r108.4<0;1,0>:ud {I@1}
(W)     add (1|M0)               r43.1<2>:ud   r32.0<0;1,0>:ud   r108.4<0;1,0>:ud
(W)     mov (2|M0)               r41.0<1>:f    r40.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (2|M0)               r44.0<1>:f    r43.0<1;1,0>:f                   {Compacted,I@1}
(W)     send.ugm (1|M0)          r42      r41     null:0  0x0            0x0210C580           {A@2,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     send.ugm (1|M0)          r46      r44     null:0  0x0            0x0220D580           {A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r56.1<2>:ud   r24.0<0;1,0>:ud   r108.4<0;1,0>:ud
(W)     mov (1|M0)               r66.0<2>:f    r21.0<0;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// load.ugm.d32x4t: the 16 int8 scales (uniform). load.ugm.d16u32: d (half, uniform).
(W)     send.ugm (1|M0)          r62      r56     null:0  0x0            0x0210B580           {$11} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     add (1|M0)               r66.1<2>:ud   r22.0<0;1,0>:ud   r108.4<0;1,0>:ud
        mov (8|M0)               r63.0<2>:d    r9.0<1;1,0>:d                   
(W)     send.ugm (1|M0)          r74      r66     null:0  0x0            0x04100B80           {A@1,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
// load.ugm.d32x4 (six): the rest of the lane's 8 float4 of x.
        send.ugm (8|M0)          r70      r63     null:0  0x0            0x04403580           {A@1,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r75.1<2>:ud   r12.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r75.0<2>:d    r11.0<1;1,0>:d                  
        add (8|M0)               r82.1<2>:ud   r14.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r78      r75     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r82.0<2>:d    r13.0<1;1,0>:d                  
        add (8|M0)               r90.1<2>:ud   r16.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r86      r82     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r90.0<2>:d    r15.0<1;1,0>:d                  
        add (8|M0)               r98.1<2>:ud   r18.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r94      r90     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r98.0<2>:d    r17.0<1;1,0>:d                  
        add (8|M0)               r106.1<2>:ud  r20.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r102     r98     null:0  0x0            0x04403580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r106.0<2>:d   r19.0<1;1,0>:d                  
        shr (8|M0)               r18.0<1>:ud   r38.0<1;1,0>:ud   4:w               {$5.dst}
        send.ugm (8|M0)          r6       r106    null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Per half and quarter: the four 6-bit values per word joined and recentred ((q + 96) ^ 128 per byte), the
// lane's scale bytes times d, dot with the matching float4 of x folded into the sum (fma), in dense_q6k's order.
        shr (8|M0)               r23.0<1>:ud   r39.0<1;1,0>:ud   4:w              
(W)     add (1|M0)               r108.6<1>:d   r108.6<0;1,0>:d   1:w              
(W)     addc (1|M0)              r117.0<1>:ud  r108.7<0;1,0>:ud  0xD4:ud              {AccWrEn}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r108.6<0;1,0>:ud  r108.3<0;1,0>:ud {I@2}
        shl (8|M0)               r12.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,$8.dst}
        shl (8|M0)               r13.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    808464432:d               {I@2}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    808464432:d               {I@2}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r38.0<1;0>:ud     r108.5<0;0>:ud    r12.0<1>:ud      {I@2} // s0&s1|s2
        and (8|M0)               r20.0<1>:d    r30.0<1;1,0>:d    808464432:d              
        shr (8|M0)               r21.0<1>:ud   r30.0<1;1,0>:ud   2:w              
        bfn.0xF8 (8|M0)          r15.0<1>:ud   r39.0<1;0>:ud     r108.5<0;0>:ud    r13.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    1616928864:d               {I@4}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r18.0<1;0>:ud     r108.5<0;0>:ud    r20.0<1>:ud      {I@4} // s0&s1|s2
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    808464432:d               {I@4}
        add (8|M0)               r24.0<1>:d    r15.0<1;1,0>:d    1616928864:d               {I@4}
        shl (8|M0)               r28.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted,$9.dst}
        xor (8|M0)               r25.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        shl (8|M0)               r32.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r20.0<1;1,0>:d    1616928864:d               {I@6}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r23.0<1;0>:ud     r108.5<0;0>:ud    r21.0<1>:ud      {I@6} // s0&s1|s2
        xor (8|M0)               r29.0<1>:d    r24.0<1;1,0>:d    -2139062144:d               {I@6}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    808464432:d               {I@6}
        mov (8|M0)               r30.0<4>:ub   r25.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r35.0<4>:ub   r25.2<4;1,0>:ub                 
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    808464432:d               {I@7}
        xor (8|M0)               r33.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        add (8|M0)               acc2.0<1>:d   r21.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r36.0<4>:ub   r29.3<4;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$10.dst}
        bfn.0xF8 (8|M0)          r37.0<1>:ud   r46.0<1;0>:ud     r108.5<0;0>:ud    r28.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r34.0<1>:f    r30.0<4;1,0>:b                   {I@7}
        and (8|M0)               r56.0<1>:d    r42.0<1;1,0>:d    808464432:d               {$11.src}
        shr (8|M0)               r57.0<1>:ud   r42.0<1;1,0>:ud   2:w              
        shr (8|M0)               r54.0<1>:ud   r46.0<1;1,0>:ud   4:w               {$7.src}
        mov (8|M0)               r40.0<4>:ub   r25.1<4;1,0>:ub                 
        mov (8|M0)               r43.0<4>:ub   r29.2<4;1,0>:ub                 
        mov (8|M0)               r39.0<1>:f    r35.0<4;1,0>:b                   {I@7}
        bfn.0xF8 (8|M0)          r45.0<1>:ud   r47.0<1;0>:ud     r108.5<0;0>:ud    r32.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r44.0<4>:ub   r33.3<4;1,0>:ub                  {I@7}
        xor (8|M0)               r38.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r41.0<1>:f    r36.0<4;1,0>:b                   {I@7}
        add (8|M0)               acc2.0<1>:d   r37.0<1;1,0>:d    1616928864:d               {I@7}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r34.0<1>:f    r53.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,F@3}
        shr (8|M0)               r90.0<1>:ud   r47.0<1;1,0>:ud   4:w               {$0.src}
        sync.nop                             null                             {Compacted,$13.src}
        shr (8|M0)               r64.0<1>:ud   r62.0<0;1,0>:ud   r113.0<1;1,0>:d  {$11.dst}
        mov (8|M0)               r76.0<4>:ub   r29.1<4;1,0>:ub                  {$14.src}
        mov (8|M0)               r82.0<4>:ub   r33.2<4;1,0>:ub                  {$15.src}
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    808464432:d              
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r54.0<1;0>:ud     r108.5<0;0>:ud    r56.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r68.0<1>:f    r40.0<4;1,0>:b                  
        mov (8|M0)               r75.0<1>:f    r43.0<4;1,0>:b                   {I@7}
        add (8|M0)               r91.0<1>:d    r45.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r77.0<1>:f    r44.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r83.0<4>:ub   r38.3<4;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               r41.0<1>:f    r61.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,F@5}
        xor (8|M0)               r92.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mad (8|M0)               acc2.0<1>:f   r34.0<1;0>:f      r52.0<1;0>:f      r39.0<1>:f       {Compacted,A@1}
        shr (8|M0)               r93.0<1>:ud   r62.0<0;1,0>:ud   r116.0<1;1,0>:d 
        mov (8|M0)               r101.0<1>:f   r25.0<4;1,0>:b                  
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r99.0<1>:f    r74.0<0;1,0>:hf                  {$12.dst}
        mov (8|M0)               r11.0<4>:ub   r33.1<4;1,0>:ub                 
        mov (8|M0)               r17.0<4>:ub   r38.2<4;1,0>:ub                 
        mov (8|M0)               r98.0<1>:f    r64.0<4;1,0>:b                  
        mov (8|M0)               r4.0<1>:f     r76.0<4;1,0>:b                  
        mov (8|M0)               r10.0<1>:f    r82.0<4;1,0>:b                  
        bfn.0xF8 (8|M0)          r57.0<1>:ud   r90.0<1;0>:ud     r108.5<0;0>:ud    r57.0<1>:ud      // s0&s1|s2
        add (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    1616928864:d              
        xor (8|M0)               r18.0<1>:d    r91.0<1;1,0>:d    -2139062144:d              
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r73.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r16.0<1>:f    r83.0<4;1,0>:b                  
        sync.nop                             null                             {Compacted,$2.src}
        mad (8|M0)               r106.0<1>:f   r41.0<1;0>:f      r60.0<1;0>:f      r75.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r19.0<4>:ub   r92.3<4;1,0>:ub                 
        mad (8|M0)               r100.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r68.0<1>:f      
        shr (8|M0)               r20.0<1>:ud   r62.1<0;1,0>:ud   r113.0<1;1,0>:d 
        mov (8|M0)               r35.0<4>:ub   r38.1<4;1,0>:ub                 
        mov (8|M0)               r29.0<1>:f    r29.0<4;1,0>:b                  
        mov (8|M0)               r39.0<4>:ub   r92.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r21.0<1>:f    r93.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r32.0<1>:f    r11.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r34.0<1>:f    r17.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r22.0<1>:f    r99.0<0;1,0>:f    r98.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r36.0<1>:d    r56.0<1;1,0>:d    -2139062144:d               {I@7}
        mov (8|M0)               r40.0<4>:ub   r18.3<4;1,0>:ub                  {I@7}
        mad (8|M0)               r30.0<1>:f    acc3.0<1;0>:f     r72.0<1;0>:f      r10.0<1>:f       {F@7}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc3.0<1>:f   r81.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r106.0<1;0>:f     r59.0<1;0>:f      r4.0<1>:f        {Compacted,F@7}
        mov (8|M0)               r37.0<1>:f    r19.0<4;1,0>:b                   {I@7}
        mad (8|M0)               r24.0<1>:f    r100.0<1;0>:f     r50.0<1;0>:f      r101.0<1>:f      {Compacted,F@7}
        mov (8|M0)               r52.0<1>:f    r33.0<4;1,0>:b                  
        shr (8|M0)               r41.0<1>:ud   r62.1<0;1,0>:ud   r116.0<1;1,0>:d 
        mov (8|M0)               r65.0<4>:ub   r18.2<4;1,0>:ub                 
        mov (8|M0)               r42.0<1>:f    r20.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r43.0<1>:f    r99.0<0;1,0>:f    r21.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r56.0<1>:f    r35.0<4;1,0>:b                   {A@4}
        xor (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    -2139062144:d              
        mov (8|M0)               r66.0<4>:ub   r36.3<4;1,0>:ub                 
        mov (8|M0)               r64.0<1>:f    r40.0<4;1,0>:b                   {I@5}
        mad (8|M0)               r53.0<1>:f    acc3.0<1;0>:f     r80.0<1;0>:f      r34.0<1>:f      
        mov (8|M0)               r59.0<4>:ub   r92.1<4;1,0>:ub                  {F@7}
        mad (8|M0)               r49.0<1>:f    acc2.0<1;0>:f     r58.0<1;0>:f      r29.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r30.0<1;0>:f      r71.0<1;0>:f      r32.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               r37.0<1>:f    r89.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r112.0<1;0>:f     r24.0<1;0>:f      r22.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r58.0<1>:f    r39.0<4;1,0>:b                  
        shr (8|M0)               r85.0<1>:ud   r62.2<0;1,0>:ud   r113.0<1;1,0>:d 
        mov (8|M0)               r84.0<1>:f    r38.0<4;1,0>:b                  
        mov (8|M0)               r3.0<4>:ub    r36.2<4;1,0>:ub                 
        mov (8|M0)               r100.0<4>:ub  r18.1<4;1,0>:ub                 
        mov (8|M0)               r67.0<1>:f    r41.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r98.0<1>:f    r65.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r74.0<1>:f    r99.0<0;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r4.0<4>:ub    r57.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r106.0<1>:f   r66.0<4;1,0>:b                   {I@6}
        mul (8|M0)               r64.0<1>:f    r97.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               r82.0<1>:f    r53.0<1;0>:f      r79.0<1;0>:f      r56.0<1>:f       {Compacted}
        mov (8|M0)               r93.0<1>:f    r59.0<4;1,0>:b                   {I@5}
        mad (8|M0)               r77.0<1>:f    acc2.0<1;0>:f     r70.0<1;0>:f      r52.0<1>:f      
        mad (8|M0)               r76.0<1>:f    acc3.0<1;0>:f     r49.0<1;0>:f      r43.0<1>:f      
        mad (8|M0)               r90.0<1>:f    r37.0<1;0>:f      r88.0<1;0>:f      r58.0<1>:f       {Compacted,F@7}
        shr (8|M0)               r14.0<1>:ud   r62.2<0;1,0>:ud   r116.0<1;1,0>:d 
        mov (8|M0)               r17.0<1>:f    r92.0<4;1,0>:b                  
        mov (8|M0)               r23.0<4>:ub   r36.1<4;1,0>:ub                 
        mov (8|M0)               r25.0<4>:ub   r57.2<4;1,0>:ub                 
        mov (8|M0)               r15.0<1>:f    r85.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r22.0<1>:f    r3.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r20.0<1>:f    r100.0<4;1,0>:b                  {I@5}
        mul (8|M0)               r10.0<1>:f    r99.0<0;1,0>:f    r67.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r24.0<1>:f    r4.0<4;1,0>:b                    {I@4}
        mul (8|M0)               r106.0<1>:f   r105.0<1;1,0>:f   r106.0<1;1,0>:f  {Compacted,$1.dst}
        mad (8|M0)               r19.0<1>:f    r64.0<1;0>:f      r96.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r82.0<1;0>:f      r78.0<1;0>:f      r84.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r76.0<1;0>:f      r77.0<1;0>:f      r74.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r90.0<1;0>:f      r87.0<1;0>:f      r93.0<1>:f       {Compacted,F@7}
        shr (8|M0)               r27.0<1>:ud   r62.3<0;1,0>:ud   r113.0<1;1,0>:d 
        mov (8|M0)               r43.0<4>:ub   r57.1<4;1,0>:ub                 
        mov (8|M0)               r37.0<1>:f    r18.0<4;1,0>:b                  
        mov (8|M0)               r28.0<1>:f    r14.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r41.0<1>:f    r23.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r42.0<1>:f    r25.0<4;1,0>:b                   {I@3}
        mul (8|M0)               r30.0<1>:f    r99.0<0;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               r24.0<1>:f    r9.0<1;1,0>:f     r24.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r40.0<1>:f    r106.0<1;0>:f     r104.0<1;0>:f     r22.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r33.0<1>:f    r19.0<1;0>:f      r95.0<1;0>:f      r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    r12.0<1;0>:f      r13.0<1;0>:f      r10.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r32.0<1>:f    r16.0<1;0>:f      r86.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        shr (8|M0)               r44.0<1>:ud   r62.3<0;1,0>:ud   r116.0<1;1,0>:d 
        mov (8|M0)               r52.0<1>:f    r36.0<4;1,0>:b                  
        mov (8|M0)               r45.0<1>:f    r27.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r56.0<1>:f    r43.0<4;1,0>:b                   {I@2}
        mul (8|M0)               r46.0<1>:f    r99.0<0;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r53.0<1>:f    r24.0<1;0>:f      r8.0<1;0>:f       r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r50.0<1>:f    r40.0<1;0>:f      r103.0<1;0>:f     r41.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r49.0<1>:f    r33.0<1;0>:f      r94.0<1;0>:f      r37.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r48.0<1>:f    r26.0<1;0>:f      r32.0<1;0>:f      r30.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r72.0<1>:f    r57.0<4;1,0>:b                  
        mov (8|M0)               r58.0<1>:f    r44.0<4;1,0>:b                   {I@1}
        mul (8|M0)               r59.0<1>:f    r99.0<0;1,0>:f    r45.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r66.0<1>:f    r53.0<1;0>:f      r7.0<1;0>:f       r56.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r50.0<1;0>:f      r102.0<1;0>:f     r52.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r48.0<1;0>:f      r49.0<1;0>:f      r46.0<1>:f       {Compacted,F@6}
(W)     mov (1|M0)               r78.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mul (8|M0)               r74.0<1>:f    r99.0<0;1,0>:f    r58.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc0.0<1>:f   r66.0<1;0>:f      r6.0<1;0>:f       r72.0<1>:f       {Compacted,A@1}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     acc2.0<1;0>:f     r59.0<1>:f      
(W)     add (1|M0)               r108.4<1>:ud  r78.0<0;1,0>:ud   r108.4<0;1,0>:ud
        mad (8|M0)               r112.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r74.0<1>:f       {F@3}
// Next block.
(~f1.0) goto (8|M0)                          L4400                  L4400                
L4368:
(W)     mov (1|M0)               r108.7<1>:d   r117.0<0;1,0>:d                 
(W)     jmpi                                 L1016                                
L4400:
        join (8|M0)                          L4608                                
// sub_group_reduce_add: the eight lanes' sums; lane 0 stores y[row] (store.ugm.d32x1t).
L4416:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r112.0<1;1,0>:ud                 {F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r109.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r118.0<1>:f   r6.0<0;1,0>:f     r6.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (8|M0)                          L4608                  L4608                
L4544:
(W)     addc (1|M0)              r3.0<1>:ud    r108.1<0;1,0>:ud  r1.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r108.2<0;0>:ud    r1.5<0>:ud       {A@1}
(W)     send.ugm (1|M0)          null     r6      r118:1  0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4608:
        join (8|M0)                          L4624                                
// End of thread.
L4624:
(W)     mov (8|M0)               r127.0<1>:f   r69.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4648:
(W)     mov (16|M0)              null<1>:ud    0x48DD52EB:ud                             
(W)     mov (16|M0)              null<1>:ud    0x107668CE:ud                             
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
