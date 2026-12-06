// dense_xmx: Q8_0 projection of the BF16-split activations on the matrix engine (port of shaders/dense_prefill_xmx.comp; source shaders/ze/dense_xmx.cl, see its header).
// Baseline from `ocloc compile -device arl-h` with `// ze-options:` (stateful 32-bit surface offsets); hand-kept from here on.
// SIMD8 subgroups: one subgroup owns 16 weight rows (two column tiles of 8, lane = row of a tile) and 16 tokens (two tiles of 8).
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing integer/float/any-pipe instruction.
// Registers (meanings inferred from use): r4..r11 / r12..r19 B operands (bf16 weights) of column tile 1 / 0, r20..r27 dpas accumulator, r28..r35 A operand,
// r37 block scale, r38 row of column tile 0, r39 lane id, r73.4 first, sums in r40.. (one float register of 8 token-columns per token and column tile).
// Prologue (compiler boilerplate): per-thread header and cross-thread payload (arguments words, weights, scales, y, step, m, k, n and their surfaces), then step[1].
// token = group id 0 * 16 (r73.7 / r3.4 area), first = group id 1 * 128 + subgroup id * 16 (r73.4); live = min(m, step[1]); leave when first >= n or token >= live.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r40.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    4:w                              
(W)     mov (1|M0)               r109.0<1>:d   r40.1<0;1,0>:d                   {I@4}
(W)     shl (1|M0)               r3.3<1>:d     r40.6<0;1,0>:d    7:w              
(W)     send.ugm (1|M0)          r73      r4      null:0  a0.0        0x22108500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r3.4<1>:d     r109.0<0;1,0>:d   4:w               {Compacted,I@2}
(W)     shl (1|M0)               r3.2<1>:d     r40.8<0;1,0>:ub   4:w              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     add (1|M0)               r73.4<1>:d    r3.3<0;1,0>:d     r3.2<0;1,0>:d    {I@1}
(W)     sel (1|M0)    (lt)f0.0   r73.7<1>:ud   r2.2<0;1,0>:ud    r73.0<0;1,0>:ud 
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.4<0;1,0>:ud    r73.7<0;1,0>:ud  {I@1}
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r73.4<0;1,0>:ud   r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L15744                  L15744                
// Lane id (r39 = 0..7), rows r38 = first + lane (column tile 0) and later first + 8 + lane (column tile 1), panels = k / 16; skip the panel loop when panels == 0.
L304:
(W)     shr (1|M0)               r73.5<1>:ud   r2.3<0;1,0>:ud    4:w              
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r73.5<0;1,0>:d    0:w               {I@2}
        mov (8|M0)               r39.0<1>:d    r4.0<1;1,0>:w                    {I@2}
        add (8|M0)               r38.0<1>:d    r73.4<0;1,0>:d    r39.0<1;1,0>:d   {Compacted,I@1}
(~f1.1) goto (8|M0)                          L792                  L792                
L392:
        mov (8|M0)               r65.0<1>:ud   0x0:ud                             
        mov (8|M0)               r66.0<1>:ud   0x0:ud                             
        mov (8|M0)               r67.0<1>:ud   0x0:ud                             
        mov (8|M0)               r68.0<1>:ud   0x0:ud                             
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r70.0<1>:ud   0x0:ud                             
        mov (8|M0)               r71.0<1>:ud   0x0:ud                             
        mov (8|M0)               r72.0<1>:ud   0x0:ud                             
        mov (8|M0)               r57.0<1>:ud   0x0:ud                             
        mov (8|M0)               r58.0<1>:ud   0x0:ud                             
        mov (8|M0)               r59.0<1>:ud   0x0:ud                             
        mov (8|M0)               r60.0<1>:ud   0x0:ud                             
        mov (8|M0)               r61.0<1>:ud   0x0:ud                             
        mov (8|M0)               r62.0<1>:ud   0x0:ud                             
        mov (8|M0)               r63.0<1>:ud   0x0:ud                             
        mov (8|M0)               r64.0<1>:ud   0x0:ud                             
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L792                  L7056                
L792:
        join (8|M0)                          L7056                                
