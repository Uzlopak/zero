// hc_mix: mixed[i] = (1/streams) * sum over s of normed[s][i] * sigmoid(gate[s][i]); i < width.
// Source of truth (bootstrapped from ../hc_mix.cl). SIMD16 on SIMD8 hardware, stateless 64-bit addressing.
// Registers: r4.4:q = normed, r4.6:q = gate, r5.0:q = mixed, r5.2 = width, r5.3 = streams,
//            r6 = i, r8 = running sum, r3.7 = s.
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
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
// i = group*128 + local id.
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(~f0.1) goto (16|M0)                         L400                  L400                
L368:
        mov (16|M0)              r8.0<1>:ud    0x0:ud                             
        goto (16|M0)                         L400                  L1320                
L400:
        join (16|M0)                         L1320                                
L416:
        mov (16|M0)              r8.0<1>:f     0.0:f                               {Compacted,I@3}
(W)     mov (1|M0)               r3.1<1>:d     r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r3.2<1>:d     r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r3.3<1>:d     r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<1>:d     r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r3.5<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r3.6<1>:f     0xBF317200:f                              
(W)     mov (1|M0)               r3.7<1>:d     0:w                              
// Loop over streams.
L536:
(W)     mul (1|M0)               acc0.0<1>:d   r3.7<0;1,0>:d     r5.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r10.0<1>:d    r3.7<0;1,0>:d     r5.2<0;1,0>:d   
(W)     mov (1|M0)               r10.8<1>:hf   0x1:hf                             
        add (16|M0)              r11.0<1>:d    r10.0<0;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@1}
        shl (16|M0)              r13.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r18.0<1>:ud   r13.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r16.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r14.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r24.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r13.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r24.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r14.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r32.1<2>:ud   r30.0<1;0>:ud     r16.0<1;0>:ud     r3.4<0>:ud       {I@2}
        mov (8|M8)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r32.0<2>:d    r28.0<1;1,0>:d                  
        add3 (8|M8)              r34.1<2>:ud   r31.0<1;0>:ud     r17.0<1;0>:ud     r3.4<0>:ud       {I@2}
        mov (8|M8)               r34.0<2>:d    r29.0<1;1,0>:d                  
        add3 (8|M8)              r26.1<2>:ud   r23.0<1;0>:ud     r17.0<1;0>:ud     r3.2<0>:ud      
