// dense_fallback: FP32 projection of the tokens the BF16 split could not represent (port of shaders/dense_prefill.comp, INKLING_DENSE_FP32_FALLBACK;
// source shaders/ze/dense_fallback.cl). The arithmetic is dense_exact's, restricted to tokens whose flag word is set, and only those are written.
// Baseline from `ocloc compile -device arl-h` with `// ze-options:` (stateful 32-bit surface offsets); hand-kept from here on.
// Runs at logical SIMD16 (a (16|M0) instruction is two 8-wide halves) so the lane layout equals Vulkan's subgroup-16 shader.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing integer/float/any-pipe instruction.
// Registers (meanings inferred from use): r69.0..r69.7 arguments and loop state (r69.4 token, r69.1 tokens), r71 / r90 / r91 row offsets, r94 lane id,
// r72 / r76 running sums of the four tokens, r104 panel index scaled.
// Prologue (compiler boilerplate): per-thread header and cross-thread payload (arguments x4, q8_words, q8_scales, y, step, flags, k, n and their surfaces); row = group id * 8 + subgroup id; leave when row >= n.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r68.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r68.1<0;1,0>:d    3:w               {Compacted,A@1}
(W)     add (1|M0)               r69.0<1>:d    r68.8<0;1,0>:ub   r2.0<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r69.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L7760                  L7760                
// tokens = step[1] (one dword). Flag scan: each of the 16 lanes ORs flags[t] for t = lane, lane + 16 ... < tokens (the dword gathers of the loop below);
// the subgroup then leaves when no token is flagged (sub_group_any).
L168:
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w                              
(W)     mov (8|M0)               r70.0<1>:w    0x76543210:v                              
// One-dword load: step[1] (live tokens) or a flag word flags[token + t].
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (8|M0)               r70.8<1>:w    r70.0<1;1,0>:w    8:w               {I@1}
        mov (16|M0)              r72.0<1>:d    r70.0<1;1,0>:uw                  {I@1}
(W)     mov (1|M0)               r69.1<1>:d    r4.0<0;1,0>:d                    {$1.dst}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r69.1<0;1,0>:ud   r72.0<1;1,0>:ud  {I@1}
(f0.0)  goto (16|M0)                         L344                  L344                
L312:
        mov (16|M0)              r74.0<1>:d    0:w                              
        goto (16|M0)                         L344                  L536                
L344:
        join (16|M0)                         L536                                
L360:
        mov (16|M0)              r76.0<1>:f    r72.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r78.0<1>:d    0:w                              
L384:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        shl (16|M0)              r4.0<1>:d     r76.0<1;1,0>:d    2:w               {Compacted,F@1}
        add (16|M0)              r80.0<1>:d    r76.0<1;1,0>:d    16:w               {Compacted}
// Per-lane dword gather: a flag word flags[t] of the scan, or the half pair holding this panel's block scale.
        send.ugm (16|M0)         r6       r4      null:0  a0.0        0x24200500           {ExBSO,A@2,$2} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        cmp (16|M0)   (lt)f1.1   null<1>:d     r80.0<1;1,0>:ud   r69.1<0;1,0>:ud  {I@1}
        or (16|M0)               r78.0<1>:d    r78.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,$2.dst}
(~f1.1) goto (16|M0)                         L496                  L496                
L472:
        mov (16|M0)              r76.0<1>:f    r80.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L384                                
L496:
        join (16|M0)                         L536                                
L512:
        cmp (16|M0)   (ne)f0.0   r4.0<1>:d     r78.0<1;1,0>:d    0:w               {Compacted,I@4}
        mov (16|M0)              r74.0<1>:d    -r4.0<1;1,0>:d                   {I@1}
L536:
        join (16|M0)                         L7760                                
L552:
(W)     mov (16|M0)              r4.0<1>:ud    0x0:uw                             
        mov (16|M0)              r4.0<1>:f     r74.0<1;1,0>:f                   {Compacted,A@1}