// Loop invariants: byte offsets of the scale and weight rows and the plane strides (m * (k / 2) words per plane, k / 2 words per token row).
L808:
(W)     shl (1|M0)               r3.1<1>:d     r2.3<0;1,0>:d     1:w              
(W)     shr (1|M0)               r109.4<1>:ud  r2.3<0;1,0>:ud    1:w              
(W)     and (1|M0)               r6.1<1>:d     r3.1<0;1,0>:d     -4:w               {Compacted,I@2}
(W)     or (1|M0)                r3.1<1>:d     r73.4<0;1,0>:d    8:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r109.8<0;1,0>:uw {I@3}
        add (8|M0)               r4.0<1>:d     r3.1<0;1,0>:d     r39.0<1;1,0>:d   {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r2.2<0;1,0>:d     r109.4<0;1,0>:d 
(W)     mul (8|M0)               acc0.0<1>:d   r38.0<1;1,0>:d    r73.10<0;1,0>:uw {Compacted}
        mach (8|M0)              r108.0<1>:d   r38.0<1;1,0>:d    r73.5<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r73.10<0;1,0>:uw {Compacted,I@4}
        mach (8|M0)              r107.0<1>:d   r4.0<1;1,0>:d     r73.5<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.4<0;1,0>:d     r109.8<0;1,0>:uw
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r4.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(W)     mach (1|M0)              r4.0<1>:d     r3.4<0;1,0>:d     r109.4<0;1,0>:d 
(W)     and (1|M0)               r109.5<1>:d   r2.3<0;1,0>:d     -2:w              
        add3 (8|M0)              r5.0<1>:d     r2.2<0;0>:d       r39.0<1;0>:d      r4.0<0>:d        {I@2}
(W)     add (1|M0)               r3.1<1>:d     r3.4<0;1,0>:d     8:w              
        add (8|M0)               acc2.0<1>:d   r5.0<1;1,0>:d     r6.0<0;1,0>:d    {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r109.8<0;1,0>:uw {I@2}
        shl (8|M0)               r105.0<1>:d   acc2.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc2.0<1>:d   r5.0<1;0>:d       r6.0<0;0>:d       r109.4<0>:d     
(W)     mach (1|M0)              r7.0<1>:d     r3.1<0;1,0>:d     r109.4<0;1,0>:d 
        shl (8|M0)               r104.0<1>:d   acc2.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc0.0<1>:d   r5.0<1;0>:d       r6.0<0;0>:d       r109.5<0>:d     
        shl (8|M0)               r106.0<1>:d   r5.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r103.0<1>:d   acc0.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc0.0<1>:d   r5.0<1;0>:d       r6.0<0;0>:d       r6.1<0>:d       
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
        shl (8|M0)               r102.0<1>:d   acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:d     r109.4<0;1,0>:d 
(W)     mov (1|M0)               r3.2<1>:f     -qnan(0x3F0000):f                              
        shl (8|M0)               r101.0<1>:d   acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:d     r109.5<0;1,0>:d 
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        shl (8|M0)               r100.0<1>:d   acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:d     r6.1<0;1,0>:d   
        add3 (8|M0)              acc2.0<1>:d   r2.2<0;0>:d       r39.0<1;0>:d      r7.0<0>:d       
        shl (8|M0)               r98.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   acc2.0<1;1,0>:d   r6.0<0;1,0>:d   
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        shl (8|M0)               r96.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc0.0<1>:d   acc2.0<1;0>:d     r6.0<0;0>:d       r109.4<0>:d     
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        shl (8|M0)               r95.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc0.0<1>:d   acc2.0<1;0>:d     r6.0<0;0>:d       r109.5<0>:d     
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        shl (8|M0)               r94.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc0.0<1>:d   acc2.0<1;0>:d     r6.0<0;0>:d       r6.1<0>:d       
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        shl (8|M0)               r93.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   acc2.0<1;1,0>:d   r109.4<0;1,0>:d 
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        shl (8|M0)               r77.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   acc2.0<1;1,0>:d   r109.5<0;1,0>:d 
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        shl (8|M0)               r76.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   acc2.0<1;1,0>:d   r6.1<0;1,0>:d   
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r3.5<1>:d     0:w                              
(W)     mul (1|M0)               r73.3<1>:d    r109.4<0;1,0>:d   12:w              
(W)     mul (1|M0)               r73.2<1>:d    r109.4<0;1,0>:d   20:w              
(W)     mul (1|M0)               r3.7<1>:d     r109.4<0;1,0>:d   24:w              
(W)     mul (1|M0)               r3.6<1>:d     r109.4<0;1,0>:d   28:w              
(W)     shl (1|M0)               r73.6<1>:d    r6.1<0;1,0>:d     2:w              
(W)     shl (1|M0)               r3.3<1>:d     r6.0<0;1,0>:d     3:w               {Compacted}
(W)     shl (2|M0)               r73.0<1>:d    r109.4<1;1,0>:d   2:w               {Compacted}
        shl (8|M0)               r97.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r74.0<1>:d    acc0.0<1;1,0>:d   2:w              
// Panel loop (one 16-element K panel per iteration). Column tile 0, weights B0: when row < n the block scale and the 16-byte weight panel are loaded; otherwise B = 0, scale = 0.
L1952:
(f0.1)  goto (8|M0)                          L2120                  L2120                
L1968:
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:d    0:w                              
        mov (8|M0)               r22.0<1>:d    0:w                              
        mov (8|M0)               r21.0<1>:d    0:w                              
        mov (8|M0)               r20.0<1>:d    0:w                              
        mov (8|M0)               r11.0<1>:d    0:w                              
        mov (8|M0)               r10.0<1>:d    0:w                              
        mov (8|M0)               r9.0<1>:d     0:w                              
        mov (8|M0)               r8.0<1>:d     0:w                              
        goto (8|M0)                          L2120                  L2904                
L2120:
        join (8|M0)                          L2904                                
// Block scale of the panel: one dword holding the half pair (blocks of 32 bytes), the half selected by (index / 1) & 1 (index = row * panels + panel; block = index / 2), converted to float (r37 = scale).
// Then the 16-byte weight panel load, one uint4 per lane: its 16 int8 weights are converted to float and the bf16 bit patterns (float bits >> 16) of element pairs are packed two per dword (low half = even element) into r4..r11 = B (lane = output column).
L2136:
        add (8|M0)               acc0.0<1>:d   r108.0<1;1,0>:d   r3.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        and (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   -4:w              
        and (8|M0)    (eq)f1.1   null<1>:d     acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   4:w              
// Scale dword: the half pair holding this panel's block scale.
        send.ugm (8|M0)          r4       r6      null:0  a0.0        0x22100500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        mov (8|M0)               r6.0<1>:uw    r4.0<2;1,0>:uw                   {$2.dst}
        mov (8|M0)               r4.0<1>:uw    r4.1<2;1,0>:uw                  
(f1.1)  sel (8|M0)               r4.0<1>:hf    r6.0<1;1,0>:hf    r4.0<1;1,0>:hf   {A@1}
        mov (8|M0)               r37.0<1>:f    r4.0<1;1,0>:hf                   {F@1}
// Weight panel: 16 bytes (uint4) of this lane's weight row, the Q8 weights of K elements 16 panel .. 16 panel + 15.
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shl (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,$3.dst}
        mov (8|M0)               r10.0<1>:f    r4.0<4;1,0>:b                   
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r13.0<1>:f    r7.0<4;1,0>:b                   
        mov (8|M0)               r9.0<1>:f     r8.0<1;1,0>:d                    {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   16:w               {F@3}
        bfn.0xEA (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r3.2<0>:ud       {F@1} // s0|s1&s2
        shl (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     8:w               {Compacted}
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r10.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@1}
        asr (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,F@1}
        asr (8|M0)               r4.0<1>:d     r7.0<1;1,0>:d     24:w               {Compacted}
        mov (8|M0)               r9.0<1>:f     r8.0<1;1,0>:d                    {Compacted,I@2}
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   16:w              
        mov (8|M0)               r10.0<1>:f    r5.0<4;1,0>:b                    {I@1}
        bfn.0xEA (8|M0)          r22.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r3.2<0>:ud       {F@2} // s0|s1&s2
        shl (8|M0)               r8.0<1>:d     r5.0<1;1,0>:d     16:w               {Compacted}
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r9.0<1>:f     r8.0<1;1,0>:d                    {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   16:w               {F@2}
        bfn.0xEA (8|M0)          r21.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r3.2<0>:ud       {F@1} // s0|s1&s2
        shl (8|M0)               r8.0<1>:d     r5.0<1;1,0>:d     8:w               {Compacted}
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r10.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@1}
        asr (8|M0)               r8.0<1>:d     r5.0<1;1,0>:d     24:w               {Compacted,F@1}
        mov (8|M0)               r5.0<1>:f     r4.0<1;1,0>:d                    {Compacted,I@1}
        mov (8|M0)               r9.0<1>:f     r8.0<1;1,0>:d                    {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   16:w              
        mov (8|M0)               r10.0<1>:f    r6.0<4;1,0>:b                    {I@1}
        bfn.0xEA (8|M0)          r20.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r3.2<0>:ud       {F@2} // s0|s1&s2
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted}
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r9.0<1>:f     r8.0<1;1,0>:d                    {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   16:w               {F@2}
        bfn.0xEA (8|M0)          r11.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r3.2<0>:ud       {F@1} // s0|s1&s2
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     8:w               {Compacted}
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r10.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@1}
        asr (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,F@1}
        mov (8|M0)               r9.0<1>:f     r8.0<1;1,0>:d                    {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   16:w              
        bfn.0xEA (8|M0)          r10.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r3.2<0>:ud       {F@1} // s0|s1&s2
        shl (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     16:w               {Compacted}
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r9.0<1>:f     r8.0<1;1,0>:d                    {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   16:w              
        bfn.0xEA (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r9.0<1;0>:ud      r3.2<0>:ud       {F@1} // s0|s1&s2
        shl (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     8:w               {Compacted}
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:f     r8.0<1;1,0>:d                    {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    16:w               {F@1}
        bfn.0xEA (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.2<0>:ud       // s0|s1&s2
L2904:
        join (8|M0)                          L7056                                
L2920:
        mov (8|M0)               r13.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r14.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r15.0<1>:f    r20.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<1>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r17.0<1>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r8.0<1;1,0>:d                    {I@5}
(f0.0)  goto (8|M0)                          L3176                  L3176                
L3024:
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r8.0<1>:d     0:w                              
        mov (8|M0)               r20.0<1>:d    0:w                               {F@2}
        mov (8|M0)               r21.0<1>:d    0:w                              
        mov (8|M0)               r26.0<1>:d    0:w                              
        mov (8|M0)               r25.0<1>:d    0:w                              
        mov (8|M0)               r24.0<1>:d    0:w                              
        mov (8|M0)               r23.0<1>:d    0:w                              
        mov (8|M0)               r22.0<1>:d    0:w                              
        goto (8|M0)                          L3176                  L3960                
L3176:
        join (8|M0)                          L3960                                
// Column tile 1 (row first + 8 + lane): the same scale + weight panel sequence into its own scale register and B registers (r12..r19 hold column tile 0 and r4..r11 column tile 1 at the dpas).
L3192:
        add (8|M0)               acc0.0<1>:d   r107.0<1;1,0>:d   r3.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        and (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   -4:w              
        and (8|M0)    (eq)f1.0   null<1>:d     acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   4:w              
// Scale dword: the half pair holding this panel's block scale.
        send.ugm (8|M0)          r4       r6      null:0  a0.0        0x22100500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        mov (8|M0)               r6.0<1>:uw    r4.0<2;1,0>:uw                   {$4.dst}
        mov (8|M0)               r4.0<1>:uw    r4.1<2;1,0>:uw                  
(f1.0)  sel (8|M0)               r4.0<1>:hf    r6.0<1;1,0>:hf    r4.0<1;1,0>:hf   {A@1}
        mov (8|M0)               r36.0<1>:f    r4.0<1;1,0>:hf                   {F@1}
// Weight panel: 16 bytes (uint4) of this lane's weight row, the Q8 weights of K elements 16 panel .. 16 panel + 15.
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shl (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,$5.dst}
        mov (8|M0)               r10.0<1>:f    r4.0<4;1,0>:b                   
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r9.0<1>:f     r8.0<1;1,0>:d                    {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   16:w               {F@2}
        bfn.0xEA (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r9.0<1;0>:ud      r3.2<0>:ud       {F@1} // s0|s1&s2
        shl (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     8:w               {Compacted}
        asr (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@1}
        asr (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,F@1}
        asr (8|M0)               r4.0<1>:d     r7.0<1;1,0>:d     24:w               {Compacted}
        mov (8|M0)               r10.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@2}
        shr (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   16:w              
        mov (8|M0)               r11.0<1>:f    r5.0<4;1,0>:b                    {I@1}
        bfn.0xEA (8|M0)          r20.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r3.2<0>:ud       {F@2} // s0|s1&s2
        shl (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     16:w               {Compacted}
        asr (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r10.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   16:w               {F@2}
        bfn.0xEA (8|M0)          r21.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r3.2<0>:ud       {F@1} // s0|s1&s2
        shl (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     8:w               {Compacted}
        asr (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@1}
        asr (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     24:w               {Compacted,F@1}
        mov (8|M0)               r5.0<1>:f     r4.0<1;1,0>:d                    {Compacted,I@1}
        mov (8|M0)               r10.0<1>:f    r9.0<1;1,0>:d                    {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   16:w              
        mov (8|M0)               r11.0<1>:f    r6.0<4;1,0>:b                    {I@1}
        bfn.0xEA (8|M0)          r26.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r3.2<0>:ud       {F@2} // s0|s1&s2
        shl (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted}
        asr (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r10.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   16:w               {F@2}
        bfn.0xEA (8|M0)          r25.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r3.2<0>:ud       {F@1} // s0|s1&s2
        shl (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     8:w               {Compacted}
        asr (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@1}
        asr (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,F@1}
        mov (8|M0)               r10.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   16:w              
        mov (8|M0)               r11.0<1>:f    r7.0<4;1,0>:b                    {I@1}
        bfn.0xEA (8|M0)          r24.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r3.2<0>:ud       {F@2} // s0|s1&s2
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     16:w               {Compacted}
        asr (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r10.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   16:w               {F@2}
        bfn.0xEA (8|M0)          r23.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r3.2<0>:ud       {F@1} // s0|s1&s2
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     8:w               {Compacted}
        asr (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r9.0<1>:f     r9.0<1;1,0>:d                    {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    16:w               {F@1}
        bfn.0xEA (8|M0)          r22.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.2<0>:ud       // s0|s1&s2
L3960:
        join (8|M0)                          L7056                                
// Token tiles s = 0, 1 (tokens token + 8 s .. + 7). For each tile and each plane (smallest residual first): the A operand = eight dword loads, one per token row, of word (panel * 8 + lane)
// of the row in that plane (K elements 2 lane, 2 lane + 1 as bf16 pair), then one dpas.8x8 per column tile into a zero accumulator (r20..r27), added in that order into the tile's value registers;
// finally sums += value * scale as a mad (fma(value, scale, sums)) per column tile.
L3976:
(W)     shl (1|M0)               r3.1<1>:d     r3.5<0;1,0>:d     5:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        add (8|M0)               r75.0<1>:d    r106.0<1;1,0>:d   r3.1<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r5.0<1>:d     r20.0<1;1,0>:d                  
        add (8|M0)               r20.0<1>:d    r75.0<1;1,0>:d    r3.3<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r4.0<1>:d     r8.0<1;1,0>:d                   
// A operand: dword of token row 0 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r28 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r28      r20     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r73.0<0>:d       {$6.src}
        mov (8|M0)               r6.0<1>:d     r21.0<1;1,0>:d                  
// A operand: dword of token row 1 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r29 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r29      r20     null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r73.1<0>:d       {$7.src}
        mov (8|M0)               r7.0<1>:d     r26.0<1;1,0>:d                  
// A operand: dword of token row 2 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r30 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r30      r20     null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r73.3<0>:d       {$8.src}
        mov (8|M0)               r9.0<1>:d     r24.0<1;1,0>:d                  
// A operand: dword of token row 3 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r31 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r31      r20     null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r73.6<0>:d       {$9.src}
        mov (8|M0)               r10.0<1>:d    r23.0<1;1,0>:d                  
// A operand: dword of token row 4 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r32 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r32      r20     null:0  a0.0        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r73.2<0>:d       {$10.src}
        mov (8|M0)               r11.0<1>:d    r22.0<1;1,0>:d                  
// A operand: dword of token row 5 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r33 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r33      r20     null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r3.7<0>:d        {$11.src}
        mov (8|M0)               r8.0<1>:d     r25.0<1;1,0>:d                  
// A operand: dword of token row 6 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r34 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r34      r20     null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r3.6<0>:d        {$12.src}
(W)     add (1|M0)               r3.5<1>:d     r3.5<0;1,0>:d     1:w              
// A operand: dword of token row 7 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r35 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r35      r20     null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.5<0;1,0>:ud    r73.5<0;1,0>:ud  {I@1}
        sync.allwr                           ($7,$8,$9,$10,$11,$12,$13)                
// dpas.8x8 (bf16): C[8 tokens][8 columns] = A (r28..r35, 8 tokens x 16 K) x B (r12.., column tile 0), accumulating from zero into r20..r27 (one register per token, lane = column).
        dpas.8x8 (8|M0)          r20:f         null:f            r12:bf            r28.0:bf         {$6}
        add (8|M0)               r78.0<1>:f    r20.0<1;1,0>:f    0.0:f               {Compacted,$6.dst}
        add (8|M0)               r80.0<1>:f    r21.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r82.0<1>:f    r22.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r84.0<1>:f    r23.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r83.0<1>:f    r24.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r81.0<1>:f    r25.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r79.0<1>:f    r26.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r92.0<1>:f    r27.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// dpas.8x8 (bf16): C[8 tokens][8 columns] = A (r28..r35, 8 tokens x 16 K) x B (r4.., column tile 1), accumulating from zero into r20..r27 (one register per token, lane = column).
        dpas.8x8 (8|M0)          r20:f         null:f            r4:bf             r28.0:bf         {$14}
        add (8|M0)               r91.0<1>:f    r20.0<1;1,0>:f    0.0:f               {Compacted,$14.dst}
        add (8|M0)               r20.0<1>:d    r104.0<1;1,0>:d   r3.1<0;1,0>:d    {Compacted,F@1}
        add (8|M0)               r90.0<1>:f    r21.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 1 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r29 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r29      r20     null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r21.0<1>:d    r105.0<1;1,0>:d   r3.1<0;1,0>:d    {Compacted,F@1}
        add (8|M0)               r20.0<1>:d    r103.0<1;1,0>:d   r3.1<0;1,0>:d    {Compacted,$15.src}
// A operand: dword of token row 0 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r28 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r28      r21     null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// A operand: dword of token row 2 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r30 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r30      r20     null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r21.0<1;1,0>:d    r73.3<0;1,0>:d   {Compacted,$1.src}
        add (8|M0)               r89.0<1>:f    r22.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 3 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r31 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r31      r20     null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r102.0<1;1,0>:d   r3.1<0;1,0>:d    {Compacted,$2.src}
        add (8|M0)               r88.0<1>:f    r23.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 4 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r32 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r32      r20     null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r21.0<1;1,0>:d    r73.2<0;1,0>:d   {Compacted,$3.src}
        add (8|M0)               r87.0<1>:f    r24.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 5 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r33 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r33      r20     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r21.0<1;1,0>:d    r3.7<0;1,0>:d    {Compacted,$4.src}
        add (8|M0)               acc3.0<1>:f   r25.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 6 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r34 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r34      r20     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r21.0<1;1,0>:d    r3.6<0;1,0>:d    {Compacted,$5.src}
        add (8|M0)               r85.0<1>:f    r26.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 7 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r35 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r35      r20     null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r99.0<1>:f    r27.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$6)                
// dpas.8x8 (bf16): C[8 tokens][8 columns] = A (r28..r35, 8 tokens x 16 K) x B (r12.., column tile 0), accumulating from zero into r20..r27 (one register per token, lane = column).
        dpas.8x8 (8|M0)          r20:f         null:f            r12:bf            r28.0:bf         {$15}
        add (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// dpas.8x8 (bf16): C[8 tokens][8 columns] = A (r28..r35, 8 tokens x 16 K) x B (r4.., column tile 1), accumulating from zero into r20..r27 (one register per token, lane = column).
        dpas.8x8 (8|M0)          r20:f         null:f            r4:bf             r28.0:bf         {$7}
        sync.nop                             null                             {Compacted,$7.src}
// A operand: dword of token row 0 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r28 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r28      r75     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r20.0<1>:d    r101.0<1;1,0>:d   r3.1<0;1,0>:d    {Compacted,F@1}
        add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 1 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r29 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r29      r20     null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r100.0<1;1,0>:d   r3.1<0;1,0>:d    {Compacted,$9.src}
        add (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 2 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r30 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r30      r20     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r75.0<1;1,0>:d    r73.3<0;1,0>:d   {Compacted,$10.src}
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 3 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r31 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r31      r20     null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r98.0<1;1,0>:d    r3.1<0;1,0>:d    {Compacted,$11.src}
        add (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 4 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r32 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r32      r20     null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r75.0<1;1,0>:d    r73.2<0;1,0>:d   {Compacted,$12.src}
        add (8|M0)               r86.0<1>:f    acc3.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 5 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r33 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r33      r20     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r75.0<1;1,0>:d    r3.7<0;1,0>:d    {Compacted,$13.src}
        add (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 6 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r34 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r34      r20     null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r75.0<1;1,0>:d    r3.6<0;1,0>:d    {Compacted,$14.src}
        add (8|M0)               r99.0<1>:f    r99.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 7 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r35 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r35      r20     null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($9,$10,$11,$12,$13,$14,$15)                
// dpas.8x8 (bf16): C[8 tokens][8 columns] = A (r28..r35, 8 tokens x 16 K) x B (r12.., column tile 0), accumulating from zero into r20..r27 (one register per token, lane = column).
        dpas.8x8 (8|M0)          r20:f         null:f            r12:bf            r28.0:bf         {$8}
        add (8|M0)               acc1.0<1>:f   r78.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$8.dst}
        add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r80.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r82.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r84.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               r84.0<1>:f    r92.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// dpas.8x8 (bf16): C[8 tokens][8 columns] = A (r28..r35, 8 tokens x 16 K) x B (r4.., column tile 1), accumulating from zero into r20..r27 (one register per token, lane = column).
        dpas.8x8 (8|M0)          r20:f         null:f            r4:bf             r28.0:bf         {$0}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      acc1.0<1;0>:f     r37.0<1>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      acc2.0<1;0>:f     r37.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      acc3.0<1;0>:f     r37.0<1>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      acc0.0<1;0>:f     r37.0<1>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r83.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      r81.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r79.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      r84.0<1;0>:f      r37.0<1>:f       {Compacted}
        add (8|M0)               r75.0<1>:d    r97.0<1;1,0>:d    r3.1<0;1,0>:d    {Compacted}
        add (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$0.dst}
        add (8|M0)               acc1.0<1>:f   r90.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r89.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r88.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               r30.0<1>:f    r87.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r29.0<1>:f    r86.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r28.0<1>:f    r85.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               r20.0<1>:f    r99.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f      acc0.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r58.0<1;0>:f      acc1.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f      acc2.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r60.0<1;0>:f      acc3.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f      r30.0<1;0>:f      r36.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r62.0<1>:f    r62.0<1;0>:f      r29.0<1;0>:f      r36.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f      r28.0<1;0>:f      r36.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r64.0<1>:f    r64.0<1;0>:f      r20.0<1;0>:f      r36.0<1>:f       {Compacted,F@7}
        add (8|M0)               r20.0<1>:d    r75.0<1;1,0>:d    r3.3<0;1,0>:d    {Compacted,A@1}
// A operand: dword of token row 0 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r28 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r28      r20     null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r73.0<0>:d       {$1.src}
// A operand: dword of token row 1 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r29 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r29      r20     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r73.1<0>:d       {$2.src}
// A operand: dword of token row 2 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r30 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r30      r20     null:0  a0.0        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r73.3<0>:d       {$3.src}
// A operand: dword of token row 3 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r31 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r31      r20     null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r73.6<0>:d       {$4.src}
// A operand: dword of token row 4 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r32 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r32      r20     null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r73.2<0>:d       {$5.src}
// A operand: dword of token row 5 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r33 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r33      r20     null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r3.7<0>:d        {$6.src}
// A operand: dword of token row 6 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r34 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r34      r20     null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r75.0<1;0>:d      r3.3<0;0>:d       r3.6<0>:d        {$7.src}
// A operand: dword of token row 7 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r35 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r35      r20     null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($2,$3,$4,$5,$6,$7,$8)                
// dpas.8x8 (bf16): C[8 tokens][8 columns] = A (r28..r35, 8 tokens x 16 K) x B (r12.., column tile 0), accumulating from zero into r20..r27 (one register per token, lane = column).
        dpas.8x8 (8|M0)          r20:f         null:f            r12:bf            r28.0:bf         {$1}
        add (8|M0)               r78.0<1>:f    r20.0<1;1,0>:f    0.0:f               {Compacted,$1.dst}
        add (8|M0)               r80.0<1>:f    r21.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r82.0<1>:f    r22.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r84.0<1>:f    r23.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r83.0<1>:f    r24.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r81.0<1>:f    r25.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r79.0<1>:f    r26.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r92.0<1>:f    r27.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// dpas.8x8 (bf16): C[8 tokens][8 columns] = A (r28..r35, 8 tokens x 16 K) x B (r4.., column tile 1), accumulating from zero into r20..r27 (one register per token, lane = column).
        dpas.8x8 (8|M0)          r20:f         null:f            r4:bf             r28.0:bf         {$9}
        add (8|M0)               r91.0<1>:f    r20.0<1;1,0>:f    0.0:f               {Compacted,$9.dst}
        add (8|M0)               r20.0<1>:d    r95.0<1;1,0>:d    r3.1<0;1,0>:d    {Compacted,F@1}
        add (8|M0)               r90.0<1>:f    r21.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 1 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r29 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r29      r20     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r21.0<1>:d    r96.0<1;1,0>:d    r3.1<0;1,0>:d    {Compacted,F@1}
        add (8|M0)               r20.0<1>:d    r94.0<1;1,0>:d    r3.1<0;1,0>:d    {Compacted,$10.src}
// A operand: dword of token row 0 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r28 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r28      r21     null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// A operand: dword of token row 2 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r30 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r30      r20     null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r21.0<1;1,0>:d    r73.3<0;1,0>:d   {Compacted,$12.src}
        add (8|M0)               r89.0<1>:f    r22.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 3 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r31 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r31      r20     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r93.0<1;1,0>:d    r3.1<0;1,0>:d    {Compacted,$13.src}
        add (8|M0)               r88.0<1>:f    r23.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 4 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r32 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r32      r20     null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r21.0<1;1,0>:d    r73.2<0;1,0>:d   {Compacted,$14.src}
        add (8|M0)               r87.0<1>:f    r24.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 5 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r33 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r33      r20     null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r21.0<1;1,0>:d    r3.7<0;1,0>:d    {Compacted,$15.src}
        add (8|M0)               r86.0<1>:f    r25.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 6 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r34 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r34      r20     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r21.0<1;1,0>:d    r3.6<0;1,0>:d    {Compacted,$0.src}
        add (8|M0)               r85.0<1>:f    r26.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 7 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r35 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r35      r20     null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r99.0<1>:f    r27.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$1,$11,$12,$13,$14,$15)                
// dpas.8x8 (bf16): C[8 tokens][8 columns] = A (r28..r35, 8 tokens x 16 K) x B (r12.., column tile 0), accumulating from zero into r20..r27 (one register per token, lane = column).
        dpas.8x8 (8|M0)          r20:f         null:f            r12:bf            r28.0:bf         {$10}
        add (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// dpas.8x8 (bf16): C[8 tokens][8 columns] = A (r28..r35, 8 tokens x 16 K) x B (r4.., column tile 1), accumulating from zero into r20..r27 (one register per token, lane = column).
        dpas.8x8 (8|M0)          r20:f         null:f            r4:bf             r28.0:bf         {$2}
        sync.nop                             null                             {Compacted,$2.src}
// A operand: dword of token row 0 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r28 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r28      r75     null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r20.0<1>:d    r77.0<1;1,0>:d    r3.1<0;1,0>:d    {Compacted,F@1}
        add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 1 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r29 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r29      r20     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r76.0<1;1,0>:d    r3.1<0;1,0>:d    {Compacted,$4.src}
        add (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 2 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r30 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r30      r20     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r75.0<1;1,0>:d    r73.3<0;1,0>:d   {Compacted,$5.src}
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 3 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r31 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r31      r20     null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r74.0<1;1,0>:d    r3.1<0;1,0>:d    {Compacted,$6.src}
        add (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 4 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r32 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r32      r20     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r75.0<1;1,0>:d    r73.2<0;1,0>:d   {Compacted,$7.src}
        add (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 5 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r33 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r33      r20     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r75.0<1;1,0>:d    r3.7<0;1,0>:d    {Compacted,$8.src}
        add (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 6 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r34 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r34      r20     null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r20.0<1>:d    r75.0<1;1,0>:d    r3.6<0;1,0>:d    {Compacted,$9.src}
        add (8|M0)               r99.0<1>:f    r99.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// A operand: dword of token row 7 of this tile (K elements 2 lane, 2 lane + 1 of the panel, bf16 pair) into r35 (r28..r35 are the dpas A matrix).
        send.ugm (8|M0)          r35      r20     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($3,$4,$5,$6,$7,$8,$9,$10)                
// dpas.8x8 (bf16): C[8 tokens][8 columns] = A (r28..r35, 8 tokens x 16 K) x B (r12.., column tile 0), accumulating from zero into r20..r27 (one register per token, lane = column).
        dpas.8x8 (8|M0)          r20:f         null:f            r12:bf            r28.0:bf         {Atomic}
// dpas.8x8 (bf16): C[8 tokens][8 columns] = A (r28..r35, 8 tokens x 16 K) x B (r4.., column tile 1), accumulating from zero into r20..r27 (one register per token, lane = column).
        dpas.8x8 (8|M0)          r12:f         null:f            r4:bf             r28.0:bf         {$3}
        add (8|M0)               r75.0<1>:f    r78.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               r78.0<1>:f    r80.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               r20.0<1>:f    r92.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   r91.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r89.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r88.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r7.0<1>:f     r87.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               r6.0<1>:f     r86.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               r5.0<1>:f     r85.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               r4.0<1>:f     r99.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               r80.0<1>:f    r82.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               r82.0<1>:f    r84.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      acc1.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      acc0.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc2.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r68.0<1;0>:f      acc3.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r69.0<1;0>:f      r7.0<1;0>:f       r36.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r70.0<1>:f    r70.0<1;0>:f      r6.0<1;0>:f       r36.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r71.0<1>:f    r71.0<1;0>:f      r5.0<1;0>:f       r36.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      r4.0<1;0>:f       r36.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      r75.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r78.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r80.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r52.0<1;0>:f      r82.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r53.0<1;0>:f      r83.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r54.0<1;0>:f      r81.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r55.0<1;0>:f      r79.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r56.0<1;0>:f      r20.0<1;0>:f      r37.0<1>:f       {Compacted}
(f1.0)  goto.b (8|M0)                        L7056                  L1952                
// Epilogue. For column tile c (0, 1) and token t (0..15): y[(token + t) * n + first + 8 c + lane] = sums, only when row < n, token + t < live and the row flag
// words[token + t] (dense_pack's flag word, a one-lane dword load) is zero; flagged tokens are written by dense_fallback.
L7056:
        join (8|M0)                          L15744                                
L7072:
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r73.7<0;1,0>:d    r3.4<0;1,0>:d   
(W)     add (1|M0)               r2.0<1>:d     r73.7<0;1,0>:d    -r3.4<0;1,0>:d  
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L7312                  L7312                
L7136:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r109.0<0;1,0>:d   6:w               {F@7}
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$11.dst}
(~f0.1) goto (8|M0)                          L7312                  L7312                
L7216:
(W)     mul (1|M0)               acc0.0<1>:d   r3.4<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r3.4<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 0) * n + first + 0 + lane] = sums of column tile 0, token 0.
        send.ugm (8|M0)          null     r4      r41:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7312:
        join (8|M0)                          L15744                                
L7328:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x1:uw             
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7576                  L7576                
L7376:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.nop                             null                             {Compacted,$12.src}
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$13.dst}
(~f0.0) goto (8|M0)                          L7576                  L7576                
L7480:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 1) * n + first + 0 + lane] = sums of column tile 0, token 1.
        send.ugm (8|M0)          null     r4      r42:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7576:
        join (8|M0)                          L15744                                
L7592:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L7848                  L7848                
L7640:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($12,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$15.dst}
(~f1.1) goto (8|M0)                          L7848                  L7848                
L7752:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 2) * n + first + 0 + lane] = sums of column tile 0, token 2.
        send.ugm (8|M0)          null     r4      r43:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7848:
        join (8|M0)                          L15744                                
L7864:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x3:uw             
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L8120                  L8120                
L7912:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     3:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$12,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$1.dst}
(~f1.0) goto (8|M0)                          L8120                  L8120                
L8024:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 3) * n + first + 0 + lane] = sums of column tile 0, token 3.
        send.ugm (8|M0)          null     r4      r44:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8120:
        join (8|M0)                          L15744                                
L8136:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L8392                  L8392                
L8184:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     4:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$2,$12,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$3.dst}
(~f0.1) goto (8|M0)                          L8392                  L8392                
L8296:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 4) * n + first + 0 + lane] = sums of column tile 0, token 4.
        send.ugm (8|M0)          null     r4      r45:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8392:
        join (8|M0)                          L15744                                
L8408:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x5:uw             
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L8664                  L8664                
L8456:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     5:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$2,$4,$12,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$5.dst}
(~f0.0) goto (8|M0)                          L8664                  L8664                
L8568:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 5) * n + first + 0 + lane] = sums of column tile 0, token 5.
        send.ugm (8|M0)          null     r4      r46:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8664:
        join (8|M0)                          L15744                                
L8680:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L8936                  L8936                
L8728:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     6:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$2,$4,$6,$12,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$7.dst}
(~f1.1) goto (8|M0)                          L8936                  L8936                
L8840:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 6) * n + first + 0 + lane] = sums of column tile 0, token 6.
        send.ugm (8|M0)          null     r4      r47:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8936:
        join (8|M0)                          L15744                                
L8952:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x7:uw             
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L9208                  L9208                
L9000:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     7:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$2,$4,$6,$8,$12,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$9.dst}
(~f1.0) goto (8|M0)                          L9208                  L9208                
L9112:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 7) * n + first + 0 + lane] = sums of column tile 0, token 7.
        send.ugm (8|M0)          null     r4      r48:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9208:
        join (8|M0)                          L15744                                
L9224:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<0;1,0>:ud    0x8:uw             
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L9480                  L9480                
L9272:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     8:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$2,$4,$6,$8,$10,$12,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$11.dst}
(~f0.1) goto (8|M0)                          L9480                  L9480                
L9384:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 8) * n + first + 0 + lane] = sums of column tile 0, token 8.
        send.ugm (8|M0)          null     r4      r49:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9480:
        join (8|M0)                          L15744                                
L9496:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x9:uw             
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L9752                  L9752                
L9544:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     9:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$2,$4,$6,$8,$10,$12,$13,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$15.dst}
(~f0.0) goto (8|M0)                          L9752                  L9752                
L9656:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 9) * n + first + 0 + lane] = sums of column tile 0, token 9.
        send.ugm (8|M0)          null     r4      r50:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9752:
        join (8|M0)                          L15744                                
L9768:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0xA:uw             
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L10024                  L10024                
L9816:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     10:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$4,$6,$8,$10,$12,$13,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$3.dst}
(~f1.1) goto (8|M0)                          L10024                  L10024                
L9928:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 10) * n + first + 0 + lane] = sums of column tile 0, token 10.
        send.ugm (8|M0)          null     r4      r51:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10024:
        join (8|M0)                          L15744                                
