// dense_exact8: batched Q8_0 projection in FP32 for the wide draft checks (port of shaders/dense_prefill.comp, INKLING_DENSE_PREFILL_SIMD; source shaders/ze/dense_exact8.cl).
// Like dense_exact with eight tokens per group instead of four: grid ((n + 7) / 8, (m + 7) / 8), one subgroup of 16 per output row, eight rows per workgroup of 128,
// lane = panel within a 16-panel stride (lane, lane + 16, ...). Per panel and token: four word dots (bytes 3..0, a fma each, from a zero start), then sum = fma(dot, scale, sum),
// so every token keeps the arithmetic order of the single-token decode and the results equal dense_exact's per token. Tokens beyond step[1] are skipped (the live count is uniform per group).
// Stateless 64-bit addressing; each weight panel (16 bytes per lane) and scale is loaded once and used by all live tokens, whose activation float4 (x4[token * k/4 + panel * 4 + word]) are loaded per word.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
// 
// Prologue (compiler boilerplate): read the cross-thread arguments (k, n and the buffer pointers).
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r110.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     shl (1|M0)               r111.0<1>:d   r110.6<0;1,0>:d   3:w               {Compacted,I@3}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r110.1<0;1,0>:d   3:w              
// tokens = step[1]: the live token count (scalar load).
(W)     send.ugm (1|M0)          r123     r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r111.1<1>:d   r110.8<0;1,0>:ub  r2.4<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r111.0<0;1,0>:ud  r123.0<0;1,0>:ud {$1.dst}
(W&f0.1) cmp (16|M0)  (lt)f0.1   null<1>:d     r111.1<0;1,0>:ud  r2.3<0;1,0>:ud   {I@2}
// Leave when row = group x * 8 + subgroup >= n or token = group y * 8 >= tokens (uniform per subgroup).
(~f0.1) goto (16|M0)                         L14360                  L14360                
// Lane id, panels = k / 16, count = min(8, tokens - token); sums (one float per lane and token) start at zero; lanes with lane >= panels skip the loop.
L264:
(W)     mov (8|M0)               r112.0<1>:w   0x76543210:v                              
(W)     shr (1|M0)               r111.7<1>:ud  r2.2<0;1,0>:ud    4:w              
(W)     add (8|M0)               r112.8<1>:w   r112.0<1;1,0>:w   8:w               {I@2}
(W)     add (1|M0)               r111.2<1>:d   r123.0<0;1,0>:d   -r111.0<0;1,0>:d {Compacted}
        mov (16|M0)              r90.0<1>:d    r112.0<1;1,0>:uw                 {I@2}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r111.7<0;1,0>:ud  r90.0<1;1,0>:ud  {I@1}
(f0.0)  goto (16|M0)                         L480                  L480                
L368:
        mov (16|M0)              r108.0<1>:ud  0x0:ud                             
        mov (16|M0)              r106.0<1>:ud  0x0:ud                             
        mov (16|M0)              r104.0<1>:ud  0x0:ud                             
        mov (16|M0)              r102.0<1>:ud  0x0:ud                             
        mov (16|M0)              r100.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r98.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r96.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L480                  L10376                
L480:
        join (16|M0)                         L10376                                
L496:
(W)     shr (1|M0)               r2.4<1>:ud    r2.2<0;1,0>:ud    2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r111.1<0;1,0>:d   r111.14<0;1,0>:uw
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r123.0<0;1,0>:d   r111.0<0;1,0>:d 
(W)     add (1|M0)               r2.5<1>:d     r111.0<0;1,0>:d   1:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r111.0<0;1,0>:d   2:w               {Compacted}
(W)     mach (1|M0)              r122.0<1>:d   r111.1<0;1,0>:d   r111.7<0;1,0>:d 
(W)     mul (1|M0)               acc0.0<1>:d   r111.0<0;1,0>:d   r2.8<0;1,0>:uw   {Compacted,I@6}
(W)     add (1|M0)               r4.0<1>:d     r111.0<0;1,0>:d   3:w               {Compacted}
(W)     mach (1|M0)              r119.0<1>:d   r111.0<0;1,0>:d   r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.5<0;1,0>:d     r2.8<0;1,0>:uw   {I@6}
(W)     mach (1|M0)              r118.0<1>:d   r2.5<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r2.8<0;1,0>:uw   {Compacted,I@7}
(W)     add (1|M0)               r2.5<1>:d     r111.0<0;1,0>:d   4:w               {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r111.2<0;1,0>:ud  0x2:uw             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r111.2<0;1,0>:ud  0x3:uw             
(W)     mov (1|M0)               r111.6<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     mach (1|M0)              r117.0<1>:d   r3.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r111.2<0;1,0>:ud  0x4:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r2.8<0;1,0>:uw   {Compacted,I@7}
(W)     add (1|M0)               r3.0<1>:d     r111.0<0;1,0>:d   5:w               {Compacted}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r111.2<0;1,0>:ud  0x1:uw             
(W)     add (1|M0)               r5.0<1>:d     r111.0<0;1,0>:d   6:w               {Compacted}
(W)     mach (1|M0)              r116.0<1>:d   r4.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.5<0;1,0>:d     r2.8<0;1,0>:uw   {I@7}
(W)     add (1|M0)               r4.0<1>:d     r111.0<0;1,0>:d   7:w               {Compacted}
(W)     mach (1|M0)              r115.0<1>:d   r2.5<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r2.8<0;1,0>:uw   {Compacted,I@7}
(W)     mach (1|M0)              r114.0<1>:d   r3.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r2.8<0;1,0>:uw   {Compacted,I@7}
        mov (16|M0)              r108.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r106.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r104.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r102.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r100.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r98.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r96.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r111.8<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r111.9<1>:uw  f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r111.10<1>:uw  f0.0<0;1,0>:uw                  {Compacted}
(W)     mach (1|M0)              r113.0<1>:d   r5.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r111.2<0;1,0>:ud  0x5:uw             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r111.2<0;1,0>:ud  0x6:uw             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r111.2<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r2.8<0;1,0>:uw   {Compacted}
(W)     mov (1|M0)               r111.6<1>:d   r1.4<0;1,0>:d                   
(W)     mov (1|M0)               r2.7<1>:d     r1.5<0;1,0>:d                   
(W)     mov (1|M0)               r2.6<1>:d     r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r2.1<1>:d     r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted}
(W)     mov (1|M0)               r111.7<1>:uw  f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               r2.5<1>:d     r1.3<0;1,0>:d                   
(W)     mach (1|M0)              r2.0<1>:d     r4.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r2.4<1>:d     r1.1<0;1,0>:d                   
// Loop over panel = lane, lane + 16, ... < panels.
L1112:
        add (16|M0)              r92.0<1>:d    r122.0<0;1,0>:d   r90.0<1;1,0>:d   {Compacted}
        and (16|M0)              r4.0<1>:d     r92.0<1;1,0>:d    -4:w               {Compacted,I@1}
        addc (8|M0)              r6.0<1>:ud    r111.6<0;1,0>:ud  r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M0)              r18.0<1>:d    r92.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r111.6<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn}
        shr (16|M0)              r24.0<1>:ud   r92.0<1;1,0>:ud   28:w              
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r18.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        add (8|M0)               r11.1<2>:ud   r8.0<1;1,0>:ud    r2.7<0;1,0>:ud   {I@5}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r19.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn}
        add (8|M8)               r13.1<2>:ud   r10.0<1;1,0>:ud   r2.7<0;1,0>:ud   {I@5}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r6.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r26.1<2>:ud   r22.0<1;0>:ud     r24.0<1;0>:ud     r2.5<0>:ud       {I@5}
        mov (8|M8)               r13.0<2>:d    r7.0<1;1,0>:d                   
        add3 (8|M8)              r28.1<2>:ud   r4.0<1;0>:ud      r25.0<1;0>:ud     r2.5<0>:ud       {I@4}
        mov (8|M0)               r26.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M8)               r28.0<2>:d    r21.0<1;1,0>:d                  
