// dense_exact8: batched Q8_0 projection in FP32 for the wide draft checks (port of shaders/dense_prefill.comp, INKLING_DENSE_PREFILL_SIMD; source shaders/ze/dense_exact8.cl).
// Like dense_exact with eight tokens per group instead of four: grid ((n + 7) / 8, (m + 7) / 8), one subgroup of 16 per output row, eight rows per workgroup of 128,
// lane = panel within a 16-panel stride (lane, lane + 16, ...). Per panel and token: four word dots (bytes 3..0, a fma each, from a zero start), then sum = fma(dot, scale, sum),
// so every token keeps the arithmetic order of the single-token decode and the results equal dense_exact's per token. Every token of the group is computed; rows past step[1] read padded activation rows and are never stored.
// Stateless 64-bit addressing; each weight panel (16 bytes per lane) and scale is loaded once and used by all live tokens, whose activation float4 (x4[token * k/4 + panel * 4 + word]) are loaded per word.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
// 
// Prologue (compiler boilerplate): read the cross-thread arguments (k, n and the buffer pointers).
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     shl (1|M0)               r2.4<1>:d     r3.1<0;1,0>:d     3:w               {I@3}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r2.1<2>:ud    r4.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r2.5<1>:d     r3.8<0;1,0>:ub    r2.4<0;1,0>:d   
// tokens = step[1]: the live token count (scalar load).
(W)     send.ugm (1|M0)          r108     r2      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r2.4<1>:d     r3.6<0;1,0>:d     3:w               {$1.src}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r2.4<0;1,0>:ud    r108.0<0;1,0>:ud {I@1}
(W&f1.1) cmp (16|M0)  (lt)f1.1   null<1>:d     r2.5<0;1,0>:ud    r2.3<0;1,0>:ud  
// Leave when row = group x * 8 + subgroup >= n or token = group y * 8 >= tokens (uniform per subgroup).
(~f1.1) goto (16|M0)                         L12064                  L12064                
// Lane id, panels = k / 16, count = min(8, tokens - token); sums (one float per lane and token) start at zero; lanes with lane >= panels skip the loop.
L280:
(W)     mov (8|M0)               r98.0<1>:w    0x76543210:v                              
(W)     shr (1|M0)               r99.3<1>:ud   r2.2<0;1,0>:ud    4:w              
(W)     add (8|M0)               r98.8<1>:w    r98.0<1;1,0>:w    8:w               {I@2}
(W)     add (1|M0)               r99.4<1>:d    r108.0<0;1,0>:d   -r2.4<0;1,0>:d  
        mov (16|M0)              r54.0<1>:d    r98.0<1;1,0>:uw                  {I@2}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r99.3<0;1,0>:ud   r54.0<1;1,0>:ud  {I@1}
(f0.0)  goto (16|M0)                         L504                  L504                
L392:
        mov (16|M0)              r76.0<1>:ud   0x0:ud                             
        mov (16|M0)              r74.0<1>:ud   0x0:ud                             
        mov (16|M0)              r72.0<1>:ud   0x0:ud                             
        mov (16|M0)              r70.0<1>:ud   0x0:ud                             
        mov (16|M0)              r68.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r60.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L504                  L8344                
L504:
        join (16|M0)                         L8344                                
L520:
(W)     shr (1|M0)               r2.0<1>:ud    r2.2<0;1,0>:ud    2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.5<0;1,0>:d     r99.6<0;1,0>:uw 
(W)     add (1|M0)               r2.1<1>:d     r2.4<0;1,0>:d     1:w              
(W)     mach (1|M0)              r107.0<1>:d   r2.5<0;1,0>:d     r99.3<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r106.0<1>:d   r2.4<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r105.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r2.4<0;1,0>:d     2:w              
        mov (16|M0)              r76.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r104.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r2.4<0;1,0>:d     3:w              
        mov (16|M0)              r74.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r103.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r2.4<0;1,0>:d     4:w              
        mov (16|M0)              r72.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r102.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r2.4<0;1,0>:d     5:w              
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r101.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r2.4<0;1,0>:d     6:w              
        mov (16|M0)              r68.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r100.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r2.4<0;1,0>:d     7:w              
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r60.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@1}
(W)     mov (1|M0)               r99.2<1>:d    r1.4<0;1,0>:d                   
(W)     mov (1|M0)               r99.1<1>:d    r1.5<0;1,0>:d                   
(W)     mov (1|M0)               r2.7<1>:d     r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r2.6<1>:d     r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted}
(W)     mach (1|M0)              r99.0<1>:d    r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r2.1<1>:d     r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r2.0<1>:d     r1.1<0;1,0>:d                   
// Loop over panel = lane, lane + 16, ... < panels.
L976:
        add (16|M0)              r56.0<1>:d    r107.0<0;1,0>:d   r54.0<1;1,0>:d   {Compacted}
        and (16|M0)              r6.0<1>:d     r56.0<1;1,0>:d    -4:w               {Compacted,I@1}
        addc (8|M0)              r50.0<1>:ud   r99.2<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M0)              r4.0<1>:d     r54.0<1;1,0>:d    2:w               {Compacted}
        shl (16|M0)              r8.0<1>:d     r56.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r51.0<1>:ud   r99.2<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r20.0<1>:d    r106.0<0;1,0>:d   r4.0<1;1,0>:d    {Compacted,I@4}
        mov (8|M8)               r53.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r8.0<1;1,0>:ud    r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r12.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r9.0<1;1,0>:ud    r2.7<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r38.0<1>:d    r105.0<0;1,0>:d   r4.0<1;1,0>:d    {Compacted}
        mov (8|M8)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r12.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r38.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r13.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r32.0<1>:d    r104.0<0;1,0>:d   r4.0<1;1,0>:d    {Compacted}
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r8.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r12.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r9.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r28.0<1>:d    r103.0<0;1,0>:d   r4.0<1;1,0>:d    {Compacted}
        mov (8|M8)               r41.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r12.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r28.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r13.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        mov (8|M8)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r8.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r38.0<1>:ud   r38.0<1;1,0>:ud   28:w              
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r9.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   28:w              
        add3 (8|M0)              r14.1<2>:ud   r10.0<1;0>:ud     r8.0<1;0>:ud      r2.6<0>:ud       {I@1}
        add3 (8|M8)              r16.1<2>:ud   r11.0<1;0>:ud     r9.0<1;0>:ud      r2.6<0>:ud      
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M8)               r16.0<2>:d    r7.0<1;1,0>:d                   
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   28:w              
// weights: row panel, 16 bytes per lane (one uint4), contiguous across the 16 lanes
        send.ugm (16|M0)         r6       r14     null:0  0x0            0x08803580           {A@2,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   28:w              
        mov (8|M8)               r45.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r22.1<2>:ud   r44.0<1;0>:ud     r20.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M8)              r24.1<2>:ud   r35.0<1;0>:ud     r21.0<1;0>:ud     r2.0<0>:ud      
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r14.1<2>:ud   r40.0<1;0>:ud     r32.0<1;0>:ud     r2.0<0>:ud       {I@5}
        add3 (8|M8)              r16.1<2>:ud   r43.0<1;0>:ud     r33.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M0)              r46.1<2>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r2.0<0>:ud       {I@6}
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M8)              r48.1<2>:ud   r45.0<1;0>:ud     r29.0<1;0>:ud     r2.0<0>:ud       {I@7}
        mov (8|M8)               r24.0<2>:d    r19.0<1;1,0>:d                  
        add3 (8|M8)              r20.1<2>:ud   r41.0<1;0>:ud     r39.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r14.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r16.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r46.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r48.0<2>:d    r27.0<1;1,0>:d                  
        add3 (8|M0)              r18.1<2>:ud   r42.0<1;0>:ud     r38.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r20.0<2>:d    r37.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r36.0<1;1,0>:d                  
