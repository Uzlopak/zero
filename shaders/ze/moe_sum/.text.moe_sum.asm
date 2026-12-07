// moe_sum: y[i] = shared[i] * sigmoid(gate) + sum over slots of weight[slot] * experts[slot][i].
// Source of truth (bootstrapped from ../moe_sum.cl). SIMD16 logical, stateless 64-bit addressing.
// Arguments (cross-thread r4..r5): r4.4 = shared, r4.6 = gate, r5.0 = experts, r5.2 = routes,
// r5.4 = y (each 64-bit), r5.6 = n, r5.7 = used. r6 = i = group * 128 + local id.
L0:
// Prologue: block reads of local ids and arguments from the indirect payload.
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
        sync.nop                             null                             {Compacted,$1.dst}
// Lanes with i >= n exit.
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r6.0<1;1,0>:ud    r5.6<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L1616                  L1616                
L368:
(W)     mov (2|M0)               r23.0<1>:ud   r4.6<1;1,0>:ud                  
        shl (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted}
// send: load gate.
(W)     send.ugm (1|M0)          r22      r23     null:0  0x0            0x02108580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r10.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r18.1<2>:ud   r15.0<1;0>:ud     r11.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M8)               r18.0<2>:d    r13.0<1;1,0>:d                  
(W)     mov (1|M0)               r3.5<1>:f     0xBF317200:f                              
// send: load shared[i]; then divide by 1 + exp(-gate).
        send.ugm (16|M0)         r20      r16     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     mov (1|M0)               r3.7<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r30.3<1>:f    0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r3.1<1>:d     r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r3.2<1>:d     r5.3<0;1,0>:d                   
