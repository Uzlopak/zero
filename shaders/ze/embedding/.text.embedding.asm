// embedding: Q8_0 token embedding (port of the raw-row path of shaders/embedding_norm.comp; source shaders/ze/embedding.cl).
// One group of 128 per token (logical SIMD16: (16|M0) is two 8-wide halves): y[token][channel] = scale * int8 of row ids[token] of the table.
// Unlike Vulkan, ids is a plain uint array. Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
//
// Arguments (inferred from use): ids*, payload*, scales*, y*, m, k, n. Tokens >= m or ids[token] >= n leave early.
// Channel loop (channel += 128): block = row * (k/32) + channel/32 (runtime division by 32 is a shift); scale = half (block & 1) of scales[block/2];
// the int8 is sign-extended from the word at payload[row * k/4 + channel/4] with a shift pair selected by channel & 3; the product is stored to y.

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
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r2.1<0;1,0>:ud    r5.0<0;1,0>:ud   {A@1}
(~f0.0) goto (16|M0)                         L1400                  L1400                
L336:
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,$1.dst}
(W)     shr (1|M0)               r3.1<1>:ud    r2.1<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
        mov (16|M0)              r10.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r3.1<0;0>:ud      r4.1<0>:ud       {I@1}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r5.1<0;1,0>:ud    r10.0<1;1,0>:ud 
// load row = ids[token]; rows >= n skip the token
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r9.0<0;1,0>:ud    r5.2<0;1,0>:ud   {$3.dst}
(~f1.1) goto (16|M0)                         L1400                  L1400                
L488:
(W)     shr (1|M0)               r3.2<1>:ud    r5.1<0;1,0>:ud    5:w              
(W)     shr (1|M0)               r3.3<1>:ud    r5.1<0;1,0>:ud    2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r3.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r12.0<1>:d    r9.0<0;1,0>:d     r3.2<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r3.6<0;1,0>:uw   {Compacted,I@3}
(W)     mach (1|M0)              r13.0<1>:d    r9.0<0;1,0>:d     r3.3<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r5.2<0;1,0>:uw  
(W)     mov (1|M0)               r3.4<1>:f     r4.4<0;1,0>:f                   
(W)     mov (1|M0)               r3.5<1>:f     r4.5<0;1,0>:f                   
(W)     mov (1|M0)               r3.6<1>:d     r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r3.7<1>:d     r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r5.3<1>:d     r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r5.4<1>:d     r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r6.1<1>:d     24:w                              
(W)     mach (1|M0)              r14.0<1>:d    r2.1<0;1,0>:d     r5.1<0;1,0>:d   
// Channel loop head: index arithmetic, then the two gathers (scale dword, payload word)
L696:
        shr (16|M0)              r15.0<1>:ud   r10.0<1;1,0>:ud   5:w              
        add (16|M0)              r17.0<1>:d    r12.0<0;1,0>:d    r15.0<1;1,0>:d   {Compacted,I@1}
        shr (16|M0)              r20.0<1>:ud   r17.0<1;1,0>:ud   1:w               {I@1}
        shr (16|M0)              r40.0<1>:ud   r10.0<1;1,0>:ud   2:w              
        shl (16|M0)              r22.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (16|M0)              r40.0<1>:d    r13.0<0;1,0>:d    r40.0<1;1,0>:d   {Compacted,I@2}
        addc (8|M0)              r24.0<1>:ud   r22.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn,Compacted,A@2}
        shl (16|M0)              r34.0<1>:d    r40.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r23.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        mov (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r34.0<1;1,0>:ud   r3.6<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r35.0<1;1,0>:ud   r3.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r28.1<2>:ud   r26.0<1;0>:ud     r20.0<1;0>:ud     r3.5<0>:ud       {A@1}
        mov (8|M8)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r30.1<2>:ud   r27.0<1;0>:ud     r21.0<1;0>:ud     r3.5<0>:ud       {I@7}
        add3 (8|M0)              r42.1<2>:ud   r19.0<1;0>:ud     r40.0<1;0>:ud     r3.7<0>:ud       {I@5}
        mov (8|M0)               r28.0<2>:d    r24.0<1;1,0>:d                  
        add3 (8|M8)              r44.1<2>:ud   r46.0<1;0>:ud     r41.0<1;0>:ud     r3.7<0>:ud       {I@4}
        mov (8|M8)               r30.0<2>:d    r25.0<1;1,0>:d                  
        mov (8|M0)               r42.0<2>:d    r36.0<1;1,0>:d                  
        mov (8|M8)               r44.0<2>:d    r37.0<1;1,0>:d                  
// load the scale dword scales[block / 2]
        send.ugm (16|M0)         r32      r28     null:0  0x0            0x08200580           {A@3,$5} // wr:4+0, rd:2; load.ugm.d32.a64
// load the payload word payload[row * k/4 + channel/4]
        send.ugm (16|M0)         r38      r42     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r48.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        add (16|M0)              r60.0<1>:d    r14.0<0;1,0>:d    r10.0<1;1,0>:d   {Compacted}
        and (16|M0)   (eq)f1.0   null<1>:d     r17.0<1;1,0>:d    1:w              
        bfn.0x78 (16|M0)         r50.0<1>:ud   r48.0<1;0>:ud     r6.1<0;0>:ud      r6.1<0>:ud       {I@3} // (~s0|~s1)^~s2
        shl (16|M0)              r58.0<1>:d    r60.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r62.0<1>:ud   r58.0<1;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    128:w               {Compacted}
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r63.0<1>:ud   r59.0<1;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r60.0<1>:ud   r60.0<1;1,0>:ud   30:w              
        cmp (16|M0)   (lt)f0.1   null<1>:d     r10.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@4}
        mov (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r68.1<2>:ud   r66.0<1;0>:ud     r60.0<1;0>:ud     r5.4<0>:ud       {I@3}
        add3 (8|M8)              r70.1<2>:ud   r67.0<1;0>:ud     r61.0<1;0>:ud     r5.4<0>:ud       {I@2}
        mov (8|M0)               r68.0<2>:d    r62.0<1;1,0>:d                  
        mov (8|M8)               r70.0<2>:d    r63.0<1;1,0>:d                  
        mov (16|M0)              r64.0<1>:uw   r32.0<2;1,0>:uw                  {$5.dst}
        mov (16|M0)              r65.0<1>:uw   r32.1<2;1,0>:uw                 
        shl (16|M0)              r50.0<1>:d    r38.0<1;1,0>:d    r50.0<1;1,0>:d   {Compacted,$6.dst}
(f1.0)  sel (16|M0)              r47.0<1>:hf   r64.0<1;1,0>:hf   r65.0<1;1,0>:hf  {A@2}
        asr (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    24:w               {Compacted,I@1}
        mov (8|M0)               r54.0<1>:f    r47.0<1;1,0>:hf                  {F@1}
        mov (8|M8)               r55.0<1>:f    r47.8<1;1,0>:hf                 
        mov (16|M0)              r52.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@1}
        mul (16|M0)              r56.0<1>:f    r54.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@1}
// store y[token * k + channel] (two registers of floats = 16 channels)
        send.ugm (16|M0)         null     r68     r56:2   0x0            0x08000584           {A@1,$4} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.1)  goto.b (16|M0)                       L1400                  L696                
L1400:
        join (16|M0)                         L1416                                
L1416:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// Exit: the thread ends.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L1440:
(W)     mov (16|M0)              null<1>:ud    0xB15EEB44:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC02BEEA8:ud                             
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
