// dense_pack: BF16 residual split of the activations, one 128-work-item group per token (port of shaders/dense_input_pack.comp; source shaders/ze/dense_pack.cl).
// Baseline from `ocloc compile -device arl-h` with `// ze-options:` (stateful 32-bit surface offsets); hand-kept from here on.
// Runs at logical SIMD16 (a (16|M0) instruction is two 8-wide halves), as the Vulkan shader's subgroup 16.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing integer/float/any-pipe instruction.
// Output words: m row flags, then three planes of m * k / 2 words (see the source header). r2.1 = group id (token), r4.6 = m, r4.7 = k, r5.0 / r5.2 = surfaces of
// x and step, r1.0 = local id (lane), r3.1 = k / 2.
// Prologue (compiler boilerplate): read the per-thread header and the cross-thread payload (arguments x, words, step, m, k and their surfaces) with block reads;
// leave when token (group id) >= m, uniform per group.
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
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r2.1<0;1,0>:ud    r4.6<0;1,0>:ud   {A@1}
(~f1.0) goto (16|M0)                         L1768                  L1768                
// Lane 0 of the group clears the SLM flag word (partial result of 'any pair loses precision').
L320:
        cmp (16|M0)   (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.0) goto (16|M0)                         L392                  L392                
L352:
(W)     mov (1|M0)               r3.0<1>:f     2.524355e-29:f                               {Compacted,$1.dst}
(W)     mov (1|M0)               r4.0<1>:d     0:w                              
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L392:
        join (16|M0)                         L1768                                
// Workgroup barrier (SLM fence, signal, wait) so the cleared flag is visible; c = lane id, loop bound k / 2 (r3.1), plane = m * (k / 2), base = m + token * (k / 2).
L408:
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r7.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r7.10<1>:ub   r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$4.dst}
(W)     send.gtwy (1|M0)         null     r7      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        sync.nop                             null                             {Compacted,$3.src}
(W)     shr (1|M0)               r3.1<1>:ud    r4.7<0;1,0>:ud    1:w               {$1.dst}
        mov (16|M0)              r8.0<1>:d     r1.0<1;1,0>:uw                  
        cmp (16|M0)   (gt)f0.1   null<1>:d     r3.1<0;1,0>:ud    r8.0<1;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L1560                  L1560                
L568:
(W)     mul (1|M0)               acc0.0<1>:d   r4.6<0;1,0>:d     r3.2<0;1,0>:uw  
(W)     mach (1|M0)              r10.0<1>:d    r4.6<0;1,0>:d     r3.1<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r3.2<0;1,0>:uw  
(W)     mach (1|M0)              r11.0<1>:d    r2.1<0;1,0>:d     r3.1<0;1,0>:d   
        mov (16|M0)              r12.0<1>:d    0:w                              
(W)     mov (1|M0)               r3.4<1>:f     -qnan(0x3F0000):f                              
(W)     shl (1|M0)               r3.3<1>:d     r10.0<0;1,0>:d    1:w               {Compacted,I@4}
(W)     add (1|M0)               r3.2<1>:d     r4.6<0;1,0>:d     r11.0<0;1,0>:d   {I@3}
// Loop over c = lane id, +128 ... < k / 2: load step[1] (live tokens), then the float pair x[token * (k / 2) + c] (8 bytes per lane) unless the row is past the live count (zeros).
L688:
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r14.0<1>:ud   4:w                              
(W)     send.ugm (1|M0)          r15      r14     null:0  a0.0        0x22108500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     sel (1|M0)    (lt)f0.0   r3.5<1>:ud    r4.6<0;1,0>:ud    r15.0<0;1,0>:ud  {$9.dst}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r2.1<0;1,0>:ud    r3.5<0;1,0>:ud   {I@1}
(f1.1)  goto (16|M0)                         L832                  L832                
L792:
        mov (16|M0)              r16.0<1>:ud   0x0:ud                             
        mov (16|M0)              r18.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L832                  L896                
L832:
        join (16|M0)                         L896                                
L848:
        add (16|M0)              r20.0<1>:d    r11.0<0;1,0>:d    r8.0<1;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.0<0;1,0>:d                    {A@1}
        shl (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    3:w               {Compacted,I@2}
        send.ugm (16|M0)         r16      r20     null:0  a0.0        0x24401500           {ExBSO,A@1,$10} // wr:2+0, rd:4; load.ugm.d32x2.a32.bss[a0.0]
// split() of both floats: high = bits >> 16, remainder = value - high, middle = remainder bits >> 16, tail = remainder - middle, low = tail bits >> 16;
// restored = high + (middle + low) must equal the input bits, else the pair is written as zeros and sets this lane's bad bit. Then three stores:
// plane 0 words[base + c] (high pair), plane 1 words[base + plane + c] (middle), plane 2 words[base + 2 * plane + c] (low), two bf16 per word.
L896:
        join (16|M0)                         L1464                                
L912:
        and (16|M0)              r38.0<1>:d    r18.0<1;1,0>:d    -65536:d               {$10.dst}
        add (16|M0)              r40.0<1>:f    r18.0<1;1,0>:f    -r38.0<1;1,0>:f  {Compacted,I@1}
        and (16|M0)              r22.0<1>:d    r16.0<1;1,0>:d    -65536:d              
        and (16|M0)              r42.0<1>:d    r40.0<1;1,0>:d    -65536:d               {F@1}
        add (16|M0)              r26.0<1>:f    r16.0<1;1,0>:f    -r22.0<1;1,0>:f  {Compacted,I@2}
        add (16|M0)              r44.0<1>:f    r40.0<1;1,0>:f    -r42.0<1;1,0>:f  {Compacted,I@1}
        and (16|M0)              r28.0<1>:d    r26.0<1;1,0>:d    -65536:d               {F@2}
        and (16|M0)              r46.0<1>:d    r44.0<1;1,0>:d    -65536:d               {F@1}
        shr (16|M0)              r30.0<1>:ud   r26.0<1;1,0>:ud   16:w              
        add (16|M0)              acc0.0<1>:f   r42.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,I@2}
        add (16|M0)              r26.0<1>:f    r26.0<1;1,0>:f    -r28.0<1;1,0>:f  {Compacted,I@1}
        add (16|M0)              r48.0<1>:f    acc0.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        and (16|M0)              r32.0<1>:d    r26.0<1;1,0>:d    -65536:d               {F@2}
        cmp (16|M0)   (ne)f1.1   null<1>:d     r18.0<1;1,0>:d    r48.0<1;1,0>:d   {F@1}
        add (16|M0)              acc0.0<1>:f   r28.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,I@2}
        add (16|M0)              r36.0<1>:f    acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add3 (16|M0)             r54.0<1>:d    r4.6<0;0>:d       r11.0<0;0>:d      r8.0<1>:d        {$6.src}
        add3 (16|M0)             r58.0<1>:d    r3.2<0;0>:d       r10.0<0;0>:d      r8.0<1>:d        {$7.src}
        add3 (16|M0)             r62.0<1>:d    r3.2<0;0>:d       r3.3<0;0>:d       r8.0<1>:d        {$8.src}