(W)     mul (1|M0)               r3.3<1>:f     r22.0<0;1,0>:f    -1.442695e+00:f               {$3.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r22.0<0;1,0>:f    105.0:f              
(W)     rndz (1|M0)              r53.0<1>:f    r3.3<0;1,0>:f                    {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r22.0<0;1,0>:f    -105.0:f              
(W)     mad (1|M0)               r3.4<1>:f     -r22.0<0;0>:f     r3.5<0;0>:f       r53.0<0>:f       {F@2}
(W)     math.exp (1|M0)          r52.0<1>:f    r53.0<0;1,0>:f                   {$5}
(W)     mad (1|M0)               r3.6<1>:f     r3.4<0;0>:f       r3.7<0;0>:f       r53.0<0>:f       {F@1}
(W)     mul (1|M0)               r53.1<1>:f    r3.6<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r52.1<1>:f    r53.1<0;1,0>:f                   {@1,$6}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mul (1|M0)               r4.3<1>:f     r52.0<0;1,0>:f    r52.1<0;1,0>:f   {$5.dst}
(W)     add (1|M0)               r22.1<1>:f    r4.3<0;1,0>:f     1.0:f               {F@1}
(W&~f1.1) sel (1|M0)             r22.2<1>:f    r22.1<0;1,0>:f    1.0:f               {F@1}
(W&~f1.0) sel (1|M0)             r22.3<1>:f    r22.2<0;1,0>:f    inf:f               {F@1}
(W)     and (1|M0)    (eq)f0.1   r22.4<1>:d    r22.3<0;1,0>:d    2139095040:d               {F@1}
(W)     and (1|M0)               r23.3<1>:d    r22.3<0;1,0>:d    8388607:d              
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r23.3<0;1,0>:d    0:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r22.4<0;1,0>:ud   0x64000000:ud             
(W&f0.1) sel (1|M0)              r22.5<1>:f    r30.3<0;1,0>:f    1.0:f              
(W&~f1.1) cmp (16|M0) (eq)f1.1   null<1>:d     r22.4<0;1,0>:d    0:w              
(W&~f0.0) sel (1|M0)             r22.6<1>:f    r22.5<0;1,0>:f    0x2F800000:f               {F@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.7<0;1,0>:d     0:w               {Compacted,F@1}
(W)     mul (1|M0)               r22.7<1>:f    r22.3<0;1,0>:f    r22.6<0;1,0>:f  
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r23.2<1>:f    r22.7<0;1,0>:f                   {$7}
        sync.nop                             null                             {Compacted,$4.dst}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r20.0<1;1,0>:f    r22.3<0;1,0>:f   {I@1}
        mul (16|M0)              acc0.0<1>:f   r23.2<0;1,0>:f    r20.0<1;1,0>:f   {Compacted,$7.dst}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r22.6<0;1,0>:f   {Compacted}
(~f1.0) sel (16|M0)              r28.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
(f0.0)  goto (16|M0)                         L1480                  L1480                
L1064:
(W)     mov (1|M0)               r23.4<1>:d    r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r23.5<1>:d    r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r23.6<1>:d    0:w                              
// Loop over route slots.
L1112:
(W)     addc (1|M0)              r30.0<1>:ud   r5.7<0;1,0>:ud    r23.6<0;1,0>:ud  {AccWrEn,A@1}
(W)     shl (1|M0)               r23.7<1>:d    r30.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r33.0<1>:ud   r23.7<0;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r30.1<1>:ud   r30.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r34.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r23.6<0;1,0>:d    r5.12<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r35.0<1>:d    r23.6<0;1,0>:d    r5.6<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r30.2<1>:d    r31.0<0;1,0>:d    2:w               {Compacted,I@6}
        add (16|M0)              r40.0<1>:d    r35.0<0;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@2}
        shl (16|M0)              r38.0<1>:d    r40.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r42.0<1>:ud   r38.0<1;1,0>:ud   r23.4<0;1,0>:ud  {AccWrEn,Compacted,I@1}
(W)     or (1|M0)                r32.0<1>:d    r30.2<0;1,0>:d    r30.1<0;1,0>:d  
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r43.0<1>:ud   r39.0<1;1,0>:ud   r23.4<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        mov (8|M8)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r36.0<2>:f    r33.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r36.1<2>:ud   r34.0<0;0>:ud     r32.0<0;0>:ud     r3.2<0>:ud       {I@5}
        add3 (8|M0)              r48.1<2>:ud   r46.0<1;0>:ud     r40.0<1;0>:ud     r23.5<0>:ud      {I@3}
        add3 (8|M8)              r50.1<2>:ud   r47.0<1;0>:ud     r41.0<1;0>:ud     r23.5<0>:ud      {I@3}
        mov (8|M0)               r48.0<2>:d    r42.0<1;1,0>:d                  
        mov (8|M8)               r50.0<2>:d    r43.0<1;1,0>:d                  
// send: load weight[slot] (after the indices).
(W)     send.ugm (1|M0)          r37      r36     null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// send: load experts[slot * n + i].
        send.ugm (16|M0)         r54      r48     null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     add (1|M0)               r23.6<1>:d    r23.6<0;1,0>:d    1:w              
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r23.6<0;1,0>:ud   r5.7<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$9.dst}
        mad (16|M0)              r28.0<1>:f    r28.0<1;0>:f      r54.0<1;0>:f      r37.0<0>:f       {Compacted,$8.dst}
(f0.1)  goto.b (16|M0)                       L1480                  L1112                
L1480:
        join (16|M0)                         L1616                                
L1496:
        addc (8|M0)              r44.0<1>:ud   r8.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r45.0<1>:ud   r9.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r60.1<2>:ud   r58.0<1;0>:ud     r10.0<1;0>:ud     r5.5<0>:ud       {I@2}
        mov (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r60.0<2>:d    r44.0<1;1,0>:d                  
        add3 (8|M8)              r62.1<2>:ud   r59.0<1;0>:ud     r11.0<1;0>:ud     r5.5<0>:ud       {I@2}
        mov (8|M8)               r62.0<2>:d    r45.0<1;1,0>:d                  
// send: store y[i].
        send.ugm (16|M0)         null     r60     r28:2   0x0            0x08000584           {A@1,$10} // wr:4+2, rd:0; store.ugm.d32.a64
L1616:
        join (16|M0)                         L1632                                
L1632:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1656:
(W)     mov (16|M0)              null<1>:ud    0x571BECDB:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDB24AC08:ud                             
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