L10040:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0xB:uw             
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L10296                  L10296                
L10088:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     11:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$8,$10,$12,$13,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$7.dst}
(~f1.0) goto (8|M0)                          L10296                  L10296                
L10200:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 11) * n + first + 0 + lane] = sums of column tile 0, token 11.
        send.ugm (8|M0)          null     r4      r52:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10296:
        join (8|M0)                          L15744                                
L10312:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<0;1,0>:ud    0xC:uw             
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L10568                  L10568                
L10360:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     12:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$8,$9,$10,$12,$13,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$11.dst}
(~f0.1) goto (8|M0)                          L10568                  L10568                
L10472:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 12) * n + first + 0 + lane] = sums of column tile 0, token 12.
        send.ugm (8|M0)          null     r4      r53:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10568:
        join (8|M0)                          L15744                                
L10584:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0xD:uw             
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L10840                  L10840                
L10632:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     13:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$8,$9,$10,$12,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$3.dst}
(~f0.0) goto (8|M0)                          L10840                  L10840                
L10744:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 13) * n + first + 0 + lane] = sums of column tile 0, token 13.
        send.ugm (8|M0)          null     r4      r54:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10840:
        join (8|M0)                          L15744                                
L10856:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0xE:uw             
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L11112                  L11112                
L10904:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     14:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$11.dst}
(~f1.1) goto (8|M0)                          L11112                  L11112                
L11016:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 14) * n + first + 0 + lane] = sums of column tile 0, token 14.
        send.ugm (8|M0)          null     r4      r55:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11112:
        join (8|M0)                          L15744                                
