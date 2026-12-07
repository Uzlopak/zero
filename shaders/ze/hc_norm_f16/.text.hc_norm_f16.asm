// hc_norm_f16(x, w, words, low, norms, width, epsilon, streams, flags): one group of 128 per row g (a token's
// stream); norms[g] = r = rsqrt(sum(x[g]^2) / width + epsilon), summed exactly as hc_norm sums it, then the
// normed values (x[g][i] * r) * w[g % streams][i] as FP16 pairs: pair p of the row to words[g * width / 2 + p],
// and with flags bit 1 the pair's FP16 rounding errors v - FP16(v), as FP16, to low at the same index.
// SIMD16 on SIMD8 hardware, stateless 64-bit addressing. Baseline ../hc_norm_f16.cl.
// Registers: r4.0:1 x, r4.2:3 w, r4.4:5 words, r4.6:7 low, r5.0:1 norms, r5.2 width, r5.3 epsilon, r5.4 streams,
// r5.5 flags, r5.7 = g. After the prologue r75 (high r5.4) = &x[g][0], r87 (high r5.6) = &w[g % streams][0],
// r12 the work-item's sum of squares, r78 = r, r83 (high r5.0) = &words[g * width / 2], r85 (high r5.1) = &low[...].
// Prologue block reads: local ids, then the arguments and work-group sizes.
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
(W)     mov (8|M0)               r74.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
// g % streams through a float reciprocal with a correction step (streams 0 gives -1).
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.4<0;1,0>:d     0:w               {A@1}
(W)     mov (1|M0)               r5.7<1>:d     r74.1<0;1,0>:d                   {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r67.0<1>:d    r5.7<0;1,0>:d     r5.2<0;1,0>:d   
(~f1.1) goto (16|M0)                         L416                  L416                
L384:
(W)     mov (1|M0)               r67.1<1>:d    -1:w                              
        goto (16|M0)                         L416                  L872                
L416:
        join (16|M0)                         L872                                
L432:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.7<1>:f     r5.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r6.6<1>:f     r5.7<0;1,0>:ud                  
(W)     mov (1|M0)               r6.3<1>:ud    r6.7<0;1,0>:f                    {F@2}
(W)     math.inv (1|M0)          r67.2<1>:f    r6.7<0;1,0>:f                    {$3}
(W)     add (1|M0)               r67.4<1>:d    r5.4<0;1,0>:d     -r6.3<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r6.3<1>:f     0xB4C00000:f                               {Compacted,I@1}
(W)     mov (1|M0)               r6.4<1>:f     r67.4<0;1,0>:ud                  {$3.dst}
(W)     mad (1|M0)               r67.6<1>:f    r67.2<0;0>:f      r6.3<0;0>:f       r67.2<0>:f       {F@2}
(W)     mov (1|M0)               r6.3<1>:ud    r6.6<0;1,0>:f                    {F@1}
(W)     mul (1|M0)               r67.2<1>:f    r6.6<0;1,0>:f     r67.6<0;1,0>:f  
(W)     add (1|M0)               r67.5<1>:d    r5.7<0;1,0>:d     -r6.3<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r67.3<1>:ud   r67.2<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r6.5<1>:f     r67.5<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r67.2<1>:f    r67.3<0;1,0>:ud                  {I@1}
(W)     mad (1|M0)               r6.6<1>:f     r6.6<0;0>:f       r67.2<0;0>:f      -r6.7<0>:f       {F@1}
(W)     mad (1|M0)               r6.3<1>:f     r6.5<0;0>:f       r67.2<0;0>:f      -r6.4<0>:f      
(W)     add (1|M0)               r6.3<1>:f     r6.6<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r6.3<1>:f     r67.6<0;1,0>:f    r6.3<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.3<1>:ud    r6.3<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r6.3<1>:d     r6.3<0;1,0>:d     r67.3<0;1,0>:d   {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r2.0<1>:d     r6.3<0;1,0>:d     r5.4<0;1,0>:d    {$0.dst}
(W)     add (1|M0)               r6.3<1>:d     r5.7<0;1,0>:d     -r2.0<0;1,0>:d   {I@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r6.3<0;1,0>:ud    r5.4<0;1,0>:ud   {I@1}
(W&~f1.0) sel (1|M0)             r6.3<1>:d     r5.4<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r67.1<1>:d    r5.7<0;0>:d       -r2.0<0;0>:d      -r6.3<0>:d       {I@1}
L872:
        join (16|M0)                         L888                                
L888:
// r87:r5.6 = w + 4 (g % streams) width, r75:r5.4 = x + 4 g width (r67.0 = g * width).
(W)     mul (1|M0)               acc0.0<1>:d   r67.1<0;1,0>:d    r5.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r2.0<1>:d     r67.1<0;1,0>:d    r5.2<0;1,0>:d    {$0.dst}
(W)     shl (1|M0)               r6.3<1>:d     r67.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r87.0<1>:ud   r2.1<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
        mov (16|M0)              r58.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r75.0<1>:ud   r6.3<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r2.1<1>:ud    r67.0<0;1,0>:ud   30:w              
(W)     add3 (1|M0)              r5.6<1>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r4.3<0>:ud       {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r5.4<1>:ud    r2.0<0;0>:ud      r2.1<0;0>:ud      r4.1<0>:ud       {I@1}
// Enter the 16-value loop while lane + 15 * 128 < width.
        add (16|M0)              r2.0<1>:d     r58.0<1;1,0>:d    1920:w               {Compacted,$1.dst}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(f0.1)  goto (16|M0)                         L1144                  L1144                
L1104:
        mov (16|M0)              r12.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r2.0<1>:d     r58.0<1;1,0>:d                  
        goto (16|M0)                         L1144                  L4544                
L1144:
        join (16|M0)                         L4544                                
L1160:
        mov (16|M0)              r34.0<1>:d    r58.0<1;1,0>:d                  
        mov (16|M0)              r12.0<1>:f    0.0:f                               {Compacted}
// Loop: 16 values of x per work-item (i, i + 128, ...), squares summed in order.
L1184:
        shl (16|M0)              r2.0<1>:d     r34.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (16|M0)              r48.0<1>:d    r34.0<1;1,0>:d    128:w               {Compacted}
        addc (8|M0)              r56.0<1>:ud   r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M0)              r8.0<1>:d     r48.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r57.0<1>:ud   r75.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r42.0<1>:d    r34.0<1;1,0>:d    256:w               {Compacted}
        mov (8|M8)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r75.0<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r42.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r75.0<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r52.0<1>:d    r34.0<1;1,0>:d    384:w               {Compacted}
        mov (8|M8)               r86.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r54.0<1>:ud   r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r52.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r55.0<1>:ud   r75.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r44.0<1>:d    r34.0<1;1,0>:d    512:w               {Compacted}
        mov (8|M8)               r94.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r46.0<1>:ud   r75.0<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r14.0<1>:d    r44.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r47.0<1>:ud   r75.0<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r40.0<1>:d    r34.0<1;1,0>:d    640:w               {Compacted}
        mov (8|M8)               r91.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r38.0<1>:ud   r75.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r40.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r39.0<1>:ud   r75.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        add (16|M0)              r30.0<1>:d    r34.0<1;1,0>:d    768:w               {Compacted}
        mov (8|M8)               r90.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r32.0<1>:ud   r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r30.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r76.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r33.0<1>:ud   r75.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r26.0<1>:d    r34.0<1;1,0>:d    896:w               {Compacted}
        mov (8|M8)               r83.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r75.0<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r26.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r75.0<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r22.0<1>:d    r34.0<1;1,0>:d    1024:w               {Compacted}
        mov (8|M8)               r79.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r8.0<1>:ud    r34.0<1;1,0>:ud   30:w              
        shl (16|M0)              r14.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M0)               r80.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r75.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r18.0<1>:d    r34.0<1;1,0>:d    1152:w               {Compacted}
        shr (16|M0)              r48.0<1>:ud   r48.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r66.0<1>:ud   r10.0<1;0>:ud     r5.4<0;0>:ud      r8.0<1>:ud       {I@6}
        add3 (8|M8)              r61.0<1>:ud   r50.0<1;0>:ud     r5.4<0;0>:ud      r9.0<1>:ud      
        mov (8|M8)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r75.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@7}
        shr (16|M0)              r42.0<1>:ud   r42.0<1;1,0>:ud   30:w              
        shl (16|M0)              r2.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,I@7}
        mov (8|M0)               r7.1<2>:ud    r66.0<1;1,0>:ud                  {I@6}
        mov (8|M8)               r9.1<2>:ud    r61.0<1;1,0>:ud                  {I@6}
        mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r56.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r57.0<1;1,0>:d                  
        addc (8|M8)              r21.0<1>:ud   r75.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r56.0<1>:ud   r72.0<1;0>:ud     r5.4<0;0>:ud      r48.0<1>:ud     
        add3 (8|M8)              r57.0<1>:ud   r86.0<1;0>:ud     r5.4<0;0>:ud      r49.0<1>:ud     
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r48      r7      null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r52.0<1>:ud   r52.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r64.0<1>:ud   r64.0<1;0>:ud     r5.4<0;0>:ud      r42.0<1>:ud     
        add3 (8|M8)              r61.0<1>:ud   r94.0<1;0>:ud     r5.4<0;0>:ud      r43.0<1>:ud     
        add (16|M0)              r14.0<1>:d    r34.0<1;1,0>:d    1280:w               {Compacted}
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.1<2>:ud    r56.0<1;1,0>:ud                  {$4.src}
        mov (8|M8)               r9.1<2>:ud    r57.0<1;1,0>:ud                 
        addc (8|M0)              r16.0<1>:ud   r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r7.0<2>:d     r36.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r37.0<1;1,0>:d                  
        shr (16|M0)              r44.0<1>:ud   r44.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r56      r7      null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r60.0<1>:ud   r60.0<1;0>:ud     r5.4<0;0>:ud      r52.0<1>:ud     
        shl (16|M0)              r50.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.1<2>:ud    r64.0<1;1,0>:ud                  {$5.src}
        mov (8|M8)               r9.1<2>:ud    r61.0<1;1,0>:ud                 
        addc (8|M8)              r17.0<1>:ud   r75.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        mov (8|M0)               r7.0<2>:d     r54.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r55.0<1;1,0>:d                  
        add3 (8|M8)              r55.0<1>:ud   r91.0<1;0>:ud     r5.4<0;0>:ud      r53.0<1>:ud     
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r52      r7      null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        mov (8|M8)               r86.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.1<2>:ud    r60.0<1;1,0>:ud                  {$6.src}
        mov (8|M8)               r9.1<2>:ud    r55.0<1;1,0>:ud                 
        addc (8|M0)              r36.0<1>:ud   r75.0<0;1,0>:ud   r50.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r7.0<2>:d     r46.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r47.0<1;1,0>:d                  
        add3 (8|M8)              r50.0<1>:ud   r90.0<1;0>:ud     r5.4<0;0>:ud      r45.0<1>:ud     
        add3 (8|M0)              r46.0<1>:ud   r62.0<1;0>:ud     r5.4<0;0>:ud      r44.0<1>:ud     
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r60      r7      null:0  0x0            0x08200580           {A@3,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r7.1<2>:ud    r46.0<1;1,0>:ud                  {I@2}
        mov (8|M8)               r9.1<2>:ud    r50.0<1;1,0>:ud                 
        mov (8|M0)               r7.0<2>:d     r38.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r39.0<1;1,0>:d                  
        add3 (8|M0)              r38.0<1>:ud   r76.0<1;0>:ud     r5.4<0;0>:ud      r40.0<1>:ud     
        add3 (8|M8)              r39.0<1>:ud   r83.0<1;0>:ud     r5.4<0;0>:ud      r41.0<1>:ud     
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r64      r7      null:0  0x0            0x08200580           {A@3,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r26.0<1>:ud   r26.0<1;1,0>:ud   30:w              
        add (16|M0)              r2.0<1>:d     r34.0<1;1,0>:d    1408:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r7.1<2>:ud    r38.0<1;1,0>:ud                  {I@4}
        mov (8|M8)               r9.1<2>:ud    r39.0<1;1,0>:ud                  {I@4}
        mov (8|M0)               r7.0<2>:d     r32.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r33.0<1;1,0>:d                  
        add3 (8|M0)              r32.0<1>:ud   r78.0<1;0>:ud     r5.4<0;0>:ud      r30.0<1>:ud     
        add3 (8|M8)              r30.0<1>:ud   r79.0<1;0>:ud     r5.4<0;0>:ud      r31.0<1>:ud     
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r68      r7      null:0  0x0            0x08200580           {A@3,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r22.0<1>:ud   r22.0<1;1,0>:ud   30:w              
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r11.0<1>:ud   r11.0<1;0>:ud     r5.4<0;0>:ud      r27.0<1>:ud     
        shl (16|M0)              r42.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r7.1<2>:ud    r32.0<1;1,0>:ud                  {I@6}
        mov (8|M8)               r9.1<2>:ud    r30.0<1;1,0>:ud                  {I@6}
        addc (8|M8)              r37.0<1>:ud   r75.0<0;1,0>:ud   r51.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r7.0<2>:d     r28.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r29.0<1;1,0>:d                  
        add3 (8|M0)              r28.0<1>:ud   r80.0<1;0>:ud     r5.4<0;0>:ud      r26.0<1>:ud     
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r32      r7      null:0  0x0            0x08200580           {A@2,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        mov (8|M8)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r26.0<1>:ud   r82.0<1;0>:ud     r5.4<0;0>:ud      r22.0<1>:ud     
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r7.1<2>:ud    r28.0<1;1,0>:ud                  {I@4}
        mov (8|M8)               r9.1<2>:ud    r11.0<1;1,0>:ud                 
        addc (8|M0)              r44.0<1>:ud   r75.0<0;1,0>:ud   r42.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r7.0<2>:d     r24.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r25.0<1;1,0>:d                  
        add3 (8|M8)              r11.0<1>:ud   r63.0<1;0>:ud     r5.4<0;0>:ud      r23.0<1>:ud     
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r24      r7      null:0  0x0            0x08200580           {A@2,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r22.0<1>:ud   r66.0<1;0>:ud     r5.4<0;0>:ud      r18.0<1>:ud     
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.1<2>:ud    r26.0<1;1,0>:ud                  {$11.src}
        mov (8|M8)               r9.1<2>:ud    r11.0<1;1,0>:ud                  {I@5}
        addc (8|M8)              r45.0<1>:ud   r75.0<0;1,0>:ud   r43.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r7.0<2>:d     r20.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r21.0<1;1,0>:d                  
        add3 (8|M8)              r11.0<1>:ud   r86.0<1;0>:ud     r5.4<0;0>:ud      r19.0<1>:ud     
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r20      r7      null:0  0x0            0x08200580           {A@2,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r7.1<2>:ud    r22.0<1;1,0>:ud                  {$12.src}
        mov (8|M8)               r9.1<2>:ud    r11.0<1;1,0>:ud                  {I@4}
        mov (8|M0)               r7.0<2>:d     r16.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r17.0<1;1,0>:d                  
        add3 (8|M8)              r11.0<1>:ud   r47.0<1;0>:ud     r5.4<0;0>:ud      r15.0<1>:ud     
        add3 (8|M0)              r16.0<1>:ud   r54.0<1;0>:ud     r5.4<0;0>:ud      r14.0<1>:ud     
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r28      r7      null:0  0x0            0x08200580           {A@3,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r14.0<1>:ud   r40.0<1;0>:ud     r5.4<0;0>:ud      r2.0<1>:ud      
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r7.1<2>:ud    r16.0<1;1,0>:ud                  {I@2}
        mov (8|M8)               r9.1<2>:ud    r11.0<1;1,0>:ud                 
        mov (8|M0)               r7.0<2>:d     r36.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r37.0<1;1,0>:d                  
        add3 (8|M8)              r11.0<1>:ud   acc0.0<1;0>:ud    r5.4<0;0>:ud      r3.0<1>:ud      
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r40      r7      null:0  0x0            0x08200580           {A@2,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r7.1<2>:ud    r14.0<1;1,0>:ud                  {$14.src}
        mov (8|M8)               r9.1<2>:ud    r11.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r7.0<2>:d     r44.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r45.0<1;1,0>:d                  
        add (16|M0)              r30.0<1>:d    r34.0<1;1,0>:d    1664:w               {Compacted}
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r44      r7      null:0  0x0            0x08200580           {A@2,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        add (16|M0)              r8.0<1>:d     r34.0<1;1,0>:d    1536:w               {Compacted,$15.src}
        shl (16|M0)              r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r36.0<1>:ud   r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M0)              r10.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r75.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r18.0<1>:d    r34.0<1;1,0>:d    1792:w               {Compacted}
        mov (8|M8)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r75.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r75.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn}
        add (16|M0)              r14.0<1>:d    r34.0<1;1,0>:d    1920:w               {Compacted}
        mov (8|M8)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        shl (16|M0)              r26.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r75.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r38.0<1>:ud   r50.0<1;0>:ud     r5.4<0;0>:ud      r8.0<1>:ud       {I@5}
        add3 (8|M8)              r11.0<1>:ud   r43.0<1;0>:ud     r5.4<0;0>:ud      r9.0<1>:ud      
        mov (8|M8)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r75.0<0;1,0>:ud   r26.0<1;1,0>:ud  {AccWrEn,Compacted,I@7}
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        mov (8|M0)               r7.1<2>:ud    r38.0<1;1,0>:ud                  {I@5}
        mov (8|M8)               r9.1<2>:ud    r11.0<1;1,0>:ud                  {I@5}
        mov (8|M0)               r7.0<2>:d     r36.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r37.0<1;1,0>:d                  
        add3 (8|M8)              r11.0<1>:ud   r47.0<1;0>:ud     r5.4<0;0>:ud      r31.0<1>:ud     
        add3 (8|M0)              r36.0<1>:ud   r46.0<1;0>:ud     r5.4<0;0>:ud      r30.0<1>:ud     
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r75.0<0;1,0>:ud   r27.0<1;1,0>:ud  {AccWrEn}
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r72      r7      null:0  0x0            0x08200580           {A@5,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r7.1<2>:ud    r36.0<1;1,0>:ud                  {I@4}
        mov (8|M8)               r9.1<2>:ud    r11.0<1;1,0>:ud                 
        mov (8|M0)               r7.0<2>:d     r22.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r23.0<1;1,0>:d                  
        add3 (8|M8)              r11.0<1>:ud   r43.0<1;0>:ud     r5.4<0;0>:ud      r19.0<1>:ud     
        add3 (8|M0)              r22.0<1>:ud   r42.0<1;0>:ud     r5.4<0;0>:ud      r18.0<1>:ud     
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r36      r7      null:0  0x0            0x08200580           {A@4,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r7.1<2>:ud    r22.0<1;1,0>:ud                  {I@2}
        mov (8|M8)               r9.1<2>:ud    r11.0<1;1,0>:ud                 
        mov (8|M0)               r7.0<2>:d     r16.0<1;1,0>:d                  
        add3 (8|M0)              r22.0<1>:ud   r30.0<1;0>:ud     r5.4<0;0>:ud      r14.0<1>:ud     
        mov (8|M8)               r9.0<2>:d     r17.0<1;1,0>:d                  
        add3 (8|M8)              r11.0<1>:ud   acc0.0<1;0>:ud    r5.4<0;0>:ud      r15.0<1>:ud     
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r16      r7      null:0  0x0            0x08200580           {A@2,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r7.1<2>:ud    r22.0<1;1,0>:ud                  {$2.src}
        mov (8|M8)               r9.1<2>:ud    r11.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r7.0<2>:d     r2.0<1;1,0>:d                   
        mov (8|M8)               r9.0<2>:d     r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   r12.0<1;0>:f      r48.0<1;0>:f      r48.0<1>:f       {Compacted,F@1}
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r76      r7      null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r56.0<1>:f       {$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r52.0<1>:f       {$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r60.0<1>:f       {$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r68.0<1>:f       {$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r32.0<1>:f       {$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r24.0<1>:f       {$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r20.0<1>:f       {$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r28.0<1>:f       {$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r40.0<1>:f       {$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r44.0<1>:f       {$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r72.0<1>:f       {$0.dst}
// Next 16 values while i + 15 * 128 < width.
        add (16|M0)              r2.0<1>:d     r34.0<1;1,0>:d    3968:w              
        cmp (16|M0)   (lt)f0.1   null<1>:d     r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r36.0<1>:f       {$1.dst}
        add (16|M0)              r8.0<1>:d     r34.0<1;1,0>:d    2048:w               {$3.src}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r16.0<1>:f       {$2.dst}
        mad (16|M0)              r12.0<1>:f    acc0.0<1;0>:f     r76.0<1;0>:f      r76.0<1>:f       {$3.dst}
        mov (16|M0)              r2.0<1>:f     r8.0<1;1,0>:f                    {Compacted,I@1}
(~f0.1) goto (16|M0)                         L4544                  L4544                
L4520:
        mov (16|M0)              r34.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
(W)     jmpi                                 L1184                                
L4544:
        join (16|M0)                         L4560                                
L4560:
// Remainder loop, one value per trip.
        cmp (16|M0)   (lt)f0.0   null<1>:d     r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {F@2}
(~f0.0) goto (16|M0)                         L4824                  L4824                
L4592:
        shl (16|M0)              r18.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r10.0<1>:ud   r75.0<0;1,0>:ud   r18.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r20.0<1>:ud   r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r11.0<1>:ud   r75.0<0;1,0>:ud   r19.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r8.0<1>:ud    r8.0<1;0>:ud      r5.4<0;0>:ud      r20.0<1>:ud      {I@2}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     128:w               {Compacted}
        mov (8|M0)               r14.1<2>:ud   r8.0<1;1,0>:ud                   {I@2}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r14.0<2>:d    r10.0<1;1,0>:d                  
        add3 (8|M8)              r7.0<1>:ud    acc0.0<1;0>:ud    r5.4<0;0>:ud      r21.0<1>:ud     
        cmp (16|M0)   (lt)f1.1   null<1>:d     r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@5}
        mov (8|M8)               r16.1<2>:ud   r7.0<1;1,0>:ud                   {I@2}
        mov (8|M8)               r16.0<2>:d    r11.0<1;1,0>:d                  
// Load x[g][i].
        send.ugm (16|M0)         r8       r14     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mad (16|M0)              r12.0<1>:f    r12.0<1;0>:f      r8.0<1;0>:f       r8.0<1>:f        {Compacted,$4.dst}
(f1.1)  goto.b (16|M0)                       L4824                  L4592                
L4824:
        join (16|M0)                         L4840                                
L4840:
// sub_group_reduce_add: halving adds over the 16 lanes' sums.
(W)     mov (16|M0)              r7.0<1>:ud    0x0:ud                              {F@1}
        mov (16|M0)              r7.0<1>:f     r12.0<1;1,0>:f                   {Compacted,I@1}
(W)     add (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (4|M0)               r7.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r8.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.3<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.4<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     mov (8|M0)               r7.0<1>:w     0x76543210:v                               {A@1}
(W)     add (1|M0)               r8.0<1>:f     r6.3<0;1,0>:f     r6.4<0;1,0>:f   
(W)     add (8|M0)               r7.8<1>:w     r7.0<1;1,0>:w     8:w               {I@1}
// Lane 0 of each subgroup stores its sum to SLM partial[subgroup id].
        cmp (16|M0)   (eq)f1.0   null<1>:w     r7.0<1;1,0>:w     0:w               {I@1}
(~f1.0) goto (16|M0)                         L5048                  L5048                
L5016:
(W)     shl (1|M0)               r7.0<1>:d     r74.8<0;1,0>:ub   2:w              
// Store partial[subgroup id].
(W)     send.slm (1|M0)          null     r7      r8:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5048:
        join (16|M0)                         L5064                                
L5064:
// SLM fence, then the barrier: all partial[] writes are visible.
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r7       r74     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r7.0<1;1,0>:ud                   {$6.dst}
(W)     mov (1|M0)               r7.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r7.10<1>:ub   r74.11<0;1,0>:ub                 {F@1}
// Signal the work-group barrier and wait for it.
(W)     send.gtwy (1|M0)         null     r7      null:0  0x0            0x02000004           {A@1,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// The number of subgroups; the total adds partial[0], partial[1], ... in order.
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r6.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r7.0<1>:d     r6.1<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,$7.src}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r6.0<1>:d     r7.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r67.1<1>:d    r6.0<0;1,0>:d     15:w               {Compacted,I@1}
(W)     shr (1|M0)               r6.4<1>:ud    r67.1<0;1,0>:ud   4:w               {I@1}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r6.4<0;1,0>:d     0:w               {I@1}
(~f0.1) goto (16|M0)                         L5272                  L5272                
L5248:
(W)     mov (1|M0)               r6.3<1>:f     0.0:f                               {Compacted}
        goto (16|M0)                         L5272                  L5408                
L5272:
        join (16|M0)                         L5408                                
L5288:
(W)     mov (1|M0)               r6.1<1>:d     0:w                              
(W)     mov (1|M0)               r6.2<1>:f     0.0:f                               {Compacted}
L5312:
(W)     shl (1|M0)               r7.0<1>:d     r6.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.1<1>:d     r6.1<0;1,0>:d     1:w               {Compacted}
// Load partial[k] while adding up the group total.
(W)     send.slm (1|M0)          r6       r7      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r6.1<0;1,0>:ud    r6.4<0;1,0>:ud   {$8.dst}
(W)     add (1|M0)               r6.2<1>:f     r6.2<0;1,0>:f     r6.0<0;1,0>:f   
(W)     mov (1|M0)               r6.3<1>:f     r6.2<0;1,0>:f                    {F@1}
(f0.0)  goto.b (16|M0)                       L5408                  L5312                
L5408:
        join (16|M0)                         L5424                                
L5424:
// r = rsqrt(total / width + epsilon): the division as a scaled reciprocal (as hc_norm compiles it).
(W)     mov (1|M0)               r6.0<1>:f     r5.2<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r67.1<1>:ud   0x4F800000:ud                             
(W)     and (1|M0)    (eq)f1.1   r6.2<1>:d     r6.0<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     8388607:d              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r6.2<0;1,0>:ud    0x64000000:ud              {I@2}
(W&f1.1) sel (1|M0)              r6.1<1>:f     r67.1<0;1,0>:f    1.0:f              
(W&~f1.0) cmp (1|M0)  (eq)f1.0   null<1>:d     r6.2<0;1,0>:d     0:w              
        cmp (16|M0)   (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     0:w               {F@1}
(W&~f0.0) sel (1|M0)             r6.1<1>:f     r6.1<0;1,0>:f     0x2F800000:f              
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     mul (1|M0)               r67.1<1>:f    r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(W)     math.inv (1|M0)          r67.1<1>:f    r67.1<0;1,0>:f                   {@1,$9}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r6.3<0;1,0>:f     r6.0<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r67.1<1>:f    r67.1<0;1,0>:f    r6.3<0;1,0>:f    {$9.dst}
(W)     mul (1|M0)               r6.1<1>:f     r67.1<0;1,0>:f    r6.1<0;1,0>:f    {F@1}
(W&~f0.1) sel (1|M0)             r67.1<1>:f    r6.1<0;1,0>:f     1.0:f               {F@1}
(W)     add (1|M0)               r67.1<1>:f    r67.1<0;1,0>:f    r5.3<0;1,0>:f    {F@1}
(W)     math.rsqt (1|M0)         r78.0<1>:f    r67.1<0;1,0>:f                   {@1,$10}
// Local id 0 stores norms[g] = r.
(~f1.1) goto (16|M0)                         L5808                  L5808                
L5712:
(W)     shl (1|M0)               r67.1<1>:d    r5.7<0;1,0>:d     2:w               {$10.src}
(W)     shr (1|M0)               r5.3<1>:ud    r5.7<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r67.1<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r6.1<2>:ud    r6.0<0;0>:ud      r5.3<0;0>:ud      r5.1<0>:ud       {I@1}
(W)     mov (1|M0)               r6.0<2>:f     r7.0<0;1,0>:f                    {Compacted,I@1}
// Store norms[g].
(W)     send.ugm (1|M0)          null     r6      r78:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5808:
        join (16|M0)                         L5824                                
L5824:
// Pack setup: r83 / r85 = the row's words and low (g * width / 2 pairs in), width / 2 pairs; the 8-pair
// loop runs while lane + 7 * 128 < width / 2.
(W)     shr (1|M0)               r5.0<1>:ud    r67.0<0;1,0>:ud   1:w              
(W)     shr (1|M0)               r5.2<1>:ud    r5.2<0;1,0>:ud    1:w              
(W)     shl (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
        add (16|M0)              r2.0<1>:d     r58.0<1;1,0>:d    896:w               {Compacted}
(W)     addc (1|M0)              r83.0<1>:ud   r5.1<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r5.3<1>:ud    r5.0<0;1,0>:ud    30:w              
        cmp (16|M0)   (lt)f1.0   null<1>:d     r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r85.0<1>:ud   r5.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r5.0<1>:ud    r5.0<0;0>:ud      r5.3<0;0>:ud      r4.5<0>:ud       {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$10.src}
(W)     add3 (1|M0)              r5.1<1>:ud    r6.0<0;0>:ud      r5.3<0;0>:ud      r4.7<0>:ud       {I@1}
(f1.0)  goto (16|M0)                         L6024                  L6024                
L6000:
        mov (16|M0)              r2.0<1>:f     r58.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L6024                  L13096                
L6024:
        join (16|M0)                         L13096                                
L6040:
// f0.0: flags bit 1 clear, no errors.
(W)     and (1|M0)               r5.3<1>:d     r5.5<0;1,0>:d     2:w              
        mov (16|M0)              r2.0<1>:f     r58.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.3<0;1,0>:d     0:w               {Compacted,I@1}
// Loop: pairs p, p + 128, ..., p + 896 of the row: load the x and w pairs, v = (x * r) * w, store FP16 pairs.
L6072:
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     3:w               {Compacted,F@1}
        shr (16|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    29:w              
        addc (8|M0)              r40.0<1>:ud   r75.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r48.0<1>:ud   acc0.0<1;0>:ud    r5.4<0;0>:ud      r8.0<1>:ud       {I@2}
        addc (8|M8)              r41.0<1>:ud   r75.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        mov (8|M0)               r18.0<2>:d    r40.0<1;1,0>:d                   {I@3}
        add3 (8|M8)              r49.0<1>:ud   acc0.0<1;0>:ud    r5.4<0;0>:ud      r9.0<1>:ud      
        addc (8|M0)              r36.0<1>:ud   r87.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M8)               r20.0<2>:d    r41.0<1;1,0>:d                   {I@4}
        add3 (8|M0)              r56.0<1>:ud   acc0.0<1;0>:ud    r5.6<0;0>:ud      r8.0<1>:ud      
        addc (8|M8)              r37.0<1>:ud   r87.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        mov (8|M0)               r18.1<2>:d    r48.0<1;1,0>:d                  
        add3 (8|M8)              r57.0<1>:ud   acc0.0<1;0>:ud    r5.6<0;0>:ud      r9.0<1>:ud      
        addc (8|M0)              r28.0<1>:ud   r40.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted}
        mov (8|M8)               r20.1<2>:d    r49.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r41.0<1;1,0>:ud   0x400:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$10.src}
// Load one of the eight pairs of x[g] or of w[g % streams] (8 bytes per work-item).
        send.ugm (16|M0)         r66      r18     null:0  0x0            0x08401580           {A@3,$12} // wr:4+0, rd:4; load.ugm.d32x2.a64
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$11.src}
        addc (8|M0)              r32.0<1>:ud   r36.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted}
        mov (8|M0)               r18.0<2>:d    r36.0<1;1,0>:d                   {$12.src}
        mov (8|M0)               r80.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r33.0<1>:ud   r37.0<1;1,0>:ud   0x400:ud              {AccWrEn}
        mov (8|M8)               r20.0<2>:d    r37.0<1;1,0>:d                  
        mov (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r40.0<1;1,0>:ud   0x800:ud              {AccWrEn,Compacted}
        mov (8|M0)               r18.1<2>:d    r56.0<1;1,0>:d                  
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r41.0<1;1,0>:ud   0x800:ud              {AccWrEn}
        mov (8|M8)               r20.1<2>:d    r57.0<1;1,0>:d                  
        mov (8|M8)               r51.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r36.0<1;1,0>:ud   0x800:ud              {AccWrEn,Compacted}
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r62      r18     null:0  0x0            0x08401580           {A@3,$13} // wr:4+0, rd:4; load.ugm.d32x2.a64
        mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r37.0<1;1,0>:ud   0x800:ud              {AccWrEn}
        add (8|M0)               r42.1<2>:ud   r38.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r70.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r40.0<1;1,0>:ud   0xC00:ud              {AccWrEn,Compacted}
        add (8|M8)               r44.1<2>:ud   r35.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r41.0<1;1,0>:ud   0xC00:ud              {AccWrEn}
        mov (8|M0)               r42.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r53.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r36.0<1;1,0>:ud   0xC00:ud              {AccWrEn,Compacted}
        add (8|M0)               r38.1<2>:ud   r34.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r84.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r37.0<1;1,0>:ud   0xC00:ud              {AccWrEn}
        mov (8|M8)               r44.0<2>:d    r29.0<1;1,0>:d                  
        mov (8|M8)               r79.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r40.0<1;1,0>:ud   0x1000:ud              {AccWrEn}
        mov (8|M0)               r38.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r41.0<1;1,0>:ud   0x1000:ud              {AccWrEn}
        add (8|M0)               r34.1<2>:ud   r58.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r36.0<1;1,0>:ud   0x1000:ud              {AccWrEn}
        mov (8|M0)               r34.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M0)               r86.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r37.0<1;1,0>:ud   0x1000:ud              {AccWrEn}
        add (8|M8)               r28.1<2>:ud   r59.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M8)               r77.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r40.0<1;1,0>:ud   0x1400:ud              {AccWrEn}
        mov (8|M8)               r28.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r41.0<1;1,0>:ud   0x1400:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r18.1<2>:ud   r50.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r61.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r36.0<1;1,0>:ud   0x1400:ud              {AccWrEn}
        mov (8|M0)               r18.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r90.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r37.0<1;1,0>:ud   0x1400:ud              {AccWrEn}
        add (8|M8)               r20.1<2>:ud   r61.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M8)               r76.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r40.0<1;1,0>:ud   0x1800:ud              {AccWrEn}
        mov (8|M8)               r20.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r41.0<1;1,0>:ud   0x1800:ud              {AccWrEn}
        add (8|M0)               r10.1<2>:ud   r60.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r81.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r36.0<1;1,0>:ud   0x1800:ud              {AccWrEn}
        mov (8|M0)               r10.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r92.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r37.0<1;1,0>:ud   0x1800:ud              {AccWrEn}
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r58      r42     null:0  0x0            0x08401580           {A@6,$14} // wr:4+0, rd:4; load.ugm.d32x2.a64
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r46.0<1>:ud   r40.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r47.0<1>:ud   r41.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
        add (8|M8)               r40.1<2>:ud   r51.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r73.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r54.0<1>:ud   r36.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
        mov (8|M8)               r40.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M0)               r88.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r26.1<2>:ud   r52.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted}
        addc (8|M8)              r55.0<1>:ud   r37.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
        mov (8|M0)               r26.0<2>:d    r12.0<1;1,0>:d                  
        add (8|M8)               r36.1<2>:ud   r53.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted}
        add (8|M8)               r12.1<2>:ud   r81.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r36.0<2>:d    r25.0<1;1,0>:d                  
        mov (8|M8)               r12.0<2>:d    r23.0<1;1,0>:d                  
        add (8|M8)               r24.1<2>:ud   r73.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted,I@7}
        add (8|M0)               r22.1<2>:ud   r72.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r24.0<2>:d    r47.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r46.0<1;1,0>:d                  
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r50      r38     null:0  0x0            0x08401580           {A@7,$15} // wr:4+0, rd:4; load.ugm.d32x2.a64
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r42      r34     null:0  0x0            0x08401580           {A@6,$0} // wr:4+0, rd:4; load.ugm.d32x2.a64
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r34      r26     null:0  0x0            0x08401580           {$1} // wr:4+0, rd:4; load.ugm.d32x2.a64
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r26      r18     null:0  0x0            0x08401580           {$2} // wr:4+0, rd:4; load.ugm.d32x2.a64
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r18      r10     null:0  0x0            0x08401580           {A@5,$3} // wr:4+0, rd:4; load.ugm.d32x2.a64
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r10      r22     null:0  0x0            0x08401580           {A@1,$4} // wr:4+0, rd:4; load.ugm.d32x2.a64
        mov (8|M8)               r81.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r48.1<2>:ud   r71.0<1;1,0>:ud   r57.0<1;1,0>:ud  {Compacted}
        add (8|M8)               r72.1<2>:ud   r79.0<1;1,0>:ud   r57.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r46.1<2>:ud   r80.0<1;1,0>:ud   r56.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r38.1<2>:ud   r82.0<1;1,0>:ud   r56.0<1;1,0>:ud  {Compacted,$15.src}
        add (8|M8)               r40.1<2>:ud   r70.0<1;1,0>:ud   r57.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r22.1<2>:ud   r90.0<1;1,0>:ud   r56.0<1;1,0>:ud  {Compacted,$4.src}
        add (8|M8)               r24.1<2>:ud   r76.0<1;1,0>:ud   r57.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r48.0<2>:d    r33.0<1;1,0>:d                  
        mov (8|M8)               r72.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r46.0<2>:d    r32.0<1;1,0>:d                  
        mov (8|M0)               r38.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r40.0<2>:d    r31.0<1;1,0>:d                  
        add (8|M0)               r70.1<2>:ud   r84.0<1;1,0>:ud   r56.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M8)               r24.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M8)               r32.1<2>:ud   r77.0<1;1,0>:ud   r57.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r30.1<2>:ud   r86.0<1;1,0>:ud   r56.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r70.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M8)               r32.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r30.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r4.0<1;1,0>:ud    r57.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r14.1<2>:ud   r92.0<1;1,0>:ud   r56.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r16.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
        add (8|M8)               r8.1<2>:ud    r81.0<1;1,0>:ud   r57.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r6.1<2>:ud    r88.0<1;1,0>:ud   r56.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r8.0<2>:d     r55.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r54.0<1;1,0>:d                  
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r54      r46     null:0  0x0            0x08401580           {A@1,$5} // wr:4+0, rd:4; load.ugm.d32x2.a64
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r46      r38     null:0  0x0            0x08401580           {$6} // wr:4+0, rd:4; load.ugm.d32x2.a64
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r38      r70     null:0  0x0            0x08401580           {$7} // wr:4+0, rd:4; load.ugm.d32x2.a64
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r70      r30     null:0  0x0            0x08401580           {$8} // wr:4+0, rd:4; load.ugm.d32x2.a64
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r30      r22     null:0  0x0            0x08401580           {$9} // wr:4+0, rd:4; load.ugm.d32x2.a64
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08401580           {$10} // wr:4+0, rd:4; load.ugm.d32x2.a64
// Load one of the eight pairs of x[g] or of w[g % streams].
        send.ugm (16|M0)         r14      r6      null:0  0x0            0x08401580           {$12} // wr:4+0, rd:4; load.ugm.d32x2.a64
        sync.nop                             null                             {Compacted,$12.dst}
// v = (x * r) * w for the eight pairs, in FP32.
        mul (16|M0)              acc0.0<1>:f   r68.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted,$10.dst}
        mul (16|M0)              acc2.0<1>:f   r66.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted}
        mul (16|M0)              r8.0<1>:f     acc2.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted,$13.dst}
        mul (16|M0)              r6.0<1>:f     acc0.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r62.0<1>:f    r60.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted,$14.dst}
        mul (16|M0)              r64.0<1>:f    r58.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted}
        mul (16|M0)              r60.0<1>:f    r50.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted,$15.dst}
        mul (16|M0)              r58.0<1>:f    r52.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted}
        mul (16|M0)              r50.0<1>:f    r44.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted,$0.dst}
        mul (16|M0)              r52.0<1>:f    r42.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted}
        mul (16|M0)              r44.0<1>:f    r34.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted,$1.dst}
        mul (16|M0)              r42.0<1>:f    r36.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted}
        mul (16|M0)              r34.0<1>:f    r28.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted,$2.dst}
        mul (16|M0)              acc0.0<1>:f   r26.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted}
        mul (16|M0)              acc2.0<1>:f   r18.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted,$3.dst}
        mul (16|M0)              r26.0<1>:f    r20.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted}
        mul (16|M0)              r18.0<1>:f    r12.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted,$4.dst}
        mul (16|M0)              r20.0<1>:f    r10.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted}
        mul (16|M0)              r12.0<1>:f    r62.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,$5.dst}
        mul (16|M0)              r56.0<1>:f    r58.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,$6.dst}
        mul (16|M0)              r48.0<1>:f    r50.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              r40.0<1>:f    r42.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted,F@7}
        mul (16|M0)              r42.0<1>:f    acc0.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,$9.dst}
        mul (16|M0)              r30.0<1>:f    acc2.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,$10.dst}
        mul (16|M0)              r28.0<1>:f    r26.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,F@7}
        shl (16|M0)              r24.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,F@1}
        addc (8|M0)              r26.0<1>:ud   r83.0<0;1,0>:ud   r24.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mul (16|M0)              r22.0<1>:f    r20.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r20.0<1>:f    r18.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r27.0<1>:ud   r83.0<0;1,0>:ud   r25.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r18.0<1>:ud   r2.0<1;1,0>:ud    30:w              
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
// Round to FP16 (to nearest even) and put each pair's halves in one dword.
        mov (8|M0)               r4.0<1>:hf    r8.0<1;1,0>:f                   
        mov (8|M8)               r4.8<1>:hf    r9.0<1;1,0>:f                   
        mul (16|M0)              r10.0<1>:f    r64.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r36.0<1>:f    r34.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r54.0<1>:f    r60.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r32.0<1>:hf   r6.0<1;1,0>:f                   
        mov (8|M8)               r32.8<1>:hf   r7.0<1;1,0>:f                   
        add3 (8|M8)              r33.0<1>:ud   acc0.0<1;0>:ud    r5.0<0;0>:ud      r19.0<1>:ud      {A@2}
        mul (16|M0)              r46.0<1>:f    r52.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r38.0<1>:f    r44.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r44.0<1>:ud   r16.0<1;0>:ud     r5.0<0;0>:ud      r18.0<1>:ud      {F@1}
        mov (16|M0)              r34.0<2>:uw   r4.0<1;1,0>:uw                  
        mov (8|M8)               r16.1<2>:ud   r33.0<1;1,0>:ud                  {I@3}
        mov (8|M0)               r14.1<2>:ud   r44.0<1;1,0>:ud                  {I@3}
        mov (16|M0)              r34.1<2>:uw   r32.0<1;1,0>:uw                 
        mov (8|M8)               r16.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M0)               r14.0<2>:d    r26.0<1;1,0>:d                  