// x4[(token + 0) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 0; its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r38      r22     null:0  0x0            0x08803580           {A@3,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 1) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 1; its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r30      r18     null:0  0x0            0x08803580           {A@1,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 2) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 2; its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 3) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 3; its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r14      r46     null:0  0x0            0x08803580           {$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add (8|M0)               r46.1<2>:ud   r52.0<1;1,0>:ud   r99.1<0;1,0>:ud  {$6.src}
        add (8|M8)               r48.1<2>:ud   r53.0<1;1,0>:ud   r99.1<0;1,0>:ud 
        mov (8|M0)               r46.0<2>:d    r50.0<1;1,0>:d                  
        mov (8|M8)               r48.0<2>:d    r51.0<1;1,0>:d                  
        and (16|M0)   (eq)f1.0   null<1>:d     r56.0<1;1,0>:d    2:w              
// scale: the half pair of (panel / 2) / 2 for this row's block (one dword per two blocks)
        send.ugm (16|M0)         r78      r46     null:0  0x0            0x08200580           {A@2,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        add (16|M0)              r54.0<1>:d    r54.0<1;1,0>:d    16:w               {Compacted}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r54.0<1;1,0>:ud   r99.3<0;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,$7.src}
        shl (16|M0)              r46.0<1>:d    r6.0<1;1,0>:d     8:w               {Compacted,$2.dst}
        asr (16|M0)              r48.0<1>:d    r6.0<1;1,0>:d     24:w               {Compacted}
        shl (16|M0)              r64.0<1>:d    r6.0<1;1,0>:d     16:w               {Compacted}
        asr (16|M0)              r46.0<1>:d    r46.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r52.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r64.0<1>:d    r64.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r50.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r48.0<1>:f    r64.0<1;1,0>:d                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   r2.2<0;0>:f       r44.0<1;0>:f      r52.0<1>:f       {Compacted,F@3}
        mad (16|M0)              r46.0<1>:f    r2.2<0;0>:f       r36.0<1;0>:f      r52.0<1>:f       {Compacted,$4.dst}
        mad (16|M0)              acc2.0<1>:f   r2.2<0;0>:f       r28.0<1;0>:f      r52.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              r28.0<1>:f    r2.2<0;0>:f       r20.0<1;0>:f      r52.0<1>:f       {Compacted,$6.dst}
        mad (16|M0)              r36.0<1>:f    acc0.0<1;0>:f     r42.0<1;0>:f      r50.0<1>:f       {F@6}
        mad (16|M0)              r20.0<1>:f    acc2.0<1;0>:f     r26.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   r46.0<1;0>:f      r34.0<1;0>:f      r50.0<1>:f       {Compacted,F@5}
        mad (16|M0)              acc2.0<1>:f   r28.0<1;0>:f      r18.0<1;0>:f      r50.0<1>:f       {Compacted,F@4}
        mov (16|M0)              r46.0<1>:f    r6.0<4;1,0>:b                   
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r48.0<1>:f      
        mad (16|M0)              r32.0<1>:f    r20.0<1;0>:f      r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@5}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r48.0<1>:f      
        add (16|M0)              r20.0<1>:d    r102.0<0;1,0>:d   r4.0<1;1,0>:d    {Compacted,F@2}
        mad (16|M0)              r80.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r46.0<1>:f      
        shl (16|M0)              r14.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,A@1}
        mad (16|M0)              r88.0<1>:f    acc0.0<1;0>:f     r30.0<1;0>:f      r46.0<1>:f      
        add (16|M0)              r16.0<1>:d    r101.0<0;1,0>:d   r4.0<1;1,0>:d    {Compacted}
        addc (8|M0)              r18.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mad (16|M0)              acc2.0<1>:f   r36.0<1;0>:f      r40.0<1;0>:f      r48.0<1>:f       {Compacted}
        mad (16|M0)              r84.0<1>:f    r32.0<1;0>:f      r22.0<1;0>:f      r46.0<1>:f       {Compacted}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@2}
        shl (16|M0)              r22.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,A@1}
        addc (8|M8)              r19.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r32.0<1>:d    r100.0<0;1,0>:d   r4.0<1;1,0>:d    {Compacted}
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        mad (16|M0)              r92.0<1>:f    acc2.0<1;0>:f     r38.0<1;0>:f      r46.0<1>:f      
        shl (16|M0)              r24.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r15.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r28.0<1>:d    r99.0<0;1,0>:d    r4.0<1;1,0>:d    {Compacted}
        mov (8|M8)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r24.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r22.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r25.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        mov (8|M8)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   28:w              
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   28:w              
        add3 (8|M8)              r24.1<2>:ud   r35.0<1;0>:ud     r21.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M0)              r22.1<2>:ud   r40.0<1;0>:ud     r20.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r41.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r24.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M8)              r20.1<2>:ud   r37.0<1;0>:ud     r17.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M0)              r18.1<2>:ud   r38.0<1;0>:ud     r16.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r20.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M0)              r62.1<2>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M8)              r64.1<2>:ud   r41.0<1;0>:ud     r29.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M8)              r16.1<2>:ud   r39.0<1;0>:ud     r33.0<1;0>:ud     r2.0<0>:ud      
