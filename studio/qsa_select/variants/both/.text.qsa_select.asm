// As ocloc compiled it from the shipped qsa_select.cl with -DQSA_REPLICATE -DQSA_PARALLEL_RANK, not hand-edited. Both trial switches together: four histogram copies and the parallel rank search.
L0:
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
(W)     mov (8|M0)               r19.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r19.1<0;1,0>:d    2:w               {Compacted,A@1}
        mov (8|M0)               r22.0<1>:d    r1.0<1;1,0>:uw                  
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    30:w               {$1.dst}
(W)     addc (1|M0)              r6.0<1>:ud    r2.1<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r3.0<0;0>:ud      r4.5<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r19.1<0;1,0>:d    r4.14<0;1,0>:uw 
(W)     send.ugm (1|M0)          r21      r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mach (1|M0)              r9.0<1>:d     r19.1<0;1,0>:d    r4.7<0;1,0>:d   
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shl (1|M0)               r5.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r23.0<1>:ud   r5.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r19.1<0;1,0>:d    r5.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r19.1<0;1,0>:d    r5.0<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r23.1<1>:ud   r2.0<0;0>:ud      r10.0<0;0>:ud     r4.1<0>:ud       {I@3}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r25.0<1>:ud   r3.1<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r26.0<2>:f    r25.0<0;1,0>:f                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     add3 (1|M0)              r21.2<1>:ud   r7.0<0;0>:ud      r6.0<0;0>:ud      r4.3<0>:ud       {I@1}
(W)     mov (1|M0)               r26.1<2>:d    r21.2<0;1,0>:d                   {I@1}
(W)     add (1|M0)               r24.0<1>:d    r21.0<0;1,0>:d    1:w               {Compacted}
(W)     shr (1|M0)               r21.1<1>:ud   r24.0<0;1,0>:ud   2:w               {I@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r21.1<0;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L984                  L984                
L688:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r21.0<0;1,0>:ud   r22.0<1;1,0>:ud 
(f1.1)  goto (8|M0)                          L896                  L896                
L720:
        mov (8|M0)               r27.0<1>:d    r22.0<1;1,0>:d                  
L736:
        add (8|M0)               r8.0<1>:d     r27.0<1;1,0>:d    1:w               {Compacted,I@1}
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r3.0<1>:ud    r25.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r21.2<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r27:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
        add (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    128:w               {Compacted,$4.src}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r27.0<1;1,0>:ud   r21.0<0;1,0>:ud  {I@1}
(~f1.0) goto.b (8|M0)                        L896                  L736                
L896:
        join (8|M0)                          L984                                
L912:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.1) goto (8|M0)                          L984                  L7712                
L944:
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r26     r24:1   0x0            0x02008584           {$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (8|M0)                          L984                  L7712                
L984:
        join (8|M0)                          L7712                                
L1000:
        shl (8|M0)               r30.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r3.0<1>:d     0:w                              
        add (8|M0)               r2.0<1>:d     r30.0<1;1,0>:d    268435520:d               {I@2}
        add (8|M0)               r6.0<1>:d     r30.0<1;1,0>:d    268436032:d              
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@2,$6} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r7.0<1>:d     r30.0<1;1,0>:d    268436544:d              
        add (8|M0)               r8.0<1>:d     r30.0<1;1,0>:d    268437056:d              
        add (8|M0)               r9.0<1>:d     r30.0<1;1,0>:d    268437568:d              
        add (8|M0)               r10.0<1>:d    r30.0<1;1,0>:d    268438080:d              
        add (8|M0)               r11.0<1>:d    r30.0<1;1,0>:d    268438592:d              
        add (8|M0)               r2.0<1>:d     r30.0<1;1,0>:d    268439104:d               {$6.src}
        send.slm (8|M0)          null     r6      r3:1    0x0            0x02000504           {A@7,$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r7      r3:1    0x0            0x02000504           {A@6,$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r8      r3:1    0x0            0x02000504           {A@5,$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r3:1    0x0            0x02000504           {A@4,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r10     r3:1    0x0            0x02000504           {A@3,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r3:1    0x0            0x02000504           {A@2,$12} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.slm (1|M0)          r6       r19     null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r12.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r12.10<1>:ub  r19.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r12     null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        not (8|M0)               acc0.0<1>:d   r22.0<1;1,0>:d                  
        shl (8|M0)               r34.0<1>:d    r22.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r7.0<1>:d     r21.1<0;1,0>:d    acc0.0<1;1,0>:d  {$8.src}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r21.1<0;1,0>:ud   r22.0<1;1,0>:ud 
        sync.nop                             null                             {Compacted,$9.src}
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    7:w               {I@2}
        shl (8|M0)               r9.0<1>:d     r22.0<1;1,0>:d    8:w               {Compacted,$10.src}
(W)     mov (1|M0)               r21.3<1>:d    r19.8<0;1,0>:ub                 
        add (8|M0)               acc0.0<1>:d   -r34.0<1;1,0>:d   255:w               {Compacted}
        and (8|M0)               r2.0<1>:d     r7.0<1;1,0>:d     384:w               {Compacted,$13.src}
        add (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     1:w               {Compacted,I@5}
(W)     mov (2|M0)               r24.4<1>:d    0:w                               {$5.src}
(W)     mov (1|M0)               r21.5<1>:d    0:w                              
(W)     mov (1|M0)               r21.6<1>:f    r4.6<0;1,0>:f                   
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    0x180:uw             
        and (8|M0)               r31.0<1>:d    r9.0<1;1,0>:d     768:w               {Compacted,I@7}
(W)     mov (1|M0)               r24.6<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     shl (1|M0)               r21.4<1>:d    r21.3<0;1,0>:d    2:w               {I@7}
        shl (8|M0)               r42.0<1>:d    acc0.0<1;1,0>:d   2:w              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     384:w               {I@7}
        and (8|M0)               r28.0<1>:d    acc2.0<1;1,0>:d   3:w              
L1648:
(W)     and (1|M0)               r2.0<1>:d     r24.4<0;1,0>:d    1:w               {Compacted,I@7}
        mov (8|M0)               r6.0<1>:d     0:w                              
(W)     shl (1|M0)               r21.7<1>:d    r2.0<0;1,0>:d     12:w               {Compacted,I@2}
(W)     mov (1|M0)               f1.1<1>:uw    r24.6<0;1,0>:uw                 
(W)     xor (1|M0)               r5.1<1>:d     r21.7<0;1,0>:d    268439616:d               {I@2}
        add (8|M0)               r3.0<1>:d     r5.1<0;1,0>:d     r30.0<1;1,0>:d   {Compacted,I@1}
        add3 (8|M0)              r7.0<1>:d     r5.1<0;0>:d       r30.0<1;0>:d      512:w              
        send.slm (8|M0)          null     r3      r6:1    0x0            0x02000504           {A@2,$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r8.0<1>:d     r5.1<0;0>:d       r30.0<1;0>:d      1024:w              
        add3 (8|M0)              r9.0<1>:d     r5.1<0;0>:d       r30.0<1;0>:d      1536:w              
        add3 (8|M0)              r10.0<1>:d    r5.1<0;0>:d       r30.0<1;0>:d      2048:w               {$11.src}
        add3 (8|M0)              r2.0<1>:d     r5.1<0;0>:d       r30.0<1;0>:d      2560:w              
        add3 (8|M0)              r11.0<1>:d    r5.1<0;0>:d       r30.0<1;0>:d      3072:w               {$12.src}
        add3 (8|M0)              r3.0<1>:d     r5.1<0;0>:d       r30.0<1;0>:d      3584:w               {$1.src}
(W)     shl (1|M0)               r7.0<1>:d     r24.4<0;1,0>:d    3:w               {Compacted,$2.src}
        send.slm (8|M0)          null     r8      r6:1    0x0            0x02000504           {A@7,$3} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r6:1    0x0            0x02000504           {A@6,$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r10     r6:1    0x0            0x02000504           {A@5,$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r2      r6:1    0x0            0x02000504           {A@4,$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r6:1    0x0            0x02000504           {A@3,$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r6:1    0x0            0x02000504           {A@2,$8} // wr:1+1, rd:0; store.slm.d32.a32
(W)     add (1|M0)               r23.2<1>:d    -r7.0<0;1,0>:d    24:w               {Compacted,I@1}
(~f1.1) goto (8|M0)                          L3656                  L3656                
L1992:
(W)     or (1|M0)                r23.3<1>:d    r21.7<0;1,0>:d    268435520:d              
(W)     mov (1|M0)               r23.4<1>:d    255:w                              
(f1.0)  goto (8|M0)                          L2488                  L2488                
L2040:
        mov (8|M0)               r27.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r23.5<1>:d    0:w                              
L2064:
        sync.allrd                           ($6,$9)                
        shl (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    2:w               {Compacted,F@1}
        shr (8|M0)               r8.0<1>:ud    r27.0<1;1,0>:ud   30:w               {$3.src}
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r3.0<1>:ud    r23.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r23.1<0;0>:ud     r8.0<1>:ud       {I@3}
        sync.allrd                           ($5,$7)                
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$4.src}
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f0.0   null<1>:f     r9.0<1;1,0>:f     r9.0<1;1,0>:f    {$10.dst}
        mov (8|M0)               r12.0<1>:f    (abs)r9.0<1;1,0>:f               {Compacted,$15.src}
(~f0.0) sel (8|M0)               r29.0<1>:d    r12.0<1;1,0>:d    0:w               {F@1}
        and (8|M0)               r13.0<1>:d    r29.0<1;1,0>:d    r21.5<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r13.0<1;1,0>:d    r24.5<0;1,0>:d   {I@1}
(~f1.1) goto (8|M0)                          L2368                  L2368                
L2304:
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   r23.2<0;1,0>:d  
        bfn.0xF8 (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r23.4<0;0>:ud     r31.0<1>:ud      // s0&s1|s2
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r23.3<0;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$9} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L2368:
        join (8|M0)                          L2440                                
L2384:
(W)     add (1|M0)               r23.5<1>:d    r23.5<0;1,0>:d    1:w              
        add (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r23.5<0;1,0>:d    r28.0<1;1,0>:d   {I@2}
(~f0.0) goto.b (8|M0)                        L2440                  L2064                
L2440:
        join (8|M0)                          L2488                                
L2456:
        mov (8|M0)               r32.0<1>:d    r27.0<1;1,0>:d                   {I@4}
        goto (8|M0)                          L2488                  L2520                
L2488:
        join (8|M0)                          L2520                                
L2504:
        mov (8|M0)               r32.0<1>:d    r22.0<1;1,0>:d                  
L2520:
        join (8|M0)                          L3656                                
L2536:
(f0.1)  goto (8|M0)                          L3656                  L3656                
L2552:
        mov (8|M0)               r27.0<1>:d    r32.0<1;1,0>:d                   {I@3}
L2568:
        sync.allrd                           ($6,$9,$11)                
        shl (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r27.0<1;1,0>:ud   30:w               {$3.src}
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r3.0<1>:ud    r23.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r23.1<0;0>:ud     r8.0<1>:ud       {I@3}
        sync.allrd                           ($5,$7)                
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$4.src}
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r9.0<1;1,0>:f     r9.0<1;1,0>:f    {$12.dst}
        mov (8|M0)               r12.0<1>:f    (abs)r9.0<1;1,0>:f               {Compacted,$15.src}
(~f1.1) sel (8|M0)               r33.0<1>:d    r12.0<1;1,0>:d    0:w               {F@1}
        and (8|M0)               r13.0<1>:d    r33.0<1;1,0>:d    r21.5<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r13.0<1;1,0>:d    r24.5<0;1,0>:d   {I@1}
(~f0.0) goto (8|M0)                          L2872                  L2872                
L2808:
        shr (8|M0)               acc0.0<1>:ud  r33.0<1;1,0>:ud   r23.2<0;1,0>:d  
        bfn.0xF8 (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r23.4<0;0>:ud     r31.0<1>:ud      // s0&s1|s2
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r23.3<0;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$13} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L2872:
        join (8|M0)                          L3656                                
L2888:
        asr (8|M0)               acc0.0<1>:d   r27.0<1;1,0>:d    31:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    2:w               {Compacted,$13.src}
        shr (8|M0)               r3.0<1>:ud    r27.0<1;1,0>:ud   30:w              
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        addc (8|M0)              r35.0<1>:ud   r23.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r36.0<1>:ud   acc0.0<1;0>:ud    r23.1<0;0>:ud     r8.0<1>:ud       {I@1}
        addc (8|M0)              r6.0<1>:ud    r35.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud    r36.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r9.0<1;1,0>:f     r9.0<1;1,0>:f    {$14.dst}
        mov (8|M0)               r12.0<1>:f    (abs)r9.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r37.0<1>:d    r12.0<1;1,0>:d    0:w               {F@1}
        and (8|M0)               r13.0<1>:d    r37.0<1;1,0>:d    r21.5<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r13.0<1;1,0>:d    r24.5<0;1,0>:d   {I@1}
(~f0.0) goto (8|M0)                          L3168                  L3168                
L3104:
        shr (8|M0)               acc0.0<1>:ud  r37.0<1;1,0>:ud   r23.2<0;1,0>:d  
        bfn.0xF8 (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r23.4<0;0>:ud     r31.0<1>:ud      // s0&s1|s2
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r23.3<0;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$1} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L3168:
        join (8|M0)                          L3656                                
L3184:
        addc (8|M0)              r2.0<1>:ud    r35.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted,$1.src}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r36.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100580           {A@1,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r8.0<1;1,0>:f     r8.0<1;1,0>:f    {$2.dst}
        mov (8|M0)               r9.0<1>:f     (abs)r8.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r38.0<1>:d    r9.0<1;1,0>:d     0:w               {F@1}
        and (8|M0)               r10.0<1>:d    r38.0<1;1,0>:d    r21.5<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r10.0<1;1,0>:d    r24.5<0;1,0>:d   {I@1}
(~f0.0) goto (8|M0)                          L3384                  L3384                
L3320:
        shr (8|M0)               acc0.0<1>:ud  r38.0<1;1,0>:ud   r23.2<0;1,0>:d  
        bfn.0xF8 (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r23.4<0;0>:ud     r31.0<1>:ud      // s0&s1|s2
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r23.3<0;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$10} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L3384:
        join (8|M0)                          L3656                                
L3400:
        addc (8|M0)              r2.0<1>:ud    r35.0<1;1,0>:ud   0x600:ud              {AccWrEn,Compacted,$10.src}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r36.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r8.0<1;1,0>:f     r8.0<1;1,0>:f    {$12.dst}
        mov (8|M0)               r9.0<1>:f     (abs)r8.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r39.0<1>:d    r9.0<1;1,0>:d     0:w               {F@1}
        and (8|M0)               r10.0<1>:d    r39.0<1;1,0>:d    r21.5<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r10.0<1;1,0>:d    r24.5<0;1,0>:d   {I@1}
(~f0.0) goto (8|M0)                          L3600                  L3600                
L3536:
        shr (8|M0)               acc0.0<1>:ud  r39.0<1;1,0>:ud   r23.2<0;1,0>:d  
        bfn.0xF8 (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r23.4<0;0>:ud     r31.0<1>:ud      // s0&s1|s2
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r23.3<0;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$11} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L3600:
        join (8|M0)                          L3656                                
L3616:
        add (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    512:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r27.0<1;1,0>:ud   r21.1<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L3656                  L2568                
L3656:
        join (8|M0)                          L5448                                
L3672:
        sync.allrd                           ($1,$6,$9,$10,$11,$13)                
(W)     send.slm (1|M0)          r2       r19     null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$8.src}
(W)     mov (2|M0)               r3.10<1>:ub   r19.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     or (1|M0)                r5.1<1>:d     r21.7<0;1,0>:d    268435520:d              
        add (8|M0)               r6.0<1>:d     r5.1<0;1,0>:d     r30.0<1;1,0>:d   {Compacted,I@1}
        add3 (8|M0)              r7.0<1>:d     r5.1<0;0>:d       r30.0<1;0>:d      1024:w              
        send.slm (8|M0)          r8       r6      null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r9       r7      null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r10.0<1>:d    r5.1<0;0>:d       r30.0<1;0>:d      2048:w               {$5.src}
        add3 (8|M0)              r11.0<1>:d    r5.1<0;0>:d       r30.0<1;0>:d      3072:w               {$7.src}
        send.slm (8|M0)          r2       r10     null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$15.src}
        send.slm (8|M0)          r12      r11     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r14.0<1>:d    r5.1<0;0>:d       r30.0<1;0>:d      512:w               {$0.src}
        add3 (8|M0)              r3.0<1>:d     r5.1<0;0>:d       r30.0<1;0>:d      1536:w               {$2.src}
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r9.0<1;1,0>:d    {$12.dst}
        add3 (8|M0)              r15.0<1>:d    r5.1<0;0>:d       r30.0<1;0>:d      2560:w              
        send.slm (8|M0)          r16      r14     null:0  0x0            0x02100500           {A@4,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r3      null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.dst}
        add3 (8|M0)              r12.0<1>:d    acc0.0<1;0>:d     r2.0<1;0>:d       r12.0<1>:d       {$15.dst}
        send.slm (8|M0)          r18      r15     null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r6      r12:1   0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r7.0<1>:d     r5.1<0;0>:d       r30.0<1;0>:d      3584:w              
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    r17.0<1;1,0>:d   {$13.dst}
        send.slm (8|M0)          r20      r7      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$8.dst}
        add3 (8|M0)              r20.0<1>:d    acc0.0<1;0>:d     r18.0<1;0>:d      r20.0<1>:d       {$10.dst}
        send.slm (8|M0)          null     r14     r20:1   0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r8       r19     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r9.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r9.10<1>:ub   r19.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r9      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        add3 (8|M0)              r2.0<1>:d     r5.1<0;0>:d       r42.0<1;0>:d      -4:w              
(W)     mov (8|M0)               r3.0<1>:d     0:w                              
        send.slm (8|M0)          r40      r2      null:0  0x0            0x02201500           {A@2,$5} // wr:1+0, rd:2; load.slm.d32x2.a32
(W)     mov (1|M0)               r6.0<1>:d     0:w                               {$11.src}
(W)     mov (8|M0)               r7.0<1>:d     0:w                              
(W)     mov (8|M0)               r46.0<1>:w    0x76543210:v                              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r46.0<1;1,0>:w    0:w               {I@1}
        add (8|M0)               r43.0<1>:d    r41.0<1;1,0>:d    r40.0<1;1,0>:d   {Compacted,$5.dst}
        mov (8|M0)               r3.0<1>:f     r43.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (4|M0)               r6.1<1>:d     r3.0<1;1,0>:d                    {F@1}
(W)     mov (2|M0)               r6.5<1>:d     r3.4<1;1,0>:d                   
(W)     mov (1|M0)               r6.7<1>:d     r3.6<0;1,0>:d                   
        mov (8|M0)               r7.0<1>:f     r3.0<1;1,0>:f                    {Compacted}
(W)     add (4|M0)               r6.1<2>:d     r6.0<2;1,0>:d     r6.1<2;1,0>:d    {I@1}
(W)     add (4|M0)               r2.0<1>:d     r7.0<1;1,0>:d     r7.4<1;1,0>:d    {F@1}
(W)     add (2|M0)               r6.2<4>:d     r6.2<4;1,0>:d     r6.1<4;1,0>:d    {I@2}
(W)     add (2|M0)               r5.1<1>:d     r2.0<1;1,0>:d     r2.2<1;1,0>:d    {I@2}
(W)     add (2|M0)               r6.3<4>:d     r6.3<4;1,0>:d     r6.1<4;1,0>:d    {I@2}
(W)     add (1|M0)               r45.0<1>:d    r5.1<0;1,0>:d     r5.2<0;1,0>:d    {I@2}
(W)     add (4|M0)               r6.4<1>:d     r6.3<0;1,0>:d     r6.4<1;1,0>:d    {I@2}
        mov (8|M0)               r44.0<1>:f    r6.0<1;1,0>:f                    {Compacted,I@1}
(~f0.0) goto (8|M0)                          L4616                  L4616                
L4584:
(W)     mov (1|M0)               r2.0<1>:ud    r21.4<0;1,0>:ud                 
(W)     send.slm (1|M0)          null     r2      r45:1   0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4616:
        join (8|M0)                          L5448                                
L4632:
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.slm (1|M0)          r2       r19     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r19.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        shl (8|M0)               r48.0<1>:d    r46.0<1;1,0>:uw   2:w              
        add (8|M0)               r9.0<1>:d     r46.0<1;1,0>:uw   8:w               {$6.src}
        add (8|M0)               r6.0<1>:d     r48.0<1;1,0>:d    32:w               {Compacted,I@2}
        send.slm (8|M0)          r7       r48     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r8       r6      null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (lt)f1.1   r47.0<1>:ud   r46.0<1;1,0>:uw   r21.3<0;1,0>:ud 
        cmp (8|M0)    (lt)f1.1   r49.0<1>:ud   r9.0<1;1,0>:ud    r21.3<0;1,0>:ud 
(W)     mov (8|M0)               r2.0<1>:d     0:w                              
        sync.nop                             null                             {Compacted,$12.dst}
        and (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r47.0<1;1,0>:d   {I@3}
        sync.nop                             null                             {Compacted,$4.dst}
        and (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     r49.0<1;1,0>:d   {I@3}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   acc2.0<1;1,0>:d 
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (4|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r2.4<1;1,0>:d    {I@1}
(W)     add (2|M0)               r5.1<1>:d     r3.0<1;1,0>:d     r3.2<1;1,0>:d    {I@1}
(W)     add (1|M0)               r10.0<1>:d    r5.1<0;1,0>:d     r5.2<0;1,0>:d    {I@1}
        add (8|M0)               r50.0<1>:d    r44.0<1;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@1}
        add (8|M0)               r11.0<1>:d    r50.0<1;1,0>:d    r43.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r21.6<0;1,0>:ud   r11.0<1;1,0>:ud  {I@1}
(~f1.1) cmp (8|M0)    (ge)f1.1   null<1>:ud    r50.0<1;1,0>:ud   r21.6<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L5128                  L5128                
L5032:
        add (8|M0)               r2.0<1>:d     r50.0<1;1,0>:d    r41.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r3.0<1>:ud    0x2040:uw                             
        cmp (8|M0)    (gt)f1.1   r8.0<1>:ud    r21.6<0;1,0>:ud   r2.0<1;1,0>:ud   {I@2}
        add3 (8|M0)              r6.0<1>:d     255:w                -r34.0<1;0>:d     r8.0<1>:d        {I@1}
        and (8|M0)               r8.0<1>:d     r41.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted}
        add3 (8|M0)              r7.0<1>:d     r21.6<0;0>:d      -r50.0<1;0>:d     -r8.0<1>:d       {I@1}
        send.slm (8|M0)          null     r3      r6:2    0x0            0x02001504           {A@1,$12} // wr:1+2, rd:0; store.slm.d32x2.a32
L5128:
        join (8|M0)                          L5448                                
L5144:
(W)     send.slm (1|M0)          r2       r19     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$12.src}
(W)     mov (2|M0)               r3.10<1>:ub   r19.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    0x2040:uw                             
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r24.4<0;1,0>:ud   0x3:uw             
(W)     send.slm (1|M0)          r51      r6      null:0  0x0            0x02109500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x2t.a32
(W)     shl (1|M0)               r5.1<1>:d     r51.0<0;1,0>:d    r23.2<0;1,0>:d   {$13.dst}
(W)     mov (1|M0)               r23.6<1>:d    r51.1<0;1,0>:d                  
(W)     or (1|M0)                r24.5<1>:d    r24.5<0;1,0>:d    r5.1<0;1,0>:d    {I@2}
(~f1.1) goto (8|M0)                          L5448                  L5448                
L5344:
(W)     mov (1|M0)               r2.0<1>:hf    0xFF:hf                             
(W)     add (1|M0)               r24.4<1>:d    r24.4<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:w     r23.2<0;1,0>:d   {F@1}
(W)     mov (1|M0)               r21.6<1>:d    r51.1<0;1,0>:d                  
(W)     or (1|M0)                r21.5<1>:d    r21.5<0;1,0>:d    r3.0<0;1,0>:d    {I@2}
(W)     jmpi                                 L1648                                
L5448:
        join (8|M0)                          L7712                                
L5464:
(W)     mov (2|M0)               r25.4<1>:d    0:w                              
(W)     mov (1|M0)               r23.7<1>:d    0:w                              
L5496:
        add (8|M0)               r52.0<1>:d    r25.4<0;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r52.0<1;1,0>:ud   r21.1<0;1,0>:ud  {I@1}
(f1.0)  goto (8|M0)                          L5568                  L5568                
L5536:
        mov (8|M0)               r53.0<1>:d    0:w                              
        goto (8|M0)                          L5568                  L5792                
L5568:
        join (8|M0)                          L5792                                
L5584:
        sync.allrd                           ($1,$2,$9,$10,$11,$13)                
        shl (8|M0)               r2.0<1>:d     r52.0<1;1,0>:d    2:w               {Compacted,$6.src}
        shr (8|M0)               r8.0<1>:ud    r52.0<1;1,0>:ud   30:w               {$3.src}
        sync.allrd                           ($8,$12)                
        addc (8|M0)              r3.0<1>:ud    r23.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r23.1<0;0>:ud     r8.0<1>:ud       {I@3}
        sync.allrd                           ($5,$7,$14)                
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$4.src}
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f0.1   null<1>:f     r9.0<1;1,0>:f     r9.0<1;1,0>:f    {$3.dst}
        mov (8|M0)               r12.0<1>:f    (abs)r9.0<1;1,0>:f               {Compacted,$15.src}
(~f0.1) sel (8|M0)               r53.0<1>:d    r12.0<1;1,0>:d    0:w               {F@1}
L5792:
        join (8|M0)                          L7320                                
L5808:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r53.0<1;1,0>:ud   r24.5<0;1,0>:ud  {I@2}
        sync.allrd                           ($1,$2,$9,$10,$11,$13)                
(W)     mov (1|M0)               r2.0<1>:f     9.18355e-41:f                               {$6.src}
(W)     mov (1|M0)               r5.2<1>:hf    0x1:hf                             
(W)     mov (8|M0)               r8.0<1>:d     0:w                               {$3.src}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r52.0<1;1,0>:ud   r21.1<0;1,0>:ud 
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r9.0<1>:d     0:w                               {$4.src}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r53.0<1;1,0>:ud   r24.5<0;1,0>:ud 
        cmp (8|M0)    (eq)f1.1   null<1>:d     r53.0<1;1,0>:d    r24.5<0;1,0>:d  
(f1.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     0:w               {F@2}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r53.0<1;1,0>:d    r24.5<0;1,0>:d  
(W)     mov (8|M0)               r2.0<1>:d     0:w                              
(W)     shr (1|M0)               r7.0<1>:ud    r25.4<0;1,0>:ud   1:w               {$12.src}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r52.0<1;1,0>:ud   r21.1<0;1,0>:ud 
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r52.0<1;1,0>:ud   r21.1<0;1,0>:ud 
(W)     and (1|M0)               r26.2<1>:d    r7.0<0;1,0>:d     64:w               {Compacted,I@3}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r52.0<1;1,0>:ud   r21.1<0;1,0>:ud 
(W)     add (1|M0)               r26.3<1>:d    r26.2<0;1,0>:d    8264:w               {I@2}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r5.2<0;1,0>:w     0:w               {F@1}
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   acc2.0<1;1,0>:d 
(W)     mov (4|M0)               r9.1<1>:d     r8.0<1;1,0>:d                    {I@1}
(W)     mov (2|M0)               r9.5<1>:d     r8.4<1;1,0>:d                   
(W)     mov (1|M0)               r9.7<1>:d     r8.6<0;1,0>:d                   
        mov (8|M0)               r2.0<1>:f     r8.0<1;1,0>:f                    {Compacted}
(W)     add (4|M0)               r9.1<2>:d     r9.0<2;1,0>:d     r9.1<2;1,0>:d    {I@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (4|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r2.4<1;1,0>:d    {F@1}
(W)     add (2|M0)               r9.2<4>:d     r9.2<4;1,0>:d     r9.1<4;1,0>:d    {I@2}
(W)     add (2|M0)               r5.1<1>:d     r3.0<1;1,0>:d     r3.2<1;1,0>:d    {I@2}
(W)     add (2|M0)               r9.3<4>:d     r9.3<4;1,0>:d     r9.1<4;1,0>:d    {I@2}
(W)     add (1|M0)               r55.0<1>:d    r5.1<0;1,0>:d     r5.2<0;1,0>:d    {I@2}
(W)     add (4|M0)               r9.4<1>:d     r9.3<0;1,0>:d     r9.4<1;1,0>:d    {I@2}
        mov (8|M0)               r54.0<1>:f    r9.0<1;1,0>:f                    {Compacted,I@1}
(~f0.0) goto (8|M0)                          L6360                  L6360                
L6328:
(W)     add3 (1|M0)              r2.0<1>:d     r26.2<0;0>:d      r21.4<0;0>:d      8264:w              
(W)     send.slm (1|M0)          null     r2      r55:1   0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6360:
        join (8|M0)                          L7320                                
L6376:
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r2       r19     null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r19.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        add3 (8|M0)              r6.0<1>:d     r26.2<0;0>:d      r48.0<1;0>:d      8264:w              
        add3 (8|M0)              r7.0<1>:d     r26.3<0;0>:d      r48.0<1;0>:d      32:w              
        send.slm (8|M0)          r8       r6      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r9       r7      null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (8|M0)               r10.0<1>:d    0:w                               {$5.src}
(W)     mov (8|M0)               r2.0<1>:d     0:w                              
(W)     add (1|M0)               r3.2<1>:d     r23.6<0;1,0>:d    -r25.5<0;1,0>:d  {$11.src}
(W)     mov (1|M0)               r6.0<1>:hf    0x1:hf                              {$8.src}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r23.6<0;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted,$8.dst}
        and (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r47.0<1;1,0>:d  
        and (8|M0)               acc2.0<1>:d   r9.0<1;1,0>:d     r49.0<1;1,0>:d  
(W&~f1.0) sel (1|M0)             r24.2<1>:d    r3.2<0;1,0>:d     0:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   acc2.0<1;1,0>:d 
(f1.1)  sel (8|M0)               r8.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw              {F@1}
(W)     add (4|M0)               r5.1<1>:d     r2.0<1;1,0>:d     r2.4<1;1,0>:d    {I@2}
(f0.1)  sel (8|M0)               r2.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw             
(W)     add (2|M0)               r3.0<1>:d     r5.1<1;1,0>:d     r5.3<1;1,0>:d    {I@2}
(W)     add (4|M0)               r2.4<1>:d     r10.0<1;1,0>:d    r10.4<1;1,0>:d  
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r11.0<1>:d    r3.0<0;1,0>:d     r3.1<0;1,0>:d    {Compacted,I@2}
(W)     add (2|M0)               r5.1<1>:d     r2.4<1;1,0>:d     r2.6<1;1,0>:d    {I@2}
        add (8|M0)               r56.0<1>:d    r54.0<1;1,0>:d    r11.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r24.1<1>:d    r5.1<0;1,0>:d     r5.2<0;1,0>:d    {I@2}
        and (8|M0)               r57.0<1>:d    r56.0<1;1,0>:d    0xFFFF:uw              {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r57.0<1;1,0>:ud   r24.2<0;1,0>:ud  {I@1}
(f1.0)  sel (8|M0)               r7.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
(f1.0)  sel (8|M0)               r9.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f0.1   null<1>:uw    r2.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
(~f0.1) goto (8|M0)                          L7160                  L7160                
L6944:
        shr (8|M0)               r2.0<1>:ud    r56.0<1;1,0>:ud   16:w              
        sel (8|M0)    (lt)f0.0   r8.0<1>:ud    r57.0<1;1,0>:ud   r24.2<0;1,0>:ud  {Compacted}
        shl (8|M0)               r9.0<1>:d     r52.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M0)              acc0.0<1>:d   r23.7<0;0>:d      r2.0<1;0>:d       r8.0<1>:d        {I@2}
        add (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     1:w               {Compacted,I@2}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@2}
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted,$15.src}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r25.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r13.0<1>:ud   acc0.0<1;0>:ud    r21.2<0;0>:ud     r8.0<1>:ud       {I@3}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r14.1<2>:ud   r13.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r14     r9:4    0x0            0x04003584           {A@1,$14} // wr:2+4, rd:0; store.ugm.d32x4.a64
L7160:
        join (8|M0)                          L7320                                
L7176:
(W)     add (1|M0)               r25.4<1>:d    r25.4<0;1,0>:d    128:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r25.4<0;1,0>:ud   r21.1<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L7320                  L7320                
L7224:
(W)     and (1|M0)               r2.1<1>:d     r24.1<0;1,0>:d    0xFFFF:uw             
(W)     shr (1|M0)               r2.0<1>:ud    r24.1<0;1,0>:ud   16:w              
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r2.1<0;1,0>:ud    r24.2<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r25.5<1>:d    r25.5<0;1,0>:d    r24.2<0;1,0>:uw 
(W)     add3 (1|M0)              r23.7<1>:d    r23.7<0;0>:d      r2.0<0;0>:d       r5.1<0>:d        {I@2}
(W)     jmpi                                 L5496                                
L7320:
        join (8|M0)                          L7712                                
L7336:
(W)     and (1|M0)               r26.4<1>:d    r24.0<0;1,0>:d    -4:w               {Compacted}
        add (8|M0)               r58.0<1>:d    r26.4<0;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r58.0<1;1,0>:ud   r21.0<0;1,0>:ud  {I@1}
(f1.0)  goto (8|M0)                          L7584                  L7584                
L7384:
(W)     shl (1|M0)               r5.1<1>:d     r4.6<0;1,0>:d     2:w              
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r8.0<1>:d     r5.1<0;0>:d       r22.0<1;0>:d      1:w               {I@1}
        sync.allrd                           ($1,$2,$6,$9,$10,$11,$13)                
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        sync.allrd                           ($8,$12)                
        addc (8|M0)              r3.0<1>:ud    r25.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r21.2<0;0>:ud     r8.0<1>:ud       {I@3}
        sync.allrd                           ($5,$7,$14)                
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r58:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
L7584:
        join (8|M0)                          L7712                                
L7600:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.1) goto (8|M0)                          L7712                  L7712                
L7632:
        sync.allrd                           ($1,$2,$9,$10,$11,$13)                
(W)     shl (1|M0)               r2.0<1>:d     r4.6<0;1,0>:d     2:w               {Compacted,$6.src}
(W)     add (1|M0)               r5.1<1>:d     r2.0<0;1,0>:d     r21.0<0;1,0>:d   {Compacted,I@1}
        sync.allrd                           ($8,$12)                
(W)     add3 (1|M0)              r6.0<1>:d     r5.1<0;0>:d       -r26.4<0;0>:d     1:w               {I@1}
(W)     send.ugm (1|M0)          null     r26     r6:1    0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7712:
        join (8|M0)                          L7728                                
L7728:
(W)     mov (8|M0)               r127.0<1>:f   r19.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7752:
(W)     mov (16|M0)              null<1>:ud    0xE4D317CF:ud                             
(W)     mov (16|M0)              null<1>:ud    0x601C8A3F:ud                             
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
        illegal                
