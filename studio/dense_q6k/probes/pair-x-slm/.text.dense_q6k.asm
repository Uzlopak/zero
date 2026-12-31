// dense_q6k(x, weights, y, k, n): y[row] = Q6_K row . x. Native SIMD8, one row per subgroup, 16 per group of 128;
// stateless 64-bit addressing. Baseline dense_q6k.cl. Lane l reads bytes 4l..4l+3 of each 32-byte stretch
// of the block itself (transposed loads: one message per stretch for the subgroup), so nothing is shuffled.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r57.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r57.1<0;1,0>:d    4:w               {Compacted,A@1}
(W)     add (1|M0)               r69.0<1>:d    r57.8<0;1,0>:ub   r2.0<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r69.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
// A subgroup past the last row stops here.
(~f1.0) goto (8|M0)                          L4096                  L4096                
L136:
// PROTOTYPE, only for row counts that are a multiple of 16: threads 2p and 2p + 1 each load half of a block of x,
// pass it through local memory and meet at a group barrier. f1.0 marks the even thread; it loads pieces 0-3.
(W)     and (8|M0)    (eq)f1.0   null<1>:ud    r0.2<0;1,0>:ud    0x1:uw
(W)     shr (1|M0)               r69.1<1>:ud   r1.6<0;1,0>:ud    8:w
(W)     mov (8|M0)               r101.0<1>:w   0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r69.0<0;1,0>:ud   r69.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r69.0<0;1,0>:ud   r69.1<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r69.1<0;1,0>:d    0:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0xD4:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r110.0<1>:ud  r4.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r69.2<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.1) goto (8|M0)                          L368                  L368                
L344:
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L368                  L3864                
L368:
        join (8|M0)                          L3864                                
L384:
        shl (8|M0)               r2.0<1>:d     r101.0<1;1,0>:uw  1:w              
        shl (8|M0)               r3.0<1>:d     r101.0<1;1,0>:uw  4:w              
        and (8|M0)               r112.0<1>:d   r2.0<1;1,0>:d     24:w               {Compacted,I@2}
        addc (8|M0)              r113.0<1>:ud  r1.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r69.3<1>:f    0xF0F0F0F:f                              
(W)     mov (1|M0)               r69.4<1>:d    0:w                              
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r69.5<1>:d    r110.0<0;1,0>:d                 
        xor (8|M0)               r115.0<1>:d   r112.0<1;1,0>:d   16:w               {Compacted,I@4}
        add (8|M0)               r114.0<1>:ud  acc0.0<1;1,0>:ud  r1.1<0;1,0>:ud  
// Loop over the k / 256 blocks of the row.
L512:
(W)     shl (1|M0)               r2.0<1>:d     r69.4<0;1,0>:d    8:w               {Compacted,A@1}
(W)     mov (1|M0)               r31.0<2>:d    r69.5<0;1,0>:d                   {I@4}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r4.0<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r5.0<1>:ud    r113.0<1;1,0>:ud  r3.0<0;1,0>:ud   {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               r31.1<2>:d    r69.2<0;1,0>:d                  
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r114.0<1;0>:ud    r4.0<0>:ud       {I@3}
        addc (8|M0)              r7.0<1>:ud    r5.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@3}
