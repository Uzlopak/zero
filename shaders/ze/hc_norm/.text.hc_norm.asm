// hc_norm(x, w, y, width, epsilon, streams): y[g][i] = x[g][i] * rsqrt(sum(x[g]^2)/width + epsilon) * w[g % streams][i];
// one group of 128 per row g (a token's stream). SIMD16 on SIMD8 hardware, stateless 64-bit addressing.
// Baseline ../hc_norm.cl. Each loop takes 16 values per work-item at once, so their loads overlap.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// Prologue block reads: local ids, then the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r69.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r5.0<0;1,0>:d     0:w               {A@1}
(W)     mov (1|M0)               r5.6<1>:d     r69.1<0;1,0>:d                   {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:d     r4.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r68.0<1>:d    r5.6<0;1,0>:d     r4.6<0;1,0>:d    {Compacted}
(~f0.1) goto (16|M0)                         L400                  L400                
L368:
(W)     mov (1|M0)               r68.2<1>:d    -1:w                              
        goto (16|M0)                         L400                  L840                
L400:
        join (16|M0)                         L840                                
L416:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r68.1<1>:f    r5.0<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r5.7<1>:f     r5.6<0;1,0>:ud                  
(W)     mov (1|M0)               r5.4<1>:ud    r68.1<0;1,0>:f                   {F@2}
(W)     math.inv (1|M0)          r68.3<1>:f    r68.1<0;1,0>:f                   {$3}
(W)     add (1|M0)               r68.4<1>:d    r5.0<0;1,0>:d     -r5.4<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r5.4<1>:f     0xB4C00000:f                               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r68.7<1>:f    r68.3<0;0>:f      r5.4<0;0>:f       r68.3<0>:f       {F@1}
(W)     mov (1|M0)               r5.4<1>:ud    r5.7<0;1,0>:f                    {F@1}
(W)     mul (1|M0)               r2.0<1>:f     r5.7<0;1,0>:f     r68.7<0;1,0>:f   {$0.dst}
(W)     add (1|M0)               r68.5<1>:d    r5.6<0;1,0>:d     -r5.4<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r68.6<1>:ud   r2.0<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.4<1>:f     r68.4<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r5.5<1>:f     r68.5<0;1,0>:ud                 
(W)     mov (1|M0)               r68.3<1>:f    r68.6<0;1,0>:ud                  {I@1}
(W)     mad (1|M0)               r5.7<1>:f     r5.7<0;0>:f       r68.3<0;0>:f      -r68.1<0>:f      {F@1}
(W)     mad (1|M0)               r5.4<1>:f     r5.5<0;0>:f       r68.3<0;0>:f      -r5.4<0>:f      
(W)     add (1|M0)               r5.4<1>:f     r5.7<0;1,0>:f     r5.4<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r5.4<1>:f     r68.7<0;1,0>:f    r5.4<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.4<1>:ud    r5.4<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r5.4<1>:d     r5.4<0;1,0>:d     r68.6<0;1,0>:d   {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r5.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r5.4<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.4<1>:d     r5.6<0;1,0>:d     -r2.0<0;1,0>:d   {I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r5.4<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(W&~f0.0) sel (1|M0)             r5.0<1>:d     r5.0<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r68.2<1>:d    r5.6<0;0>:d       -r2.0<0;0>:d      -r5.0<0>:d       {I@1}
L840:
        join (16|M0)                         L856                                
L856:
(W)     mul (1|M0)               acc0.0<1>:ud  r68.2<0;1,0>:ud   r4.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r68.2<0;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,$1.dst}
        mov (16|M0)              r76.0<1>:d    r1.0<1;1,0>:uw                   {$0.dst}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.5<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.4<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r2.0<1>:ud    r5.5<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.4<1>:d     r5.0<0;1,0>:d     r5.4<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r5.5<1>:ud    r5.0<0;0>:ud      r5.4<0;0>:ud      r4.3<0>:ud       {I@1}
(W)     shl (1|M0)               r5.0<1>:d     r68.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r5.4<1>:ud    r68.0<0;1,0>:ud   30:w              
(W)     subb (1|M0)              r70.0<1>:ud   r2.0<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r68.1<1>:ud   -r2.0<0;0>:ud     r5.5<0;0>:ud      -r5.4<0>:ud      {I@1}
        add (16|M0)              r2.0<1>:d     r76.0<1;1,0>:d    1920:w               {Compacted}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(f0.0)  goto (16|M0)                         L1144                  L1144                
L1104:
        mov (16|M0)              r10.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r2.0<1>:d     r76.0<1;1,0>:d                  
        goto (16|M0)                         L1144                  L4088                
L1144:
        join (16|M0)                         L4088                                
L1160:
        mov (16|M0)              r32.0<1>:d    r76.0<1;1,0>:d                  
        mov (16|M0)              r10.0<1>:f    0.0:f                               {Compacted}
// Loop: 16 values of x per work-item (i, i + 128, ...), squares summed in order.
L1184:
        add (16|M0)              r44.0<1>:d    r68.0<0;1,0>:d    r32.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r2.0<1>:d     r44.0<1;1,0>:d    2:w               {Compacted,I@1}
        add3 (16|M0)             r60.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      128:w              
        addc (8|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M0)              r6.0<1>:d     r60.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r42.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      256:w              
        mov (8|M8)               r55.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r50.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r42.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r51.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r48.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      384:w              
        mov (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r38.0<1>:ud   r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r48.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r39.0<1>:ud   r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r40.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      512:w              
        mov (8|M8)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r46.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r40.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r47.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r30.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      640:w              
        mov (8|M8)               r86.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r30.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r26.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      768:w              
        mov (8|M8)               r79.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r26.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r22.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      896:w              
        mov (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r22.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r18.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1024:w              
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r14.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1152:w              
        shr (16|M0)              r44.0<1>:ud   r44.0<1;1,0>:ud   30:w              
        mov (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@6}
        shr (16|M0)              r60.0<1>:ud   r60.0<1;1,0>:ud   30:w              
        shl (16|M0)              r34.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@5}
        add3 (8|M0)              r6.1<2>:ud    r56.0<1;0>:ud     r44.0<1;0>:ud     r4.1<0>:ud       {I@5}
        add3 (8|M8)              r8.1<2>:ud    r55.0<1;0>:ud     r45.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r13.0<1;1,0>:d                  
        addc (8|M8)              r17.0<1>:ud   r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r56      r6      null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r42.0<1>:ud   r42.0<1;1,0>:ud   30:w              
        add3 (16|M0)             r2.0<1>:d     r68.0<0;0>:d      r32.0<1;0>:d      1280:w              
        mov (8|M8)               r55.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r64.0<1;0>:ud     r60.0<1;0>:ud     r4.1<0>:ud       {$4.src}
        add3 (8|M8)              r8.1<2>:ud    r71.0<1;0>:ud     r61.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M0)              r12.0<1>:ud   r34.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r6.0<2>:d     r50.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r51.0<1;1,0>:d                  
        shr (16|M0)              r48.0<1>:ud   r48.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r60      r6      null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r44.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r62.0<1;0>:ud     r42.0<1;0>:ud     r4.1<0>:ud       {$5.src}
        add3 (8|M8)              r8.1<2>:ud    r78.0<1;0>:ud     r43.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M8)              r13.0<1>:ud   r35.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r6.0<2>:d     r38.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r39.0<1;1,0>:d                  
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r64      r6      null:0  0x0            0x08200580           {A@2,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r51.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r54.0<1;0>:ud     r48.0<1;0>:ud     r4.1<0>:ud       {$6.src}
        add3 (8|M8)              r8.1<2>:ud    r86.0<1;0>:ud     r49.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M0)              r42.0<1>:ud   r44.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r6.0<2>:d     r46.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r47.0<1;1,0>:d                  
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r43.0<1>:ud   r45.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r44      r6      null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r6.1<2>:ud    r52.0<1;0>:ud     r40.0<1;0>:ud     r4.1<0>:ud       {$7.src}
        add3 (8|M8)              r8.1<2>:ud    r79.0<1;0>:ud     r41.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r6.0<2>:d     r36.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r37.0<1;1,0>:d                  
        shr (16|M0)              r26.0<1>:ud   r26.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r40      r6      null:0  0x0            0x08200580           {A@2,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r6.1<2>:ud    r58.0<1;0>:ud     r30.0<1;0>:ud     r4.1<0>:ud       {$8.src}
        add3 (8|M8)              r8.1<2>:ud    r67.0<1;0>:ud     r31.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r6.0<2>:d     r28.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r29.0<1;1,0>:d                  
        shr (16|M0)              r22.0<1>:ud   r22.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r48      r6      null:0  0x0            0x08200580           {A@2,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (16|M0)             r34.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1408:w              
        add3 (8|M0)              r6.1<2>:ud    r66.0<1;0>:ud     r26.0<1;0>:ud     r4.1<0>:ud       {$9.src}
        add3 (8|M8)              r8.1<2>:ud    r63.0<1;0>:ud     r27.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r6.0<2>:d     r24.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r25.0<1;1,0>:d                  
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r24      r6      null:0  0x0            0x08200580           {A@2,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r38.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r72.0<1;0>:ud     r22.0<1;0>:ud     r4.1<0>:ud       {$10.src}
        add3 (8|M8)              r8.1<2>:ud    r59.0<1;0>:ud     r23.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r6.0<2>:d     r20.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r21.0<1;1,0>:d                  
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r20      r6      null:0  0x0            0x08200580           {A@2,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r74.0<1;0>:ud     r18.0<1;0>:ud     r4.1<0>:ud       {$11.src}
        add3 (8|M8)              r8.1<2>:ud    r55.0<1;0>:ud     r19.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M0)              r36.0<1>:ud   r38.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r6.0<2>:d     r16.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r17.0<1;1,0>:d                  
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r16      r6      null:0  0x0            0x08200580           {A@2,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r50.0<1;0>:ud     r14.0<1;0>:ud     r4.1<0>:ud       {$12.src}
        add3 (8|M8)              r8.1<2>:ud    r51.0<1;0>:ud     r15.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M8)              r37.0<1>:ud   r39.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r6.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r13.0<1;1,0>:d                  
        shr (16|M0)              r34.0<1>:ud   r34.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r52      r6      null:0  0x0            0x08200580           {A@2,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r46.0<1;0>:ud     r2.0<1;0>:ud      r4.1<0>:ud       {$13.src}
        add3 (8|M8)              r8.1<2>:ud    r47.0<1;0>:ud     r3.0<1;0>:ud      r4.1<0>:ud      
        mov (8|M0)               r6.0<2>:d     r42.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r43.0<1;1,0>:d                  
        add3 (16|M0)             r30.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1536:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r72      r6      null:0  0x0            0x08200580           {A@2,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r6.1<2>:ud    r28.0<1;0>:ud     r34.0<1;0>:ud     r4.1<0>:ud       {$14.src}
        add3 (8|M8)              r8.1<2>:ud    r26.0<1;0>:ud     r35.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r6.0<2>:d     r36.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r37.0<1;1,0>:d                  
        add3 (16|M0)             r28.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1664:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r36      r6      null:0  0x0            0x08200580           {A@2,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r6.0<1>:d     r30.0<1;1,0>:d    2:w               {Compacted,$15.src}
        addc (8|M0)              r2.0<1>:ud    r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M0)              r8.0<1>:d     r28.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r18.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1792:w              
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r9.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r12.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1920:w              
        mov (8|M8)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        shl (16|M0)              r22.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   30:w              
        add3 (8|M8)              r8.1<2>:ud    r35.0<1;0>:ud     r31.0<1;0>:ud     r4.1<0>:ud       {I@5}
        add3 (8|M0)              r6.1<2>:ud    r42.0<1;0>:ud     r30.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        mov (8|M8)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r22.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@7}
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r80      r6      null:0  0x0            0x08200580           {A@3,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r6.1<2>:ud    r38.0<1;0>:ud     r28.0<1;0>:ud     r4.1<0>:ud       {$0.src}
        add3 (8|M8)              r8.1<2>:ud    r39.0<1;0>:ud     r29.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r6.0<2>:d     r26.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r27.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r23.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r28      r6      null:0  0x0            0x08200580           {A@3,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r6.1<2>:ud    r34.0<1;0>:ud     r18.0<1;0>:ud     r4.1<0>:ud       {$1.src}
        add3 (8|M8)              r8.1<2>:ud    r30.0<1;0>:ud     r19.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r84      r6      null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r6.1<2>:ud    r26.0<1;0>:ud     r12.0<1;0>:ud     r4.1<0>:ud       {$2.src}
        add3 (8|M8)              r8.1<2>:ud    r18.0<1;0>:ud     r13.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        mov (8|M8)               r8.0<2>:d     r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   r10.0<1;0>:f      r56.0<1;0>:f      r56.0<1>:f       {Compacted,F@1}
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r12      r6      null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r60.0<1>:f       {$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f       {$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r44.0<1>:f       {$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r40.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r48.0<1>:f       {$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r24.0<1>:f       {$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r20.0<1>:f       {$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r16.0<1>:f       {$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r52.0<1>:f       {$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r72.0<1>:f       {$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r36.0<1>:f       {$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r80.0<1;0>:f      r80.0<1>:f       {$0.dst}
        add (16|M0)              r2.0<1>:d     r32.0<1;1,0>:d    3968:w              
        cmp (16|M0)   (lt)f1.0   null<1>:d     r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r28.0<1>:f       {$1.dst}
        add (16|M0)              r6.0<1>:d     r32.0<1;1,0>:d    2048:w               {$3.src}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r84.0<1>:f       {$2.dst}
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r12.0<1;0>:f      r12.0<1>:f       {$3.dst}
        mov (16|M0)              r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted,I@1}
(~f1.0) goto (16|M0)                         L4088                  L4088                
L4064:
        mov (16|M0)              r32.0<1>:f    r6.0<1;1,0>:f                    {Compacted}
// Next 16 values.
(W)     jmpi                                 L1184                                
L4088:
        join (16|M0)                         L4104                                
L4104:
        cmp (16|M0)   (lt)f1.1   null<1>:d     r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {F@2}
(~f1.1) goto (16|M0)                         L4336                  L4336                
// Remainder loop, one value per trip.
L4136:
        add (16|M0)              r16.0<1>:d    r68.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r18.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r18.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   30:w              
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r9.0<1>:ud    r19.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r12.1<2>:ud   r6.0<1;0>:ud      r16.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r14.1<2>:ud   r6.0<1;0>:ud      r17.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M8)               r14.0<2>:d    r9.0<1;1,0>:d                   
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     128:w               {Compacted}
// Load x[g][i].
        send.ugm (16|M0)         r16      r12     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.0   null<1>:d     r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
        mad (16|M0)              r10.0<1>:f    r10.0<1;0>:f      r16.0<1;0>:f      r16.0<1>:f       {Compacted,$4.dst}
(f1.0)  goto.b (16|M0)                       L4336                  L4136                
L4336:
        join (16|M0)                         L4352                                
L4352:
(W)     mov (16|M0)              r6.0<1>:ud    0x0:ud                             
        mov (16|M0)              r6.0<1>:f     r10.0<1;1,0>:f                   {Compacted,A@1}
(W)     add (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (4|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r6.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     mov (8|M0)               r6.0<1>:w     0x76543210:v                               {A@1}
(W)     add (1|M0)               r7.0<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f   
(W)     add (8|M0)               r6.8<1>:w     r6.0<1;1,0>:w     8:w               {I@1}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r6.0<1;1,0>:w     0:w               {I@1}
(~f0.1) goto (16|M0)                         L4560                  L4560                
L4528:
(W)     shl (1|M0)               r5.0<1>:d     r69.8<0;1,0>:ub   2:w              
// Lane 0 of each subgroup stores its sum to SLM partial[subgroup id].
(W)     send.slm (1|M0)          null     r5      r7:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4560:
        join (16|M0)                         L4576                                
L4576:
// SLM fence, then the barrier: all partial[] writes are visible.
(W)     send.slm (1|M0)          r6       r69     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$6.dst}
(W)     mov (1|M0)               r6.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r6.10<1>:ub   r69.11<0;1,0>:ub                 {F@1}
// Signal the work-group barrier.
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mul (1|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r5.2<0;1,0>:uw  
(W)     mach (1|M0)              r5.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {$5.src}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r5.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r68.2<1>:d    r5.0<0;1,0>:d     15:w               {Compacted,I@1}
(W)     shr (1|M0)               r5.4<1>:ud    r68.2<0;1,0>:ud   4:w               {I@1}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.4<0;1,0>:d     0:w               {I@1}
(~f1.1) goto (16|M0)                         L4792                  L4792                
L4768:
(W)     mov (1|M0)               r5.3<1>:f     0.0:f                               {Compacted}
        goto (16|M0)                         L4792                  L4936                
L4792:
        join (16|M0)                         L4936                                
L4808:
(W)     mov (1|M0)               r5.1<1>:d     0:w                              
(W)     mov (1|M0)               r5.2<1>:f     0.0:f                               {Compacted}
L4832:
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r6.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r5.1<1>:d     r5.1<0;1,0>:d     1:w               {Compacted}
// Load partial[k] while adding up the group total.
(W)     send.slm (1|M0)          r5       r6      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r5.1<0;1,0>:ud    r5.4<0;1,0>:ud   {$8.dst}
(W)     add (1|M0)               r5.2<1>:f     r5.2<0;1,0>:f     r5.0<0;1,0>:f   
(W)     mov (1|M0)               r5.3<1>:f     r5.2<0;1,0>:f                    {F@1}
(f0.1)  goto.b (16|M0)                       L4936                  L4832                
L4936:
        join (16|M0)                         L4952                                
L4952:
(W)     mov (1|M0)               r5.0<1>:f     r4.6<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r68.2<1>:ud   0x4F800000:ud                             
(W)     and (1|M0)    (eq)f1.0   r5.2<1>:d     r5.0<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r5.0<0;1,0>:d     8388607:d              
(W&f1.0) sel (1|M0)              r5.1<1>:f     r68.2<0;1,0>:f    1.0:f               {I@3}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r5.2<0;1,0>:ud    0x64000000:ud              {A@1}
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r5.2<0;1,0>:d     0:w              
(W&~f1.0) sel (1|M0)             r5.1<1>:f     r5.1<0;1,0>:f     0x2F800000:f              
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     mul (1|M0)               r68.2<1>:f    r5.0<0;1,0>:f     r5.1<0;1,0>:f    {F@1}
(W)     math.inv (1|M0)          r68.2<1>:f    r68.2<0;1,0>:f                   {@1,$9}
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r68.2<1>:f    r68.2<0;1,0>:f    r5.3<0;1,0>:f    {$9.dst}
(W)     mul (1|M0)               r5.1<1>:f     r68.2<0;1,0>:f    r5.1<0;1,0>:f    {F@1}
(W&~f1.1) sel (1|M0)             r68.2<1>:f    r5.1<0;1,0>:f     1.0:f               {F@1}
(W)     add (1|M0)               r4.2<1>:f     r68.2<0;1,0>:f    r4.7<0;1,0>:f    {F@1}
(W)     math.rsqt (1|M0)         r4.2<1>:f     r4.2<0;1,0>:f                    {@1,$10}
(f0.0)  goto (16|M0)                         L5248                  L5248                
L5224:
        mov (16|M0)              r2.0<1>:f     r76.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L5248                  L13960                
L5248:
        join (16|M0)                         L13960                                
L5264:
        mov (16|M0)              r2.0<1>:f     r76.0<1;1,0>:f                   {Compacted}
// Loop: 16 values per work-item, y = x * scale * w (scale = rsqrt(total / width + epsilon)).
L5272:
        add (16|M0)              r22.0<1>:d    r68.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted,F@1}
        sync.allrd                           ($7,$11)                
        shl (16|M0)              r6.0<1>:d     r22.0<1;1,0>:d    2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.dst}
        addc (8|M0)              r34.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add3 (16|M0)             r28.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       128:w              
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r35.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r8.0<1>:d     r28.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r75.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r70.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r50.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       128:w              
        mov (8|M0)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r70.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        shl (16|M0)              r6.0<1>:d     r50.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r87.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r18.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       256:w              
        mov (8|M0)               r76.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r9.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r8.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r32.0<1>:ud   r70.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r48.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       256:w              
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r33.0<1>:ud   r70.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        shl (16|M0)              r6.0<1>:d     r48.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r86.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r14.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       384:w              
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r9.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r10.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r70.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r46.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       384:w              
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r70.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        shl (16|M0)              r8.0<1>:d     r46.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r83.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r44.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       512:w              
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r10.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       512:w              
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r70.0<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@7}
        shl (16|M0)              r24.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r70.0<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
        shl (16|M0)              r38.0<1>:d    r44.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M8)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r24.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        add3 (16|M0)             r56.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       640:w              
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r25.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r40.0<1>:d    r56.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r70.0<0;1,0>:ud   r38.0<1;1,0>:ud  {AccWrEn,Compacted}
        shr (16|M0)              r52.0<1>:ud   r22.0<1;1,0>:ud   30:w              
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r70.0<0;1,0>:ud   r39.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   30:w              
        mov (8|M8)               r79.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r54.0<1>:ud   r40.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@7}
        shr (16|M0)              r50.0<1>:ud   r50.0<1;1,0>:ud   30:w              
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r55.0<1>:ud   r41.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        shr (16|M0)              r48.0<1>:ud   r48.0<1;1,0>:ud   30:w              
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        shr (16|M0)              r46.0<1>:ud   r46.0<1;1,0>:ud   30:w              
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        shr (16|M0)              r44.0<1>:ud   r44.0<1;1,0>:ud   30:w              
        shr (16|M0)              r56.0<1>:ud   r56.0<1;1,0>:ud   30:w              
        mov (8|M8)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r39.1<2>:ud   r36.0<1;0>:ud     r52.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M8)              r41.1<2>:ud   r75.0<1;0>:ud     r53.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M8)              r5.0<1>:ud    r82.0<1;0>:ud     r68.1<0;0>:ud     r47.0<1>:ud      {I@7}
        mov (8|M0)               r39.0<2>:d    r34.0<1;1,0>:d                  
        add3 (8|M8)              r36.1<2>:ud   r71.0<1;0>:ud     r29.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r41.0<2>:d    r35.0<1;1,0>:d                  
        mov (8|M8)               r36.0<2>:d    r27.0<1;1,0>:d                  
        add3 (8|M0)              r34.1<2>:ud   r76.0<1;0>:ud     r28.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r34.0<2>:d    r26.0<1;1,0>:d                  
        add3 (8|M8)              r28.1<2>:ud   r67.0<1;0>:ud     r19.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r26.1<2>:ud   r72.0<1;0>:ud     r18.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r28.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r26.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M8)              r18.1<2>:ud   r63.0<1;0>:ud     r15.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r16.1<2>:ud   r66.0<1;0>:ud     r14.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r18.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r16.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r14.1<2>:ud   r59.0<1;0>:ud     r11.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r12.1<2>:ud   r64.0<1;0>:ud     r10.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r14.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r12.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r10.1<2>:ud   r43.0<1;0>:ud     r57.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r8.1<2>:ud    r38.0<1;0>:ud     r56.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r10.0<2>:d    r55.0<1;1,0>:d                  
        add3 (8|M8)              r43.0<1>:ud   r79.0<1;0>:ud     r68.1<0;0>:ud     r45.0<1>:ud     
        mov (8|M0)               r8.0<2>:d     r54.0<1;1,0>:d                  
        add3 (8|M0)              r38.0<1>:ud   r58.0<1;0>:ud     r68.1<0;0>:ud     r44.0<1>:ud     
        add3 (8|M0)              r54.0<1>:ud   r78.0<1;0>:ud     r68.1<0;0>:ud     r52.0<1>:ud     
        add3 (8|M0)              r52.0<1>:ud   r74.0<1;0>:ud     r68.1<0;0>:ud     r50.0<1>:ud     
        add3 (8|M0)              r50.0<1>:ud   r62.0<1;0>:ud     r68.1<0;0>:ud     r48.0<1>:ud     
        add3 (8|M0)              r48.0<1>:ud   r60.0<1;0>:ud     r68.1<0;0>:ud     r46.0<1>:ud     
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r101     r26     null:0  0x0            0x08200580           {$12} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r97      r12     null:0  0x0            0x08200580           {A@7,$13} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r95      r8      null:0  0x0            0x08200580           {A@6,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r51.0<1>:ud   r86.0<1;0>:ud     r68.1<0;0>:ud     r51.0<1>:ud     
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r26.1<2>:ud   r54.0<1;1,0>:ud                  {I@5}
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r9.1<2>:ud    r48.0<1;1,0>:ud                  {I@3}
        mov (8|M8)               r11.1<2>:ud   r5.0<1;1,0>:ud                   {$13.src}
        add3 (16|M0)             r54.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       640:w              
        mov (8|M0)               r9.0<2>:d     r6.0<1;1,0>:d                   
        mov (8|M8)               r11.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r5.1<2>:ud    r38.0<1;1,0>:ud                 
        mov (8|M8)               r7.1<2>:ud    r43.0<1;1,0>:ud                 
        mov (8|M0)               r5.0<2>:d     r24.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r25.0<1;1,0>:d                  
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r99      r16     null:0  0x0            0x08200580           {$15} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r85      r5      null:0  0x0            0x08200580           {A@1,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r53.0<1>:ud   r87.0<1;0>:ud     r68.1<0;0>:ud     r53.0<1>:ud     
        mov (8|M0)               r26.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M0)               r17.1<2>:ud   r52.0<1;1,0>:ud                  {$15.src}
        shl (16|M0)              r6.0<1>:d     r54.0<1;1,0>:d    2:w               {Compacted,$0.src}
        mov (8|M8)               r19.1<2>:ud   r51.0<1;1,0>:ud                 
        mov (8|M0)               r17.0<2>:d    r32.0<1;1,0>:d                  
        mov (8|M8)               r19.0<2>:d    r33.0<1;1,0>:d                  
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r46      r39     null:0  0x0            0x08200580           {$1} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r38      r17     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r28.1<2>:ud   r53.0<1;1,0>:ud                 
        addc (8|M0)              r32.0<1>:ud   r70.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M8)               r28.0<2>:d    r21.0<1;1,0>:d                  
        add3 (16|M0)             r20.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       768:w               {$2.src}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r87      r9      null:0  0x0            0x08200580           {$3} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r76.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        shl (16|M0)              r10.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M8)              r33.0<1>:ud   r70.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r49.0<1>:ud   r83.0<1;0>:ud     r68.1<0;0>:ud     r49.0<1>:ud     
        add3 (16|M0)             r52.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       768:w              
        mov (8|M8)               r83.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r10.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        mov (8|M0)               r13.1<2>:ud   r50.0<1;1,0>:ud                 
        mov (8|M8)               r15.1<2>:ud   r49.0<1;1,0>:ud                  {I@5}
        shl (16|M0)              r8.0<1>:d     r52.0<1;1,0>:d    2:w               {Compacted,I@5}
        mov (8|M0)               r13.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r15.0<2>:d    r31.0<1;1,0>:d                  
        addc (8|M8)              r19.0<1>:ud   r11.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r89      r13     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (16|M0)             r16.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       896:w               {$4.src}
        addc (8|M0)              r30.0<1>:ud   r70.0<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted}
        shl (16|M0)              r6.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r70.0<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r50.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       896:w              
        mov (8|M8)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r10.0<1>:d    r50.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r12.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1024:w              
        mov (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r70.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r70.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn}
        add3 (16|M0)             r48.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1024:w              
        mov (8|M8)               r79.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r24.0<1>:d    r48.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r42.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1152:w               {$1.src}
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r70.0<0;1,0>:ud   r24.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r40      r26     null:0  0x0            0x08200580           {$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        shl (16|M0)              r26.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M8)              r7.0<1>:ud    r70.0<0;1,0>:ud   r25.0<1;1,0>:ud  {AccWrEn}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r44      r34     null:0  0x0            0x08200580           {$6} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (16|M0)             r34.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1152:w               {$6.src}
        addc (8|M0)              r36.0<1>:ud   r26.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shl (16|M0)              r24.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r27.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r54.0<1>:ud   r54.0<1;1,0>:ud   30:w              
        mov (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r70.0<0;1,0>:ud   r24.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        shr (16|M0)              r52.0<1>:ud   r52.0<1;1,0>:ud   30:w              
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   30:w              
        shr (16|M0)              r50.0<1>:ud   r50.0<1;1,0>:ud   30:w              
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        shr (16|M0)              r42.0<1>:ud   r42.0<1;1,0>:ud   30:w              
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r70.0<0;1,0>:ud   r25.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r48.0<1>:ud   r48.0<1;1,0>:ud   30:w              
        shr (16|M0)              r34.0<1>:ud   r34.0<1;1,0>:ud   30:w              
        add3 (8|M8)              r26.1<2>:ud   r71.0<1;0>:ud     r21.0<1;0>:ud     r4.1<0>:ud       {I@7}
        add3 (8|M0)              r24.1<2>:ud   r62.0<1;0>:ud     r20.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M8)               r26.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r24.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M8)              r20.1<2>:ud   r67.0<1;0>:ud     r17.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r18.1<2>:ud   r60.0<1;0>:ud     r16.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r20.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M8)              r16.1<2>:ud   r63.0<1;0>:ud     r13.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r14.1<2>:ud   r58.0<1;0>:ud     r12.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r16.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r14.0<2>:d    r10.0<1;1,0>:d                  
        add3 (8|M8)              r12.1<2>:ud   r59.0<1;0>:ud     r43.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r10.1<2>:ud   r56.0<1;0>:ud     r42.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r12.0<2>:d    r37.0<1;1,0>:d                  
        mov (8|M0)               r10.0<2>:d    r36.0<1;1,0>:d                  
        add3 (8|M0)              r56.0<1>:ud   r76.0<1;0>:ud     r68.1<0;0>:ud     r54.0<1>:ud     
        add3 (8|M8)              r37.0<1>:ud   r79.0<1;0>:ud     r68.1<0;0>:ud     r51.0<1>:ud     
        add3 (8|M0)              r54.0<1>:ud   r74.0<1;0>:ud     r68.1<0;0>:ud     r52.0<1>:ud     
        add3 (8|M0)              r52.0<1>:ud   r72.0<1;0>:ud     r68.1<0;0>:ud     r50.0<1>:ud     
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r93      r14     null:0  0x0            0x08200580           {A@7,$8} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r91      r10     null:0  0x0            0x08200580           {A@5,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r5.0<1>:ud    r78.0<1;0>:ud     r68.1<0;0>:ud     r49.0<1>:ud     
        add3 (8|M0)              r36.0<1>:ud   r64.0<1;0>:ud     r68.1<0;0>:ud     r34.0<1>:ud     
        add3 (8|M0)              r50.0<1>:ud   r66.0<1;0>:ud     r68.1<0;0>:ud     r48.0<1>:ud     
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M8)               r15.1<2>:ud   r37.0<1;1,0>:ud                  {I@6}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r13.1<2>:ud   r52.0<1;1,0>:ud                  {I@5}
        add3 (8|M8)              r34.0<1>:ud   acc0.0<1;0>:ud    r68.1<0;0>:ud     r35.0<1>:ud     
        mov (8|M8)               r15.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r13.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M8)               r11.1<2>:ud   r5.0<1;1,0>:ud                   {I@7}
        mov (8|M0)               r9.1<2>:ud    r50.0<1;1,0>:ud                  {I@7}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r50      r13     null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r11.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r9.0<2>:d     r6.0<1;1,0>:d                   
        add3 (16|M0)             r14.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1280:w               {$7.src}
        mov (8|M8)               r7.1<2>:ud    r34.0<1;1,0>:ud                 
        mov (8|M0)               r5.1<2>:ud    r36.0<1;1,0>:ud                 
        mov (8|M8)               r7.0<2>:d     r29.0<1;1,0>:d                  
        mov (8|M0)               r5.0<2>:d     r28.0<1;1,0>:d                  
        add3 (8|M8)              r55.0<1>:ud   r83.0<1;0>:ud     r68.1<0;0>:ud     r55.0<1>:ud     
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r83      r9      null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r53.0<1>:ud   r82.0<1;0>:ud     r68.1<0;0>:ud     r53.0<1>:ud     
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r81      r5      null:0  0x0            0x08200580           {A@1,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$11.src}
        shl (16|M0)              r8.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted,$10.src}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r77      r24     null:0  0x0            0x08200580           {$12} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r24.1<2>:ud   r56.0<1;1,0>:ud                  {$12.src}
        add3 (16|M0)             r56.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1280:w              
        mov (8|M8)               r26.1<2>:ud   r55.0<1;1,0>:ud                 
        mov (8|M0)               r24.0<2>:d    r32.0<1;1,0>:d                  
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r6.0<1>:d     r56.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M8)               r26.0<2>:d    r33.0<1;1,0>:d                  
        addc (8|M8)              r13.0<1>:ud   r9.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r42      r18     null:0  0x0            0x08200580           {$13} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (16|M0)             r10.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1408:w              
        mov (8|M8)               r103.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r17.1<2>:ud   r54.0<1;1,0>:ud                  {$13.src}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r54      r24     null:0  0x0            0x08200580           {A@1,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r19.1<2>:ud   r53.0<1;1,0>:ud                 
        mov (8|M0)               r17.0<2>:d    r30.0<1;1,0>:d                  
        addc (8|M0)              r24.0<1>:ud   r70.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,$14.src}
        mov (8|M8)               r19.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r52      r17     null:0  0x0            0x08200580           {A@2,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M8)              r25.0<1>:ud   r70.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        shl (16|M0)              r16.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,$15.src}
        add3 (16|M0)             r48.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1408:w              
        mov (8|M8)               r106.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r16.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (16|M0)              r6.0<1>:d     r48.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r17.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r58.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1536:w              
        mov (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r70.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r16.0<1>:d    r58.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r70.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r34.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1536:w              
        mov (8|M8)               r79.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r16.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r26.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r17.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r32.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1664:w              
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r70.0<0;1,0>:ud   r26.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
        shl (16|M0)              r16.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r70.0<0;1,0>:ud   r27.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r75.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r16.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r17.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r58.0<1>:ud   r58.0<1;1,0>:ud   30:w              
        shr (16|M0)              r34.0<1>:ud   r34.0<1;1,0>:ud   30:w              
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   30:w              
        mov (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (16|M0)              r56.0<1>:ud   r56.0<1;1,0>:ud   30:w              
        shr (16|M0)              r48.0<1>:ud   r48.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r26.1<2>:ud   r64.0<1;0>:ud     r14.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M8)              r28.1<2>:ud   r103.0<1;0>:ud    r15.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M8)              r17.0<1>:ud   r75.0<1;0>:ud     r68.1<0;0>:ud     r35.0<1>:ud      {I@7}
        mov (8|M0)               r26.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r28.0<2>:d    r13.0<1;1,0>:d                  
        add3 (8|M8)              r15.1<2>:ud   r67.0<1;0>:ud     r11.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r13.1<2>:ud   r62.0<1;0>:ud     r10.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r15.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M8)              r11.1<2>:ud   r63.0<1;0>:ud     r59.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r13.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M0)              r9.1<2>:ud    r60.0<1;0>:ud     r58.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r11.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r9.0<2>:d     r6.0<1;1,0>:d                   
        add3 (8|M8)              r7.1<2>:ud    r71.0<1;0>:ud     r33.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r5.1<2>:ud    r36.0<1;0>:ud     r32.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r7.0<2>:d     r31.0<1;1,0>:d                  
        mov (8|M0)               r5.0<2>:d     r30.0<1;1,0>:d                  
        add3 (8|M0)              r30.0<1>:ud   r66.0<1;0>:ud     r68.1<0;0>:ud     r34.0<1>:ud     
        add3 (8|M0)              r36.0<1>:ud   r74.0<1;0>:ud     r68.1<0;0>:ud     r56.0<1>:ud     
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r73      r5      null:0  0x0            0x08200580           {A@1,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r32.0<1>:ud   r72.0<1;0>:ud     r68.1<0;0>:ud     r48.0<1>:ud     
        add3 (8|M8)              r31.0<1>:ud   r79.0<1;0>:ud     r68.1<0;0>:ud     r49.0<1>:ud     
        add3 (16|M0)             r34.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1664:w              
        mov (8|M0)               r5.1<2>:ud    r30.0<1;1,0>:ud                  {$0.src}
        mov (8|M8)               r7.1<2>:ud    r17.0<1;1,0>:ud                 
        mov (8|M0)               r5.0<2>:d     r18.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r19.0<1;1,0>:d                  
        add3 (8|M8)              r33.0<1>:ud   r106.0<1;0>:ud    r68.1<0;0>:ud     r57.0<1>:ud     
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r56      r9      null:0  0x0            0x08200580           {A@1,$1} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r64      r5      null:0  0x0            0x08200580           {$2} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r9.1<2>:ud    r32.0<1;1,0>:ud                  {$1.src}
        mov (8|M8)               r11.1<2>:ud   r31.0<1;1,0>:ud                 
        shl (16|M0)              r6.0<1>:d     r34.0<1;1,0>:d    2:w               {Compacted,$2.src}
        mov (8|M0)               r9.0<2>:d     r20.0<1;1,0>:d                  
        mov (8|M8)               r11.0<2>:d    r21.0<1;1,0>:d                  
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r79      r26     null:0  0x0            0x08200580           {$3} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r66      r9      null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r28.0<1>:ud   r70.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,$3.src}
        add3 (16|M0)             r8.0<1>:d     r68.0<0;0>:d      r2.0<1;0>:d       1792:w               {$4.src}
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        addc (8|M8)              r29.0<1>:ud   r70.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r75      r13     null:0  0x0            0x08200580           {$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r107.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.1<2>:ud   r36.0<1;1,0>:ud                  {$5.src}
        mov (8|M8)               r15.1<2>:ud   r33.0<1;1,0>:ud                 
        addc (8|M0)              r6.0<1>:ud    r10.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        mov (8|M0)               r13.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M8)               r15.0<2>:d    r25.0<1;1,0>:d                  
        add3 (16|M0)             r32.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1792:w              
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r71      r13     null:0  0x0            0x08200580           {A@2,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        shl (16|M0)              r12.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M8)              r7.0<1>:ud    r11.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r30.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1920:w              
        mov (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r70.0<0;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@4}
        shl (16|M0)              r10.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r70.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn}
        add3 (16|M0)             r18.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1920:w              
        mov (8|M8)               r106.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r10.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r12.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r11.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r10.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r70.0<0;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (16|M0)              r34.0<1>:ud   r34.0<1;1,0>:ud   30:w              
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r70.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   30:w              
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@7}
        add3 (8|M8)              r13.1<2>:ud   r59.0<1;0>:ud     r9.0<1;0>:ud      r4.1<0>:ud       {I@6}
        mov (8|M0)               r104.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r13.0<2>:d    r7.0<1;1,0>:d                   
        add3 (8|M8)              r9.1<2>:ud    r15.0<1;0>:ud     r31.0<1;0>:ud     r4.1<0>:ud       {I@7}
        addc (8|M8)              r17.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r9.0<2>:d     r21.0<1;1,0>:d                  
        add3 (8|M8)              r31.0<1>:ud   r106.0<1;0>:ud    r68.1<0;0>:ud     r33.0<1>:ud     
        add3 (8|M8)              r15.0<1>:ud   r63.0<1;0>:ud     r68.1<0;0>:ud     r19.0<1>:ud      {I@7}
        add3 (8|M0)              r11.1<2>:ud   r48.0<1;0>:ud     r8.0<1;0>:ud      r4.1<0>:ud      
        mov (8|M0)               r11.0<2>:d    r6.0<1;1,0>:d                   
        add3 (8|M0)              r7.1<2>:ud    r36.0<1;0>:ud     r30.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r48.0<1>:ud   r62.0<1;0>:ud     r68.1<0;0>:ud     r34.0<1>:ud     
        mov (8|M0)               r7.0<2>:d     r20.0<1;1,0>:d                  
        add3 (8|M0)              r30.0<1>:ud   r58.0<1;0>:ud     r68.1<0;0>:ud     r18.0<1>:ud     
        add3 (8|M0)              r34.0<1>:ud   r60.0<1;0>:ud     r68.1<0;0>:ud     r32.0<1>:ud     
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r5       r11     null:0  0x0            0x08200580           {A@6,$8} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r36      r7      null:0  0x0            0x08200580           {A@3,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r11.1<2>:ud   r34.0<1;1,0>:ud                  {I@1}
        mov (8|M8)               r13.1<2>:ud   r31.0<1;1,0>:ud                 
        mov (8|M0)               r7.1<2>:ud    r30.0<1;1,0>:ud                  {$9.src}
        mov (8|M8)               r9.1<2>:ud    r15.0<1;1,0>:ud                 
        mov (8|M0)               r11.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r13.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M0)               r7.0<2>:d     r24.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r25.0<1;1,0>:d                  
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r60      r11     null:0  0x0            0x08200580           {A@3,$7} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r58      r7      null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r35.0<1>:ud   r107.0<1;0>:ud    r68.1<0;0>:ud     r35.0<1>:ud     
        mov (8|M8)               r114.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        shr (16|M0)              r12.0<1>:ud   r22.0<1;1,0>:ud   30:w               {$7.src}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,I@2}
        mul (16|M0)              acc2.0<1>:f   r44.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$6.dst}
        mov (8|M0)               r18.1<2>:ud   r48.0<1;1,0>:ud                 
        mov (8|M8)               r20.1<2>:ud   r35.0<1;1,0>:ud                 
        mul (16|M0)              r14.0<1>:f    acc0.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted,$5.dst}
        add3 (16|M0)             r46.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       128:w               {F@3}
        mov (8|M0)               r18.0<2>:d    r28.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              r48.0<1>:f    acc2.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted,I@4}
        mov (8|M8)               r20.0<2>:d    r29.0<1;1,0>:d                  
        add3 (8|M0)              r7.1<2>:ud    r104.0<1;0>:ud    r12.0<1;0>:ud     r4.5<0>:ud       {$10.src}
        add3 (8|M8)              r9.1<2>:ud    r114.0<1;0>:ud    r13.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r7.0<2>:d     r16.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r17.0<1;1,0>:d                  
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r62      r18     null:0  0x0            0x08200580           {A@5,$11} // wr:4+0, rd:2; load.ugm.d32.a64
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r14:2   0x0            0x08000584           {A@1,$12} // wr:4+2, rd:0; store.ugm.d32.a64
        shl (16|M0)              r10.0<1>:d    r46.0<1;1,0>:d    2:w               {Compacted,$12.src}
        add3 (16|M0)             r40.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       256:w              
        addc (8|M0)              r44.0<1>:ud   r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M0)              r8.0<1>:d     r40.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r104.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r45.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r32.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       384:w              
        mov (8|M8)               r103.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r38.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shl (16|M0)              r10.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r108.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r39.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r26.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       512:w              
        mov (8|M8)               r110.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r26.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r20.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       640:w               {$11.src}
        mov (8|M8)               r106.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r10.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r116.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r14.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       768:w              
        mov (8|M8)               r107.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r120.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        mul (16|M0)              r22.0<1>:f    r97.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$13.dst}
        mov (8|M8)               r122.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        mul (16|M0)              r34.0<1>:f    r101.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$12.dst}
        mul (16|M0)              r28.0<1>:f    r99.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$15.dst}
        mul (16|M0)              r16.0<1>:f    r95.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$14.dst}
        shr (16|M0)              r46.0<1>:ud   r46.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$12.dst}
        mul (16|M0)              r10.0<1>:f    r77.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,I@4}
        mov (8|M0)               r118.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   r42.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$13.dst}
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$4.dst}
        mul (16|M0)              r42.0<1>:f    r34.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,F@5}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (16|M0)              r34.0<1>:f    r28.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,F@5}
        mul (16|M0)              r28.0<1>:f    r22.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (16|M0)              r22.0<1>:f    r16.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@6}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (16|M0)              r16.0<1>:f    r10.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@6}
        mul (16|M0)              r54.0<1>:f    acc2.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted,$7.dst}
        add3 (8|M0)              r7.1<2>:ud    r104.0<1;0>:ud    r46.0<1;0>:ud     r4.5<0>:ud       {I@4}
        add3 (8|M8)              r9.1<2>:ud    r103.0<1;0>:ud    r47.0<1;0>:ud     r4.5<0>:ud       {F@2}
        mov (8|M0)               r7.0<2>:d     r44.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r45.0<1;1,0>:d                  
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r48:2   0x0            0x08000584           {A@2,$12} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r7.1<2>:ud    r108.0<1;0>:ud    r40.0<1;0>:ud     r4.5<0>:ud       {$12.src}
        add3 (8|M8)              r9.1<2>:ud    r110.0<1;0>:ud    r41.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r7.0<2>:d     r38.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r39.0<1;1,0>:d                  
        shr (16|M0)              r26.0<1>:ud   r26.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r42:2   0x0            0x08000584           {A@2,$13} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r7.1<2>:ud    r112.0<1;0>:ud    r32.0<1;0>:ud     r4.5<0>:ud       {$13.src}
        add3 (8|M8)              r9.1<2>:ud    r106.0<1;0>:ud    r33.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r7.0<2>:d     r30.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r31.0<1;1,0>:d                  
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r34:2   0x0            0x08000584           {A@2,$14} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r7.1<2>:ud    r116.0<1;0>:ud    r26.0<1;0>:ud     r4.5<0>:ud       {$14.src}
        add3 (8|M8)              r9.1<2>:ud    r107.0<1;0>:ud    r27.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r7.0<2>:d     r24.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r25.0<1;1,0>:d                  
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r28:2   0x0            0x08000584           {A@2,$15} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M8)               r114.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r7.1<2>:ud    r120.0<1;0>:ud    r20.0<1;0>:ud     r4.5<0>:ud       {$15.src}
        add3 (8|M8)              r9.1<2>:ud    r122.0<1;0>:ud    r21.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r7.0<2>:d     r18.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r19.0<1;1,0>:d                  
        add3 (16|M0)             r52.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       896:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r22:2   0x0            0x08000584           {A@2,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r7.1<2>:ud    r118.0<1;0>:ud    r14.0<1;0>:ud     r4.5<0>:ud       {$0.src}
        add3 (8|M8)              r9.1<2>:ud    r114.0<1;0>:ud    r15.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
        add3 (16|M0)             r40.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1024:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r16:2   0x0            0x08000584           {A@2,$1} // wr:4+2, rd:0; store.ugm.d32.a64
        shl (16|M0)              r10.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted,$1.src}
        addc (8|M0)              r50.0<1>:ud   r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shl (16|M0)              r8.0<1>:d     r40.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r88.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r51.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r32.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1152:w              
        mov (8|M8)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r34.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r10.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r96.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r35.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r28.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1280:w              
        mov (8|M8)               r86.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r28.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r100.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r24.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1408:w              
        mov (8|M8)               r87.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r10.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r104.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r20.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1536:w              
        mov (8|M8)               r98.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r20.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r106.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r16.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1664:w              
        mov (8|M8)               r95.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r10.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r108.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r12.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1792:w              
        mov (8|M8)               r90.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r110.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        mul (16|M0)              r46.0<1>:f    r56.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$1.dst}
        mov (8|M8)               r99.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        mul (16|M0)              r44.0<1>:f    r91.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$9.dst}
        mul (16|M0)              r48.0<1>:f    r75.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$5.dst}
        mul (16|M0)              acc2.0<1>:f   r93.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$8.dst}
        mul (16|M0)              r42.0<1>:f    r79.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted}
        shr (16|M0)              r52.0<1>:ud   r52.0<1;1,0>:ud   30:w              
        mul (16|M0)              r56.0<1>:f    r73.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$0.dst}
        mov (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              r8.0<1>:f     r5.0<1;1,0>:f     r4.2<0;1,0>:f    {Compacted,A@1}
        mul (16|M0)              r6.0<1>:f     r36.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$9.dst}
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        mul (16|M0)              r36.0<1>:f    acc2.0<1;1,0>:f   r83.0<1;1,0>:f   {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (16|M0)              r38.0<1>:f    r44.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              r44.0<1>:f    r42.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted,F@6}
        mul (16|M0)              r42.0<1>:f    r48.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r48.0<1>:f    r46.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r46.0<1>:f    r56.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (16|M0)              r56.0<1>:f    r8.0<1;1,0>:f     r60.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (16|M0)              r60.0<1>:f    r6.0<1;1,0>:f     r58.0<1;1,0>:f   {Compacted,F@7}
        add3 (8|M0)              r5.1<2>:ud    r88.0<1;0>:ud     r52.0<1;0>:ud     r4.5<0>:ud       {F@1}
        add3 (8|M8)              r7.1<2>:ud    r78.0<1;0>:ud     r53.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r50.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r51.0<1;1,0>:d                  
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r54:2   0x0            0x08000584           {A@2,$12} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r96.0<1;0>:ud     r40.0<1;0>:ud     r4.5<0>:ud       {$12.src}
        add3 (8|M8)              r7.1<2>:ud    r86.0<1;0>:ud     r41.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r34.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r35.0<1;1,0>:d                  
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r36:2   0x0            0x08000584           {A@2,$13} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r100.0<1;0>:ud    r32.0<1;0>:ud     r4.5<0>:ud       {$13.src}
        add3 (8|M8)              r7.1<2>:ud    r87.0<1;0>:ud     r33.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r30.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r31.0<1;1,0>:d                  
        shr (16|M0)              r24.0<1>:ud   r24.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r38:2   0x0            0x08000584           {A@2,$14} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r104.0<1;0>:ud    r28.0<1;0>:ud     r4.5<0>:ud       {$14.src}
        add3 (8|M8)              r7.1<2>:ud    r98.0<1;0>:ud     r29.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r26.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r27.0<1;1,0>:d                  
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r44:2   0x0            0x08000584           {A@2,$15} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r106.0<1;0>:ud    r24.0<1;0>:ud     r4.5<0>:ud       {$15.src}
        add3 (8|M8)              r7.1<2>:ud    r95.0<1;0>:ud     r25.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r22.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r23.0<1;1,0>:d                  
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r42:2   0x0            0x08000584           {A@2,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r108.0<1;0>:ud    r20.0<1;0>:ud     r4.5<0>:ud       {$0.src}
        add3 (8|M8)              r7.1<2>:ud    r90.0<1;0>:ud     r21.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r18.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r19.0<1;1,0>:d                  
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r48:2   0x0            0x08000584           {A@2,$1} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M8)               r102.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r5.1<2>:ud    r110.0<1;0>:ud    r16.0<1;0>:ud     r4.5<0>:ud       {$1.src}
        add3 (8|M8)              r7.1<2>:ud    r99.0<1;0>:ud     r17.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r14.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r15.0<1;1,0>:d                  
        add (16|M0)              r14.0<1>:d    r2.0<1;1,0>:d     2048:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r46:2   0x0            0x08000584           {A@2,$2} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r112.0<1;0>:ud    r12.0<1;0>:ud     r4.5<0>:ud       {$2.src}
        add3 (8|M8)              r7.1<2>:ud    r102.0<1;0>:ud    r13.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r11.0<1;1,0>:d                  
        add3 (16|M0)             r10.0<1>:d    r68.0<0;0>:d      r2.0<1;0>:d       1920:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r56:2   0x0            0x08000584           {A@2,$3} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.src}
        shl (16|M0)              r6.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r7.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     3968:w              
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
        add3 (8|M0)              r5.1<2>:ud    r16.0<1;0>:ud     r10.0<1;0>:ud     r4.5<0>:ud      
        add3 (8|M8)              r7.1<2>:ud    r18.0<1;0>:ud     r11.0<1;0>:ud     r4.5<0>:ud       {I@3}
        mov (8|M0)               r5.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r13.0<1;1,0>:d                  
        mov (16|M0)              r2.0<1>:f     r14.0<1;1,0>:f                   {Compacted}
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r60:2   0x0            0x08000584           {A@1,$11} // wr:4+2, rd:0; store.ugm.d32.a64
(~f1.1) goto (16|M0)                         L13960                  L13960                
L13936:
        mov (16|M0)              r2.0<1>:f     r14.0<1;1,0>:f                   {Compacted}
