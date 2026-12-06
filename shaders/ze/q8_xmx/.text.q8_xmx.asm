// q8_xmx: int8 matmul on the matrix engine (port of shaders/qwen35_q8_xmx.comp; source shaders/ze/q8_xmx.cl).
// Packed activations: scales [block][token] (float bits), then int8 rows of k bytes per token. Weights: n rows of k int8, one half pair of
// block scales per two 32-byte blocks. y[token][row] = sum over blocks of int8_dot * (token scale * weight scale), accumulated in float with fma.
// One subgroup of 8 (native SIMD8, every vector instruction (8|M0)) handles 8 weight rows -- lane = output column -- and two tiles of
// 8 tokens; 64 work-items per group = 8 subgroups = 64 rows; grid (tokens / 16, n / 64). Baseline from
// `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
//
// Arguments (inferred from use): words*, weights*, scales*, y*, step*, m (token capacity), k, n. blocks = k / 32.
// dpas.8x8 (8|M0) rD:d, null, rB:b, rA:b computes C[8 tokens][8 columns] += A[8 x 32 int8] * B[32 x 8 int8] exactly in 32-bit integers:
// B (src1) = r61.. or r76..: per lane eight dwords = 32 consecutive k bytes of that lane's weight row (one 8-dword load per lane);
// A (src2) = r8..r15: register r8+r holds, for lane l, word l (4 k bytes) of token base+r's row (eight 1-dword loads at a stride of k/4 words);
// D = r24..r31: lane j, register i = token i's integer dot for weight row j. Epilogue per (token i): sums[i] = fma(float(D[i]), token scale[i] * weight scale, sums[i]),
// where the token scales come as one 8-dword block load (r3) and the weight scale as a half converted from the packed pair (r58).
// Accumulators (sums, 16 floats = 2 tiles x 8 tokens) live in r36..r60 (non-contiguous); they are stored at the end.
// Tuning notes: the A loads are eight scalar sends per tile; block loads or SLM staging would cut that, and one B load serves both tiles.