// x4[(token + 4) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 4; its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r38      r22     null:0  0x0            0x08803580           {A@1,$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add3 (8|M0)              r14.1<2>:ud   r36.0<1;0>:ud     r32.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r62.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r64.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M8)               r16.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r14.0<2>:d    r30.0<1;1,0>:d                  
// x4[(token + 5) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 5; its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r30      r18     null:0  0x0            0x08803580           {A@1,$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 6) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 6; its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {$10} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 7) * (k / 4) + panel * 4 + 0]: activation float4 of word 0, token 7; its four bytes of word 0 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r14      r62     null:0  0x0            0x08803580           {$11} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shl (16|M0)              r64.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted,$11.src}
        asr (16|M0)              r64.0<1>:d    r64.0<1;1,0>:d    24:w               {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r2.2<0;0>:f       r44.0<1;0>:f      r52.0<1>:f       {Compacted,$8.dst}
        mad (16|M0)              acc2.0<1>:f   r2.2<0;0>:f       r36.0<1;0>:f      r52.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              r36.0<1>:f    r2.2<0;0>:f       r28.0<1;0>:f      r52.0<1>:f       {Compacted,$10.dst}
        mad (16|M0)              r28.0<1>:f    r2.2<0;0>:f       r20.0<1;0>:f      r52.0<1>:f       {Compacted,$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              r34.0<1>:f    r36.0<1;0>:f      r26.0<1;0>:f      r50.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r26.0<1>:f    r28.0<1;0>:f      r18.0<1;0>:f      r50.0<1>:f       {Compacted,F@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r48.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r48.0<1>:f      
        mad (16|M0)              r32.0<1>:f    r34.0<1;0>:f      r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r90.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r46.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   r26.0<1;0>:f      r16.0<1;0>:f      r48.0<1>:f       {Compacted,F@5}
        add3 (16|M0)             r20.0<1>:d    r106.0<0;0>:d     r4.0<1;0>:d       1:w              
        mad (16|M0)              r82.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r46.0<1>:f      
        shl (16|M0)              r14.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,A@1}
        mad (16|M0)              r94.0<1>:f    acc0.0<1;0>:f     r38.0<1;0>:f      r46.0<1>:f      
        add3 (16|M0)             r16.0<1>:d    r105.0<0;0>:d     r4.0<1;0>:d       1:w              
        addc (8|M0)              r18.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mad (16|M0)              r86.0<1>:f    r32.0<1;0>:f      r22.0<1;0>:f      r46.0<1>:f       {Compacted}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r22.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,A@1}
        addc (8|M8)              r19.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r32.0<1>:d    r104.0<0;0>:d     r4.0<1;0>:d       1:w              
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shl (16|M0)              r24.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r28.0<1>:d    r103.0<0;0>:d     r4.0<1;0>:d       1:w              
        mov (8|M8)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r24.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r22.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r25.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        mov (8|M8)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   28:w              
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   28:w              
        mov (8|M8)               r41.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r24.1<2>:ud   r35.0<1;0>:ud     r21.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M0)              r22.1<2>:ud   r40.0<1;0>:ud     r20.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M0)              r46.1<2>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r2.0<0>:ud       {I@4}
        mov (8|M8)               r24.0<2>:d    r19.0<1;1,0>:d                  
        add3 (8|M8)              r48.1<2>:ud   r41.0<1;0>:ud     r29.0<1;0>:ud     r2.0<0>:ud       {I@5}
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M8)              r20.1<2>:ud   r37.0<1;0>:ud     r17.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r46.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r48.0<2>:d    r27.0<1;1,0>:d                  
        add3 (8|M0)              r18.1<2>:ud   r38.0<1;0>:ud     r16.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r20.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M8)              r16.1<2>:ud   r39.0<1;0>:ud     r33.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M0)              r14.1<2>:ud   r36.0<1;0>:ud     r32.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r16.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r14.0<2>:d    r30.0<1;1,0>:d                  
// x4[(token + 0) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 0; its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r38      r22     null:0  0x0            0x08803580           {A@4,$12} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 1) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 1; its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r30      r18     null:0  0x0            0x08803580           {A@1,$13} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 2) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 2; its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 3) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 3; its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r14      r46     null:0  0x0            0x08803580           {$15} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shl (16|M0)              r46.0<1>:d    r8.0<1;1,0>:d     8:w               {Compacted,$15.src}
        asr (16|M0)              r48.0<1>:d    r8.0<1;1,0>:d     24:w               {Compacted}
        asr (16|M0)              r46.0<1>:d    r46.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r52.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r50.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@1}
        mov (16|M0)              r48.0<1>:f    r64.0<1;1,0>:d                   {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
        mad (16|M0)              acc0.0<1>:f   r92.0<1;0>:f      r44.0<1;0>:f      r52.0<1>:f       {Compacted,F@3}
        mad (16|M0)              r46.0<1>:f    r88.0<1;0>:f      r36.0<1;0>:f      r52.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              acc2.0<1>:f   r84.0<1;0>:f      r28.0<1;0>:f      r52.0<1>:f       {Compacted,$14.dst}
        mad (16|M0)              r28.0<1>:f    r80.0<1;0>:f      r20.0<1;0>:f      r52.0<1>:f       {Compacted,$15.dst}
        mad (16|M0)              r36.0<1>:f    acc0.0<1;0>:f     r42.0<1;0>:f      r50.0<1>:f       {F@6}
        mad (16|M0)              r20.0<1>:f    acc2.0<1;0>:f     r26.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   r46.0<1;0>:f      r34.0<1;0>:f      r50.0<1>:f       {Compacted,F@5}
        mad (16|M0)              acc2.0<1>:f   r28.0<1;0>:f      r18.0<1;0>:f      r50.0<1>:f       {Compacted,F@4}
        mov (16|M0)              r46.0<1>:f    r8.0<4;1,0>:b                   
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r48.0<1>:f      
        mad (16|M0)              r32.0<1>:f    r20.0<1;0>:f      r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@5}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r48.0<1>:f      
        add3 (16|M0)             r20.0<1>:d    r102.0<0;0>:d     r4.0<1;0>:d       1:w               {F@2}
        mad (16|M0)              r84.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r46.0<1>:f      
        shl (16|M0)              r14.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,A@1}
        mad (16|M0)              r92.0<1>:f    acc0.0<1;0>:f     r30.0<1;0>:f      r46.0<1>:f      
        add3 (16|M0)             r16.0<1>:d    r101.0<0;0>:d     r4.0<1;0>:d       1:w              
        addc (8|M0)              r18.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mad (16|M0)              r88.0<1>:f    r32.0<1;0>:f      r22.0<1;0>:f      r46.0<1>:f       {Compacted}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r22.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,A@1}
        addc (8|M8)              r19.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r32.0<1>:d    r100.0<0;0>:d     r4.0<1;0>:d       1:w              
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        mad (16|M0)              acc2.0<1>:f   r36.0<1;0>:f      r40.0<1;0>:f      r48.0<1>:f       {Compacted}
        shl (16|M0)              r24.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r15.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        mad (16|M0)              r96.0<1>:f    acc2.0<1;0>:f     r38.0<1;0>:f      r46.0<1>:f      
        mov (8|M8)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (16|M0)             r28.0<1>:d    r99.0<0;0>:d      r4.0<1;0>:d       1:w              
        addc (8|M0)              r30.0<1>:ud   r24.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r22.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r31.0<1>:ud   r25.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        mov (8|M8)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   28:w              
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   28:w              
        add3 (8|M8)              r24.1<2>:ud   r35.0<1;0>:ud     r21.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M0)              r22.1<2>:ud   r34.0<1;0>:ud     r20.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r41.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r24.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M8)              r20.1<2>:ud   r37.0<1;0>:ud     r17.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M0)              r18.1<2>:ud   r36.0<1;0>:ud     r16.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r20.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M0)              r62.1<2>:ud   r40.0<1;0>:ud     r28.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M8)              r64.1<2>:ud   r41.0<1;0>:ud     r29.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M8)              r16.1<2>:ud   r39.0<1;0>:ud     r33.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M0)              r14.1<2>:ud   r38.0<1;0>:ud     r32.0<1;0>:ud     r2.0<0>:ud      
