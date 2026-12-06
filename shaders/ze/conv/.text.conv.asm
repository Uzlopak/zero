// conv: depthwise causal conv + SiLU, one 128-work-item group per head of 128 channels (port of shaders/qwen35_conv.comp;
// source shaders/ze/conv.cl). Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on.
// Runs at logical SIMD16 ((16|M0) = two 8-wide halves). Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
//
// Arguments (inline payload r4/r5, inferred from use): x*, w*, y*, history*, step*, heads (N), extra (EXTRA), flags.
// Per lane: channel c = head*128 + local id; r20.. = history load, r48.. = tap load; r34/r44/r46 = the three past values in the loop; r68 = mixed.
// Per token t < step.tokens: value = x[t*heads*128 + c]; mixed = SiLU(dot(past ++ value, taps)); past shifts by one;
// heads < extra are L2 normalized with the lane sum in Vulkan's order (see sum16 in conv.cl); then y[t*heads*128 + c] = mixed.
// flags bit 1 defers the history write (qwen35_conv_commit publishes it).

// Prologue (compiler boilerplate): read the per-thread and cross-thread payload with block reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r15.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r17.0<1>:d    r15.1<0;1,0>:d                   {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r5.0<0;1,0>:ud    0x4:ud              {AccWrEn,$1.dst}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r17.0<0;1,0>:d    7:w               {Compacted,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (16|M0)              r26.0<1>:d    r2.0<0;1,0>:d     r1.0<1;1,0>:uw   {I@2}
        mul (16|M0)              r8.0<1>:d     r26.0<1;1,0>:d    3:w               {Compacted,I@1}
        shl (16|M0)              r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r14.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r14.1<2>:ud   r10.0<0;1,0>:ud   r5.1<0;1,0>:ud  
        addc (8|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
// Fetch step.tokens and step.epsilon (step* + 4, 8 bytes) into r28.
(W)     send.ugm (1|M0)          r28      r14     null:0  0x0            0x02109580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r29.1<2>:ud   r16.0<1;0>:ud     r8.0<1;0>:ud      r4.7<0>:ud       {I@2}
        add3 (8|M8)              r31.1<2>:ud   r18.0<1;0>:ud     r9.0<1;0>:ud      r4.7<0>:ud       {I@2}
        mov (8|M0)               r29.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r31.0<2>:d    r13.0<1;1,0>:d                  
        shl (16|M0)              r10.0<1>:d    r26.0<1;1,0>:d    2:w               {Compacted}
// history[3c .. 3c+2] -> the three past values
        send.ugm (16|M0)         r20      r29     null:0  0x0            0x08602580           {A@2,$4} // wr:4+0, rd:6; load.ugm.d32x3.a64
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        addc (8|M0)              r40.0<1>:ud   r2.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r42.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r4.3<0>:ud       {I@2}
        addc (8|M8)              r41.0<1>:ud   r3.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r43.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r4.3<0>:ud      
(W)     mov (1|M0)               r17.1<1>:d    r28.0<0;1,0>:d                   {$3.dst}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r17.1<0;1,0>:d    0:w               {Compacted,I@1}
        mov (16|M0)              r34.0<1>:f    r20.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (16|M0)              r36.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r38.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
(~f0.0) goto (16|M0)                         L752                  L752                
L712:
        mov (16|M0)              r44.0<1>:ud   r36.0<1;1,0>:ud                  {F@2}
        mov (16|M0)              r46.0<1>:f    r38.0<1;1,0>:f                   {Compacted,F@1}
        goto (16|M0)                         L752                  L2608                
L752:
        join (16|M0)                         L2608                                
L768:
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:d     r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r5.6<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r6.0<2>:d     r40.0<1;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        mov (8|M8)               r8.0<2>:d     r41.0<1;1,0>:d                  
(W)     add (1|M0)               r10.0<1>:d    r3.0<0;1,0>:d     15:w               {Compacted,I@2}
        mov (8|M0)               r6.1<2>:d     r42.0<1;1,0>:d                  
        mov (8|M8)               r8.1<2>:d     r43.0<1;1,0>:d                  
(W)     shr (1|M0)               r17.3<1>:ud   r10.0<0;1,0>:ud   4:w               {I@3}
// w[4c .. 4c+3] -> the four taps
        send.ugm (16|M0)         r48      r6      null:0  0x0            0x08803580           {A@2,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r17.0<0;1,0>:ud   r5.3<0;1,0>:ud  
        mov (16|M0)              r56.0<1>:f    r36.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r60.0<1>:f    r34.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r17.3<0;1,0>:d    0:w               {Compacted,I@2}
        mov (16|M0)              r34.0<1>:f    r38.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r17.2<1>:d    r28.1<0;1,0>:d                  
(W)     shl (1|M0)               r33.0<1>:d    r15.8<0;1,0>:ub   2:w              
(W)     mov (1|M0)               r17.4<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r58.0<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r17.5<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r58.1<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r17.6<1>:d    0:w                              
// Token loop. Loads x[t*heads*128 + c], then dot(past ++ value, taps) as mul + three mads in tap order,
// and SiLU as v * rcp(1 + exp2(v * -log2 e)) (math.exp is the native exp2, math.inv the native reciprocal).
L1080:
(W)     mul (1|M0)               acc0.0<1>:d   r17.6<0;1,0>:d    r5.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r2.0<1>:d     r17.6<0;1,0>:d    r5.2<0;1,0>:d   
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@1}
        sync.allrd                           ($5,$6)                
        add (16|M0)              r6.0<1>:d     r3.0<0;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r62.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r62.0<1;1,0>:ud   r17.4<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r64.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r63.0<1;1,0>:ud   r17.4<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r64.0<1;0>:ud     r58.0<0>:ud      {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r65.0<1;0>:ud     r58.0<0>:ud      {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// load x[t * heads * 128 + c]
        send.ugm (16|M0)         r66      r11     null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$7.dst}
        mul (16|M0)              acc0.0<1>:f   r66.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r34.0<1>:f       {F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r60.0<1>:f      
        mul (16|M0)              r22.0<1>:f    acc0.0<1;1,0>:f   -1.442695e+00:f              
        math.exp (16|M0)         r24.0<1>:f    r22.0<1;1,0>:f                   {@1,$8}
        add (16|M0)              r24.0<1>:f    r24.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        math.inv (16|M0)         r24.0<1>:f    r24.0<1;1,0>:f                   {@1,$9}
        mul (16|M0)              r68.0<1>:f    acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted,$9.dst}
(~f0.1) goto (16|M0)                         L2280                  L2280                
// Heads below `extra`: lane sum of mixed*mixed (sum16 order), partial sums via SLM, barrier, total = epsilon + partial[0..7] in order.
L1432:
        mul (16|M0)              r2.0<1>:f     r68.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@1}
(W)     mov (4|M0)               r59.0<1>:f    r2.0<1;1,0>:f                    {F@1}
(W)     mov (4|M0)               r33.4<1>:f    r2.4<1;1,0>:f                   
(W)     mov (4|M0)               r74.0<1>:f    r3.0<1;1,0>:f                   
(W)     mov (4|M0)               r58.4<1>:f    r3.4<1;1,0>:f                   
// SLM fence + workgroup barrier #1 (all lanes finished reading the previous token's partial sums).
(W)     send.slm (1|M0)          r6       r15     null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r7.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r7.10<1>:ub   r15.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r7      null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (8|M0)               r8.0<1>:w     0x76543210:v                              
(W)     add (8|M0)               r8.8<1>:w     r8.0<1;1,0>:w     8:w               {I@1}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r8.0<1;1,0>:w     0:w               {I@1}
(~f1.1) goto (16|M0)                         L1888                  L1888                
// lane 0 of each subgroup adds its 16 squares as scalars in sum16 order
L1664:
(W)     add (1|M0)               r2.0<1>:f     r59.0<0;1,0>:f    r59.1<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r2.1<1>:f     r59.2<0;1,0>:f    r59.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r33.4<0;1,0>:f    r33.5<0;1,0>:f   {F@5}
(W)     add (1|M0)               r3.2<1>:f     r33.6<0;1,0>:f    r33.7<0;1,0>:f  
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r7.1<1>:f     r74.0<0;1,0>:f    r74.1<0;1,0>:f   {F@6}
(W)     add (1|M0)               r7.2<1>:f     r74.2<0;1,0>:f    r74.3<0;1,0>:f  
(W)     add (1|M0)               r8.1<1>:f     r58.4<0;1,0>:f    r58.5<0;1,0>:f   {A@2}
(W)     add (1|M0)               r8.2<1>:f     r58.6<0;1,0>:f    r58.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r6.0<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@6}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.2<0;1,0>:f    {F@5}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     r8.2<0;1,0>:f    {F@4}
(W)     add (1|M0)               r7.0<1>:f     r3.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r2.0<1>:f     r7.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
// store partial[subgroup id] = subgroup sum
(W)     send.slm (1|M0)          null     r33     r2:1    0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1888:
        join (16|M0)                         L2280                                
