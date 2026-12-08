// hc_up_q6k_m(x, weights, residual, w, norms, mixed, width, xstride, m): hc_up_q6k over m <= 4 tokens (the
// verify trunk). Each row's block is decoded and multiplied into the gates of a pair of tokens with hc_up_q6k's
// own expressions in its order, so each token's results are bit-identical to hc_up_q6k on it alone:
// gate[t][s][c] = dot(Q6_K row s * width + c, x[t]) (one 256-value block per row), then mixed[t][c] = mean over s
// of residual[t][s][c] * norms[t][s] * w[s][c] * sigmoid(gate[t][s][c]).
// SIMD8, the native width: sixteen subgroups per group, four per stream, eight rows each (two per loop step),
// 32 values of every stream per group. Tokens go in pairs (0-1, then 2-3 when m > 2), the rows once per pair: a
// pair's x is loaded before its rows; a pair's missing second token reads the last token again and its gates are
// not stored. The gates meet in SLM (gates[t][s][j], 512 bytes per token).
// Source of truth (bootstrapped from ../hc_up_q6k_m.cl); stateless 64-bit addressing.
// Registers: r83 thread payload; arguments x r4.0-1 (copy r122.2/r122.1), weights r4.2-3 (copy r96.5/r96.4),
// residual r4.4-5, w r4.6-7, norms r5.0-1, mixed r5.2-3, width r5.4, xstride r5.5, m r5.6; m - 1 r122.3;
// c0 = group * 32 r122.6; the subgroup's first row stream * width + c0 + first r96.6 + r96.7; pair r82.4; r r82.6;
// the stream's SLM row r5.7; the pair's SLM token offsets r92.4 / r92.5; lane offsets 4 * (4 lane + 32p) in r93-r121;
// f1.1 = lane 0, f0.0 = pair + 1 < m (in the row loop).
L0:
// Prologue (compiler boilerplate): the local ids and the arguments, by oword block reads.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// send: per-thread payload (local ids) into r1-r2.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// send: cross-thread payload, bytes 0-31, into r3.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: cross-thread payload, bytes 32-95 (pointers and the scalar arguments), into r5-r6.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r83.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
// m == 0: no gates; straight to the barrier.
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.6<0;1,0>:d     0:w               {A@1}
(W)     shl (1|M0)               r122.6<1>:d   r83.1<0;1,0>:d    5:w               {I@3}
(f1.0)  goto (8|M0)                          L12408                  L12408                
// Set-up: lane ids; stream = subgroup >> 2; c0 = group * 32; the subgroup's first row 8 * (subgroup % 4); the
// stream's SLM row; the lane offsets of x[h * 128 + p * 32 + 4 * lane]; pair = 0.
L352:
(W)     and (1|M0)               r6.2<1>:ud    sr0.0<0;1,0>:ud   16383:w               {A@1}
(W)     and (1|M0)               r6.3<1>:ud    r6.2<0;1,0>:ud    63:w               {A@1}
(W)     asr (1|M0)               r6.4<1>:ud    r6.2<0;1,0>:ud    1:w              
(W)     mov (1|M0)               r5.7<1>:d     -64:w                              
(W)     shl (1|M0)               r96.2<1>:d    r83.8<0;1,0>:ub   3:w              
(W)     bfn.0xF8 (1|M0)          r6.2<1>:ud    r6.4<0;0>:ud      r5.7<0;0>:ud      r6.3<0>:ud       {I@2} // s0&s1|s2
(W)     mov (1|M0)               r5.7<1>:d     -8:w                              
(W)     and (1|M0)               r6.3<1>:ud    r6.2<0;1,0>:ud    7:w               {I@2}
(W)     asr (1|M0)               r6.4<1>:ud    r6.2<0;1,0>:ud    1:w              
(W)     add (1|M0)               r122.3<1>:d   r5.6<0;1,0>:d     -1:w              
(W)     bfn.0xF8 (1|M0)          r6.2<1>:ud    r6.4<0;0>:ud      r5.7<0;0>:ud      r6.3<0>:ud       {I@2} // s0&s1|s2
(W)     shr (1|M0)               r5.7<1>:ud    r83.8<0;1,0>:ub   2:w              
(W)     mul (1|M0)               r6.2<1>:d     r6.2<0;1,0>:d     128:w               {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r82.0<1>:d    r5.7<0;1,0>:d     r5.4<0;1,0>:d   
(W)     addc (1|M0)              r122.0<1>:ud  r6.0<0;1,0>:ud    r6.2<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (1|M0)               r96.6<1>:d    r82.0<0;1,0>:d    r122.6<0;1,0>:d  {I@2}
        mov (8|M0)               r82.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r122.2<1>:d   r4.0<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$0.dst}
        shr (8|M0)               r2.0<1>:ud    r82.0<1;1,0>:w    2:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r82.0<1;1,0>:w    2:w              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r82.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r82.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        addc (8|M0)              r3.0<1>:ud    r122.0<0;1,0>:ud  r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@4}
(W)     add (1|M0)               r82.0<1>:ud   r82.0<0;1,0>:ud   r6.1<0;1,0>:ud   {Compacted,I@2}
        shl (8|M0)               r94.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud  r82.0<0;1,0>:ud  {I@2}
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
        shr (8|M0)               r93.0<1>:ud   r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r96.1<2>:d    r82.0<0;1,0>:d                  
        add (8|M0)               r86.1<2>:ud   r2.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r86.0<2>:d    r6.0<1;1,0>:d                   
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r82.0<1>:hf   0.0:hf                              {I@4}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r122.1<1>:f   r4.1<0;1,0>:f                    {Compacted}
        add (8|M0)               r84.1<2>:ud   r2.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r84.0<2>:d    r6.0<1;1,0>:d                   
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    0x6:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r96.5<1>:d    r4.2<0;1,0>:d                   
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r96.4<1>:d    r4.3<0;1,0>:d                   
        add (8|M0)               r80.1<2>:ud   r2.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r80.0<2>:d    r6.0<1;1,0>:d                   
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r82.4<1>:d    0:w                              
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     and (1|M0)               r96.7<1>:d    r96.2<0;1,0>:d    24:w              
        add (8|M0)               r78.1<2>:ud   r2.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r78.0<2>:d    r6.0<1;1,0>:d                   
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    0xE:ud              {AccWrEn,Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     7:w              
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r121.0<1>:ud  r94.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r76.1<2>:ud   r2.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@2}
        add3 (8|M0)              r120.0<1>:ud  acc0.0<1;0>:ud    r82.0<0;0>:uw     r93.0<1>:ud      {F@2}
        addc (8|M0)              r119.0<1>:ud  r94.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        mov (8|M0)               r76.0<2>:d    r6.0<1;1,0>:d                   
        add3 (8|M0)              r118.0<1>:ud  acc0.0<1;0>:ud    r82.0<0;0>:uw     r93.0<1>:ud     
        addc (8|M0)              r117.0<1>:ud  r94.0<1;1,0>:ud   0x180:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r96.0<2>:f    r122.0<0;1,0>:f                  {Compacted}
        add3 (8|M0)              r116.0<1>:ud  acc0.0<1;0>:ud    r82.0<0;0>:uw     r93.0<1>:ud     
        addc (8|M0)              r115.0<1>:ud  r94.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r90.0<2>:d    r3.0<1;1,0>:d                   
        add3 (8|M0)              r114.0<1>:ud  acc0.0<1;0>:ud    r82.0<0;0>:uw     r93.0<1>:ud     
        addc (8|M0)              r111.0<1>:ud  r94.0<1;1,0>:ud   0x280:ud              {AccWrEn,Compacted}
        mov (8|M0)               r90.1<2>:d    r7.0<1;1,0>:d                   
        add3 (8|M0)              r100.0<1>:ud  acc0.0<1;0>:ud    r82.0<0;0>:uw     r93.0<1>:ud     
        addc (8|M0)              r99.0<1>:ud   r94.0<1;1,0>:ud   0x300:ud              {AccWrEn,Compacted}
        add3 (8|M0)              r98.0<1>:ud   acc0.0<1;0>:ud    r82.0<0;0>:uw     r93.0<1>:ud     
        addc (8|M0)              r97.0<1>:ud   r94.0<1;1,0>:ud   0x380:ud              {AccWrEn,Compacted}
        add3 (8|M0)              r95.0<1>:ud   acc0.0<1;0>:ud    r82.0<0;0>:uw     r93.0<1>:ud     
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    0xA:ud              {AccWrEn,Compacted}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0xC:ud              {AccWrEn,Compacted}
        add (8|M0)               r74.1<2>:ud   r2.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r74.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r2.1<2>:ud    r6.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r2.0<2>:d     r8.0<1;1,0>:d                   