// Store words[p]: the first pair's FP16 values.
        send.ugm (16|M0)         null     r14     r34:2   0x0            0x08000584           {A@1,$11} // wr:4+2, rd:0; store.ugm.d32.a64
// Without flags bit 1, the other seven pairs' values only (L11864); else values and errors.
(f0.0)  goto (16|M0)                         L11848                  L11848                
L8472:
// Errors v - FP16(v) in FP32, rounded to FP16 and paired like the values.
        mov (8|M0)               r14.0<1>:f    r4.0<1;1,0>:hf                   {$11.src}
        mov (8|M8)               r15.0<1>:f    r4.8<1;1,0>:hf                  
        addc (8|M0)              r16.0<1>:ud   r85.0<0;1,0>:ud   r24.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (16|M0)              acc2.0<1>:f   r8.0<1;1,0>:f     -r14.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r8.0<1>:f     r32.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r32.8<1;1,0>:hf                 
        mov (16|M0)              r26.0<2>:hf   acc2.0<1;1,0>:f                 
        add (16|M0)              acc2.0<1>:f   r6.0<1;1,0>:f     -r8.0<1;1,0>:f   {Compacted,F@2}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r5.1<0;0>:ud      r18.0<1>:ud     
        addc (8|M8)              r17.0<1>:ud   r85.0<0;1,0>:ud   r25.0<1;1,0>:ud  {AccWrEn}
        mov (16|M0)              r6.0<2>:hf    acc2.0<1;1,0>:f                 
        add3 (8|M8)              r15.0<1>:ud   acc0.0<1;0>:ud    r5.1<0;0>:ud      r19.0<1>:ud     
        add (16|M0)              r18.0<1>:d    r2.0<1;1,0>:d     128:w               {Compacted}
        mov (16|M0)              r26.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M8)               r8.0<2>:d     r17.0<1;1,0>:d                   {I@4}
        shl (16|M0)              r24.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r6.0<2>:d     r16.0<1;1,0>:d                  
        mov (8|M8)               r8.1<2>:d     r15.0<1;1,0>:d                  
        mov (8|M0)               r6.1<2>:d     r14.0<1;1,0>:d                  
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
// Store one FP16 pair: values to words or errors to low (they alternate).
        send.ugm (16|M0)         null     r6      r26:2   0x0            0x08000584           {A@2,$13} // wr:4+2, rd:0; store.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r83.0<0;1,0>:ud   r24.0<1;1,0>:ud  {AccWrEn,Compacted,$13.src}
        mov (8|M0)               r4.0<1>:hf    r10.0<1;1,0>:f                  
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r5.0<0;0>:ud      r18.0<1>:ud      {I@2}
        addc (8|M8)              r9.0<1>:ud    r83.0<0;1,0>:ud   r25.0<1;1,0>:ud  {AccWrEn}
        mov (8|M8)               r4.8<1>:hf    r11.0<1;1,0>:f                  
        mov (8|M0)               r32.0<1>:hf   r12.0<1;1,0>:f                  
        mov (8|M8)               r32.8<1>:hf   r13.0<1;1,0>:f                  
        add3 (8|M8)              r7.0<1>:ud    acc0.0<1;0>:ud    r5.0<0;0>:ud      r19.0<1>:ud     
        mov (8|M0)               r24.0<2>:d    r8.0<1;1,0>:d                    {I@4}
        mov (8|M8)               r26.0<2>:d    r9.0<1;1,0>:d                    {I@3}
        mov (16|M0)              r34.0<2>:uw   r4.0<1;1,0>:uw                   {A@3}
        mov (8|M0)               r18.0<1>:f    r32.0<1;1,0>:hf                  {F@2}
        mov (8|M8)               r19.0<1>:f    r32.8<1;1,0>:hf                  {A@2}
        mov (8|M0)               r24.1<2>:d    r6.0<1;1,0>:d                   
        mov (8|M8)               r26.1<2>:d    r7.0<1;1,0>:d                   
        mov (16|M0)              r34.1<2>:uw   r32.0<1;1,0>:uw                 
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r34:2   0x0            0x08000584           {A@1,$14} // wr:4+2, rd:0; store.ugm.d32.a64
        add (16|M0)              acc0.0<1>:f   r12.0<1;1,0>:f    -r18.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r24.0<1>:f    r4.0<1;1,0>:hf                   {$14.src}
        mov (8|M8)               r25.0<1>:f    r4.8<1;1,0>:hf                  
        add (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    -r24.0<1;1,0>:f  {Compacted,F@1}
        mov (16|M0)              r10.0<2>:hf   acc0.0<1;1,0>:f                 
        mov (16|M0)              r12.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r12.1<2>:uw   r10.0<2;1,0>:uw                  {A@1}
        addc (8|M0)              r10.0<1>:ud   r16.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r18.0<1>:hf   r54.0<1;1,0>:f                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r17.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        add (8|M0)               r24.1<2>:ud   r4.0<1;1,0>:ud    r14.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        add (8|M8)               r26.1<2>:ud   r4.0<1;1,0>:ud    r15.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    0x200:ud              {AccWrEn}
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r12:2   0x0            0x08000584           {A@3,$15} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M8)               r18.8<1>:hf   r55.0<1;1,0>:f                  
        mov (8|M0)               r19.0<1>:hf   r56.0<1;1,0>:f                  
        mov (8|M8)               r19.8<1>:hf   r57.0<1;1,0>:f                  
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r24.1<2>:ud   r4.0<1;1,0>:ud    r6.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r12.0<2>:uw   r18.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r26.1<2>:ud   r4.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@3}
        mov (16|M0)              r12.1<2>:uw   r19.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r10.0<1>:f    r18.0<1;1,0>:hf                  {I@4}
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r12:2   0x0            0x08000584           {A@1,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M8)               r11.0<1>:f    r18.8<1;1,0>:hf                 
        mov (8|M0)               r12.0<1>:f    r19.0<1;1,0>:hf                  {$0.src}
        mov (8|M8)               r13.0<1>:f    r19.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r54.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r56.0<1;1,0>:f    -r12.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r18.0<2>:hf   acc0.0<1;1,0>:f                 
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r18.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        addc (8|M0)              r10.0<1>:ud   r16.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r17.0<1;1,0>:ud   0x400:ud              {AccWrEn}
        add (8|M0)               r24.1<2>:ud   r4.0<1;1,0>:ud    r14.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    0x400:ud              {AccWrEn,Compacted}
        add (8|M8)               r26.1<2>:ud   r4.0<1;1,0>:ud    r15.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    0x400:ud              {AccWrEn}
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r18:2   0x0            0x08000584           {A@3,$1} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M0)               r18.0<1>:hf   r46.0<1;1,0>:f                   {$1.src}
        mov (8|M8)               r18.8<1>:hf   r47.0<1;1,0>:f                  
        mov (8|M0)               r19.0<1>:hf   r48.0<1;1,0>:f                  
        mov (8|M8)               r19.8<1>:hf   r49.0<1;1,0>:f                  
        add (8|M0)               r24.1<2>:ud   r4.0<1;1,0>:ud    r6.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r12.0<2>:uw   r18.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r26.1<2>:ud   r4.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@3}
        mov (16|M0)              r12.1<2>:uw   r19.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r10.0<1>:f    r18.0<1;1,0>:hf                  {I@4}
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r12:2   0x0            0x08000584           {A@1,$2} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M8)               r11.0<1>:f    r18.8<1;1,0>:hf                 
        mov (8|M0)               r12.0<1>:f    r19.0<1;1,0>:hf                  {$2.src}
        mov (8|M8)               r13.0<1>:f    r19.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r48.0<1;1,0>:f    -r12.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r18.0<2>:hf   acc0.0<1;1,0>:f                 
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r18.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        addc (8|M0)              r10.0<1>:ud   r16.0<1;1,0>:ud   0x600:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r17.0<1;1,0>:ud   0x600:ud              {AccWrEn}
        add (8|M0)               r24.1<2>:ud   r4.0<1;1,0>:ud    r14.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    0x600:ud              {AccWrEn,Compacted}
        add (8|M8)               r26.1<2>:ud   r4.0<1;1,0>:ud    r15.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    0x600:ud              {AccWrEn}
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r18:2   0x0            0x08000584           {A@3,$3} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M0)               r18.0<1>:hf   r38.0<1;1,0>:f                   {$3.src}
        mov (8|M8)               r18.8<1>:hf   r39.0<1;1,0>:f                  
        mov (8|M0)               r19.0<1>:hf   r40.0<1;1,0>:f                  
        mov (8|M8)               r19.8<1>:hf   r41.0<1;1,0>:f                  
        add (8|M0)               r24.1<2>:ud   r4.0<1;1,0>:ud    r6.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r12.0<2>:uw   r18.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r26.1<2>:ud   r4.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@3}
        mov (16|M0)              r12.1<2>:uw   r19.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r10.0<1>:f    r18.0<1;1,0>:hf                  {I@4}
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r12:2   0x0            0x08000584           {A@1,$4} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M8)               r11.0<1>:f    r18.8<1;1,0>:hf                 
        mov (8|M0)               r12.0<1>:f    r19.0<1;1,0>:hf                  {$4.src}
        mov (8|M8)               r13.0<1>:f    r19.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r38.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r40.0<1;1,0>:f    -r12.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r18.0<2>:hf   acc0.0<1;1,0>:f                 
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r18.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        addc (8|M0)              r10.0<1>:ud   r16.0<1;1,0>:ud   0x800:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r17.0<1;1,0>:ud   0x800:ud              {AccWrEn}
        add (8|M0)               r24.1<2>:ud   r4.0<1;1,0>:ud    r14.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    0x800:ud              {AccWrEn,Compacted}
        add (8|M8)               r26.1<2>:ud   r4.0<1;1,0>:ud    r15.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    0x800:ud              {AccWrEn}
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r18:2   0x0            0x08000584           {A@3,$5} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M0)               r18.0<1>:hf   r42.0<1;1,0>:f                   {$5.src}
        mov (8|M8)               r18.8<1>:hf   r43.0<1;1,0>:f                  
        mov (8|M0)               r19.0<1>:hf   r36.0<1;1,0>:f                  
        mov (8|M8)               r19.8<1>:hf   r37.0<1;1,0>:f                  
        add (8|M0)               r24.1<2>:ud   r4.0<1;1,0>:ud    r6.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r12.0<2>:uw   r18.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r26.1<2>:ud   r4.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@3}
        mov (16|M0)              r12.1<2>:uw   r19.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r10.0<1>:f    r18.0<1;1,0>:hf                  {I@4}
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r12:2   0x0            0x08000584           {A@1,$6} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M8)               r11.0<1>:f    r18.8<1;1,0>:hf                 
        mov (8|M0)               r12.0<1>:f    r19.0<1;1,0>:hf                  {$6.src}
        mov (8|M8)               r13.0<1>:f    r19.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r42.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r36.0<1;1,0>:f    -r12.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r18.0<2>:hf   acc0.0<1;1,0>:f                 
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r18.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        addc (8|M0)              r10.0<1>:ud   r16.0<1;1,0>:ud   0xA00:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r17.0<1;1,0>:ud   0xA00:ud              {AccWrEn}
        add (8|M0)               r24.1<2>:ud   r4.0<1;1,0>:ud    r14.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    0xA00:ud              {AccWrEn,Compacted}
        add (8|M8)               r26.1<2>:ud   r4.0<1;1,0>:ud    r15.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    0xA00:ud              {AccWrEn}
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r18:2   0x0            0x08000584           {A@3,$7} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M0)               r18.0<1>:hf   r30.0<1;1,0>:f                   {$7.src}
        mov (8|M8)               r18.8<1>:hf   r31.0<1;1,0>:f                  
        mov (8|M0)               r19.0<1>:hf   r28.0<1;1,0>:f                  
        mov (8|M8)               r19.8<1>:hf   r29.0<1;1,0>:f                  
        add (8|M0)               r24.1<2>:ud   r4.0<1;1,0>:ud    r6.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r12.0<2>:uw   r18.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r26.1<2>:ud   r4.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@3}
        mov (16|M0)              r12.1<2>:uw   r19.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r10.0<1>:f    r18.0<1;1,0>:hf                  {I@4}
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r12:2   0x0            0x08000584           {A@1,$8} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M8)               r11.0<1>:f    r18.8<1;1,0>:hf                 
        mov (8|M0)               r12.0<1>:f    r19.0<1;1,0>:hf                  {$8.src}
        mov (8|M8)               r13.0<1>:f    r19.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r30.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r28.0<1;1,0>:f    -r12.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r18.0<2>:hf   acc0.0<1;1,0>:f                 
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r18.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        addc (8|M0)              r10.0<1>:ud   r16.0<1;1,0>:ud   0xC00:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r17.0<1;1,0>:ud   0xC00:ud              {AccWrEn}
        add (8|M0)               r24.1<2>:ud   r4.0<1;1,0>:ud    r14.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    0xC00:ud              {AccWrEn,Compacted}
        add (8|M8)               r26.1<2>:ud   r4.0<1;1,0>:ud    r15.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    0xC00:ud              {AccWrEn}
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r18:2   0x0            0x08000584           {A@3,$9} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M0)               r18.0<1>:hf   r22.0<1;1,0>:f                   {$9.src}
        mov (8|M8)               r18.8<1>:hf   r23.0<1;1,0>:f                  
        mov (8|M0)               r19.0<1>:hf   r20.0<1;1,0>:f                  
        mov (8|M8)               r19.8<1>:hf   r21.0<1;1,0>:f                  
        add (8|M0)               r24.1<2>:ud   r4.0<1;1,0>:ud    r6.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.0<1>:f     r19.0<1;1,0>:hf                  {F@2}
        mov (8|M0)               r6.0<1>:f     r18.0<1;1,0>:hf                  {I@2}
        mov (8|M8)               r9.0<1>:f     r19.8<1;1,0>:hf                  {F@3}
        add (8|M8)               r26.1<2>:ud   r4.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M8)               r7.0<1>:f     r18.8<1;1,0>:hf                  {I@1}
        mov (16|M0)              r12.0<2>:uw   r18.0<1;1,0>:uw                 
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                  
        add (16|M0)              r8.0<1>:f     r20.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@2}
        add (16|M0)              acc2.0<1>:f   r22.0<1;1,0>:f    -r6.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r12.1<2>:uw   r19.0<1;1,0>:uw                 
        addc (8|M0)              r10.0<1>:ud   r16.0<1;1,0>:ud   0xE00:ud              {AccWrEn,Compacted}
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r24     r12:2   0x0            0x08000584           {A@2,$12} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r12.0<2>:hf   acc2.0<1;1,0>:f                  {$12.src}
        addc (8|M8)              r11.0<1>:ud   r17.0<1;1,0>:ud   0xE00:ud              {AccWrEn}
        mov (16|M0)              r6.0<2>:hf    r8.0<1;1,0>:f                    {F@3}
        mov (16|M0)              r12.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r14.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r4.0<1;1,0>:ud    r15.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