// x4[(token + 4) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 4; its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r38      r22     null:0  0x0            0x08803580           {A@1,$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r62.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r64.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M8)               r16.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r14.0<2>:d    r30.0<1;1,0>:d                  
// x4[(token + 5) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 5; its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r30      r18     null:0  0x0            0x08803580           {A@1,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 6) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 6; its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 7) * (k / 4) + panel * 4 + 1]: activation float4 of word 1, token 7; its four bytes of word 1 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r14      r62     null:0  0x0            0x08803580           {$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shl (16|M0)              r64.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,$3.src}
        asr (16|M0)              r64.0<1>:d    r64.0<1;1,0>:d    24:w               {Compacted,I@1}
        add3 (16|M0)             r8.0<1>:d     r105.0<0;0>:d     r4.0<1;0>:d       3:w              
        mad (16|M0)              acc0.0<1>:f   r94.0<1;0>:f      r44.0<1;0>:f      r52.0<1>:f       {Compacted,$0.dst}
        mad (16|M0)              acc2.0<1>:f   r90.0<1;0>:f      r36.0<1;0>:f      r52.0<1>:f       {Compacted,$1.dst}
        mad (16|M0)              r36.0<1>:f    r86.0<1;0>:f      r28.0<1;0>:f      r52.0<1>:f       {Compacted,$2.dst}
        mad (16|M0)              r28.0<1>:f    r82.0<1;0>:f      r20.0<1;0>:f      r52.0<1>:f       {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              r34.0<1>:f    r36.0<1;0>:f      r26.0<1;0>:f      r50.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r26.0<1>:f    r28.0<1;0>:f      r18.0<1;0>:f      r50.0<1>:f       {Compacted,F@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r48.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r48.0<1>:f      
        mad (16|M0)              r32.0<1>:f    r34.0<1;0>:f      r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r86.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r46.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   r26.0<1;0>:f      r16.0<1;0>:f      r48.0<1>:f       {Compacted,F@5}
        add3 (16|M0)             r20.0<1>:d    r106.0<0;0>:d     r4.0<1;0>:d       2:w              
        mad (16|M0)              r80.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r46.0<1>:f      
        shl (16|M0)              r14.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,A@1}
        mad (16|M0)              r90.0<1>:f    acc0.0<1;0>:f     r38.0<1;0>:f      r46.0<1>:f      
        add3 (16|M0)             r16.0<1>:d    r105.0<0;0>:d     r4.0<1;0>:d       2:w              
        addc (8|M0)              r18.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mad (16|M0)              r82.0<1>:f    r32.0<1;0>:f      r22.0<1;0>:f      r46.0<1>:f       {Compacted}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r22.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,A@1}
        addc (8|M8)              r19.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r32.0<1>:d    r104.0<0;0>:d     r4.0<1;0>:d       2:w              
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shl (16|M0)              r24.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r28.0<1>:d    r103.0<0;0>:d     r4.0<1;0>:d       2:w              
        mov (8|M8)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r24.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r22.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r25.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        mov (8|M8)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   28:w              
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   28:w              
        mov (8|M8)               r41.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r24.1<2>:ud   r35.0<1;0>:ud     r21.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M0)              r22.1<2>:ud   r40.0<1;0>:ud     r20.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M0)              r46.1<2>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r2.0<0>:ud       {I@4}
        mov (8|M8)               r24.0<2>:d    r19.0<1;1,0>:d                  
        add3 (8|M8)              r48.1<2>:ud   r41.0<1;0>:ud     r29.0<1;0>:ud     r2.0<0>:ud       {I@5}
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M8)              r20.1<2>:ud   r37.0<1;0>:ud     r17.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r46.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r48.0<2>:d    r27.0<1;1,0>:d                  
        add3 (8|M0)              r18.1<2>:ud   r38.0<1;0>:ud     r16.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r20.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M8)              r16.1<2>:ud   r39.0<1;0>:ud     r33.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M0)              r14.1<2>:ud   r36.0<1;0>:ud     r32.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r16.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r14.0<2>:d    r30.0<1;1,0>:d                  