L11128:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0xF:uw             
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r38.0<1;1,0>:ud   r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L11384                  L11384                
L11176:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     15:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$11.dst}
(~f1.0) goto (8|M0)                          L11384                  L11384                
L11288:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r73.4<0;0>:d      r39.0<1>:d       {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 15) * n + first + 0 + lane] = sums of column tile 0, token 15.
        send.ugm (8|M0)          null     r4      r56:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11384:
        join (8|M0)                          L15744                                
L11400:
(W)     or (1|M0)                r2.1<1>:d     r73.4<0;1,0>:d    8:w              
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r73.7<0;1,0>:d    r3.4<0;1,0>:d   
        add (8|M0)               r5.0<1>:d     r2.1<0;1,0>:d     r39.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L11664                  L11664                
L11472:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r109.0<0;1,0>:d   6:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$12.dst}
(~f0.1) goto (8|M0)                          L11664                  L11664                
L11568:
(W)     mul (1|M0)               acc0.0<1>:d   r3.4<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r3.4<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 0) * n + first + 8 + lane] = sums of column tile 1, token 0.
        send.ugm (8|M0)          null     r4      r57:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11664:
        join (8|M0)                          L15744                                
L11680:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x1:uw             
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L11936                  L11936                
L11728:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$0.dst}
(~f0.0) goto (8|M0)                          L11936                  L11936                
L11840:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 1) * n + first + 8 + lane] = sums of column tile 1, token 1.
        send.ugm (8|M0)          null     r4      r58:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11936:
        join (8|M0)                          L15744                                