// Pair loop: the x rows of tokens pair and min(pair + 1, m - 1) (x + token * xstride floats), then their
// sixteen float4 per lane, xs[t][h * 4 + p], loaded once for the pair's rows; r = 0.
L1392:
(W)     mul (1|M0)               acc0.0<1>:ud  r82.4<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r7.0<1>:ud    r82.4<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r82.5<1>:d    r82.4<0;1,0>:d    1:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r82.0<1>:d    r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r9.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r82.5<0;1,0>:ud   r122.3<0;1,0>:ud
(W)     shr (1|M0)               r82.1<1>:ud   r6.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r9.0<0;1,0>:ud    r122.2<0;1,0>:ud {AccWrEn,I@3}
(W)     or (1|M0)                r9.1<1>:d     r82.0<0;1,0>:d    r82.1<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r82.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r8.0<0;1,0>:ud    r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r7.0<1>:ud    r8.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r8.1<1>:ud    r82.0<0;0>:ud     r9.1<0;0>:ud      r122.1<0>:ud     {A@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r8.3<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.2<1>:ud    r6.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r92.7<1>:d    24:w                              
(W)     or (1|M0)                r8.2<1>:d     r8.0<0;1,0>:d     r8.2<0;1,0>:d    {I@2}
(W)     addc (1|M0)              r8.0<1>:ud    r8.3<0;1,0>:ud    r122.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r92.3<1>:d    48:w                              
(W)     mov (1|M0)               r82.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r94.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     add3 (1|M0)              r82.0<1>:ud   r82.0<0;0>:ud     r8.2<0;0>:ud      r122.1<0>:ud     {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
(W)     mov (1|M0)               r92.2<1>:d    15:w                              
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r8.1<0;0>:ud      r93.0<1>:ud     
(W)     mov (1|M0)               r82.7<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r8.0<0;1,0>:ud    r94.0<1;1,0>:ud  {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of token pair, index 0 (h 0, p 0): x row + 0 + 4 * lane .. + 3.
        send.ugm (8|M0)          r70      r6      null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
(W)     mov (1|M0)               r82.6<1>:d    0:w                              
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r82.0<0;0>:ud     r93.0<1>:ud     
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r82.5<0;1,0>:ud   r5.6<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r121.0<1;1,0>:ud {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of the pair's second token, index 0 (h 0, p 0): x row + 0 + 4 * lane .. + 3.
        send.ugm (8|M0)          r66      r6      null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
(W)     shl (2|M0)               r92.4<1>:d    r82.4<1;1,0>:d    9:w              
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r8.1<0;0>:ud      r120.0<1>:ud    
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r8.0<0;1,0>:ud    r121.0<1;1,0>:ud {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of token pair, index 1 (h 0, p 1): x row + 32 + 4 * lane .. + 3.
        send.ugm (8|M0)          r62      r6      null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r82.0<0;0>:ud     r120.0<1>:ud    
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r119.0<1;1,0>:ud {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of the pair's second token, index 1 (h 0, p 1): x row + 32 + 4 * lane .. + 3.
        send.ugm (8|M0)          r58      r6      null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r8.1<0;0>:ud      r118.0<1>:ud    
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r8.0<0;1,0>:ud    r119.0<1;1,0>:ud {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of token pair, index 2 (h 0, p 2): x row + 64 + 4 * lane .. + 3.
        send.ugm (8|M0)          r50      r6      null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r82.0<0;0>:ud     r118.0<1>:ud    
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r117.0<1;1,0>:ud {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of the pair's second token, index 2 (h 0, p 2): x row + 64 + 4 * lane .. + 3.
        send.ugm (8|M0)          r46      r6      null:0  0x0            0x04403580           {A@2,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r8.1<0;0>:ud      r116.0<1>:ud    
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r8.0<0;1,0>:ud    r117.0<1;1,0>:ud {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of token pair, index 3 (h 0, p 3): x row + 96 + 4 * lane .. + 3.
        send.ugm (8|M0)          r42      r6      null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r82.0<0;0>:ud     r116.0<1>:ud    
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r115.0<1;1,0>:ud {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of the pair's second token, index 3 (h 0, p 3): x row + 96 + 4 * lane .. + 3.
        send.ugm (8|M0)          r38      r6      null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r8.1<0;0>:ud      r114.0<1>:ud    
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r8.0<0;1,0>:ud    r115.0<1;1,0>:ud {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of token pair, index 4 (h 1, p 0): x row + 128 + 4 * lane .. + 3.
        send.ugm (8|M0)          r34      r6      null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r82.0<0;0>:ud     r114.0<1>:ud    
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r111.0<1;1,0>:ud {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of the pair's second token, index 4 (h 1, p 0): x row + 128 + 4 * lane .. + 3.
        send.ugm (8|M0)          r30      r6      null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r8.1<0;0>:ud      r100.0<1>:ud    
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r8.0<0;1,0>:ud    r111.0<1;1,0>:ud {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of token pair, index 5 (h 1, p 1): x row + 160 + 4 * lane .. + 3.
        send.ugm (8|M0)          r26      r6      null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r82.0<0;0>:ud     r100.0<1>:ud    
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r99.0<1;1,0>:ud  {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of the pair's second token, index 5 (h 1, p 1): x row + 160 + 4 * lane .. + 3.
        send.ugm (8|M0)          r22      r6      null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r8.1<0;0>:ud      r98.0<1>:ud     
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r8.0<0;1,0>:ud    r99.0<1;1,0>:ud  {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of token pair, index 6 (h 1, p 2): x row + 192 + 4 * lane .. + 3.
        send.ugm (8|M0)          r18      r6      null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r82.0<0;0>:ud     r98.0<1>:ud     
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r6.1<2>:ud    r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r6.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r9.0<0;1,0>:ud    r97.0<1;1,0>:ud  {AccWrEn,Compacted}
// send: load.ugm.d32x4: xs of the pair's second token, index 6 (h 1, p 2): x row + 192 + 4 * lane .. + 3.
        send.ugm (8|M0)          r14      r6      null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r8.1<0;0>:ud      r95.0<1>:ud     
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r6.1<2>:ud    r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
// send: load.ugm.d32x4: xs of token pair, index 7 (h 1, p 3): x row + 224 + 4 * lane .. + 3.
        send.ugm (8|M0)          r10      r6      null:0  0x0            0x04403580           {A@1,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        addc (8|M0)              r7.0<1>:ud    r8.0<0;1,0>:ud    r97.0<1;1,0>:ud  {AccWrEn,Compacted,$0.src}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r82.0<0;0>:ud     r95.0<1>:ud     
        mov (8|M0)               r54.1<2>:ud   r6.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r54.0<2>:d    r7.0<1;1,0>:d                   
// send: load.ugm.d32x4: xs of the pair's second token, index 7 (h 1, p 3): x row + 224 + 4 * lane .. + 3.
        send.ugm (8|M0)          r6       r54     null:0  0x0            0x04403580           {A@1,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Row loop, the first row of a step: row = stream * width + c0 + first + r; block = weights + row * 212.
L3304:
        sync.allrd                           ($3,$5)                
(W)     add3 (1|M0)              r122.0<1>:d   r96.6<0;0>:d      r96.7<0;0>:d      r82.6<0>:d       {F@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r122.0<0;1,0>:ud  0xD4:uw              {I@1}
(W)     mach (1|M0)              r55.0<1>:ud   r122.0<0;1,0>:ud  0xD4:ud              {AccWrEn,$1.src}
(W)     mov (1|M0)               r54.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r101.0<1>:ud  r54.0<0;1,0>:ud   r96.5<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r54.2<2>:d    r101.0<0;1,0>:d                  {I@2}
(W)     add3 (1|M0)              r96.3<1>:ud   r122.0<0;0>:ud    r55.0<0;0>:ud     r96.4<0>:ud      {I@2}
(W)     addc (1|M0)              r122.0<1>:ud  r101.0<0;1,0>:ud  0xD0:ud              {AccWrEn}
(W)     mov (1|M0)               r54.3<2>:f    r96.3<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r54.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r88.0<1>:ud   r54.2<1;1,0>:ud                  {F@1}
(W)     add (1|M0)               r54.1<2>:ud   r54.0<0;1,0>:ud   r96.3<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r54.0<2>:f    r122.0<0;1,0>:f                  {Compacted,I@1}
// send: load.ugm.d16u32: d (half) at block + 208, into r122.
(W)     send.ugm (1|M0)          r122     r54     null:0  0x0            0x04100B80           {A@1,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        sync.nop                             null                             {Compacted,$7.src}
// send: load.ugm.d32x32t: the 128 nibble bytes, r54-r57: lane l takes word 8i + l of r54 + i (i = 0..3: half
// i >> 1, part i & 1), bytes 4l..4l+3 for values 32 * part + 4l.. (low nibbles) and 32 * (part + 2) + 4l.. (high).
(W)     send.ugm (1|M0)          r54      r88     null:0  0x0            0x0240E580           {$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r88.0<1>:ud   r101.0<0;1,0>:ud  0x80:ud              {AccWrEn,$8.src}
(W)     mov (1|M0)               r89.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r88.2<2>:d    r88.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r88.3<2>:ud   r89.0<0;1,0>:ud   r96.3<0;1,0>:ud  {I@2}
(W)     addc (1|M0)              r101.0<1>:ud  r101.0<0;1,0>:ud  0xC0:ud              {AccWrEn}
(W)     mov (2|M0)               r102.0<1>:ud  r88.2<1;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r92.0<2>:f    r101.0<0;1,0>:f                  {Compacted,I@2}
        sync.nop                             null                             {Compacted,I@1}
// send: load.ugm.d32x16t: the 64 high-bit bytes as sixteen words, r88-r89: lane l takes word l of each (half 0,
// then half 1), bits 2p of byte i for value 4l + i + 32p of the half.
(W)     send.ugm (1|M0)          r88      r102    null:0  0x0            0x0220D580           {$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r102.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$9.src}
(W)     add (1|M0)               r92.1<2>:ud   r102.0<0;1,0>:ud  r96.3<0;1,0>:ud  {I@1}
// send: load.ugm.d32x4t: the 16 int8 scales at block + 192, the same for every lane, into r82.
(W)     send.ugm (1|M0)          r82      r92     null:0  0x0            0x0210B580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r92.0<1>:f    r122.0<0;1,0>:hf                 {$7.dst}
        shr (8|M0)               acc0.0<1>:ud  r54.0<1;1,0>:ud   8:w               {$8.dst}
        shr (8|M0)               r110.0<1>:ud  r54.0<1;1,0>:ud   16:w              
        shr (8|M0)               acc2.0<1>:ud  r54.0<1;1,0>:ud   24:w              
        shr (8|M0)               r106.0<1>:ud  r54.0<1;1,0>:ud   4:w              
        shr (8|M0)               r105.0<1>:ud  r54.0<1;1,0>:ud   12:w              
        shr (8|M0)               r104.0<1>:ud  r54.0<1;1,0>:ud   20:w              
        shr (8|M0)               r103.0<1>:ud  r54.0<1;1,0>:ud   28:w              
        sync.nop                             null                             {Compacted,$10.dst}
(W)     bfn.0xF8 (1|M0)          r122.0<1>:ud  r96.2<0;0>:ud     r92.7<0;0>:ud     r82.6<0>:ud      {F@1} // s0&s1|s2
        shl (8|M0)               r101.0<1>:d   r88.0<1;1,0>:d    4:w               {Compacted,$9.dst}
        shr (8|M0)               r109.0<1>:ud  r88.0<1;1,0>:ud   4:w              
        and (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   48:w               {Compacted,I@2}
        shr (8|M0)               r107.0<1>:ud  r88.0<1;1,0>:ud   20:w              
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r54.0<1;0>:ud     r92.2<0;0>:ud     r101.0<1>:ud     {I@2} // s0&s1|s2
// send: store.ugm.d32x4t: the 16 scale bytes to the thread's private copy (address r96), from which each lane
// picks its sub-blocks' scales by byte index (load.ugm.d8u32 below, from cache): the compiler's lowering of the
// per-lane byte selection.
(W)     send.ugm (1|M0)          null     r96     r82:1   0x0            0x020EB584           {$11} // wr:1+1, rd:0; store.ugm.d32x4t.a64.wb.wb
// Per lane: the four nibbles and their two high bits joined (bfn s0 & 15 | s1), minus 32, converted; each
// sub-block's scale byte h * 8 + 2p + lane / 4 from the private copy, times d; dot with each of the pair's xs
// folded into its sum (mad), the two tokens side by side.
        shr (8|M0)               r108.0<1>:ud  r88.0<1;1,0>:ud   12:w              
        and (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   48:w               {Compacted}
        and (8|M0)               r107.0<1>:d   r107.0<1;1,0>:d   48:w               {Compacted,I@4}
        and (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   48:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r109.0<1>:ud  acc0.0<1;0>:ud    r92.2<0;0>:ud     r109.0<1>:ud     {I@3} // s0&s1|s2
        bfn.0xF8 (8|M0)          r107.0<1>:ud  acc2.0<1;0>:ud    r92.2<0;0>:ud     r107.0<1>:ud     {I@3} // s0&s1|s2
        bfn.0xF8 (8|M0)          r108.0<1>:ud  r110.0<1;0>:ud    r92.2<0;0>:ud     r108.0<1>:ud     {I@3} // s0&s1|s2
        add (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   -32:w               {Compacted,I@3}
        add (8|M0)               r107.0<1>:d   r107.0<1;1,0>:d   -32:w               {Compacted,I@3}
        add (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   -32:w               {Compacted,I@3}
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   -32:w               {Compacted}
        mov (8|M0)               r108.0<1>:f   r108.0<1;1,0>:d                  {Compacted,I@2}
        mov (8|M0)               r101.0<1>:f   r101.0<1;1,0>:d                  {Compacted,I@1}
        shr (8|M0)               r110.0<1>:ud  r55.0<1;1,0>:ud   8:w              
(W)     shl (1|M0)               r122.0<1>:d   r122.0<0;1,0>:d   2:w               {Compacted}
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r54      r90     null:0  0x0            0x04180980           {$12} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        mov (8|M0)               r54.0<1>:f    r54.0<4;1,0>:b                   {$12.dst}
        mul (8|M0)               r102.0<1>:f   r92.0<0;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@1}
        mov (8|M0)               r54.0<1>:f    r109.0<1;1,0>:d                  {Compacted}
        mov (8|M0)               r109.0<1>:f   r107.0<1;1,0>:d                  {Compacted}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,F@1}
        mul (8|M0)               acc3.0<1>:f   r69.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r68.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r71.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r67.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               r107.0<1>:f   r82.7<0;0>:f      acc2.0<1;0>:f     r102.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r82.7<0;0>:f      acc3.0<1;0>:f     r102.0<1>:f      {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r88.0<1;1,0>:ud   24:w              
        shr (8|M0)               r108.0<1>:ud  r88.0<1;1,0>:ud   16:w               {F@7}
        bfn.0xEA (8|M0)          r103.0<1>:ud  r103.0<1;0>:ud    acc0.0<1;0>:ud    r92.3<0>:ud      // s0|s1&s2
        sync.nop                             null                             {Compacted,F@1}
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r102     r86     null:0  0x0            0x04180980           {$7} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               r109.0<1>:ud  r88.0<1;1,0>:ud   8:w              
        and (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   48:w               {Compacted,I@3}
        add (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   -32:w               {Compacted,I@3}
        and (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   48:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r108.0<1>:ud  r104.0<1;0>:ud    r92.2<0;0>:ud     r108.0<1>:ud     {I@3} // s0&s1|s2
        and (8|M0)               r101.0<1>:d   r88.0<1;1,0>:d    48:w               {Compacted}
        mov (8|M0)               r103.0<1>:f   r103.0<1;1,0>:d                  {Compacted,I@4}
        bfn.0xF8 (8|M0)          r109.0<1>:ud  r105.0<1;0>:ud    r92.2<0;0>:ud     r109.0<1>:ud     {I@3} // s0&s1|s2
        add (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   -32:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r106.0<1;0>:ud    r92.2<0;0>:ud     r101.0<1>:ud     {I@3} // s0&s1|s2
        add (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   -32:w               {Compacted,I@3}
        mov (8|M0)               r105.0<1>:f   r108.0<1;1,0>:d                  {Compacted,I@3}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$12.dst}
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   -32:w               {Compacted,I@2}
        mov (8|M0)               r104.0<1>:f   r109.0<1;1,0>:d                  {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r105.0<1>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r105.0<1>:f     
        mov (8|M0)               r102.0<1>:f   r102.0<4;1,0>:b                  {$7.dst}
        mov (8|M0)               r101.0<1>:f   r101.0<1;1,0>:d                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r104.0<1>:f      {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               r102.0<1>:f   r92.0<0;1,0>:f    r102.0<1;1,0>:f  {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r101.0<1>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r101.0<1>:f     
        shl (8|M0)               r103.0<1>:d   r88.0<1;1,0>:d    2:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     acc1.0<1;0>:f     r102.0<1>:f      {F@3}
        shr (8|M0)               r54.0<1>:ud   r88.0<1;1,0>:ud   22:w              
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   48:w               {Compacted,I@2}
        shr (8|M0)               acc2.0<1>:ud  r55.0<1;1,0>:ud   24:w               {F@1}
        shr (8|M0)               r101.0<1>:ud  r88.0<1;1,0>:ud   14:w              
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    48:w               {Compacted,I@4}
        shr (8|M0)               r109.0<1>:ud  r55.0<1;1,0>:ud   16:w              
        shr (8|M0)               r105.0<1>:ud  r55.0<1;1,0>:ud   20:w              
        shr (8|M0)               r104.0<1>:ud  r55.0<1;1,0>:ud   28:w              
        mad (8|M0)               acc0.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r102.0<1>:f      {Compacted}
        bfn.0xF8 (8|M0)          r103.0<1>:ud  r55.0<1;0>:ud     r92.2<0;0>:ud     r103.0<1>:ud     {I@7} // s0&s1|s2
        shr (8|M0)               r107.0<1>:ud  r55.0<1;1,0>:ud   4:w               {F@1}
        shr (8|M0)               r106.0<1>:ud  r55.0<1;1,0>:ud   12:w              
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r55      r84     null:0  0x0            0x04180980           {A@1,$8} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        and (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   48:w               {Compacted}
        bfn.0xF8 (8|M0)          r54.0<1>:ud   acc2.0<1;0>:ud    r92.2<0;0>:ud     r54.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r102.0<1>:ud  r88.0<1;1,0>:ud   6:w              
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r109.0<1;0>:ud    r92.2<0;0>:ud     r101.0<1>:ud     {I@3} // s0&s1|s2
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    -32:w               {Compacted,I@3}
        and (8|M0)               r102.0<1>:d   r102.0<1;1,0>:d   48:w               {Compacted,I@3}
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   -32:w               {Compacted,I@3}
        mov (8|M0)               r54.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@3}
        bfn.0xF8 (8|M0)          r102.0<1>:ud  r110.0<1;0>:ud    r92.2<0;0>:ud     r102.0<1>:ud     {I@2} // s0&s1|s2
        mov (8|M0)               r101.0<1>:f   r101.0<1;1,0>:d                  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@2}
        add (8|M0)               r102.0<1>:d   r102.0<1;1,0>:d   -32:w               {Compacted,I@1}
        mul (8|M0)               acc3.0<1>:f   r61.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        add (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   -32:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r101.0<1>:f      {F@3}
        mov (8|M0)               r102.0<1>:f   r102.0<1;1,0>:d                  {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r101.0<1>:f     
        mov (8|M0)               r55.0<1>:f    r55.0<4;1,0>:b                   {$8.dst}
        mov (8|M0)               r103.0<1>:f   r103.0<1;1,0>:d                  {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r102.0<1>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               r55.0<1>:f    r92.0<0;1,0>:f    r55.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r103.0<1>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r58.0<1;0>:f      r103.0<1>:f     
        shr (8|M0)               r103.0<1>:ud  r88.0<1;1,0>:ud   2:w               {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r55.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r55.0<1>:f      
        shr (8|M0)               acc2.0<1>:ud  r88.0<1;1,0>:ud   26:w               {A@1}
        shr (8|M0)               r101.0<1>:ud  r88.0<1;1,0>:ud   18:w              
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   48:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r104.0<1>:ud  r104.0<1;0>:ud    acc2.0<1;0>:ud    r92.3<0>:ud      // s0|s1&s2
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r55      r80     null:0  0x0            0x04180980           {$12} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               r102.0<1>:ud  r88.0<1;1,0>:ud   10:w              
        and (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r103.0<1>:ud  r107.0<1;0>:ud    r92.2<0;0>:ud     r103.0<1>:ud     {I@4} // s0&s1|s2
        add (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   -32:w               {Compacted,I@4}
        and (8|M0)               r102.0<1>:d   r102.0<1;1,0>:d   48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r105.0<1;0>:ud    r92.2<0;0>:ud     r101.0<1>:ud     {I@4} // s0&s1|s2
        add (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   -32:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r102.0<1>:ud  r106.0<1;0>:ud    r92.2<0;0>:ud     r102.0<1>:ud     {I@3} // s0&s1|s2
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   -32:w               {Compacted,I@3}
        mov (8|M0)               r88.0<1>:f    r103.0<1;1,0>:d                  {Compacted,I@3}
        mov (8|M0)               r103.0<1>:f   r104.0<1;1,0>:d                  {Compacted}
        add (8|M0)               r102.0<1>:d   r102.0<1;1,0>:d   -32:w               {Compacted,I@2}
        mov (8|M0)               r101.0<1>:f   r101.0<1;1,0>:d                  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc2.0<1>:f   r45.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r41.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$14.dst}
        mov (8|M0)               r102.0<1>:f   r102.0<1;1,0>:d                  {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r101.0<1>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r101.0<1>:f     
        mov (8|M0)               r55.0<1>:f    r55.0<4;1,0>:b                   {$12.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r102.0<1>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r39.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               r55.0<1>:f    r92.0<0;1,0>:f    r55.0<1;1,0>:f   {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r88.0<1>:f      
        shr (8|M0)               r106.0<1>:ud  r56.0<1;1,0>:ud   24:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r55.0<1>:f       {F@3}
        shr (8|M0)               r54.0<1>:ud   r89.0<1;1,0>:ud   20:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r55.0<1>:f      
        shr (8|M0)               r55.0<1>:ud   r89.0<1;1,0>:ud   12:w               {F@1}
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    48:w               {Compacted,I@2}
        shr (8|M0)               acc2.0<1>:ud  r56.0<1;1,0>:ud   16:w              
        shr (8|M0)               r88.0<1>:ud   r89.0<1;1,0>:ud   4:w              
        and (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r54.0<1>:ud   r106.0<1;0>:ud    r92.2<0;0>:ud     r54.0<1>:ud      {I@4} // s0&s1|s2
        shl (8|M0)               r101.0<1>:d   r89.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               r108.0<1>:ud  r56.0<1;1,0>:ud   8:w              
        and (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r55.0<1>:ud   acc2.0<1;0>:ud    r92.2<0;0>:ud     r55.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    -32:w               {Compacted,I@5}
        and (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r88.0<1>:ud   r108.0<1;0>:ud    r92.2<0;0>:ud     r88.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r54.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r56.0<1;0>:ud     r92.2<0;0>:ud     r101.0<1>:ud     {I@3} // s0&s1|s2
        add (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r55.0<1>:f    r55.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r33.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   -32:w               {Compacted,I@2}
        mov (8|M0)               r88.0<1>:f    r88.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r36.0<1;0>:f      r55.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r32.0<1;0>:f      r55.0<1>:f      
        shr (8|M0)               r105.0<1>:ud  r56.0<1;1,0>:ud   4:w              
        shr (8|M0)               r103.0<1>:ud  r56.0<1;1,0>:ud   20:w              
        shr (8|M0)               r102.0<1>:ud  r56.0<1;1,0>:ud   28:w              
        shr (8|M0)               r104.0<1>:ud  r56.0<1;1,0>:ud   12:w              
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r56      r78     null:0  0x0            0x04180980           {A@1,$7} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        mov (8|M0)               r101.0<1>:f   r101.0<1;1,0>:d                  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r88.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r31.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r101.0<1>:f      {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r101.0<1>:f     
        shr (8|M0)               r101.0<1>:ud  r89.0<1;1,0>:ud   24:w               {F@1}
        shr (8|M0)               r88.0<1>:ud   r89.0<1;1,0>:ud   8:w              
        bfn.0xEA (8|M0)          r102.0<1>:ud  r102.0<1;0>:ud    r101.0<1;0>:ud    r92.3<0>:ud      {I@2} // s0|s1&s2
// send: load.ugm.d16u32: the scale bytes of two adjacent sub-blocks, from the private copy.
        send.ugm (8|M0)          r101     r74     null:0  0x0            0x04180B80           {A@1,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64.ca.ca
        and (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    48:w               {Compacted}
        mov (8|M0)               r56.0<1>:f    r56.0<4;1,0>:b                   {$7.dst}
        add (8|M0)               r102.0<1>:d   r102.0<1;1,0>:d   -32:w               {Compacted}
        mul (8|M0)               r56.0<1>:f    r92.0<0;1,0>:f    r56.0<1;1,0>:f   {Compacted,F@1}
        and (8|M0)               r55.0<1>:d    r89.0<1;1,0>:d    48:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r56.0<1>:f       {F@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r56.0<1>:f      
        shr (8|M0)               r56.0<1>:ud   r89.0<1;1,0>:ud   16:w               {F@1}
        bfn.0xF8 (8|M0)          r88.0<1>:ud   r104.0<1;0>:ud    r92.2<0;0>:ud     r88.0<1>:ud      {I@4} // s0&s1|s2
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    48:w               {Compacted,I@2}
        mov (8|M0)               r110.0<1>:w   r101.0<2;1,0>:w                  {$8.dst}
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r101     r2      null:0  0x0            0x04180980           {A@1,$9} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r103.0<1;0>:ud    r92.2<0;0>:ud     r56.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r102.0<1>:f   r102.0<1;1,0>:d                  {Compacted}
        add (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    -32:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r55.0<1>:ud   r105.0<1;0>:ud    r92.2<0;0>:ud     r55.0<1>:ud      // s0&s1|s2
        add (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    -32:w               {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r56.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@3}
        mul (8|M0)               acc3.0<1>:f   r17.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,$6.dst}
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (8|M0)               r88.0<1>:f    r88.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r56.0<1>:f       {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r56.0<1>:f      
        mov (8|M0)               r101.0<1>:f   r101.0<4;1,0>:b                  {$9.dst}
        mov (8|M0)               r55.0<1>:f    r55.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r88.0<1>:f       {F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r88.0<1>:f      
        mul (8|M0)               r101.0<1>:f   r92.0<0;1,0>:f    r101.0<1;1,0>:f  {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r55.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r55.0<1>:f      
        shr (8|M0)               r105.0<1>:ud  r57.0<1;1,0>:ud   24:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r101.0<1>:f      {F@3}
        shr (8|M0)               r54.0<1>:ud   r89.0<1;1,0>:ud   22:w              
        shr (8|M0)               r55.0<1>:ud   r89.0<1;1,0>:ud   14:w               {F@2}
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    48:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r101.0<1>:f     
        shr (8|M0)               r56.0<1>:ud   r89.0<1;1,0>:ud   6:w              
        and (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    48:w               {Compacted,I@3}
        shr (8|M0)               acc2.0<1>:ud  r57.0<1;1,0>:ud   16:w               {F@1}
        bfn.0xF8 (8|M0)          r54.0<1>:ud   r105.0<1;0>:ud    r92.2<0;0>:ud     r54.0<1>:ud      {I@4} // s0&s1|s2
        shr (8|M0)               r107.0<1>:ud  r57.0<1;1,0>:ud   8:w              
        shl (8|M0)               r88.0<1>:d    r89.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    48:w               {Compacted,I@6}
        bfn.0xF8 (8|M0)          r55.0<1>:ud   acc2.0<1;0>:ud    r92.2<0;0>:ud     r55.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    -32:w               {Compacted,I@5}
        and (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r107.0<1;0>:ud    r92.2<0;0>:ud     r56.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r54.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (8|M0)          r88.0<1>:ud   r57.0<1;0>:ud     r92.2<0;0>:ud     r88.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r55.0<1>:f    r55.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r25.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,$5.dst}
        shr (8|M0)               r104.0<1>:ud  r57.0<1;1,0>:ud   4:w              
        shr (8|M0)               r102.0<1>:ud  r57.0<1;1,0>:ud   20:w              
        shr (8|M0)               r103.0<1>:ud  r57.0<1;1,0>:ud   12:w              
        shr (8|M0)               r101.0<1>:ud  r57.0<1;1,0>:ud   28:w              
        add (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mov (8|M0)               r56.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r55.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r55.0<1>:f      
        mov (8|M0)               r57.0<4>:ub   r110.0<2;1,0>:ub                
        mov (8|M0)               r88.0<1>:f    r88.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r56.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r56.0<1>:f      
        mov (8|M0)               r57.0<1>:f    r57.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r88.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r22.0<1;0>:f      r88.0<1>:f      
        mul (8|M0)               r57.0<1>:f    r92.0<0;1,0>:f    r57.0<1;1,0>:f   {Compacted,F@3}
        shr (8|M0)               r88.0<1>:ud   r89.0<1;1,0>:ud   26:w               {F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r57.0<1>:f       {F@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r57.0<1>:f      
        shr (8|M0)               r54.0<1>:ud   r89.0<1;1,0>:ud   18:w              
        shr (8|M0)               r55.0<1>:ud   r89.0<1;1,0>:ud   10:w              
        shr (8|M0)               r56.0<1>:ud   r89.0<1;1,0>:ud   2:w              
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r89      r76     null:0  0x0            0x04180980           {A@1,$10} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        bfn.0xEA (8|M0)          r88.0<1>:ud   r101.0<1;0>:ud    r88.0<1;0>:ud     r92.3<0>:ud      // s0|s1&s2
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    48:w               {Compacted}
        and (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    48:w               {Compacted}
        add (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    -32:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r54.0<1>:ud   r102.0<1;0>:ud    r92.2<0;0>:ud     r54.0<1>:ud      {I@3} // s0&s1|s2
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    48:w               {Compacted}
        bfn.0xF8 (8|M0)          r55.0<1>:ud   r103.0<1;0>:ud    r92.2<0;0>:ud     r55.0<1>:ud      {I@4} // s0&s1|s2
        mov (8|M0)               r88.0<1>:f    r88.0<1;1,0>:d                   {Compacted,I@4}
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    -32:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r104.0<1;0>:ud    r92.2<0;0>:ud     r56.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    -32:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted,F@1}
        mov (8|M0)               r54.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@3}
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     r88.0<1;1,0>:f   {Compacted,$1.dst}
        add (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (8|M0)               r55.0<1>:f    r55.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r54.0<1>:f       {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r8.0<1;0>:f       r54.0<1>:f      
        mov (8|M0)               r89.0<1>:f    r89.0<4;1,0>:b                   {$10.dst}
        mov (8|M0)               r56.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r55.0<1>:f       {F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r7.0<1;0>:f       r55.0<1>:f      
        mul (8|M0)               r89.0<1>:f    r92.0<0;1,0>:f    r89.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r56.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r56.0<1>:f      
        mad (8|M0)               r55.0<1>:f    acc1.0<1;0>:f     acc3.0<1;0>:f     r89.0<1>:f       {F@3}
// The pair's first token: its sum reduced (sub_group_reduce_add: halves of four, two, one); lane 0 stores it.
(W)     mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mad (8|M0)               r54.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r89.0<1>:f      
(W)     mov (4|M0)               r56.0<1>:ud   r54.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r56.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r122.4<1>:f   r54.0<0;1,0>:f    r54.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r122.5<1>:f   r54.1<0;1,0>:f    r54.3<0;1,0>:f  
(W)     add (1|M0)               r56.0<1>:f    r122.4<0;1,0>:f   r122.5<0;1,0>:f  {F@1}
(~f1.1) goto (8|M0)                          L7608                  L7608                
L7576:
(W)     add3 (1|M0)              r54.0<1>:d    r5.7<0;0>:d       r122.0<0;0>:d     r92.4<0>:d      
// send: store.slm.d32x1t: gates[pair][stream][first + r] (the stream's SLM row + the token offset + row).
(W)     send.slm (1|M0)          null     r54     r56:1   0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7608:
        join (8|M0)                          L12336                                
L7624:
// The pair's second token (pair + 1 < m): its sum reduced the same way and stored.
(~f0.0) goto (8|M0)                          L7800                  L7800                
L7640:
(W)     mov (8|M0)               r54.0<1>:ud   0x0:ud                              {$6.src}
        mov (8|M0)               r54.0<1>:ud   r55.0<1;1,0>:ud                 
(W)     mov (4|M0)               r55.0<1>:ud   r54.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r55.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r54.4<1>:f    r54.0<0;1,0>:f    r54.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r54.5<1>:f    r54.1<0;1,0>:f    r54.3<0;1,0>:f  
(W)     add (1|M0)               r54.0<1>:f    r54.4<0;1,0>:f    r54.5<0;1,0>:f   {F@1}
(~f1.1) goto (8|M0)                          L7800                  L7800                
L7768:
(W)     add3 (1|M0)              r122.0<1>:d   r5.7<0;0>:d       r122.0<0;0>:d     r92.5<0>:d      
// send: store.slm.d32x1t: gates[pair + 1][stream][first + r].
(W)     send.slm (1|M0)          null     r122    r54:1   0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7800:
        join (8|M0)                          L12336                                
// The second row of the step (first + r + 1), as the first.
L7816:
(W)     or (1|M0)                r92.6<1>:d    r82.6<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$4.src}
(W)     add3 (1|M0)              r122.0<1>:d   r96.6<0;0>:d      r96.7<0;0>:d      r92.6<0>:d       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r122.0<0;1,0>:ud  0xD4:uw              {I@1}
(W)     mach (1|M0)              r55.0<1>:ud   r122.0<0;1,0>:ud  0xD4:ud              {AccWrEn}
(W)     mov (1|M0)               r54.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$6.src}
(W)     addc (1|M0)              r101.0<1>:ud  r54.0<0;1,0>:ud   r96.5<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r54.2<2>:d    r101.0<0;1,0>:d                  {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add3 (1|M0)              r96.3<1>:ud   r122.0<0;0>:ud    r55.0<0;0>:ud     r96.4<0>:ud      {I@2}
(W)     addc (1|M0)              r122.0<1>:ud  r101.0<0;1,0>:ud  0xD0:ud              {AccWrEn}
(W)     mov (1|M0)               r54.3<2>:f    r96.3<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r54.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r88.0<1>:ud   r54.2<1;1,0>:ud                  {F@1}
(W)     add (1|M0)               r54.1<2>:ud   r54.0<0;1,0>:ud   r96.3<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r54.0<2>:f    r122.0<0;1,0>:f                  {Compacted,I@1}
// send: load.ugm.d16u32: the second row's d.
(W)     send.ugm (1|M0)          r122     r54     null:0  0x0            0x04100B80           {A@1,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        sync.nop                             null                             {Compacted,$12.src}
// send: load.ugm.d32x32t: the second row's nibble bytes, r54-r57.
(W)     send.ugm (1|M0)          r54      r88     null:0  0x0            0x0240E580           {$13} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r88.0<1>:ud   r101.0<0;1,0>:ud  0x80:ud              {AccWrEn,$13.src}
(W)     mov (1|M0)               r89.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r88.2<2>:d    r88.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r88.3<2>:ud   r89.0<0;1,0>:ud   r96.3<0;1,0>:ud  {I@2}
(W)     addc (1|M0)              r101.0<1>:ud  r101.0<0;1,0>:ud  0xC0:ud              {AccWrEn}
(W)     mov (2|M0)               r102.0<1>:ud  r88.2<1;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r92.0<2>:f    r101.0<0;1,0>:f                  {Compacted,I@2}
        sync.nop                             null                             {Compacted,I@1}
// send: load.ugm.d32x16t: the second row's high-bit bytes, r88-r89.
(W)     send.ugm (1|M0)          r88      r102    null:0  0x0            0x0220D580           {$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r102.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$14.src}
(W)     add (1|M0)               r92.1<2>:ud   r102.0<0;1,0>:ud  r96.3<0;1,0>:ud  {I@1}
// send: load.ugm.d32x4t: the second row's 16 scales, into r82.
(W)     send.ugm (1|M0)          r82      r92     null:0  0x0            0x0210B580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r92.0<1>:f    r122.0<0;1,0>:hf                 {$12.dst}
        shr (8|M0)               acc0.0<1>:ud  r54.0<1;1,0>:ud   8:w               {$13.dst}
        shr (8|M0)               r110.0<1>:ud  r54.0<1;1,0>:ud   16:w              
        shr (8|M0)               acc2.0<1>:ud  r54.0<1;1,0>:ud   24:w              
        shr (8|M0)               r106.0<1>:ud  r54.0<1;1,0>:ud   4:w              
        shr (8|M0)               r105.0<1>:ud  r54.0<1;1,0>:ud   12:w              
        shr (8|M0)               r104.0<1>:ud  r54.0<1;1,0>:ud   20:w              
        shr (8|M0)               r103.0<1>:ud  r54.0<1;1,0>:ud   28:w              
(W)     bfn.0xF8 (1|M0)          r122.0<1>:ud  r96.2<0;0>:ud     r92.7<0;0>:ud     r92.6<0>:ud      {F@1} // s0&s1|s2
        shl (8|M0)               r101.0<1>:d   r88.0<1;1,0>:d    4:w               {Compacted,$14.dst}
        shr (8|M0)               r109.0<1>:ud  r88.0<1;1,0>:ud   4:w              
        and (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   48:w               {Compacted,I@2}
        shr (8|M0)               r107.0<1>:ud  r88.0<1;1,0>:ud   20:w              
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r54.0<1;0>:ud     r92.2<0;0>:ud     r101.0<1>:ud     {I@2} // s0&s1|s2
// send: store.ugm.d32x4t: the second row's scales to the private copy.
(W)     send.ugm (1|M0)          null     r96     r82:1   0x0            0x020EB584           {$15} // wr:1+1, rd:0; store.ugm.d32x4t.a64.wb.wb
        shr (8|M0)               r108.0<1>:ud  r88.0<1;1,0>:ud   12:w              
        and (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   48:w               {Compacted}
        and (8|M0)               r107.0<1>:d   r107.0<1;1,0>:d   48:w               {Compacted,I@4}
        and (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   48:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r109.0<1>:ud  acc0.0<1;0>:ud    r92.2<0;0>:ud     r109.0<1>:ud     {I@3} // s0&s1|s2
        bfn.0xF8 (8|M0)          r107.0<1>:ud  acc2.0<1;0>:ud    r92.2<0;0>:ud     r107.0<1>:ud     {I@3} // s0&s1|s2
        bfn.0xF8 (8|M0)          r108.0<1>:ud  r110.0<1;0>:ud    r92.2<0;0>:ud     r108.0<1>:ud     {I@3} // s0&s1|s2
        add (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   -32:w               {Compacted,I@3}
        add (8|M0)               r107.0<1>:d   r107.0<1;1,0>:d   -32:w               {Compacted,I@3}
        add (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   -32:w               {Compacted,I@3}
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   -32:w               {Compacted}
        mov (8|M0)               r108.0<1>:f   r108.0<1;1,0>:d                  {Compacted,I@2}
        mov (8|M0)               r101.0<1>:f   r101.0<1;1,0>:d                  {Compacted,I@1}
        shr (8|M0)               r110.0<1>:ud  r55.0<1;1,0>:ud   8:w              
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r54      r90     null:0  0x0            0x04180980           {$2} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        mov (8|M0)               r54.0<1>:f    r54.0<4;1,0>:b                   {$2.dst}
        mul (8|M0)               r102.0<1>:f   r92.0<0;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@1}
        mov (8|M0)               r54.0<1>:f    r109.0<1;1,0>:d                  {Compacted}
        mov (8|M0)               r109.0<1>:f   r107.0<1;1,0>:d                  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,F@1}
        mul (8|M0)               acc3.0<1>:f   r69.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r68.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r71.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r67.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               r107.0<1>:f   r82.7<0;0>:f      acc2.0<1;0>:f     r102.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r82.7<0;0>:f      acc3.0<1;0>:f     r102.0<1>:f      {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r88.0<1;1,0>:ud   24:w              
        shr (8|M0)               r108.0<1>:ud  r88.0<1;1,0>:ud   16:w               {F@7}
        bfn.0xEA (8|M0)          r103.0<1>:ud  r103.0<1;0>:ud    acc0.0<1;0>:ud    r92.3<0>:ud      // s0|s1&s2
        sync.nop                             null                             {Compacted,F@1}
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r102     r86     null:0  0x0            0x04180980           {$7} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               r109.0<1>:ud  r88.0<1;1,0>:ud   8:w              
        and (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   48:w               {Compacted,I@3}
        add (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   -32:w               {Compacted,I@3}
        and (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   48:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r108.0<1>:ud  r104.0<1;0>:ud    r92.2<0;0>:ud     r108.0<1>:ud     {I@3} // s0&s1|s2
        and (8|M0)               r101.0<1>:d   r88.0<1;1,0>:d    48:w               {Compacted}
        mov (8|M0)               r103.0<1>:f   r103.0<1;1,0>:d                  {Compacted,I@4}
        bfn.0xF8 (8|M0)          r109.0<1>:ud  r105.0<1;0>:ud    r92.2<0;0>:ud     r109.0<1>:ud     {I@3} // s0&s1|s2
        add (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   -32:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r106.0<1;0>:ud    r92.2<0;0>:ud     r101.0<1>:ud     {I@3} // s0&s1|s2
        add (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   -32:w               {Compacted,I@3}
        mov (8|M0)               r105.0<1>:f   r108.0<1;1,0>:d                  {Compacted,I@3}
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted}
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   -32:w               {Compacted,I@2}
        mov (8|M0)               r104.0<1>:f   r109.0<1;1,0>:d                  {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r105.0<1>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r105.0<1>:f     
        mov (8|M0)               r102.0<1>:f   r102.0<4;1,0>:b                  {$7.dst}
        mov (8|M0)               r101.0<1>:f   r101.0<1;1,0>:d                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r104.0<1>:f      {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               r102.0<1>:f   r92.0<0;1,0>:f    r102.0<1;1,0>:f  {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r101.0<1>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r101.0<1>:f     
        shl (8|M0)               r103.0<1>:d   r88.0<1;1,0>:d    2:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     acc1.0<1;0>:f     r102.0<1>:f      {F@3}
        shr (8|M0)               r54.0<1>:ud   r88.0<1;1,0>:ud   22:w              
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   48:w               {Compacted,I@2}
        shr (8|M0)               acc2.0<1>:ud  r55.0<1;1,0>:ud   24:w               {F@1}
        shr (8|M0)               r101.0<1>:ud  r88.0<1;1,0>:ud   14:w              
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    48:w               {Compacted,I@4}
        shr (8|M0)               r109.0<1>:ud  r55.0<1;1,0>:ud   16:w              
        shr (8|M0)               r105.0<1>:ud  r55.0<1;1,0>:ud   20:w              
        shr (8|M0)               r104.0<1>:ud  r55.0<1;1,0>:ud   28:w              
        mad (8|M0)               acc0.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r102.0<1>:f      {Compacted}
        bfn.0xF8 (8|M0)          r103.0<1>:ud  r55.0<1;0>:ud     r92.2<0;0>:ud     r103.0<1>:ud     {I@7} // s0&s1|s2
        shr (8|M0)               r107.0<1>:ud  r55.0<1;1,0>:ud   4:w               {F@1}
        shr (8|M0)               r106.0<1>:ud  r55.0<1;1,0>:ud   12:w              
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r55      r84     null:0  0x0            0x04180980           {A@1,$8} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        and (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   48:w               {Compacted}
        bfn.0xF8 (8|M0)          r54.0<1>:ud   acc2.0<1;0>:ud    r92.2<0;0>:ud     r54.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r102.0<1>:ud  r88.0<1;1,0>:ud   6:w              
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r109.0<1;0>:ud    r92.2<0;0>:ud     r101.0<1>:ud     {I@3} // s0&s1|s2
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    -32:w               {Compacted,I@3}
        and (8|M0)               r102.0<1>:d   r102.0<1;1,0>:d   48:w               {Compacted,I@3}
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   -32:w               {Compacted,I@3}
        mov (8|M0)               r54.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@3}
        bfn.0xF8 (8|M0)          r102.0<1>:ud  r110.0<1;0>:ud    r92.2<0;0>:ud     r102.0<1>:ud     {I@2} // s0&s1|s2
        mov (8|M0)               r101.0<1>:f   r101.0<1;1,0>:d                  {Compacted,I@2}
        mul (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@2}
        add (8|M0)               r102.0<1>:d   r102.0<1;1,0>:d   -32:w               {Compacted,I@1}
        mul (8|M0)               acc3.0<1>:f   r61.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        add (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   -32:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r101.0<1>:f      {F@3}
        mov (8|M0)               r102.0<1>:f   r102.0<1;1,0>:d                  {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r101.0<1>:f     
        mov (8|M0)               r55.0<1>:f    r55.0<4;1,0>:b                   {$8.dst}
        mov (8|M0)               r103.0<1>:f   r103.0<1;1,0>:d                  {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r102.0<1>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               r55.0<1>:f    r92.0<0;1,0>:f    r55.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r103.0<1>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r58.0<1;0>:f      r103.0<1>:f     
        shr (8|M0)               r103.0<1>:ud  r88.0<1;1,0>:ud   2:w               {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r55.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r55.0<1>:f      
        shr (8|M0)               acc2.0<1>:ud  r88.0<1;1,0>:ud   26:w               {A@1}
        shr (8|M0)               r101.0<1>:ud  r88.0<1;1,0>:ud   18:w              
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   48:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r104.0<1>:ud  r104.0<1;0>:ud    acc2.0<1;0>:ud    r92.3<0>:ud      // s0|s1&s2
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r55      r80     null:0  0x0            0x04180980           {$9} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        shr (8|M0)               r102.0<1>:ud  r88.0<1;1,0>:ud   10:w              
        and (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r103.0<1>:ud  r107.0<1;0>:ud    r92.2<0;0>:ud     r103.0<1>:ud     {I@4} // s0&s1|s2
        add (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   -32:w               {Compacted,I@4}
        and (8|M0)               r102.0<1>:d   r102.0<1;1,0>:d   48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r105.0<1;0>:ud    r92.2<0;0>:ud     r101.0<1>:ud     {I@4} // s0&s1|s2
        add (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   -32:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r102.0<1>:ud  r106.0<1;0>:ud    r92.2<0;0>:ud     r102.0<1>:ud     {I@3} // s0&s1|s2
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   -32:w               {Compacted,I@3}
        mov (8|M0)               r88.0<1>:f    r103.0<1;1,0>:d                  {Compacted,I@3}
        mov (8|M0)               r103.0<1>:f   r104.0<1;1,0>:d                  {Compacted}
        add (8|M0)               r102.0<1>:d   r102.0<1;1,0>:d   -32:w               {Compacted,I@2}
        mov (8|M0)               r101.0<1>:f   r101.0<1;1,0>:d                  {Compacted,I@2}
        mul (8|M0)               acc2.0<1>:f   r45.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r41.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r102.0<1>:f   r102.0<1;1,0>:d                  {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r101.0<1>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r101.0<1>:f     
        mov (8|M0)               r55.0<1>:f    r55.0<4;1,0>:b                   {$9.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r102.0<1>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r39.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               r55.0<1>:f    r92.0<0;1,0>:f    r55.0<1;1,0>:f   {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r88.0<1>:f      
        shr (8|M0)               r106.0<1>:ud  r56.0<1;1,0>:ud   24:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r55.0<1>:f       {F@3}
        shr (8|M0)               r54.0<1>:ud   r89.0<1;1,0>:ud   20:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r55.0<1>:f      
        shr (8|M0)               r55.0<1>:ud   r89.0<1;1,0>:ud   12:w               {F@1}
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    48:w               {Compacted,I@2}
        shr (8|M0)               acc2.0<1>:ud  r56.0<1;1,0>:ud   16:w              
        shr (8|M0)               r88.0<1>:ud   r89.0<1;1,0>:ud   4:w              
        and (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r54.0<1>:ud   r106.0<1;0>:ud    r92.2<0;0>:ud     r54.0<1>:ud      {I@4} // s0&s1|s2
        shl (8|M0)               r101.0<1>:d   r89.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               r108.0<1>:ud  r56.0<1;1,0>:ud   8:w              
        and (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r55.0<1>:ud   acc2.0<1;0>:ud    r92.2<0;0>:ud     r55.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    -32:w               {Compacted,I@5}
        and (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r88.0<1>:ud   r108.0<1;0>:ud    r92.2<0;0>:ud     r88.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r54.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r56.0<1;0>:ud     r92.2<0;0>:ud     r101.0<1>:ud     {I@3} // s0&s1|s2
        add (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r55.0<1>:f    r55.0<1;1,0>:d                   {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r33.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   -32:w               {Compacted,I@2}
        mov (8|M0)               r88.0<1>:f    r88.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r36.0<1;0>:f      r55.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r32.0<1;0>:f      r55.0<1>:f      
        shr (8|M0)               r105.0<1>:ud  r56.0<1;1,0>:ud   4:w              
        shr (8|M0)               r103.0<1>:ud  r56.0<1;1,0>:ud   20:w              
        shr (8|M0)               r102.0<1>:ud  r56.0<1;1,0>:ud   28:w              
        shr (8|M0)               r104.0<1>:ud  r56.0<1;1,0>:ud   12:w              
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r56      r78     null:0  0x0            0x04180980           {A@1,$10} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        mov (8|M0)               r101.0<1>:f   r101.0<1;1,0>:d                  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r88.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r31.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r101.0<1>:f      {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r101.0<1>:f     
        shr (8|M0)               r101.0<1>:ud  r89.0<1;1,0>:ud   24:w               {F@1}
        shr (8|M0)               r88.0<1>:ud   r89.0<1;1,0>:ud   8:w              
        bfn.0xEA (8|M0)          r102.0<1>:ud  r102.0<1;0>:ud    r101.0<1;0>:ud    r92.3<0>:ud      {I@2} // s0|s1&s2
// send: load.ugm.d16u32: the scale bytes of two adjacent sub-blocks, from the private copy.
        send.ugm (8|M0)          r101     r74     null:0  0x0            0x04180B80           {A@1,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64.ca.ca
        and (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    48:w               {Compacted}
        mov (8|M0)               r56.0<1>:f    r56.0<4;1,0>:b                   {$10.dst}
        add (8|M0)               r102.0<1>:d   r102.0<1;1,0>:d   -32:w               {Compacted}
        mul (8|M0)               r56.0<1>:f    r92.0<0;1,0>:f    r56.0<1;1,0>:f   {Compacted,F@1}
        and (8|M0)               r55.0<1>:d    r89.0<1;1,0>:d    48:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r56.0<1>:f       {F@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r56.0<1>:f      
        shr (8|M0)               r56.0<1>:ud   r89.0<1;1,0>:ud   16:w               {F@1}
        bfn.0xF8 (8|M0)          r88.0<1>:ud   r104.0<1;0>:ud    r92.2<0;0>:ud     r88.0<1>:ud      {I@4} // s0&s1|s2
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    48:w               {Compacted,I@2}
        mov (8|M0)               r110.0<1>:w   r101.0<2;1,0>:w                  {$12.dst}
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r101     r2      null:0  0x0            0x04180980           {A@1,$13} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r103.0<1;0>:ud    r92.2<0;0>:ud     r56.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r102.0<1>:f   r102.0<1;1,0>:d                  {Compacted}
        add (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    -32:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r55.0<1>:ud   r105.0<1;0>:ud    r92.2<0;0>:ud     r55.0<1>:ud      // s0&s1|s2
        add (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    -32:w               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r56.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@3}
        mul (8|M0)               acc3.0<1>:f   r17.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (8|M0)               r88.0<1>:f    r88.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r56.0<1>:f       {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r56.0<1>:f      
        mov (8|M0)               r101.0<1>:f   r101.0<4;1,0>:b                  {$13.dst}
        mov (8|M0)               r55.0<1>:f    r55.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r88.0<1>:f       {F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r88.0<1>:f      
        mul (8|M0)               r101.0<1>:f   r92.0<0;1,0>:f    r101.0<1;1,0>:f  {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r55.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r55.0<1>:f      
        shr (8|M0)               r105.0<1>:ud  r57.0<1;1,0>:ud   24:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r101.0<1>:f      {F@3}
        shr (8|M0)               r54.0<1>:ud   r89.0<1;1,0>:ud   22:w              
        shr (8|M0)               r55.0<1>:ud   r89.0<1;1,0>:ud   14:w               {F@2}
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    48:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r101.0<1>:f     
        shr (8|M0)               r56.0<1>:ud   r89.0<1;1,0>:ud   6:w              
        and (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    48:w               {Compacted,I@3}
        shr (8|M0)               acc2.0<1>:ud  r57.0<1;1,0>:ud   16:w               {F@1}
        bfn.0xF8 (8|M0)          r54.0<1>:ud   r105.0<1;0>:ud    r92.2<0;0>:ud     r54.0<1>:ud      {I@4} // s0&s1|s2
        shr (8|M0)               r107.0<1>:ud  r57.0<1;1,0>:ud   8:w              
        shl (8|M0)               r88.0<1>:d    r89.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    48:w               {Compacted,I@6}
        bfn.0xF8 (8|M0)          r55.0<1>:ud   acc2.0<1;0>:ud    r92.2<0;0>:ud     r55.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    -32:w               {Compacted,I@5}
        and (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r107.0<1;0>:ud    r92.2<0;0>:ud     r56.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r54.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (8|M0)          r88.0<1>:ud   r57.0<1;0>:ud     r92.2<0;0>:ud     r88.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r55.0<1>:f    r55.0<1;1,0>:d                   {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r25.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        shr (8|M0)               r104.0<1>:ud  r57.0<1;1,0>:ud   4:w              
        shr (8|M0)               r102.0<1>:ud  r57.0<1;1,0>:ud   20:w              
        shr (8|M0)               r103.0<1>:ud  r57.0<1;1,0>:ud   12:w              
        shr (8|M0)               r101.0<1>:ud  r57.0<1;1,0>:ud   28:w              
        add (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mov (8|M0)               r56.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r55.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r55.0<1>:f      
        mov (8|M0)               r57.0<4>:ub   r110.0<2;1,0>:ub                
        mov (8|M0)               r88.0<1>:f    r88.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r56.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r56.0<1>:f      
        mov (8|M0)               r57.0<1>:f    r57.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r88.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r22.0<1;0>:f      r88.0<1>:f      
        mul (8|M0)               r57.0<1>:f    r92.0<0;1,0>:f    r57.0<1;1,0>:f   {Compacted,F@3}
        shr (8|M0)               r88.0<1>:ud   r89.0<1;1,0>:ud   26:w               {F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r57.0<1>:f       {F@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r57.0<1>:f      
        shr (8|M0)               r54.0<1>:ud   r89.0<1;1,0>:ud   18:w              
        shr (8|M0)               r55.0<1>:ud   r89.0<1;1,0>:ud   10:w              
        shr (8|M0)               r56.0<1>:ud   r89.0<1;1,0>:ud   2:w              
// send: load.ugm.d8u32: one scale byte, h * 8 + 2p + lane / 4, from the private copy.
        send.ugm (8|M0)          r89      r76     null:0  0x0            0x04180980           {A@1,$14} // wr:2+0, rd:1; load.ugm.d8u32.a64.ca.ca
        bfn.0xEA (8|M0)          r88.0<1>:ud   r101.0<1;0>:ud    r88.0<1;0>:ud     r92.3<0>:ud      // s0|s1&s2
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    48:w               {Compacted}
        and (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    48:w               {Compacted}
        add (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    -32:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r54.0<1>:ud   r102.0<1;0>:ud    r92.2<0;0>:ud     r54.0<1>:ud      {I@3} // s0&s1|s2
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    48:w               {Compacted}
        bfn.0xF8 (8|M0)          r55.0<1>:ud   r103.0<1;0>:ud    r92.2<0;0>:ud     r55.0<1>:ud      {I@4} // s0&s1|s2
        mov (8|M0)               r88.0<1>:f    r88.0<1;1,0>:d                   {Compacted,I@4}
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    -32:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r104.0<1;0>:ud    r92.2<0;0>:ud     r56.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted,F@1}
        mov (8|M0)               r54.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@3}
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     r88.0<1;1,0>:f   {Compacted}
        add (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (8|M0)               r55.0<1>:f    r55.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r54.0<1>:f       {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r8.0<1;0>:f       r54.0<1>:f      
        mov (8|M0)               r89.0<1>:f    r89.0<4;1,0>:b                   {$14.dst}
        mov (8|M0)               r56.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r55.0<1>:f       {F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r7.0<1;0>:f       r55.0<1>:f      
        mul (8|M0)               r89.0<1>:f    r92.0<0;1,0>:f    r89.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r56.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r56.0<1>:f      
(W)     shl (1|M0)               r55.0<1>:d    r122.0<0;1,0>:d   2:w               {Compacted,F@4}
        mad (8|M0)               r56.0<1>:f    acc1.0<1;0>:f     acc3.0<1;0>:f     r89.0<1>:f       {F@3}
// The pair's first token for the second row, reduced and stored by lane 0.
(W)     mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mad (8|M0)               r54.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r89.0<1>:f      
(W)     mov (4|M0)               r57.0<1>:ud   r54.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r57.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r55.1<1>:f    r54.0<0;1,0>:f    r54.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r55.2<1>:f    r54.1<0;1,0>:f    r54.3<0;1,0>:f  
(W)     add (1|M0)               r54.0<1>:f    r55.1<0;1,0>:f    r55.2<0;1,0>:f   {F@1}
(~f1.1) goto (8|M0)                          L12064                  L12064                
L12032:
(W)     add3 (1|M0)              r122.0<1>:d   r5.7<0;0>:d       r55.0<0;0>:d      r92.4<0>:d      
// send: store.slm.d32x1t: gates[pair][stream][first + r + 1].
(W)     send.slm (1|M0)          null     r122    r54:1   0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12064:
        join (8|M0)                          L12336                                
L12080:
// The pair's second token (pair + 1 < m) for the second row.
(~f0.0) goto (8|M0)                          L12256                  L12256                
L12096:
(W)     mov (8|M0)               r54.0<1>:ud   0x0:ud                              {$5.src}
        mov (8|M0)               r54.0<1>:ud   r56.0<1;1,0>:ud                 
(W)     mov (4|M0)               r56.0<1>:ud   r54.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r56.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r55.1<1>:f    r54.0<0;1,0>:f    r54.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r55.2<1>:f    r54.1<0;1,0>:f    r54.3<0;1,0>:f  
(W)     add (1|M0)               r122.0<1>:f   r55.1<0;1,0>:f    r55.2<0;1,0>:f   {F@1}
(~f1.1) goto (8|M0)                          L12256                  L12256                
L12224:
(W)     add3 (1|M0)              r54.0<1>:d    r5.7<0;0>:d       r55.0<0;0>:d      r92.5<0>:d      
// send: store.slm.d32x1t: gates[pair + 1][stream][first + r + 1].
(W)     send.slm (1|M0)          null     r54     r122:1  0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12256:
        join (8|M0)                          L12336                                
L12272:
// Row loop: r += 2 while r + 1 < 7.
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r92.6<0;1,0>:ud   0x7:uw             
(~f0.1) goto (8|M0)                          L12336                  L12336                
L12304:
(W)     add (1|M0)               r82.6<1>:d    r82.6<0;1,0>:d    2:w               {$15.src}
(W)     jmpi                                 L3304                                
L12336:
        join (8|M0)                          L12408                                
L12352:
// Pair loop: pair += 2 while pair < m.
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r82.4<1>:d    r82.4<0;1,0>:d    2:w               {$11.src}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r82.4<0;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(f0.0)  goto.b (8|M0)                        L12408                  L1392                
L12408:
        join (8|M0)                          L12424                                
L12424:
// SLM fence and workgroup barrier: every subgroup's gates are written.
        sync.nop                             null                             {Compacted,$0.dst}
// send: SLM fence.
(W)     send.slm (1|M0)          r2       r83     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r2.10<1>:ub   r83.11<0;1,0>:ub                 {F@1}
// send: signal the workgroup barrier.
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@1,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Item id mixes value c = c0 + id % 32 of token t = id / 32; items with t >= m leave.
        mov (8|M0)               r8.0<1>:d     r1.0<1;1,0>:uw                  
        sync.nop                             null                             {Compacted,$1.dst}
        shr (8|M0)               r3.0<1>:ud    r8.0<1;1,0>:ud    5:w               {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<1;1,0>:ud    r5.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L15824                  L15824                
// Per stream s: load.slm.d32 of gates[t][s][j], load.ugm.d32 of residual[t][s][c] and w[s][c], and the token's
// norms[t][0..3] (load.ugm.d32x4); sigmoid as 1 / (1 + exp(-gate)) with exp clamped at +-105 and the IEEE
// division sequence; the four streams' products summed in order, times 0.25.
L12592:
        shl (8|M0)               r2.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,$7.src}
(W)     mov (1|M0)               r5.5<1>:d     31:w                              
        mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    r5.8<0;1,0>:uw   {I@2}
        mach (8|M0)              r7.0<1>:ud    r2.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r122.6<0;0>:ud    r8.0<1;0>:ud      r5.5<0>:ud       {I@3} // s0|s1&s2
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.5<1>:d     r5.4<0;1,0>:d     1:w              
        shl (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r10.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r7.0<1>:ud    r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted}
        add3 (8|M0)              r13.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r4.5<0>:ud       {I@2}
        addc (8|M0)              r15.0<1>:ud   r7.0<1;1,0>:ud    r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted}
        add (8|M0)               r10.0<1>:d    r5.4<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r5.0<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r6.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r25.0<1>:ud   r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r12.0<1>:d    r5.5<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r7.0<1;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r18.0<1>:ud   r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r29.0<1>:ud   r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        shl (8|M0)               r6.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,I@6}
        mad (8|M0)               r11.0<1>:d    r2.0<1;0>:d       r5.4<0;0>:d       3:w              
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r31.0<1>:ud   r7.0<1;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r14.0<1>:ud   r14.0<1;0>:ud     r13.0<1;0>:ud     r18.0<1>:ud     
        shl (8|M0)               r20.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@5}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r32.0<1>:ud   r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        and (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     31:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r3.0<1;1,0>:d     9:w               {Compacted}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M0)               r8.1<2>:ud    r14.0<1;1,0>:ud                  {I@7}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   2:w              
        mov (8|M0)               r8.0<2>:d     r15.0<1;1,0>:d                  
        addc (8|M0)              r30.0<1>:ud   r7.0<1;1,0>:ud    r20.0<1;1,0>:ud  {AccWrEn,Compacted,I@7}
        add (8|M0)               r14.1<2>:ud   r17.0<1;1,0>:ud   r5.1<0;1,0>:ud  
        mov (8|M0)               r14.0<2>:d    r19.0<1;1,0>:d                  
        add3 (8|M0)              r19.0<1>:ud   r16.0<1;0>:ud     r13.0<1;0>:ud     r10.0<1>:ud     
// send: load.ugm.d32: residual[t][s][c] or w[s][c] of one stream.
        send.ugm (8|M0)          r35      r8      null:0  0x0            0x04100580           {A@5,$8} // wr:2+0, rd:1; load.ugm.d32.a64
// send: load.ugm.d32x4: norms[t][0..3].
        send.ugm (8|M0)          r6       r14     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r21.0<1>:ud   r21.0<1;0>:ud     r13.0<1;0>:ud     r22.0<1>:ud     
        or (8|M0)                r12.0<1>:d    r24.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r23.0<1;0>:ud     r18.0<1;0>:ud     r4.7<0>:ud      
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r14.1<2>:ud   r19.0<1;1,0>:ud                  {I@5}
        mov (8|M0)               r16.0<2>:d    r25.0<1;1,0>:d                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r14.0<2>:d    r26.0<1;1,0>:d                  
// send: load.ugm.d32: residual[t][s][c] or w[s][c] of one stream.
        send.ugm (8|M0)          r34      r16     null:0  0x0            0x04100580           {A@3,$10} // wr:2+0, rd:1; load.ugm.d32.a64
// send: load.ugm.d32: residual[t][s][c] or w[s][c] of one stream.
        send.ugm (8|M0)          r33      r14     null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$10.src}
// send: load.slm.d32: gates[t][s][j] of one stream.
        send.slm (8|M0)          r16      r12     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r18.1<2>:ud   r28.0<1;0>:ud     r10.0<1;0>:ud     r4.7<0>:ud      
        or (8|M0)                r17.0<1>:d    r12.0<1;1,0>:d    128:w               {Compacted}
        mov (8|M0)               r14.1<2>:ud   r21.0<1;1,0>:ud                  {$12.src}
        mov (8|M0)               r18.0<2>:d    r29.0<1;1,0>:d                  
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r13.0<1;0>:ud     r11.0<1>:ud     
        mov (8|M0)               r14.0<2>:d    r31.0<1;1,0>:d                  
// send: load.ugm.d32: residual[t][s][c] or w[s][c] of one stream.
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04100580           {A@3,$14} // wr:2+0, rd:1; load.ugm.d32.a64
// send: load.ugm.d32: residual[t][s][c] or w[s][c] of one stream.
        send.ugm (8|M0)          r26      r14     null:0  0x0            0x04100580           {A@1,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$0.src}
// send: load.slm.d32: gates[t][s][j] of one stream.
        send.slm (8|M0)          r15      r17     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r18.1<2>:ud   r10.0<1;1,0>:ud                  {$14.src}
        or (8|M0)                r10.0<1>:d    r12.0<1;1,0>:d    256:w               {Compacted}
        addc (8|M0)              r23.0<1>:ud   r20.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
// send: load.slm.d32: gates[t][s][j] of one stream.
        send.slm (8|M0)          r14      r10     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r18.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        or (8|M0)                r10.0<1>:d    r12.0<1;1,0>:d    384:w               {Compacted,$2.src}
// send: load.ugm.d32: residual[t][s][c] or w[s][c] of one stream.
        send.ugm (8|M0)          r24      r18     null:0  0x0            0x04100580           {A@3,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r20.1<2>:ud   r27.0<1;0>:ud     r22.0<1;0>:ud     r4.7<0>:ud      
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r18.1<2>:ud   r13.0<1;0>:ud     r11.0<1;0>:ud     r4.7<0>:ud       {I@3}
// send: load.slm.d32: gates[t][s][j] of one stream.
        send.slm (8|M0)          r13      r10     null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -1.442695e+00:f               {$13.dst}
(W)     mov (1|M0)               r5.0<1>:f     0xBF317200:f                              
        rndz (8|M0)              r10.0<1>:f    acc0.0<1;1,0>:f                  {Compacted,$11.src}
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    -1.442695e+00:f               {$1.dst}
(W)     mov (1|M0)               r5.1<1>:f     0xB5BFBE8E:f                              
        mov (8|M0)               r18.0<2>:d    r23.0<1;1,0>:d                  
        mul (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    -1.442695e+00:f               {$2.dst}
        mad (8|M0)               acc2.0<1>:f   -r16.0<1;0>:f     r10.0<1;0>:f      r5.0<0>:f        {Compacted,F@4}
        rndz (8|M0)              r11.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// send: load.ugm.d32: residual[t][s][c] or w[s][c] of one stream.
        send.ugm (8|M0)          r22      r18     null:0  0x0            0x04100580           {$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r20.0<2>:d    r32.0<1;1,0>:d                  
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r5.1<0>:f        {Compacted,F@4}
        rndz (8|M0)              r19.0<1>:f    acc1.0<1;1,0>:f                  {Compacted,$13.src}
        mad (8|M0)               acc1.0<1>:f   -r15.0<1;0>:f     r11.0<1;0>:f      r5.0<0>:f        {Compacted,F@3}
        mul (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    -1.442695e+00:f               {$11.dst}
        sync.nop                             null                             {Compacted,I@1}
// send: load.ugm.d32: residual[t][s][c] or w[s][c] of one stream.
        send.ugm (8|M0)          r25      r20     null:0  0x0            0x04100580           {$1} // wr:2+0, rd:1; load.ugm.d32.a64
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   -r14.0<1;0>:f     r19.0<1;0>:f      r5.0<0>:f        {Compacted,F@5}
        rndz (8|M0)              r18.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        math.exp (8|M0)          r12.0<1>:f    r10.0<1;1,0>:f                   {$2}
        mul (8|M0)               r17.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$1.src}
        math.exp (8|M0)          r21.0<1>:f    r4.0<1;1,0>:f                    {@5,$6}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   -r13.0<1;0>:f     r18.0<1;0>:f      r5.0<0>:f        {Compacted,F@3}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r16.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {$4}
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f               {$2.src}
        math.exp (8|M0)          r20.0<1>:f    r17.0<1;1,0>:f                   {@5,$15}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r5.1<0>:f        {Compacted}
        math.exp (8|M0)          r4.0<1>:f     r19.0<1;1,0>:f                   {$5}
        cmp (8|M0)    (lt)f0.1   null<1>:f     r16.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r15.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$2.dst}
        math.exp (8|M0)          r19.0<1>:f    r10.0<1;1,0>:f                   {@5,$2}
        mul (8|M0)               r17.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f               {$15.src}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r14.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r12.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r10.0<1>:f    r18.0<1;1,0>:f                   {$3}
(f1.1)  mov (8|M0)               r12.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:f     r15.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r18.0<1>:f    r17.0<1;1,0>:f                   {@6,$8}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     r19.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(~f0.1) sel (8|M0)               r17.0<1>:f    r12.0<1;1,0>:f    inf:f               {F@4}
(f1.0)  mov (8|M0)               r11.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r14.0<1;1,0>:f    -105.0:f              
        add (8|M0)               r4.0<1>:f     acc1.0<1;1,0>:f   1.0:f               {Compacted}
(~f1.1) sel (8|M0)               r19.0<1>:f    r11.0<1;1,0>:f    inf:f               {F@3}
(f0.0)  mov (8|M0)               r4.0<1>:f     1.0:f                              
        and (8|M0)    (eq)f1.1   r11.0<1>:d    r17.0<1;1,0>:d    2139095040:d               {F@2}
(W)     mov (1|M0)               r5.1<1>:f     0x4F800000:f                               {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r13.0<1;1,0>:f    105.0:f              
(~f1.0) sel (8|M0)               r16.0<1>:f    r4.0<1;1,0>:f     inf:f               {F@3}
        and (8|M0)    (eq)f1.0   r4.0<1>:d     r19.0<1;1,0>:d    2139095040:d               {F@1}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$3.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r13.0<1;1,0>:f    -105.0:f              
(f1.1)  sel (8|M0)               r13.0<1>:f    r5.1<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0x64000000:ud              {A@1}
        add (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r5.10<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:f    1.0:f                              
(f1.1)  mov (8|M0)               r13.0<1>:f    0x2F800000:f                              
(~f0.0) sel (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f    inf:f               {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r5.10<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r11.0<1;1,0>:d    0:w               {Compacted,F@1}
(W)     mov (1|M0)               r5.0<1>:hf    0x1:hf                             
        cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<1;1,0>:d     0:w              
(f1.1)  sel (8|M0)               r14.0<1>:f    r5.1<0;1,0>:f     1.0:f              
(f0.0)  sel (8|M0)               r20.0<1>:uw   r5.0<0;1,0>:uw    0x0:uw              {F@2}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r4.0<1;1,0>:ud    0x64000000:ud              {F@1}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r16.0<1;1,0>:d    2139095040:d              
        and (8|M0)    (eq)f0.1   null<1>:d     r17.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               r5.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r23.0<1>:uw   r5.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f1.0   r4.0<1>:d     r18.0<1;1,0>:d    2139095040:d              
(f1.1)  mov (8|M0)               r14.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.1)  sel (8|M0)               r12.0<1>:uw   r5.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r19.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               r5.10<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f1.0   null<1>:d     r16.0<1;1,0>:d    8388607:d              
(f0.0)  sel (8|M0)               r15.0<1>:f    r5.1<0;1,0>:f     1.0:f              
(f1.1)  mov (8|M0)               r15.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.1<1>:uw    r5.10<0;1,0>:uw                  {A@1}
(f0.1)  sel (8|M0)               r21.0<1>:uw   r5.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f0.0   null<1>:uw    r20.0<1;1,0>:uw   r12.0<1;1,0>:uw 
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  sel (8|M0)               r20.0<1>:uw   r5.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f1.0   null<1>:d     r18.0<1;1,0>:d    8388607:d              
(f1.1)  sel (8|M0)               r12.0<1>:f    r5.1<0;1,0>:f     1.0:f               {I@4}
(W)     mov (1|M0)               f1.1<1>:uw    r5.1<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r23.0<1;1,0>:uw   r21.0<1;1,0>:uw 
(f0.1)  sel (8|M0)               r29.0<1>:uw   r5.0<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.11<1>:uw   f1.0<0;1,0>:uw                  
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r4.0<1;1,0>:ud    0x64000000:ud             
(W)     mov (1|M0)               r5.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r5.11<0;1,0>:uw                  {I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<1;1,0>:d     0:w              
(W)     mov (1|M0)               r5.12<1>:uw   f0.1<0;1,0>:uw                  
        mul (8|M0)               r11.0<1>:f    r17.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
(f1.1)  sel (8|M0)               r23.0<1>:uw   r5.0<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.1<1>:uw    r5.12<0;1,0>:uw                  {I@2}
        mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$9.dst}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        or (8|M0)     (ne)f0.1   null<1>:uw    r29.0<1;1,0>:uw   r20.0<1;1,0>:uw 
        sync.nop                             null                             {Compacted,F@2}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {$2}
(f1.0)  sel (8|M0)               r27.0<1>:uw   r5.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r10.0<1>:f    r19.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted,$10.dst}
(f1.1)  mov (8|M0)               r12.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r27.0<1;1,0>:uw   r23.0<1;1,0>:uw  {I@1}
(W)     not (1|M0)               f1.1<1>:uw    r5.1<0;1,0>:uw                   {F@1}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {$8}
        mul (8|M0)               r7.0<1>:f     r26.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$0.dst}
        mul (8|M0)               r6.0<1>:f     r16.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    acc0.0<1;1,0>:f  {$2.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r17.0<1;1,0>:f  
        mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    r5.8<0;1,0>:uw   {F@1}
        mul (8|M0)               r9.0<1>:f     r24.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$7.dst}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r6.0<1>:f     r6.0<1;1,0>:f                    {$9}
        mul (8|M0)               r4.0<1>:f     r18.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r20.0<1;1,0>:f    r19.0<1;1,0>:f   {I@4}
        mul (8|M0)               r11.0<1>:f    acc3.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mach (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,Compacted}
        mul (8|M0)               acc3.0<1>:f   r7.0<1;1,0>:f     r25.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r22.0<1;1,0>:f   {Compacted,F@6}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@6,$10}
(f0.0)  mov (8|M0)               r11.0<1>:f    1.0:f                              
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@4}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc3.0<1;1,0>:f   r16.0<1;1,0>:f   {I@5}
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc3.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@5}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {I@3}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    0.0:f               {Compacted,F@5}
        addc (8|M0)              r3.0<1>:ud    r7.0<1;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(f1.1)  mov (8|M0)               r10.0<1>:f    1.0:f                              
        mul (8|M0)               acc2.0<1>:f   r4.0<1;1,0>:f     acc2.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     r15.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud  
        shl (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,A@2}
(f0.1)  mov (8|M0)               r6.0<1>:f     1.0:f                              
        mul (8|M0)               r4.0<1>:f     acc2.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@2}
(f1.0)  mov (8|M0)               r4.0<1>:f     1.0:f                              
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,A@2}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        add (8|M0)               acc2.0<1>:f   r6.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r3.0<1>:f     acc2.0<1;1,0>:f   0.25:f               {Compacted,I@2}
        add3 (8|M0)              r6.1<2>:ud    r8.0<1;0>:ud      r2.0<1;0>:ud      r5.3<0>:ud       {A@1}
        mov (8|M0)               r6.0<2>:d     r9.0<1;1,0>:d                   
// send: store.ugm.d32: mixed[t][c].
        send.ugm (8|M0)          null     r6      r3:1    0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
L15824:
        join (8|M0)                          L15840                                
// Exit: the thread ends.
L15840:
(W)     mov (8|M0)               r112.0<1>:f   r83.0<1;1,0>:f                   {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15864:
(W)     mov (16|M0)              null<1>:ud    0xDC65C643:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9D4EFD5A:ud                             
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