// scale: the half pair of (panel / 2) / 2 for this row's block (one dword per two blocks)
        send.ugm (16|M0)         r16      r11     null:0  0x0            0x08200580           {A@4,$3} // wr:4+0, rd:2; load.ugm.d32.a64
// weights: row panel, 16 bytes per lane (one uint4), contiguous across the 16 lanes
        send.ugm (16|M0)         r32      r26     null:0  0x0            0x08803580           {A@1,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
(W)     mov (1|M0)               f1.1<1>:uw    r111.6<0;1,0>:uw                
        shl (16|M0)              r56.0<1>:d    r90.0<1;1,0>:d    2:w               {Compacted}
        mov (16|M0)              r121.0<1>:uw  r16.0<2;1,0>:uw                  {$3.dst}
        mov (16|M0)              r120.0<1>:uw  r16.1<2;1,0>:uw                 
(~f1.1) goto (16|M0)                         L1584                  L1584                
L1472:
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        mov (16|M0)              r48.0<1>:ud   0x0:ud                             
        mov (16|M0)              r46.0<1>:ud   0x0:ud                             
        mov (16|M0)              r88.0<1>:ud   0x0:ud                             
        mov (16|M0)              r44.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r42.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r40.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L1584                  L4096                
L1584:
        join (16|M0)                         L4096                                
L1600:
        add (16|M0)              r10.0<1>:d    r119.0<0;1,0>:d   r56.0<1;1,0>:d   {Compacted,I@7}
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@1}
        asr (16|M0)              r4.0<1>:d     r32.0<1;1,0>:d    24:w               {Compacted,$2.dst}
        shl (16|M0)              r6.0<1>:d     r32.0<1;1,0>:d    8:w               {Compacted}
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        mov (16|M0)              r60.0<1>:f    r4.0<1;1,0>:d                    {Compacted,I@3}
        asr (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   28:w              
        mov (16|M0)              r58.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@4}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add3 (8|M0)              r16.1<2>:ud   r4.0<1;0>:ud      r10.0<1;0>:ud     r2.4<0>:ud       {I@2}
        add3 (8|M8)              r18.1<2>:ud   r6.0<1;0>:ud      r11.0<1;0>:ud     r2.4<0>:ud       {I@2}
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M8)               r18.0<2>:d    r15.0<1;1,0>:d                  
        shl (16|M0)              r8.0<1>:d     r32.0<1;1,0>:d    16:w               {Compacted}
// x4[(token + 0) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 0 (skipped when 0 >= count); its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r20      r16     null:0  0x0            0x08803580           {A@2,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        asr (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (16|M0)              r54.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@1}
(W)     mov (1|M0)               f1.1<1>:uw    r111.7<0;1,0>:uw                
        mov (16|M0)              r52.0<1>:f    r32.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   r2.2<0;0>:f       r26.0<1;0>:f      r60.0<1>:f       {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r54.0<1>:f       {F@4}
        mad (16|M0)              r88.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r52.0<1>:f       {F@4}
(f1.1)  goto (16|M0)                         L2024                  L2024                
L1920:
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        mov (16|M0)              r48.0<1>:ud   0x0:ud                             
        mov (16|M0)              r46.0<1>:ud   0x0:ud                             
        mov (16|M0)              r44.0<1>:ud   0x0:ud                             
        mov (16|M0)              r42.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r40.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L2024                  L4096                
L2024:
        join (16|M0)                         L4096                                
L2040:
        add (16|M0)              r4.0<1>:d     r118.0<0;1,0>:d   r56.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r111.8<0;1,0>:uw                
// x4[(token + 1) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 1 (skipped when 1 >= count); its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@2,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r2.2<0;0>:f       r24.0<1;0>:f      r60.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              r44.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r52.0<1>:f      
(f1.1)  goto (16|M0)                         L2368                  L2368                
L2280:
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        mov (16|M0)              r48.0<1>:ud   0x0:ud                             
        mov (16|M0)              r46.0<1>:ud   0x0:ud                             
        mov (16|M0)              r42.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r40.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L2368                  L4096                
L2368:
        join (16|M0)                         L4096                                
L2384:
        add (16|M0)              r4.0<1>:d     r117.0<0;1,0>:d   r56.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r111.9<0;1,0>:uw                
// x4[(token + 2) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 2 (skipped when 2 >= count); its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@2,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r2.2<0;0>:f       r24.0<1;0>:f      r60.0<1>:f       {Compacted,$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              r46.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r52.0<1>:f      
(f1.1)  goto (16|M0)                         L2704                  L2704                
L2624:
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        mov (16|M0)              r48.0<1>:ud   0x0:ud                             
        mov (16|M0)              r42.0<1>:ud   0x0:ud                              {F@7}
        mov (16|M0)              r40.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L2704                  L4096                
L2704:
        join (16|M0)                         L4096                                
L2720:
        add (16|M0)              r4.0<1>:d     r116.0<0;1,0>:d   r56.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r111.10<0;1,0>:uw               
// x4[(token + 3) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 3 (skipped when 3 >= count); its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@2,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r2.2<0;0>:f       r24.0<1;0>:f      r60.0<1>:f       {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              r42.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r52.0<1>:f      
(f1.1)  goto (16|M0)                         L3024                  L3024                
L2960:
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        mov (16|M0)              r48.0<1>:ud   0x0:ud                             
        mov (16|M0)              r40.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L3024                  L4096                
L3024:
        join (16|M0)                         L4096                                
L3040:
        add (16|M0)              r4.0<1>:d     r115.0<0;1,0>:d   r56.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 4) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 4 (skipped when 4 >= count); its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r2.2<0;0>:f       r24.0<1;0>:f      r60.0<1>:f       {Compacted,$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              r48.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r52.0<1>:f      
(f1.0)  goto (16|M0)                         L3320                  L3320                
L3264:
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        mov (16|M0)              r40.0<1>:ud   0x0:ud                              {F@6}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L3320                  L4096                
L3320:
        join (16|M0)                         L4096                                
L3336:
        add (16|M0)              r4.0<1>:d     r114.0<0;1,0>:d   r56.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 5) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 5 (skipped when 5 >= count); its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r2.2<0;0>:f       r24.0<1;0>:f      r60.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              r40.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r52.0<1>:f      
