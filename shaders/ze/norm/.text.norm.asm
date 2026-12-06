// norm: RMSNorm, one 128-work-item group per token (port of shaders/qwen35_norm.comp; source shaders/ze/norm.cl).
// Baseline from `ocloc compile -device arl-h` with `// ze-options:` (stateful 32-bit surface offsets: every buffer is under 4 GB); hand-kept from here on.
// Runs at logical SIMD16 (a (16|M0) instruction is two 8-wide halves) so the lane layout equals Vulkan's subgroup-16 shader.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing integer/float/any-pipe instruction.
//
// Registers (meanings inferred from use):
//   cross-thread payload: r5.2 width, r5.3 flags, r5.7 / r6.0 / r6.1 / r6.2 / r6.3 surface offsets of delta / w / y / h / step
//   r3.0 group id = token index, r3.1 step.tokens, r3.2 step.epsilon, r3.4 row index, r9 base = row * width, r35 target = group * width
//   r7.5 total of the eight subgroup sums, r8.4 scale; per lane: r10 lane id, r12 loop index i, r14 running square sum
// Bit parity with Vulkan: the lane sum is built in sum16()'s order (see norm.cl), and total/width + epsilon is one mad with 1/width.
// Prologue (compiler boilerplate): read the per-thread header and the cross-thread payload with block reads, then fetch step.tokens (step + 4 bytes);
// leave the whole group when group id >= tokens (uniform per group). r3.0 group id, r3.1 tokens.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    4:w                              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d                    {I@4}
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x22108500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r3.1<1>:d     r5.0<0;1,0>:d                    {$3.dst}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r3.0<0;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L2072                  L2072                
// Fetch step.epsilon (step + 8 bytes) into r3.2. flags bit 2 picks the row: row = last ? tokens - 1 : group (r3.4); r9 = row * width (base); r10 = lane id (0..127).
// The goto skips pass 1 for lanes with lane id >= width (never taken for the model's widths).
L424:
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r7.0<1>:ud    8:w                              
(W)     and (1|M0)               r3.3<1>:d     r5.3<0;1,0>:d     4:w               {Compacted}
        mov (16|M0)              r10.0<1>:d    r1.0<1;1,0>:uw                  
(W)     send.ugm (1|M0)          r8       r7      null:0  a0.0        0x22108500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (1|M0)    (eq)f1.0   r3.5<1>:d     r3.3<0;1,0>:d     0:w               {I@2}
(W)     add (1|M0)               r4.1<1>:d     r3.1<0;1,0>:d     -1:w               {Compacted}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r5.2<0;1,0>:ud    r10.0<1;1,0>:ud  {I@3}
(W)     bfn.0xD8 (1|M0)          r3.4<1>:ud    r3.5<0;0>:ud      r3.0<0;0>:ud      r4.1<0>:ud       {I@2} // s0&s1|~s0&s2
(W)     mul (1|M0)               acc0.0<1>:d   r3.4<0;1,0>:d     r5.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r9.0<1>:d     r3.4<0;1,0>:d     r5.2<0;1,0>:d   
(W)     mov (1|M0)               r3.2<1>:f     r8.0<0;1,0>:f                    {Compacted,$4.dst}
(f0.0)  goto (16|M0)                         L640                  L640                
// width <= lane: the square sum stays 0.
L608:
        mov (16|M0)              r14.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L640                  L944                
L640:
        join (16|M0)                         L944                                
// Pass 1 setup: r12 = i = lane id, r14 = square = 0, flag f0.1 = (flags bit 0 == 0), i.e. no delta to add.
L656:
(W)     and (1|M0)               r3.6<1>:d     r5.3<0;1,0>:d     1:w              
        mov (16|M0)              r12.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r14.0<1>:f    0.0:f                               {Compacted,I@4}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r3.6<0;1,0>:d     0:w               {I@1}
// Pass 1 loop: v = h[base + i] (16 lanes, 4 bytes each, stateful surface r6.2 = h).
L704:
        add (16|M0)              r16.0<1>:d    r9.0<0;1,0>:d     r12.0<1;1,0>:d   {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.src}
        shl (16|M0)              r18.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@2}
        send.ugm (16|M0)         r20      r18     null:0  a0.0        0x24200500           {ExBSO,A@1,$6} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(f0.1)  goto (16|M0)                         L856                  L856                