// barrier #2 (partial sums visible), then total = epsilon + partial[s] sequentially over the eight subgroups
L1904:
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.slm (1|M0)          r2       r15     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r15.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(f0.0)  goto (16|M0)                         L2200                  L2200                
L2016:
(W)     mov (1|M0)               r17.7<1>:d    0:w                              
(W)     mov (1|M0)               r28.2<1>:f    r17.2<0;1,0>:f                  
L2048:
(W)     shl (1|M0)               r2.0<1>:d     r17.7<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r17.7<1>:d    r17.7<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$14.src}
// load partial[s]
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r17.7<0;1,0>:ud   r17.3<0;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     add (1|M0)               r28.3<1>:f    r28.2<0;1,0>:f    r3.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r28.4<1>:f    r28.3<0;1,0>:f                   {F@1}
(~f1.0) goto (16|M0)                         L2200                  L2232                
L2168:
(W)     mov (1|M0)               r28.2<1>:f    r28.3<0;1,0>:f                  
(W)     jmpi                                 L2048                                
L2200:
        join (16|M0)                         L2232                                
L2216:
(W)     mov (1|M0)               r28.4<1>:f    r17.2<0;1,0>:f                  
L2232:
        join (16|M0)                         L2280                                
L2248:
        sync.nop                             null                             {Compacted,F@1}