// x4[(token + 0) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 0; its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r38      r22     null:0  0x0            0x08803580           {A@4,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 1) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 1; its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r30      r18     null:0  0x0            0x08803580           {A@1,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 2) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 2; its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 3) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 3; its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r14      r46     null:0  0x0            0x08803580           {$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shl (16|M0)              r46.0<1>:d    r10.0<1;1,0>:d    8:w               {Compacted,$8.src}
        asr (16|M0)              r48.0<1>:d    r10.0<1;1,0>:d    24:w               {Compacted}
        asr (16|M0)              r46.0<1>:d    r46.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r52.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r50.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@1}
        mov (16|M0)              r48.0<1>:f    r64.0<1;1,0>:d                   {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   r96.0<1;0>:f      r44.0<1;0>:f      r52.0<1>:f       {Compacted,F@3}
        mad (16|M0)              r46.0<1>:f    r92.0<1;0>:f      r36.0<1;0>:f      r52.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              acc2.0<1>:f   r88.0<1;0>:f      r28.0<1;0>:f      r52.0<1>:f       {Compacted,$6.dst}
        mad (16|M0)              r28.0<1>:f    r84.0<1;0>:f      r20.0<1;0>:f      r52.0<1>:f       {Compacted,$8.dst}
        mad (16|M0)              r36.0<1>:f    acc0.0<1;0>:f     r42.0<1;0>:f      r50.0<1>:f       {F@6}
        mad (16|M0)              r20.0<1>:f    acc2.0<1;0>:f     r26.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   r46.0<1;0>:f      r34.0<1;0>:f      r50.0<1>:f       {Compacted,F@5}
        mad (16|M0)              acc2.0<1>:f   r28.0<1;0>:f      r18.0<1;0>:f      r50.0<1>:f       {Compacted,F@4}
        mov (16|M0)              r46.0<1>:f    r10.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r48.0<1>:f      
        mad (16|M0)              r32.0<1>:f    r20.0<1;0>:f      r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@5}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r48.0<1>:f      
        add3 (16|M0)             r20.0<1>:d    r102.0<0;0>:d     r4.0<1;0>:d       2:w               {F@2}
        mad (16|M0)              r88.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r46.0<1>:f      
        shl (16|M0)              r14.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,A@1}
        mad (16|M0)              r94.0<1>:f    acc0.0<1;0>:f     r30.0<1;0>:f      r46.0<1>:f      
        add3 (16|M0)             r16.0<1>:d    r101.0<0;0>:d     r4.0<1;0>:d       2:w              
        addc (8|M0)              r18.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mad (16|M0)              r92.0<1>:f    r32.0<1;0>:f      r22.0<1;0>:f      r46.0<1>:f       {Compacted}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r22.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,A@1}
        addc (8|M8)              r19.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r32.0<1>:d    r100.0<0;0>:d     r4.0<1;0>:d       2:w              
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        mad (16|M0)              acc2.0<1>:f   r36.0<1;0>:f      r40.0<1;0>:f      r48.0<1>:f       {Compacted}
        shl (16|M0)              r24.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r15.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        mad (16|M0)              r96.0<1>:f    acc2.0<1;0>:f     r38.0<1;0>:f      r46.0<1>:f      
        mov (8|M8)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (16|M0)             r28.0<1>:d    r99.0<0;0>:d      r4.0<1;0>:d       2:w              
        addc (8|M0)              r30.0<1>:ud   r24.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r22.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r31.0<1>:ud   r25.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        mov (8|M8)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   28:w              
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   28:w              
        add3 (8|M8)              r24.1<2>:ud   r35.0<1;0>:ud     r21.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M0)              r22.1<2>:ud   r34.0<1;0>:ud     r20.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r41.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r24.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M0)              r62.1<2>:ud   r40.0<1;0>:ud     r28.0<1;0>:ud     r2.0<0>:ud       {I@6}
        add3 (8|M8)              r20.1<2>:ud   r37.0<1;0>:ud     r17.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M8)              r64.1<2>:ud   r41.0<1;0>:ud     r29.0<1;0>:ud     r2.0<0>:ud       {I@5}
        add3 (8|M0)              r18.1<2>:ud   r36.0<1;0>:ud     r16.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r62.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r20.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M8)               r64.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M8)              r16.1<2>:ud   r39.0<1;0>:ud     r33.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M0)              r14.1<2>:ud   r38.0<1;0>:ud     r32.0<1;0>:ud     r2.0<0>:ud      
// x4[(token + 4) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 4; its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r38      r22     null:0  0x0            0x08803580           {A@1,$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r16.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r14.0<2>:d    r30.0<1;1,0>:d                  
// x4[(token + 5) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 5; its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r30      r18     null:0  0x0            0x08803580           {A@1,$10} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 6) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 6; its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {$11} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 7) * (k / 4) + panel * 4 + 2]: activation float4 of word 2, token 7; its four bytes of word 2 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r14      r62     null:0  0x0            0x08803580           {$12} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r90.0<1;0>:f      r44.0<1;0>:f      r52.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              acc2.0<1>:f   r86.0<1;0>:f      r36.0<1;0>:f      r52.0<1>:f       {Compacted,$10.dst}
        mad (16|M0)              r44.0<1>:f    r82.0<1;0>:f      r28.0<1;0>:f      r52.0<1>:f       {Compacted,$11.dst}
        mad (16|M0)              r36.0<1>:f    r80.0<1;0>:f      r20.0<1;0>:f      r52.0<1>:f       {Compacted,$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              r34.0<1>:f    r44.0<1;0>:f      r26.0<1;0>:f      r50.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r26.0<1>:f    r36.0<1;0>:f      r18.0<1;0>:f      r50.0<1>:f       {Compacted,F@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r48.0<1>:f      
        asr (16|M0)              r20.0<1>:d    r12.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r18.0<1>:d    r12.0<1;1,0>:d    8:w               {Compacted,F@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r48.0<1>:f      
        mad (16|M0)              r90.0<1>:f    acc0.0<1;0>:f     r38.0<1;0>:f      r46.0<1>:f      
        mad (16|M0)              r32.0<1>:f    r34.0<1;0>:f      r24.0<1;0>:f      r48.0<1>:f       {Compacted}
        mov (16|M0)              r38.0<1>:f    r12.0<4;1,0>:b                  
        mad (16|M0)              r24.0<1>:f    r26.0<1;0>:f      r16.0<1;0>:f      r48.0<1>:f       {Compacted}
        shl (16|M0)              r16.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted,F@1}
        add3 (16|M0)             r12.0<1>:d    r106.0<0;0>:d     r4.0<1;0>:d       3:w              
        shl (16|M0)              r6.0<1>:d     r12.0<1;1,0>:d    4:w               {Compacted,I@1}
        asr (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mad (16|M0)              r86.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r46.0<1>:f      
        mov (16|M0)              r40.0<1>:f    r16.0<1;1,0>:d                   {Compacted,I@2}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@2}
        shl (16|M0)              r16.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,F@1}
        addc (8|M8)              r11.0<1>:ud   r7.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r28.0<1>:d    r104.0<0;0>:d     r4.0<1;0>:d       3:w              
        mov (8|M8)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r16.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        mad (16|M0)              r84.0<1>:f    r32.0<1;0>:f      r22.0<1;0>:f      r46.0<1>:f       {Compacted}
        mad (16|M0)              r82.0<1>:f    r24.0<1;0>:f      r14.0<1;0>:f      r46.0<1>:f       {Compacted}
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@2}
        shl (16|M0)              r14.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,A@1}
        addc (8|M8)              r7.0<1>:ud    r17.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r24.0<1>:d    r103.0<0;0>:d     r4.0<1;0>:d       3:w              
        mov (8|M8)               r33.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shl (16|M0)              r16.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        mov (16|M0)              r44.0<1>:f    r20.0<1;1,0>:d                   {Compacted}
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (16|M0)             r20.0<1>:d    r102.0<0;0>:d     r4.0<1;0>:d       3:w               {F@1}
        addc (8|M0)              r22.0<1>:ud   r16.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        asr (16|M0)              r18.0<1>:d    r18.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r14.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r17.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   28:w              
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        mov (16|M0)              r42.0<1>:f    r18.0<1;1,0>:d                   {Compacted,I@6}
        mov (8|M8)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   28:w              
        shr (16|M0)              r24.0<1>:ud   r24.0<1;1,0>:ud   28:w              
        add3 (8|M8)              r16.1<2>:ud   r31.0<1;0>:ud     r13.0<1;0>:ud     r2.0<0>:ud       {I@6}
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r16.0<2>:d    r11.0<1;1,0>:d                  
        addc (8|M8)              r19.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r14.1<2>:ud   r30.0<1;0>:ud     r12.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r14.0<2>:d    r10.0<1;1,0>:d                  
        add3 (8|M8)              r12.1<2>:ud   r33.0<1;0>:ud     r9.0<1;0>:ud      r2.0<0>:ud       {I@7}
        add3 (8|M0)              r10.1<2>:ud   r32.0<1;0>:ud     r8.0<1;0>:ud      r2.0<0>:ud      
        mov (8|M8)               r12.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        add3 (8|M0)              r50.1<2>:ud   r36.0<1;0>:ud     r24.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M8)              r52.1<2>:ud   r37.0<1;0>:ud     r25.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r8.1<2>:ud    r35.0<1;0>:ud     r29.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M0)              r6.1<2>:ud    r34.0<1;0>:ud     r28.0<1;0>:ud     r2.0<0>:ud      