// send: load gate[s][i].
        send.ugm (16|M0)         r38      r32     null:0  0x0            0x08200580           {A@2,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r26.0<2>:d    r19.0<1;1,0>:d                  
(W)     mov (1|M0)               r10.3<1>:f    0x4F800000:f                               {Compacted}
// send: load normed[s][i].
        send.ugm (16|M0)         r20      r24     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     add (1|M0)               r3.7<1>:d     r3.7<0;1,0>:d     1:w              
// x / (1 + exp(-g)): split-argument exp, then a guarded scaled reciprocal.
        mul (16|M0)              acc0.0<1>:f   r38.0<1;1,0>:f    -1.442695e+00:f               {$3.dst}
        rndz (16|M0)             r40.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mad (16|M0)              acc0.0<1>:f   -r38.0<1;0>:f     r40.0<1;0>:f      r3.6<0>:f        {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r3.5<0>:f        {Compacted}
        mul (16|M0)              r42.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (16|M0)         r44.0<1>:f    r40.0<1;1,0>:f                   {$5}
        cmp (16|M0)   (gt)f1.1   null<1>:f     r38.0<1;1,0>:f    105.0:f              
        math.exp (16|M0)         r48.0<1>:f    r42.0<1;1,0>:f                   {@2,$6}
        cmp (16|M0)   (lt)f1.0   null<1>:f     r38.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              acc0.0<1>:f   r44.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,$5.dst}
        add (16|M0)              r44.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (16|M0)              r44.0<1>:f    1.0:f                               {Compacted}
(~f1.0) sel (16|M0)              r50.0<1>:f    r44.0<1;1,0>:f    inf:f               {F@1}
        and (16|M0)   (eq)f0.1   r52.0<1>:d    r50.0<1;1,0>:d    2139095040:d               {F@1}
        and (16|M0)   (eq)f0.0   null<1>:d     r50.0<1;1,0>:d    8388607:d              
        cmp (16|M0)   (eq)f1.1   null<1>:d     r52.0<1;1,0>:d    0:w               {I@2}
        cmp (16|M0)   (ge)f1.0   null<1>:d     r52.0<1;1,0>:ud   0x64000000:ud             
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r10.8<0;1,0>:uw   0x0:uw             
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r10.8<0;1,0>:uw   0x0:uw             
(f0.1)  sel (16|M0)              r54.0<1>:f    r10.3<0;1,0>:f    1.0:f               {Compacted}
(f1.0)  mov (16|M0)              r54.0<1>:f    0x2F800000:f                               {Compacted}
        or (16|M0)    (ne)f1.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
        mul (16|M0)              r56.0<1>:f    r50.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@1}
        math.inv (16|M0)         r56.0<1>:f    r56.0<1;1,0>:f                   {@1,$7}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.allwr                           ($4,$7)                
        mul (16|M0)              acc0.0<1>:f   r56.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,A@2}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r3.7<0;1,0>:ud    r5.3<0;1,0>:ud  
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r20.0<1;1,0>:f    r50.0<1;1,0>:f   {I@2}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted}
(~f1.0) sel (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
// Accumulate; next stream.
        add (16|M0)              r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f 
(f0.0)  goto.b (16|M0)                       L1320                  L536                
L1320:
        join (16|M0)                         L1336                                
// Divide the sum by streams (guarded reciprocal) into r66.
L1336:
(W)     mov (1|M0)               r4.3<1>:f     r5.3<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r10.5<1>:f    0x4F800000:f                               {Compacted}
(W)     and (1|M0)    (eq)f0.1   r5.4<1>:d     r4.3<0;1,0>:d     2139095040:d               {F@2}
(W)     and (1|M0)               r10.2<1>:d    r4.3<0;1,0>:d     8388607:d              
        shl (16|M0)              r68.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r5.4<0;1,0>:ud    0x64000000:ud              {I@3}
(W&f0.1) sel (1|M0)              r5.5<1>:f     r10.5<0;1,0>:f    1.0:f               {F@1}
        addc (8|M0)              r70.0<1>:ud   r68.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (16|M0)              r74.0<1>:ud   r6.0<1;1,0>:ud    30:w              
(W&~f0.0) sel (1|M0)             r5.6<1>:f     r5.5<0;1,0>:f     0x2F800000:f               {F@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r10.2<0;1,0>:d    0:w               {Compacted,F@1}
(W)     mul (1|M0)               r5.7<1>:f     r4.3<0;1,0>:f     r5.6<0;1,0>:f   
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W&~f0.0) cmp (16|M0) (eq)f0.0   null<1>:d     r5.4<0;1,0>:d     0:w              
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r10.1<1>:f    r5.7<0;1,0>:f                    {$8}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        addc (8|M8)              r71.0<1>:ud   r69.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   r10.1<0;1,0>:f    r8.0<1;1,0>:f    {Compacted,$8.dst}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r8.0<1;1,0>:f     r4.3<0;1,0>:f    {I@2}
        mov (8|M8)               r76.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (16|M0)              acc0.0<1>:f   acc2.0<1;1,0>:f   r5.6<0;1,0>:f    {Compacted,A@1}
        add3 (8|M0)              r77.1<2>:ud   r15.0<1;0>:ud     r74.0<1;0>:ud     r5.1<0>:ud      
        add3 (8|M8)              r79.1<2>:ud   r76.0<1;0>:ud     r75.0<1;0>:ud     r5.1<0>:ud      
(~f1.1) sel (16|M0)              r66.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        mov (8|M0)               r77.0<2>:d    r70.0<1;1,0>:d                  
        mov (8|M8)               r79.0<2>:d    r71.0<1;1,0>:d                  
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// send: store mixed[i].
        send.ugm (16|M0)         null     r77     r66:2   0x0            0x08000584           {A@1,$9} // wr:4+2, rd:0; store.ugm.d32.a64
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1720:
(W)     mov (16|M0)              null<1>:ud    0x379ED55B:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB13790FD:ud                             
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