// mixed *= rsqrt(total) (math.rsqt, then a multiply)
(W)     math.rsqt (1|M0)         r2.0<1>:f     r28.4<0;1,0>:f                   {$0}
        mul (16|M0)              r68.0<1>:f    r68.0<1;1,0>:f    r2.0<0;1,0>:f    {Compacted,$0.dst}
// store y[t*heads*128 + c] = mixed (below), advance t, loop
L2280:
        join (16|M0)                         L2552                                
L2296:
        sync.nop                             null                             {Compacted,$12.src}
        addc (8|M0)              r2.0<1>:ud    r62.0<1;1,0>:ud   r17.5<0;1,0>:ud  {AccWrEn,Compacted,F@1}
(W)     add (1|M0)               r17.6<1>:d    r17.6<0;1,0>:d    1:w              
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r63.0<1;1,0>:ud   r17.5<0;1,0>:ud  {AccWrEn,$14.src}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r17.6<0;1,0>:ud   r17.1<0;1,0>:ud  {I@3}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r7.1<2>:ud    r6.0<1;0>:ud      r64.0<1;0>:ud     r58.1<0>:ud      {I@4}
        add3 (8|M8)              r9.1<2>:ud    r12.0<1;0>:ud     r65.0<1;0>:ud     r58.1<0>:ud      {I@2}
        mov (8|M0)               r7.0<2>:d     r2.0<1;1,0>:d                   
        mov (8|M8)               r9.0<2>:d     r3.0<1;1,0>:d                   
        mov (16|M0)              r70.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
// store y[t * heads * 128 + c]
        send.ugm (16|M0)         null     r7      r68:2   0x0            0x08000584           {A@1,$6} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (16|M0)              r72.0<1>:f    r66.0<1;1,0>:f                   {Compacted}
(~f1.1) goto (16|M0)                         L2552                  L2552                
L2496:
        mov (16|M0)              r60.0<1>:ud   r56.0<1;1,0>:ud                 
        mov (16|M0)              r56.0<1>:ud   r34.0<1;1,0>:ud                  {F@2}
        mov (16|M0)              r34.0<1>:f    r66.0<1;1,0>:f                   {Compacted,I@1}
(W)     jmpi                                 L1080                                
L2552:
        join (16|M0)                         L2608                                
L2568:
        mov (16|M0)              r44.0<1>:ud   r34.0<1;1,0>:ud                  {F@1}
        mov (16|M0)              r46.0<1>:ud   r72.0<1;1,0>:ud                 
        mov (16|M0)              r34.0<1>:f    r70.0<1;1,0>:f                   {Compacted,I@2}
L2608:
        join (16|M0)                         L2624                                
// After the token loop: when flags bit 1 is clear, write the history back (three words per channel).
L2624:
(W)     and (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d     2:w               {Compacted,$12.src}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(~f1.0) goto (16|M0)                         L2728                  L2728                
L2664:
        sync.allrd                           ($6,$11)                
        mov (16|M0)              r6.0<1>:ud    r34.0<1;1,0>:ud                  {F@1}
        mov (16|M0)              r8.0<1>:f     r44.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r10.0<1>:f    r46.0<1;1,0>:f                   {Compacted}
// store history[3c .. 3c+2] = past
        send.ugm (16|M0)         null     r29     r6:6    0x0            0x08002584           {A@1,$1} // wr:4+6, rd:0; store.ugm.d32x3.a64
L2728:
        join (16|M0)                         L2744                                
// Exit: the thread ends.
L2744:
(W)     mov (8|M0)               r127.0<1>:f   r15.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L2768:
(W)     mov (16|M0)              null<1>:ud    0x90EB1ED1:ud                             
(W)     mov (16|M0)              null<1>:ud    0xEA944787:ud                             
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