(f0.1)  goto (16|M0)                         L3600                  L3600                
L3560:
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L3600                  L4096                
L3600:
        join (16|M0)                         L4096                                
L3616:
        add (16|M0)              r4.0<1>:d     r113.0<0;1,0>:d   r56.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 6) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 6 (skipped when 6 >= count); its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$10} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r2.2<0;0>:f       r24.0<1;0>:f      r60.0<1>:f       {Compacted,$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              r50.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r52.0<1>:f      
(f0.0)  goto (16|M0)                         L3872                  L3872                
L3840:
        mov (16|M0)              r62.0<1>:ud   0x0:ud                              {F@5}
        goto (16|M0)                         L3872                  L4096                
L3872:
        join (16|M0)                         L4096                                
L3888:
        add (16|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r56.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 7) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 7 (skipped when 7 >= count); its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$11} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r2.2<0;0>:f       r24.0<1;0>:f      r60.0<1>:f       {Compacted,$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              r62.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r52.0<1>:f      
L4096:
        join (16|M0)                         L10376                                
L4112:
(W)     mov (1|M0)               f1.1<1>:uw    r111.6<0;1,0>:uw                
(f1.1)  goto (16|M0)                         L6128                  L6128                
L4144:
        add3 (16|M0)             r10.0<1>:d    r119.0<0;0>:d     r56.0<1;0>:d      1:w              
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@1}
        asr (16|M0)              r4.0<1>:d     r34.0<1;1,0>:d    24:w               {Compacted,$2.dst}
        shl (16|M0)              r6.0<1>:d     r34.0<1;1,0>:d    8:w               {Compacted}
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (16|M0)              r84.0<1>:f    r4.0<1;1,0>:d                    {Compacted,I@3}
        asr (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   28:w              
        mov (16|M0)              r82.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@4}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add3 (8|M0)              r16.1<2>:ud   r4.0<1;0>:ud      r10.0<1;0>:ud     r2.4<0>:ud       {I@2}
        add3 (8|M8)              r18.1<2>:ud   r6.0<1;0>:ud      r11.0<1;0>:ud     r2.4<0>:ud       {I@2}
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M8)               r18.0<2>:d    r15.0<1;1,0>:d                  
        shl (16|M0)              r8.0<1>:d     r34.0<1;1,0>:d    16:w               {Compacted}
// x4[(token + 0) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 0 (skipped when 0 >= count); its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r20      r16     null:0  0x0            0x08803580           {A@2,$12} // wr:4+0, rd:8; load.ugm.d32x4.a64
        asr (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (16|M0)              r80.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@1}