// x4[(token + 0) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 0; its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r30      r14     null:0  0x0            0x08803580           {A@1,$13} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r50.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M8)               r52.0<2>:d    r23.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r27.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r26.0<1;1,0>:d                  
// x4[(token + 1) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 1; its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r22      r10     null:0  0x0            0x08803580           {A@1,$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add3 (8|M0)              r46.1<2>:ud   r62.0<1;0>:ud     r20.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M8)              r48.1<2>:ud   r63.0<1;0>:ud     r21.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r46.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r48.0<2>:d    r19.0<1;1,0>:d                  
// x4[(token + 2) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 2; its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r14      r6      null:0  0x0            0x08803580           {A@1,$15} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 3) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 3; its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r6       r50     null:0  0x0            0x08803580           {$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r96.0<1;0>:f      r36.0<1;0>:f      r44.0<1>:f       {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$0.src}
        mad (16|M0)              r52.0<1>:f    r94.0<1;0>:f      r28.0<1;0>:f      r44.0<1>:f       {Compacted,$14.dst}
        mad (16|M0)              r28.0<1>:f    acc0.0<1;0>:f     r34.0<1;0>:f      r42.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   r92.0<1;0>:f      r20.0<1;0>:f      r44.0<1>:f       {Compacted,$15.dst}
        mad (16|M0)              acc2.0<1>:f   r88.0<1;0>:f      r12.0<1;0>:f      r44.0<1>:f       {Compacted,$0.dst}
        mad (16|M0)              r20.0<1>:f    r52.0<1;0>:f      r26.0<1;0>:f      r42.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r12.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r42.0<1>:f      
        mad (16|M0)              r18.0<1>:f    acc2.0<1;0>:f     r10.0<1;0>:f      r42.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   r28.0<1;0>:f      r32.0<1;0>:f      r40.0<1>:f       {Compacted,F@6}
        mad (16|M0)              acc0.0<1>:f   r20.0<1;0>:f      r24.0<1;0>:f      r40.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r64.0<1>:f    acc0.0<1;0>:f     r22.0<1;0>:f      r38.0<1>:f      
        add3 (16|M0)             r22.0<1>:d    r101.0<0;0>:d     r4.0<1;0>:d       3:w               {F@1}
        mad (16|M0)              r80.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r38.0<1>:f      
        mad (16|M0)              r24.0<1>:f    r12.0<1;0>:f      r16.0<1;0>:f      r40.0<1>:f       {Compacted}
        shl (16|M0)              r10.0<1>:d    r22.0<1;1,0>:d    4:w               {Compacted,I@1}
        mad (16|M0)              acc2.0<1>:f   r18.0<1;0>:f      r8.0<1;0>:f       r40.0<1>:f       {Compacted}
        mad (16|M0)              r36.0<1>:f    acc2.0<1;0>:f     r6.0<1;0>:f       r38.0<1>:f      
        add3 (16|M0)             r16.0<1>:d    r100.0<0;0>:d     r4.0<1;0>:d       3:w               {F@3}
        addc (8|M0)              r6.0<1>:ud    r10.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shl (16|M0)              r8.0<1>:d     r16.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r11.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r12.0<1>:d    r99.0<0;0>:d      r4.0<1;0>:d       3:w              
        mov (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r8.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        mad (16|M0)              r62.0<1>:f    r24.0<1;0>:f      r14.0<1;0>:f      r38.0<1>:f       {Compacted}
        shl (16|M0)              r4.0<1>:d     r12.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r19.0<1>:ud   r9.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r22.0<1>:ud   r22.0<1;1,0>:ud   28:w              
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r4.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r5.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   28:w              
        mov (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.1<2>:ud    r26.0<1;0>:ud     r22.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M8)              r10.1<2>:ud   r21.0<1;0>:ud     r23.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M0)              r4.1<2>:ud    r24.0<1;0>:ud     r16.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M0)              r50.1<2>:ud   r20.0<1;0>:ud     r12.0<1;0>:ud     r2.0<0>:ud       {I@5}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        add3 (8|M8)              r52.1<2>:ud   r27.0<1;0>:ud     r13.0<1;0>:ud     r2.0<0>:ud       {I@6}
        mov (8|M8)               r10.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r4.0<2>:d     r18.0<1;1,0>:d                  
        mov (8|M0)               r50.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M8)               r52.0<2>:d    r15.0<1;1,0>:d                  
        add3 (8|M8)              r6.1<2>:ud    r25.0<1;0>:ud     r17.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r6.0<2>:d     r19.0<1;1,0>:d                  