(W)     mov (2|M0)               r34.0<1>:f    r31.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r5.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,F@1}
// Load 64 low-nibble bytes of one half (ql + 64h): words l and l + 8 per lane.
(W)     send.ugm (1|M0)          r38      r34     null:0  0x0            0x0220D580           {$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r5.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        mov (8|M0)               r48.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r5.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r48.1<2>:d    r6.0<1;1,0>:d                    {I@7}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r5.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
// Load 4 values of x: x[b * 256 + 32i + 4l .. + 3], one of the lane's 8 float4.
(f1.0)  send.ugm (8|M0)          r50      r48     null:0  0x0            0x04403580           {A@3,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r5.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        add (8|M0)               r54.1<2>:ud   r8.0<1;1,0>:ud    r6.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r5.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        mov (8|M0)               r54.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r69.5<0;1,0>:ud   0xD0:ud              {AccWrEn}
// Load 4 values of x: x[b * 256 + 32i + 4l .. + 3], one of the lane's 8 float4.
(f1.0)  send.ugm (8|M0)          r58      r54     null:0  0x0            0x04403580           {A@3,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r23.0<1>:ud   r69.5<0;1,0>:ud   0xC0:ud              {AccWrEn}
        add (8|M0)               r63.1<2>:ud   r10.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r25.0<1>:ud   r69.5<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r56.0<2>:f    r23.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r27.0<2>:f    r25.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r27.1<2>:ud   r26.0<0;1,0>:ud   r69.2<0;1,0>:ud  {I@1}
(W)     addc (1|M0)              r29.0<1>:ud   r69.5<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     mov (2|M0)               r28.0<1>:f    r27.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (1|M0)               r32.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// Load 32 top-bit bytes of one half (qh + 32h): word l per lane.
(W)     send.ugm (1|M0)          r30      r28     null:0  0x0            0x0210C580           {$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     addc (1|M0)              r33.0<1>:ud   r69.5<0;1,0>:ud   0xA0:ud              {AccWrEn}
(W)     mov (1|M0)               r43.0<2>:f    r29.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r35.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r40.0<2>:f    r33.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r40.1<2>:ud   r35.0<0;1,0>:ud   r69.2<0;1,0>:ud  {I@1}
(W)     add (1|M0)               r43.1<2>:ud   r32.0<0;1,0>:ud   r69.2<0;1,0>:ud 
(W)     mov (2|M0)               r41.0<1>:f    r40.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (2|M0)               r44.0<1>:f    r43.0<1;1,0>:f                   {Compacted,I@1}
// Load 32 top-bit bytes of one half (qh + 32h): word l per lane.
(W)     send.ugm (1|M0)          r42      r41     null:0  0x0            0x0210C580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load 64 low-nibble bytes of one half (ql + 64h): words l and l + 8 per lane.
(W)     send.ugm (1|M0)          r46      r44     null:0  0x0            0x0220D580           {A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r56.1<2>:ud   r24.0<0;1,0>:ud   r69.2<0;1,0>:ud 
(W)     mov (1|M0)               r66.0<2>:f    r21.0<0;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// Load the 16 int8 scales (uniform).
(W)     send.ugm (1|M0)          r62      r56     null:0  0x0            0x0210B580           {$6} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     add (1|M0)               r66.1<2>:ud   r22.0<0;1,0>:ud   r69.2<0;1,0>:ud 
        mov (8|M0)               r63.0<2>:d    r9.0<1;1,0>:d                   
// Load d (half, uniform).
(W)     send.ugm (1|M0)          r74      r66     null:0  0x0            0x04100B80           {A@1,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load 4 values of x: x[b * 256 + 32i + 4l .. + 3], one of the lane's 8 float4.
(f1.0)  send.ugm (8|M0)          r70      r63     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r75.1<2>:ud   r12.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r75.0<2>:d    r11.0<1;1,0>:d                  
        add (8|M0)               r82.1<2>:ud   r14.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
// Load 4 values of x: x[b * 256 + 32i + 4l .. + 3], one of the lane's 8 float4.
(f1.0)  send.ugm (8|M0)          r78      r75     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r82.0<2>:d    r13.0<1;1,0>:d                  
        add (8|M0)               r90.1<2>:ud   r16.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
// Load 4 values of x: x[b * 256 + 32i + 4l .. + 3], one of the lane's 8 float4.
(~f1.0) send.ugm (8|M0)          r86      r82     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r90.0<2>:d    r15.0<1;1,0>:d                  
        add (8|M0)               r98.1<2>:ud   r18.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
// Load 4 values of x: x[b * 256 + 32i + 4l .. + 3], one of the lane's 8 float4.
(~f1.0) send.ugm (8|M0)          r94      r90     null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r98.0<2>:d    r17.0<1;1,0>:d                  
        add (8|M0)               r106.1<2>:ud  r20.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
// Load 4 values of x: x[b * 256 + 32i + 4l .. + 3], one of the lane's 8 float4.
(~f1.0) send.ugm (8|M0)          r102     r98     null:0  0x0            0x04403580           {A@2,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r106.0<2>:d   r19.0<1;1,0>:d                  
        shr (8|M0)               r14.0<1>:ud   r38.0<1;1,0>:ud   4:w               {$0.dst}
// Load 4 values of x: x[b * 256 + 32i + 4l .. + 3], one of the lane's 8 float4.
(~f1.0) send.ugm (8|M0)          r2       r106    null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        shr (8|M0)               r19.0<1>:ud   r39.0<1;1,0>:ud   4:w
// Exchange: wait for the own half, store it at the pair's 1 KiB of local memory, meet, load the other half. Each
// message keeps the token and the address register of the global load it stands in for, so the waits below still hold.
(W)     sync.allwr                           ($1,$2,$8,$9,$10,$11,$12,$13)
        shl (8|M0)               r48.0<1>:ud   r101.0<1;1,0>:uw  4:w
(W)     and (1|M0)               r49.0<1>:ud   r57.2<0;1,0>:ud   0xFE:uw
(W)     shl (1|M0)               r49.0<1>:ud   r49.0<0;1,0>:ud   9:w                 {I@1}
        add (8|M0)               r48.0<1>:ud   r48.0<1;1,0>:ud   r49.0<0;1,0>:ud     {I@1}
        add (8|M0)               r54.0<1>:ud   r48.0<1;1,0>:ud   0x80:uw             {I@1}
        add (8|M0)               r63.0<1>:ud   r48.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r75.0<1>:ud   r48.0<1;1,0>:ud   0x180:uw
        add (8|M0)               r82.0<1>:ud   r48.0<1;1,0>:ud   0x200:uw
        add (8|M0)               r90.0<1>:ud   r48.0<1;1,0>:ud   0x280:uw
        add (8|M0)               r98.0<1>:ud   r48.0<1;1,0>:ud   0x300:uw
        add (8|M0)               r106.0<1>:ud  r48.0<1;1,0>:ud   0x380:uw
        sync.nop                             null                                    {I@1}
(f1.0)  send.slm (8|M0)          null     r48     r50:4   0x0            0x02003504 {$1} // store.slm.d32x4.a32
(f1.0)  send.slm (8|M0)          null     r54     r58:4   0x0            0x02003504 {$2}
(f1.0)  send.slm (8|M0)          null     r63     r70:4   0x0            0x02003504 {$8}
(f1.0)  send.slm (8|M0)          null     r75     r78:4   0x0            0x02003504 {$9}
(~f1.0) send.slm (8|M0)          null     r82     r86:4   0x0            0x02003504 {$10}
(~f1.0) send.slm (8|M0)          null     r90     r94:4   0x0            0x02003504 {$11}
(~f1.0) send.slm (8|M0)          null     r98     r102:4  0x0            0x02003504 {$12}
(~f1.0) send.slm (8|M0)          null     r106    r2:4    0x0            0x02003504 {$13}
(W)     send.slm (1|M0)          r49      r57     null:0  0x0            0x0210001F {$15} // fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r49.0<1;1,0>:ud                       {$15.dst}
(W)     mov (1|M0)               r127.2<1>:ud  0x0:ud
(W)     mov (2|M0)               r127.10<1>:ub r57.11<0;1,0>:ub                      {A@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000004 {A@1} // barrier signal
(W)     sync.bar                             null
(~f1.0) send.slm (8|M0)          r50      r48     null:0  0x0            0x02403500 {A@1,$1} // load.slm.d32x4.a32
(~f1.0) send.slm (8|M0)          r58      r54     null:0  0x0            0x02403500 {$2}
(~f1.0) send.slm (8|M0)          r70      r63     null:0  0x0            0x02403500 {$8}
(~f1.0) send.slm (8|M0)          r78      r75     null:0  0x0            0x02403500 {$9}
(f1.0)  send.slm (8|M0)          r86      r82     null:0  0x0            0x02403500 {$10}
(f1.0)  send.slm (8|M0)          r94      r90     null:0  0x0            0x02403500 {$11}
(f1.0)  send.slm (8|M0)          r102     r98     null:0  0x0            0x02403500 {$12}
(f1.0)  send.slm (8|M0)          r2       r106    null:0  0x0            0x02403500 {$13}
(W)     add (1|M0)               r69.4<1>:d    r69.4<0;1,0>:d    1:w              
(W)     addc (1|M0)              r116.0<1>:ud  r69.5<0;1,0>:ud   0xD4:ud              {AccWrEn}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r69.4<0;1,0>:ud   r69.1<0;1,0>:ud  {I@2}
        shl (8|M0)               r8.0<1>:d     r30.0<1;1,0>:d    4:w               {Compacted,$3.dst}
        shl (8|M0)               r9.0<1>:d     r30.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     808464432:d               {I@2}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     808464432:d               {I@2}
        bfn.0xF8 (8|M0)          r10.0<1>:ud   r38.0<1;0>:ud     r69.3<0;0>:ud     r8.0<1>:ud       {I@2} // s0&s1|s2
        and (8|M0)               r16.0<1>:d    r30.0<1;1,0>:d    808464432:d              
        shr (8|M0)               r17.0<1>:ud   r30.0<1;1,0>:ud   2:w              
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r39.0<1;0>:ud     r69.3<0;0>:ud     r9.0<1>:ud       {I@4} // s0&s1|s2
        add (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    1616928864:d               {I@4}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r14.0<1;0>:ud     r69.3<0;0>:ud     r16.0<1>:ud      {I@4} // s0&s1|s2
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    808464432:d               {I@4}
        add (8|M0)               r20.0<1>:d    r11.0<1;1,0>:d    1616928864:d               {I@4}
        shl (8|M0)               r24.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted,$4.dst}
        xor (8|M0)               r21.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        shl (8|M0)               r28.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1616928864:d               {I@6}
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r19.0<1;0>:ud     r69.3<0;0>:ud     r17.0<1>:ud      {I@6} // s0&s1|s2
        xor (8|M0)               r25.0<1>:d    r20.0<1;1,0>:d    -2139062144:d               {I@6}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    808464432:d               {I@6}
        mov (8|M0)               r26.0<4>:ub   r21.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r31.0<4>:ub   r21.2<4;1,0>:ub                 
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    808464432:d               {I@7}
        xor (8|M0)               r29.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        add (8|M0)               acc2.0<1>:d   r17.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r32.0<4>:ub   r25.3<4;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$5.dst}
        bfn.0xF8 (8|M0)          r33.0<1>:ud   r46.0<1;0>:ud     r69.3<0;0>:ud     r24.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r30.0<1>:f    r26.0<4;1,0>:b                   {I@7}
        and (8|M0)               r44.0<1>:d    r42.0<1;1,0>:d    808464432:d              
        shr (8|M0)               r45.0<1>:ud   r42.0<1;1,0>:ud   2:w              
        shr (8|M0)               r43.0<1>:ud   r46.0<1;1,0>:ud   4:w              
        mov (8|M0)               r36.0<4>:ub   r21.1<4;1,0>:ub                 
        mov (8|M0)               r38.0<4>:ub   r25.2<4;1,0>:ub                 
        mov (8|M0)               r35.0<1>:f    r31.0<4;1,0>:b                   {I@7}
        bfn.0xF8 (8|M0)          r40.0<1>:ud   r47.0<1;0>:ud     r69.3<0;0>:ud     r28.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r39.0<4>:ub   r29.3<4;1,0>:ub                  {I@7}
        xor (8|M0)               r34.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r37.0<1>:f    r32.0<4;1,0>:b                   {I@7}
        add (8|M0)               acc2.0<1>:d   r33.0<1;1,0>:d    1616928864:d               {I@7}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               r30.0<1>:f    r53.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@3}
        shr (8|M0)               r75.0<1>:ud   r47.0<1;1,0>:ud   4:w               {$9.src}
        shr (8|M0)               r49.0<1>:ud   r62.0<0;1,0>:ud   r112.0<1;1,0>:d  {$6.dst}
        mov (8|M0)               r64.0<4>:ub   r25.1<4;1,0>:ub                  {$8.src}
        mov (8|M0)               r66.0<4>:ub   r29.2<4;1,0>:ub                  {$7.src}
        and (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    808464432:d              
        bfn.0xF8 (8|M0)          r44.0<1>:ud   r43.0<1;0>:ud     r69.3<0;0>:ud     r44.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r56.0<1>:f    r36.0<4;1,0>:b                  
        mov (8|M0)               r63.0<1>:f    r38.0<4;1,0>:b                   {I@7}
        add (8|M0)               r76.0<1>:d    r40.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r65.0<1>:f    r39.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r67.0<4>:ub   r34.3<4;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               r37.0<1>:f    r61.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,F@5}
        xor (8|M0)               r77.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mad (8|M0)               acc2.0<1>:f   r30.0<1;0>:f      r52.0<1;0>:f      r35.0<1>:f       {Compacted,A@1}
        shr (8|M0)               r82.0<1>:ud   r62.0<0;1,0>:ud   r115.0<1;1,0>:d  {$10.src}
        mov (8|M0)               r92.0<1>:f    r21.0<4;1,0>:b                  
(W)     mov (1|M0)               r84.0<1>:f    r74.0<0;1,0>:hf                  {$7.dst}
        mov (8|M0)               r107.0<4>:ub  r29.1<4;1,0>:ub                  {$13.src}
        mov (8|M0)               r109.0<4>:ub  r34.2<4;1,0>:ub                 
        mov (8|M0)               r83.0<1>:f    r49.0<4;1,0>:b                  
        mov (8|M0)               r100.0<1>:f   r64.0<4;1,0>:b                  
        mov (8|M0)               r106.0<1>:f   r66.0<4;1,0>:b                  
        bfn.0xF8 (8|M0)          r45.0<1>:ud   r75.0<1;0>:ud     r69.3<0;0>:ud     r45.0<1>:ud      // s0&s1|s2
        add (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    1616928864:d              
        xor (8|M0)               r6.0<1>:d     r76.0<1;1,0>:d    -2139062144:d              
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc3.0<1>:f   r73.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r108.0<1>:f   r67.0<4;1,0>:b                  
        mad (8|M0)               r93.0<1>:f    r37.0<1;0>:f      r60.0<1;0>:f      r63.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r7.0<4>:ub    r77.3<4;1,0>:ub                 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r56.0<1>:f      
        shr (8|M0)               r8.0<1>:ud    r62.1<0;1,0>:ud   r112.0<1;1,0>:d 
        mov (8|M0)               r16.0<1>:f    r25.0<4;1,0>:b                  
        mov (8|M0)               r23.0<4>:ub   r34.1<4;1,0>:ub                 
        mov (8|M0)               r26.0<4>:ub   r77.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<1>:f     r82.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r20.0<1>:f    r107.0<4;1,0>:b                  {I@7}
        mov (8|M0)               r22.0<1>:f    r109.0<4;1,0>:b                  {I@7}
        mul (8|M0)               r10.0<1>:f    r84.0<0;1,0>:f    r83.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r24.0<1>:d    r44.0<1;1,0>:d    -2139062144:d               {I@7}
        mov (8|M0)               r27.0<4>:ub   r6.3<4;1,0>:ub                   {I@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r72.0<1;0>:f      r106.0<1>:f      {F@7}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r117.0<1>:f   r81.0<1;1,0>:f    r108.0<1;1,0>:f  {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r93.0<1;0>:f      r59.0<1;0>:f      r100.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r92.0<1>:f      
        mov (8|M0)               r119.0<1>:f   r7.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r41.0<1>:f    r29.0<4;1,0>:b                  
        shr (8|M0)               r28.0<1>:ud   r62.1<0;1,0>:ud   r115.0<1;1,0>:d 
        mov (8|M0)               r53.0<4>:ub   r6.2<4;1,0>:ub                  
        mov (8|M0)               r51.0<4>:ub   r77.1<4;1,0>:ub                 
        mov (8|M0)               r30.0<1>:f    r8.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r48.0<1>:f    r23.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r31.0<1>:f    r84.0<0;1,0>:f    r9.0<1;1,0>:f    {Compacted}
        xor (8|M0)               r49.0<1>:d    r45.0<1;1,0>:d    -2139062144:d               {I@6}
        mov (8|M0)               r54.0<4>:ub   r24.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r52.0<1>:f    r27.0<4;1,0>:b                   {I@6}
        mad (8|M0)               r121.0<1>:f   acc3.0<1;0>:f     r71.0<1;0>:f     r20.0<1>:f      
        mad (8|M0)               r42.0<1>:f    r117.0<1;0>:f     r80.0<1;0>:f     r22.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r37.0<1>:f    r13.0<1;0>:f      r58.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r50.0<1>:f    r26.0<4;1,0>:b                  
        mad (8|M0)               acc2.0<1>:f   r111.0<1;0>:f     acc2.0<1;0>:f     r10.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   r89.0<1;1,0>:f    r119.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r64.0<1>:f    r34.0<4;1,0>:b                  
        mov (8|M0)               r73.0<4>:ub   r24.2<4;1,0>:ub                 
        shr (8|M0)               r65.0<1>:ud   r62.2<0;1,0>:ud   r112.0<1;1,0>:d 
        mov (8|M0)               r55.0<1>:f    r28.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r68.0<1>:f    r51.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r74.0<4>:ub   r49.3<4;1,0>:ub                  {I@4}
        mov (8|M0)               r122.0<1>:f   r54.0<4;1,0>:b                  {I@4}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r125.0<1>:f   r97.0<1;1,0>:f   r52.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r71.0<4>:ub   r6.1<4;1,0>:ub                   {F@7}
        mad (8|M0)               r61.0<1>:f    r121.0<1;0>:f     r70.0<1;0>:f     r41.0<1>:f       {Compacted}
        mul (8|M0)               r58.0<1>:f    r84.0<0;1,0>:f    r30.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r63.0<1>:f    r42.0<1;0>:f      r79.0<1;0>:f      r48.0<1>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   acc2.0<1;0>:f    r37.0<1;0>:f      r31.0<1>:f      
        mad (8|M0)               r66.0<1>:f    acc3.0<1;0>:f     r88.0<1;0>:f      r50.0<1>:f      
        mov (8|M0)               r70.0<1>:f    r53.0<4;1,0>:b                  
        shr (8|M0)               r90.0<1>:ud   r62.2<0;1,0>:ud   r115.0<1;1,0>:d 
        mov (8|M0)               r107.0<4>:ub  r24.1<4;1,0>:ub                 
        mov (8|M0)               r93.0<1>:f    r77.0<4;1,0>:b                  
        mov (8|M0)               r109.0<4>:ub  r49.2<4;1,0>:ub                 
        mov (8|M0)               r106.0<1>:f   r73.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r91.0<1>:f    r65.0<4;1,0>:b                   {I@6}
        mul (8|M0)               r75.0<1>:f    r84.0<0;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r108.0<1>:f   r74.0<4;1,0>:b                   {I@5}
        mul (8|M0)               r123.0<1>:f   r105.0<1;1,0>:f   r122.0<1;1,0>:f  {Compacted,$12.dst}
        mov (8|M0)               r100.0<1>:f   r71.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r85.0<1>:f    r63.0<1;0>:f      r78.0<1;0>:f      r64.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r82.0<1>:f    r126.0<1;0>:f     r58.0<1;0>:f     r61.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r120.0<1>:f   r66.0<1;0>:f     r87.0<1;0>:f      r68.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r98.0<1>:f    r125.0<1;0>:f     r96.0<1;0>:f     r70.0<1>:f       {Compacted,F@7}
        shr (8|M0)               r8.0<1>:ud    r62.3<0;1,0>:ud   r112.0<1;1,0>:d 
        mov (8|M0)               r27.0<4>:ub   r49.1<4;1,0>:ub                 
        mov (8|M0)               r20.0<1>:f    r6.0<4;1,0>:b                   
        mov (8|M0)               r9.0<1>:f     r90.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r25.0<1>:f    r107.0<4;1,0>:b                  {I@4}
        mov (8|M0)               r26.0<1>:f    r109.0<4;1,0>:b                  {I@3}
        mul (8|M0)               r14.0<1>:f    r84.0<0;1,0>:f    r91.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r117.0<1>:f   r5.0<1;1,0>:f    r108.0<1;1,0>:f  {Compacted,$13.dst}
        mad (8|M0)               r124.0<1>:f   r123.0<1;0>:f    r104.0<1;0>:f     r106.0<1>:f      {Compacted}
        mad (8|M0)               r7.0<1>:f     r82.0<1;0>:f      r85.0<1;0>:f      r75.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r120.0<1;0>:f     r86.0<1;0>:f     r93.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r98.0<1;0>:f      r95.0<1;0>:f      r100.0<1>:f      {Compacted,F@7}
        shr (8|M0)               r28.0<1>:ud   r62.3<0;1,0>:ud   r115.0<1;1,0>:d 
        mov (8|M0)               r40.0<1>:f    r24.0<4;1,0>:b                  
        mov (8|M0)               r29.0<1>:f    r8.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r44.0<1>:f    r27.0<4;1,0>:b                   {I@2}
        mul (8|M0)               r30.0<1>:f    r84.0<0;1,0>:f    r9.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f    r117.0<1;0>:f     r4.0<1;0>:f      r26.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r119.0<1>:f   r124.0<1;0>:f    r103.0<1;0>:f     r25.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r121.0<1>:f   r7.0<1;0>:f      r16.0<1;0>:f      r14.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r33.0<1>:f    r17.0<1;0>:f      r94.0<1;0>:f      r20.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r56.0<1>:f    r49.0<4;1,0>:b                  
        mov (8|M0)               r45.0<1>:f    r28.0<4;1,0>:b                   {I@1}
        mul (8|M0)               r46.0<1>:f    r84.0<0;1,0>:f    r29.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r53.0<1>:f    r41.0<1;0>:f      r3.0<1;0>:f       r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r119.0<1;0>:f     r102.0<1;0>:f     r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r121.0<1;0>:f     r33.0<1;0>:f     r30.0<1>:f       {Compacted,F@6}
(W)     mov (1|M0)               r62.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mul (8|M0)               r58.0<1>:f    r84.0<0;1,0>:f    r45.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc0.0<1>:f   r53.0<1;0>:f      r2.0<1;0>:f       r56.0<1>:f       {Compacted,A@1}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r46.0<1>:f      
(W)     add (1|M0)               r69.2<1>:ud   r62.0<0;1,0>:ud   r69.2<0;1,0>:ud 
        mad (8|M0)               r111.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r58.0<1>:f       {F@3}
(~f1.1) goto (8|M0)                          L3864                  L3864                
L3832:
(W)     mov (1|M0)               r69.5<1>:d    r116.0<0;1,0>:d                 
// Next block.
(W)     jmpi                                 L512                                
L3864:
        join (8|M0)                          L4096                                
L3880:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {F@3}
        mov (8|M0)               r2.0<1>:ud    r111.0<1;1,0>:ud                 {F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r101.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r117.0<1>:ud  r2.4<1;1,0>:ud                  {I@2}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r117.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r118.0<1>:f   r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (8|M0)                          L4096                  L4096                
L4008:
(W)     shl (1|M0)               r2.0<1>:d     r69.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r69.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r2.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.0<0;0>:ud      r1.5<0>:ud       {I@1}
// Lane 0 stores y[row].
(W)     send.ugm (1|M0)          null     r6      r118:1  0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4096:
        join (8|M0)                          L4112                                
L4112:
(W)     mov (8|M0)               r127.0<1>:f   r57.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4136:
(W)     mov (16|M0)              null<1>:ud    0xC413B76C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4EBA105E:ud                             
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