L11952:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L12208                  L12208                
L12000:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$4.dst}
(~f1.1) goto (8|M0)                          L12208                  L12208                
L12112:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 2) * n + first + 8 + lane] = sums of column tile 1, token 2.
        send.ugm (8|M0)          null     r4      r59:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12208:
        join (8|M0)                          L15744                                
L12224:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x3:uw             
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L12480                  L12480                
L12272:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     3:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$8.dst}
(~f1.0) goto (8|M0)                          L12480                  L12480                
L12384:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 3) * n + first + 8 + lane] = sums of column tile 1, token 3.
        send.ugm (8|M0)          null     r4      r60:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12480:
        join (8|M0)                          L15744                                
L12496:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L12752                  L12752                
L12544:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     4:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$13.dst}
(~f0.1) goto (8|M0)                          L12752                  L12752                
L12656:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 4) * n + first + 8 + lane] = sums of column tile 1, token 4.
        send.ugm (8|M0)          null     r4      r61:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12752:
        join (8|M0)                          L15744                                
L12768:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x5:uw             
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L13024                  L13024                
L12816:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     5:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$5.dst}
(~f0.0) goto (8|M0)                          L13024                  L13024                
L12928:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 5) * n + first + 8 + lane] = sums of column tile 1, token 5.
        send.ugm (8|M0)          null     r4      r62:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13024:
        join (8|M0)                          L15744                                