(W)     mov (1|M0)               f1.1<1>:uw    r111.7<0;1,0>:uw                
        mov (16|M0)              r78.0<1>:f    r34.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   r88.0<1;0>:f      r26.0<1;0>:f      r84.0<1>:f       {Compacted,$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r80.0<1>:f       {F@4}
        mad (16|M0)              r88.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r78.0<1>:f       {F@4}
(~f1.1) goto (16|M0)                         L6128                  L6128                
L4472:
        add3 (16|M0)             r4.0<1>:d     r118.0<0;0>:d     r56.0<1;0>:d      1:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r111.8<0;1,0>:uw                
// x4[(token + 1) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 1 (skipped when 1 >= count); its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@2,$13} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r44.0<1;0>:f      r24.0<1;0>:f      r84.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r44.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
(~f1.1) goto (16|M0)                         L6128                  L6128                
L4720:
        add3 (16|M0)             r4.0<1>:d     r117.0<0;0>:d     r56.0<1;0>:d      1:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r111.9<0;1,0>:uw                
// x4[(token + 2) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 2 (skipped when 2 >= count); its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@2,$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r46.0<1;0>:f      r24.0<1;0>:f      r84.0<1>:f       {Compacted,$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r46.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
(~f1.1) goto (16|M0)                         L6128                  L6128                
L4968:
        add3 (16|M0)             r4.0<1>:d     r116.0<0;0>:d     r56.0<1;0>:d      1:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r111.10<0;1,0>:uw               
// x4[(token + 3) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 3 (skipped when 3 >= count); its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@2,$15} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r42.0<1;0>:f      r24.0<1;0>:f      r84.0<1>:f       {Compacted,$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r42.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
(~f1.1) goto (16|M0)                         L6128                  L6128                
L5216:
        add3 (16|M0)             r4.0<1>:d     r115.0<0;0>:d     r56.0<1;0>:d      1:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 4) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 4 (skipped when 4 >= count); its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r48.0<1;0>:f      r24.0<1;0>:f      r84.0<1>:f       {Compacted,$0.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r48.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
(~f1.0) goto (16|M0)                         L6128                  L6128                
L5448:
        add3 (16|M0)             r4.0<1>:d     r114.0<0;0>:d     r56.0<1;0>:d      1:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 5) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 5 (skipped when 5 >= count); its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r40.0<1;0>:f      r24.0<1;0>:f      r84.0<1>:f       {Compacted,$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r40.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
(~f0.1) goto (16|M0)                         L6128                  L6128                
L5680:
        add3 (16|M0)             r4.0<1>:d     r113.0<0;0>:d     r56.0<1;0>:d      1:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 6) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 6 (skipped when 6 >= count); its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r50.0<1;0>:f      r24.0<1;0>:f      r84.0<1>:f       {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r50.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
(~f0.0) goto (16|M0)                         L6128                  L6128                
L5912:
        add3 (16|M0)             r4.0<1>:d     r2.0<0;0>:d       r56.0<1;0>:d      1:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 7) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 7 (skipped when 7 >= count); its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r62.0<1;0>:f      r24.0<1;0>:f      r84.0<1>:f       {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r62.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
L6128:
        join (16|M0)                         L10376                                
L6144:
(W)     mov (1|M0)               f1.1<1>:uw    r111.6<0;1,0>:uw                
(f1.1)  goto (16|M0)                         L8160                  L8160                
L6176:
        add3 (16|M0)             r10.0<1>:d    r119.0<0;0>:d     r56.0<1;0>:d      2:w              
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@1}
        asr (16|M0)              r4.0<1>:d     r36.0<1;1,0>:d    24:w               {Compacted,$2.dst}
        shl (16|M0)              r6.0<1>:d     r36.0<1;1,0>:d    8:w               {Compacted}
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (16|M0)              r76.0<1>:f    r4.0<1;1,0>:d                    {Compacted,I@3}
        asr (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   28:w              
        mov (16|M0)              r74.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@4}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add3 (8|M0)              r16.1<2>:ud   r4.0<1;0>:ud      r10.0<1;0>:ud     r2.4<0>:ud       {I@2}
        add3 (8|M8)              r18.1<2>:ud   r6.0<1;0>:ud      r11.0<1;0>:ud     r2.4<0>:ud       {I@2}
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M8)               r18.0<2>:d    r15.0<1;1,0>:d                  
        shl (16|M0)              r8.0<1>:d     r36.0<1;1,0>:d    16:w               {Compacted}
// x4[(token + 0) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 0 (skipped when 0 >= count); its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r20      r16     null:0  0x0            0x08803580           {A@2,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        asr (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (16|M0)              r72.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@1}
(W)     mov (1|M0)               f1.1<1>:uw    r111.7<0;1,0>:uw                
        mov (16|M0)              r70.0<1>:f    r36.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   r88.0<1;0>:f      r26.0<1;0>:f      r76.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r72.0<1>:f       {F@4}
        mad (16|M0)              r88.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r70.0<1>:f       {F@4}
(~f1.1) goto (16|M0)                         L8160                  L8160                
L6504:
        add3 (16|M0)             r4.0<1>:d     r118.0<0;0>:d     r56.0<1;0>:d      2:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r111.8<0;1,0>:uw                
// x4[(token + 1) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 1 (skipped when 1 >= count); its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@2,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r44.0<1;0>:f      r24.0<1;0>:f      r76.0<1>:f       {Compacted,$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              r44.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r70.0<1>:f      
(~f1.1) goto (16|M0)                         L8160                  L8160                
L6752:
        add3 (16|M0)             r4.0<1>:d     r117.0<0;0>:d     r56.0<1;0>:d      2:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r111.9<0;1,0>:uw                
// x4[(token + 2) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 2 (skipped when 2 >= count); its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@2,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r46.0<1;0>:f      r24.0<1;0>:f      r76.0<1>:f       {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              r46.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r70.0<1>:f      
(~f1.1) goto (16|M0)                         L8160                  L8160                
L7000:
        add3 (16|M0)             r4.0<1>:d     r116.0<0;0>:d     r56.0<1;0>:d      2:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r111.10<0;1,0>:uw               
// x4[(token + 3) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 3 (skipped when 3 >= count); its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@2,$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r42.0<1;0>:f      r24.0<1;0>:f      r76.0<1>:f       {Compacted,$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              r42.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r70.0<1>:f      
(~f1.1) goto (16|M0)                         L8160                  L8160                
L7248:
        add3 (16|M0)             r4.0<1>:d     r115.0<0;0>:d     r56.0<1;0>:d      2:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 4) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 4 (skipped when 4 >= count); its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r48.0<1;0>:f      r24.0<1;0>:f      r76.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              r48.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r70.0<1>:f      
(~f1.0) goto (16|M0)                         L8160                  L8160                
L7480:
        add3 (16|M0)             r4.0<1>:d     r114.0<0;0>:d     r56.0<1;0>:d      2:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 5) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 5 (skipped when 5 >= count); its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$10} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r40.0<1;0>:f      r24.0<1;0>:f      r76.0<1>:f       {Compacted,$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              r40.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r70.0<1>:f      
(~f0.1) goto (16|M0)                         L8160                  L8160                
L7712:
        add3 (16|M0)             r4.0<1>:d     r113.0<0;0>:d     r56.0<1;0>:d      2:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 6) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 6 (skipped when 6 >= count); its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$11} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r50.0<1;0>:f      r24.0<1;0>:f      r76.0<1>:f       {Compacted,$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              r50.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r70.0<1>:f      
(~f0.0) goto (16|M0)                         L8160                  L8160                
L7944:
        add3 (16|M0)             r4.0<1>:d     r2.0<0;0>:d       r56.0<1;0>:d      2:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 7) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 7 (skipped when 7 >= count); its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$12} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r62.0<1;0>:f      r24.0<1;0>:f      r76.0<1>:f       {Compacted,$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              r62.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r70.0<1>:f      
L8160:
        join (16|M0)                         L10376                                
L8176:
(W)     mov (1|M0)               f1.1<1>:uw    r111.6<0;1,0>:uw                
(f1.1)  goto (16|M0)                         L10192                  L10192                
L8208:
        add3 (16|M0)             r10.0<1>:d    r119.0<0;0>:d     r56.0<1;0>:d      3:w              
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@1}
        asr (16|M0)              r4.0<1>:d     r38.0<1;1,0>:d    24:w               {Compacted,$2.dst}
        shl (16|M0)              r6.0<1>:d     r38.0<1;1,0>:d    8:w               {Compacted}
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (16|M0)              r68.0<1>:f    r4.0<1;1,0>:d                    {Compacted,I@3}
        asr (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   28:w              
        mov (16|M0)              r66.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@4}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add3 (8|M0)              r16.1<2>:ud   r4.0<1;0>:ud      r10.0<1;0>:ud     r2.4<0>:ud       {I@2}
        add3 (8|M8)              r18.1<2>:ud   r6.0<1;0>:ud      r11.0<1;0>:ud     r2.4<0>:ud       {I@2}
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M8)               r18.0<2>:d    r15.0<1;1,0>:d                  
        shl (16|M0)              r8.0<1>:d     r38.0<1;1,0>:d    16:w               {Compacted}
