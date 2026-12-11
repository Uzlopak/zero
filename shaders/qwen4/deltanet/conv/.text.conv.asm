// conv: depthwise causal conv + SiLU, one 128-work-item group per head of 128 channels (port of shaders/qwen35_conv.comp;
// source shaders/qwen4/deltanet/conv.cl). Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on.
// Runs at logical SIMD16 ((16|M0) = two 8-wide halves). Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
// 
// Arguments (inline payload r4/r5, inferred from use): x*, w*, y*, history*, step*, heads (N), extra (EXTRA), flags.
// Per lane: channel c = head*128 + local id. Loop registers: t = r30.3, tokens = r31.0, epsilon = r31.1, the four taps
// r58/r60/r62/r64, past.x/y/z = r70/r66/r36, value = r76, mixed = r78; x and y addresses r46..r49 and r50..r53.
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
(W)     mov (8|M0)               r21.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r30.0<1>:d    r21.1<0;1,0>:d                   {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r5.0<0;1,0>:ud    0x4:ud              {AccWrEn,$1.dst}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r30.0<0;1,0>:d    7:w               {Compacted,I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (16|M0)              r6.0<1>:d     r2.0<0;1,0>:d     r1.0<1;1,0>:uw   {I@2}
        mul (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     3:w               {Compacted,I@1}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r18.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
// Fetch step.tokens and step.epsilon (step* + 4, 8 bytes) into r31.0 and r31.1.
(W)     add (1|M0)               r18.1<2>:ud   r12.0<0;1,0>:ud   r5.1<0;1,0>:ud  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r11.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
(W)     send.ugm (1|M0)          r31      r18     null:0  0x0            0x02109580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r32.1<2>:ud   r16.0<1;0>:ud     r8.0<1;0>:ud      r4.7<0>:ud       {I@2}
        add3 (8|M8)              r34.1<2>:ud   r20.0<1;0>:ud     r9.0<1;0>:ud      r4.7<0>:ud       {I@2}
        mov (8|M0)               r32.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M8)               r34.0<2>:d    r15.0<1;1,0>:d                  
        shl (16|M0)              r28.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
// send: history[3c .. 3c+2] -> the three past values (r22/r24/r26, copied to r36/r38/r40). The addresses of w
// (16c bytes), x and y (4c bytes) follow.
        send.ugm (16|M0)         r22      r32     null:0  0x0            0x08602580           {A@2,$4} // wr:4+0, rd:6; load.ugm.d32x3.a64
        shl (16|M0)              r10.0<1>:d    r28.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   30:w              
        addc (8|M0)              r42.0<1>:ud   r10.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M0)              r2.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted}
        add3 (8|M0)              r44.0<1>:ud   acc0.0<1;0>:ud    r28.0<1;0>:ud     r4.3<0>:ud       {I@3}
        addc (8|M8)              r43.0<1>:ud   r11.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        add3 (8|M8)              r45.0<1>:ud   acc0.0<1;0>:ud    r29.0<1;0>:ud     r4.3<0>:ud      
        addc (8|M0)              r46.0<1>:ud   r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        add3 (8|M0)              r48.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r4.1<0>:ud       {I@3}
        addc (8|M8)              r47.0<1>:ud   r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r49.0<1>:ud   acc0.0<1;0>:ud    r13.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M0)              r50.0<1>:ud   r2.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r52.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r4.5<0>:ud      
        addc (8|M8)              r51.0<1>:ud   r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r53.0<1>:ud   acc0.0<1;0>:ud    r13.0<1;0>:ud     r4.5<0>:ud      
// tokens == 0: past stays as loaded (the history registers r36/r54/r56) and the loop is skipped.
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r31.0<0;1,0>:d    0:w               {Compacted,$3.dst}
        mov (16|M0)              r36.0<1>:f    r22.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (16|M0)              r38.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r40.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
