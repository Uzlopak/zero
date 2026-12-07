// moe_group(routes, counts, order, tokens, used, capacity): group a batch's routes by expert. SIMD16;
// one lane per expert. Baseline moe_group.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// Load the thread payload.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// Load the thread payload.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the thread payload.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.2<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     4:w               {Compacted,I@3}
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(~f1.1) goto (16|M0)                         L400                  L400                
L368:
        mov (16|M0)              r8.0<1>:d     0:w                              
        goto (16|M0)                         L400                  L1376                
L400:
        join (16|M0)                         L1376                                
L416:
(W)     mov (8|M0)               r10.0<1>:w    0x76543210:v                              
(W)     mul (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@6}
(W)     add (8|M0)               r10.8<1>:w    r10.0<1;1,0>:w    8:w               {I@2}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.3<0;1,0>:d     0:w               {Compacted}
        mov (16|M0)              r11.0<1>:d    r10.0<1;1,0>:uw                  {I@2}
        mov (16|M0)              r8.0<1>:d     0:w                              
        mach (8|M0)              r13.0<1>:d    r6.0<1;1,0>:d     r5.4<0;1,0>:d    {Compacted}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r5.3<0;1,0>:ud    r11.0<1;1,0>:ud  {I@3}
(W)     mul (8|M8)               acc0.0<1>:d   r7.0<1;1,0>:d     r5.8<0;1,0>:uw  
(W)     mov (1|M0)               r3.1<1>:d     r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r3.2<1>:d     r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r3.3<1>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<1>:d     r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r3.5<1>:d     0:w                              
        mach (8|M8)              r14.0<1>:d    r7.0<1;1,0>:d     r5.4<0;1,0>:d    {Compacted}
// Loop over the tokens.
L624:
(f0.1)  goto (16|M0)                         L688                  L688                
L640:
(f0.0)  goto (16|M0)                         L688                  L1312                
L656:
        mov (16|M0)              r15.0<1>:d    -1:w                               {$3.dst}
        goto (16|M0)                         L688                  L912                
L688:
        join (16|M0)                         L912                                
L704:
(W)     shl (1|M0)               r3.6<1>:d     r3.5<0;1,0>:d     1:w               {I@7}
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r5.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r17.0<1>:d    r3.6<0;1,0>:d     r5.3<0;1,0>:d   
        add (16|M0)              r20.0<1>:d    r17.0<0;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r18.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r22.0<1>:ud   r18.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r19.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r28.1<2>:ud   r26.0<1;0>:ud     r20.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r28.0<2>:d    r22.0<1;1,0>:d                  
        add3 (8|M8)              r30.1<2>:ud   r27.0<1;0>:ud     r21.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r30.0<2>:d    r23.0<1;1,0>:d                  
// Load the token's route lane, for lanes below used (one message for all of them).
        send.ugm (16|M0)         r15      r28     null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
L912:
        join (16|M0)                         L1312                                
L928:
(W)     mul (1|M0)               acc0.0<1>:d   r3.5<0;1,0>:d     r5.6<0;1,0>:uw  
(W)     mov (1|M0)               r3.7<1>:d     0:w                              
(W)     mach (1|M0)              r24.0<1>:d    r3.5<0;1,0>:d     r5.3<0;1,0>:d   
// Loop over the slots: the slot's route is broadcast to every lane.
L976:
(W)     shl (1|M0)               r25.0<1>:uw   r3.14<0;1,0>:uw   0x2:uw              {Compacted,I@2}
(W)     add (1|M0)               a0.0<1>:uw    r25.0<0;1,0>:uw   0x1E0:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:d     r[a0.0]<0;1,0>:d                 {$3.dst}
        cmp (16|M0)   (eq)f1.0   null<1>:d     r4.3<0;1,0>:d     r6.0<1;1,0>:d    {I@1}
(~f1.0) goto (16|M0)                         L1248                  L1248                
L1048:
        add (16|M0)              r40.0<1>:d    r13.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r32.0<1>:d    r40.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r34.0<1>:ud   r32.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     add (1|M0)               r5.5<1>:d     r24.0<0;1,0>:d    r3.7<0;1,0>:d   
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r35.0<1>:ud   r33.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        mov (8|M8)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        mov (16|M0)              r36.0<1>:d    r5.5<0;1,0>:d                    {I@5}
        add3 (8|M0)              r42.1<2>:ud   r38.0<1;0>:ud     r40.0<1;0>:ud     r3.4<0>:ud       {I@3}
        add3 (8|M8)              r44.1<2>:ud   r46.0<1;0>:ud     r41.0<1;0>:ud     r3.4<0>:ud       {I@3}
        mov (8|M0)               r42.0<2>:d    r34.0<1;1,0>:d                  
        mov (8|M8)               r44.0<2>:d    r35.0<1;1,0>:d                  
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted}
// A matching lane appends token * used + slot to its expert's list.
        send.ugm (16|M0)         null     r42     r36:2   0x0            0x08000584           {A@2,$4} // wr:4+2, rd:0; store.ugm.d32.a64
L1248:
        join (16|M0)                         L1312                                
L1264:
(W)     add (1|M0)               r3.7<1>:d     r3.7<0;1,0>:d     1:w              
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r3.7<0;1,0>:ud    r5.3<0;1,0>:ud   {I@1}
// Next slot.
(f1.1)  goto.b (16|M0)                       L1312                  L976                
L1312:
        join (16|M0)                         L1376                                
L1328:
(W)     add (1|M0)               r3.5<1>:d     r3.5<0;1,0>:d     1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r3.5<0;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
// Next token.
(f1.0)  goto.b (16|M0)                       L1376                  L624                
L1376:
        join (16|M0)                         L1392                                
L1392:
        shl (16|M0)              r47.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r52.0<1>:ud   r47.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r50.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r53.0<1>:ud   r48.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r55.1<2>:ud   r39.0<1;0>:ud     r50.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r55.0<2>:d    r52.0<1;1,0>:d                  
        add3 (8|M8)              r57.1<2>:ud   r54.0<1;0>:ud     r51.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r57.0<2>:d    r53.0<1;1,0>:d                  
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// Store counts[expert].
        send.ugm (16|M0)         null     r55     r8:2    0x0            0x08000584           {A@1,$5} // wr:4+2, rd:0; store.ugm.d32.a64
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1560:
(W)     mov (16|M0)              null<1>:ud    0x4B30FFB6:ud                             
(W)     mov (16|M0)              null<1>:ud    0x48D40D8F:ud                             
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