// x4[(token + 0) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 0 (skipped when 0 >= count); its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r20      r16     null:0  0x0            0x08803580           {A@2,$13} // wr:4+0, rd:8; load.ugm.d32x4.a64
        asr (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (16|M0)              r64.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@1}
(W)     mov (1|M0)               f1.1<1>:uw    r111.7<0;1,0>:uw                
        mov (16|M0)              r86.0<1>:f    r38.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   r88.0<1;0>:f      r26.0<1;0>:f      r68.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r64.0<1>:f       {F@4}
        mad (16|M0)              r88.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r86.0<1>:f       {F@4}
(~f1.1) goto (16|M0)                         L10192                  L10192                
L8536:
        add3 (16|M0)             r4.0<1>:d     r118.0<0;0>:d     r56.0<1;0>:d      3:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r111.8<0;1,0>:uw                
// x4[(token + 1) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 1 (skipped when 1 >= count); its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@2,$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r44.0<1;0>:f      r24.0<1;0>:f      r68.0<1>:f       {Compacted,$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r64.0<1>:f      
        mad (16|M0)              r44.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r86.0<1>:f      
(~f1.1) goto (16|M0)                         L10192                  L10192                
L8784:
        add3 (16|M0)             r4.0<1>:d     r117.0<0;0>:d     r56.0<1;0>:d      3:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r111.9<0;1,0>:uw                
// x4[(token + 2) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 2 (skipped when 2 >= count); its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@2,$15} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r46.0<1;0>:f      r24.0<1;0>:f      r68.0<1>:f       {Compacted,$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r64.0<1>:f      
        mad (16|M0)              r46.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r86.0<1>:f      
(~f1.1) goto (16|M0)                         L10192                  L10192                
L9032:
        add3 (16|M0)             r4.0<1>:d     r116.0<0;0>:d     r56.0<1;0>:d      3:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r111.10<0;1,0>:uw               
// x4[(token + 3) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 3 (skipped when 3 >= count); its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@2,$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r42.0<1;0>:f      r24.0<1;0>:f      r68.0<1>:f       {Compacted,$0.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r64.0<1>:f      
        mad (16|M0)              r42.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r86.0<1>:f      
