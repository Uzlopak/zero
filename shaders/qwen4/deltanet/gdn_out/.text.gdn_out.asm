// gdn_out: per head of 128 channels y = RMSNorm(o) * w * SiLU(z), grid (heads, tokens), one 128-work-item group per (token, head)
// (port of shaders/qwen35_gdn_out.comp; source shaders/qwen4/deltanet/gdn_out.cl). Baseline from `ocloc compile -device arl-h
// -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on. Logical SIMD16 ((16|M0) = two 8-wide halves).
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
// 
// Arguments (inline payload r4, inferred from use): x* r4.0/1, w* r4.2/3, z* r4.4/5, y* r4.6/7 (lo/hi), then step*, heads. Group id y = token, group id x = head;
// at = (token * heads + head) * 128 + local id indexes x, z and y. Groups with token >= step.tokens leave the kernel.
// Bit parity with Vulkan: the lane sum has sum16's order (see gdn_out.cl); total * (1/128) + epsilon is one mad;
// SiLU is z * rcp(1 + exp2(z * -log2 e)) (math.exp = native exp2, math.inv = native reciprocal).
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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($1,$2)                
(W)     mov (1|M0)               r3.1<1>:d     r5.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.2<1>:d     r5.1<0;1,0>:d                   
(W)     addc (1|M0)              r6.0<1>:ud    r3.1<0;1,0>:ud    0x4:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d                   
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r8.1<2>:ud    r7.0<0;1,0>:ud    r3.2<0;1,0>:ud   {I@1}
// fetch step.tokens (step* + 4) into r9; groups with token >= tokens leave
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r3.0<0;1,0>:ud    r9.0<0;1,0>:ud   {$3.dst}
(~f0.0) goto (16|M0)                         L1928                  L1928                
// fetch step.epsilon (step* + 8) into r13; at = (token * heads + head) * 128 + local id
L456:
(W)     addc (1|M0)              r10.0<1>:ud   r3.1<0;1,0>:ud    0x8:ud              {AccWrEn}
        shl (16|M0)              r42.0<1>:d    r1.0<1;1,0>:uw    2:w              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r14.0<1>:d    r3.0<0;1,0>:d     r5.2<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@5}