// flags bit 0: delta[base + i] (surface r5.7), v = h + delta, stored back to h[base + i].
L776:
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        send.ugm (16|M0)         r22      r18     null:0  a0.0        0x24200500           {ExBSO,$7} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.dst}
        add (16|M0)              r20.0<1>:f    r20.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$6.dst}
        send.ugm (16|M0)         null     r18     r20:2   a0.0        0x24000504           {ExBSO,A@1,$5} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
L856:
        join (16|M0)                         L944                                
// square += v * v (one mad); i += 128; loop while i < width.
L872:
        add (16|M0)              r24.0<1>:d    r12.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r24.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        mad (16|M0)              r14.0<1>:f    r14.0<1;0>:f      r20.0<1;0>:f      r20.0<1>:f       {Compacted,$6.dst}
(~f1.1) goto (16|M0)                         L944                  L944                
L920:
        mov (16|M0)              r12.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L704                                
// Lane sum in Vulkan's order. The sub-group shuffles became plain register moves: lane 0 of each 16-lane half reads the squares as scalars and adds
// them as ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)) and the same for lanes 8..15, then low + high (sum16 in norm.cl). Only lane 0 of the subgroup uses the result.
L944:
        join (16|M0)                         L2072                                
L960:
(W)     mov (8|M0)               r26.0<1>:w    0x76543210:v                              
(W)     mov (4|M0)               r48.0<1>:f    r14.0<1;1,0>:f                   {F@2}
(W)     add (8|M0)               r26.8<1>:w    r26.0<1;1,0>:w    8:w               {I@1}
(W)     mov (4|M0)               r9.4<1>:f     r14.4<1;1,0>:f                  
        cmp (16|M0)   (eq)f1.0   null<1>:w     r26.0<1;1,0>:w    0:w               {I@1}
(W)     mov (4|M0)               r49.0<1>:f    r15.0<1;1,0>:f                  
(W)     mov (4|M0)               r27.4<1>:ud   r15.4<1;1,0>:ud                 
(~f1.0) goto (16|M0)                         L1360                  L1360                
// Lane 0 adds in that order, then stores its sum to SLM word subgroup id (partial[sgid]); r2.8 holds the subgroup id.
L1088:
(W)     add (1|M0)               r3.7<1>:f     r48.0<0;1,0>:f    r48.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r4.2<1>:f     r48.2<0;1,0>:f    r48.3<0;1,0>:f  
(W)     add (1|M0)               r4.4<1>:f     r9.4<0;1,0>:f     r9.5<0;1,0>:f    {F@4}
(W)     add (1|M0)               r4.5<1>:f     r9.6<0;1,0>:f     r9.7<0;1,0>:f   
(W)     add (1|M0)               r5.1<1>:f     r49.0<0;1,0>:f    r49.1<0;1,0>:f   {F@5}
(W)     add (1|M0)               r6.4<1>:f     r49.2<0;1,0>:f    r49.3<0;1,0>:f  
(W)     add (1|M0)               r6.6<1>:f     r27.4<0;1,0>:f    r27.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r6.7<1>:f     r27.6<0;1,0>:f    r27.7<0;1,0>:f  
(W)     add (1|M0)               r4.3<1>:f     r3.7<0;1,0>:f     r4.2<0;1,0>:f    {F@7}
(W)     add (1|M0)               r4.6<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@6}
(W)     add (1|M0)               r6.5<1>:f     r5.1<0;1,0>:f     r6.4<0;1,0>:f    {F@5}
(W)     add (1|M0)               r7.1<1>:f     r6.6<0;1,0>:f     r6.7<0;1,0>:f    {F@4}
(W)     add (1|M0)               r4.7<1>:f     r4.3<0;1,0>:f     r4.6<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.2<1>:f     r6.5<0;1,0>:f     r7.1<0;1,0>:f    {F@2}
(W)     shl (1|M0)               r28.0<1>:d    r2.8<0;1,0>:ub    2:w              
(W)     add (1|M0)               r27.0<1>:f    r4.7<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     send.slm (1|M0)          null     r28     r27:1   0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1360:
        join (16|M0)                         L2072                                
