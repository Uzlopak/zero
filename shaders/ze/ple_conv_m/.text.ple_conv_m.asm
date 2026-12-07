// ple_conv_m(normed, gated, weights, history, residual, channels, taps, dilation, m): ple_conv over m tokens (the
// verify trunk) without writing the history (ple_accept commits the accepted tokens): residual[t][c] +=
// gated[t][c] + silu(sum over taps). Token t reads row j of E, the history [(taps - 1) * dilation][channels]
// followed by the normed inputs of tokens 0..t-1, at j + t: the values ple_conv would see, in its order, so each
// token's residual is bit-identical. Source of truth (bootstrapped from ../ple_conv_m.cl). SIMD8, the native
// width; one work-item per channel; stateless 64-bit addressing.
// Arguments (inferred from use): normed r4.4-5 (copy r3.2-3), gated r4.6-7 (r3.6-7), weights r5.0-1 (r3.4-5),
// history r5.2-3, residual r5.4-5 (r4.3, r6.2), channels r5.6, taps r5.7, dilation r6.0, m r6.1.
// Per lane: c r7; rows = (taps - 1) * dilation r8.0; t r6.5; sum r31; tap k r6.7 (k + 1 in r6.6); at r8.1.
L0:
// Prologue (compiler boilerplate): the per-thread payload and the arguments, by oword block reads.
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
        sync.nop                             null                             {Compacted,$1.dst}
// c = group id * 128 + local id (r7); lanes with c >= channels leave, and every lane when m == 0.
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        add3 (8|M0)              r7.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        add (8|M0)               r10.0<1>:d    r3.0<0;1,0>:d     r1.0<1;1,0>:uw  
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.0<1;1,0>:ud    r5.6<0;1,0>:ud   {I@2}
(~f0.0) goto (8|M0)                          L2448                  L2448                
L384:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r6.1<0;1,0>:d     0:w              
(f1.1)  goto (8|M0)                          L2448                  L2448                
L416:
// rows (r8.0); the newest tap's weight address weights + (c * taps + taps - 1) * 4 (r15); c * taps (r13);
// 4c (r17 low, r18 high); the exp constants (r6.3, r6.4); t = 0; f0.1 = taps > 1, kept in r32.13.
(W)     add (1|M0)               r3.1<1>:d     r5.7<0;1,0>:d     -1:w              
        add3 (8|M0)              r9.0<1>:d     r10.0<1;0>:d      r4.0<0;0>:d       1:w               {I@6}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r6.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r8.0<1>:d     r3.1<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@3}
        mach (8|M0)              r9.0<1>:d     r9.0<1;1,0>:d     r5.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r3.4<1>:d     r5.0<0;1,0>:d                   
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     -1:w               {Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.7<0;1,0>:ud    0x1:uw             
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r3.5<1>:d     r5.1<0;1,0>:d                   
        addc (8|M0)              r12.0<1>:ud   r11.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r5.14<0;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r3.2<1>:d     r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r3.3<1>:d     r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r3.6<1>:f     r4.6<0;1,0>:f                   
(W)     mov (1|M0)               r3.7<1>:f     r4.7<0;1,0>:f                   
(W)     mov (1|M0)               r4.3<1>:d     r5.4<0;1,0>:d                   
(W)     mov (1|M0)               r6.2<1>:d     r5.5<0;1,0>:d                   
        shl (8|M0)               r17.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r7.0<1;1,0>:ud    30:w              
(W)     mov (1|M0)               r6.3<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r6.4<1>:f     0xBF317200:f                              
(W)     mov (1|M0)               r6.5<1>:d     0:w                              
(W)     mov (1|M0)               r32.13<1>:uw  f0.1<0;1,0>:uw                  
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r3.5<0>:ud       {I@7}
        mach (8|M0)              r13.0<1>:d    r7.0<1;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
L808:
// Token loop. normed + (t * channels + c) * 4 (r26).
(W)     mul (1|M0)               acc0.0<1>:ud  r6.5<0;1,0>:ud    r5.12<0;1,0>:uw  {I@5}
(W)     mach (1|M0)              r20.0<1>:ud   r6.5<0;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn}
// load.ugm.d32: weights[c * taps + taps - 1] (r30).
        send.ugm (8|M0)          r30      r15     null:0  0x0            0x04100580           {A@3,$4} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r32.13<0;1,0>:uw                
        addc (8|M0)              r21.0<1>:ud   r19.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud  r20.0<0;1,0>:ud 
        shl (8|M0)               r23.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r21.0<1>:ud   r21.0<1;1,0>:ud   30:w              
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r25.0<1>:ud   r23.0<1;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r24.0<1>:d    r22.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r26.1<2>:ud   r28.0<1;0>:ud     r24.0<1;0>:ud     r3.3<0>:ud       {I@1}
        mov (8|M0)               r26.0<2>:d    r25.0<1;1,0>:d                  