(~f0.0) goto (16|M0)                         L872                  L872                
L832:
        mov (16|M0)              r54.0<1>:ud   r38.0<1;1,0>:ud                  {F@2}
        mov (16|M0)              r56.0<1>:f    r40.0<1;1,0>:f                   {Compacted,F@1}
        goto (16|M0)                         L872                  L2376                
L872:
        join (16|M0)                         L2376                                
L888:
// send: w[4c .. 4c+3] -> the four taps. f1.1 = head < extra; past.x/y/z = r70/r66/r36; r30.1 = subgroup id * 4;
// t = 0; the per-token stride heads * 128 floats as bytes, r30.2 (low) and r68.0 (high).
        mov (8|M0)               r6.0<2>:d     r42.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r43.0<1;1,0>:d                  
        mov (8|M0)               r6.1<2>:d     r44.0<1;1,0>:d                  
        mov (8|M8)               r8.1<2>:d     r45.0<1;1,0>:d                  
(W)     shl (1|M0)               r2.0<1>:d     r5.2<0;1,0>:d     7:w               {Compacted}
        send.ugm (16|M0)         r58      r6      null:0  0x0            0x08803580           {A@2,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r30.0<0;1,0>:ud   r5.3<0;1,0>:ud  
        mov (16|M0)              r66.0<1>:f    r38.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r70.0<1>:f    r36.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r36.0<1>:f    r40.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r30.1<1>:d    r21.8<0;1,0>:ub   2:w              
(W)     mov (1|M0)               r30.3<1>:d    0:w                              
(W)     shl (1|M0)               r30.2<1>:d    r2.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     shr (1|M0)               r68.0<1>:ud   r2.0<0;1,0>:ud    30:w              
// Token loop. Loads value = x[t*heads*128 + c] (y's address for this token is copied to r72/r74), then
// dot(past ++ value, taps) as mul + three mads in tap order, and SiLU as v * rcp(1 + exp2(v * -log2 e))
// (math.exp is the native exp2, math.inv the native reciprocal) into r78.
L1072:
        mov (8|M0)               r6.0<2>:d     r46.0<1;1,0>:d                   {$5.src}
        mov (8|M8)               r8.0<2>:d     r47.0<1;1,0>:d                  
        mov (8|M0)               r6.1<2>:d     r48.0<1;1,0>:d                  
        mov (8|M8)               r8.1<2>:d     r49.0<1;1,0>:d                  
        mov (8|M0)               r72.0<2>:d    r50.0<1;1,0>:d                   {$8.src}
        send.ugm (16|M0)         r76      r6      null:0  0x0            0x08200580           {A@2,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r74.0<2>:d    r51.0<1;1,0>:d                  
        mov (8|M0)               r72.1<2>:d    r52.0<1;1,0>:d                  
        mov (8|M8)               r74.1<2>:d    r53.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$9.dst}
        mul (16|M0)              acc0.0<1>:f   r76.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r36.0<1>:f       {F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r70.0<1>:f      
        mul (16|M0)              r16.0<1>:f    acc0.0<1;1,0>:f   -1.442695e+00:f              
        math.exp (16|M0)         r18.0<1>:f    r16.0<1;1,0>:f                   {@1,$10}
        add (16|M0)              r18.0<1>:f    r18.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        math.inv (16|M0)         r18.0<1>:f    r18.0<1;1,0>:f                   {@1,$11}
        mul (16|M0)              r78.0<1>:f    acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,$11.dst}
// Heads below `extra` (f1.1): lane sum of mixed*mixed (sum16 order), partial sums via SLM, one barrier,
// total = epsilon + partial[0..7] in order; other heads skip to L2032.
(~f1.1) goto (16|M0)                         L2032                  L2032                
L1360:
// mixed * mixed (r2/r3), moved to scalar registers; r30.4 = (t & 1) * 32 bytes selects partial[t & 1]. Lanes other
// than 0 skip to L1776, and lane 0 of each subgroup adds its 16 squares as scalars in sum16 order into r2.0.
(W)     mov (8|M0)               r6.0<1>:w     0x76543210:v                              
        sync.allrd                           ($6,$7)                
        mul (16|M0)              r2.0<1>:f     r78.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,F@1}