// x4[(token + 4) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 4; its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r28      r46     null:0  0x0            0x08803580           {$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 5) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 5; its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r20      r8      null:0  0x0            0x08803580           {A@2,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 6) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 6; its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r12      r4      null:0  0x0            0x08803580           {A@1,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[(token + 7) * (k / 4) + panel * 4 + 3]: activation float4 of word 3, token 7; its four bytes of word 3 are applied with fma in order byte 3 down to 0
        send.ugm (16|M0)         r4       r50     null:0  0x0            0x08803580           {$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r90.0<1;0>:f      r34.0<1;0>:f      r44.0<1>:f       {Compacted,$1.dst}
        mad (16|M0)              acc2.0<1>:f   r86.0<1;0>:f      r26.0<1;0>:f      r44.0<1>:f       {Compacted,$2.dst}
        mad (16|M0)              r26.0<1>:f    r84.0<1;0>:f      r18.0<1;0>:f      r44.0<1>:f       {Compacted,$3.dst}
        mad (16|M0)              r18.0<1>:f    r82.0<1;0>:f      r10.0<1;0>:f      r44.0<1>:f       {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r42.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r42.0<1>:f      
        mad (16|M0)              r24.0<1>:f    r26.0<1;0>:f      r16.0<1;0>:f      r42.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r16.0<1>:f    r18.0<1;0>:f      r8.0<1;0>:f       r42.0<1>:f       {Compacted,F@4}
        sync.nop                             null                             {Compacted,$7.dst}
        mov (16|M0)              r19.0<1>:uw   r78.0<2;1,0>:uw                  {F@1}
        mov (16|M0)              r18.0<1>:uw   r78.1<2;1,0>:uw                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r40.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:f      r40.0<1>:f      
        mad (16|M0)              r22.0<1>:f    r24.0<1;0>:f      r14.0<1;0>:f      r40.0<1>:f       {Compacted}
        mad (16|M0)              r14.0<1>:f    r16.0<1;0>:f      r6.0<1;0>:f       r40.0<1>:f       {Compacted}
(f1.0)  sel (16|M0)              r16.0<1>:hf   r19.0<1;1,0>:hf   r18.0<1;1,0>:hf  {A@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r38.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r38.0<1>:f      
        mad (16|M0)              r10.0<1>:f    r22.0<1;0>:f      r12.0<1;0>:f      r38.0<1>:f       {Compacted,F@5}
        mad (16|M0)              r12.0<1>:f    r14.0<1;0>:f      r4.0<1;0>:f       r38.0<1>:f       {Compacted,F@5}
        mov (8|M0)               r4.0<1>:f     r16.0<1;1,0>:hf                  {F@5}
        mov (8|M8)               r5.0<1>:f     r16.8<1;1,0>:hf                 
        mad (16|M0)              r58.0<1>:f    r58.0<1;0>:f      r80.0<1;0>:f      r4.0<1>:f        {Compacted,F@1}
        mad (16|M0)              r60.0<1>:f    r60.0<1;0>:f      r64.0<1;0>:f      r4.0<1>:f        {Compacted}
        mad (16|M0)              r66.0<1>:f    r66.0<1;0>:f      r62.0<1;0>:f      r4.0<1>:f        {Compacted}
        mad (16|M0)              r68.0<1>:f    r68.0<1;0>:f      r36.0<1;0>:f      r4.0<1>:f        {Compacted}
        mad (16|M0)              r70.0<1>:f    r70.0<1;0>:f      acc0.0<1;0>:f     r4.0<1>:f        {Compacted}
        mad (16|M0)              r72.0<1>:f    r72.0<1;0>:f      acc2.0<1;0>:f     r4.0<1>:f        {Compacted}
        mad (16|M0)              r74.0<1>:f    r74.0<1;0>:f      r10.0<1;0>:f      r4.0<1>:f        {Compacted}
        mad (16|M0)              r76.0<1>:f    r76.0<1;0>:f      r12.0<1;0>:f      r4.0<1>:f        {Compacted}
// Next panel while panel < panels. After the last word of each token: partial dots are folded in, sum = fma(partial, scale, sum).
(f0.1)  goto.b (16|M0)                       L8344                  L976                
// After the loop: reduce each token's sum over the 16 lanes in Vulkan's subgroupAdd order ((a0+a1)+(a2+a3))+((a4+a5)+(a6+a7)) plus lanes 8..15; lane 0 stores y[(token + t) * n + row] when t < count.
L8344:
        join (16|M0)                         L12064                                
L8360:
(W)     cmp (16|M0)   (ne)f1.0   null<1>:d     r108.0<0;1,0>:d   r2.4<0;1,0>:d   
(W)     mov (4|M0)               r99.0<1>:f    r58.0<1;1,0>:f                   {F@7}
(W)     mov (4|M0)               r108.4<1>:f   r58.4<1;1,0>:f                  
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r98.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r4.0<1>:f     r59.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:ud    r59.4<1;1,0>:ud                  {F@4}
(~f1.0) goto (16|M0)                         L8816                  L8816                
L8472:
(W)     add (1|M0)               r2.1<1>:f     r99.0<0;1,0>:f    r99.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.0<1>:f     r99.2<0;1,0>:f    r99.3<0;1,0>:f  
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r2.6<0;1,0>:uw  
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r108.4<0;1,0>:f   r108.5<0;1,0>:f 
(W)     add (1|M0)               r2.0<1>:f     r108.6<0;1,0>:f   r108.7<0;1,0>:f 
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     add (1|M0)               r2.6<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.6<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r2.5<0;1,0>:d    {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r99.0<1>:ud   r2.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r99.0<0;1,0>:d                  
// Store y[(token + 0) * n + row] (float, lane 0 only, if 0 < count).
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8816:
        join (16|M0)                         L12064                                
L8832:
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r99.4<0;1,0>:ud   0x1:uw             
(W)     mov (4|M0)               r99.0<1>:f    r60.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.0<1>:ud    r60.4<1;1,0>:ud                  {$5.src}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:w     r98.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r5.0<1>:f     r61.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:f     r61.4<1;1,0>:f                  
(~f0.1) goto (16|M0)                         L9280                  L9280                
L8944:
(W)     add (1|M0)               r2.1<1>:f     r99.0<0;1,0>:f    r99.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.0<1>:f     r99.2<0;1,0>:f    r99.3<0;1,0>:f  
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {I@3}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f   
(W)     add (1|M0)               r2.6<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.6<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     1:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r2.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r2.5<0;1,0>:d    {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r99.0<1>:ud   r2.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r99.0<0;1,0>:d                  
// Store y[(token + 1) * n + row] (float, lane 0 only, if 1 < count).
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9280:
        join (16|M0)                         L12064                                
L9296:
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r99.4<0;1,0>:ud   0x2:uw             
(W)     mov (4|M0)               r99.0<1>:f    r66.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.0<1>:ud    r66.4<1;1,0>:ud                  {$6.src}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r98.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r5.0<1>:f     r67.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:f     r67.4<1;1,0>:f                  
(~f0.0) goto (16|M0)                         L9744                  L9744                
L9408:
(W)     add (1|M0)               r2.1<1>:f     r99.0<0;1,0>:f    r99.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.0<1>:f     r99.2<0;1,0>:f    r99.3<0;1,0>:f  
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {I@3}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f   
(W)     add (1|M0)               r2.6<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.6<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     2:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r2.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r2.5<0;1,0>:d    {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r99.0<1>:ud   r2.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r99.0<0;1,0>:d                  
// Store y[(token + 2) * n + row] (float, lane 0 only, if 2 < count).
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9744:
        join (16|M0)                         L12064                                
L9760:
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r99.4<0;1,0>:ud   0x3:uw             
(W)     mov (4|M0)               r99.0<1>:f    r68.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.0<1>:ud    r68.4<1;1,0>:ud                  {$7.src}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:w     r98.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r5.0<1>:f     r69.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:f     r69.4<1;1,0>:f                  
(~f1.1) goto (16|M0)                         L10208                  L10208                
L9872:
(W)     add (1|M0)               r2.1<1>:f     r99.0<0;1,0>:f    r99.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.0<1>:f     r99.2<0;1,0>:f    r99.3<0;1,0>:f  
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {I@3}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f   
(W)     add (1|M0)               r2.6<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.6<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     3:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r2.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r2.5<0;1,0>:d    {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r99.0<1>:ud   r2.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r99.0<0;1,0>:d                  
// Store y[(token + 3) * n + row] (float, lane 0 only, if 3 < count).
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10208:
        join (16|M0)                         L12064                                
L10224:
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r99.4<0;1,0>:ud   0x4:uw             
(W)     mov (4|M0)               r99.0<1>:f    r70.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.0<1>:ud    r70.4<1;1,0>:ud                  {$8.src}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r98.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r5.0<1>:f     r71.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:f     r71.4<1;1,0>:f                  
(~f1.0) goto (16|M0)                         L10672                  L10672                
L10336:
(W)     add (1|M0)               r2.1<1>:f     r99.0<0;1,0>:f    r99.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.0<1>:f     r99.2<0;1,0>:f    r99.3<0;1,0>:f  
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {I@3}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f   
(W)     add (1|M0)               r2.6<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.6<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     4:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r2.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r2.5<0;1,0>:d    {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r99.0<1>:ud   r2.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r99.0<0;1,0>:d                  
// Store y[(token + 4) * n + row] (float, lane 0 only, if 4 < count).
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10672:
        join (16|M0)                         L12064                                
L10688:
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r99.4<0;1,0>:ud   0x5:uw             
(W)     mov (4|M0)               r99.0<1>:f    r72.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.0<1>:ud    r72.4<1;1,0>:ud                  {$9.src}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:w     r98.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r5.0<1>:f     r73.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:f     r73.4<1;1,0>:f                  
(~f0.1) goto (16|M0)                         L11136                  L11136                
L10800:
(W)     add (1|M0)               r2.1<1>:f     r99.0<0;1,0>:f    r99.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.0<1>:f     r99.2<0;1,0>:f    r99.3<0;1,0>:f  
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {I@3}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f   
(W)     add (1|M0)               r2.6<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.6<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     5:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r2.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r2.5<0;1,0>:d    {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r99.0<1>:ud   r2.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r99.0<0;1,0>:d                  
// Store y[(token + 5) * n + row] (float, lane 0 only, if 5 < count).
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11136:
        join (16|M0)                         L12064                                
L11152:
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r99.4<0;1,0>:ud   0x6:uw             
(W)     mov (4|M0)               r99.0<1>:f    r74.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.0<1>:ud    r74.4<1;1,0>:ud                  {$10.src}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r98.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r5.0<1>:f     r75.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:f     r75.4<1;1,0>:f                  
(~f0.0) goto (16|M0)                         L11600                  L11600                
L11264:
(W)     add (1|M0)               r2.1<1>:f     r99.0<0;1,0>:f    r99.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.0<1>:f     r99.2<0;1,0>:f    r99.3<0;1,0>:f  
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {I@3}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f   
(W)     add (1|M0)               r2.6<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.6<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     6:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r2.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r2.5<0;1,0>:d    {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r99.0<1>:ud   r2.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r99.0<0;1,0>:d                  
// Store y[(token + 6) * n + row] (float, lane 0 only, if 6 < count).
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11600:
        join (16|M0)                         L12064                                
L11616:
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r99.4<0;1,0>:ud   0x7:uw             
(W)     mov (4|M0)               r99.0<1>:f    r76.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.0<1>:ud    r76.4<1;1,0>:ud                  {$11.src}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:w     r98.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r5.0<1>:f     r77.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:f     r77.4<1;1,0>:f                  
(~f1.1) goto (16|M0)                         L12064                  L12064                
L11728:
(W)     add (1|M0)               r2.1<1>:f     r99.0<0;1,0>:f    r99.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.0<1>:f     r99.2<0;1,0>:f    r99.3<0;1,0>:f  
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {I@3}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f   
(W)     add (1|M0)               r2.6<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:f     r2.6<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     7:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r2.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r2.5<0;1,0>:d    {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r4.0<0;1,0>:d                   
// Store y[(token + 7) * n + row] (float, lane 0 only, if 7 < count).
(W)     send.ugm (1|M0)          null     r2      r6:1    0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12064:
        join (16|M0)                         L12080                                
L12080:
(W)     mov (8|M0)               r112.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L12104:
(W)     mov (16|M0)              null<1>:ud    0x4F3517FB:ud                             
(W)     mov (16|M0)              null<1>:ud    0x704C65B:ud                             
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