// Prologue (compiler boilerplate): read the per-thread and cross-thread payload with block reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r32.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     shl (1|M0)               r33.2<1>:d    r32.1<0;1,0>:d    4:w               {I@3}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@1}
(W)     shl (1|M0)               r33.0<1>:d    r32.6<0;1,0>:d    6:w               {Compacted}
// fetch step.tokens (step* + 4); live = min(m, tokens)
(W)     send.ugm (1|M0)          r5       r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r33.1<1>:d    r32.8<0;1,0>:ub   3:w              
(W)     add (1|M0)               r2.5<1>:d     r33.0<0;1,0>:d    r33.1<0;1,0>:d   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r33.3<1>:ud   r2.2<0;1,0>:ud    r5.0<0;1,0>:ud   {$1.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r33.2<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(W&f1.1) cmp (8|M0)   (lt)f1.1   null<1>:ud    r2.5<0;1,0>:ud    r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L8904                  L8904                
// first = group y * 64 + subgroup id * 8; row = first + lane; token = group x * 16. Subgroups with first >= n or token >= live leave.
// Zero the sixteen accumulators, then loop over pairs of blocks.
L296:
(W)     shr (1|M0)               r33.4<1>:ud   r2.3<0;1,0>:ud    5:w              
(W)     mov (8|M0)               r34.0<1>:w    0x76543210:v                              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r33.4<0;1,0>:d    0:w               {I@2}
        add3 (8|M0)              r35.0<1>:d    r33.0<0;0>:d      r34.0<1;0>:uw     r33.1<0>:d       {I@2}
(~f0.0) goto (8|M0)                          L584                  L584                
L376:
        mov (8|M0)               r36.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r48.0<1>:ud   0x0:ud                             
        mov (8|M0)               r44.0<1>:ud   0x0:ud                             
        mov (8|M0)               r39.0<1>:ud   0x0:ud                             
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r40.0<1>:ud   0x0:ud                             
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L584                  L5648                
L584:
        join (8|M0)                          L5648                                
L600:
(W)     mul (8|M0)               acc0.0<1>:d   r35.0<1;1,0>:d    r33.8<0;1,0>:uw  {Compacted}
        mach (8|M0)              r51.0<1>:d    r35.0<1;1,0>:d    r33.4<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r35.0<1;1,0>:d    r2.6<0;1,0>:uw   {Compacted}
        mach (8|M0)              r52.0<1>:d    r35.0<1;1,0>:d    r2.3<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r33.8<0;1,0>:uw 
        mov (8|M0)               r4.0<1>:d     r34.0<1;1,0>:uw                 
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r33.4<0;1,0>:d  
(W)     mov (1|M0)               r33.5<1>:d    r1.0<0;1,0>:d                   
        addc (8|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r34.4<1>:d    r1.1<0;1,0>:d                   
        shl (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r5.0<1>:ud    r5.0<1;1,0>:ud    30:w              
(W)     shr (1|M0)               r2.5<1>:ud    r2.3<0;1,0>:ud    2:w              
        addc (8|M0)              r53.0<1>:ud   r6.0<1;1,0>:ud    r33.5<0;1,0>:ud  {AccWrEn,Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@3}
(W)     add (1|M0)               r3.1<1>:d     r33.2<0;1,0>:d    8:w              
        add3 (8|M0)              r54.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r34.4<0>:ud      {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r33.2<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r33.2<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r2.10<0;1,0>:uw  {I@4}
(W)     mul (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     5:w              
(W)     mul (1|M0)               r2.7<1>:d     r2.5<0;1,0>:d     6:w              
(W)     mul (1|M0)               r7.0<1>:d     r2.5<0;1,0>:d     7:w               {Compacted}
(W)     mach (1|M0)              r4.0<1>:d     r3.1<0;1,0>:d     r2.5<0;1,0>:d   
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r33.2<0;1,0>:ud   r2.2<0;1,0>:ud  
(W)     mov (1|M0)               r33.6<1>:d    r1.4<0;1,0>:d                   
(W)     mov (1|M0)               r33.7<1>:d    r1.5<0;1,0>:d                   
(W)     mov (1|M0)               r34.5<1>:d    r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r34.6<1>:d    r1.3<0;1,0>:d                   
(W)     and (1|M0)               r55.2<1>:d    r2.3<0;1,0>:d     -4:w              
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r56.4<1>:d    0:w                              
(W)     shl (1|M0)               r55.0<1>:d    r2.5<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r55.1<1>:ud   r2.5<0;1,0>:ud    30:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.1<0;1,0>:ud    r2.2<0;1,0>:ud  
(W)     shl (1|M0)               r34.7<1>:d    r3.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r56.0<1>:ud   r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r55.3<1>:d    r2.6<0;1,0>:d     2:w              
(W)     shr (1|M0)               r55.4<1>:ud   r2.6<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r55.5<1>:d    r2.7<0;1,0>:d     2:w              
(W)     shr (1|M0)               r55.6<1>:ud   r2.7<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r55.7<1>:d    r7.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r56.1<1>:ud   r7.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r56.2<1>:d    r4.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r56.3<1>:ud   r4.0<0;1,0>:ud    30:w              
// Block-pair loop (g += 2). The weight scales for this pair: one dword of two halves at scales[(row*blocks + g) / 2] (r8 -> r58 as float).
L1344:
        add (8|M0)               r4.0<1>:d     r51.0<1;1,0>:d    r56.4<0;1,0>:d   {Compacted}
(W)     shl (1|M0)               r2.5<1>:d     r56.4<0;1,0>:d    5:w              
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    1:w               {I@2}
        add (8|M0)               acc0.0<1>:d   r52.0<1;1,0>:d    r2.5<0;1,0>:d    {I@2}
        shl (8|M0)               r3.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@2}
        and (8|M0)               r9.0<1>:d     acc0.0<1;1,0>:d   -4:w              
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r33.6<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r34.5<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@4}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r6.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r33.7<0>:ud      {I@2}
        mov (8|M0)               r6.0<2>:d     r5.0<1;1,0>:d                   
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// load the packed half pair (blocks g and g+1 of this lane's row)
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100580           {A@2,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M0)               r14.1<2>:ud   r12.0<1;1,0>:ud   r34.6<0;1,0>:ud  {I@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
(W)     shl (1|M0)               r4.0<1>:d     r56.4<0;1,0>:d    3:w               {Compacted}
// B for block g (u = 0): the lane's 32 weight bytes weights[((first+lane)*k + g*32) / 4 ...] as eight dwords
        send.ugm (8|M0)          r61      r14     null:0  0x0            0x04804580           {A@2,$2} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    30:w              
        addc (8|M0)              r59.0<1>:ud   r53.0<1;1,0>:ud   r4.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r70.0<1>:ud   acc0.0<1;0>:ud    r54.0<1;0>:ud     r5.0<0>:ud       {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r56.4<0;1,0>:d    r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r71.0<1>:d    r56.4<0;1,0>:d    r2.2<0;1,0>:d   
        mov (8|M0)               r3.0<1>:uw    r8.0<2;1,0>:uw                   {$4.dst}
        mov (8|M0)               r57.0<1>:uw   r8.1<2;1,0>:uw                  
        mov (8|M0)               r58.0<1>:f    r3.0<1;1,0>:hf                   {I@2}
(~f1.0) goto (8|M0)                          L2616                  L2616                
// Tile t = 0 (tokens token..token+7), block g: eight A loads, scales, dpas, epilogue
L1736:
        addc (8|M0)              r3.0<1>:ud    r59.0<1;1,0>:ud   r34.7<0;1,0>:ud  {AccWrEn,Compacted,F@1}
(W)     add (1|M0)               r2.5<1>:d     r71.0<0;1,0>:d    r33.2<0;1,0>:d  
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r70.0<1;0>:ud     r56.0<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r55.0<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r55.1<0>:ud      {I@3}
        addc (8|M0)              r17.0<1>:ud   r5.0<1;1,0>:ud    r55.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r18.0<2>:d    r5.0<1;1,0>:d                   
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r16.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r21.0<1>:ud   r17.0<1;1,0>:ud   r55.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                   
        add (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud  r20.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r25.0<1>:ud   r21.0<1;1,0>:ud   r55.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r22.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r55.3<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r22.1<2>:d    r20.0<1;1,0>:d                  
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r3.0<1;1,0>:ud    r55.5<0;1,0>:ud  {AccWrEn,Compacted}
// A rows: word `lane` of each of the eight tokens' int8 rows, one load per token (r8..r15)
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100580           {A@7,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r10      r22     null:0  0x0            0x04100580           {A@3,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r18.1<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r21.0<1;1,0>:d                   {$5.src}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$6.src}
        addc (8|M0)              r21.0<1>:ud   r3.0<1;1,0>:ud    r55.7<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (8|M0)          r9       r18     null:0  0x0            0x04100580           {A@4,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r6.1<2>:d     r24.0<1;1,0>:d                  
        add (8|M0)               r18.1<2>:ud   r26.0<1;1,0>:ud   r24.0<1;1,0>:ud  {Compacted,$7.src}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r25.0<1;1,0>:d                  
        send.ugm (8|M0)          r11      r6      null:0  0x0            0x04100580           {A@4,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r12      r18     null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r16.1<2>:ud   r27.0<1;0>:ud     r4.0<1;0>:ud      r55.4<0>:ud     
        add3 (8|M0)              r6.1<2>:ud    r22.0<1;0>:ud     r4.0<1;0>:ud      r55.6<0>:ud      {$8.src}
        add3 (8|M0)              r18.1<2>:ud   r23.0<1;0>:ud     r4.0<1;0>:ud      r56.1<0>:ud      {$9.src}
        mov (8|M0)               r16.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r6.0<2>:d     r20.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r21.0<1;1,0>:d                  
        send.ugm (8|M0)          r13      r16     null:0  0x0            0x04100580           {A@3,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r14      r6      null:0  0x0            0x04100580           {A@2,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r15      r18     null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     2:w              
(W)     shr (1|M0)               r16.0<1>:ud   r2.5<0;1,0>:ud    30:w               {$10.src}
(W)     addc (1|M0)              r17.0<1>:ud   r2.6<0;1,0>:ud    r33.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r6.0<2>:f     r17.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r22.0<0;0>:ud     r16.0<0;0>:ud     r34.4<0>:ud      {I@1}
// the eight token scales words[(g+u)*m + base ..+7] as one block load
(W)     send.ugm (1|M0)          r3       r6      null:0  0x0            0x0210C580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.allwr                           ($5,$6,$7,$8,$9,$10,$11,$12)                
// integer 8x8x32 matrix multiply-accumulate into r24..r31 (dst), accumulator input null = 0
        dpas.8x8 (8|M0)          r24:d         null:d            r61:b             r8.0:b           {$2}
// token scale * weight scale for each of the eight tokens, int -> float conversions of D, and the fused multiply-adds into sums
        mul (8|M0)               acc0.0<1>:f   r3.0<0;1,0>:f     r58.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r7.0<1>:f     r3.1<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r5.0<1>:f     r24.0<1;1,0>:d                   {Compacted,$2.dst}
        mul (8|M0)               acc2.0<1>:f   r3.2<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r3.3<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r3.4<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r14.0<1>:f    r3.5<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r15.0<1>:f    r3.6<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r19.0<1>:f    r3.7<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r12.0<1>:f    r25.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r26.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r27.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r28.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r29.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r30.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r60.0<1>:f    r60.0<1;0>:f      acc0.0<1;0>:f     r5.0<1>:f        {Compacted}
        mov (8|M0)               r5.0<1>:f     r31.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r7.0<1;0>:f       r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      acc2.0<1;0>:f     r4.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      acc3.0<1;0>:f     r13.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      r14.0<1;0>:f      r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r15.0<1;0>:f      r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      r19.0<1;0>:f      r5.0<1>:f        {Compacted,F@7}
// (end of tile 0)
L2616:
        join (8|M0)                          L5648                                
// Tile t = 1 (tokens token+8..token+15), block g: same sequence; skipped when token + 8 >= m
L2632:
(~f0.1) goto (8|M0)                          L3528                  L3528                
L2648:
        addc (8|M0)              r3.0<1>:ud    r59.0<1;1,0>:ud   r56.2<0;1,0>:ud  {AccWrEn,Compacted,F@4}
(W)     add3 (1|M0)              r2.5<1>:d     r71.0<0;0>:d      r33.2<0;0>:d      8:w              
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r70.0<1;0>:ud     r56.3<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r55.0<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r55.1<0>:ud      {I@3}
        addc (8|M0)              r17.0<1>:ud   r5.0<1;1,0>:ud    r55.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r18.0<2>:d    r5.0<1;1,0>:d                   
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r16.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r21.0<1>:ud   r17.0<1;1,0>:ud   r55.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                   
        add (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud  r20.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r25.0<1>:ud   r21.0<1;1,0>:ud   r55.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r22.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r55.3<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r22.1<2>:d    r20.0<1;1,0>:d                  
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r3.0<1;1,0>:ud    r55.5<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100580           {A@7,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r10      r22     null:0  0x0            0x04100580           {A@3,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r18.1<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r21.0<1;1,0>:d                   {$14.src}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        addc (8|M0)              r21.0<1>:ud   r3.0<1;1,0>:ud    r55.7<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (8|M0)          r9       r18     null:0  0x0            0x04100580           {A@4,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r6.1<2>:d     r24.0<1;1,0>:d                  
        add (8|M0)               r18.1<2>:ud   r26.0<1;1,0>:ud   r24.0<1;1,0>:ud  {Compacted,$0.src}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r25.0<1;1,0>:d                  
        send.ugm (8|M0)          r11      r6      null:0  0x0            0x04100580           {A@4,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r12      r18     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r16.1<2>:ud   r27.0<1;0>:ud     r4.0<1;0>:ud      r55.4<0>:ud     
        add3 (8|M0)              r6.1<2>:ud    r22.0<1;0>:ud     r4.0<1;0>:ud      r55.6<0>:ud      {$1.src}
        add3 (8|M0)              r18.1<2>:ud   r23.0<1;0>:ud     r4.0<1;0>:ud      r56.1<0>:ud      {$4.src}
        mov (8|M0)               r16.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r6.0<2>:d     r20.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r21.0<1;1,0>:d                  
        send.ugm (8|M0)          r13      r16     null:0  0x0            0x04100580           {A@3,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r14      r6      null:0  0x0            0x04100580           {A@2,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r15      r18     null:0  0x0            0x04100580           {A@1,$7} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     2:w              
(W)     shr (1|M0)               r16.0<1>:ud   r2.5<0;1,0>:ud    30:w               {$5.src}
(W)     addc (1|M0)              r17.0<1>:ud   r2.6<0;1,0>:ud    r33.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r6.0<2>:f     r17.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r22.0<0;0>:ud     r16.0<0;0>:ud     r34.4<0>:ud      {I@1}
// the eight token scales words[(g+u)*m + base ..+7] as one block load
(W)     send.ugm (1|M0)          r3       r6      null:0  0x0            0x0210C580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.allwr                           ($0,$1,$2,$4,$5,$6,$7,$15)                
// integer 8x8x32 matrix multiply-accumulate into r24..r31 (dst), accumulator input null = 0
        dpas.8x8 (8|M0)          r24:d         null:d            r61:b             r8.0:b           {$14}
// token scale * weight scale for each of the eight tokens, int -> float conversions of D, and the fused multiply-adds into sums
        mul (8|M0)               acc0.0<1>:f   r3.0<0;1,0>:f     r58.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r7.0<1>:f     r3.1<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r5.0<1>:f     r24.0<1;1,0>:d                   {Compacted,$14.dst}
        mul (8|M0)               acc2.0<1>:f   r3.2<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r3.3<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r3.4<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r14.0<1>:f    r3.5<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r15.0<1>:f    r3.6<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r19.0<1>:f    r3.7<0;1,0>:f     r58.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r12.0<1>:f    r25.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r26.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r27.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r28.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r29.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r30.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      acc0.0<1;0>:f     r5.0<1>:f        {Compacted}
        mov (8|M0)               r5.0<1>:f     r31.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r7.0<1;0>:f       r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      acc2.0<1;0>:f     r4.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      acc3.0<1;0>:f     r13.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r14.0<1;0>:f      r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r15.0<1;0>:f      r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r19.0<1;0>:f      r5.0<1>:f        {Compacted,F@7}
// Block g+1 (u = 1): its weight scale is the high half of the pair; B reloaded for the next 32 weight bytes, then tiles 0 and 1 again
L3528:
        join (8|M0)                          L5648                                
L3544:
(W)     or (1|M0)                r2.5<1>:d     r56.4<0;1,0>:d    1:w              
        mov (8|M0)               r69.0<1>:f    r57.0<1;1,0>:hf                 
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     5:w               {I@1}
(W)     shl (1|M0)               r8.0<1>:d     r2.5<0;1,0>:d     3:w               {Compacted,F@4}
        add (8|M0)               acc0.0<1>:d   r52.0<1;1,0>:d    r2.6<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r8.1<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   -4:w              
(W)     shr (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:ud    30:w               {F@3}
        addc (8|M0)              r4.0<1>:ud    r34.5<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@2}
        addc (8|M0)              r72.0<1>:ud   r53.0<1;1,0>:ud   r8.1<0;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r6.1<2>:ud    r5.0<1;1,0>:ud    r34.6<0;1,0>:ud  {I@2}
        mov (8|M0)               r6.0<2>:d     r4.0<1;1,0>:d                   
        add3 (8|M0)              r74.0<1>:ud   acc0.0<1;0>:ud    r54.0<1;0>:ud     r9.0<0>:ud      
        send.ugm (8|M0)          r76      r6      null:0  0x0            0x04804580           {A@2,$3} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W)     mul (1|M0)               acc0.0<1>:d   r2.5<0;1,0>:d     r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r75.0<1>:d    r2.5<0;1,0>:d     r2.2<0;1,0>:d   
(~f1.0) goto (8|M0)                          L4672                  L4672                
L3792:
        addc (8|M0)              r3.0<1>:ud    r72.0<1;1,0>:ud   r34.7<0;1,0>:ud  {AccWrEn,Compacted}
(W)     add (1|M0)               r2.5<1>:d     r75.0<0;1,0>:d    r33.2<0;1,0>:d   {I@3}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r74.0<1;0>:ud     r56.0<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r55.0<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {$3.src}
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r55.1<0>:ud      {I@3}
        addc (8|M0)              r17.0<1>:ud   r5.0<1;1,0>:ud    r55.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r18.0<2>:d    r5.0<1;1,0>:d                   
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r16.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r21.0<1>:ud   r17.0<1;1,0>:ud   r55.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                   
        add (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud  r20.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r25.0<1>:ud   r21.0<1;1,0>:ud   r55.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r22.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r55.3<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r22.1<2>:d    r20.0<1;1,0>:d                  
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r3.0<1;1,0>:ud    r55.5<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100580           {A@7,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r10      r22     null:0  0x0            0x04100580           {A@3,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r18.1<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r21.0<1;1,0>:d                   {$9.src}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        addc (8|M0)              r21.0<1>:ud   r3.0<1;1,0>:ud    r55.7<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (8|M0)          r9       r18     null:0  0x0            0x04100580           {A@4,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r6.1<2>:d     r24.0<1;1,0>:d                  
        add (8|M0)               r18.1<2>:ud   r26.0<1;1,0>:ud   r24.0<1;1,0>:ud  {Compacted,$11.src}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r25.0<1;1,0>:d                  
        send.ugm (8|M0)          r11      r6      null:0  0x0            0x04100580           {A@4,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r12      r18     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r16.1<2>:ud   r27.0<1;0>:ud     r4.0<1;0>:ud      r55.4<0>:ud     
        add3 (8|M0)              r6.1<2>:ud    r22.0<1;0>:ud     r4.0<1;0>:ud      r55.6<0>:ud      {$12.src}
        add3 (8|M0)              r18.1<2>:ud   r23.0<1;0>:ud     r4.0<1;0>:ud      r56.1<0>:ud      {$13.src}
        mov (8|M0)               r16.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r6.0<2>:d     r20.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r21.0<1;1,0>:d                  
        send.ugm (8|M0)          r13      r16     null:0  0x0            0x04100580           {A@3,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r14      r6      null:0  0x0            0x04100580           {A@2,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r15      r18     null:0  0x0            0x04100580           {A@1,$0} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     2:w              
(W)     shr (1|M0)               r16.0<1>:ud   r2.5<0;1,0>:ud    30:w               {$14.src}
(W)     addc (1|M0)              r17.0<1>:ud   r2.6<0;1,0>:ud    r33.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r6.0<2>:f     r17.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r22.0<0;0>:ud     r16.0<0;0>:ud     r34.4<0>:ud      {I@1}
// the eight token scales words[(g+u)*m + base ..+7] as one block load
(W)     send.ugm (1|M0)          r3       r6      null:0  0x0            0x0210C580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.allwr                           ($0,$9,$10,$11,$12,$13,$14,$15)                
// integer 8x8x32 matrix multiply-accumulate into r24..r31 (dst), accumulator input null = 0
        dpas.8x8 (8|M0)          r24:d         null:d            r76:b             r8.0:b           {$3}
// token scale * weight scale for each of the eight tokens, int -> float conversions of D, and the fused multiply-adds into sums
        mul (8|M0)               acc0.0<1>:f   r3.0<0;1,0>:f     r69.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r7.0<1>:f     r3.1<0;1,0>:f     r69.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r5.0<1>:f     r24.0<1;1,0>:d                   {Compacted,$3.dst}
        mul (8|M0)               acc2.0<1>:f   r3.2<0;1,0>:f     r69.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r3.3<0;1,0>:f     r69.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r3.4<0;1,0>:f     r69.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r14.0<1>:f    r3.5<0;1,0>:f     r69.0<1;1,0>:f   {Compacted,$2.src}
        mul (8|M0)               r15.0<1>:f    r3.6<0;1,0>:f     r69.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r19.0<1>:f    r3.7<0;1,0>:f     r69.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r12.0<1>:f    r25.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r26.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r27.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r28.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r29.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r30.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r60.0<1>:f    r60.0<1;0>:f      acc0.0<1;0>:f     r5.0<1>:f        {Compacted}
        mov (8|M0)               r5.0<1>:f     r31.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r7.0<1;0>:f       r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      acc2.0<1;0>:f     r4.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      acc3.0<1;0>:f     r13.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      r14.0<1;0>:f      r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r15.0<1;0>:f      r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      r19.0<1;0>:f      r5.0<1>:f        {Compacted,F@7}
L4672:
        join (8|M0)                          L5648                                
L4688:
(~f0.1) goto (8|M0)                          L5584                  L5584                
L4704:
        addc (8|M0)              r3.0<1>:ud    r72.0<1;1,0>:ud   r56.2<0;1,0>:ud  {AccWrEn,Compacted,F@4}
(W)     add3 (1|M0)              r2.5<1>:d     r75.0<0;0>:d      r33.2<0;0>:d      8:w              
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r74.0<1;0>:ud     r56.3<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r55.0<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {$3.src}
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r55.1<0>:ud      {I@3}
        addc (8|M0)              r17.0<1>:ud   r5.0<1;1,0>:ud    r55.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r18.0<2>:d    r5.0<1;1,0>:d                   
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r16.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r21.0<1>:ud   r17.0<1;1,0>:ud   r55.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                   
        add (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud  r20.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r25.0<1>:ud   r21.0<1;1,0>:ud   r55.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r22.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r55.3<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r22.1<2>:d    r20.0<1;1,0>:d                  
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r3.0<1;1,0>:ud    r55.5<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100580           {A@7,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r10      r22     null:0  0x0            0x04100580           {A@3,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r18.1<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r21.0<1;1,0>:d                   {$4.src}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        addc (8|M0)              r21.0<1>:ud   r3.0<1;1,0>:ud    r55.7<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (8|M0)          r9       r18     null:0  0x0            0x04100580           {A@4,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r6.1<2>:d     r24.0<1;1,0>:d                  
        add (8|M0)               r18.1<2>:ud   r26.0<1;1,0>:ud   r24.0<1;1,0>:ud  {Compacted,$6.src}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r25.0<1;1,0>:d                  
        send.ugm (8|M0)          r11      r6      null:0  0x0            0x04100580           {A@4,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r12      r18     null:0  0x0            0x04100580           {A@1,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r16.1<2>:ud   r27.0<1;0>:ud     r4.0<1;0>:ud      r55.4<0>:ud     
        add3 (8|M0)              r6.1<2>:ud    r22.0<1;0>:ud     r4.0<1;0>:ud      r55.6<0>:ud      {$7.src}
        add3 (8|M0)              r18.1<2>:ud   r23.0<1;0>:ud     r4.0<1;0>:ud      r56.1<0>:ud      {$8.src}
        mov (8|M0)               r16.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r6.0<2>:d     r20.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r21.0<1;1,0>:d                  
        send.ugm (8|M0)          r13      r16     null:0  0x0            0x04100580           {A@3,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r14      r6      null:0  0x0            0x04100580           {A@2,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r15      r18     null:0  0x0            0x04100580           {A@1,$11} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     2:w              
(W)     shr (1|M0)               r16.0<1>:ud   r2.5<0;1,0>:ud    30:w               {$9.src}
(W)     addc (1|M0)              r17.0<1>:ud   r2.6<0;1,0>:ud    r33.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r6.0<2>:f     r17.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r22.0<0;0>:ud     r16.0<0;0>:ud     r34.4<0>:ud      {I@1}
// the eight token scales words[(g+u)*m + base ..+7] as one block load
(W)     send.ugm (1|M0)          r3       r6      null:0  0x0            0x0210C580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.allwr                           ($3,$5,$6,$7,$8,$9,$10,$11)                
// integer 8x8x32 matrix multiply-accumulate into r24..r31 (dst), accumulator input null = 0
        dpas.8x8 (8|M0)          r24:d         null:d            r76:b             r8.0:b           {$4}
// token scale * weight scale for each of the eight tokens, int -> float conversions of D, and the fused multiply-adds into sums
        mul (8|M0)               acc0.0<1>:f   r3.0<0;1,0>:f     r69.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r7.0<1>:f     r3.1<0;1,0>:f     r69.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r5.0<1>:f     r24.0<1;1,0>:d                   {Compacted,$4.dst}
        mul (8|M0)               acc2.0<1>:f   r3.2<0;1,0>:f     r69.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r3.3<0;1,0>:f     r69.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r3.4<0;1,0>:f     r69.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r14.0<1>:f    r3.5<0;1,0>:f     r69.0<1;1,0>:f   {Compacted,$2.src}
        mul (8|M0)               r15.0<1>:f    r3.6<0;1,0>:f     r69.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r19.0<1>:f    r3.7<0;1,0>:f     r69.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r12.0<1>:f    r25.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r26.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r27.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r28.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r29.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r30.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      acc0.0<1;0>:f     r5.0<1>:f        {Compacted}
        mov (8|M0)               r5.0<1>:f     r31.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r7.0<1;0>:f       r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      acc2.0<1;0>:f     r4.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      acc3.0<1;0>:f     r13.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r14.0<1;0>:f      r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r15.0<1;0>:f      r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r19.0<1;0>:f      r5.0<1>:f        {Compacted,F@7}
// loop back while g < blocks
L5584:
        join (8|M0)                          L5648                                
L5600:
(W)     add (1|M0)               r56.4<1>:d    r56.4<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r56.4<0;1,0>:ud   r33.4<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L5648                  L1344                
// Store: for i = 0..15, if token + i < live then y[(token + i) * n + row] = sums[i] (one 8-lane store per token)
L5648:
        join (8|M0)                          L8904                                
L5664:
(W)     mul (1|M0)               acc0.0<1>:d   r33.2<0;1,0>:d    r2.8<0;1,0>:uw   {F@4}
(W)     mach (1|M0)              r3.0<1>:d     r33.2<0;1,0>:d    r2.4<0;1,0>:d   
(W)     mov (1|M0)               r56.5<1>:d    r1.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r56.7<1>:d    r33.2<0;1,0>:d    1:w              
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,A@1}
(W)     mov (1|M0)               r56.6<1>:d    r1.7<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$3.src}
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r56.7<0;1,0>:ud   r33.3<0;1,0>:ud 
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r60:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L6016                  L6016                
L5880:
(W)     mul (1|M0)               acc0.0<1>:d   r56.7<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r56.7<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r47:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
L6016:
        join (8|M0)                          L8904                                
L6032:
(W)     add (1|M0)               r57.4<1>:d    r33.2<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r57.4<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L6224                  L6224                
L6080:
(W)     mul (1|M0)               acc0.0<1>:d   r57.4<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r57.4<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($13,$14)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r43:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
L6224:
        join (8|M0)                          L8904                                
L6240:
(W)     add (1|M0)               r57.5<1>:d    r33.2<0;1,0>:d    3:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r57.5<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L6432                  L6432                
L6288:
(W)     mul (1|M0)               acc0.0<1>:d   r57.5<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r57.5<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r46:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
L6432:
        join (8|M0)                          L8904                                
L6448:
(W)     add (1|M0)               r57.6<1>:d    r33.2<0;1,0>:d    4:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r57.6<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L6640                  L6640                
L6496:
(W)     mul (1|M0)               acc0.0<1>:d   r57.6<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r57.6<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r50:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
L6640:
        join (8|M0)                          L8904                                
L6656:
(W)     add (1|M0)               r57.7<1>:d    r33.2<0;1,0>:d    5:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r57.7<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L6848                  L6848                
L6704:
(W)     mul (1|M0)               acc0.0<1>:d   r57.7<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r57.7<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r49:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L6848:
        join (8|M0)                          L8904                                
L6864:
(W)     add (1|M0)               r71.1<1>:d    r33.2<0;1,0>:d    6:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r71.1<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L7056                  L7056                
L6912:
(W)     mul (1|M0)               acc0.0<1>:d   r71.1<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r71.1<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$4,$13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r42:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L7056:
        join (8|M0)                          L8904                                
L7072:
(W)     add (1|M0)               r71.2<1>:d    r33.2<0;1,0>:d    7:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r71.2<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L7264                  L7264                
L7120:
(W)     mul (1|M0)               acc0.0<1>:d   r71.2<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r71.2<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$4,$5,$13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r41:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
L7264:
        join (8|M0)                          L8904                                
L7280:
(W)     add (1|M0)               r71.3<1>:d    r33.2<0;1,0>:d    8:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r71.3<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L7472                  L7472                
L7328:
(W)     mul (1|M0)               acc0.0<1>:d   r71.3<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r71.3<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$4,$5,$6,$13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r40:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
L7472:
        join (8|M0)                          L8904                                
L7488:
(W)     add (1|M0)               r71.4<1>:d    r33.2<0;1,0>:d    9:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r71.4<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L7680                  L7680                
L7536:
(W)     mul (1|M0)               acc0.0<1>:d   r71.4<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r71.4<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r45:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
L7680:
        join (8|M0)                          L8904                                
L7696:
(W)     add (1|M0)               r71.5<1>:d    r33.2<0;1,0>:d    10:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r71.5<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L7888                  L7888                
L7744:
(W)     mul (1|M0)               acc0.0<1>:d   r71.5<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r71.5<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r39:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
L7888:
        join (8|M0)                          L8904                                
L7904:
(W)     add (1|M0)               r71.6<1>:d    r33.2<0;1,0>:d    11:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r71.6<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L8096                  L8096                
L7952:
(W)     mul (1|M0)               acc0.0<1>:d   r71.6<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r71.6<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r44:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
L8096:
        join (8|M0)                          L8904                                
L8112:
(W)     add (1|M0)               r71.7<1>:d    r33.2<0;1,0>:d    12:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r71.7<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L8304                  L8304                
L8160:
(W)     mul (1|M0)               acc0.0<1>:d   r71.7<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r71.7<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r48:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
L8304:
        join (8|M0)                          L8904                                
L8320:
(W)     add (1|M0)               r73.0<1>:d    r33.2<0;1,0>:d    13:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r73.0<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L8488                  L8488                
L8360:
(W)     mul (1|M0)               acc0.0<1>:d   r73.0<0;1,0>:d    r2.8<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r73.0<0;1,0>:d    r2.4<0;1,0>:d    {Compacted}
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r38:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
L8488:
        join (8|M0)                          L8904                                
L8504:
(W)     add (1|M0)               r73.1<1>:d    r33.2<0;1,0>:d    14:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r73.1<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L8696                  L8696                
L8552:
(W)     mul (1|M0)               acc0.0<1>:d   r73.1<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r73.1<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r37:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
L8696:
        join (8|M0)                          L8904                                
L8712:
(W)     add (1|M0)               r73.2<1>:d    r33.2<0;1,0>:d    15:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r73.2<0;1,0>:ud   r33.3<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L8904                  L8904                
L8760:
(W)     mul (1|M0)               acc0.0<1>:d   r73.2<0;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r73.2<0;1,0>:d    r2.4<0;1,0>:d   
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r35.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r56.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r8.1<2>:ud    r10.0<1;0>:ud     r4.0<1;0>:ud      r56.6<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r8      r36:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
L8904:
        join (8|M0)                          L8920                                
L8920:
(W)     mov (8|M0)               r127.0<1>:f   r32.0<1;1,0>:f                   {Compacted}
// Exit: the thread ends.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L8944:
(W)     mov (16|M0)              null<1>:ud    0xC641C322:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC901CB63:ud                             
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