(W)     add (8|M0)               r6.8<1>:w     r6.0<1;1,0>:w     8:w               {I@1}
(W)     shl (1|M0)               r5.5<1>:d     r30.3<0;1,0>:d    5:w              
        cmp (16|M0)   (eq)f0.1   null<1>:w     r6.0<1;1,0>:w     0:w               {I@2}
(W)     mov (4|M0)               r69.0<1>:f    r2.0<1;1,0>:f                    {F@1}
(W)     mov (4|M0)               r31.4<1>:f    r2.4<1;1,0>:f                   
(W)     mov (4|M0)               r88.0<1>:f    r3.0<1;1,0>:f                   
(W)     mov (4|M0)               r68.4<1>:ud   r3.4<1;1,0>:ud                  
(W)     and (1|M0)               r30.4<1>:d    r5.5<0;1,0>:d     32:w               {I@3}
(~f0.1) goto (16|M0)                         L1776                  L1776                
L1544:
(W)     add (1|M0)               r2.0<1>:f     r69.0<0;1,0>:f    r69.1<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r2.1<1>:f     r69.2<0;1,0>:f    r69.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r31.4<0;1,0>:f    r31.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r3.2<1>:f     r31.6<0;1,0>:f    r31.7<0;1,0>:f  
(W)     add (1|M0)               r6.1<1>:f     r88.0<0;1,0>:f    r88.1<0;1,0>:f   {A@4}
(W)     add (1|M0)               r6.2<1>:f     r88.2<0;1,0>:f    r88.3<0;1,0>:f  
(W)     add (1|M0)               r7.1<1>:f     r68.4<0;1,0>:f    r68.5<0;1,0>:f   {I@3}
(W)     add (1|M0)               r7.2<1>:f     r68.6<0;1,0>:f    r68.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r5.5<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {A@2}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@5}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.2<0;1,0>:f    {F@4}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.5<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r10.0<1>:d    r30.4<0;1,0>:d    r30.1<0;1,0>:d  
(W)     add (1|M0)               r2.0<1>:f     r6.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
// send: store partial[t & 1][subgroup id] = subgroup sum (SLM address r10 = r30.4 + r30.1)
(W)     send.slm (1|M0)          null     r10     r2:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1776:
        join (16|M0)                         L2032                                
// The barrier (SLM fence, signal, wait): every subgroup's sum is visible. No barrier is needed before the store:
// token t + 1 writes the other buffer, and this one is written again at t + 2, after every subgroup has read it
// and passed token t + 1's barrier.
L1792:
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r2       r21     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r3.10<1>:ub   r21.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    r30.4<0;1,0>:ud                 
// send: load partial[t & 1][0..7] in one block (r7.0..7); total = epsilon (r31.1) + partial[0] + ... + partial[7]
// in order (r13).
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210C500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r5.5<1>:f     r31.1<0;1,0>:f    r7.0<0;1,0>:f    {$13.dst}
(W)     add (1|M0)               r8.0<1>:f     r5.5<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r7.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r7.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r7.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r11.0<0;1,0>:f    r7.5<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r2.0<0;1,0>:f     r7.6<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r7.7<0;1,0>:f    {Compacted,F@1}
// mixed *= rsqrt(total) (math.rsqt, then a multiply)
(W)     math.rsqt (1|M0)         r14.0<1>:f    r13.0<0;1,0>:f                   {@1,$14}
        mul (16|M0)              r78.0<1>:f    r78.0<1;1,0>:f    r14.0<0;1,0>:f   {Compacted,$14.dst}
L2032:
        join (16|M0)                         L2320                                