// Store one FP16 pair: values to words or errors to low.
        send.ugm (16|M0)         null     r6      r12:2   0x0            0x08000584           {A@1,$13} // wr:4+2, rd:0; store.ugm.d32.a64
        goto (16|M0)                         L11848                  L12992                
L11848:
        join (16|M0)                         L12992                                
// Values only: the other seven pairs.
L11864:
        mov (16|M0)              r6.0<2>:hf    r12.0<1;1,0>:f                   {$13.src}
        add (16|M0)              r8.0<1>:d     r2.0<1;1,0>:d     128:w               {Compacted}
        mov (16|M0)              r14.0<2>:hf   r10.0<1;1,0>:f                   {$11.src}
        mov (16|M0)              r14.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        shl (16|M0)              r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r83.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (16|M0)              r16.0<2>:hf   r54.0<1;1,0>:f                  
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r5.0<0;0>:ud      r8.0<1>:ud       {I@2}
        addc (8|M8)              r13.0<1>:ud   r83.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        mov (8|M0)               r6.0<2>:d     r12.0<1;1,0>:d                   {I@3}
        add3 (8|M8)              r11.0<1>:ud   acc0.0<1;0>:ud    r5.0<0;0>:ud      r9.0<1>:ud      
        mov (8|M0)               r6.1<2>:d     r10.0<1;1,0>:d                   {I@4}
        mov (8|M8)               r8.0<2>:d     r13.0<1;1,0>:d                   {I@4}
        mov (8|M8)               r8.1<2>:d     r11.0<1;1,0>:d                   {I@3}