// load.ugm.d32: the input normed[t][c] (r29); sum = weight * input (r31). taps == 1: no older taps.
        send.ugm (8|M0)          r29      r26     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r31.0<1>:f    r30.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$4.dst}
(~f0.0) goto (8|M0)                          L1768                  L1768                
L1040:
// Tap loop over k < taps - 1: at = k * dilation + t (= rows - (taps - 1 - k) * dilation + t).
(W)     mov (1|M0)               r6.6<1>:d     1:w                              
(W)     mov (1|M0)               r6.7<1>:d     0:w                              
L1072:
(W)     mul (1|M0)               acc0.0<1>:d   r6.7<0;1,0>:d     r6.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r32.0<1>:d    r6.7<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r8.1<1>:d     r32.0<0;1,0>:d    r6.5<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.1<0;1,0>:ud    r8.0<0;1,0>:ud   {I@1}
(f1.0)  goto (8|M0)                          L1312                  L1312                
L1136:
// at >= rows: the tap is input row at - rows, normed + (at - rows) * channels * 4 (r35.2-3).
(W)     add (1|M0)               r8.2<1>:d     r8.1<0;1,0>:d     -r8.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r8.2<0;1,0>:ud    r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r34.0<1>:ud   r8.2<0;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r33.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r8.5<1>:d     r34.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r8.3<1>:d     r33.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.4<1>:ud    r33.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r35.0<1>:ud   r4.4<0;1,0>:ud    r8.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.6<1>:d     r8.5<0;1,0>:d     r8.4<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r38.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r35.2<2>:d    r35.0<0;1,0>:d                   {I@3}
(W)     add3 (1|M0)              r35.3<2>:ud   r38.0<0;0>:ud     r4.5<0;0>:ud      r8.6<0>:ud       {I@2}
        goto (8|M0)                          L1312                  L1472                
L1312:
        join (8|M0)                          L1472                                
L1328:
// at < rows: the tap is history row at, history + at * channels * 4 (r35.2-3).
(W)     mul (1|M0)               acc0.0<1>:ud  r8.1<0;1,0>:ud    r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r37.0<1>:ud   r8.1<0;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r36.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r32.2<1>:d    r37.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r8.7<1>:d     r36.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r32.1<1>:ud   r36.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r39.0<1>:ud   r5.2<0;1,0>:ud    r8.7<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r32.3<1>:d    r32.2<0;1,0>:d    r32.1<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r40.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r35.2<2>:d    r39.0<0;1,0>:d                   {I@3}
(W)     add3 (1|M0)              r35.3<2>:ud   r40.0<0;0>:ud     r5.3<0;0>:ud      r32.3<0>:ud      {I@2}
L1472:
        join (8|M0)                          L1768                                
L1488:
// Plus 4c (r42), and weights + (c * taps + k) * 4 (r51).
        add (8|M0)               r45.0<1>:d    r13.0<1;1,0>:d    r6.7<0;1,0>:d    {Compacted}
        addc (8|M0)              r41.0<1>:ud   r17.0<1;1,0>:ud   r35.2<0;1,0>:ud  {AccWrEn,Compacted,I@4}
        shl (8|M0)               r47.0<1>:d    r45.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r48.0<1>:ud   r47.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r45.0<1>:ud   r45.0<1;1,0>:ud   30:w              
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r42.1<2>:ud   r44.0<1;0>:ud     r18.0<1;0>:ud     r35.3<0>:ud      {I@4}
        mov (8|M0)               r42.0<2>:d    r41.0<1;1,0>:d                  
        add3 (8|M0)              r51.1<2>:ud   r50.0<1;0>:ud     r45.0<1;0>:ud     r3.5<0>:ud       {I@3}
        mov (8|M0)               r51.0<2>:d    r48.0<1;1,0>:d                  
