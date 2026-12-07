// hc_up_q6k_m(x, weights, residual, w, norms, mixed, width, xstride, m): hc_up_q6k over m <= 2 tokens (the
// verify trunk). Each row's block is decoded once and multiplied into both tokens' gates with hc_up_q6k's own
// expressions in its order, so each token's results are bit-identical to hc_up_q6k on it alone:
// gate[t][s][c] = dot(Q6_K row s * width + c, x[t]) (one 256-value block per row), then mixed[t][c] = mean over s
// of residual[t][s][c] * norms[t][s] * w[s][c] * sigmoid(gate[t][s][c]).
// SIMD8, the native width: sixteen subgroups per group, four per stream, eight rows each (two per loop step),
// 32 values of every stream per group; the gates meet in SLM (gates[t][s][j], 512 bytes per token).
// Source of truth (bootstrapped from ../hc_up_q6k_m.cl); stateless 64-bit addressing.
// Registers: arguments x r4.0-1, weights r4.2-3, residual r4.4-5, w r4.6-7, norms r5.0-1, mixed r5.2-3,
// width r5.4, xstride r5.5, m r5.6; both tokens' x in r91-r122, r32-r51 and r70-r81 (sixteen float4 per lane);
// the row pair's first index r r60.2; the gates' SLM row of this stream and value r60.4 / r5.7.
L0:
// Prologue (compiler boilerplate): the local ids and the arguments, by oword block reads.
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
(W)     mov (8|M0)               r90.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// Lane ids; stream = subgroup >> 2; c0 = group * 32; the subgroup's first value 8 * (subgroup % 4); the addresses
// of x[h * 128 + p * 32 + 4 * lane] for token 0 and the same at x + (m > 1) * xstride (token 1, or token 0
// again when m == 1).
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     and (1|M0)               r2.0<1>:ud    sr0.0<0;1,0>:ud   16383:w               {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (1|M0)    (gt)f0.0   r2.1<1>:ud    r5.6<0;1,0>:ud    0x1:uw              {A@1}
        mov (8|M0)               r7.0<1>:w     0x76543210:v                              
(W)     asr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    1:w               {I@3}
        shl (8|M0)               r8.0<1>:d     r7.0<1;1,0>:w     2:w               {I@2}
(W)     and (1|M0)               r3.0<1>:d     r5.5<0;1,0>:d     r2.1<0;1,0>:d    {$1.dst}
        shl (8|M0)               r10.0<1>:d    r7.0<1;1,0>:w     4:w              
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r3.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.3<1>:d     -64:w                              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r4.0<0;1,0>:ud    r10.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     and (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:ud    63:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r9.0<0;1,0>:ud    r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@6}
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r2.2<0;0>:ud      r2.3<0;0>:ud      r2.1<0>:ud       {I@3} // s0&s1|s2
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r4.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r3.3<1>:d     -8:w                              
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r17.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     and (1|M0)               r3.1<1>:ud    r2.0<0;1,0>:ud    7:w              
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     asr (1|M0)               r3.2<1>:ud    r2.0<0;1,0>:ud    1:w              
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r23.0<1>:ud   r21.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r3.2<0;0>:ud      r3.3<0;0>:ud      r3.1<0>:ud       {I@3} // s0&s1|s2
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r25.0<1>:ud   r4.0<0;1,0>:ud    0x100:ud              {AccWrEn}
(W)     shr (1|M0)               r5.7<1>:ud    r90.8<0;1,0>:ub   2:w              
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r27.0<1>:ud   r25.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     mul (1|M0)               r6.2<1>:d     r2.0<0;1,0>:d     128:w               {Compacted}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r29.0<1>:ud   r9.0<0;1,0>:ud    0x100:ud              {AccWrEn}
        shr (8|M0)               r61.0<1>:ud   r7.0<1;1,0>:w     2:w              
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r29.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     shr (1|M0)               r7.5<1>:ud    r3.0<0;1,0>:ud    30:w              
        mov (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r32.0<1>:ud   r4.0<0;1,0>:ud    0x180:ud              {AccWrEn}
        shr (8|M0)               r68.0<1>:ud   r8.0<1;1,0>:ud    30:w              
(W)     mov (1|M0)               r33.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r32.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.2<1>:ud    r18.0<0;1,0>:ud   r4.1<0;1,0>:ud  
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r35.0<1>:ud   r9.0<0;1,0>:ud    0x180:ud              {AccWrEn}
(W)     add (1|M0)               r3.3<1>:ud    r26.0<0;1,0>:ud   r4.1<0;1,0>:ud  
(W)     mov (1|M0)               r36.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r25.0<1>:ud   r35.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.4<1>:ud    r33.0<0;1,0>:ud   r4.1<0;1,0>:ud  
        mov (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r38.0<1>:ud   r4.0<0;1,0>:ud    0x200:ud              {AccWrEn}
        add (8|M0)               r72.1<2>:ud   r14.0<1;1,0>:ud   r4.1<0;1,0>:ud  
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r29.0<1>:ud   r38.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.5<1>:ud    r39.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r41.0<1>:ud   r9.0<0;1,0>:ud    0x200:ud              {AccWrEn}
        add (8|M0)               r76.1<2>:ud   r20.0<1;1,0>:ud   r3.2<0;1,0>:ud  
(W)     mov (1|M0)               r42.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r32.0<1>:ud   r41.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        add (8|M0)               r78.1<2>:ud   r28.0<1;1,0>:ud   r3.3<0;1,0>:ud  
        mov (8|M0)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r44.0<1>:ud   r4.0<0;1,0>:ud    0x280:ud              {AccWrEn}
        add (8|M0)               r82.1<2>:ud   r34.0<1;1,0>:ud   r3.4<0;1,0>:ud  
(W)     mov (1|M0)               r45.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r35.0<1>:ud   r44.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.6<1>:ud    r45.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r47.0<1>:ud   r9.0<0;1,0>:ud    0x280:ud              {AccWrEn}
        mov (8|M0)               r72.0<2>:d    r12.0<1;1,0>:d                  
(W)     mov (1|M0)               r48.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r38.0<1>:ud   r47.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r76.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r49.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r50.0<1>:ud   r4.0<0;1,0>:ud    0x300:ud              {AccWrEn}
        mov (8|M0)               r78.0<2>:d    r27.0<1;1,0>:d                  
(W)     mov (1|M0)               r51.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r41.0<1>:ud   r50.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.7<1>:ud    r51.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r53.0<1>:ud   r9.0<0;1,0>:ud    0x300:ud              {AccWrEn}
        mov (8|M0)               r82.0<2>:d    r21.0<1;1,0>:d                  
(W)     mov (1|M0)               r54.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r44.0<1>:ud   r53.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        add (8|M0)               r86.1<2>:ud   r46.0<1;1,0>:ud   r3.6<0;1,0>:ud  
        mov (8|M0)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r55.0<1>:ud   r4.0<0;1,0>:ud    0x380:ud              {AccWrEn}
        mov (8|M0)               r86.0<2>:d    r35.0<1;1,0>:d                  
(W)     mov (1|M0)               r56.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r50.0<1>:ud   r55.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
// load.ugm.d32x4 (sixteen): xs[t][h * 4 + p], both tokens' x, loaded once for every row.
        send.ugm (8|M0)          r119     r72     null:0  0x0            0x04403580           {$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r53.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r57.0<1>:ud   r9.0<0;1,0>:ud    0x380:ud              {AccWrEn}
        send.ugm (8|M0)          r111     r76     null:0  0x0            0x04403580           {$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r58.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r59.0<1>:ud   r57.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        send.ugm (8|M0)          r103     r78     null:0  0x0            0x04403580           {$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.8<0;1,0>:uw  
(W)     mach (1|M0)              r10.0<1>:d    r5.7<0;1,0>:d     r5.4<0;1,0>:d   
(W)     addc (1|M0)              r55.0<1>:ud   r6.0<0;1,0>:ud    r6.2<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r6.2<1>:ud    r11.0<0;0>:ud     r7.5<0;0>:ud      r4.1<0>:ud      
(W)     mov (1|M0)               r62.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r55.0<0;1,0>:ud   r61.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r7.4<1>:ud    r62.0<0;1,0>:ud   r6.1<0;1,0>:ud   {I@2}
(W)     add (1|M0)               r6.3<1>:ud    r22.0<0;1,0>:ud   r6.2<0;1,0>:ud  
        add (8|M0)               r63.0<1>:ud   acc0.0<1;1,0>:ud  r7.4<0;1,0>:ud   {I@2}
        addc (8|M0)              r13.0<1>:ud   r9.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r6.4<1>:ud    r30.0<0;1,0>:ud   r6.2<0;1,0>:ud  
        mov (8|M0)               r57.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r9.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r6.5<1>:ud    r36.0<0;1,0>:ud   r6.2<0;1,0>:ud  
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r65.0<1>:ud   r9.0<1;1,0>:ud    0x6:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r6.6<1>:ud    r42.0<0;1,0>:ud   r6.2<0;1,0>:ud  
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r67.0<1>:ud   r9.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r6.7<1>:ud    r48.0<0;1,0>:ud   r6.2<0;1,0>:ud  
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r61.0<1>:ud   r9.0<1;1,0>:ud    0xE:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r3.0<1>:ud    r54.0<0;1,0>:ud   r6.2<0;1,0>:ud   {Compacted}
(W)     add (1|M0)               r3.1<1>:ud    r58.0<0;1,0>:ud   r6.2<0;1,0>:ud  
        mov (8|M0)               r69.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<1;1,0>:ud    0xA:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r7.5<1>:ud    r56.0<0;1,0>:ud   r4.1<0;1,0>:ud  
        add3 (8|M0)              r70.0<1>:ud   r16.0<1;0>:ud     r6.2<0;0>:ud      r68.0<1>:ud     
        add3 (8|M0)              r8.0<1>:ud    r24.0<1;0>:ud     r6.3<0;0>:ud      r68.0<1>:ud     
        add3 (8|M0)              r22.0<1>:ud   r31.0<1;0>:ud     r6.4<0;0>:ud      r68.0<1>:ud     
        add3 (8|M0)              r30.0<1>:ud   r37.0<1;0>:ud     r6.5<0;0>:ud      r68.0<1>:ud     
        add3 (8|M0)              r36.0<1>:ud   r43.0<1;0>:ud     r6.6<0;0>:ud      r68.0<1>:ud     
        add3 (8|M0)              r42.0<1>:ud   r49.0<1;0>:ud     r6.7<0;0>:ud      r68.0<1>:ud     
        add3 (8|M0)              r18.0<1>:ud   r60.0<1;0>:ud     r3.1<0;0>:ud      r68.0<1>:ud      {I@7}
        add3 (8|M0)              r16.0<1>:ud   r47.0<1;0>:ud     r3.0<0;0>:ud      r68.0<1>:ud     
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r9.0<1;1,0>:ud    0xC:ud              {AccWrEn,Compacted}
        mov (8|M0)               r74.1<2>:ud   r70.0<1;1,0>:ud                  {I@7}
        mov (8|M0)               r80.1<2>:ud   r22.0<1;1,0>:ud                  {I@7}
        mov (8|M0)               r84.1<2>:ud   r30.0<1;1,0>:ud                  {I@7}
        mov (8|M0)               r48.1<2>:ud   r8.0<1;1,0>:ud                  
        mov (8|M0)               r88.1<2>:ud   r42.0<1;1,0>:ud                  {I@7}
(W)     shl (1|M0)               r60.6<1>:d    r90.8<0;1,0>:ub   3:w              
(W)     shl (1|M0)               r68.6<1>:d    r90.1<0;1,0>:d    5:w              
        mov (8|M0)               r20.1<2>:ud   r16.0<1;1,0>:ud                  {I@7}
        mov (8|M0)               r74.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r70.1<2>:ud   r36.0<1;1,0>:ud                 
        mov (8|M0)               r80.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r84.0<2>:d    r25.0<1;1,0>:d                  
        add (8|M0)               r30.1<2>:ud   r53.0<1;1,0>:ud   r7.5<0;1,0>:ud  
        mov (8|M0)               r48.0<2>:d    r23.0<1;1,0>:d                  
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r88.0<2>:d    r38.0<1;1,0>:d                  
        mov (8|M0)               r20.0<2>:d    r44.0<1;1,0>:d                  
        add (8|M0)               r14.1<2>:ud   r40.0<1;1,0>:ud   r3.5<0;1,0>:ud  
        mov (8|M0)               r70.0<2>:d    r32.0<1;1,0>:d                  
        mov (8|M0)               r30.0<2>:d    r50.0<1;1,0>:d                  
        add (8|M0)               r22.1<2>:ud   r52.0<1;1,0>:ud   r3.7<0;1,0>:ud  
        mov (8|M0)               r14.0<2>:d    r29.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r41.0<1;1,0>:d                  
        mov (8|M0)               r28.1<2>:ud   r18.0<1;1,0>:ud                 
        mov (8|M0)               r28.0<2>:d    r59.0<1;1,0>:d                  
        send.ugm (8|M0)          r95      r82     null:0  0x0            0x04403580           {$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r115     r74     null:0  0x0            0x04403580           {$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r99      r80     null:0  0x0            0x04403580           {$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r91      r84     null:0  0x0            0x04403580           {$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r107     r48     null:0  0x0            0x04403580           {$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r36      r30     null:0  0x0            0x04403580           {A@6,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r40      r20     null:0  0x0            0x04403580           {A@3,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r44      r22     null:0  0x0            0x04403580           {$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r32      r28     null:0  0x0            0x04403580           {A@1,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r74      r70     null:0  0x0            0x04403580           {$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r78      r14     null:0  0x0            0x04403580           {$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r48      r88     null:0  0x0            0x04403580           {$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r70      r86     null:0  0x0            0x04403580           {$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Loop set-up: flags m > 1, m == 0 and lane 0; the constants; r = 0.
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.6<0;1,0>:ud    0x1:uw             
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.6<0;1,0>:d     0:w              
        cmp (8|M0)    (eq)f0.1   null<1>:w     r7.0<1;1,0>:w     0:w              
(W)     shl (1|M0)               r60.4<1>:d    r5.7<0;1,0>:d     7:w              
(W)     mov (1|M0)               r60.7<1>:d    24:w                              
(W)     mov (1|M0)               r60.1<1>:d    48:w                              
(W)     mov (1|M0)               r60.0<1>:d    15:w                              
(W)     mov (1|M0)               r60.3<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r60.2<1>:d    0:w                              
(W)     mov (1|M0)               r68.0<2>:f    r55.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r68.1<2>:d    r7.4<0;1,0>:d                   
(W)     mov (1|M0)               r68.3<1>:d    r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r68.2<1>:d    r4.3<0;1,0>:d                   
(W)     and (1|M0)               r68.5<1>:d    r60.6<0;1,0>:d    24:w              
(W)     add (1|M0)               r68.4<1>:d    r10.0<0;1,0>:d    r68.6<0;1,0>:d  
        add (8|M0)               r58.1<2>:ud   r69.0<1;1,0>:ud   r63.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r82.1<2>:ud   r66.0<1;1,0>:ud   r63.0<1;1,0>:ud  {Compacted,$6.src}
        add (8|M0)               r84.1<2>:ud   r64.0<1;1,0>:ud   r63.0<1;1,0>:ud  {Compacted,$9.src}
        mov (8|M0)               r88.0<2>:d    r9.0<1;1,0>:d                    {$1.src}
        add (8|M0)               r86.1<2>:ud   r57.0<1;1,0>:ud   r63.0<1;1,0>:ud  {Compacted,$2.src}
        add (8|M0)               r54.1<2>:ud   r8.0<1;1,0>:ud    r63.0<1;1,0>:ud  {Compacted,F@1}
        mov (8|M0)               r58.0<2>:d    r61.0<1;1,0>:d                  
        mov (8|M0)               r82.0<2>:d    r65.0<1;1,0>:d                  
        mov (8|M0)               r84.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r88.1<2>:d    r63.0<1;1,0>:d                  
        mov (8|M0)               r86.0<2>:d    r13.0<1;1,0>:d                  
        add (8|M0)               r56.1<2>:ud   r24.0<1;1,0>:ud   r63.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r54.0<2>:d    r26.0<1;1,0>:d                  
        add (8|M0)               r64.1<2>:ud   r62.0<1;1,0>:ud   r63.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r56.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r64.0<2>:d    r67.0<1;1,0>:d                  
// Per pair of rows, the first: row = stream * width + c0 + first + r; block = weights + row * 212.
L3040:
        sync.nop                             null                             {Compacted,$7.src}
(W)     add3 (1|M0)              r2.0<1>:d     r68.4<0;0>:d      r68.5<0;0>:d      r60.2<0>:d       {$6.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xD4:uw              {I@1}
(W)     mach (1|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    0xD4:ud              {AccWrEn,$3.src}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    r68.3<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$4.src}
(W)     addc (1|M0)              r10.0<1>:ud   r3.0<0;1,0>:ud    0xD0:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r3.1<1>:ud    r9.0<0;0>:ud      r8.0<0;0>:ud      r68.2<0>:ud      {I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r3.0<0;1,0>:ud    0x80:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$0.src}
(W)     addc (1|M0)              r2.0<1>:ud    r3.0<0;1,0>:ud    0xC0:ud              {AccWrEn}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@4}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r10.1<2>:ud   r7.0<0;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,F@2}
// load.ugm.d16u32: d (half) at 208. load.ugm.d32x4t: the 16 int8 scales at 192, the same for every lane.
(W)     send.ugm (1|M0)          r14      r12     null:0  0x0            0x04100B80           {$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0210B580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r2.2<2>:d     r3.0<0;1,0>:d                   
(W)     mov (1|M0)               r2.3<2>:d     r3.1<0;1,0>:d                   
(W)     mov (1|M0)               r2.4<2>:d     r13.0<0;1,0>:d                  
(W)     add (1|M0)               r2.5<2>:ud    r15.0<0;1,0>:ud   r3.1<0;1,0>:ud  
(W)     mov (2|M0)               r8.0<1>:ud    r2.2<1;1,0>:ud                   {I@3}
(W)     mov (2|M0)               r9.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
        sync.allrd                           ($11,$14)                
// load.ugm.d32x32t: the 128 nibble bytes, r28-r31: lane l takes word 8i + l of r28 + i (i = 0..3: half i >> 1,
// part i & 1), bytes 4l..4l+3 for values 32 * part + 4l.. (low nibbles) and 32 * (part + 2) + 4l.. (high).
// load.ugm.d32x16t: the 64 high-bit bytes as sixteen words, r52-r53: lane l takes word l of each (half 0, then
// half 1), bits 2p of byte i for value 4l + i + 32p of the half. Each row of the two loads is one contiguous
// 32-byte read.
(W)     send.ugm (1|M0)          r28      r8      null:0  0x0            0x0240E580           {A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r52      r9      null:0  0x0            0x0220D580           {A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r6.0<1>:hf    r14.0<0;1,0>:hf                  {$8.dst}
// store.ugm.d32x4t: the 16 scale bytes to the thread's private copy (r68), from which each lane picks its
// sub-blocks' scales by byte index (load.ugm.d8u32 below, from cache): the compiler's lowering of the per-lane
// byte selection. m == 0 skips the row.
(W)     send.ugm (1|M0)          null     r68     r12:1   0x0            0x020EB584           {$9} // wr:1+1, rd:0; store.ugm.d32x4t.a64.wb.wb
(f1.0)  goto (8|M0)                          L7576                  L7576                
// Per lane: the four nibbles and their two high bits joined (bfn s0 & 15 | s1), minus 32, converted; each
// sub-block's scale byte h * 8 + 2p + lane / 4 (load.ugm.d8u32), times d; dot with each token's xs folded into
// its sum (mad), token 0 and token 1 side by side.
L3512:
        shr (8|M0)               r15.0<1>:ud   r52.0<1;1,0>:ud   20:w               {$4.dst}
        shr (8|M0)               acc0.0<1>:ud  r28.0<1;1,0>:ud   24:w               {$3.dst}
        shr (8|M0)               r14.0<1>:ud   r52.0<1;1,0>:ud   12:w               {F@1}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    48:w               {Compacted,I@3}
        send.ugm (8|M0)          r16      r88     null:0  0x0            0x04180980           {$10} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               acc2.0<1>:ud  r28.0<1;1,0>:ud   16:w              
        shr (8|M0)               r13.0<1>:ud   r52.0<1;1,0>:ud   4:w              
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   acc0.0<1;0>:ud    r60.0<0;0>:ud     r15.0<1>:ud      {I@4} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r28.0<1;1,0>:ud   8:w              
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   acc2.0<1;0>:ud    r60.0<0;0>:ud     r14.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    -32:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc0.0<1;0>:ud    r60.0<0;0>:ud     r13.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r7.0<1>:f     r15.0<1;1,0>:d                   {Compacted,I@3}
        shl (8|M0)               r12.0<1>:d    r52.0<1;1,0>:d    4:w               {Compacted,$9.src}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r3.0<1>:f     r14.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r118.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$7.dst}
        shr (8|M0)               r11.0<1>:ud   r28.0<1;1,0>:ud   28:w              
        shr (8|M0)               r25.0<1>:ud   r52.0<1;1,0>:ud   24:w              
        shr (8|M0)               r15.0<1>:ud   r52.0<1;1,0>:ud   16:w              
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@5}
        mov (8|M0)               r2.0<1>:f     r13.0<1;1,0>:d                   {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r121.0<1;0>:f     r3.0<1>:f        {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r117.0<1;0>:f     r3.0<1>:f       
        send.ugm (8|M0)          r3       r86     null:0  0x0            0x04180980           {A@1,$11} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               acc2.0<1>:ud  r28.0<1;1,0>:ud   20:w              
        mov (8|M0)               r17.0<1>:f    r16.0<4;1,0>:b                   {$10.dst}
        shr (8|M0)               r14.0<1>:ud   r52.0<1;1,0>:ud   8:w              
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r28.0<1;0>:ud     r60.0<0;0>:ud     r12.0<1>:ud      {I@4} // s0&s1|s2
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r116.0<1;0>:f     r2.0<1>:f       
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r120.0<1;0>:f     r2.0<1>:f       
        bfn.0xEA (8|M0)          r2.0<1>:ud    r11.0<1;0>:ud     r25.0<1;0>:ud     r60.1<0>:ud      {F@1} // s0|s1&s2
        shr (8|M0)               r9.0<1>:ud    r28.0<1;1,0>:ud   12:w              
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   acc2.0<1;0>:ud    r60.0<0;0>:ud     r15.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@5}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     -32:w               {Compacted,I@5}
        shr (8|M0)               acc2.0<1>:ud  r28.0<1;1,0>:ud   4:w              
(W)     mov (1|M0)               r5.7<1>:f     r6.0<0;1,0>:hf                  
        and (8|M0)               r20.0<1>:d    r52.0<1;1,0>:d    48:w               {Compacted,$12.src}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      r60.0<0;0>:ud     r14.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mov (8|M0)               r19.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@6}
        mov (8|M0)               r10.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@5}
        mul (8|M0)               r18.0<1>:f    r5.7<0;1,0>:f     r17.0<1;1,0>:f   {Compacted,F@3}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   acc2.0<1;0>:ud    r60.0<0;0>:ud     r20.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r9.0<1>:f     r15.0<1;1,0>:d                   {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r119.0<1;0>:f     r19.0<1>:f       {F@4}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc2.0<1>:f   r106.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,A@2}
        mul (8|M0)               acc3.0<1>:f   r102.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r115.0<1;0>:f     r19.0<1>:f      
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r8.0<1>:f     r14.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   r60.3<0;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r101.0<1;0>:f     r9.0<1>:f        {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r105.0<1;0>:f     r9.0<1>:f       
        mov (8|M0)               r7.0<1>:f     r3.0<4;1,0>:b                    {$11.dst}
        mov (8|M0)               r16.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r100.0<1;0>:f     r8.0<1>:f        {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r104.0<1;0>:f     r8.0<1>:f       
        shr (8|M0)               r10.0<1>:ud   r52.0<1;1,0>:ud   22:w              
        mad (8|M0)               acc1.0<1>:f   r60.3<0;0>:f      acc1.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r99.0<1;0>:f      r16.0<1>:f       {F@4}
        mul (8|M0)               r12.0<1>:f    r5.7<0;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r103.0<1;0>:f     r16.0<1>:f      
        shr (8|M0)               r23.0<1>:ud   r29.0<1;1,0>:ud   24:w               {$13.src}
        shr (8|M0)               r8.0<1>:ud    r52.0<1;1,0>:ud   14:w               {F@5}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r12.0<1>:f       {F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r12.0<1>:f      
        send.ugm (8|M0)          r12      r84     null:0  0x0            0x04180980           {A@1,$12} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   16:w              
        shr (8|M0)               r9.0<1>:ud    r52.0<1;1,0>:ud   6:w              
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r10.0<1>:ud   r23.0<1;0>:ud     r60.0<0;0>:ud     r10.0<1>:ud      {I@4} // s0&s1|s2
        shr (8|M0)               r15.0<1>:ud   r29.0<1;1,0>:ud   8:w              
        shl (8|M0)               r22.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc2.0<1;0>:ud    r60.0<0;0>:ud     r8.0<1>:ud       {I@5} // s0&s1|s2
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,I@5}
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r15.0<1;0>:ud     r60.0<0;0>:ud     r9.0<1>:ud       {I@4} // s0&s1|s2
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted,I@4}
        mov (8|M0)               r2.0<1>:f     r10.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (8|M0)          r22.0<1>:ud   r29.0<1;0>:ud     r60.0<0;0>:ud     r22.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     -32:w               {Compacted,I@3}
        mov (8|M0)               r15.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc2.0<1>:f   r114.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@2}
        add (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r113.0<1;0>:f     r15.0<1>:f       {F@3}
        mov (8|M0)               r13.0<1>:f    r12.0<4;1,0>:b                   {$12.dst}
        mov (8|M0)               r19.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r112.0<1;0>:f     r20.0<1>:f       {F@4}
        shr (8|M0)               r27.0<1>:ud   r52.0<1;1,0>:ud   18:w              
        shr (8|M0)               r7.0<1>:ud    r29.0<1;1,0>:ud   28:w              
        mul (8|M0)               acc3.0<1>:f   r110.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$10.dst}
        shr (8|M0)               r21.0<1>:ud   r52.0<1;1,0>:ud   26:w              
        mul (8|M0)               r16.0<1>:f    r5.7<0;1,0>:f     r13.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r111.0<1;0>:f     r19.0<1>:f       {F@4}
        send.ugm (8|M0)          r12      r82     null:0  0x0            0x04180980           {$13} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               r3.0<1>:ud    r29.0<1;1,0>:ud   20:w              
        shr (8|M0)               r10.0<1>:ud   r52.0<1;1,0>:ud   10:w              
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    48:w               {Compacted,I@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r109.0<1;0>:f     r15.0<1>:f      
        bfn.0xEA (8|M0)          r2.0<1>:ud    r7.0<1;0>:ud      r21.0<1;0>:ud     r60.1<0>:ud      {A@4} // s0|s1&s2
        shr (8|M0)               r17.0<1>:ud   r29.0<1;1,0>:ud   12:w              
        shr (8|M0)               r8.0<1>:ud    r52.0<1;1,0>:ud   2:w              
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r27.0<1>:ud   r3.0<1;0>:ud      r60.0<0;0>:ud     r27.0<1>:ud      {I@5} // s0&s1|s2
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r108.0<1;0>:f     r20.0<1>:f      
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     -32:w               {Compacted,I@5}
        shr (8|M0)               r11.0<1>:ud   r29.0<1;1,0>:ud   4:w              
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r10.0<1>:ud   r17.0<1;0>:ud     r60.0<0;0>:ud     r10.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r107.0<1;0>:f     r19.0<1>:f      
        mov (8|M0)               r3.0<1>:f     r2.0<1;1,0>:d                    {Compacted,I@5}
        mad (8|M0)               r24.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f       {F@6}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r11.0<1;0>:ud     r60.0<0;0>:ud     r8.0<1>:ud       {I@3} // s0&s1|s2
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r16.0<1>:f      
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc2.0<1>:f   r98.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@3}
        mov (8|M0)               r16.0<1>:f    r27.0<1;1,0>:d                   {Compacted,I@3}
        mul (8|M0)               acc3.0<1>:f   r94.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted,I@2}
        mov (8|M0)               r11.0<1>:f    r10.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r97.0<1;0>:f      r16.0<1>:f       {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r93.0<1;0>:f      r16.0<1>:f      
        mov (8|M0)               r13.0<1>:f    r12.0<4;1,0>:b                   {$13.dst}
        mov (8|M0)               r15.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r96.0<1;0>:f      r11.0<1>:f       {F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r92.0<1;0>:f      r11.0<1>:f      
        mul (8|M0)               r14.0<1>:f    r5.7<0;1,0>:f     r13.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r95.0<1;0>:f      r15.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r91.0<1;0>:f      r15.0<1>:f      
        shr (8|M0)               r15.0<1>:ud   r53.0<1;1,0>:ud   20:w               {F@1}
        shr (8|M0)               r22.0<1>:ud   r30.0<1;1,0>:ud   24:w              
        shr (8|M0)               r11.0<1>:ud   r53.0<1;1,0>:ud   12:w              
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    48:w               {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r14.0<1>:f      
        send.ugm (8|M0)          r8       r64     null:0  0x0            0x04180980           {$14} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               r2.0<1>:ud    r30.0<1;1,0>:ud   16:w              
        shr (8|M0)               r3.0<1>:ud    r53.0<1;1,0>:ud   4:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   r22.0<1;0>:ud     r60.0<0;0>:ud     r15.0<1>:ud      {I@4} // s0&s1|s2
        shl (8|M0)               r23.0<1>:d    r53.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               r21.0<1>:ud   r30.0<1;1,0>:ud   8:w              
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r2.0<1;0>:ud      r60.0<0;0>:ud     r11.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    -32:w               {Compacted,I@5}
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r21.0<1;0>:ud     r60.0<0;0>:ud     r3.0<1>:ud       {I@4} // s0&s1|s2
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r2.0<1>:f     r15.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (8|M0)          r23.0<1>:ud   r30.0<1;0>:ud     r60.0<0;0>:ud     r23.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     -32:w               {Compacted,I@3}
        mov (8|M0)               r20.0<1>:f    r11.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc3.0<1>:f   r81.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@2}
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (8|M0)               r19.0<1>:f    r3.0<1;1,0>:d                    {Compacted,I@2}
        mul (8|M0)               acc0.0<1>:f   r77.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r80.0<1;0>:f      r20.0<1>:f       {F@4}
        mov (8|M0)               r9.0<1>:f     r8.0<4;1,0>:b                    {$14.dst}
        mov (8|M0)               r16.0<1>:f    r23.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r20.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r79.0<1;0>:f      r19.0<1>:f       {F@6}
        mad (8|M0)               acc2.0<1>:f   r24.0<1;0>:f      acc2.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r19.0<1>:f      
        mul (8|M0)               r14.0<1>:f    r5.7<0;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r78.0<1;0>:f      r16.0<1>:f       {F@6}
        send.ugm (8|M0)          r8       r56     null:0  0x0            0x04180B80           {$15} // wr:2+0, rd:1; load.ugm.d16u32.a64.ca.ca
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r16.0<1>:f      
        shr (8|M0)               r27.0<1>:ud   r53.0<1;1,0>:ud   24:w              
        shr (8|M0)               r15.0<1>:ud   r53.0<1;1,0>:ud   16:w              
        shr (8|M0)               r13.0<1>:ud   r30.0<1;1,0>:ud   28:w              
        mad (8|M0)               r3.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r14.0<1>:f       {F@3}
        send.ugm (8|M0)          r10      r54     null:0  0x0            0x04180980           {$0} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               acc0.0<1>:ud  r30.0<1;1,0>:ud   20:w               {A@1}
        shr (8|M0)               r11.0<1>:ud   r53.0<1;1,0>:ud   8:w              
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r13.0<1;0>:ud     r27.0<1;0>:ud     r60.1<0>:ud      {I@4} // s0|s1&s2
        shr (8|M0)               r17.0<1>:ud   r30.0<1;1,0>:ud   12:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   acc0.0<1;0>:ud    r60.0<0;0>:ud     r15.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     -32:w               {Compacted,I@4}
        shr (8|M0)               acc0.0<1>:ud  r30.0<1;1,0>:ud   4:w              
        and (8|M0)               r21.0<1>:d    r53.0<1;1,0>:d    48:w               {Compacted}
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r17.0<1;0>:ud     r60.0<0;0>:ud     r11.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (8|M0)               r17.0<1>:f    r2.0<1;1,0>:d                    {Compacted,A@2}
        mad (8|M0)               r24.0<1>:f    acc2.0<1;0>:f     acc3.0<1;0>:f     r14.0<1>:f      
        bfn.0xF8 (8|M0)          r21.0<1>:ud   acc0.0<1;0>:ud    r60.0<0;0>:ud     r21.0<1>:ud      // s0&s1|s2
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r13.0<1>:f    r15.0<1;1,0>:d                   {Compacted,I@3}
        mov (8|M0)               r9.0<1>:w     r8.0<2;1,0>:w                    {$15.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,A@3}
        mul (8|M0)               acc1.0<1>:f   r43.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r12.0<1>:f    r11.0<1;1,0>:d                   {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r13.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r13.0<1>:f      
        mov (8|M0)               r14.0<1>:f    r10.0<4;1,0>:b                   {$0.dst}
        mov (8|M0)               r7.0<1>:f     r21.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r45.0<1;0>:f      r12.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r12.0<1>:f      
        mul (8|M0)               r16.0<1>:f    r5.7<0;1,0>:f     r14.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r7.0<1>:f        {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r7.0<1>:f       
        shr (8|M0)               r7.0<1>:ud    r53.0<1;1,0>:ud   22:w               {F@1}
        shr (8|M0)               acc2.0<1>:ud  r31.0<1;1,0>:ud   24:w              
        shr (8|M0)               r12.0<1>:ud   r53.0<1;1,0>:ud   14:w              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     48:w               {Compacted,I@3}
        shr (8|M0)               r2.0<1>:ud    r31.0<1;1,0>:ud   16:w              
        shr (8|M0)               r13.0<1>:ud   r53.0<1;1,0>:ud   6:w              
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r7.0<1>:ud    acc2.0<1;0>:ud    r60.0<0;0>:ud     r7.0<1>:ud       {I@4} // s0&s1|s2
        shr (8|M0)               acc2.0<1>:ud  r31.0<1;1,0>:ud   8:w              
        mad (8|M0)               acc0.0<1>:f   r24.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r2.0<1;0>:ud      r60.0<0;0>:ud     r12.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     -32:w               {Compacted,I@4}
        shl (8|M0)               r24.0<1>:d    r53.0<1;1,0>:d    2:w               {Compacted,F@1}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r60.0<0;0>:ud     r13.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r2.0<1>:f     r7.0<1;1,0>:d                    {Compacted,I@4}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@3}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r15.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@2}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r31.0<1;0>:ud     r60.0<0;0>:ud     r24.0<1>:ud      {I@2} // s0&s1|s2
        mad (8|M0)               acc1.0<1>:f   r3.0<1;0>:f       acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mov (8|M0)               r3.0<4>:ub    r9.0<2;1,0>:ub                   {F@1}
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (8|M0)               r21.0<1>:f    r13.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r15.0<1>:f      
        mov (8|M0)               r16.0<1>:f    r3.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r20.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r71.0<1;0>:f      r21.0<1>:f       {F@4}
        shr (8|M0)               r27.0<1>:ud   r53.0<1;1,0>:ud   18:w              
        shr (8|M0)               r14.0<1>:ud   r31.0<1;1,0>:ud   28:w              
        mul (8|M0)               acc3.0<1>:f   r51.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$1.dst}
        shr (8|M0)               r22.0<1>:ud   r53.0<1;1,0>:ud   26:w              
        mul (8|M0)               r17.0<1>:f    r5.7<0;1,0>:f     r16.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r20.0<1>:f       {F@4}
        send.ugm (8|M0)          r3       r58     null:0  0x0            0x04180980           {$1} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               r10.0<1>:ud   r31.0<1;1,0>:ud   20:w              
        shr (8|M0)               r7.0<1>:ud    r53.0<1;1,0>:ud   10:w              
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    48:w               {Compacted,I@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r50.0<1;0>:f      r15.0<1>:f      
        bfn.0xEA (8|M0)          r2.0<1>:ud    r14.0<1;0>:ud     r22.0<1;0>:ud     r60.1<0>:ud      {A@4} // s0|s1&s2
        shr (8|M0)               r18.0<1>:ud   r31.0<1;1,0>:ud   12:w              
        shr (8|M0)               r12.0<1>:ud   r53.0<1;1,0>:ud   2:w              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r27.0<1>:ud   r10.0<1;0>:ud     r60.0<0;0>:ud     r27.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     -32:w               {Compacted,I@5}
        shr (8|M0)               r8.0<1>:ud    r31.0<1;1,0>:ud   4:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r49.0<1;0>:f      r21.0<1>:f      
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r7.0<1>:ud    r18.0<1;0>:ud     r60.0<0;0>:ud     r7.0<1>:ud       {I@5} // s0&s1|s2
        add (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (8|M0)               r10.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r17.0<1>:f       {F@5}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r48.0<1;0>:f      r20.0<1>:f      
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r8.0<1;0>:ud      r60.0<0;0>:ud     r12.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     -32:w               {Compacted,I@3}
        mov (8|M0)               r16.0<1>:f    r27.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   r39.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r17.0<1>:f      
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (8|M0)               r8.0<1>:f     r7.0<1;1,0>:d                    {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r16.0<1>:f       {F@4}
        mov (8|M0)               r9.0<1>:f     r3.0<4;1,0>:b                    {$1.dst}
        mov (8|M0)               r15.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r37.0<1;0>:f      r8.0<1>:f        {F@4}
        mul (8|M0)               r11.0<1>:f    r5.7<0;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r36.0<1;0>:f      r15.0<1>:f       {F@3}
(W)     mov (8|M0)               r2.0<1>:f     0.0:f                               {Compacted}
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               r2.0<1>:f     acc0.0<1;0>:f     acc2.0<1;0>:f     r11.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r16.0<1>:f      
// sub_group_reduce_add of token 0's sum (halved in place); lane 0 stores it.
(W)     mov (4|M0)               r7.0<1>:ud    r2.4<1;1,0>:ud                   {F@2}
(W)     bfn.0xF8 (1|M0)          r5.7<1>:ud    r60.6<0;0>:ud     r60.7<0;0>:ud     r60.2<0>:ud      // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r8.0<1>:f       
(W)     add (4|M0)               r3.0<1>:f     r2.0<1;1,0>:f     r7.0<1;1,0>:f    {I@2}
(W)     shl (1|M0)               r5.5<1>:d     r5.7<0;1,0>:d     2:w               {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r15.0<1>:f      
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r5.7<1>:d     r60.4<0;1,0>:d    r5.5<0;1,0>:d    {I@1}
        mad (8|M0)               r8.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r11.0<1>:f      
(W)     add (1|M0)               r3.0<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@2}
(~f0.1) goto (8|M0)                          L7384                  L7384                
// store.slm.d32x1t: gates[0][stream][first + r] at the stream's SLM row + (first + r) * 4.
L7352:
(W)     mov (1|M0)               r2.0<1>:ud    r5.7<0;1,0>:ud                   {I@2}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7384:
        join (8|M0)                          L7576                                
// Token 1 (m > 1): its sum reduced the same way.
L7400:
(~f1.1) goto (8|M0)                          L7576                  L7576                
L7416:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$2.src}
        mov (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ud                  
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L7576                  L7576                
// store.slm.d32x1t: gates[1][stream][first + r], 512 bytes on.
L7544:
(W)     add3 (1|M0)              r2.0<1>:d     r60.4<0;0>:d      r5.5<0;0>:d       512:w              
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7576:
        join (8|M0)                          L12208                                
// The second row of the pair (first + r + 1), as the first.
L7592:
(W)     or (1|M0)                r60.5<1>:d    r60.2<0;1,0>:d    1:w              
        sync.allrd                           ($2,$7)                
(W)     add3 (1|M0)              r2.0<1>:d     r68.4<0;0>:d      r68.5<0;0>:d      r60.5<0>:d       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xD4:uw              {I@1}
(W)     mach (1|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    0xD4:ud              {AccWrEn,$3.src}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    r68.3<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$4.src}
(W)     addc (1|M0)              r10.0<1>:ud   r3.0<0;1,0>:ud    0xD0:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r3.1<1>:ud    r9.0<0;0>:ud      r8.0<0;0>:ud      r68.2<0>:ud      {I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r3.0<0;1,0>:ud    0x80:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r2.0<1>:ud    r3.0<0;1,0>:ud    0xC0:ud              {AccWrEn}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@4}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r10.1<2>:ud   r7.0<0;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r14      r12     null:0  0x0            0x04100B80           {$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0210B580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r2.2<2>:d     r3.0<0;1,0>:d                   
(W)     mov (1|M0)               r2.3<2>:d     r3.1<0;1,0>:d                   
(W)     mov (1|M0)               r2.4<2>:d     r13.0<0;1,0>:d                  
(W)     add (1|M0)               r2.5<2>:ud    r15.0<0;1,0>:ud   r3.1<0;1,0>:ud  
(W)     mov (2|M0)               r8.0<1>:ud    r2.2<1;1,0>:ud                   {I@3}
(W)     mov (2|M0)               r9.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     send.ugm (1|M0)          r28      r8      null:0  0x0            0x0240E580           {A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r52      r9      null:0  0x0            0x0220D580           {A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r6.0<1>:hf    r14.0<0;1,0>:hf                  {$8.dst}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     send.ugm (1|M0)          null     r68     r12:1   0x0            0x020EB584           {$5} // wr:1+1, rd:0; store.ugm.d32x4t.a64.wb.wb
(f1.0)  goto (8|M0)                          L12128                  L12128                
L8080:
        shr (8|M0)               r15.0<1>:ud   r52.0<1;1,0>:ud   20:w               {$4.dst}
        shr (8|M0)               acc0.0<1>:ud  r28.0<1;1,0>:ud   24:w               {$3.dst}
        shr (8|M0)               r14.0<1>:ud   r52.0<1;1,0>:ud   12:w               {F@1}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    48:w               {Compacted,I@3}
        send.ugm (8|M0)          r16      r88     null:0  0x0            0x04180980           {$10} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               acc2.0<1>:ud  r28.0<1;1,0>:ud   16:w              
        shr (8|M0)               r13.0<1>:ud   r52.0<1;1,0>:ud   4:w              
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   acc0.0<1;0>:ud    r60.0<0;0>:ud     r15.0<1>:ud      {I@4} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r28.0<1;1,0>:ud   8:w              
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   acc2.0<1;0>:ud    r60.0<0;0>:ud     r14.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    -32:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc0.0<1;0>:ud    r60.0<0;0>:ud     r13.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r7.0<1>:f     r15.0<1;1,0>:d                   {Compacted,I@3}
        shl (8|M0)               r12.0<1>:d    r52.0<1;1,0>:d    4:w               {Compacted,$5.src}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r3.0<1>:f     r14.0<1;1,0>:d                   {Compacted,I@3}
        mul (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r118.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$7.dst}
        shr (8|M0)               r11.0<1>:ud   r28.0<1;1,0>:ud   28:w              
        shr (8|M0)               r25.0<1>:ud   r52.0<1;1,0>:ud   24:w              
        shr (8|M0)               r15.0<1>:ud   r52.0<1;1,0>:ud   16:w              
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@5}
        mov (8|M0)               r2.0<1>:f     r13.0<1;1,0>:d                   {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r121.0<1;0>:f     r3.0<1>:f        {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r117.0<1;0>:f     r3.0<1>:f       
        send.ugm (8|M0)          r3       r86     null:0  0x0            0x04180980           {A@1,$11} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               acc2.0<1>:ud  r28.0<1;1,0>:ud   20:w              
        mov (8|M0)               r17.0<1>:f    r16.0<4;1,0>:b                   {$10.dst}
        shr (8|M0)               r14.0<1>:ud   r52.0<1;1,0>:ud   8:w              
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r28.0<1;0>:ud     r60.0<0;0>:ud     r12.0<1>:ud      {I@4} // s0&s1|s2
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r116.0<1;0>:f     r2.0<1>:f       
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r120.0<1;0>:f     r2.0<1>:f       
        bfn.0xEA (8|M0)          r2.0<1>:ud    r11.0<1;0>:ud     r25.0<1;0>:ud     r60.1<0>:ud      {F@1} // s0|s1&s2
        shr (8|M0)               r9.0<1>:ud    r28.0<1;1,0>:ud   12:w              
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   acc2.0<1;0>:ud    r60.0<0;0>:ud     r15.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@5}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     -32:w               {Compacted,I@5}
        shr (8|M0)               acc2.0<1>:ud  r28.0<1;1,0>:ud   4:w              
(W)     mov (1|M0)               r5.7<1>:f     r6.0<0;1,0>:hf                  
        and (8|M0)               r20.0<1>:d    r52.0<1;1,0>:d    48:w               {Compacted,$12.src}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      r60.0<0;0>:ud     r14.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mov (8|M0)               r19.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@6}
        mov (8|M0)               r10.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@5}
        mul (8|M0)               r18.0<1>:f    r5.7<0;1,0>:f     r17.0<1;1,0>:f   {Compacted,F@3}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   acc2.0<1;0>:ud    r60.0<0;0>:ud     r20.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r9.0<1>:f     r15.0<1;1,0>:d                   {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r119.0<1;0>:f     r19.0<1>:f       {F@4}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc2.0<1>:f   r106.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,A@2}
        mul (8|M0)               acc3.0<1>:f   r102.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r115.0<1;0>:f     r19.0<1>:f      
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r8.0<1>:f     r14.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   r60.3<0;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r101.0<1;0>:f     r9.0<1>:f        {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r105.0<1;0>:f     r9.0<1>:f       
        mov (8|M0)               r7.0<1>:f     r3.0<4;1,0>:b                    {$11.dst}
        mov (8|M0)               r16.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r100.0<1;0>:f     r8.0<1>:f        {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r104.0<1;0>:f     r8.0<1>:f       
        shr (8|M0)               r10.0<1>:ud   r52.0<1;1,0>:ud   22:w              
        mad (8|M0)               acc1.0<1>:f   r60.3<0;0>:f      acc1.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r99.0<1;0>:f      r16.0<1>:f       {F@4}
        mul (8|M0)               r12.0<1>:f    r5.7<0;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r103.0<1;0>:f     r16.0<1>:f      
        shr (8|M0)               r23.0<1>:ud   r29.0<1;1,0>:ud   24:w               {$13.src}
        shr (8|M0)               r8.0<1>:ud    r52.0<1;1,0>:ud   14:w               {F@5}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r12.0<1>:f       {F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r12.0<1>:f      
        send.ugm (8|M0)          r12      r84     null:0  0x0            0x04180980           {A@1,$12} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   16:w              
        shr (8|M0)               r9.0<1>:ud    r52.0<1;1,0>:ud   6:w              
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r10.0<1>:ud   r23.0<1;0>:ud     r60.0<0;0>:ud     r10.0<1>:ud      {I@4} // s0&s1|s2
        shr (8|M0)               r15.0<1>:ud   r29.0<1;1,0>:ud   8:w              
        shl (8|M0)               r22.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc2.0<1;0>:ud    r60.0<0;0>:ud     r8.0<1>:ud       {I@5} // s0&s1|s2
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,I@5}
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r15.0<1;0>:ud     r60.0<0;0>:ud     r9.0<1>:ud       {I@4} // s0&s1|s2
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted,I@4}
        mov (8|M0)               r2.0<1>:f     r10.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (8|M0)          r22.0<1>:ud   r29.0<1;0>:ud     r60.0<0;0>:ud     r22.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     -32:w               {Compacted,I@3}
        mov (8|M0)               r15.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r114.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@2}
        add (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r113.0<1;0>:f     r15.0<1>:f       {F@3}
        mov (8|M0)               r13.0<1>:f    r12.0<4;1,0>:b                   {$12.dst}
        mov (8|M0)               r19.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r112.0<1;0>:f     r20.0<1>:f       {F@4}
        shr (8|M0)               r27.0<1>:ud   r52.0<1;1,0>:ud   18:w              
        shr (8|M0)               r7.0<1>:ud    r29.0<1;1,0>:ud   28:w              
        mul (8|M0)               acc3.0<1>:f   r110.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$10.dst}
        shr (8|M0)               r21.0<1>:ud   r52.0<1;1,0>:ud   26:w              
        mul (8|M0)               r16.0<1>:f    r5.7<0;1,0>:f     r13.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r111.0<1;0>:f     r19.0<1>:f       {F@4}
        send.ugm (8|M0)          r12      r82     null:0  0x0            0x04180980           {$13} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               r3.0<1>:ud    r29.0<1;1,0>:ud   20:w              
        shr (8|M0)               r10.0<1>:ud   r52.0<1;1,0>:ud   10:w              
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    48:w               {Compacted,I@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r109.0<1;0>:f     r15.0<1>:f      
        bfn.0xEA (8|M0)          r2.0<1>:ud    r7.0<1;0>:ud      r21.0<1;0>:ud     r60.1<0>:ud      {A@4} // s0|s1&s2
        shr (8|M0)               r17.0<1>:ud   r29.0<1;1,0>:ud   12:w              
        shr (8|M0)               r8.0<1>:ud    r52.0<1;1,0>:ud   2:w              
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r27.0<1>:ud   r3.0<1;0>:ud      r60.0<0;0>:ud     r27.0<1>:ud      {I@5} // s0&s1|s2
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r108.0<1;0>:f     r20.0<1>:f      
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     -32:w               {Compacted,I@5}
        shr (8|M0)               r11.0<1>:ud   r29.0<1;1,0>:ud   4:w              
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r10.0<1>:ud   r17.0<1;0>:ud     r60.0<0;0>:ud     r10.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r107.0<1;0>:f     r19.0<1>:f      
        mov (8|M0)               r3.0<1>:f     r2.0<1;1,0>:d                    {Compacted,I@5}
        mad (8|M0)               r24.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f       {F@6}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r11.0<1;0>:ud     r60.0<0;0>:ud     r8.0<1>:ud       {I@3} // s0&s1|s2
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r16.0<1>:f      
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc2.0<1>:f   r98.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@3}
        mov (8|M0)               r16.0<1>:f    r27.0<1;1,0>:d                   {Compacted,I@3}
        mul (8|M0)               acc3.0<1>:f   r94.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted,I@2}
        mov (8|M0)               r11.0<1>:f    r10.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r97.0<1;0>:f      r16.0<1>:f       {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r93.0<1;0>:f      r16.0<1>:f      
        mov (8|M0)               r13.0<1>:f    r12.0<4;1,0>:b                   {$13.dst}
        mov (8|M0)               r15.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r96.0<1;0>:f      r11.0<1>:f       {F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r92.0<1;0>:f      r11.0<1>:f      
        mul (8|M0)               r14.0<1>:f    r5.7<0;1,0>:f     r13.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r95.0<1;0>:f      r15.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r91.0<1;0>:f      r15.0<1>:f      
        shr (8|M0)               r15.0<1>:ud   r53.0<1;1,0>:ud   20:w               {F@1}
        shr (8|M0)               r22.0<1>:ud   r30.0<1;1,0>:ud   24:w              
        shr (8|M0)               r11.0<1>:ud   r53.0<1;1,0>:ud   12:w              
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    48:w               {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r14.0<1>:f      
        send.ugm (8|M0)          r8       r64     null:0  0x0            0x04180980           {$14} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               r2.0<1>:ud    r30.0<1;1,0>:ud   16:w              
        shr (8|M0)               r3.0<1>:ud    r53.0<1;1,0>:ud   4:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   r22.0<1;0>:ud     r60.0<0;0>:ud     r15.0<1>:ud      {I@4} // s0&s1|s2
        shl (8|M0)               r23.0<1>:d    r53.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               r21.0<1>:ud   r30.0<1;1,0>:ud   8:w              
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r2.0<1;0>:ud      r60.0<0;0>:ud     r11.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    -32:w               {Compacted,I@5}
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r21.0<1;0>:ud     r60.0<0;0>:ud     r3.0<1>:ud       {I@4} // s0&s1|s2
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r2.0<1>:f     r15.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (8|M0)          r23.0<1>:ud   r30.0<1;0>:ud     r60.0<0;0>:ud     r23.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     -32:w               {Compacted,I@3}
        mov (8|M0)               r20.0<1>:f    r11.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc3.0<1>:f   r81.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@2}
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (8|M0)               r19.0<1>:f    r3.0<1;1,0>:d                    {Compacted,I@2}
        mul (8|M0)               acc0.0<1>:f   r77.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r80.0<1;0>:f      r20.0<1>:f       {F@4}
        mov (8|M0)               r9.0<1>:f     r8.0<4;1,0>:b                    {$14.dst}
        mov (8|M0)               r16.0<1>:f    r23.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r20.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r79.0<1;0>:f      r19.0<1>:f       {F@6}
        mad (8|M0)               acc2.0<1>:f   r24.0<1;0>:f      acc2.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r19.0<1>:f      
        mul (8|M0)               r14.0<1>:f    r5.7<0;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r78.0<1;0>:f      r16.0<1>:f       {F@6}
        send.ugm (8|M0)          r8       r56     null:0  0x0            0x04180B80           {$15} // wr:2+0, rd:1; load.ugm.d16u32.a64.ca.ca
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r16.0<1>:f      
        shr (8|M0)               r27.0<1>:ud   r53.0<1;1,0>:ud   24:w              
        shr (8|M0)               r15.0<1>:ud   r53.0<1;1,0>:ud   16:w              
        shr (8|M0)               r13.0<1>:ud   r30.0<1;1,0>:ud   28:w              
        mad (8|M0)               r3.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r14.0<1>:f       {F@3}
        send.ugm (8|M0)          r10      r54     null:0  0x0            0x04180980           {$0} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               acc0.0<1>:ud  r30.0<1;1,0>:ud   20:w               {A@1}
        shr (8|M0)               r11.0<1>:ud   r53.0<1;1,0>:ud   8:w              
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r13.0<1;0>:ud     r27.0<1;0>:ud     r60.1<0>:ud      {I@4} // s0|s1&s2
        shr (8|M0)               r17.0<1>:ud   r30.0<1;1,0>:ud   12:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   acc0.0<1;0>:ud    r60.0<0;0>:ud     r15.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     -32:w               {Compacted,I@4}
        shr (8|M0)               acc0.0<1>:ud  r30.0<1;1,0>:ud   4:w              
        and (8|M0)               r21.0<1>:d    r53.0<1;1,0>:d    48:w               {Compacted}
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r17.0<1;0>:ud     r60.0<0;0>:ud     r11.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (8|M0)               r17.0<1>:f    r2.0<1;1,0>:d                    {Compacted,A@2}
        mad (8|M0)               r24.0<1>:f    acc2.0<1;0>:f     acc3.0<1;0>:f     r14.0<1>:f      
        bfn.0xF8 (8|M0)          r21.0<1>:ud   acc0.0<1;0>:ud    r60.0<0;0>:ud     r21.0<1>:ud      // s0&s1|s2
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r13.0<1>:f    r15.0<1;1,0>:d                   {Compacted,I@3}
        mov (8|M0)               r9.0<1>:w     r8.0<2;1,0>:w                    {$15.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,A@3}
        mul (8|M0)               acc1.0<1>:f   r43.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r12.0<1>:f    r11.0<1;1,0>:d                   {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r13.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r13.0<1>:f      
        mov (8|M0)               r14.0<1>:f    r10.0<4;1,0>:b                   {$0.dst}
        mov (8|M0)               r7.0<1>:f     r21.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r45.0<1;0>:f      r12.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r12.0<1>:f      
        mul (8|M0)               r16.0<1>:f    r5.7<0;1,0>:f     r14.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r7.0<1>:f        {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r7.0<1>:f       
        shr (8|M0)               r7.0<1>:ud    r53.0<1;1,0>:ud   22:w               {F@1}
        shr (8|M0)               acc2.0<1>:ud  r31.0<1;1,0>:ud   24:w              
        shr (8|M0)               r12.0<1>:ud   r53.0<1;1,0>:ud   14:w              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     48:w               {Compacted,I@3}
        shr (8|M0)               r2.0<1>:ud    r31.0<1;1,0>:ud   16:w              
        shr (8|M0)               r13.0<1>:ud   r53.0<1;1,0>:ud   6:w              
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r7.0<1>:ud    acc2.0<1;0>:ud    r60.0<0;0>:ud     r7.0<1>:ud       {I@4} // s0&s1|s2
        shr (8|M0)               acc2.0<1>:ud  r31.0<1;1,0>:ud   8:w              
        mad (8|M0)               acc0.0<1>:f   r24.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r2.0<1;0>:ud      r60.0<0;0>:ud     r12.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     -32:w               {Compacted,I@4}
        shl (8|M0)               r24.0<1>:d    r53.0<1;1,0>:d    2:w               {Compacted,F@1}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r60.0<0;0>:ud     r13.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r2.0<1>:f     r7.0<1;1,0>:d                    {Compacted,I@4}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@3}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r15.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@2}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r31.0<1;0>:ud     r60.0<0;0>:ud     r24.0<1>:ud      {I@2} // s0&s1|s2
        mad (8|M0)               acc1.0<1>:f   r3.0<1;0>:f       acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mov (8|M0)               r3.0<4>:ub    r9.0<2;1,0>:ub                   {F@1}
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (8|M0)               r21.0<1>:f    r13.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r15.0<1>:f      
        mov (8|M0)               r16.0<1>:f    r3.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r20.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r71.0<1;0>:f      r21.0<1>:f       {F@4}
        shr (8|M0)               r27.0<1>:ud   r53.0<1;1,0>:ud   18:w              
        shr (8|M0)               r14.0<1>:ud   r31.0<1;1,0>:ud   28:w              
        mul (8|M0)               acc3.0<1>:f   r51.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$1.dst}
        shr (8|M0)               r22.0<1>:ud   r53.0<1;1,0>:ud   26:w              
        mul (8|M0)               r17.0<1>:f    r5.7<0;1,0>:f     r16.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r20.0<1>:f       {F@4}
        send.ugm (8|M0)          r3       r58     null:0  0x0            0x04180980           {$1} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               r10.0<1>:ud   r31.0<1;1,0>:ud   20:w              
        shr (8|M0)               r7.0<1>:ud    r53.0<1;1,0>:ud   10:w              
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    48:w               {Compacted,I@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r50.0<1;0>:f      r15.0<1>:f      
        bfn.0xEA (8|M0)          r2.0<1>:ud    r14.0<1;0>:ud     r22.0<1;0>:ud     r60.1<0>:ud      {A@4} // s0|s1&s2
        shr (8|M0)               r18.0<1>:ud   r31.0<1;1,0>:ud   12:w              
        shr (8|M0)               r12.0<1>:ud   r53.0<1;1,0>:ud   2:w              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r27.0<1>:ud   r10.0<1;0>:ud     r60.0<0;0>:ud     r27.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     -32:w               {Compacted,I@5}
        shr (8|M0)               r8.0<1>:ud    r31.0<1;1,0>:ud   4:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r49.0<1;0>:f      r21.0<1>:f      
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r7.0<1>:ud    r18.0<1;0>:ud     r60.0<0;0>:ud     r7.0<1>:ud       {I@5} // s0&s1|s2
        add (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (8|M0)               r10.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r17.0<1>:f       {F@5}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r48.0<1;0>:f      r20.0<1>:f      
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r8.0<1;0>:ud      r60.0<0;0>:ud     r12.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     -32:w               {Compacted,I@3}
        mov (8|M0)               r16.0<1>:f    r27.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   r39.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r17.0<1>:f      
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (8|M0)               r8.0<1>:f     r7.0<1;1,0>:d                    {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r16.0<1>:f       {F@4}
        mov (8|M0)               r9.0<1>:f     r3.0<4;1,0>:b                    {$1.dst}
        mov (8|M0)               r15.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r37.0<1;0>:f      r8.0<1>:f        {F@4}
        mul (8|M0)               r11.0<1>:f    r5.7<0;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r36.0<1;0>:f      r15.0<1>:f       {F@3}
(W)     mov (8|M0)               r2.0<1>:f     0.0:f                               {Compacted}
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               r2.0<1>:f     acc0.0<1;0>:f     acc2.0<1;0>:f     r11.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r16.0<1>:f      
(W)     mov (4|M0)               r7.0<1>:ud    r2.4<1;1,0>:ud                   {F@2}
(W)     bfn.0xF8 (1|M0)          r5.7<1>:ud    r60.6<0;0>:ud     r60.7<0;0>:ud     r60.5<0>:ud      // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r8.0<1>:f       
(W)     add (4|M0)               r3.0<1>:f     r2.0<1;1,0>:f     r7.0<1;1,0>:f    {I@2}
(W)     shl (1|M0)               r5.5<1>:d     r5.7<0;1,0>:d     2:w               {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r15.0<1>:f      
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r5.7<1>:d     r60.4<0;1,0>:d    r5.5<0;1,0>:d    {I@1}
        mad (8|M0)               r8.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r11.0<1>:f      
(W)     add (1|M0)               r3.0<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@2}
(~f0.1) goto (8|M0)                          L11936                  L11936                
L11904:
(W)     mov (1|M0)               r2.0<1>:ud    r5.7<0;1,0>:ud                   {I@2}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11936:
        join (8|M0)                          L12128                                
L11952:
(~f1.1) goto (8|M0)                          L12128                  L12128                
L11968:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$6.src}
        mov (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ud                  
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12128                  L12128                
L12096:
(W)     add3 (1|M0)              r2.0<1>:d     r60.4<0;0>:d      r5.5<0;0>:d       512:w              
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12128:
        join (8|M0)                          L12208                                
// Loop while r + 1 < 7; r += 2.
L12144:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r60.5<0;1,0>:ud   0x7:uw             
(~f0.0) goto (8|M0)                          L12208                  L12208                
L12176:
(W)     add (1|M0)               r60.2<1>:d    r60.2<0;1,0>:d    2:w              
(W)     jmpi                                 L3040                                
L12208:
        join (8|M0)                          L12224                                
// SLM fence and workgroup barrier: every subgroup's gates are written.
L12224:
        sync.allrd                           ($6,$7)                
(W)     send.slm (1|M0)          r2       r90     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r90.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        mov (8|M0)               r29.0<1>:d    r1.0<1;1,0>:uw                   {$3.dst}
// Item id mixes value c = c0 + id % 32 of token t = id / 32; items with t >= m leave.
        sync.nop                             null                             {Compacted,$1.dst}
        shr (8|M0)               r48.0<1>:ud   r29.0<1;1,0>:ud   5:w               {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r48.0<1;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L15632                  L15632                
// load.slm.d32 of gates[t][s][j] for the four streams, load.ugm.d32 of residual[t][s][c] and w[s][c], and the
// token's norms (load.ugm.d32x4); sigmoid as 1 / (1 + exp(-gate)) with exp clamped at +-105 and the IEEE
// division sequence; the four streams' products summed, times 0.25.
L12400:
        shl (8|M0)               r2.0<1>:d     r48.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:d     31:w                               {$8.src}
        mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    r5.8<0;1,0>:uw   {I@2}
        mach (8|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,Compacted,$3.src}
        sync.nop                             null                             {Compacted,$4.src}
        bfn.0xEA (8|M0)          r9.0<1>:ud    r68.6<0;0>:ud     r29.0<1;0>:ud     r3.0<0>:ud       {I@3} // s0|s1&s2
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($5,$9)                
        shl (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@3}
        shl (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r11.0<1>:ud   r7.0<1;1,0>:ud    30:w              
        shl (8|M0)               r14.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r13.0<1>:ud   r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        shl (8|M0)               r2.0<1>:d     r48.0<1;1,0>:d    4:w               {Compacted}
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r4.5<0>:ud       {I@2}
        addc (8|M0)              r16.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r3.0<1>:d     r5.4<0;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r5.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
(W)     shl (1|M0)               r5.7<1>:d     r5.4<0;1,0>:d     1:w              
        shl (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@4}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r14.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,$12.src}
        add (8|M0)               r11.0<1>:d    r5.7<0;1,0>:d     r9.0<1;1,0>:d    {Compacted,I@4}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r13.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        sync.nop                             null                             {Compacted,$13.src}
        shl (8|M0)               r22.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        and (8|M0)               acc2.0<1>:d   r29.0<1;1,0>:d    31:w               {Compacted}
        mad (8|M0)               r14.0<1>:d    r9.0<1;0>:d       r5.4<0;0>:d       3:w              
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r13.0<1;1,0>:ud   r22.0<1;1,0>:ud  {AccWrEn,Compacted,I@6}
        shl (8|M0)               r36.0<1>:d    r48.0<1;1,0>:d    9:w               {Compacted,$11.dst}
        shr (8|M0)               r2.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        shl (8|M0)               r28.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@6}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r27.0<1>:ud   r22.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        shl (8|M0)               r22.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shr (8|M0)               r34.0<1>:ud   r11.0<1;1,0>:ud   30:w               {$14.dst}
        add3 (8|M0)              r25.0<1>:ud   r17.0<1;0>:ud     r15.0<1;0>:ud     r2.0<1>:ud       {I@7}
        add3 (8|M0)              r7.0<1>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r3.0<1>:ud       {I@7}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r35.0<1>:ud   r13.0<1;1,0>:ud   r28.0<1;1,0>:ud  {AccWrEn,Compacted,I@7}
        or (8|M0)                r13.0<1>:d    r36.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@6}
        add3 (8|M0)              r42.1<2>:ud   r8.0<1;0>:ud      r2.0<1;0>:ud      r4.7<0>:ud       {$12.dst}
        send.slm (8|M0)          r8       r13     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M0)               r30.1<2>:ud   r25.0<1;1,0>:ud                 
        add3 (8|M0)              r12.0<1>:ud   r26.0<1;0>:ud     r15.0<1;0>:ud     r34.0<1>:ud     
        mov (8|M0)               r44.1<2>:ud   r7.0<1;1,0>:ud                   {$13.dst}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r30.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r44.0<2>:d    r10.0<1;1,0>:d                  
        or (8|M0)                r10.0<1>:d    r13.0<1;1,0>:d    128:w               {Compacted}
        send.ugm (8|M0)          r37      r30     null:0  0x0            0x04100580           {A@3,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r2.0<1>:ud    acc0.0<1;0>:ud    r15.0<1;0>:ud     r14.0<1>:ud     
        mov (8|M0)               r30.1<2>:ud   r12.0<1;1,0>:ud                  {$11.src}
        send.slm (8|M0)          r12      r10     null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r11.0<1>:d    r13.0<1;1,0>:d    256:w               {Compacted}
        mov (8|M0)               r30.0<2>:d    r24.0<1;1,0>:d                  
        send.slm (8|M0)          r24      r11     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r32.1<2>:ud   r19.0<1;1,0>:ud   r5.1<0;1,0>:ud  
        addc (8|M0)              r7.0<1>:ud    r28.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        mul (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     -1.442695e+00:f               {$1.dst}
        mov (8|M0)               r32.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r42.0<2>:d    r20.0<1;1,0>:d                  
        or (8|M0)                r25.0<1>:d    r13.0<1;1,0>:d    384:w               {Compacted}
        send.ugm (8|M0)          r38      r32     null:0  0x0            0x04403580           {A@3,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r5.7<1>:f     0xBF317200:f                              
        add3 (8|M0)              r46.1<2>:ud   r23.0<1;0>:ud     r3.0<1;0>:ud      r4.7<0>:ud      
        mul (8|M0)               acc3.0<1>:f   r12.0<1;1,0>:f    -1.442695e+00:f               {$12.dst}
        add3 (8|M0)              r32.1<2>:ud   r17.0<1;0>:ud     r34.0<1;0>:ud     r4.7<0>:ud       {$14.src}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r32.0<2>:d    r27.0<1;1,0>:d                  
        rndz (8|M0)              r27.0<1>:f    acc2.0<1;1,0>:f                  {Compacted,I@1}
        send.ugm (8|M0)          r16      r42     null:0  0x0            0x04100580           {$1} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r42.1<2>:ud   r2.0<1;1,0>:ud                   {$1.src}
        send.slm (8|M0)          r2       r25     null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (1|M0)               r6.2<1>:f     0xB5BFBE8E:f                              
        rndz (8|M0)              r29.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        add3 (8|M0)              r22.1<2>:ud   r3.0<1;0>:ud      r14.0<1;0>:ud     r4.7<0>:ud      
        mad (8|M0)               acc0.0<1>:f   -r8.0<1;0>:f      r27.0<1;0>:f      r5.7<0>:f        {Compacted,F@3}
        mul (8|M0)               acc1.0<1>:f   r24.0<1;1,0>:f    -1.442695e+00:f               {$13.dst}
        send.ugm (8|M0)          r18      r44     null:0  0x0            0x04100580           {$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r46.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r7.0<1;1,0>:d                   
        mad (8|M0)               acc2.0<1>:f   -r12.0<1;0>:f     r29.0<1;0>:f      r5.7<0>:f        {Compacted,F@3}
        rndz (8|M0)              r13.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r6.2<0>:f        {Compacted}
        send.ugm (8|M0)          r20      r30     null:0  0x0            0x04100580           {$9} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,I@2}
        send.ugm (8|M0)          r19      r46     null:0  0x0            0x04100580           {$3} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r17      r22     null:0  0x0            0x04100580           {$4} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r42.0<2>:d    r35.0<1;1,0>:d                  
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r6.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   -r24.0<1;0>:f     r13.0<1;0>:f      r5.7<0>:f        {Compacted,F@4}
        send.ugm (8|M0)          r15      r32     null:0  0x0            0x04100580           {$5} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r21      r42     null:0  0x0            0x04100580           {$10} // wr:2+0, rd:1; load.ugm.d32.a64
        math.exp (8|M0)          r26.0<1>:f    r27.0<1;1,0>:f                   {$15}
        mul (8|M0)               acc2.0<1>:f   r2.0<1;1,0>:f     -1.442695e+00:f               {$12.dst}
        sync.nop                             null                             {Compacted,$9.src}
        math.exp (8|M0)          r30.0<1>:f    r7.0<1;1,0>:f                    {@4,$12}
        mul (8|M0)               r22.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f               {$4.src}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r13.0<1;0>:f      r6.2<0>:f        {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r8.0<1;1,0>:f     105.0:f              
        math.exp (8|M0)          r31.0<1>:f    r29.0<1;1,0>:f                   {$0}
        rndz (8|M0)              r25.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r22.0<1;1,0>:f                   {@4,$6}
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r8.0<1;1,0>:f     -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r12.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r11.0<1>:f    r13.0<1;1,0>:f                   {$7}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   -r2.0<1;0>:f      r25.0<1;0>:f      r5.7<0>:f        {Compacted,F@5}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@5,$12}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r24.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$0.dst}
        add (8|M0)               r26.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r25.0<1;0>:f      r6.2<0>:f        {Compacted}
(f1.1)  mov (8|M0)               r26.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:f     r12.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r31.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r32.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f               {$5.src}
(~f0.1) sel (8|M0)               r10.0<1>:f    r26.0<1;1,0>:f    inf:f               {F@5}
(f1.0)  mov (8|M0)               r31.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r24.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r7.0<1>:f     r25.0<1;1,0>:f                   {$12}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r23.0<1>:f    r32.0<1;1,0>:f                   {@5,$2}
(~f1.1) sel (8|M0)               r3.0<1>:f     r31.0<1;1,0>:f    inf:f               {F@3}
(f0.0)  mov (8|M0)               r11.0<1>:f    1.0:f                              
        and (8|M0)    (eq)f1.1   r8.0<1>:d     r10.0<1;1,0>:d    2139095040:d               {F@2}
(W)     mov (1|M0)               r6.2<1>:f     0x4F800000:f                               {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r2.0<1;1,0>:f     105.0:f              
(~f1.0) sel (8|M0)               r12.0<1>:f    r11.0<1;1,0>:f    inf:f               {F@3}
        and (8|M0)    (eq)f1.0   r13.0<1>:d    r3.0<1;1,0>:d     2139095040:d               {F@1}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     r23.0<1;1,0>:f   {Compacted,$12.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r2.0<1;1,0>:f     -105.0:f              
(f1.1)  sel (8|M0)               r22.0<1>:f    r6.2<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x64000000:ud              {A@1}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r5.14<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(f0.1)  mov (8|M0)               r7.0<1>:f     1.0:f                              
(f1.1)  mov (8|M0)               r22.0<1>:f    0x2F800000:f                              
(~f0.0) sel (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f     inf:f               {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r5.14<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r8.0<1;1,0>:d     0:w               {Compacted,F@1}
(W)     mov (1|M0)               r6.6<1>:hf    0x1:hf                             
        cmp (8|M0)    (eq)f1.0   null<1>:d     r13.0<1;1,0>:d    0:w              
(f1.1)  sel (8|M0)               r7.0<1>:f     r6.2<0;1,0>:f     1.0:f              
(f0.0)  sel (8|M0)               r2.0<1>:uw    r6.6<0;1,0>:uw    0x0:uw              {F@2}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0x64000000:ud              {F@1}
        and (8|M0)    (eq)f0.0   r11.0<1>:d    r12.0<1;1,0>:d    2139095040:d              
        and (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               r2.8<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r6.6<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f1.0   r24.0<1>:d    r14.0<1;1,0>:d    2139095040:d              
(f1.1)  mov (8|M0)               r7.0<1>:f     0x2F800000:f                              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.1)  sel (8|M0)               r23.0<1>:uw   r6.6<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r3.0<1;1,0>:d     8388607:d              
(W)     mov (1|M0)               r2.9<1>:uw    f1.0<0;1,0>:uw                  
        and (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    8388607:d              
(f0.0)  sel (8|M0)               r27.0<1>:f    r6.2<0;1,0>:f     1.0:f              
(f1.1)  mov (8|M0)               r27.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.1<1>:uw    r2.9<0;1,0>:uw                   {A@1}
(f0.1)  sel (8|M0)               r25.0<1>:uw   r6.6<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r29.0<1>:uw   r6.6<0;1,0>:uw    0x0:uw             
        cmp (8|M0)    (eq)f0.1   null<1>:d     r11.0<1;1,0>:d    0:w              
        and (8|M0)    (eq)f1.0   null<1>:d     r14.0<1;1,0>:d    8388607:d              
(f1.1)  sel (8|M0)               r11.0<1>:f    r6.2<0;1,0>:f     1.0:f               {I@2}
(W)     mov (1|M0)               f1.1<1>:uw    r2.8<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r8.0<1;1,0>:uw    r25.0<1;1,0>:uw 
(f0.1)  sel (8|M0)               r28.0<1>:uw   r6.6<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.14<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r24.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r2.8<1>:uw    f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r5.14<0;1,0>:uw                  {I@3}
        or (8|M0)     (ne)f0.0   null<1>:uw    r2.0<1;1,0>:uw    r23.0<1;1,0>:uw 
        cmp (8|M0)    (eq)f1.0   null<1>:d     r24.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r6.7<1>:uw    f0.1<0;1,0>:uw                  
(f1.1)  sel (8|M0)               r24.0<1>:uw   r6.6<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.1<1>:uw    r6.7<0;1,0>:uw                   {I@2}
        mul (8|M0)               r26.0<1>:f    r10.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   r37.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$11.dst}
        or (8|M0)     (ne)f0.1   null<1>:uw    r28.0<1;1,0>:uw   r29.0<1;1,0>:uw 
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r32.0<1>:uw   r6.6<0;1,0>:uw    0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r30.0<1>:f    r3.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        math.inv (8|M0)          r26.0<1>:f    r26.0<1;1,0>:f                   {@4,$12}
        mul (8|M0)               r23.0<1>:f    acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$1.dst}
(f1.1)  mov (8|M0)               r11.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r32.0<1;1,0>:uw   r24.0<1;1,0>:uw  {I@1}
(W)     not (1|M0)               f1.1<1>:uw    r2.8<0;1,0>:uw                   {F@1}
        mul (8|M0)               r33.0<1>:f    r12.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted,$3.dst}
        math.inv (8|M0)          r30.0<1>:f    r30.0<1;1,0>:f                   {$13}
        mul (8|M0)               acc2.0<1>:f   r20.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,$9.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r23.0<1;1,0>:f    r10.0<1;1,0>:f  
        mul (8|M0)               acc0.0<1>:ud  r48.0<1;1,0>:ud   r5.8<0;1,0>:uw   {F@3}
        mul (8|M0)               r18.0<1>:f    r21.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r16.0<1>:f    r14.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r33.0<1>:f    r33.0<1;1,0>:f                   {$14}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r8.0<1;1,0>:f     r3.0<1;1,0>:f    {I@4}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$5.dst}
        mach (8|M0)              r29.0<1>:ud   r48.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn,Compacted}
        mul (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@6}
        math.inv (8|M0)          r16.0<1>:f    r16.0<1;1,0>:f                   {@6,$1}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc2.0<1;1,0>:f   r12.0<1;1,0>:f   {I@4}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(f0.0)  mov (8|M0)               r26.0<1>:f    1.0:f                              
        mul (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    acc2.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@6}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc3.0<1;1,0>:f   r14.0<1;1,0>:f   {I@3}
        addc (8|M0)              r3.0<1>:ud    r28.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   r26.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.1)  mov (8|M0)               r30.0<1>:f    1.0:f                              
        mul (8|M0)               acc3.0<1>:f   r16.0<1;1,0>:f    acc3.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud  r29.0<1;1,0>:ud  {F@6}
        shl (8|M0)               r15.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r8.0<1>:f     acc2.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@3}
(f0.1)  mov (8|M0)               r33.0<1>:f    1.0:f                              
        mul (8|M0)               r16.0<1>:f    acc3.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@3}
        addc (8|M0)              r12.0<1>:ud   r15.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     r33.0<1;1,0>:f   {Compacted,F@2}
(f1.0)  mov (8|M0)               r16.0<1>:f    1.0:f                              
        or (8|M0)                r7.0<1>:d     r7.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,A@1}
        add3 (8|M0)              r18.1<2>:ud   r9.0<1;0>:ud      r7.0<1;0>:ud      r5.3<0>:ud      
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   0.25:f               {Compacted}
        mov (8|M0)               r18.0<2>:d    r12.0<1;1,0>:d                  
// store.ugm.d32: mixed[t][c].
        send.ugm (8|M0)          null     r18     r10:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
// Exit: the thread ends.
L15632:
        join (8|M0)                          L15648                                
L15648:
(W)     mov (8|M0)               r127.0<1>:f   r90.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15672:
(W)     mov (16|M0)              null<1>:ud    0xBD2E4455:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA3DFAFE1:ud                             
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