(~f1.1) cmp (16|M0)   (ne)f1.1   null<1>:d     r16.0<1;1,0>:d    r36.0<1;1,0>:d   {F@1}
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     128:w               {Compacted}
        shr (16|M0)              r24.0<1>:ud   r16.0<1;1,0>:ud   16:w              
(W)     mov (1|M0)               r3.12<1>:hf   0x1:hf                             
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shr (16|M0)              r34.0<1>:ud   r26.0<1;1,0>:ud   16:w              
        cmp (16|M0)   (lt)f1.0   null<1>:d     r8.0<1;1,0>:ud    r3.1<0;1,0>:ud   {I@4}
        bfn.0xEA (16|M0)         r56.0<1>:ud   r30.0<1;0>:ud     r40.0<1;0>:ud     r3.4<0>:ud       // s0|s1&s2
        shl (16|M0)              r54.0<1>:d    r54.0<1;1,0>:d    2:w               {Compacted}
        shl (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    2:w               {Compacted}
        shl (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    2:w               {Compacted}
        bfn.0xEA (16|M0)         r52.0<1>:ud   r24.0<1;0>:ud     r18.0<1;0>:ud     r3.4<0>:ud       {I@7} // s0|s1&s2
(f1.1)  sel (16|M0)              r50.0<1>:d    r3.12<0;1,0>:w    0:w               {F@1}
        bfn.0xEA (16|M0)         r60.0<1>:ud   r34.0<1;0>:ud     r44.0<1;0>:ud     r3.4<0>:ud       {I@7} // s0|s1&s2
(f1.1)  mov (16|M0)              r56.0<1>:d    0:w                              
(f1.1)  mov (16|M0)              r52.0<1>:d    0:w                              
(f1.1)  mov (16|M0)              r60.0<1>:d    0:w                              
        send.ugm (16|M0)         null     r54     r52:2   a0.0        0x24000504           {ExBSO,A@2,$6} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (16|M0)         null     r58     r56:2   a0.0        0x24000504           {ExBSO,$7} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (16|M0)         null     r62     r60:2   a0.0        0x24000504           {ExBSO,A@1,$8} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
        or (16|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r50.0<1;1,0>:d   {Compacted}
(f1.0)  goto.b (16|M0)                       L1464                  L688                
// After the loop: lanes whose bad bit is set OR 1 into the SLM flag (atomic_or).
L1464:
        join (16|M0)                         L1560                                
L1480:
        cmp (16|M0)   (eq)f0.1   null<1>:d     r12.0<1;1,0>:d    0:w               {I@3}
(f0.1)  goto (16|M0)                         L1560                  L1560                
L1512:
(W)     mov (1|M0)               r65.0<1>:f    2.524355e-29:f                               {Compacted}
(W)     mov (1|M0)               r66.0<1>:d    1:w                              
(W)     mov (1|M0)               r64.0<1>:f    2.524355e-29:f                               {Compacted}
(W)     send.slm (1|M0)          null     r65     r66:1   0x0            0x02000519           {A@1,$11} // wr:1+1, rd:0; atomic_or.slm.d32.a32
// Workgroup barrier again; lane 0 then stores the flag word to words[token] (the row flag dense_xmx and dense_fallback read).
L1560:
        join (16|M0)                         L1768                                
L1576:
(W)     send.slm (1|M0)          r67      r2      null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r68.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r68.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r67.0<1;1,0>:ud                  {$12.dst}
(W)     send.gtwy (1|M0)         null     r68     null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (16|M0)                         L1768                  L1768                
L1680:
(W)     mov (1|M0)               r69.0<1>:f    2.524355e-29:f                               {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.slm (1|M0)          r70      r69     null:0  0x0            0x02108500           {$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r71.0<1>:ud   r2.1<0;1,0>:d     2:w              
(W)     send.ugm (1|M0)          null     r71     r70:1   a0.0        0x22008504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
// Exit: lanes rejoin and the thread ends.
L1768:
        join (16|M0)                         L1784                                
L1784:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted,$2.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1808:
(W)     mov (16|M0)              null<1>:ud    0x2C826B7B:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6E3EFE00:ud                             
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