// Store words[pair]: one pair's FP16 values.
        send.ugm (16|M0)         null     r6      r14:2   0x0            0x08000584           {A@1,$14} // wr:4+2, rd:0; store.ugm.d32.a64
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted,$14.src}
        mov (16|M0)              r6.0<2>:hf    r56.0<1;1,0>:f                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        mov (16|M0)              r16.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r10.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r4.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Store words[pair]: one pair's FP16 values.
        send.ugm (16|M0)         null     r6      r16:2   0x0            0x08000584           {A@2,$15} // wr:4+2, rd:0; store.ugm.d32.a64
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x400:ud              {AccWrEn}
        mov (16|M0)              r6.0<2>:hf    r48.0<1;1,0>:f                   {$15.src}
        mov (16|M0)              r16.0<2>:hf   r46.0<1;1,0>:f                  
        mov (16|M0)              r16.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r10.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r4.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x600:ud              {AccWrEn,Compacted}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Store words[pair]: one pair's FP16 values.
        send.ugm (16|M0)         null     r6      r16:2   0x0            0x08000584           {A@2,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x600:ud              {AccWrEn}
        mov (16|M0)              r6.0<2>:hf    r40.0<1;1,0>:f                   {$0.src}
        mov (16|M0)              r16.0<2>:hf   r38.0<1;1,0>:f                  
        mov (16|M0)              r16.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r10.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r4.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x800:ud              {AccWrEn,Compacted}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Store words[pair]: one pair's FP16 values.
        send.ugm (16|M0)         null     r6      r16:2   0x0            0x08000584           {A@2,$1} // wr:4+2, rd:0; store.ugm.d32.a64
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x800:ud              {AccWrEn}
        mov (16|M0)              r6.0<2>:hf    r36.0<1;1,0>:f                   {$1.src}
        mov (16|M0)              r16.0<2>:hf   r42.0<1;1,0>:f                  
        mov (16|M0)              r16.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r10.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r4.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0xA00:ud              {AccWrEn,Compacted}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Store words[pair]: one pair's FP16 values.
        send.ugm (16|M0)         null     r6      r16:2   0x0            0x08000584           {A@2,$2} // wr:4+2, rd:0; store.ugm.d32.a64
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0xA00:ud              {AccWrEn}
        mov (16|M0)              r6.0<2>:hf    r28.0<1;1,0>:f                   {$2.src}
        mov (16|M0)              r16.0<2>:hf   r30.0<1;1,0>:f                  
        mov (16|M0)              r16.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r10.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r4.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0xC00:ud              {AccWrEn,Compacted}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Store words[pair]: one pair's FP16 values.
        send.ugm (16|M0)         null     r6      r16:2   0x0            0x08000584           {A@2,$3} // wr:4+2, rd:0; store.ugm.d32.a64
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0xC00:ud              {AccWrEn}
        mov (16|M0)              r6.0<2>:hf    r20.0<1;1,0>:f                   {$3.src}
        mov (16|M0)              r16.0<2>:hf   r22.0<1;1,0>:f                  
        mov (16|M0)              r16.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r10.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r4.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
// Store words[pair]: one pair's FP16 values.
        send.ugm (16|M0)         null     r6      r16:2   0x0            0x08000584           {A@1,$4} // wr:4+2, rd:0; store.ugm.d32.a64
L12992:
        join (16|M0)                         L13096                                
// Next eight pairs while p + 7 * 128 < width / 2.
L13008:
        sync.nop                             null                             {Compacted,$4.src}
        add (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     1920:w               {Compacted,$13.src}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r6.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
        add (16|M0)              r8.0<1>:d     r2.0<1;1,0>:d     1024:w               {Compacted}
        mov (16|M0)              r2.0<1>:f     r8.0<1;1,0>:f                    {Compacted,I@1}
(~f1.0) goto (16|M0)                         L13096                  L13096                
L13072:
        mov (16|M0)              r2.0<1>:f     r8.0<1;1,0>:f                    {Compacted}
(W)     jmpi                                 L6072                                
L13096:
        join (16|M0)                         L13112                                
// Remainder loop, one pair per trip.
L13112:
        cmp (16|M0)   (lt)f0.1   null<1>:d     r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {F@1}
(~f0.1) goto (16|M0)                         L14216                  L14216                
L13144:
(W)     and (1|M0)               r5.3<1>:d     r5.5<0;1,0>:d     2:w              
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.3<0;1,0>:d     0:w               {I@1}
L13176:
        sync.allrd                           ($4,$5)                
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     3:w               {Compacted,$13.src}
        sync.nop                             null                             {Compacted,$6.src}
        addc (8|M0)              r12.0<1>:ud   r75.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    29:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$11.src}
        addc (8|M8)              r13.0<1>:ud   r75.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r18.0<1>:ud   r16.0<1;0>:ud     r5.4<0;0>:ud      r10.0<1>:ud      {I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r87.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M8)              r4.0<1>:ud    r8.0<1;0>:ud      r5.4<0;0>:ud      r11.0<1>:ud      {I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r87.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        mov (8|M8)               r8.1<2>:ud    r4.0<1;1,0>:ud                   {I@3}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r6.1<2>:ud    r18.0<1;1,0>:ud                 
        mov (8|M8)               r8.0<2>:d     r13.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r12.0<1;1,0>:d                  
        add3 (8|M8)              r4.0<1>:ud    acc0.0<1;0>:ud    r5.6<0;0>:ud      r11.0<1>:ud     
        add3 (8|M0)              r12.0<1>:ud   r20.0<1;0>:ud     r5.6<0;0>:ud      r10.0<1>:ud      {I@7}
// Load the x or w pair.
        send.ugm (16|M0)         r18      r6      null:0  0x0            0x08401580           {A@1,$7} // wr:4+0, rd:4; load.ugm.d32x2.a64
        mov (8|M0)               r6.1<2>:ud    r12.0<1;1,0>:ud                  {$7.src}
        mov (8|M8)               r8.1<2>:ud    r4.0<1;1,0>:ud                  
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        shl (16|M0)              r16.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
// Load the x or w pair.
        send.ugm (16|M0)         r10      r6      null:0  0x0            0x08401580           {A@2,$8} // wr:4+0, rd:4; load.ugm.d32x2.a64
        addc (8|M0)              r22.0<1>:ud   r83.0<0;1,0>:ud   r16.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r14.0<1>:ud   r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r83.0<0;1,0>:ud   r17.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r24.0<1>:ud   r24.0<1;0>:ud     r5.0<0;0>:ud      r14.0<1>:ud      {I@2}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (16|M0)              acc2.0<1>:f   r18.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted,$10.dst}
        mul (16|M0)              r8.0<1>:f     r20.0<1;1,0>:f    r78.0<0;1,0>:f   {Compacted,$8.src}
        mul (16|M0)              r20.0<1>:f    acc2.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,$8.dst}
        mul (16|M0)              r18.0<1>:f    r8.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,F@2}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r4.0<1>:hf    r20.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r4.8<1>:hf    r21.0<1;1,0>:f                  
        mov (8|M0)               r10.0<1>:hf   r18.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r10.8<1>:hf   r19.0<1;1,0>:f                  
        add3 (8|M8)              r11.0<1>:ud   acc0.0<1;0>:ud    r5.0<0;0>:ud      r15.0<1>:ud     
        mov (8|M0)               r6.1<2>:ud    r24.0<1;1,0>:ud                  {I@3}
        mov (16|M0)              r12.0<2>:uw   r4.0<1;1,0>:uw                   {A@3}
        mov (8|M8)               r8.1<2>:ud    r11.0<1;1,0>:ud                  {I@3}
        mov (8|M0)               r6.0<2>:d     r22.0<1;1,0>:d                  
        mov (16|M0)              r12.1<2>:uw   r10.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r8.0<2>:d     r23.0<1;1,0>:d                  