// load.ugm.d32: the tap value (r46) and its weight (r49); sum += weight * tap.
        send.ugm (8|M0)          r46      r42     null:0  0x0            0x04100580           {A@3,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r49      r51     null:0  0x0            0x04100580           {A@1,$7} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     add (1|M0)               r32.4<1>:d    r6.6<0;1,0>:d     1:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r32.4<0;1,0>:ud   r5.7<0;1,0>:ud   {I@1}
        sync.allwr                           ($6,$7)                
        mad (8|M0)               r31.0<1>:f    r31.0<1;0>:f      r46.0<1;0>:f      r49.0<1>:f       {Compacted,F@1}
(~f0.1) goto (8|M0)                          L1768                  L1768                
L1720:
// k += 1; back to the tap loop.
(W)     mov (1|M0)               r6.7<1>:d     r6.6<0;1,0>:d                   
(W)     mov (1|M0)               r6.6<1>:d     r32.4<0;1,0>:d                  
(W)     jmpi                                 L1072                                
L1768:
        join (8|M0)                          L2448                                
L1784:
// gated + (t * channels + c) * 4 (r54) and residual + (t * channels + c) * 4 (r58).
        addc (8|M0)              r53.0<1>:ud   r23.0<1;1,0>:ud   r3.6<0;1,0>:ud   {AccWrEn,Compacted}
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    -1.442695e+00:f               {F@1}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r57.0<1>:ud   r23.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r54.1<2>:ud   r60.0<1;0>:ud     r24.0<1;0>:ud     r3.7<0>:ud       {I@2}
        mov (8|M0)               r54.0<2>:d    r53.0<1;1,0>:d                  
        mov (8|M0)               r61.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// load.ugm.d32: gated[t][c] (r56).
        send.ugm (8|M0)          r56      r54     null:0  0x0            0x04100580           {A@2,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r58.1<2>:ud   r61.0<1;0>:ud     r24.0<1;0>:ud     r6.2<0>:ud       {I@1}
        mov (8|M0)               r58.0<2>:d    r57.0<1;1,0>:d                  
// SiLU: exp(-sum) as 2^(-sum * log2 e) in two parts (exact rounding), then sum / (1 + exp(-sum)) as sum *
// inv(1 + exp(-sum)) with range scaling (r70) for large magnitudes; |sum| > 105 is clamped.
        rndz (8|M0)              r72.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
// load.ugm.d32: residual[t][c] (r62).
        send.ugm (8|M0)          r62      r58     null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        mad (8|M0)               acc0.0<1>:f   -r31.0<1;0>:f     r72.0<1;0>:f      r6.4<0>:f        {Compacted,F@1}
        math.exp (8|M0)          r65.0<1>:f    r72.0<1;1,0>:f                   {$10}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r6.3<0>:f        {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r31.0<1;1,0>:f    105.0:f              
        mul (8|M0)               r64.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r31.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r67.0<1>:f    r64.0<1;1,0>:f                   {@2,$11}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,$10.dst}
(W)     mov (1|M0)               r32.12<1>:hf  0x1:hf                             
        add (8|M0)               r65.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.0)  mov (8|M0)               r65.0<1>:f    1.0:f                              
(W)     mov (1|M0)               r32.5<1>:f    0x4F800000:f                               {Compacted}
(~f0.1) sel (8|M0)               r68.0<1>:f    r65.0<1;1,0>:f    inf:f               {F@2}
// t += 1.
(W)     add (1|M0)               r6.5<1>:d     r6.5<0;1,0>:d     1:w              
        and (8|M0)    (eq)f1.0   r69.0<1>:d    r68.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r68.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r69.0<1;1,0>:d    0:w               {I@2}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r69.0<1;1,0>:ud   0x64000000:ud             
(f0.0)  sel (8|M0)               r39.2<1>:uw   r32.12<0;1,0>:uw  0x0:uw             
(f1.0)  sel (8|M0)               r70.0<1>:f    r32.5<0;1,0>:f    1.0:f              
(f1.1)  sel (8|M0)               r38.2<1>:uw   r32.12<0;1,0>:uw  0x0:uw             
(f0.1)  mov (8|M0)               r70.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f1.1   null<1>:uw    r38.2<1;1,0>:uw   r39.2<1;1,0>:uw  {I@1}
        mul (8|M0)               r71.0<1>:f    r68.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted,F@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.5<0;1,0>:ud    r6.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r71.0<1>:f    r71.0<1;1,0>:f                   {$12}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r71.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r71.0<1>:f    acc0.0<1;1,0>:f   r70.0<1;1,0>:f   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r31.0<1;1,0>:f    r68.0<1;1,0>:f   {I@1}
(f1.0)  mov (8|M0)               r71.0<1>:f    1.0:f                              
        sync.nop                             null                             {Compacted,$8.dst}
// residual + (gated + silu(sum)).
        add (8|M0)               acc0.0<1>:f   r56.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r71.0<1>:f    r62.0<1;1,0>:f    acc0.0<1;1,0>:f  {$9.dst}
// store.ugm.d32: residual[t][c]; loop while t < m.
        send.ugm (8|M0)          null     r58     r71:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (8|M0)                        L2448                  L808                
// Exit: the thread ends.
L2448:
        join (8|M0)                          L2464                                
L2464:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2488:
(W)     mov (16|M0)              null<1>:ud    0x8EF46391:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA279A90F:ud                             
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