(~f1.1) goto (16|M0)                         L10192                  L10192                
L9280:
        add3 (16|M0)             r4.0<1>:d     r115.0<0;0>:d     r56.0<1;0>:d      3:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 4) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 4 (skipped when 4 >= count); its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r48.0<1;0>:f      r24.0<1;0>:f      r68.0<1>:f       {Compacted,$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r64.0<1>:f      
        mad (16|M0)              r48.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r86.0<1>:f      
(~f1.0) goto (16|M0)                         L10192                  L10192                
L9512:
        add3 (16|M0)             r4.0<1>:d     r114.0<0;0>:d     r56.0<1;0>:d      3:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 5) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 5 (skipped when 5 >= count); its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r40.0<1;0>:f      r24.0<1;0>:f      r68.0<1>:f       {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r64.0<1>:f      
        mad (16|M0)              r40.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r86.0<1>:f      
(~f0.1) goto (16|M0)                         L10192                  L10192                
L9744:
        add3 (16|M0)             r4.0<1>:d     r113.0<0;0>:d     r56.0<1;0>:d      3:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 6) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 6 (skipped when 6 >= count); its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r50.0<1;0>:f      r24.0<1;0>:f      r68.0<1>:f       {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r64.0<1>:f      
        mad (16|M0)              r50.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r86.0<1>:f      
(~f0.0) goto (16|M0)                         L10192                  L10192                
L9976:
        add3 (16|M0)             r4.0<1>:d     r2.0<0;0>:d       r56.0<1;0>:d      3:w              
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r2.4<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// x4[(token + 7) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 7 (skipped when 7 >= count); its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08803580           {A@1,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r62.0<1;0>:f      r24.0<1;0>:f      r68.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r64.0<1>:f      
        mad (16|M0)              r62.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r86.0<1>:f      
L10192:
        join (16|M0)                         L10376                                
L10208:
        and (16|M0)   (eq)f1.1   null<1>:d     r92.0<1;1,0>:d    2:w              
        add (16|M0)              r90.0<1>:d    r90.0<1;1,0>:d    16:w               {Compacted}
(f1.1)  sel (16|M0)              r3.0<1>:hf    r121.0<1;1,0>:hf  r120.0<1;1,0>:hf
        cmp (16|M0)   (lt)f1.1   null<1>:d     r90.0<1;1,0>:ud   r111.7<0;1,0>:ud {A@1}
        mov (8|M0)               r4.0<1>:f     r3.0<1;1,0>:hf                  
        mov (8|M8)               r5.0<1>:f     r3.8<1;1,0>:hf                  
        mad (16|M0)              r94.0<1>:f    r94.0<1;0>:f      r4.0<1;0>:f       r88.0<1>:f       {Compacted,F@1}
        mad (16|M0)              r96.0<1>:f    r96.0<1;0>:f      r4.0<1;0>:f       r44.0<1>:f       {Compacted}
        mad (16|M0)              r98.0<1>:f    r98.0<1;0>:f      r4.0<1;0>:f       r46.0<1>:f       {Compacted}
        mad (16|M0)              r100.0<1>:f   r100.0<1;0>:f     r4.0<1;0>:f       r42.0<1>:f       {Compacted}
        mad (16|M0)              r102.0<1>:f   r102.0<1;0>:f     r4.0<1;0>:f       r48.0<1>:f       {Compacted}
        mad (16|M0)              r104.0<1>:f   r104.0<1;0>:f     r4.0<1;0>:f       r40.0<1>:f       {Compacted}
        mad (16|M0)              r106.0<1>:f   r106.0<1;0>:f     r4.0<1;0>:f       r50.0<1>:f       {Compacted}
        mad (16|M0)              r108.0<1>:f   r108.0<1;0>:f     r4.0<1;0>:f       r62.0<1>:f       {Compacted}
// Next panel while panel < panels. After the last word of each token: partial dots are folded in, sum = fma(partial, scale, sum).
(f1.1)  goto.b (16|M0)                       L10376                  L1112                
// After the loop: reduce each token's sum over the 16 lanes in Vulkan's subgroupAdd order ((a0+a1)+(a2+a3))+((a4+a5)+(a6+a7)) plus lanes 8..15; lane 0 stores y[(token + t) * n + row] when t < count.
L10376:
        join (16|M0)                         L14360                                
L10392:
(W)     cmp (16|M0)   (ne)f0.0   null<1>:d     r123.0<0;1,0>:d   r111.0<0;1,0>:d 
(W)     mov (4|M0)               r14.0<1>:f    r94.0<1;1,0>:f                   {F@7}
(W)     mov (4|M0)               r13.4<1>:f    r94.4<1;1,0>:f                  
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r112.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r13.0<1>:f    r95.0<1;1,0>:f                  
(W)     mov (4|M0)               r111.4<1>:ud  r95.4<1;1,0>:ud                 
(~f0.0) goto (16|M0)                         L10856                  L10856                
L10504:
(W)     mul (1|M0)               acc0.0<1>:d   r111.0<0;1,0>:d   r2.6<0;1,0>:uw   {Compacted}
(W)     add (1|M0)               r2.4<1>:f     r14.0<0;1,0>:f    r14.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.5<1>:f     r14.2<0;1,0>:f    r14.3<0;1,0>:f  
(W)     mach (1|M0)              r9.0<1>:d     r111.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r3.1<1>:f     r13.4<0;1,0>:f    r13.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r3.2<1>:f     r13.6<0;1,0>:f    r13.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@3}
(W)     add (1|M0)               r2.4<1>:d     r9.0<0;1,0>:d     r111.1<0;1,0>:d  {A@1}
(W)     add (1|M0)               r5.1<1>:f     r13.0<0;1,0>:f    r13.1<0;1,0>:f  
(W)     add (1|M0)               r5.2<1>:f     r13.2<0;1,0>:f    r13.3<0;1,0>:f  
(W)     add (1|M0)               r6.1<1>:f     r111.4<0;1,0>:f   r111.5<0;1,0>:f 
(W)     add (1|M0)               r6.2<1>:f     r111.6<0;1,0>:f   r111.7<0;1,0>:f 
(W)     add (1|M0)               r4.0<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f   
(W)     shl (1|M0)               r2.5<1>:d     r2.4<0;1,0>:d     2:w               {I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.2<0;1,0>:f    {F@4}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@3}
(W)     addc (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,A@1}
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r2.4<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:d    r4.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r3.0<0;0>:ud      r1.7<0>:ud       {I@2}
// Store y[(token + 0) * n + row] (float, lane 0 only, if 0 < count).
(W)     send.ugm (1|M0)          null     r12     r10:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10856:
        join (16|M0)                         L14360                                
L10872:
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r111.2<0;1,0>:ud  0x1:uw             
(W)     mov (4|M0)               r15.0<1>:f    r96.0<1;1,0>:f                  
(W)     mov (4|M0)               r13.4<1>:f    r96.4<1;1,0>:f                  
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:w     r112.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r13.0<1>:f    r97.0<1;1,0>:f                  
(W)     mov (4|M0)               r111.4<1>:ud  r97.4<1;1,0>:ud                 
(~f1.1) goto (16|M0)                         L11344                  L11344                
L10984:
(W)     add (1|M0)               r2.4<1>:f     r15.0<0;1,0>:f    r15.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.5<1>:f     r15.2<0;1,0>:f    r15.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r13.4<0;1,0>:f    r13.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r3.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.4<1>:d     r111.0<0;1,0>:d   1:w               {Compacted,F@1}
(W)     add (1|M0)               r3.2<1>:f     r13.6<0;1,0>:f    r13.7<0;1,0>:f  
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     add (1|M0)               r4.0<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     mach (1|M0)              r9.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d   
(W)     add (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r9.0<0;1,0>:d     r111.1<0;1,0>:d  {Compacted,A@1}
(W)     add (1|M0)               r5.1<1>:f     r13.0<0;1,0>:f    r13.1<0;1,0>:f  
(W)     add (1|M0)               r5.2<1>:f     r13.2<0;1,0>:f    r13.3<0;1,0>:f  
(W)     add (1|M0)               r6.1<1>:f     r111.4<0;1,0>:f   r111.5<0;1,0>:f 
(W)     add (1|M0)               r6.2<1>:f     r111.6<0;1,0>:f   r111.7<0;1,0>:f 
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r11.0<1>:ud   r3.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$6.src}
(W)     mov (1|M0)               r14.0<2>:d    r11.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r4.0<0;0>:ud      r1.7<0>:ud       {I@2}
// Store y[(token + 1) * n + row] (float, lane 0 only, if 1 < count).
(W)     send.ugm (1|M0)          null     r14     r10:1   0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11344:
        join (16|M0)                         L14360                                
