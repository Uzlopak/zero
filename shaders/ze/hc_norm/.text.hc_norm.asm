// hc_norm: y[s][i] = x[s][i] * rsqrt(sum(x[s]^2)/width + epsilon) * w[s][i]; one group of 128 per stream s.
// Source of truth (bootstrapped from ../hc_norm.cl). SIMD16 on SIMD8 hardware, stateless 64-bit addressing.
// Registers: r4.0:q = x, r4.2:q = w, r4.4:q = y, r4.6 = width, r4.7 = epsilon,
//            r3.0 = s*width, r6 = lane's index i, r10 = lane's sum of squares, r3.7 = group total,
//            r32.4 = rsqrt scale.
L0:
// Prologue: block reads from the indirect payload: r1 = local ids (uw per lane),
// r4..r5 = arguments (cross-thread data), r5 or r3 = work-group sizes; r2 = copy of r0 (r2.1 = group id).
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
        mov (16|M0)              r6.0<1>:d     r1.0<1;1,0>:uw                   {A@1}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r4.6<0;1,0>:ud    r6.0<1;1,0>:ud   {I@1}
// r3.0 = group id * width: first element of this stream. f0.0 = local id < width.
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r4.12<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r2.1<0;1,0>:d     r4.6<0;1,0>:d    {$1.dst}
(f0.0)  goto (16|M0)                         L400                  L400                
L368:
        mov (16|M0)              r10.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L400                  L696                
L400:
        join (16|M0)                         L696                                
L416:
        mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                    {Compacted}
        mov (16|M0)              r10.0<1>:f    0.0:f                               {Compacted,I@3}
(W)     mov (1|M0)               r3.1<1>:d     r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.2<1>:d     r4.1<0;1,0>:d                   
// Loop over i = lid, lid+128, ... < width: sum the squares.
L464:
        add (16|M0)              r12.0<1>:d    r3.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,F@2}
        shl (16|M0)              r14.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r15.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r20.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r20.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M8)              r22.1<2>:ud   r19.0<1;0>:ud     r13.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r22.0<2>:d    r17.0<1;1,0>:d                  
        add (16|M0)              r26.0<1>:d    r8.0<1;1,0>:d     128:w               {Compacted}
// send: load x[s][i], one f32 per lane (ugm d32 a64).
        send.ugm (16|M0)         r24      r20     null:0  0x0            0x08200580           {A@2,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f0.1   null<1>:d     r26.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              r10.0<1>:f    r10.0<1;0>:f      r24.0<1;0>:f      r24.0<1>:f       {Compacted,F@1}
(~f0.1) goto (16|M0)                         L696                  L696                
L672:
        mov (16|M0)              r8.0<1>:f     r26.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L464                                
L696:
        join (16|M0)                         L712                                
L712:
// Subgroup reduction of r10 into r28 (tree of adds over the 16 lanes).
(W)     mov (16|M0)              r29.0<1>:ud   0x0:ud                             
        mov (16|M0)              r29.0<1>:f    r10.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (8|M0)               r33.0<1>:w    0x76543210:v                              
(W)     add (8|M0)               r31.0<1>:f    r29.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@1}
(W)     add (8|M0)               r33.8<1>:w    r33.0<1;1,0>:w    8:w               {I@1}
(W)     mov (4|M0)               r47.0<1>:ud   r31.4<1;1,0>:ud                  {F@1}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r33.0<1;1,0>:w    0:w               {I@2}
(W)     add (4|M0)               r32.0<1>:f    r31.0<1;1,0>:f    r47.0<1;1,0>:f   {I@2}
(W)     add (1|M0)               r3.3<1>:f     r32.0<0;1,0>:f    r32.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.4<1>:f     r32.1<0;1,0>:f    r32.3<0;1,0>:f  
(W)     add (1|M0)               r28.0<1>:f    r3.3<0;1,0>:f     r3.4<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L920                  L920                
L888:
// Lane 0 of each subgroup publishes its sum to SLM partial[subgroup id].
(W)     shl (1|M0)               r34.0<1>:d    r2.8<0;1,0>:ub    2:w              
// send: SLM store, one dword.
(W)     send.slm (1|M0)          null     r34     r28:1   0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L920:
        join (16|M0)                         L936                                