(W)     sel (8|M0)    (ge)f0.0   r6.0<1>:ud    r4.0<1;1,0>:ud    r5.0<1;1,0>:ud   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r2.0<1>:ud    r6.0<1;1,0>:ud    r6.4<1;1,0>:ud   {I@1}
(W)     sel (2|M0)    (ge)f0.0   r3.4<1>:ud    r2.0<1;1,0>:ud    r2.2<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r7.0<1>:d     r3.4<0;1,0>:ud    r3.5<0;1,0>:ud   {I@1}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r7.0<0;1,0>:d     0:w               {I@1}
(f1.0)  goto (16|M0)                         L7760                  L7760                
L672:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r69.1<0;1,0>:d    0:w              
(f0.1)  goto (16|M0)                         L7760                  L7760                
L704:
(W)     shr (1|M0)               r69.2<1>:ud   r2.4<0;1,0>:ud    4:w              
(W)     shr (1|M0)               r69.3<1>:ud   r2.4<0;1,0>:ud    2:w              
        cmp (16|M0)   (gt)f0.1   null<1>:d     r69.2<0;1,0>:ud   r72.0<1;1,0>:ud  {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r69.0<0;1,0>:d    r69.4<0;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r69.4<1>:d    0:w                              
(W)     mach (1|M0)              r71.0<1>:d    r69.0<0;1,0>:d    r69.2<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               r91.3<1>:uw   f0.1<0;1,0>:uw                  
// Outer loop over token tiles of four (token += 4): count = min(4, tokens - token); the tile is skipped unless one of its flags is set (one-dword loads of flags[token + t]).
L800:
(W)     shl (1|M0)               r69.6<1>:d    r69.4<0;1,0>:d    2:w               {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        sync.allrd                           ($3,$4,$5,$7)                
(W)     mov (1|M0)               r2.0<1>:ud    r69.6<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r69.5<1>:d    r69.1<0;1,0>:d    -r69.4<0;1,0>:d 
// One-dword load: step[1] (live tokens) or a flag word flags[token + t].
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r69.5<0;1,0>:ud   0x1:uw              {I@1}
(W)     mov (1|M0)               r91.2<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r69.5<0;1,0>:ud   0x1:uw             
(W)     mov (1|M0)               r69.7<1>:d    r4.0<0;1,0>:d                    {$8.dst}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r69.7<0;1,0>:d    0:w               {I@1}
(~f0.0) goto (16|M0)                         L1576                  L1576                
L984:
(f1.0)  goto (16|M0)                         L1032                  L1032                
L1000:
(W)     mov (1|M0)               r71.1<1>:d    0:w                              
        goto (16|M0)                         L1032                  L1112                
L1032:
        join (16|M0)                         L1112                                
L1048:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r2.0<1>:ud    r69.6<0;1,0>:d    4:w              
// One-dword load: step[1] (live tokens) or a flag word flags[token + t].
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (1|M0)    (eq)f1.1   r71.1<1>:d    r4.0<0;1,0>:d     0:w               {$9.dst}
L1112:
        join (16|M0)                         L1576                                
L1128:
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r69.5<0;1,0>:d    2:w              
(W)     cmp (16|M0)   (ne)f0.1   null<1>:d     r71.1<0;1,0>:d    0:w               {I@3}
(f1.1)  goto (16|M0)                         L1528                  L1528                
L1176:
(f0.1)  goto (16|M0)                         L1224                  L1224                
L1192:
(W)     mov (1|M0)               r71.2<1>:d    0:w                              
        goto (16|M0)                         L1224                  L1304                
L1224:
        join (16|M0)                         L1304                                
L1240:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r2.0<1>:ud    r69.6<0;1,0>:d    8:w              
// One-dword load: step[1] (live tokens) or a flag word flags[token + t].
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (1|M0)    (eq)f1.0   r71.2<1>:d    r4.0<0;1,0>:d     0:w               {$10.dst}
L1304:
        join (16|M0)                         L1528                                
L1320:
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r69.5<0;1,0>:ud   0x3:uw             
(W)     cmp (16|M0)   (ne)f0.0   null<1>:d     r71.2<0;1,0>:d    0:w               {I@3}
(~f1.0) goto (16|M0)                         L1480                  L1480                
L1368:
(~f0.0) goto (16|M0)                         L1480                  L1656                
L1384:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r2.0<1>:ud    r69.6<0;1,0>:d    12:w              
// One-dword load: step[1] (live tokens) or a flag word flags[token + t].
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$11.dst}
(f0.1)  goto (16|M0)                         L1480                  L7696                
L1464:
        goto (16|M0)                         L1480                  L1656                
L1480:
        join (16|M0)                         L1528                                
L1496:
(W)     cmp (1|M0)    (ne)f0.1   r71.3<1>:d    r71.2<0;1,0>:d    0:w              
        goto (16|M0)                         L1528                  L1608                
L1528:
        join (16|M0)                         L1576                                
L1544:
(W)     cmp (1|M0)    (ne)f0.0   r71.3<1>:d    r71.1<0;1,0>:d    0:w              
        goto (16|M0)                         L1576                  L1608                
L1576:
        join (16|M0)                         L1608                                
L1592:
(W)     cmp (1|M0)    (eq)f1.1   r71.3<1>:d    r69.7<0;1,0>:d    0:w              
L1608:
        join (16|M0)                         L1656                                
L1624:
(W)     cmp (16|M0)   (ne)f0.0   null<1>:d     r71.3<0;1,0>:d    0:w               {I@2}
(f0.0)  goto (16|M0)                         L1656                  L7696                
L1656:
        join (16|M0)                         L7696                                
L1672:
(W)     mov (1|M0)               f1.1<1>:uw    r91.3<0;1,0>:uw                 
(f1.1)  goto (16|M0)                         L1768                  L1768                
L1704:
        mov (16|M0)              r82.0<1>:ud   0x0:ud                             
        mov (16|M0)              r84.0<1>:ud   0x0:ud                             
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r88.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L1768                  L5616                
L1768:
        join (16|M0)                         L5616                                
L1784:
(W)     or (1|M0)                r2.0<1>:d     r69.4<0;1,0>:d    1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r69.4<0;1,0>:d    r69.6<0;1,0>:uw 
(W)     or (1|M0)                r3.4<1>:d     r69.4<0;1,0>:d    2:w              
(W)     or (1|M0)                r4.0<1>:d     r69.4<0;1,0>:d    3:w               {Compacted}
(W)     mach (1|M0)              r90.0<1>:d    r69.4<0;1,0>:d    r69.3<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r69.6<0;1,0>:uw  {Compacted,I@5}
(W)     mach (1|M0)              r91.0<1>:d    r2.0<0;1,0>:d     r69.3<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.4<0;1,0>:d     r69.6<0;1,0>:uw  {I@5}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r69.5<0;1,0>:ud   0x2:uw             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r69.5<0;1,0>:ud   0x3:uw             
        mov (16|M0)              r88.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r94.0<1>:f    r72.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r92.0<1>:d    r3.4<0;1,0>:d     r69.3<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r69.6<0;1,0>:uw  {Compacted,I@7}
(W)     mov (1|M0)               r71.7<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r71.4<1>:d    r2.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r71.5<1>:d    r3.4<0;1,0>:d     2:w              
(W)     shl (1|M0)               r71.6<1>:d    r4.0<0;1,0>:d     2:w               {Compacted}
(W)     mach (1|M0)              r93.0<1>:d    r4.0<0;1,0>:d     r69.3<0;1,0>:d   {Compacted}
// Panel loop (panel = lane, lane + 16 ... < k / 16), unrolled over the four tokens of the tile; a token whose flag is clear (or t >= count) is skipped. Per panel: the block scale (dword + half select) and the 16-byte weight panel,
// then for each flagged token its four float4 activations x4[(token + t) * (k / 4) + panel * 4 + w], w = 0..3, and the fma chain of dense_exact per word (bytes 3, 2, 1, 0), dot added across words in order, sum = fma(dot, scale, sum).
L2024:
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw                             
(f1.1)  goto (16|M0)                         L5536                  L5536                
L2056:
        add (16|M0)              r4.0<1>:d     r71.0<0;1,0>:d    r94.0<1;1,0>:d   {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        and (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     -4:w               {Compacted,I@2}
        shl (16|M0)              r12.0<1>:d    r4.0<1;1,0>:d     4:w               {Compacted,$6.src}
// Per-lane dword gather: a flag word flags[t] of the scan, or the half pair holding this panel's block scale.
        send.ugm (16|M0)         r8       r6      null:0  a0.0        0x24200500           {ExBSO,A@2,$12} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        and (16|M0)   (eq)f1.1   null<1>:d     r4.0<1;1,0>:d     2:w              
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r69.7<0;1,0>:d    0:w              
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r96      r12     null:0  a0.0        0x24803500           {ExBSO,A@4,$6} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        shl (16|M0)              r104.0<1>:d   r94.0<1;1,0>:d    2:w               {Compacted}
        mov (16|M0)              r10.0<1>:uw   r8.0<2;1,0>:uw                   {$12.dst}
        mov (16|M0)              r11.0<1>:uw   r8.1<2;1,0>:uw                  
(f1.1)  sel (16|M0)              r14.0<1>:hf   r10.0<1;1,0>:hf   r11.0<1;1,0>:hf  {A@1}
        mov (8|M0)               r106.0<1>:f   r14.0<1;1,0>:hf                  {F@1}
        mov (8|M8)               r107.0<1>:f   r14.8<1;1,0>:hf                 
(f1.0)  goto (16|M0)                         L3000                  L3000                
L2280:
        add (16|M0)              r4.0<1>:d     r90.0<0;1,0>:d    r104.0<1;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@2}
        or (16|M0)               r16.0<1>:d    r6.0<1;1,0>:d     16:w               {Compacted,I@1}
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r8       r6      null:0  a0.0        0x24803500           {ExBSO,A@1,$13} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r18      r16     null:0  a0.0        0x24803500           {ExBSO,A@1,$14} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        or (16|M0)               r26.0<1>:d    r6.0<1;1,0>:d     32:w               {Compacted}
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r28      r26     null:0  a0.0        0x24803500           {ExBSO,A@1,$15} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        or (16|M0)               r36.0<1>:d    r6.0<1;1,0>:d     48:w               {Compacted}
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r38      r36     null:0  a0.0        0x24803500           {ExBSO,A@1,$0} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        shl (16|M0)              r46.0<1>:d    r96.0<1;1,0>:d    8:w               {Compacted,$6.dst}
        asr (16|M0)              r48.0<1>:d    r96.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r50.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r46.0<1>:d    r46.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r4.0<1>:f     r48.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r54.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r56.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@1}
        mov (16|M0)              r58.0<1>:f    r96.0<4;1,0>:b                  
        asr (16|M0)              r26.0<1>:d    r98.0<1;1,0>:d    24:w               {Compacted,$15.src}
        shl (16|M0)              r6.0<1>:d     r98.0<1;1,0>:d    8:w               {Compacted,$13.src}
        shl (16|M0)              r60.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r62.0<1>:f    r26.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r64.0<1>:f    r98.0<4;1,0>:b                  
        shl (16|M0)              r50.0<1>:d    r100.0<1;1,0>:d   8:w               {Compacted,F@4}
        shl (16|M0)              r66.0<1>:d    r100.0<1;1,0>:d   16:w               {Compacted}
        asr (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    24:w               {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   r71.7<0;0>:f      r14.0<1;0>:f      r4.0<1>:f        {Compacted,$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r58.0<1>:f       {F@6}
        mov (16|M0)              r52.0<1>:f    r6.0<1;1,0>:d                    {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r62.0<1>:f       {F@7}
        mov (16|M0)              r54.0<1>:f    r60.0<1;1,0>:d                   {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r52.0<1>:f       {F@3}
        asr (16|M0)              r16.0<1>:d    r100.0<1;1,0>:d   24:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r54.0<1>:f       {F@2}
        mov (16|M0)              r10.0<1>:f    r16.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r64.0<1>:f      
        asr (16|M0)              r66.0<1>:d    r66.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r4.0<1>:f     r50.0<1;1,0>:d                   {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r10.0<1>:f       {F@3}
        mov (16|M0)              r14.0<1>:f    r66.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r4.0<1>:f        {F@3}
        shl (16|M0)              r26.0<1>:d    r102.0<1;1,0>:d   8:w               {Compacted}
        asr (16|M0)              r36.0<1>:d    r102.0<1;1,0>:d   24:w               {Compacted,$0.src}
        mov (16|M0)              r48.0<1>:f    r100.0<4;1,0>:b                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r14.0<1>:f       {F@3}
        shl (16|M0)              r52.0<1>:d    r102.0<1;1,0>:d   16:w               {Compacted}
        asr (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r18.0<1>:f    r36.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r48.0<1>:f       {F@3}
        asr (16|M0)              r52.0<1>:d    r52.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r4.0<1>:f     r26.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$0.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r18.0<1>:f       {F@3}
        mov (16|M0)              r20.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r4.0<1>:f        {F@3}
        mov (16|M0)              r12.0<1>:f    r102.0<4;1,0>:b                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r20.0<1>:f       {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r12.0<1>:f       {F@2}
        mad (16|M0)              r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r106.0<1>:f      {Compacted}
L3000:
        join (16|M0)                         L5536                                
L3016:
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r69.5<0;1,0>:ud   0x1:uw             
(~f1.0) goto (16|M0)                         L5536                  L5536                
L3048:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    r71.4<0;1,0>:d                  
// One-dword load: step[1] (live tokens) or a flag word flags[token + t].
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$1.dst}
(f1.1)  goto (16|M0)                         L3856                  L3856                
L3128:
        add (16|M0)              r4.0<1>:d     r91.0<0;1,0>:d    r104.0<1;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@2}
        add (16|M0)              r16.0<1>:d    r6.0<1;1,0>:d     16:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@2}
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r8       r6      null:0  a0.0        0x24803500           {ExBSO,$2} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r18      r16     null:0  a0.0        0x24803500           {ExBSO,A@1,$8} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r26.0<1>:d    r6.0<1;1,0>:d     32:w               {Compacted}
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r28      r26     null:0  a0.0        0x24803500           {ExBSO,A@1,$9} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r36.0<1>:d    r6.0<1;1,0>:d     48:w               {Compacted}
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r38      r36     null:0  a0.0        0x24803500           {ExBSO,A@1,$10} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        shl (16|M0)              r46.0<1>:d    r96.0<1;1,0>:d    8:w               {Compacted,$6.dst}
        asr (16|M0)              r48.0<1>:d    r96.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r50.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r46.0<1>:d    r46.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r4.0<1>:f     r48.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r54.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r56.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@1}
        mov (16|M0)              r58.0<1>:f    r96.0<4;1,0>:b                  
        asr (16|M0)              r26.0<1>:d    r98.0<1;1,0>:d    24:w               {Compacted,$9.src}
        shl (16|M0)              r6.0<1>:d     r98.0<1;1,0>:d    8:w               {Compacted,$2.src}
        shl (16|M0)              r60.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r62.0<1>:f    r26.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r64.0<1>:f    r98.0<4;1,0>:b                  
        shl (16|M0)              r50.0<1>:d    r100.0<1;1,0>:d   8:w               {Compacted,F@4}
        shl (16|M0)              r66.0<1>:d    r100.0<1;1,0>:d   16:w               {Compacted}
        asr (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    24:w               {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   r71.7<0;0>:f      r14.0<1;0>:f      r4.0<1>:f        {Compacted,$2.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r58.0<1>:f       {F@6}
        mov (16|M0)              r52.0<1>:f    r6.0<1;1,0>:d                    {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r62.0<1>:f       {F@7}
        mov (16|M0)              r54.0<1>:f    r60.0<1;1,0>:d                   {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r52.0<1>:f       {F@3}
        asr (16|M0)              r16.0<1>:d    r100.0<1;1,0>:d   24:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r54.0<1>:f       {F@2}
        mov (16|M0)              r10.0<1>:f    r16.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r64.0<1>:f      
        asr (16|M0)              r66.0<1>:d    r66.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r4.0<1>:f     r50.0<1;1,0>:d                   {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r10.0<1>:f       {F@3}
        mov (16|M0)              r14.0<1>:f    r66.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r4.0<1>:f        {F@3}
        shl (16|M0)              r26.0<1>:d    r102.0<1;1,0>:d   8:w               {Compacted}
        asr (16|M0)              r36.0<1>:d    r102.0<1;1,0>:d   24:w               {Compacted,$10.src}
        mov (16|M0)              r48.0<1>:f    r100.0<4;1,0>:b                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r14.0<1>:f       {F@3}
        shl (16|M0)              r52.0<1>:d    r102.0<1;1,0>:d   16:w               {Compacted}
        asr (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r18.0<1>:f    r36.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r48.0<1>:f       {F@3}
        asr (16|M0)              r52.0<1>:d    r52.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r4.0<1>:f     r26.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r18.0<1>:f       {F@3}
        mov (16|M0)              r20.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r4.0<1>:f        {F@3}
        mov (16|M0)              r12.0<1>:f    r102.0<4;1,0>:b                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r20.0<1>:f       {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r12.0<1>:f       {F@2}
        mad (16|M0)              r84.0<1>:f    r84.0<1;0>:f      acc0.0<1;0>:f     r106.0<1>:f      {Compacted}
L3856:
        join (16|M0)                         L5536                                
L3872:
(~f0.1) goto (16|M0)                         L5536                  L5536                
L3888:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    r71.5<0;1,0>:d                  
// One-dword load: step[1] (live tokens) or a flag word flags[token + t].
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$11.dst}
(f1.0)  goto (16|M0)                         L4696                  L4696                
L3968:
        add (16|M0)              r4.0<1>:d     r92.0<0;1,0>:d    r104.0<1;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@2}
        or (16|M0)               r16.0<1>:d    r6.0<1;1,0>:d     16:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@2}
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r8       r6      null:0  a0.0        0x24803500           {ExBSO,$12} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r18      r16     null:0  a0.0        0x24803500           {ExBSO,A@1,$13} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r26.0<1>:d    r6.0<1;1,0>:d     32:w               {Compacted}
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r28      r26     null:0  a0.0        0x24803500           {ExBSO,A@1,$14} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r36.0<1>:d    r6.0<1;1,0>:d     48:w               {Compacted}
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r38      r36     null:0  a0.0        0x24803500           {ExBSO,A@1,$15} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        shl (16|M0)              r46.0<1>:d    r96.0<1;1,0>:d    8:w               {Compacted,$6.dst}
        asr (16|M0)              r48.0<1>:d    r96.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r50.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r46.0<1>:d    r46.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r4.0<1>:f     r48.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r54.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r56.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@1}
        mov (16|M0)              r58.0<1>:f    r96.0<4;1,0>:b                  
        asr (16|M0)              r26.0<1>:d    r98.0<1;1,0>:d    24:w               {Compacted,$14.src}
        shl (16|M0)              r6.0<1>:d     r98.0<1;1,0>:d    8:w               {Compacted,$12.src}
        shl (16|M0)              r60.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r62.0<1>:f    r26.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r64.0<1>:f    r98.0<4;1,0>:b                  
        shl (16|M0)              r50.0<1>:d    r100.0<1;1,0>:d   8:w               {Compacted,F@4}
        shl (16|M0)              r66.0<1>:d    r100.0<1;1,0>:d   16:w               {Compacted}
        asr (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    24:w               {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   r71.7<0;0>:f      r14.0<1;0>:f      r4.0<1>:f        {Compacted,$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r58.0<1>:f       {F@6}
        mov (16|M0)              r52.0<1>:f    r6.0<1;1,0>:d                    {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r62.0<1>:f       {F@7}
        mov (16|M0)              r54.0<1>:f    r60.0<1;1,0>:d                   {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r52.0<1>:f       {F@3}
        asr (16|M0)              r16.0<1>:d    r100.0<1;1,0>:d   24:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r54.0<1>:f       {F@2}
        mov (16|M0)              r10.0<1>:f    r16.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r64.0<1>:f      
        asr (16|M0)              r66.0<1>:d    r66.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r4.0<1>:f     r50.0<1;1,0>:d                   {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r10.0<1>:f       {F@3}
        mov (16|M0)              r14.0<1>:f    r66.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r4.0<1>:f        {F@3}
        shl (16|M0)              r26.0<1>:d    r102.0<1;1,0>:d   8:w               {Compacted}
        asr (16|M0)              r36.0<1>:d    r102.0<1;1,0>:d   24:w               {Compacted,$15.src}
        mov (16|M0)              r48.0<1>:f    r100.0<4;1,0>:b                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r14.0<1>:f       {F@3}
        shl (16|M0)              r52.0<1>:d    r102.0<1;1,0>:d   16:w               {Compacted}
        asr (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r18.0<1>:f    r36.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r48.0<1>:f       {F@3}
        asr (16|M0)              r52.0<1>:d    r52.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r4.0<1>:f     r26.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r18.0<1>:f       {F@3}
        mov (16|M0)              r20.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r4.0<1>:f        {F@3}
        mov (16|M0)              r12.0<1>:f    r102.0<4;1,0>:b                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r20.0<1>:f       {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r12.0<1>:f       {F@2}
        mad (16|M0)              r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r106.0<1>:f      {Compacted}
L4696:
        join (16|M0)                         L5536                                
L4712:
(~f0.0) goto (16|M0)                         L5536                  L5536                
L4728:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    r71.6<0;1,0>:d                  
// One-dword load: step[1] (live tokens) or a flag word flags[token + t].
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$0.dst}
(f1.1)  goto (16|M0)                         L5536                  L5536                
L4808:
        add (16|M0)              r4.0<1>:d     r93.0<0;1,0>:d    r104.0<1;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@2}
        add (16|M0)              r16.0<1>:d    r6.0<1;1,0>:d     16:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@2}
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r8       r6      null:0  a0.0        0x24803500           {ExBSO,$1} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r18      r16     null:0  a0.0        0x24803500           {ExBSO,A@1,$2} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r26.0<1>:d    r6.0<1;1,0>:d     32:w               {Compacted}
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r28      r26     null:0  a0.0        0x24803500           {ExBSO,A@1,$8} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r36.0<1>:d    r6.0<1;1,0>:d     48:w               {Compacted}
// Per-lane 16-byte load (uint4 / float4): this lane's Q8 weight panel, or four consecutive floats of the token's activation row.
        send.ugm (16|M0)         r38      r36     null:0  a0.0        0x24803500           {ExBSO,A@1,$9} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        shl (16|M0)              r46.0<1>:d    r96.0<1;1,0>:d    8:w               {Compacted,$6.dst}
        asr (16|M0)              r48.0<1>:d    r96.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r50.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r46.0<1>:d    r46.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r4.0<1>:f     r48.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r54.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r56.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@1}
        mov (16|M0)              r58.0<1>:f    r96.0<4;1,0>:b                  
        asr (16|M0)              r26.0<1>:d    r98.0<1;1,0>:d    24:w               {Compacted,$8.src}
        shl (16|M0)              r6.0<1>:d     r98.0<1;1,0>:d    8:w               {Compacted,$1.src}
        shl (16|M0)              r60.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r62.0<1>:f    r26.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r64.0<1>:f    r98.0<4;1,0>:b                  
        shl (16|M0)              r50.0<1>:d    r100.0<1;1,0>:d   8:w               {Compacted,F@4}
        shl (16|M0)              r66.0<1>:d    r100.0<1;1,0>:d   16:w               {Compacted}
        asr (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    24:w               {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   r71.7<0;0>:f      r14.0<1;0>:f      r4.0<1>:f        {Compacted,$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r58.0<1>:f       {F@6}
        mov (16|M0)              r52.0<1>:f    r6.0<1;1,0>:d                    {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r62.0<1>:f       {F@7}
        mov (16|M0)              r54.0<1>:f    r60.0<1;1,0>:d                   {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r52.0<1>:f       {F@3}
        asr (16|M0)              r16.0<1>:d    r100.0<1;1,0>:d   24:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r54.0<1>:f       {F@2}
        mov (16|M0)              r10.0<1>:f    r16.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r64.0<1>:f      
        asr (16|M0)              r66.0<1>:d    r66.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r4.0<1>:f     r50.0<1;1,0>:d                   {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r10.0<1>:f       {F@3}
        mov (16|M0)              r14.0<1>:f    r66.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r4.0<1>:f        {F@3}
        shl (16|M0)              r26.0<1>:d    r102.0<1;1,0>:d   8:w               {Compacted}
        asr (16|M0)              r36.0<1>:d    r102.0<1;1,0>:d   24:w               {Compacted,$9.src}
        mov (16|M0)              r48.0<1>:f    r100.0<4;1,0>:b                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r14.0<1>:f       {F@3}
        shl (16|M0)              r52.0<1>:d    r102.0<1;1,0>:d   16:w               {Compacted}
        asr (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r18.0<1>:f    r36.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r48.0<1>:f       {F@3}
        asr (16|M0)              r52.0<1>:d    r52.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r4.0<1>:f     r26.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r18.0<1>:f       {F@3}
        mov (16|M0)              r20.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r4.0<1>:f        {F@3}
        mov (16|M0)              r12.0<1>:f    r102.0<4;1,0>:b                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r20.0<1>:f       {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r12.0<1>:f       {F@2}
        mad (16|M0)              r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r106.0<1>:f      {Compacted}
L5536:
        join (16|M0)                         L5616                                
L5552:
        add (16|M0)              r108.0<1>:d   r94.0<1;1,0>:d    16:w               {Compacted}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r108.0<1;1,0>:ud  r69.2<0;1,0>:ud  {I@1}
(~f1.0) goto (16|M0)                         L5616                  L5616                
L5592:
        mov (16|M0)              r94.0<1>:f    r108.0<1;1,0>:f                  {Compacted}
(W)     jmpi                                 L2024                                
L5616:
        join (16|M0)                         L7696                                
L5632:
        cmp (16|M0)   (eq)f1.1   null<1>:w     r70.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r110.0<1>:f   r82.0<1;1,0>:f                  
(W)     mov (4|M0)               r90.4<1>:ud   r82.4<1;1,0>:ud                 
(W)     mov (4|M0)               r111.0<1>:f   r83.0<1;1,0>:f                  
(W)     mov (4|M0)               r91.4<1>:ud   r83.4<1;1,0>:ud                 
(~f1.1) goto (16|M0)                         L6056                  L6056                
L5728:
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r69.7<0;1,0>:d    0:w              
(f1.0)  goto (16|M0)                         L6056                  L6056                
L5760:
(W)     add (1|M0)               r2.0<1>:f     r110.0<0;1,0>:f   r110.1<0;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r2.1<1>:f     r110.2<0;1,0>:f   r110.3<0;1,0>:f 
(W)     add (1|M0)               r3.5<1>:f     r90.4<0;1,0>:f    r90.5<0;1,0>:f   {I@5}
(W)     add (1|M0)               r3.6<1>:f     r90.6<0;1,0>:f    r90.7<0;1,0>:f  
(W)     add (1|M0)               r5.1<1>:f     r111.0<0;1,0>:f   r111.1<0;1,0>:f  {F@5}
(W)     add (1|M0)               r5.2<1>:f     r111.2<0;1,0>:f   r111.3<0;1,0>:f 
(W)     add (1|M0)               r6.1<1>:f     r91.4<0;1,0>:f    r91.5<0;1,0>:f   {I@4}
(W)     add (1|M0)               r6.2<1>:f     r91.6<0;1,0>:f    r91.7<0;1,0>:f  
(W)     mul (1|M0)               acc0.0<1>:d   r69.4<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     add (1|M0)               r3.4<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@7}
(W)     add (1|M0)               r4.0<1>:f     r3.5<0;1,0>:f     r3.6<0;1,0>:f    {F@6}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.2<0;1,0>:f    {F@5}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@4}
(W)     mach (1|M0)              r9.0<1>:d     r69.4<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.0<1>:f     r3.4<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r2.1<1>:d     r9.0<0;1,0>:d     r69.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r4.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@1}
// Lane 0 stores one output float: y[(token + t) * n + row].
(W)     send.ugm (1|M0)          null     r4      r2:1    a0.0        0x22008504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6056:
        join (16|M0)                         L7696                                
L6072:
        cmp (16|M0)   (eq)f1.1   null<1>:w     r70.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               f1.0<1>:uw    r91.2<0;1,0>:uw                 
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                              {$7.src}
(W)     mov (4|M0)               r112.0<1>:f   r84.0<1;1,0>:f                  
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.0<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.0<0;1,0>:uw    0x0:uw             
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     mov (4|M0)               r92.4<1>:f    r84.4<1;1,0>:f                  
(W)     mov (4|M0)               r113.0<1>:f   r85.0<1;1,0>:f                  
(W)     mov (4|M0)               r93.4<1>:f    r85.4<1;1,0>:f                  
(~f1.1) goto (16|M0)                         L6640                  L6640                
L6248:
(W)     or (1|M0)                r90.1<1>:d    r69.4<0;1,0>:d    1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:ud    r90.1<0;1,0>:d    2:w               {I@2}
// One-dword load: step[1] (live tokens) or a flag word flags[token + t].
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$10.dst}
(f0.1)  goto (16|M0)                         L6640                  L6640                
L6344:
(W)     add (1|M0)               r2.0<1>:f     r112.0<0;1,0>:f   r112.1<0;1,0>:f  {Compacted,F@4}
(W)     add (1|M0)               r2.1<1>:f     r112.2<0;1,0>:f   r112.3<0;1,0>:f 
(W)     add (1|M0)               r3.5<1>:f     r92.4<0;1,0>:f    r92.5<0;1,0>:f   {F@5}
(W)     add (1|M0)               r3.6<1>:f     r92.6<0;1,0>:f    r92.7<0;1,0>:f  
(W)     add (1|M0)               r5.1<1>:f     r113.0<0;1,0>:f   r113.1<0;1,0>:f  {F@6}
(W)     add (1|M0)               r5.2<1>:f     r113.2<0;1,0>:f   r113.3<0;1,0>:f 
(W)     add (1|M0)               r6.1<1>:f     r93.4<0;1,0>:f    r93.5<0;1,0>:f   {F@7}
(W)     add (1|M0)               r6.2<1>:f     r93.6<0;1,0>:f    r93.7<0;1,0>:f  
(W)     mul (1|M0)               acc0.0<1>:d   r90.1<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     add (1|M0)               r3.4<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@7}
(W)     add (1|M0)               r4.0<1>:f     r3.5<0;1,0>:f     r3.6<0;1,0>:f    {A@3}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.2<0;1,0>:f    {F@5}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@4}
(W)     mach (1|M0)              r9.0<1>:d     r90.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.0<1>:f     r3.4<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r2.1<1>:d     r9.0<0;1,0>:d     r69.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r4.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@1}
// Lane 0 stores one output float: y[(token + t) * n + row].
(W)     send.ugm (1|M0)          null     r4      r2:1    a0.0        0x22008504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6640:
        join (16|M0)                         L7696                                
L6656:
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r69.5<0;1,0>:ud   0x2:uw             
(W)     mov (4|M0)               r114.0<1>:f   r86.0<1;1,0>:f                  
(W)     mov (4|M0)               r110.4<1>:f   r86.4<1;1,0>:f                  
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:w     r70.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r115.0<1>:f   r87.0<1;1,0>:f                  
(W)     mov (4|M0)               r111.4<1>:ud  r87.4<1;1,0>:ud                 
(~f0.1) goto (16|M0)                         L7160                  L7160                
L6768:
(W)     or (1|M0)                r90.2<1>:d    r69.4<0;1,0>:d    2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.src}
(W)     shl (1|M0)               r2.0<1>:ud    r90.2<0;1,0>:d    2:w               {I@2}
// One-dword load: step[1] (live tokens) or a flag word flags[token + t].
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     0:w               {Compacted,$11.dst}
(f0.0)  goto (16|M0)                         L7160                  L7160                
L6864:
(W)     add (1|M0)               r2.0<1>:f     r114.0<0;1,0>:f   r114.1<0;1,0>:f  {Compacted,F@3}
(W)     add (1|M0)               r2.1<1>:f     r114.2<0;1,0>:f   r114.3<0;1,0>:f 
(W)     add (1|M0)               r3.5<1>:f     r110.4<0;1,0>:f   r110.5<0;1,0>:f  {F@4}
(W)     add (1|M0)               r3.6<1>:f     r110.6<0;1,0>:f   r110.7<0;1,0>:f 
(W)     add (1|M0)               r5.1<1>:f     r115.0<0;1,0>:f   r115.1<0;1,0>:f  {F@5}
(W)     add (1|M0)               r5.2<1>:f     r115.2<0;1,0>:f   r115.3<0;1,0>:f 
(W)     add (1|M0)               r6.1<1>:f     r111.4<0;1,0>:f   r111.5<0;1,0>:f 
(W)     add (1|M0)               r6.2<1>:f     r111.6<0;1,0>:f   r111.7<0;1,0>:f 
(W)     mul (1|M0)               acc0.0<1>:d   r90.2<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     add (1|M0)               r3.4<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@7}
(W)     add (1|M0)               r4.0<1>:f     r3.5<0;1,0>:f     r3.6<0;1,0>:f    {A@3}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.2<0;1,0>:f    {F@5}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@4}
(W)     mach (1|M0)              r9.0<1>:d     r90.2<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.0<1>:f     r3.4<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r2.1<1>:d     r9.0<0;1,0>:d     r69.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r4.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@1}
// Lane 0 stores one output float: y[(token + t) * n + row].
(W)     send.ugm (1|M0)          null     r4      r2:1    a0.0        0x22008504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L7160:
        join (16|M0)                         L7696                                
L7176:
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r69.5<0;1,0>:ud   0x3:uw             
(W)     mov (4|M0)               r116.0<1>:f   r88.0<1;1,0>:f                  
(W)     mov (4|M0)               r112.4<1>:f   r88.4<1;1,0>:f                  
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r70.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r117.0<1>:f   r89.0<1;1,0>:f                  
(W)     mov (4|M0)               r113.4<1>:ud  r89.4<1;1,0>:ud                 
(~f0.0) goto (16|M0)                         L7696                  L7696                
L7288:
(W)     or (1|M0)                r90.3<1>:d    r69.4<0;1,0>:d    3:w              
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        sync.allrd                           ($4,$5)                
(W)     shl (1|M0)               r2.0<1>:ud    r90.3<0;1,0>:d    2:w               {I@2}
// One-dword load: step[1] (live tokens) or a flag word flags[token + t].
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$12.dst}
(f1.1)  goto (16|M0)                         L7696                  L7696                
L7400:
(W)     add (1|M0)               r2.0<1>:f     r116.0<0;1,0>:f   r116.1<0;1,0>:f  {Compacted,F@3}
(W)     add (1|M0)               r2.1<1>:f     r116.2<0;1,0>:f   r116.3<0;1,0>:f 
(W)     add (1|M0)               r3.5<1>:f     r112.4<0;1,0>:f   r112.5<0;1,0>:f  {F@4}
(W)     add (1|M0)               r3.6<1>:f     r112.6<0;1,0>:f   r112.7<0;1,0>:f 
(W)     add (1|M0)               r5.1<1>:f     r117.0<0;1,0>:f   r117.1<0;1,0>:f  {F@5}
(W)     add (1|M0)               r5.2<1>:f     r117.2<0;1,0>:f   r117.3<0;1,0>:f 
(W)     add (1|M0)               r6.1<1>:f     r113.4<0;1,0>:f   r113.5<0;1,0>:f 
(W)     add (1|M0)               r6.2<1>:f     r113.6<0;1,0>:f   r113.7<0;1,0>:f 
(W)     mul (1|M0)               acc0.0<1>:d   r90.3<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     add (1|M0)               r3.4<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@7}
(W)     add (1|M0)               r4.0<1>:f     r3.5<0;1,0>:f     r3.6<0;1,0>:f    {A@3}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.2<0;1,0>:f    {F@5}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@4}
(W)     mach (1|M0)              r9.0<1>:d     r90.3<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.0<1>:f     r3.4<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r2.1<1>:d     r9.0<0;1,0>:d     r69.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r4.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@1}
// Lane 0 stores one output float: y[(token + t) * n + row].
(W)     send.ugm (1|M0)          null     r4      r2:1    a0.0        0x22008504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
// After the panel loop each lane's sums are reduced in Vulkan's order (sum16: the shuffles became register reads) and lane 0 stores y[(token + t) * n + row] for flagged tokens.
L7696:
        join (16|M0)                         L7760                                
L7712:
(W)     add (1|M0)               r69.4<1>:d    r69.4<0;1,0>:d    4:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r69.4<0;1,0>:ud   r69.1<0;1,0>:ud  {I@1}
(f1.0)  goto.b (16|M0)                       L7760                  L800                
// Exit: lanes rejoin and the thread ends.
L7760:
        join (16|M0)                         L7776                                
L7776:
(W)     mov (8|M0)               r127.0<1>:f   r68.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7800:
(W)     mov (16|M0)              null<1>:ud    0x786EAF7A:ud                             
(W)     mov (16|M0)              null<1>:ud    0xEC651716:ud                             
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