// Workgroup barrier: SLM fence, then signal the barrier and wait. Then n = number of subgroups = ceil(128 / 16) (r7.4) from the local size.
L1376:
(W)     send.slm (1|M0)          r29      r2      null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r30.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r30.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r29.0<1;1,0>:ud                  {$9.dst}
(W)     send.gtwy (1|M0)         null     r30     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mul (1|M0)               acc0.0<1>:d   r5.5<0;1,0>:d     r5.8<0;1,0>:uw  
(W)     mach (1|M0)              r31.0<1>:d    r5.5<0;1,0>:d     r5.4<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r31.0<0;1,0>:d    r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r32.0<1>:d    r31.0<0;1,0>:d    r5.6<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r7.3<1>:d     r32.0<0;1,0>:d    15:w               {Compacted,I@1}
(W)     shr (1|M0)               r7.4<1>:ud    r7.3<0;1,0>:ud    4:w               {I@1}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r7.4<0;1,0>:d     0:w               {I@1}
(~f0.1) goto (16|M0)                         L1592                  L1592                
L1568:
(W)     mov (1|M0)               r7.5<1>:f     0.0:f                               {Compacted}
        goto (16|M0)                         L1592                  L1744                
L1592:
        join (16|M0)                         L1744                                
// total = partial[0] + partial[1] + ... in order (r7.7 accumulates, r7.5 holds the result), sequential like the Vulkan loop.
L1608:
(W)     mov (1|M0)               r7.6<1>:d     0:w                              
(W)     mov (1|M0)               r7.7<1>:f     0.0:f                               {Compacted}
L1632:
(W)     shl (1|M0)               r33.0<1>:d    r7.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r7.6<1>:d     r7.6<0;1,0>:d     1:w              
(W)     send.slm (1|M0)          r34      r33     null:0  0x0            0x02108500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r7.6<0;1,0>:ud    r7.4<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     add (1|M0)               r7.7<1>:f     r7.7<0;1,0>:f     r34.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r7.5<1>:f     r7.7<0;1,0>:f                    {F@1}
(f1.0)  goto.b (16|M0)                       L1744                  L1632                
L1744:
        join (16|M0)                         L2072                                
L1760:
(~f0.0) goto (16|M0)                         L2072                  L2072                
// scale = rsqrt(total * (1 / width) + epsilon): 1/width by math.inv, total * (1/width) + epsilon as one mad (r8.3), then math.rsqt (r8.4 = scale).
// r35 = target = group * width.
L1776:
(W)     mov (1|M0)               r8.1<1>:f     r5.2<0;1,0>:ud                  
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.4<0;1,0>:uw   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r8.2<1>:f     r8.1<0;1,0>:f                    {$12}
(W)     mad (1|M0)               r8.3<1>:f     r3.2<0;0>:f       r8.2<0;0>:f       r7.5<0>:f        {$12.dst}
(W)     mach (1|M0)              r35.0<1>:d    r3.0<0;1,0>:d     r5.2<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r8.4<1>:f     r8.3<0;1,0>:f                    {$13}
// Pass 2 loop: y[target + i] = h[base + i] * scale * w[i], i = lane id, +128 ... (h from surface r6.2, w from r6.0, y to r6.1; two multiplies in this order).
L1872:
        add (16|M0)              r36.0<1>:d    r9.0<0;1,0>:d     r10.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        shl (16|M0)              r36.0<1>:d    r36.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (16|M0)              r42.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        send.ugm (16|M0)         r38      r36     null:0  a0.0        0x24200500           {ExBSO,A@2,$15} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (16|M0)              r46.0<1>:d    r35.0<0;1,0>:d    r10.0<1;1,0>:d   {Compacted,$14.src}
        add (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    128:w               {Compacted}
        send.ugm (16|M0)         r44      r42     null:0  a0.0        0x24200500           {ExBSO,A@4,$0} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        cmp (16|M0)   (lt)f0.1   null<1>:d     r10.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        shl (16|M0)              r46.0<1>:d    r46.0<1;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (16|M0)              acc0.0<1>:f   r38.0<1;1,0>:f    r8.4<0;1,0>:f    {Compacted,$13.dst}
        mul (16|M0)              r40.0<1>:f    acc0.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,$0.dst}
        send.ugm (16|M0)         null     r46     r40:2   a0.0        0x24000504           {ExBSO,A@1,$14} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
(f0.1)  goto.b (16|M0)                       L2072                  L1872                
// Exit: lanes rejoin and the thread ends.
L2072:
        join (16|M0)                         L2088                                
L2088:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L2112:
(W)     mov (16|M0)              null<1>:ud    0x46ED67C0:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDC5FA884:ud                             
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