L13040:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L13296                  L13296                
L13088:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     6:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$15.dst}
(~f1.1) goto (8|M0)                          L13296                  L13296                
L13200:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 6) * n + first + 8 + lane] = sums of column tile 1, token 6.
        send.ugm (8|M0)          null     r4      r63:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13296:
        join (8|M0)                          L15744                                
L13312:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x7:uw             
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L13568                  L13568                
L13360:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     7:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$3.dst}
(~f1.0) goto (8|M0)                          L13568                  L13568                
L13472:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 7) * n + first + 8 + lane] = sums of column tile 1, token 7.
        send.ugm (8|M0)          null     r4      r64:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13568:
        join (8|M0)                          L15744                                
L13584:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<0;1,0>:ud    0x8:uw             
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L13840                  L13840                
L13632:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     8:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$12.dst}
(~f0.1) goto (8|M0)                          L13840                  L13840                
L13744:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 8) * n + first + 8 + lane] = sums of column tile 1, token 8.
        send.ugm (8|M0)          null     r4      r65:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13840:
        join (8|M0)                          L15744                                
L13856:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x9:uw             
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L14112                  L14112                
L13904:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     9:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$0.dst}
(~f0.0) goto (8|M0)                          L14112                  L14112                
L14016:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 9) * n + first + 8 + lane] = sums of column tile 1, token 9.
        send.ugm (8|M0)          null     r4      r66:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14112:
        join (8|M0)                          L15744                                