L936:
// SLM fence, then the work-group barrier: all partial[] writes are visible.
(W)     send.slm (1|M0)          r35      r2      null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r36.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r36.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r35.0<1;1,0>:ud                  {$5.dst}
(W)     send.gtwy (1|M0)         null     r36     null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// r3.6 = number of subgroups; loop over them, adding partial[] into r3.7.
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r5.0<0;1,0>:uw   {Compacted,$2.dst}
(W)     mach (1|M0)              r37.0<1>:d    r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r37.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r38.0<1>:d    r37.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r3.5<1>:d     r38.0<0;1,0>:d    15:w               {Compacted,I@1}
(W)     shr (1|M0)               r3.6<1>:ud    r3.5<0;1,0>:ud    4:w               {I@1}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r3.6<0;1,0>:d     0:w               {I@1}
(~f1.0) goto (16|M0)                         L1136                  L1136                
L1112:
(W)     mov (1|M0)               r3.7<1>:f     0.0:f                               {Compacted}
        goto (16|M0)                         L1136                  L1280                
L1136:
        join (16|M0)                         L1280                                
L1152:
(W)     mov (1|M0)               r5.3<1>:d     0:w                              
(W)     mov (1|M0)               r5.4<1>:f     0.0:f                               {Compacted}
L1176:
(W)     shl (1|M0)               r39.0<1>:d    r5.3<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r5.3<1>:d     r5.3<0;1,0>:d     1:w               {Compacted}
// send: SLM load, partial[k].
(W)     send.slm (1|M0)          r40      r39     null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r5.3<0;1,0>:ud    r3.6<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     add (1|M0)               r5.4<1>:f     r5.4<0;1,0>:f     r40.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r3.7<1>:f     r5.4<0;1,0>:f                    {F@1}
(f1.1)  goto.b (16|M0)                       L1280                  L1176                
L1280:
        join (16|M0)                         L1296                                