L11360:
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r111.2<0;1,0>:ud  0x2:uw             
(W)     mov (4|M0)               r15.0<1>:f    r98.0<1;1,0>:f                  
(W)     mov (4|M0)               r13.4<1>:f    r98.4<1;1,0>:f                  
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r112.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r13.0<1>:f    r99.0<1;1,0>:f                  
(W)     mov (4|M0)               r111.4<1>:ud  r99.4<1;1,0>:ud                 
(~f1.0) goto (16|M0)                         L11840                  L11840                
L11472:
(W)     add (1|M0)               r2.4<1>:f     r15.0<0;1,0>:f    r15.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.5<1>:f     r15.2<0;1,0>:f    r15.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r13.4<0;1,0>:f    r13.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r3.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.4<1>:d     r111.0<0;1,0>:d   2:w               {Compacted,F@1}
(W)     add (1|M0)               r3.2<1>:f     r13.6<0;1,0>:f    r13.7<0;1,0>:f  
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     add (1|M0)               r4.0<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     mach (1|M0)              r9.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d   
(W)     add (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r9.0<0;1,0>:d     r111.1<0;1,0>:d  {Compacted,A@1}
(W)     add (1|M0)               r5.1<1>:f     r13.0<0;1,0>:f    r13.1<0;1,0>:f  
(W)     add (1|M0)               r5.2<1>:f     r13.2<0;1,0>:f    r13.3<0;1,0>:f  
(W)     add (1|M0)               r6.1<1>:f     r111.4<0;1,0>:f   r111.5<0;1,0>:f 
(W)     add (1|M0)               r6.2<1>:f     r111.6<0;1,0>:f   r111.7<0;1,0>:f 
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r11.0<1>:ud   r3.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$6.src}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (1|M0)               r14.0<2>:d    r11.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r4.0<0;0>:ud      r1.7<0>:ud       {I@2}
// Store y[(token + 2) * n + row] (float, lane 0 only, if 2 < count).
(W)     send.ugm (1|M0)          null     r14     r10:1   0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11840:
        join (16|M0)                         L14360                                
L11856:
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r111.2<0;1,0>:ud  0x3:uw             
(W)     mov (4|M0)               r15.0<1>:f    r100.0<1;1,0>:f                 
(W)     mov (4|M0)               r13.4<1>:f    r100.4<1;1,0>:f                 
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:w     r112.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r13.0<1>:f    r101.0<1;1,0>:f                 
(W)     mov (4|M0)               r111.4<1>:ud  r101.4<1;1,0>:ud                
(~f0.1) goto (16|M0)                         L12344                  L12344                
L11968:
(W)     add (1|M0)               r2.4<1>:f     r15.0<0;1,0>:f    r15.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.5<1>:f     r15.2<0;1,0>:f    r15.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r13.4<0;1,0>:f    r13.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r3.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.4<1>:d     r111.0<0;1,0>:d   3:w               {Compacted,F@1}
(W)     add (1|M0)               r3.2<1>:f     r13.6<0;1,0>:f    r13.7<0;1,0>:f  
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     add (1|M0)               r4.0<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     mach (1|M0)              r9.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d   
(W)     add (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r9.0<0;1,0>:d     r111.1<0;1,0>:d  {Compacted,A@1}
(W)     add (1|M0)               r5.1<1>:f     r13.0<0;1,0>:f    r13.1<0;1,0>:f  
(W)     add (1|M0)               r5.2<1>:f     r13.2<0;1,0>:f    r13.3<0;1,0>:f  
(W)     add (1|M0)               r6.1<1>:f     r111.4<0;1,0>:f   r111.5<0;1,0>:f 
(W)     add (1|M0)               r6.2<1>:f     r111.6<0;1,0>:f   r111.7<0;1,0>:f 
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r11.0<1>:ud   r3.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$6.src}
        sync.allrd                           ($7,$8)                
(W)     mov (1|M0)               r14.0<2>:d    r11.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r4.0<0;0>:ud      r1.7<0>:ud       {I@2}
// Store y[(token + 3) * n + row] (float, lane 0 only, if 3 < count).
(W)     send.ugm (1|M0)          null     r14     r10:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12344:
        join (16|M0)                         L14360                                
L12360:
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r111.2<0;1,0>:ud  0x4:uw             
(W)     mov (4|M0)               r15.0<1>:f    r102.0<1;1,0>:f                 
(W)     mov (4|M0)               r13.4<1>:f    r102.4<1;1,0>:f                 
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r112.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r13.0<1>:f    r103.0<1;1,0>:f                 
(W)     mov (4|M0)               r111.4<1>:ud  r103.4<1;1,0>:ud                
(~f0.0) goto (16|M0)                         L12848                  L12848                
L12472:
(W)     add (1|M0)               r2.4<1>:f     r15.0<0;1,0>:f    r15.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.5<1>:f     r15.2<0;1,0>:f    r15.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r13.4<0;1,0>:f    r13.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r3.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.4<1>:d     r111.0<0;1,0>:d   4:w               {Compacted,F@1}
(W)     add (1|M0)               r3.2<1>:f     r13.6<0;1,0>:f    r13.7<0;1,0>:f  
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     add (1|M0)               r4.0<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     mach (1|M0)              r9.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d   
(W)     add (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r9.0<0;1,0>:d     r111.1<0;1,0>:d  {Compacted,A@1}
(W)     add (1|M0)               r5.1<1>:f     r13.0<0;1,0>:f    r13.1<0;1,0>:f  
(W)     add (1|M0)               r5.2<1>:f     r13.2<0;1,0>:f    r13.3<0;1,0>:f  
(W)     add (1|M0)               r6.1<1>:f     r111.4<0;1,0>:f   r111.5<0;1,0>:f 
(W)     add (1|M0)               r6.2<1>:f     r111.6<0;1,0>:f   r111.7<0;1,0>:f 
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r11.0<1>:ud   r3.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$6.src}
        sync.allrd                           ($7,$8,$9)                
(W)     mov (1|M0)               r14.0<2>:d    r11.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r4.0<0;0>:ud      r1.7<0>:ud       {I@2}
// Store y[(token + 4) * n + row] (float, lane 0 only, if 4 < count).
(W)     send.ugm (1|M0)          null     r14     r10:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12848:
        join (16|M0)                         L14360                                