L14128:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0xA:uw             
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L14384                  L14384                
L14176:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     10:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$4.dst}
(~f1.1) goto (8|M0)                          L14384                  L14384                
L14288:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 10) * n + first + 8 + lane] = sums of column tile 1, token 10.
        send.ugm (8|M0)          null     r4      r67:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14384:
        join (8|M0)                          L15744                                
L14400:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0xB:uw             
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L14656                  L14656                
L14448:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     11:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$8.dst}
(~f1.0) goto (8|M0)                          L14656                  L14656                
L14560:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 11) * n + first + 8 + lane] = sums of column tile 1, token 11.
        send.ugm (8|M0)          null     r4      r68:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14656:
        join (8|M0)                          L15744                                
L14672:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<0;1,0>:ud    0xC:uw             
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L14928                  L14928                
L14720:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     12:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$13.dst}
(~f0.1) goto (8|M0)                          L14928                  L14928                
L14832:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 12) * n + first + 8 + lane] = sums of column tile 1, token 12.
        send.ugm (8|M0)          null     r4      r69:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14928:
        join (8|M0)                          L15744                                
L14944:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0xD:uw             
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L15200                  L15200                
L14992:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     13:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$5.dst}
(~f0.0) goto (8|M0)                          L15200                  L15200                
L15104:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 13) * n + first + 8 + lane] = sums of column tile 1, token 13.
        send.ugm (8|M0)          null     r4      r70:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15200:
        join (8|M0)                          L15744                                