// Store words[p]: the pair's FP16 values.
        send.ugm (16|M0)         null     r6      r12:2   0x0            0x08000584           {A@1,$5} // wr:4+2, rd:0; store.ugm.d32.a64
// With flags bit 1, also the pair's errors.
(f1.1)  goto (16|M0)                         L14160                  L14160                
L13872:
        mov (8|M0)               r6.0<1>:f     r4.0<1;1,0>:hf                   {$5.src}
        mov (8|M8)               r7.0<1>:f     r4.8<1;1,0>:hf                  
        mov (8|M0)               r8.0<1>:f     r10.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r10.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r20.0<1;1,0>:f    -r6.0<1;1,0>:f   {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r18.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r18.0<2>:hf   acc0.0<1;1,0>:f                 
        mov (16|M0)              r6.0<2>:hf    acc2.0<1;1,0>:f                 
        mov (16|M0)              r18.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        addc (8|M0)              r6.0<1>:ud    r85.0<0;1,0>:ud   r16.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r85.0<0;1,0>:ud   r17.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r4.0<1>:ud    r8.0<1;0>:ud      r5.1<0;0>:ud      r14.0<1>:ud      {I@2}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r9.1<2>:ud    r4.0<1;1,0>:ud                   {I@2}
        add3 (8|M8)              r4.0<1>:ud    acc0.0<1;0>:ud    r5.1<0;0>:ud      r15.0<1>:ud     
        mov (8|M0)               r9.0<2>:d     r6.0<1;1,0>:d                   
        mov (8|M8)               r11.1<2>:ud   r4.0<1;1,0>:ud                   {I@2}
        mov (8|M8)               r11.0<2>:d    r7.0<1;1,0>:d                   
// Store low[p]: the pair's FP16 rounding errors.
        send.ugm (16|M0)         null     r9      r18:2   0x0            0x08000584           {A@1,$6} // wr:4+2, rd:0; store.ugm.d32.a64
L14160:
        join (16|M0)                         L14216                                
L14176:
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     128:w               {Compacted}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(f0.0)  goto.b (16|M0)                       L14216                  L13176                
L14216:
        join (16|M0)                         L14232                                
L14232:
(W)     mov (8|M0)               r112.0<1>:f   r74.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14256:
(W)     mov (16|M0)              null<1>:ud    0x3845B4CE:ud                             
(W)     mov (16|M0)              null<1>:ud    0xAD4008CB:ud                             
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