// Next 16 values.
(W)     jmpi                                 L5272                                
L13960:
        join (16|M0)                         L13976                                
L13976:
        sync.nop                             null                             {Compacted,$10.dst}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {F@1}
(~f0.1) goto (16|M0)                         L14528                  L14528                
// Remainder loop, one value per trip.
L14016:
        sync.allrd                           ($4,$11)                
        add (16|M0)              r6.0<1>:d     r68.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted,$7.src}
        shl (16|M0)              r10.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r11.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r5.1<2>:ud    r22.0<1;0>:ud     r12.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r70.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r5.0<2>:d     r14.0<1;1,0>:d                  
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r70.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r7.1<2>:ud    r19.0<1;0>:ud     r13.0<1;0>:ud     r4.1<0>:ud       {I@5}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r14.0<1>:ud   r20.0<1;0>:ud     r68.1<0;0>:ud     r12.0<1>:ud      {I@4}
        mov (8|M8)               r7.0<2>:d     r15.0<1;1,0>:d                  
        add3 (8|M8)              r9.0<1>:ud    acc0.0<1;0>:ud    r68.1<0;0>:ud     r13.0<1>:ud     
// Load x[g][i].
        send.ugm (16|M0)         r18      r5      null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r5.1<2>:ud    r14.0<1;1,0>:ud                  {$5.src}
        mov (8|M8)               r7.1<2>:ud    r9.0<1;1,0>:ud                   {I@2}
        mov (8|M0)               r5.0<2>:d     r16.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r17.0<1;1,0>:d                  
        addc (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
// Load w[g % streams][i].
        send.ugm (16|M0)         r16      r5      null:0  0x0            0x08200580           {A@2,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     128:w               {Compacted}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@3}
        mul (16|M0)              acc2.0<1>:f   r18.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$5.dst}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              r10.0<1>:f    acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,I@3}
        add3 (8|M0)              r5.1<2>:ud    r20.0<1;0>:ud     r12.0<1;0>:ud     r4.5<0>:ud      
        add3 (8|M8)              r7.1<2>:ud    r18.0<1;0>:ud     r13.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M0)               r5.0<2>:d     r14.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r15.0<1;1,0>:d                  
// Store y[g][i].
        send.ugm (16|M0)         null     r5      r10:2   0x0            0x08000584           {A@1,$4} // wr:4+2, rd:0; store.ugm.d32.a64
(f1.0)  goto.b (16|M0)                       L14528                  L14016                
L14528:
        join (16|M0)                         L14544                                
L14544:
(W)     mov (8|M0)               r112.0<1>:f   r69.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14568:
(W)     mov (16|M0)              null<1>:ud    0x85305987:ud                             
(W)     mov (16|M0)              null<1>:ud    0x887F46E2:ud                             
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