(W)     add (1|M0)               r3.3<1>:d     r14.0<0;1,0>:d    r2.1<0;1,0>:d    {I@1}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r3.2<0;1,0>:ud  
(W)     shl (1|M0)               r3.4<1>:d     r3.3<0;1,0>:d     7:w               {I@2}
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        add (16|M0)              r15.0<1>:d    r3.4<0;1,0>:d     r1.0<1;1,0>:uw   {I@1}
        shl (16|M0)              r17.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r21.0<1>:ud   r17.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r19.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r22.0<1>:ud   r18.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r27.1<2>:ud   r26.0<1;0>:ud     r19.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r31.0<1>:ud   r17.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r27.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r32.0<1>:ud   r18.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r29.1<2>:ud   r23.0<1;0>:ud     r20.0<1;0>:ud     r4.1<0>:ud       {I@5}
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r44.0<1>:ud   r4.2<0;1,0>:ud    r42.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M8)               r29.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r33.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r45.0<1>:ud   r4.2<0;1,0>:ud    r43.0<1;1,0>:ud  {AccWrEn}
// send: load value = x[at] into r24 (address r27/r29 = x* + 4 at; r17/r19 hold 4 at low/high)
        send.ugm (16|M0)         r24      r27     null:0  0x0            0x08200580           {A@3,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r36.1<2>:ud   r34.0<1;0>:ud     r19.0<1;0>:ud     r4.5<0>:ud      
        add3 (8|M8)              r38.1<2>:ud   r35.0<1;0>:ud     r20.0<1;0>:ud     r4.5<0>:ud      
        add (8|M0)               r47.1<2>:ud   r33.0<1;1,0>:ud   r4.3<0;1,0>:ud   {I@5}
        mov (8|M0)               r36.0<2>:d    r31.0<1;1,0>:d                  
        add (8|M8)               r49.1<2>:ud   r46.0<1;1,0>:ud   r4.3<0;1,0>:ud   {I@5}
        mov (8|M8)               r38.0<2>:d    r32.0<1;1,0>:d                  
        mov (8|M0)               r47.0<2>:d    r44.0<1;1,0>:d                  
        mov (8|M8)               r49.0<2>:d    r45.0<1;1,0>:d                  
// send: load z[at] into r40 and w[local id] into r51, before the barrier: neither depends on the norm, so their
// latency overlaps the reduction.
        send.ugm (16|M0)         r40      r36     null:0  0x0            0x08200580           {A@3,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r51      r47     null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
// value * value into r53/r54, moved to scalar registers; lanes other than 0 skip to L1384, and lane 0 adds the
// 16 squares as scalars in sum16 order ((a0+a1)+(a2+a3))+((a4+a5)+(a6+a7)) + (((a8+a9)+(a10+a11))+((a12+a13)+(a14+a15)))
// into r56.
(W)     mov (8|M0)               r55.0<1>:w    0x76543210:v                              
(W)     add (8|M0)               r55.8<1>:w    r55.0<1;1,0>:w    8:w               {I@1}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r55.0<1;1,0>:w    0:w               {I@1}
        mul (16|M0)              r53.0<1>:f    r24.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$5.dst}
(W)     mov (4|M0)               r80.0<1>:f    r53.0<1;1,0>:f                   {F@1}
(W)     mov (4|M0)               r8.4<1>:f     r53.4<1;1,0>:f                  
(W)     mov (4|M0)               r81.0<1>:f    r54.0<1;1,0>:f                  
(W)     mov (4|M0)               r9.4<1>:f     r54.4<1;1,0>:f                  
(~f0.1) goto (16|M0)                         L1384                  L1384                
L1120:
(W)     add (1|M0)               r3.5<1>:f     r80.0<0;1,0>:f    r80.1<0;1,0>:f   {F@4}
(W)     add (1|M0)               r3.6<1>:f     r80.2<0;1,0>:f    r80.3<0;1,0>:f  
(W)     add (1|M0)               r5.3<1>:f     r8.4<0;1,0>:f     r8.5<0;1,0>:f    {F@5}
(W)     add (1|M0)               r5.4<1>:f     r8.6<0;1,0>:f     r8.7<0;1,0>:f   
(W)     add (1|M0)               r5.7<1>:f     r81.0<0;1,0>:f    r81.1<0;1,0>:f   {F@6}
(W)     add (1|M0)               r6.1<1>:f     r81.2<0;1,0>:f    r81.3<0;1,0>:f  
(W)     add (1|M0)               r6.3<1>:f     r9.4<0;1,0>:f     r9.5<0;1,0>:f    {F@7}
(W)     add (1|M0)               r6.4<1>:f     r9.6<0;1,0>:f     r9.7<0;1,0>:f   
(W)     add (1|M0)               r3.7<1>:f     r3.5<0;1,0>:f     r3.6<0;1,0>:f    {F@7}
(W)     add (1|M0)               r5.5<1>:f     r5.3<0;1,0>:f     r5.4<0;1,0>:f    {F@6}
(W)     add (1|M0)               r6.2<1>:f     r5.7<0;1,0>:f     r6.1<0;1,0>:f    {F@5}
(W)     add (1|M0)               r6.5<1>:f     r6.3<0;1,0>:f     r6.4<0;1,0>:f    {F@4}
(W)     add (1|M0)               r5.6<1>:f     r3.7<0;1,0>:f     r5.5<0;1,0>:f    {F@3}
(W)     add (1|M0)               r6.6<1>:f     r6.2<0;1,0>:f     r6.5<0;1,0>:f    {F@2}
(W)     shl (1|M0)               r57.0<1>:d    r2.8<0;1,0>:ub    2:w              
(W)     add (1|M0)               r56.0<1>:f    r5.6<0;1,0>:f     r6.6<0;1,0>:f    {Compacted,F@1}
// send: store partial[subgroup id] = r56 (SLM address r57 = subgroup id * 4)
(W)     send.slm (1|M0)          null     r57     r56:1   0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1384:
        join (16|M0)                         L1928                                
L1400:
// Workgroup barrier: SLM fence, signal, wait.
(W)     send.slm (1|M0)          r58      r2      null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r59.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r59.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r58.0<1;1,0>:ud                  {$9.dst}
(W)     send.gtwy (1|M0)         null     r59     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r61.0<1>:ud   0x0:uw                             
// SiLU(z): exp2(z * -log2 e), 1 + that, native reciprocal (r64), times z into acc2; interleaved with the total.
        mul (16|M0)              r62.0<1>:f    r40.0<1;1,0>:f    -1.442695e+00:f               {$6.dst}
        sync.nop                             null                             {Compacted,I@1}
// send: load partial[0..7] in one block into r60.0..7; total = 0 + partial[0] + ... + partial[7] in order (r8.2).
// y's address r76/r78 is formed in between.
(W)     send.slm (1|M0)          r60      r61     null:0  0x0            0x0210C500           {$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
        math.exp (16|M0)         r64.0<1>:f    r62.0<1;1,0>:f                   {@1,$12}
(W)     add (1|M0)               r6.7<1>:f     r60.0<0;1,0>:f    0.0:f               {Compacted,$11.dst}
(W)     mov (1|M0)               r10.1<1>:f    0.0078125:f                               {Compacted}
(W)     add (1|M0)               r7.1<1>:f     r6.7<0;1,0>:f     r60.1<0;1,0>:f   {F@2}
        add (16|M0)              r64.0<1>:f    r64.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
(W)     add (1|M0)               r7.2<1>:f     r7.1<0;1,0>:f     r60.2<0;1,0>:f   {F@2}
        math.inv (16|M0)         r64.0<1>:f    r64.0<1;1,0>:f                   {@2,$13}
(W)     add (1|M0)               r7.3<1>:f     r7.2<0;1,0>:f     r60.3<0;1,0>:f   {F@1}
        addc (8|M0)              r72.0<1>:ud   r17.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
(W)     add (1|M0)               r7.4<1>:f     r7.3<0;1,0>:f     r60.4<0;1,0>:f   {F@1}
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.5<1>:f     r7.4<0;1,0>:f     r60.5<0;1,0>:f   {F@1}
        addc (8|M8)              r73.0<1>:ud   r18.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r7.6<1>:f     r7.5<0;1,0>:f     r60.6<0;1,0>:f   {F@1}
        mul (16|M0)              acc2.0<1>:f   r40.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,$13.dst}
(W)     add (1|M0)               r8.2<1>:f     r7.6<0;1,0>:f     r60.7<0;1,0>:f   {F@2}
        mov (8|M8)               r75.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
// total * (1/128) + epsilon as one mad (r7.7), as Vulkan computes total/128 + epsilon; scale = its rsqrt (r8.3).
(W)     mad (1|M0)               r7.7<1>:f     r13.0<0;0>:f      r10.1<0;0>:f      r8.2<0>:f        {F@1}
        add3 (8|M0)              r76.1<2>:ud   r74.0<1;0>:ud     r19.0<1;0>:ud     r4.7<0>:ud       {I@3}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r8.3<1>:f     r7.7<0;1,0>:f                    {$14}
        sync.nop                             null                             {Compacted,$14.dst}
// y[at] = value * scale * w[local id] * SiLU(z[at]), multiplied in the source's order.
        mul (16|M0)              acc0.0<1>:f   r24.0<1;1,0>:f    r8.3<0;1,0>:f    {Compacted,A@2}
        mul (16|M0)              r68.0<1>:f    acc0.0<1;1,0>:f   r51.0<1;1,0>:f   {Compacted,$7.dst}
        add3 (8|M8)              r78.1<2>:ud   r75.0<1;0>:ud     r20.0<1;0>:ud     r4.7<0>:ud      
        mov (8|M0)               r76.0<2>:d    r72.0<1;1,0>:d                  
        mul (16|M0)              r70.0<1>:f    r68.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@1}
        mov (8|M8)               r78.0<2>:d    r73.0<1;1,0>:d                  
// send: store y[at]
        send.ugm (16|M0)         null     r76     r70:2   0x0            0x08000584           {A@1,$15} // wr:4+2, rd:0; store.ugm.d32.a64
L1928:
        join (16|M0)                         L1944                                
// Exit: lanes rejoin and the thread ends.
L1944:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L1968:
(W)     mov (16|M0)              null<1>:ud    0xBA9D7425:ud                             
(W)     mov (16|M0)              null<1>:ud    0xD24BBD10:ud                             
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