L15216:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0xE:uw             
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L15472                  L15472                
L15264:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     14:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)                
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$15.dst}
(~f1.1) goto (8|M0)                          L15472                  L15472                
L15376:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 14) * n + first + 8 + lane] = sums of column tile 1, token 14.
        send.ugm (8|M0)          null     r4      r71:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15472:
        join (8|M0)                          L15744                                
L15488:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0xF:uw             
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<1;1,0>:ud    r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L15744                  L15744                
L15536:
(W)     add (1|M0)               r2.1<1>:d     r3.4<0;1,0>:d     15:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
(W)     shl (1|M0)               r4.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@2}
// Row flag: words[token + t] (one dword).
(W)     send.ugm (1|M0)          r2       r4      null:0  a0.0        0x22108500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w               {$3.dst}
(~f1.0) goto (8|M0)                          L15744                  L15744                
L15648:
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r38.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
// y[(token + 15) * n + first + 8 + lane] = sums of column tile 1, token 15.
        send.ugm (8|M0)          null     r2      r72:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15744:
        join (8|M0)                          L15760                                
L15760:
(W)     mov (8|M0)               r112.0<1>:f   r40.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15784:
(W)     mov (16|M0)              null<1>:ud    0x54974296:ud                             
(W)     mov (16|M0)              null<1>:ud    0x702289C:ud                             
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