L1296:
(~f0.0) goto (16|M0)                         L2136                  L2136                
L1312:
// r32.4 = rsqrt(r3.7 / width + epsilon); the division is lowered to a scaled reciprocal.
(W)     mov (1|M0)               r5.5<1>:f     r4.6<0;1,0>:ud                  
(W)     mov (1|M0)               r34.4<1>:f    0x4F800000:f                               {Compacted,$4.src}
(W)     and (1|M0)    (eq)f1.0   r5.6<1>:d     r5.5<0;1,0>:d     2139095040:d               {F@2}
(W)     mov (1|M0)               r32.5<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r32.6<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r32.7<1>:d    r4.2<0;1,0>:d                   
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r5.6<0;1,0>:ud    0x64000000:ud              {I@4}
(W&f1.0) sel (1|M0)              r5.7<1>:f     r34.4<0;1,0>:f    1.0:f               {F@1}
(W)     mov (1|M0)               r34.1<1>:d    r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r34.2<1>:d    r4.4<0;1,0>:d                   
(W&~f0.1) sel (1|M0)             r28.1<1>:f    r5.7<0;1,0>:f     0x2F800000:f               {F@1}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r5.5<0;1,0>:d     8388607:d               {F@1}
(W)     mul (1|M0)               r28.2<1>:f    r5.5<0;1,0>:f     r28.1<0;1,0>:f  
(W)     mov (1|M0)               r34.3<1>:d    r4.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r28.3<1>:f    r28.2<0;1,0>:f                   {$8}
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r5.6<0;1,0>:d     0:w              
(W)     mul (1|M0)               r28.4<1>:f    r28.3<0;1,0>:f    r3.7<0;1,0>:f    {$8.dst}
(W)     mul (1|M0)               r28.5<1>:f    r28.4<0;1,0>:f    r28.1<0;1,0>:f   {F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:f     r3.7<0;1,0>:f     r5.5<0;1,0>:f    {I@1}
(W&~f0.0) sel (1|M0)             r28.6<1>:f    r28.5<0;1,0>:f    1.0:f               {F@2}
(W)     add (1|M0)               r28.7<1>:f    r28.6<0;1,0>:f    r4.7<0;1,0>:f    {F@1}
(W)     math.rsqt (1|M0)         r32.4<1>:f    r28.7<0;1,0>:f                   {@1,$9}
// Loop over the same i again: y = x * scale * w.
L1672:
        add (16|M0)              r41.0<1>:d    r3.0<0;1,0>:d     r6.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r43.0<1>:d    r41.0<1;1,0>:d    2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.dst}
        addc (8|M0)              r45.0<1>:ud   r43.0<1;1,0>:ud   r32.5<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r48.0<1>:ud   r41.0<1;1,0>:ud   30:w              
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r46.0<1>:ud   r44.0<1;1,0>:ud   r32.5<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r50.1<2>:ud   r54.0<1;0>:ud     r48.0<1;0>:ud     r32.6<0>:ud      {I@2}
        mov (8|M8)               r55.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r58.0<1>:ud   r43.0<1;1,0>:ud   r32.7<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r50.0<2>:d    r45.0<1;1,0>:d                  
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r59.0<1>:ud   r44.0<1;1,0>:ud   r32.7<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r52.1<2>:ud   r55.0<1;0>:ud     r49.0<1;0>:ud     r32.6<0>:ud      {I@5}
        mov (8|M8)               r52.0<2>:d    r46.0<1;1,0>:d                  
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// send: load x[s][i].
        send.ugm (16|M0)         r56      r50     null:0  0x0            0x08200580           {A@2,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r64.1<2>:ud   r62.0<1;0>:ud     r48.0<1;0>:ud     r34.1<0>:ud     
        add3 (8|M8)              r66.1<2>:ud   r63.0<1;0>:ud     r49.0<1;0>:ud     r34.1<0>:ud      {I@2}
        mov (8|M0)               r64.0<2>:d    r58.0<1;1,0>:d                  
        mov (8|M8)               r66.0<2>:d    r59.0<1;1,0>:d                  
        addc (8|M0)              r70.0<1>:ud   r43.0<1;1,0>:ud   r34.2<0;1,0>:ud  {AccWrEn,Compacted}
// send: load w[s][i].
        send.ugm (16|M0)         r60      r64     null:0  0x0            0x08200580           {A@2,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        add (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     128:w               {Compacted}
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r71.0<1>:ud   r44.0<1;1,0>:ud   r34.2<0;1,0>:ud  {AccWrEn}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@3}
        mov (8|M8)               r86.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r75.1<2>:ud   r74.0<1;0>:ud     r48.0<1;0>:ud     r34.3<0>:ud      {I@4}
        add3 (8|M8)              r77.1<2>:ud   r86.0<1;0>:ud     r49.0<1;0>:ud     r34.3<0>:ud      {I@2}
        mov (8|M0)               r75.0<2>:d    r70.0<1;1,0>:d                  
        mov (8|M8)               r77.0<2>:d    r71.0<1;1,0>:d                  
        mul (16|M0)              acc0.0<1>:f   r56.0<1;1,0>:f    r32.4<0;1,0>:f   {Compacted,$11.dst}
        mul (16|M0)              r68.0<1>:f    acc0.0<1;1,0>:f   r60.0<1;1,0>:f   {Compacted,$12.dst}
// send: store y[s][i].
        send.ugm (16|M0)         null     r75     r68:2   0x0            0x08000584           {A@1,$10} // wr:4+2, rd:0; store.ugm.d32.a64
(f1.0)  goto.b (16|M0)                       L2136                  L1672                
L2136:
        join (16|M0)                         L2152                                
L2152:
// End of thread.
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2176:
(W)     mov (16|M0)              null<1>:ud    0x32A218EB:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDCAED1FF:ud                             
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
