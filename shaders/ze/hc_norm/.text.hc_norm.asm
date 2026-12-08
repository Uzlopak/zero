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
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.0<0;1,0>:d     0:w               {A@1}
(W)     mov (1|M0)               r5.2<1>:d     r69.1<0;1,0>:d                   {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r4.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r68.0<1>:d    r5.2<0;1,0>:d     r4.6<0;1,0>:d   
(~f1.1) goto (16|M0)                         L416                  L416                
L384:
(W)     mov (1|M0)               r5.7<1>:d     -1:w                              
        goto (16|M0)                         L416                  L848                
L416:
        join (16|M0)                         L848                                
L432:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r5.0<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r5.3<1>:f     r5.2<0;1,0>:ud                  
(W)     mov (1|M0)               r5.1<1>:ud    r5.6<0;1,0>:f                    {F@2}
(W)     math.inv (1|M0)          r68.1<1>:f    r5.6<0;1,0>:f                    {$3}
(W)     add (1|M0)               r68.4<1>:d    r5.0<0;1,0>:d     -r5.1<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r5.1<1>:f     0xB4C00000:f                               {Compacted,I@1}
(W)     mov (1|M0)               r5.4<1>:f     r68.4<0;1,0>:ud                  {$3.dst}
(W)     mad (1|M0)               r68.3<1>:f    r68.1<0;0>:f      r5.1<0;0>:f       r68.1<0>:f       {F@2}
(W)     mov (1|M0)               r5.1<1>:ud    r5.3<0;1,0>:f                    {F@1}
(W)     mul (1|M0)               r68.1<1>:f    r5.3<0;1,0>:f     r68.3<0;1,0>:f  
(W)     add (1|M0)               r68.5<1>:d    r5.2<0;1,0>:d     -r5.1<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r68.2<1>:ud   r68.1<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r5.5<1>:f     r68.5<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r68.1<1>:f    r68.2<0;1,0>:ud                  {I@1}
(W)     mad (1|M0)               r68.4<1>:f    r5.3<0;0>:f       r68.1<0;0>:f      -r5.6<0>:f       {F@1}
(W)     mad (1|M0)               r5.1<1>:f     r5.5<0;0>:f       r68.1<0;0>:f      -r5.4<0>:f      
(W)     add (1|M0)               r5.1<1>:f     r68.4<0;1,0>:f    r5.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r68.1<1>:f    r68.3<0;1,0>:f    r5.1<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.1<1>:ud    r68.1<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r68.1<1>:d    r5.1<0;1,0>:d     r68.2<0;1,0>:d   {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r68.1<0;1,0>:d    r5.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r68.1<0;1,0>:d    r5.0<0;1,0>:d    {Compacted,$0.dst}
(W)     add (1|M0)               r5.1<1>:d     r5.2<0;1,0>:d     -r2.0<0;1,0>:d   {I@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(W&~f1.0) sel (1|M0)             r68.1<1>:d    r5.0<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r5.7<1>:d     r5.2<0;0>:d       -r2.0<0;0>:d      -r68.1<0>:d      {I@1}
L848:
        join (16|M0)                         L864                                
L864:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.7<0;1,0>:ud    r4.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r5.7<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,$1.dst}
        mov (16|M0)              r76.0<1>:d    r1.0<1;1,0>:uw                   {$0.dst}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r68.1<1>:d    r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r68.3<1>:d    r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r68.2<1>:ud   r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r68.3<0;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r2.1<1>:d     r68.1<0;1,0>:d    r68.2<0;1,0>:d   {I@2}
(W)     shl (1|M0)               r68.1<1>:d    r68.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     subb (1|M0)              r70.0<1>:ud   r3.0<0;1,0>:ud    r68.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     shr (1|M0)               r68.2<1>:ud   r68.0<0;1,0>:ud   30:w              
(W)     add3 (1|M0)              r68.3<1>:ud   r2.0<0;0>:ud      r2.1<0;0>:ud      r4.3<0>:ud       {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r68.1<1>:ud   -r2.0<0;0>:ud     r68.3<0;0>:ud     -r68.2<0>:ud     {I@1}
        add (16|M0)              r2.0<1>:d     r76.0<1;1,0>:d    1920:w               {Compacted}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(f0.0)  goto (16|M0)                         L1152                  L1152                
L1112:
        mov (16|M0)              r2.0<1>:f     0.0:f                               {Compacted,I@2}
        mov (16|M0)              r38.0<1>:d    r76.0<1;1,0>:d                  
        goto (16|M0)                         L1152                  L4096                
L1152:
        join (16|M0)                         L4096                                
L1168:
        mov (16|M0)              r32.0<1>:d    r76.0<1;1,0>:d                  
        mov (16|M0)              r2.0<1>:f     0.0:f                               {Compacted}
// Loop: 16 values of x per work-item (i, i + 128, ...), squares summed in order.
L1192:
        add (16|M0)              r44.0<1>:d    r68.0<0;1,0>:d    r32.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r6.0<1>:d     r44.0<1;1,0>:d    2:w               {Compacted,I@1}
        add3 (16|M0)             r60.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      128:w              
        addc (8|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M0)              r8.0<1>:d     r60.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r42.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      256:w              
        mov (8|M8)               r55.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r52.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r42.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r53.0<1>:ud   r9.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r50.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      384:w              
        mov (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r38.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r50.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r39.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r40.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      512:w              
        mov (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r48.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r40.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r49.0<1>:ud   r9.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r30.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      640:w              
        mov (8|M8)               r75.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r30.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r26.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      768:w              
        mov (8|M8)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r26.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r9.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r22.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      896:w              
        mov (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r22.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r18.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1024:w              
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r9.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r14.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1152:w              
        shr (16|M0)              r44.0<1>:ud   r44.0<1;1,0>:ud   30:w              
        mov (8|M8)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@6}
        shr (16|M0)              r60.0<1>:ud   r60.0<1;1,0>:ud   30:w              
        shl (16|M0)              r34.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@5}
        add3 (8|M0)              r5.1<2>:ud    r56.0<1;0>:ud     r44.0<1;0>:ud     r4.1<0>:ud       {I@5}
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r5.0<2>:d     r12.0<1;1,0>:d                  
        addc (8|M8)              r17.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r7.1<2>:ud    r55.0<1;0>:ud     r45.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r7.0<2>:d     r13.0<1;1,0>:d                  
        add3 (16|M0)             r10.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1280:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r56      r5      null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r42.0<1>:ud   r42.0<1;1,0>:ud   30:w              
        mov (8|M8)               r55.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r5.1<2>:ud    r72.0<1;0>:ud     r60.0<1;0>:ud     r4.1<0>:ud       {$4.src}
        add3 (8|M8)              r7.1<2>:ud    r71.0<1;0>:ud     r61.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M0)              r12.0<1>:ud   r34.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r5.0<2>:d     r52.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r53.0<1;1,0>:d                  
        shr (16|M0)              r50.0<1>:ud   r50.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r60      r5      null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r44.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r5.1<2>:ud    r64.0<1;0>:ud     r42.0<1;0>:ud     r4.1<0>:ud       {$5.src}
        add3 (8|M8)              r7.1<2>:ud    r59.0<1;0>:ud     r43.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M8)              r13.0<1>:ud   r35.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r5.0<2>:d     r38.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r39.0<1;1,0>:d                  
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r64      r5      null:0  0x0            0x08200580           {A@2,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r5.1<2>:ud    r58.0<1;0>:ud     r50.0<1;0>:ud     r4.1<0>:ud       {$6.src}
        add3 (8|M8)              r7.1<2>:ud    r75.0<1;0>:ud     r51.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M0)              r42.0<1>:ud   r44.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r5.0<2>:d     r48.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r49.0<1;1,0>:d                  
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r43.0<1>:ud   r45.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r44      r5      null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r54.0<1;0>:ud     r40.0<1;0>:ud     r4.1<0>:ud       {$7.src}
        add3 (8|M8)              r7.1<2>:ud    r78.0<1;0>:ud     r41.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r5.0<2>:d     r36.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r37.0<1;1,0>:d                  
        shr (16|M0)              r26.0<1>:ud   r26.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r40      r5      null:0  0x0            0x08200580           {A@2,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r46.0<1;0>:ud     r30.0<1;0>:ud     r4.1<0>:ud       {$8.src}
        add3 (8|M8)              r7.1<2>:ud    r67.0<1;0>:ud     r31.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r5.0<2>:d     r28.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r29.0<1;1,0>:d                  
        shr (16|M0)              r22.0<1>:ud   r22.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r72      r5      null:0  0x0            0x08200580           {A@2,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (16|M0)             r34.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1408:w              
        add3 (8|M0)              r5.1<2>:ud    r62.0<1;0>:ud     r26.0<1;0>:ud     r4.1<0>:ud       {$9.src}
        add3 (8|M8)              r7.1<2>:ud    r63.0<1;0>:ud     r27.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r5.0<2>:d     r24.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r25.0<1;1,0>:d                  
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r24      r5      null:0  0x0            0x08200580           {A@2,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r38.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M0)              r5.1<2>:ud    r66.0<1;0>:ud     r22.0<1;0>:ud     r4.1<0>:ud       {$10.src}
        add3 (8|M8)              r7.1<2>:ud    r47.0<1;0>:ud     r23.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r5.0<2>:d     r20.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r21.0<1;1,0>:d                  
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r20      r5      null:0  0x0            0x08200580           {A@2,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r5.1<2>:ud    r74.0<1;0>:ud     r18.0<1;0>:ud     r4.1<0>:ud       {$11.src}
        add3 (8|M8)              r7.1<2>:ud    r55.0<1;0>:ud     r19.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M0)              r36.0<1>:ud   r38.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r5.0<2>:d     r16.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r17.0<1;1,0>:d                  
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r16      r5      null:0  0x0            0x08200580           {A@2,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r5.1<2>:ud    r52.0<1;0>:ud     r14.0<1;0>:ud     r4.1<0>:ud       {$12.src}
        add3 (8|M8)              r7.1<2>:ud    r59.0<1;0>:ud     r15.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M8)              r37.0<1>:ud   r39.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r5.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r13.0<1;1,0>:d                  
        shr (16|M0)              r34.0<1>:ud   r34.0<1;1,0>:ud   30:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r52      r5      null:0  0x0            0x08200580           {A@2,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r5.1<2>:ud    r48.0<1;0>:ud     r10.0<1;0>:ud     r4.1<0>:ud       {$13.src}
        add3 (8|M8)              r7.1<2>:ud    r50.0<1;0>:ud     r11.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r5.0<2>:d     r42.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r43.0<1;1,0>:d                  
        add3 (16|M0)             r30.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1536:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r48      r5      null:0  0x0            0x08200580           {A@2,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r28.0<1;0>:ud     r34.0<1;0>:ud     r4.1<0>:ud       {$14.src}
        add3 (8|M8)              r7.1<2>:ud    r26.0<1;0>:ud     r35.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r5.0<2>:d     r36.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r37.0<1;1,0>:d                  
        add3 (16|M0)             r28.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1664:w              
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r36      r5      null:0  0x0            0x08200580           {A@2,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r6.0<1>:d     r30.0<1;1,0>:d    2:w               {Compacted,$15.src}
        addc (8|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M0)              r8.0<1>:d     r28.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r18.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1792:w              
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r9.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r12.0<1>:d    r68.0<0;0>:d      r32.0<1;0>:d      1920:w              
        mov (8|M8)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        shl (16|M0)              r22.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r5.1<2>:ud    r46.0<1;0>:ud     r30.0<1;0>:ud     r4.1<0>:ud       {I@5}
        add3 (8|M8)              r7.1<2>:ud    r35.0<1;0>:ud     r31.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r5.0<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r7.0<2>:d     r11.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r22.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@7}
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r80      r5      null:0  0x0            0x08200580           {A@2,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r5.1<2>:ud    r38.0<1;0>:ud     r28.0<1;0>:ud     r4.1<0>:ud       {$0.src}
        add3 (8|M8)              r7.1<2>:ud    r42.0<1;0>:ud     r29.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r5.0<2>:d     r26.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r27.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r23.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r28      r5      null:0  0x0            0x08200580           {A@3,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r5.1<2>:ud    r34.0<1;0>:ud     r18.0<1;0>:ud     r4.1<0>:ud       {$1.src}
        add3 (8|M8)              r7.1<2>:ud    r30.0<1;0>:ud     r19.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r5.0<2>:d     r14.0<1;1,0>:d                  
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r7.0<2>:d     r15.0<1;1,0>:d                  
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r84      r5      null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r26.0<1;0>:ud     r12.0<1;0>:ud     r4.1<0>:ud       {$2.src}
        add3 (8|M8)              r7.1<2>:ud    r18.0<1;0>:ud     r13.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r5.0<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r11.0<1;1,0>:d                  
// Load one of the 16 values of x[g][i].
        send.ugm (16|M0)         r12      r5      null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   r2.0<1;0>:f       r56.0<1;0>:f      r56.0<1>:f       {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r60.0<1>:f       {$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f       {$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r44.0<1>:f       {$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r40.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r72.0<1>:f       {$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r24.0<1>:f       {$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r20.0<1>:f       {$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r16.0<1>:f       {$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r52.0<1>:f       {$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r48.0<1>:f       {$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r36.0<1>:f       {$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r80.0<1;0>:f      r80.0<1>:f       {$0.dst}
        add (16|M0)              r2.0<1>:d     r32.0<1;1,0>:d    3968:w              
        cmp (16|M0)   (lt)f1.0   null<1>:d     r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
        add (16|M0)              r8.0<1>:d     r32.0<1;1,0>:d    2048:w               {$3.src}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r28.0<1>:f       {$1.dst}
        mov (16|M0)              r38.0<1>:f    r8.0<1;1,0>:f                    {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r84.0<1>:f       {$2.dst}
        mad (16|M0)              r2.0<1>:f     acc0.0<1;0>:f     r12.0<1;0>:f      r12.0<1>:f       {$3.dst}
(~f1.0) goto (16|M0)                         L4096                  L4096                
L4072:
        mov (16|M0)              r32.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
// Next 16 values.
(W)     jmpi                                 L1192                                
L4096:
        join (16|M0)                         L4112                                
L4112:
        cmp (16|M0)   (lt)f0.1   null<1>:d     r38.0<1;1,0>:ud   r4.6<0;1,0>:ud   {F@4}
(~f0.1) goto (16|M0)                         L4344                  L4344                
L4144:
// Remainder loop, one value per trip.
        add (16|M0)              r12.0<1>:d    r68.0<0;1,0>:d    r38.0<1;1,0>:d   {Compacted,F@2}
        shl (16|M0)              r16.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r14.0<1>:ud   r16.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r17.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r7.1<2>:ud    r6.0<1;0>:ud      r12.0<1;0>:ud     r4.1<0>:ud       {A@1}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r14.0<1;1,0>:d                  
        add3 (8|M8)              r9.1<2>:ud    r6.0<1;0>:ud      r13.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M8)               r9.0<2>:d     r15.0<1;1,0>:d                  
        add (16|M0)              r38.0<1>:d    r38.0<1;1,0>:d    128:w               {Compacted}
// Load x[g][i].
        send.ugm (16|M0)         r12      r7      null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.1   null<1>:d     r38.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
        mad (16|M0)              r2.0<1>:f     r2.0<1;0>:f       r12.0<1;0>:f      r12.0<1>:f       {Compacted,$4.dst}
(f1.1)  goto.b (16|M0)                       L4344                  L4144                
L4344:
        join (16|M0)                         L4360                                
L4360:
// Subgroup sum of the lanes' squares (sub_group_reduce_add) into r3.0.
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                             
        mov (16|M0)              r5.0<1>:f     r2.0<1;1,0>:f                    {Compacted,A@1}
(W)     add (8|M0)               r3.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (4|M0)               r2.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r2.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     mov (8|M0)               r2.0<1>:w     0x76543210:v                               {A@1}
(W)     add (1|M0)               r3.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f   
(W)     add (8|M0)               r2.8<1>:w     r2.0<1;1,0>:w     8:w               {A@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
(~f1.0) goto (16|M0)                         L4568                  L4568                
L4536:
(W)     shl (1|M0)               r2.0<1>:d     r69.8<0;1,0>:ub   2:w              
// Lane 0 of each subgroup stores its sum to SLM partial[subgroup id].
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4568:
        join (16|M0)                         L4584                                
L4584:
// SLM fence, then the barrier: all partial[] writes are visible.
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r2       r69     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     mov (1|M0)               r2.2<1>:ud    0x0:ud                             
// Signal the work-group barrier.
(W)     mov (2|M0)               r2.10<1>:ub   r69.11<0;1,0>:ub                
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@1,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// send: partial[0..7] in one SLM block load (r3.0..7), added in order from 0 into the total (r68.3); interleaved with
// total / width (the IEEE division: denormal scaling, math.inv and a fix-up), + epsilon, and scale = rsqrt into r4.2.
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                              {$7.src}
(W)     mov (1|M0)               r68.2<1>:f    r4.6<0;1,0>:ud                  
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {$8} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r68.5<1>:ud   0x4F800000:ud                             
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r68.2<0;1,0>:d    8388607:d               {F@1}
(W)     add (1|M0)               r68.3<1>:f    r3.0<0;1,0>:f     0.0:f               {Compacted,$8.dst}
(W)     add (1|M0)               r68.4<1>:f    r68.3<0;1,0>:f    r3.1<0;1,0>:f    {F@1}
(W)     and (1|M0)    (eq)f1.0   r68.3<1>:d    r68.2<0;1,0>:d    2139095040:d               {F@1}
(W)     add (1|M0)               r68.4<1>:f    r68.4<0;1,0>:f    r3.2<0;1,0>:f   
(W)     add (1|M0)               r68.6<1>:f    r68.4<0;1,0>:f    r3.3<0;1,0>:f    {F@1}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r68.3<0;1,0>:ud   0x64000000:ud              {I@1}
(W&f1.0) sel (1|M0)              r68.4<1>:f    r68.5<0;1,0>:f    1.0:f              
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r68.3<0;1,0>:d    0:w              
(W)     add (1|M0)               r68.5<1>:f    r68.6<0;1,0>:f    r3.4<0;1,0>:f    {F@2}
(W&~f1.1) sel (1|M0)             r68.4<1>:f    r68.4<0;1,0>:f    0x2F800000:f               {F@2}
(W)     add (1|M0)               r68.5<1>:f    r68.5<0;1,0>:f    r3.5<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r68.3<1>:f    r68.2<0;1,0>:f    r68.4<0;1,0>:f   {A@1}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r68.6<1>:f    r68.5<0;1,0>:f    r3.6<0;1,0>:f    {F@2}
        sync.nop                             null                             {Compacted,A@1}
(W)     math.inv (1|M0)          r68.5<1>:f    r68.3<0;1,0>:f                   {$9}
(W)     add (1|M0)               r68.3<1>:f    r68.6<0;1,0>:f    r3.7<0;1,0>:f    {$9.dst}
(W)     mul (1|M0)               r68.5<1>:f    r68.5<0;1,0>:f    r68.3<0;1,0>:f   {F@1}
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r68.3<0;1,0>:f    r68.2<0;1,0>:f   {I@1}
(W)     mul (1|M0)               r68.2<1>:f    r68.5<0;1,0>:f    r68.4<0;1,0>:f   {F@2}
(W&~f1.1) sel (1|M0)             r68.2<1>:f    r68.2<0;1,0>:f    1.0:f               {F@1}
(W)     add (1|M0)               r4.2<1>:f     r68.2<0;1,0>:f    r4.7<0;1,0>:f    {F@1}
(W)     math.rsqt (1|M0)         r4.2<1>:f     r4.2<0;1,0>:f                    {@1,$10}
(f0.0)  goto (16|M0)                         L5160                  L5160                
L5136:
        mov (16|M0)              r38.0<1>:f    r76.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L5160                  L13896                
L5160:
        join (16|M0)                         L13896                                
L5176:
        mov (16|M0)              r38.0<1>:f    r76.0<1;1,0>:f                   {Compacted}
// Loop: 16 values per work-item, y = x * scale * w (scale = rsqrt(total / width + epsilon)).
L5184:
        add (16|M0)              r20.0<1>:d    r68.0<0;1,0>:d    r38.0<1;1,0>:d   {Compacted,F@1}
        shl (16|M0)              r2.0<1>:d     r20.0<1;1,0>:d    2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.dst}
        addc (8|M0)              r32.0<1>:ud   r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add3 (16|M0)             r28.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      128:w              
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r33.0<1>:ud   r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,$11.src}
        shl (16|M0)              r6.0<1>:d     r28.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r70.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r50.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      128:w              
        mov (8|M0)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r70.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        shl (16|M0)              r2.0<1>:d     r50.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r87.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r24.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      256:w              
        mov (8|M0)               r76.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r6.0<1>:d     r24.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r75.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r70.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r48.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      256:w              
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r70.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        shl (16|M0)              r2.0<1>:d     r48.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r86.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r14.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      384:w              
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r6.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r70.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r46.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      384:w              
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r70.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        shl (16|M0)              r8.0<1>:d     r46.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r83.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r10.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      512:w              
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r70.0<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r44.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      512:w              
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r70.0<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
        shl (16|M0)              r36.0<1>:d    r44.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r54.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      640:w              
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r40.0<1>:d    r54.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r70.0<0;1,0>:ud   r36.0<1;1,0>:ud  {AccWrEn,Compacted}
        shr (16|M0)              r52.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        mov (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r70.0<0;1,0>:ud   r37.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   30:w              
        mov (8|M8)               r79.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r40.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@7}
        shr (16|M0)              r24.0<1>:ud   r24.0<1;1,0>:ud   30:w              
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        shr (16|M0)              r54.0<1>:ud   r54.0<1;1,0>:ud   30:w              
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r41.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r50.0<1>:ud   r50.0<1;1,0>:ud   30:w              
        shr (16|M0)              r48.0<1>:ud   r48.0<1;1,0>:ud   30:w              
        shr (16|M0)              r46.0<1>:ud   r46.0<1;1,0>:ud   30:w              
        shr (16|M0)              r44.0<1>:ud   r44.0<1;1,0>:ud   30:w              
        add3 (8|M8)              r42.1<2>:ud   r35.0<1;0>:ud     r53.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r40.1<2>:ud   r34.0<1;0>:ud     r52.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r42.0<2>:d    r33.0<1;1,0>:d                  
        mov (8|M0)               r40.0<2>:d    r32.0<1;1,0>:d                  
        add3 (8|M8)              r34.1<2>:ud   r75.0<1;0>:ud     r29.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r32.1<2>:ud   r76.0<1;0>:ud     r28.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r34.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M0)               r32.0<2>:d    r26.0<1;1,0>:d                  
        add3 (8|M8)              r28.1<2>:ud   r71.0<1;0>:ud     r25.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r26.1<2>:ud   r72.0<1;0>:ud     r24.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r28.0<2>:d    r23.0<1;1,0>:d                  
        mov (8|M0)               r26.0<2>:d    r22.0<1;1,0>:d                  
        add3 (8|M8)              r24.1<2>:ud   r67.0<1;0>:ud     r15.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r22.1<2>:ud   r66.0<1;0>:ud     r14.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r24.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r14.1<2>:ud   r63.0<1;0>:ud     r11.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r12.1<2>:ud   r64.0<1;0>:ud     r10.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r14.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r12.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M0)              r8.1<2>:ud    r62.0<1;0>:ud     r54.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r54.0<1>:ud   r78.0<1;0>:ud     r68.1<0;0>:ud     r52.0<1>:ud     
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r101     r26     null:0  0x0            0x08200580           {A@7,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r51.0<1>:ud   r86.0<1;0>:ud     r68.1<0;0>:ud     r51.0<1>:ud     
        add3 (8|M8)              r5.0<1>:ud    r82.0<1;0>:ud     r68.1<0;0>:ud     r47.0<1>:ud     
        add3 (8|M8)              r10.1<2>:ud   r59.0<1;0>:ud     r55.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r8.0<2>:d     r36.0<1;1,0>:d                  
        add3 (8|M0)              r52.0<1>:ud   r74.0<1;0>:ud     r68.1<0;0>:ud     r50.0<1>:ud     
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r26.1<2>:ud   r54.0<1;1,0>:ud                  {I@6}
        mov (8|M8)               r10.0<2>:d    r37.0<1;1,0>:d                  
        add3 (8|M0)              r36.0<1>:ud   r56.0<1;0>:ud     r68.1<0;0>:ud     r44.0<1>:ud     
        add3 (8|M0)              r50.0<1>:ud   r60.0<1;0>:ud     r68.1<0;0>:ud     r48.0<1>:ud     
        add3 (16|M0)             r54.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      640:w              
        add3 (8|M8)              r37.0<1>:ud   r79.0<1;0>:ud     r68.1<0;0>:ud     r45.0<1>:ud     
        add3 (8|M0)              r48.0<1>:ud   r58.0<1;0>:ud     r68.1<0;0>:ud     r46.0<1>:ud     
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r99      r22     null:0  0x0            0x08200580           {$13} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r97      r12     null:0  0x0            0x08200580           {$14} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r95      r8      null:0  0x0            0x08200580           {A@6,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r22.1<2>:ud   r52.0<1;1,0>:ud                  {$13.src}
        mov (8|M8)               r24.1<2>:ud   r51.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r9.1<2>:ud    r48.0<1;1,0>:ud                  {I@3}
        mov (8|M8)               r11.1<2>:ud   r5.0<1;1,0>:ud                   {$14.src}
        mov (8|M0)               r22.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M8)               r24.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r9.0<2>:d     r6.0<1;1,0>:d                   
        mov (8|M8)               r11.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r5.1<2>:ud    r36.0<1;1,0>:ud                 
        mov (8|M8)               r7.1<2>:ud    r37.0<1;1,0>:ud                 
        mov (8|M0)               r5.0<2>:d     r2.0<1;1,0>:d                   
        mov (8|M8)               r7.0<2>:d     r3.0<1;1,0>:d                   
        shl (16|M0)              r2.0<1>:d     r54.0<1;1,0>:d    2:w               {Compacted}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r44      r32     null:0  0x0            0x08200580           {$0} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r34      r22     null:0  0x0            0x08200580           {A@7,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r53.0<1>:ud   r87.0<1;0>:ud     r68.1<0;0>:ud     r53.0<1>:ud     
        mov (8|M0)               r26.0<2>:d    r30.0<1;1,0>:d                  
        add3 (16|M0)             r24.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      768:w               {$1.src}
        addc (8|M0)              r30.0<1>:ud   r70.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@4}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r85      r5      null:0  0x0            0x08200580           {$2} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r87      r9      null:0  0x0            0x08200580           {A@4,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r28.1<2>:ud   r53.0<1;1,0>:ud                 
        mov (8|M0)               r76.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($2,$3)                
        shl (16|M0)              r8.0<1>:d     r24.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M8)               r28.0<2>:d    r31.0<1;1,0>:d                  
        addc (8|M8)              r31.0<1>:ud   r70.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r49.0<1>:ud   r83.0<1;0>:ud     r68.1<0;0>:ud     r49.0<1>:ud     
        add3 (16|M0)             r52.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      768:w              
        mov (8|M8)               r83.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@6}
        mov (8|M0)               r13.1<2>:ud   r50.0<1;1,0>:ud                 
        mov (8|M8)               r15.1<2>:ud   r49.0<1;1,0>:ud                  {I@5}
        shl (16|M0)              r6.0<1>:d     r52.0<1;1,0>:d    2:w               {Compacted,I@5}
        mov (8|M0)               r13.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r15.0<2>:d    r19.0<1;1,0>:d                  
        addc (8|M8)              r23.0<1>:ud   r9.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r89      r13     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (16|M0)             r16.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      896:w               {$4.src}
        addc (8|M0)              r18.0<1>:ud   r70.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted}
        shl (16|M0)              r2.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r70.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r50.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      896:w              
        mov (8|M8)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r50.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r12.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1024:w              
        mov (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r70.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r70.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r48.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1024:w              
        mov (8|M8)               r79.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r46      r40     null:0  0x0            0x08200580           {$5} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r40      r26     null:0  0x0            0x08200580           {$6} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        shl (16|M0)              r26.0<1>:d    r48.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r42.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1152:w               {$5.src}
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r70.0<0;1,0>:ud   r26.0<1;1,0>:ud  {AccWrEn,Compacted,I@4}
        shl (16|M0)              r2.0<1>:d     r42.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r70.0<0;1,0>:ud   r27.0<1;1,0>:ud  {AccWrEn}
        add3 (16|M0)             r32.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1152:w               {$0.src}
        mov (8|M8)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r26.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r54.0<1>:ud   r54.0<1;1,0>:ud   30:w              
        shr (16|M0)              r24.0<1>:ud   r24.0<1;1,0>:ud   30:w              
        shr (16|M0)              r52.0<1>:ud   r52.0<1;1,0>:ud   30:w              
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   30:w              
        shr (16|M0)              r50.0<1>:ud   r50.0<1;1,0>:ud   30:w              
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        shr (16|M0)              r42.0<1>:ud   r42.0<1;1,0>:ud   30:w              
        mov (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r70.0<0;1,0>:ud   r26.0<1;1,0>:ud  {AccWrEn,Compacted,I@7}
        shr (16|M0)              r48.0<1>:ud   r48.0<1;1,0>:ud   30:w              
        add3 (8|M8)              r28.1<2>:ud   r71.0<1;0>:ud     r25.0<1;0>:ud     r4.1<0>:ud       {I@7}
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r28.0<2>:d    r23.0<1;1,0>:d                  
        addc (8|M8)              r3.0<1>:ud    r70.0<0;1,0>:ud   r27.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r26.1<2>:ud   r62.0<1;0>:ud     r24.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r26.0<2>:d    r22.0<1;1,0>:d                  
        add3 (8|M8)              r24.1<2>:ud   r67.0<1;0>:ud     r17.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r22.1<2>:ud   r60.0<1;0>:ud     r16.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r24.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r14.0<1;1,0>:d                  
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
        send.ugm (16|M0)         r93      r14     null:0  0x0            0x08200580           {A@7,$7} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r91      r10     null:0  0x0            0x08200580           {A@5,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   30:w              
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r50.0<1>:ud   r66.0<1;0>:ud     r68.1<0;0>:ud     r48.0<1>:ud     
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M8)               r15.1<2>:ud   r37.0<1;1,0>:ud                  {I@6}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r13.1<2>:ud   r52.0<1;1,0>:ud                  {I@5}
        mov (8|M8)               r15.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r13.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r5.0<1>:ud    r78.0<1;0>:ud     r68.1<0;0>:ud     r49.0<1>:ud     
        add3 (8|M0)              r36.0<1>:ud   r64.0<1;0>:ud     r68.1<0;0>:ud     r32.0<1>:ud      {I@7}
        mov (8|M0)               r9.1<2>:ud    r50.0<1;1,0>:ud                  {I@7}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r50      r13     null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r32.0<1>:ud   acc0.0<1;0>:ud    r68.1<0;0>:ud     r33.0<1>:ud     
        add3 (16|M0)             r14.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1280:w               {$9.src}
        mov (8|M8)               r11.1<2>:ud   r5.0<1;1,0>:ud                  
        mov (8|M0)               r9.0<2>:d     r6.0<1;1,0>:d                   
        mov (8|M8)               r11.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r5.1<2>:ud    r36.0<1;1,0>:ud                 
        mov (8|M8)               r7.1<2>:ud    r32.0<1;1,0>:ud                  {I@6}
        mov (8|M0)               r5.0<2>:d     r2.0<1;1,0>:d                   
        mov (8|M8)               r7.0<2>:d     r3.0<1;1,0>:d                   
        shl (16|M0)              r2.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted,I@7}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r77      r26     null:0  0x0            0x08200580           {$10} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r55.0<1>:ud   r83.0<1;0>:ud     r68.1<0;0>:ud     r55.0<1>:ud     
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r83      r9      null:0  0x0            0x08200580           {A@1,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r53.0<1>:ud   r82.0<1;0>:ud     r68.1<0;0>:ud     r53.0<1>:ud     
        mov (8|M0)               r26.1<2>:ud   r56.0<1;1,0>:ud                  {$10.src}
        addc (8|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,$11.src}
        add3 (16|M0)             r56.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1280:w              
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r42      r22     null:0  0x0            0x08200580           {$12} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r81      r5      null:0  0x0            0x08200580           {A@4,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.1<2>:ud   r54.0<1;1,0>:ud                  {$12.src}
        mov (8|M8)               r24.1<2>:ud   r53.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$13.src}
        shl (16|M0)              r6.0<1>:d     r56.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M8)              r13.0<1>:ud   r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r24.0<2>:d    r19.0<1;1,0>:d                  
        add3 (16|M0)             r10.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1408:w              
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r52      r22     null:0  0x0            0x08200580           {A@2,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r70.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,$14.src}
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r70.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r48.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1408:w              
        mov (8|M8)               r107.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r48.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r58.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1536:w              
        mov (8|M8)               r79.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r70.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r58.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r70.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r32.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1536:w              
        mov (8|M8)               r106.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r24.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r28.1<2>:ud   r55.0<1;1,0>:ud                 
        mov (8|M0)               r26.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r28.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (16|M0)             r30.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1664:w              
        addc (8|M0)              r2.0<1>:ud    r70.0<0;1,0>:ud   r24.0<1;1,0>:ud  {AccWrEn,Compacted,I@7}
        shl (16|M0)              r16.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r70.0<0;1,0>:ud   r25.0<1;1,0>:ud  {AccWrEn}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r54      r26     null:0  0x0            0x08200580           {$15} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r75.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        addc (8|M0)              r28.0<1>:ud   r16.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r17.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        shr (16|M0)              r48.0<1>:ud   r48.0<1;1,0>:ud   30:w              
        shr (16|M0)              r58.0<1>:ud   r58.0<1;1,0>:ud   30:w              
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   30:w              
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        mov (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (16|M0)              r56.0<1>:ud   r56.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r24.1<2>:ud   r64.0<1;0>:ud     r14.0<1;0>:ud     r4.1<0>:ud       {I@7}
        add3 (8|M8)              r26.1<2>:ud   r71.0<1;0>:ud     r15.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M8)              r17.0<1>:ud   r75.0<1;0>:ud     r68.1<0;0>:ud     r33.0<1>:ud      {I@6}
        mov (8|M0)               r24.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r26.0<2>:d    r13.0<1;1,0>:d                  
        add3 (8|M8)              r15.1<2>:ud   r79.0<1;0>:ud     r11.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r13.1<2>:ud   r62.0<1;0>:ud     r10.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r15.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M8)              r11.1<2>:ud   r63.0<1;0>:ud     r59.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r13.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M0)              r9.1<2>:ud    r60.0<1;0>:ud     r58.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r11.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r9.0<2>:d     r6.0<1;1,0>:d                   
        add3 (8|M8)              r7.1<2>:ud    r67.0<1;0>:ud     r31.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r5.1<2>:ud    r36.0<1;0>:ud     r30.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r7.0<2>:d     r29.0<1;1,0>:d                  
        mov (8|M0)               r5.0<2>:d     r28.0<1;1,0>:d                  
        add3 (8|M0)              r30.0<1>:ud   r72.0<1;0>:ud     r68.1<0;0>:ud     r48.0<1>:ud     
        add3 (8|M8)              r29.0<1>:ud   r106.0<1;0>:ud    r68.1<0;0>:ud     r49.0<1>:ud     
        add3 (8|M0)              r28.0<1>:ud   r66.0<1;0>:ud     r68.1<0;0>:ud     r32.0<1>:ud     
        add3 (16|M0)             r32.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1664:w              
        add3 (8|M8)              r31.0<1>:ud   r107.0<1;0>:ud    r68.1<0;0>:ud     r57.0<1>:ud     
        add3 (8|M0)              r36.0<1>:ud   r74.0<1;0>:ud     r68.1<0;0>:ud     r56.0<1>:ud     
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r56      r9      null:0  0x0            0x08200580           {A@1,$0} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r73      r5      null:0  0x0            0x08200580           {$1} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r9.1<2>:ud    r30.0<1;1,0>:ud                  {$0.src}
        mov (8|M8)               r11.1<2>:ud   r29.0<1;1,0>:ud                 
        mov (8|M0)               r5.1<2>:ud    r28.0<1;1,0>:ud                  {$1.src}
        mov (8|M8)               r7.1<2>:ud    r17.0<1;1,0>:ud                 
        mov (8|M0)               r9.0<2>:d     r18.0<1;1,0>:d                  
        mov (8|M8)               r11.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r5.0<2>:d     r2.0<1;1,0>:d                   
        mov (8|M8)               r7.0<2>:d     r3.0<1;1,0>:d                   
        shl (16|M0)              r2.0<1>:d     r32.0<1;1,0>:d    2:w               {Compacted}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r79      r24     null:0  0x0            0x08200580           {$2} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r66      r9      null:0  0x0            0x08200580           {A@4,$3} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r64      r5      null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$2.src}
        addc (8|M0)              r26.0<1>:ud   r70.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (16|M0)             r8.0<1>:d     r68.0<0;0>:d      r38.0<1;0>:d      1792:w               {$3.src}
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        addc (8|M8)              r27.0<1>:ud   r70.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r75      r13     null:0  0x0            0x08200580           {$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r107.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r15.1<2>:ud   r31.0<1;1,0>:ud                  {$5.src}
        addc (8|M0)              r6.0<1>:ud    r10.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        add3 (16|M0)             r30.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1792:w              
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r2.0<1>:d     r30.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M8)              r7.0<1>:ud    r11.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r28.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1920:w              
        mov (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r70.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@4}
        mov (8|M0)               r13.1<2>:ud   r36.0<1;1,0>:ud                 
        mov (8|M8)               r15.0<2>:d    r23.0<1;1,0>:d                  
        shl (16|M0)              r10.0<1>:d    r28.0<1;1,0>:d    2:w               {Compacted,I@5}
        mov (8|M0)               r13.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r70.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r71      r13     null:0  0x0            0x08200580           {A@3,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r106.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add3 (16|M0)             r16.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1920:w               {$6.src}
        addc (8|M0)              r18.0<1>:ud   r10.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        shl (16|M0)              r2.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r11.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r10.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r70.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   30:w              
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r70.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   30:w              
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   30:w              
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@7}
        add3 (8|M8)              r13.1<2>:ud   r59.0<1;0>:ud     r9.0<1;0>:ud      r4.1<0>:ud       {I@6}
        mov (8|M0)               r104.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r13.0<2>:d    r7.0<1;1,0>:d                   
        add3 (8|M8)              r9.1<2>:ud    r15.0<1;0>:ud     r29.0<1;0>:ud     r4.1<0>:ud       {I@7}
        addc (8|M8)              r3.0<1>:ud    r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r9.0<2>:d     r19.0<1;1,0>:d                  
        add3 (8|M8)              r29.0<1>:ud   r106.0<1;0>:ud    r68.1<0;0>:ud     r31.0<1>:ud     
        add3 (8|M0)              r11.1<2>:ud   r48.0<1;0>:ud     r8.0<1;0>:ud      r4.1<0>:ud      
        add3 (8|M8)              r19.0<1>:ud   r63.0<1;0>:ud     r68.1<0;0>:ud     r17.0<1>:ud      {I@7}
        mov (8|M0)               r11.0<2>:d    r6.0<1;1,0>:d                   
        add3 (8|M0)              r7.1<2>:ud    r36.0<1;0>:ud     r28.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r48.0<1>:ud   r62.0<1;0>:ud     r68.1<0;0>:ud     r32.0<1>:ud     
        mov (8|M0)               r7.0<2>:d     r18.0<1;1,0>:d                  
        add3 (8|M0)              r28.0<1>:ud   r58.0<1;0>:ud     r68.1<0;0>:ud     r16.0<1>:ud     
        add3 (8|M0)              r32.0<1>:ud   r60.0<1;0>:ud     r68.1<0;0>:ud     r30.0<1>:ud     
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r5       r11     null:0  0x0            0x08200580           {A@6,$7} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r36      r7      null:0  0x0            0x08200580           {A@3,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r33.0<1>:ud   r107.0<1;0>:ud    r68.1<0;0>:ud     r33.0<1>:ud     
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r11.1<2>:ud   r32.0<1;1,0>:ud                  {I@2}
        mov (8|M8)               r13.1<2>:ud   r29.0<1;1,0>:ud                 
        mov (8|M0)               r7.1<2>:ud    r28.0<1;1,0>:ud                  {$8.src}
        mov (8|M8)               r9.1<2>:ud    r19.0<1;1,0>:ud                 
        mov (8|M0)               r11.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M8)               r13.0<2>:d    r25.0<1;1,0>:d                  
        mov (8|M0)               r7.0<2>:d     r22.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r23.0<1;1,0>:d                  
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r60      r11     null:0  0x0            0x08200580           {A@3,$9} // wr:4+0, rd:2; load.ugm.d32.a64
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r58      r7      null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r114.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r15.1<2>:ud   r48.0<1;1,0>:ud                 
        mov (8|M8)               r17.1<2>:ud   r33.0<1;1,0>:ud                 
        shr (16|M0)              r12.0<1>:ud   r20.0<1;1,0>:ud   30:w               {$9.src}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,I@4}
        mul (16|M0)              acc2.0<1>:f   r44.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$0.dst}
        mov (8|M0)               r15.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r17.0<2>:d    r27.0<1;1,0>:d                  
        add3 (16|M0)             r46.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      128:w               {F@2}
// Load one of the 16 values of x[g][i] or w[g % streams][i].
        send.ugm (16|M0)         r62      r15     null:0  0x0            0x08200580           {A@2,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        mul (16|M0)              r48.0<1>:f    acc2.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$11.src}
        mul (16|M0)              r14.0<1>:f    acc0.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted,$6.dst}
        add3 (8|M0)              r7.1<2>:ud    r104.0<1;0>:ud    r12.0<1;0>:ud     r4.5<0>:ud       {$10.src}
        add3 (8|M8)              r9.1<2>:ud    r114.0<1;0>:ud    r13.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r7.0<2>:d     r2.0<1;1,0>:d                   
        mov (8|M8)               r9.0<2>:d     r3.0<1;1,0>:d                   
        shl (16|M0)              r2.0<1>:d     r46.0<1;1,0>:d    2:w               {Compacted,I@5}
        add3 (16|M0)             r40.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      256:w               {F@1}
        addc (8|M0)              r44.0<1>:ud   r2.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r14:2   0x0            0x08000584           {$12} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M0)               r104.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        shl (16|M0)              r8.0<1>:d     r40.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M8)              r45.0<1>:ud   r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r30.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      384:w              
        mov (8|M8)               r103.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r34.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shl (16|M0)              r2.0<1>:d     r30.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r108.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r35.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r24.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      512:w              
        mov (8|M8)               r110.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r2.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r24.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r18.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      640:w              
        mov (8|M8)               r106.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r116.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r12.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      768:w              
        mov (8|M8)               r107.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r2.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r120.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        mul (16|M0)              r32.0<1>:f    r101.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$12.dst}
        mov (8|M8)               r118.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        mul (16|M0)              r20.0<1>:f    r97.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$14.dst}
        mul (16|M0)              r26.0<1>:f    r99.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$13.dst}
        shr (16|M0)              r46.0<1>:ud   r46.0<1;1,0>:ud   30:w              
        mul (16|M0)              r14.0<1>:f    r95.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$15.dst}
        mul (16|M0)              r10.0<1>:f    r77.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$10.dst}
        mov (8|M0)               r122.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   r42.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$12.dst}
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$4.dst}
        mul (16|M0)              r42.0<1>:f    r32.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,F@6}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (16|M0)              r32.0<1>:f    r26.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,F@5}
        mul (16|M0)              r26.0<1>:f    r20.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (16|M0)              r20.0<1>:f    r14.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@6}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (16|M0)              r14.0<1>:f    r10.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@6}
        mul (16|M0)              r54.0<1>:f    acc2.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted,$9.dst}
        add3 (8|M0)              r7.1<2>:ud    r104.0<1;0>:ud    r46.0<1;0>:ud     r4.5<0>:ud       {I@4}
        add3 (8|M8)              r9.1<2>:ud    r103.0<1;0>:ud    r47.0<1;0>:ud     r4.5<0>:ud       {F@2}
        mov (8|M0)               r7.0<2>:d     r44.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r45.0<1;1,0>:d                  
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r48:2   0x0            0x08000584           {A@2,$12} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r7.1<2>:ud    r108.0<1;0>:ud    r40.0<1;0>:ud     r4.5<0>:ud       {$12.src}
        add3 (8|M8)              r9.1<2>:ud    r110.0<1;0>:ud    r41.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r7.0<2>:d     r34.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r35.0<1;1,0>:d                  
        shr (16|M0)              r24.0<1>:ud   r24.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r42:2   0x0            0x08000584           {A@2,$14} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r7.1<2>:ud    r112.0<1;0>:ud    r30.0<1;0>:ud     r4.5<0>:ud       {$14.src}
        add3 (8|M8)              r9.1<2>:ud    r106.0<1;0>:ud    r31.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r7.0<2>:d     r28.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r29.0<1;1,0>:d                  
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r32:2   0x0            0x08000584           {A@2,$15} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r7.1<2>:ud    r116.0<1;0>:ud    r24.0<1;0>:ud     r4.5<0>:ud       {$15.src}
        add3 (8|M8)              r9.1<2>:ud    r107.0<1;0>:ud    r25.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r7.0<2>:d     r22.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r23.0<1;1,0>:d                  
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r26:2   0x0            0x08000584           {A@2,$13} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M8)               r114.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add3 (16|M0)             r52.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      896:w              
        add3 (8|M0)              r7.1<2>:ud    r120.0<1;0>:ud    r18.0<1;0>:ud     r4.5<0>:ud       {$13.src}
        add3 (8|M8)              r9.1<2>:ud    r118.0<1;0>:ud    r19.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r7.0<2>:d     r16.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r17.0<1;1,0>:d                  
        add3 (16|M0)             r34.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1024:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r20:2   0x0            0x08000584           {A@2,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r7.1<2>:ud    r122.0<1;0>:ud    r12.0<1;0>:ud     r4.5<0>:ud       {$0.src}
        add3 (8|M8)              r9.1<2>:ud    r114.0<1;0>:ud    r13.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r7.0<2>:d     r2.0<1;1,0>:d                   
        mov (8|M8)               r9.0<2>:d     r3.0<1;1,0>:d                   
        shl (16|M0)              r2.0<1>:d     r52.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r50.0<1>:ud   r2.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,A@1}
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r7      r14:2   0x0            0x08000584           {$1} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M0)               r88.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r8.0<1>:d     r34.0<1;1,0>:d    2:w               {Compacted,$1.src}
        addc (8|M8)              r51.0<1>:ud   r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r30.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1152:w              
        mov (8|M8)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r32.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shl (16|M0)              r2.0<1>:d     r30.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r100.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r33.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r26.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1280:w              
        mov (8|M8)               r86.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r2.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r26.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r96.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r22.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1408:w              
        mov (8|M8)               r87.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r22.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r104.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r18.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1536:w              
        mov (8|M8)               r95.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r2.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r106.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r14.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1664:w              
        mov (8|M8)               r90.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r108.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r10.0<1>:d    r68.0<0;0>:d      r38.0<1;0>:d      1792:w              
        mov (8|M8)               r98.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        mul (16|M0)              r46.0<1>:f    r56.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$0.dst}
        mov (8|M8)               r99.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        mul (16|M0)              r44.0<1>:f    r91.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$8.dst}
        mul (16|M0)              r48.0<1>:f    r75.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted}
        mul (16|M0)              acc2.0<1>:f   r93.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$7.dst}
        mul (16|M0)              r42.0<1>:f    r79.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$2.dst}
        shr (16|M0)              r52.0<1>:ud   r52.0<1;1,0>:ud   30:w              
        mul (16|M0)              r56.0<1>:f    r73.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$1.dst}
        mov (8|M0)               r110.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (16|M0)              r8.0<1>:f     r5.0<1;1,0>:f     r4.2<0;1,0>:f    {Compacted,A@1}
        mul (16|M0)              r6.0<1>:f     r36.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$8.dst}
        shr (16|M0)              r34.0<1>:ud   r34.0<1;1,0>:ud   30:w              
        mul (16|M0)              r36.0<1>:f    acc2.0<1;1,0>:f   r83.0<1;1,0>:f   {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (16|M0)              r40.0<1>:f    r44.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              r44.0<1>:f    r42.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted,F@6}
        mul (16|M0)              r42.0<1>:f    r48.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r48.0<1>:f    r46.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (16|M0)              r46.0<1>:f    r56.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (16|M0)              r56.0<1>:f    r8.0<1;1,0>:f     r60.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (16|M0)              r60.0<1>:f    r6.0<1;1,0>:f     r58.0<1;1,0>:f   {Compacted,F@7}
        add3 (8|M0)              r5.1<2>:ud    r88.0<1;0>:ud     r52.0<1;0>:ud     r4.5<0>:ud       {F@1}
        add3 (8|M8)              r7.1<2>:ud    r78.0<1;0>:ud     r53.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r50.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r51.0<1;1,0>:d                  
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r54:2   0x0            0x08000584           {A@2,$12} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r100.0<1;0>:ud    r34.0<1;0>:ud     r4.5<0>:ud       {$12.src}
        add3 (8|M8)              r7.1<2>:ud    r86.0<1;0>:ud     r35.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r32.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r33.0<1;1,0>:d                  
        shr (16|M0)              r26.0<1>:ud   r26.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r36:2   0x0            0x08000584           {A@2,$13} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r96.0<1;0>:ud     r30.0<1;0>:ud     r4.5<0>:ud       {$13.src}
        add3 (8|M8)              r7.1<2>:ud    r87.0<1;0>:ud     r31.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r28.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r29.0<1;1,0>:d                  
        shr (16|M0)              r22.0<1>:ud   r22.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r40:2   0x0            0x08000584           {A@2,$14} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r104.0<1;0>:ud    r26.0<1;0>:ud     r4.5<0>:ud       {$14.src}
        add3 (8|M8)              r7.1<2>:ud    r95.0<1;0>:ud     r27.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r24.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r25.0<1;1,0>:d                  
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r44:2   0x0            0x08000584           {A@2,$15} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r106.0<1;0>:ud    r22.0<1;0>:ud     r4.5<0>:ud       {$15.src}
        add3 (8|M8)              r7.1<2>:ud    r90.0<1;0>:ud     r23.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r20.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r21.0<1;1,0>:d                  
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r42:2   0x0            0x08000584           {A@2,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r108.0<1;0>:ud    r18.0<1;0>:ud     r4.5<0>:ud       {$0.src}
        add3 (8|M8)              r7.1<2>:ud    r98.0<1;0>:ud     r19.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r16.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r17.0<1;1,0>:d                  
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r48:2   0x0            0x08000584           {A@2,$1} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M8)               r102.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r5.1<2>:ud    r112.0<1;0>:ud    r14.0<1;0>:ud     r4.5<0>:ud       {$1.src}
        add3 (8|M8)              r7.1<2>:ud    r99.0<1;0>:ud     r15.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r13.0<1;1,0>:d                  
        add (16|M0)              r12.0<1>:d    r38.0<1;1,0>:d    2048:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r46:2   0x0            0x08000584           {A@2,$2} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r110.0<1;0>:ud    r10.0<1;0>:ud     r4.5<0>:ud       {$2.src}
        add3 (8|M8)              r7.1<2>:ud    r102.0<1;0>:ud    r11.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r5.0<2>:d     r2.0<1;1,0>:d                   
        mov (8|M8)               r7.0<2>:d     r3.0<1;1,0>:d                   
        add3 (16|M0)             r2.0<1>:d     r68.0<0;0>:d      r38.0<1;0>:d      1920:w              
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r56:2   0x0            0x08000584           {A@2,$3} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.src}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r7.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r6.0<1>:d     r38.0<1;1,0>:d    3968:w              
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
        add3 (8|M0)              r5.1<2>:ud    r16.0<1;0>:ud     r2.0<1;0>:ud      r4.5<0>:ud      
        add3 (8|M8)              r7.1<2>:ud    r14.0<1;0>:ud     r3.0<1;0>:ud      r4.5<0>:ud       {I@3}
        mov (8|M0)               r5.0<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r11.0<1;1,0>:d                  
        mov (16|M0)              r38.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