// Next token: the x and y addresses advance by the stride (r30.2 low, r68.0 high), t += 1, and this token's
// y[t*heads*128 + c] = mixed is stored (address r72/r74); r84/r86 keep past.y and value for the exit.
L2048:
        addc (8|M0)              r80.0<1>:ud   r46.0<1;1,0>:ud   r30.2<0;1,0>:ud  {AccWrEn,Compacted}
(W)     add (1|M0)               r30.3<1>:d    r30.3<0;1,0>:d    1:w               {Compacted}
        add3 (8|M0)              r48.0<1>:ud   acc0.0<1;0>:ud    r48.0<1;0>:ud     r68.0<0>:ud     
        addc (8|M8)              r81.0<1>:ud   r47.0<1;1,0>:ud   r30.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r30.3<0;1,0>:ud   r31.0<0;1,0>:ud  {I@3}
        add3 (8|M8)              r49.0<1>:ud   acc0.0<1;0>:ud    r49.0<1;0>:ud     r68.0<0>:ud     
        addc (8|M0)              r82.0<1>:ud   r50.0<1;1,0>:ud   r30.2<0;1,0>:ud  {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,F@1}
        send.ugm (16|M0)         null     r72     r78:2   0x0            0x08000584           {$8} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r52.0<1>:ud   acc0.0<1;0>:ud    r52.0<1;0>:ud     r68.0<0>:ud     
        addc (8|M8)              r83.0<1>:ud   r51.0<1;1,0>:ud   r30.2<0;1,0>:ud  {AccWrEn}
        mov (16|M0)              r84.0<1>:f    r66.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r86.0<1>:f    r76.0<1;1,0>:f                   {Compacted}
        add3 (8|M8)              r53.0<1>:ud   acc0.0<1;0>:ud    r53.0<1;0>:ud     r68.0<0>:ud     
// t < tokens: past shifts (r70 = past.y, r66 = past.z, r36 = value) and the loop repeats at L1072.
(~f1.0) goto (16|M0)                         L2320                  L2320                
L2240:
        mov (16|M0)              r50.0<1>:d    r82.0<1;1,0>:d                   {I@3}
        mov (16|M0)              r46.0<1>:d    r80.0<1;1,0>:d                  
        mov (16|M0)              r70.0<1>:ud   r66.0<1;1,0>:ud                 
        mov (16|M0)              r66.0<1>:f    r36.0<1;1,0>:f                   {Compacted,I@1}
        mov (16|M0)              r36.0<1>:f    r76.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L1072                                
L2320:
        join (16|M0)                         L2376                                
L2336:
// Loop exit: the shifted past into the history registers r36/r54/r56.
        mov (16|M0)              r54.0<1>:ud   r36.0<1;1,0>:ud                  {F@1}
        mov (16|M0)              r56.0<1>:ud   r86.0<1;1,0>:ud                 
        mov (16|M0)              r36.0<1>:f    r84.0<1;1,0>:f                   {Compacted,I@2}
L2376:
        join (16|M0)                         L2392                                
// After the token loop: when flags bit 1 is clear, write the history back (three words per channel).
L2392:
(W)     and (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d     2:w               {Compacted,$6.src}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w               {Compacted,I@1}
(~f0.0) goto (16|M0)                         L2472                  L2472                
L2424:
        mov (16|M0)              r6.0<1>:ud    r36.0<1;1,0>:ud                  {F@1}
        mov (16|M0)              r8.0<1>:f     r54.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r10.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
// send: store history[3c .. 3c+2] = past
        send.ugm (16|M0)         null     r32     r6:6    0x0            0x08002584           {A@1,$15} // wr:4+6, rd:0; store.ugm.d32x3.a64
L2472:
        join (16|M0)                         L2488                                
L2488:
// Exit: the thread ends.
(W)     mov (8|M0)               r127.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L2512:
(W)     mov (16|M0)              null<1>:ud    0x5775998F:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDB5CF467:ud                             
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