L12864:
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r111.2<0;1,0>:ud  0x5:uw             
(W)     mov (4|M0)               r15.0<1>:f    r104.0<1;1,0>:f                 
(W)     mov (4|M0)               r13.4<1>:f    r104.4<1;1,0>:f                 
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:w     r112.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r13.0<1>:f    r105.0<1;1,0>:f                 
(W)     mov (4|M0)               r111.4<1>:ud  r105.4<1;1,0>:ud                
(~f1.1) goto (16|M0)                         L13352                  L13352                
L12976:
(W)     add (1|M0)               r2.4<1>:f     r15.0<0;1,0>:f    r15.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.5<1>:f     r15.2<0;1,0>:f    r15.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r13.4<0;1,0>:f    r13.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r3.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.4<1>:d     r111.0<0;1,0>:d   5:w               {Compacted,F@1}
(W)     add (1|M0)               r3.2<1>:f     r13.6<0;1,0>:f    r13.7<0;1,0>:f  
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     add (1|M0)               r4.0<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     mach (1|M0)              r9.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d   
(W)     add (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r9.0<0;1,0>:d     r111.1<0;1,0>:d  {Compacted,A@1}
(W)     add (1|M0)               r5.1<1>:f     r13.0<0;1,0>:f    r13.1<0;1,0>:f  
(W)     add (1|M0)               r5.2<1>:f     r13.2<0;1,0>:f    r13.3<0;1,0>:f  
(W)     add (1|M0)               r6.1<1>:f     r111.4<0;1,0>:f   r111.5<0;1,0>:f 
(W)     add (1|M0)               r6.2<1>:f     r111.6<0;1,0>:f   r111.7<0;1,0>:f 
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r11.0<1>:ud   r3.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$6.src}
        sync.allrd                           ($7,$8,$9,$10)                
(W)     mov (1|M0)               r14.0<2>:d    r11.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r4.0<0;0>:ud      r1.7<0>:ud       {I@2}
// Store y[(token + 5) * n + row] (float, lane 0 only, if 5 < count).
(W)     send.ugm (1|M0)          null     r14     r10:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13352:
        join (16|M0)                         L14360                                
L13368:
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r111.2<0;1,0>:ud  0x6:uw             
(W)     mov (4|M0)               r15.0<1>:f    r106.0<1;1,0>:f                 
(W)     mov (4|M0)               r13.4<1>:f    r106.4<1;1,0>:f                 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r112.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r13.0<1>:f    r107.0<1;1,0>:f                 
(W)     mov (4|M0)               r111.4<1>:ud  r107.4<1;1,0>:ud                
(~f1.0) goto (16|M0)                         L13856                  L13856                
L13480:
(W)     add (1|M0)               r2.4<1>:f     r15.0<0;1,0>:f    r15.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.5<1>:f     r15.2<0;1,0>:f    r15.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r13.4<0;1,0>:f    r13.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r3.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.4<1>:d     r111.0<0;1,0>:d   6:w               {Compacted,F@1}
(W)     add (1|M0)               r3.2<1>:f     r13.6<0;1,0>:f    r13.7<0;1,0>:f  
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     add (1|M0)               r4.0<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     mach (1|M0)              r9.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d   
(W)     add (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r9.0<0;1,0>:d     r111.1<0;1,0>:d  {Compacted,A@1}
(W)     add (1|M0)               r5.1<1>:f     r13.0<0;1,0>:f    r13.1<0;1,0>:f  
(W)     add (1|M0)               r5.2<1>:f     r13.2<0;1,0>:f    r13.3<0;1,0>:f  
(W)     add (1|M0)               r6.1<1>:f     r111.4<0;1,0>:f   r111.5<0;1,0>:f 
(W)     add (1|M0)               r6.2<1>:f     r111.6<0;1,0>:f   r111.7<0;1,0>:f 
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r11.0<1>:ud   r3.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$6.src}
        sync.allrd                           ($7,$8,$9,$10,$11)                
(W)     mov (1|M0)               r14.0<2>:d    r11.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r4.0<0;0>:ud      r1.7<0>:ud       {I@2}
// Store y[(token + 6) * n + row] (float, lane 0 only, if 6 < count).
(W)     send.ugm (1|M0)          null     r14     r10:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13856:
        join (16|M0)                         L14360                                
L13872:
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r111.2<0;1,0>:ud  0x7:uw             
(W)     mov (4|M0)               r15.0<1>:f    r108.0<1;1,0>:f                 
(W)     mov (4|M0)               r13.4<1>:f    r108.4<1;1,0>:f                 
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:w     r112.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r13.0<1>:f    r109.0<1;1,0>:f                 
(W)     mov (4|M0)               r111.4<1>:ud  r109.4<1;1,0>:ud                
(~f0.1) goto (16|M0)                         L14360                  L14360                
L13984:
(W)     add (1|M0)               r2.4<1>:f     r15.0<0;1,0>:f    r15.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.5<1>:f     r15.2<0;1,0>:f    r15.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r13.4<0;1,0>:f    r13.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r3.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.4<1>:d     r111.0<0;1,0>:d   7:w               {Compacted,F@1}
(W)     add (1|M0)               r3.2<1>:f     r13.6<0;1,0>:f    r13.7<0;1,0>:f  
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     add (1|M0)               r4.0<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     mach (1|M0)              r9.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d   
(W)     add (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r9.0<0;1,0>:d     r111.1<0;1,0>:d  {Compacted,A@1}
(W)     add (1|M0)               r5.1<1>:f     r13.0<0;1,0>:f    r13.1<0;1,0>:f  
(W)     add (1|M0)               r5.2<1>:f     r13.2<0;1,0>:f    r13.3<0;1,0>:f  
(W)     add (1|M0)               r6.1<1>:f     r111.4<0;1,0>:f   r111.5<0;1,0>:f 
(W)     add (1|M0)               r6.2<1>:f     r111.6<0;1,0>:f   r111.7<0;1,0>:f 
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r11.0<1>:ud   r3.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$6.src}
        sync.allrd                           ($7,$8,$9,$10,$11,$12)                
(W)     mov (1|M0)               r14.0<2>:d    r11.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r4.0<0;0>:ud      r1.7<0>:ud       {I@2}
// Store y[(token + 7) * n + row] (float, lane 0 only, if 7 < count).
(W)     send.ugm (1|M0)          null     r14     r10:1   0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14360:
        join (16|M0)                         L14376                                
L14376:
(W)     mov (8|M0)               r127.0<1>:f   r110.0<1;1,0>:f                  {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14400:
(W)     mov (16|M0)              null<1>:ud    0x315A0F10:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4D8814EC:ud                             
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