// Store one of the 16 values of y[g][i].
        send.ugm (16|M0)         null     r5      r60:2   0x0            0x08000584           {A@1,$11} // wr:4+2, rd:0; store.ugm.d32.a64
(~f0.1) goto (16|M0)                         L13896                  L13896                
L13872:
        mov (16|M0)              r38.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
// Next 16 values.
(W)     jmpi                                 L5184                                
L13896:
        join (16|M0)                         L13912                                
L13912:
        sync.nop                             null                             {Compacted,$10.dst}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r38.0<1;1,0>:ud   r4.6<0;1,0>:ud   {F@1}
(~f0.1) goto (16|M0)                         L14456                  L14456                
// Remainder loop, one value per trip.
L13952:
        sync.nop                             null                             {Compacted,$4.src}
        add (16|M0)              r6.0<1>:d     r68.0<0;1,0>:d    r38.0<1;1,0>:d   {Compacted,$11.src}
        shl (16|M0)              r2.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r5.1<2>:ud    r20.0<1;0>:ud     r10.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r70.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r5.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r70.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r7.1<2>:ud    r19.0<1;0>:ud     r11.0<1;0>:ud     r4.1<0>:ud       {I@5}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   r16.0<1;0>:ud     r68.1<0;0>:ud     r10.0<1>:ud      {I@4}
        mov (8|M8)               r7.0<2>:d     r13.0<1;1,0>:d                  
        add3 (8|M8)              r9.0<1>:ud    acc0.0<1;0>:ud    r68.1<0;0>:ud     r11.0<1>:ud     
// Load x[g][i].
        send.ugm (16|M0)         r16      r5      null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r5.1<2>:ud    r12.0<1;1,0>:ud                  {$5.src}
        mov (8|M8)               r7.1<2>:ud    r9.0<1;1,0>:ud                   {I@2}
        mov (8|M0)               r5.0<2>:d     r14.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r15.0<1;1,0>:d                  
        addc (8|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted}
// Load w[g % streams][i].
        send.ugm (16|M0)         r14      r5      null:0  0x0            0x08200580           {A@2,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        add (16|M0)              r38.0<1>:d    r38.0<1;1,0>:d    128:w               {Compacted}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r38.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@3}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r5.1<2>:ud    r20.0<1;0>:ud     r10.0<1;0>:ud     r4.5<0>:ud       {I@4}
        add3 (8|M8)              r7.1<2>:ud    r18.0<1;0>:ud     r11.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M0)               r5.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r13.0<1;1,0>:d                  
        mul (16|M0)              acc0.0<1>:f   r16.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$5.dst}
        mul (16|M0)              r16.0<1>:f    acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$6.dst}
// Store y[g][i].
        send.ugm (16|M0)         null     r5      r16:2   0x0            0x08000584           {A@1,$4} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (16|M0)                       L14456                  L13952                
L14456:
        join (16|M0)                         L14472                                
L14472:
(W)     mov (8|M0)               r112.0<1>:f   r69.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14496:
(W)     mov (16|M0)              null<1>:ud    0x4F86B758:ud                             
(W)     mov (16|M0)              null<1>:ud    0xEF152C9B:ud                             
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
