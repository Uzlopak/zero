// As ocloc compiled it from the shipped qsa_select.cl with -DQSA_PARALLEL_RANK, not hand-edited. Trial switch QSA_PARALLEL_RANK: the digit of the rank found by one scan over descending bin pairs, not a serial search.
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
(W)     mov (8|M0)               r16.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r16.1<0;1,0>:d    2:w               {Compacted,A@1}
        mov (8|M0)               r18.0<1>:d    r1.0<1;1,0>:uw                  
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    30:w               {$1.dst}
(W)     addc (1|M0)              r6.0<1>:ud    r2.1<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r3.0<0;0>:ud      r4.5<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r16.1<0;1,0>:d    r4.14<0;1,0>:uw 
(W)     send.ugm (1|M0)          r17      r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mach (1|M0)              r9.0<1>:d     r16.1<0;1,0>:d    r4.7<0;1,0>:d   
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shl (1|M0)               r5.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r19.0<1>:ud   r5.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r16.1<0;1,0>:d    r5.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r16.1<0;1,0>:d    r5.0<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r19.1<1>:ud   r2.0<0;0>:ud      r10.0<0;0>:ud     r4.1<0>:ud       {I@3}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r21.0<1>:ud   r3.1<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r22.0<2>:f    r21.0<0;1,0>:f                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     add3 (1|M0)              r17.2<1>:ud   r7.0<0;0>:ud      r6.0<0;0>:ud      r4.3<0>:ud       {I@1}
(W)     mov (1|M0)               r22.1<2>:d    r17.2<0;1,0>:d                   {I@1}
(W)     add (1|M0)               r20.0<1>:d    r17.0<0;1,0>:d    1:w               {Compacted}
(W)     shr (1|M0)               r17.1<1>:ud   r20.0<0;1,0>:ud   2:w               {I@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.1<0;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L984                  L984                
L688:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r17.0<0;1,0>:ud   r18.0<1;1,0>:ud 
(f1.1)  goto (8|M0)                          L896                  L896                
L720:
        mov (8|M0)               r23.0<1>:d    r18.0<1;1,0>:d                  
L736:
        add (8|M0)               r8.0<1>:d     r23.0<1;1,0>:d    1:w               {Compacted,I@1}
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r3.0<1>:ud    r21.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r17.2<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r23:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    128:w               {Compacted,$4.src}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r23.0<1;1,0>:ud   r17.0<0;1,0>:ud  {I@1}
(~f1.0) goto.b (8|M0)                        L896                  L736                
L896:
        join (8|M0)                          L984                                
L912:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.1) goto (8|M0)                          L984                  L6744                
L944:
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r22     r20:1   0x0            0x02008584           {$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (8|M0)                          L984                  L6744                
L984:
        join (8|M0)                          L6744                                
L1000:
        shl (8|M0)               r24.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r2.0<1>:d     0:w                              
        add (8|M0)               r26.0<1>:d    r24.0<1;1,0>:d    268435520:d               {I@2}
        add (8|M0)               r3.0<1>:d     r24.0<1;1,0>:d    268436032:d              
        send.slm (8|M0)          null     r26     r2:1    0x0            0x02000504           {A@2,$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r2:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r6       r16     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r7.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r7.10<1>:ub   r16.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r7      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        not (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d                  
        shl (8|M0)               r27.0<1>:d    r18.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r17.1<0;1,0>:d    acc0.0<1;1,0>:d 
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.1<0;1,0>:ud   r18.0<1;1,0>:ud 
        shr (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    7:w               {I@2}
(W)     mov (1|M0)               r17.3<1>:d    r16.8<0;1,0>:ub                 
        add (8|M0)               acc0.0<1>:d   -r27.0<1;1,0>:d   255:w               {Compacted}
        and (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     384:w               {Compacted,$7.src}
        add (8|M0)               acc2.0<1>:d   r9.0<1;1,0>:d     1:w               {Compacted,I@4}
(W)     mov (1|M0)               r17.5<1>:d    0:w                              
(W)     mov (1|M0)               r17.6<1>:f    r4.6<0;1,0>:f                   
(W)     mov (2|M0)               r20.4<1>:d    0:w                               {$5.src}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0x180:uw             
(W)     mov (1|M0)               r20.6<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     shl (1|M0)               r17.4<1>:d    r17.3<0;1,0>:d    2:w               {I@7}
        shl (8|M0)               r30.0<1>:d    acc0.0<1;1,0>:d   2:w              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     384:w               {I@7}
        and (8|M0)               r25.0<1>:d    acc2.0<1;1,0>:d   3:w              
L1424:
(W)     and (1|M0)               r2.0<1>:d     r17.5<0;1,0>:d    1:w               {Compacted,I@7}
(W)     mov (1|M0)               r3.0<1>:f     0x10000040:f                              
(W)     shl (1|M0)               r19.2<1>:d    r2.0<0;1,0>:d     10:w               {Compacted,I@1}
(W)     mov (1|M0)               f1.1<1>:uw    r20.6<0;1,0>:uw                 
(W)     xor (1|M0)               r5.1<1>:d     r19.2<0;1,0>:d    1024:w               {I@2}
(W)     shl (1|M0)               r2.1<1>:d     r17.5<0;1,0>:d    3:w              
        mov (8|M0)               r7.0<1>:d     0:w                               {$9.src}
        add3 (8|M0)              r6.0<1>:d     r24.0<1;0>:d      r5.1<0;0>:d       r3.0<0>:d        {A@1}
        add3 (8|M0)              r8.0<1>:d     r26.0<1;0>:d      r5.1<0;0>:d       512:w              
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {A@2,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r8      r7:1    0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
(W)     add (1|M0)               r17.7<1>:d    -r2.1<0;1,0>:d    24:w              
(~f1.1) goto (8|M0)                          L3192                  L3192                
L1616:
(W)     or (1|M0)                r19.3<1>:d    r19.2<0;1,0>:d    268435520:d              
(f1.0)  goto (8|M0)                          L2056                  L2056                
L1648:
        mov (8|M0)               r23.0<1>:f    r18.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r19.4<1>:d    0:w                              
L1672:
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r2.0<1>:d     r23.0<1;1,0>:d    2:w               {Compacted,F@1}
        shr (8|M0)               r8.0<1>:ud    r23.0<1;1,0>:ud   30:w               {$11.src}
        addc (8|M0)              r3.0<1>:ud    r19.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r19.1<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f0.0   null<1>:f     r9.0<1;1,0>:f     r9.0<1;1,0>:f    {$13.dst}
        mov (8|M0)               r12.0<1>:f    (abs)r9.0<1;1,0>:f               {Compacted}
(~f0.0) sel (8|M0)               r28.0<1>:d    r12.0<1;1,0>:d    0:w               {F@1}
        and (8|M0)               r13.0<1>:d    r28.0<1;1,0>:d    r20.4<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r13.0<1;1,0>:d    r20.5<0;1,0>:d   {I@1}
(~f1.1) goto (8|M0)                          L1936                  L1936                
L1872:
        shr (8|M0)               r2.0<1>:ud    r28.0<1;1,0>:ud   r17.7<0;1,0>:d  
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1020:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r19.3<0;1,0>:d    acc0.0<1;1,0>:d 
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$12} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L1936:
        join (8|M0)                          L2008                                
L1952:
(W)     add (1|M0)               r19.4<1>:d    r19.4<0;1,0>:d    1:w              
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r19.4<0;1,0>:d    r25.0<1;1,0>:d   {I@2}
(~f0.0) goto.b (8|M0)                        L2008                  L1672                
L2008:
        join (8|M0)                          L2056                                
L2024:
        mov (8|M0)               r29.0<1>:d    r23.0<1;1,0>:d                   {I@4}
        goto (8|M0)                          L2056                  L2088                
L2056:
        join (8|M0)                          L2088                                
L2072:
        mov (8|M0)               r29.0<1>:d    r18.0<1;1,0>:d                  
L2088:
        join (8|M0)                          L3192                                
L2104:
(f0.1)  goto (8|M0)                          L3192                  L3192                
L2120:
        mov (8|M0)               r23.0<1>:d    r29.0<1;1,0>:d                   {I@3}
L2136:
        sync.allrd                           ($12,$14)                
        shl (8|M0)               r2.0<1>:d     r23.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r23.0<1;1,0>:ud   30:w               {$11.src}
        addc (8|M0)              r3.0<1>:ud    r19.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r19.1<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r9.0<1;1,0>:f     r9.0<1;1,0>:f    {$15.dst}
        mov (8|M0)               r12.0<1>:f    (abs)r9.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r31.0<1>:d    r12.0<1;1,0>:d    0:w               {F@1}
        and (8|M0)               r13.0<1>:d    r31.0<1;1,0>:d    r20.4<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r13.0<1;1,0>:d    r20.5<0;1,0>:d   {I@1}
(~f0.0) goto (8|M0)                          L2408                  L2408                
L2344:
        shr (8|M0)               r2.0<1>:ud    r31.0<1;1,0>:ud   r17.7<0;1,0>:d  
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1020:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r19.3<0;1,0>:d    acc0.0<1;1,0>:d 
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$0} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L2408:
        join (8|M0)                          L3192                                
L2424:
        asr (8|M0)               acc0.0<1>:d   r23.0<1;1,0>:d    31:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     r23.0<1;1,0>:d    2:w               {Compacted,$0.src}
        shr (8|M0)               r3.0<1>:ud    r23.0<1;1,0>:ud   30:w              
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        addc (8|M0)              r32.0<1>:ud   r19.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r33.0<1>:ud   acc0.0<1;0>:ud    r19.1<0;0>:ud     r8.0<1>:ud       {I@1}
        addc (8|M0)              r6.0<1>:ud    r32.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted,$10.src}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud    r33.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r9.0<1;1,0>:f     r9.0<1;1,0>:f    {$1.dst}
        mov (8|M0)               r12.0<1>:f    (abs)r9.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r34.0<1>:d    r12.0<1;1,0>:d    0:w               {F@1}
        and (8|M0)               r13.0<1>:d    r34.0<1;1,0>:d    r20.4<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r13.0<1;1,0>:d    r20.5<0;1,0>:d   {I@1}
(~f0.0) goto (8|M0)                          L2704                  L2704                
L2640:
        shr (8|M0)               r2.0<1>:ud    r34.0<1;1,0>:ud   r17.7<0;1,0>:d  
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1020:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r19.3<0;1,0>:d    acc0.0<1;1,0>:d 
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$2} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L2704:
        join (8|M0)                          L3192                                
L2720:
        addc (8|M0)              r2.0<1>:ud    r32.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted,$2.src}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r33.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r8.0<1;1,0>:f     r8.0<1;1,0>:f    {$3.dst}
        mov (8|M0)               r9.0<1>:f     (abs)r8.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r35.0<1>:d    r9.0<1;1,0>:d     0:w               {F@1}
        and (8|M0)               r10.0<1>:d    r35.0<1;1,0>:d    r20.4<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r10.0<1;1,0>:d    r20.5<0;1,0>:d   {I@1}
(~f0.0) goto (8|M0)                          L2920                  L2920                
L2856:
        shr (8|M0)               r2.0<1>:ud    r35.0<1;1,0>:ud   r17.7<0;1,0>:d  
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1020:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r19.3<0;1,0>:d    acc0.0<1;1,0>:d 
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$4} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L2920:
        join (8|M0)                          L3192                                
L2936:
        addc (8|M0)              r2.0<1>:ud    r32.0<1;1,0>:ud   0x600:ud              {AccWrEn,Compacted,$4.src}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r33.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r8.0<1;1,0>:f     r8.0<1;1,0>:f    {$5.dst}
        mov (8|M0)               r9.0<1>:f     (abs)r8.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r36.0<1>:d    r9.0<1;1,0>:d     0:w               {F@1}
        and (8|M0)               r10.0<1>:d    r36.0<1;1,0>:d    r20.4<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r10.0<1;1,0>:d    r20.5<0;1,0>:d   {I@1}
(~f0.0) goto (8|M0)                          L3136                  L3136                
L3072:
        shr (8|M0)               r2.0<1>:ud    r36.0<1;1,0>:ud   r17.7<0;1,0>:d  
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1020:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r19.3<0;1,0>:d    acc0.0<1;1,0>:d 
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$14} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L3136:
        join (8|M0)                          L3192                                
L3152:
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    512:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r23.0<1;1,0>:ud   r17.1<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L3192                  L2136                
L3192:
        join (8|M0)                          L4528                                
L3208:
        sync.allrd                           ($0,$2,$4,$12,$14)                
(W)     send.slm (1|M0)          r2       r16     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r16.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     or (1|M0)                r5.1<1>:d     r19.2<0;1,0>:d    268435520:d              
(W)     mov (8|M0)               r7.0<1>:d     0:w                               {$11.src}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r6.0<1>:d     r5.1<0;0>:d       r30.0<1;0>:d      -4:w               {I@2}
(W)     mov (1|M0)               r8.0<1>:d     0:w                              
        send.slm (8|M0)          r37      r6      null:0  0x0            0x02201500           {A@2,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
(W)     mov (8|M0)               r2.0<1>:d     0:w                              
(W)     mov (8|M0)               r42.0<1>:w    0x76543210:v                              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r42.0<1;1,0>:w    0:w               {I@1}
        add (8|M0)               r39.0<1>:d    r38.0<1;1,0>:d    r37.0<1;1,0>:d   {Compacted,$9.dst}
        mov (8|M0)               r7.0<1>:f     r39.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (4|M0)               r8.1<1>:d     r7.0<1;1,0>:d                    {F@1}
(W)     mov (2|M0)               r8.5<1>:d     r7.4<1;1,0>:d                   
(W)     mov (1|M0)               r8.7<1>:d     r7.6<0;1,0>:d                   
        mov (8|M0)               r2.0<1>:f     r7.0<1;1,0>:f                    {Compacted}
(W)     add (4|M0)               r8.1<2>:d     r8.0<2;1,0>:d     r8.1<2;1,0>:d    {I@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (4|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r2.4<1;1,0>:d    {F@1}
(W)     add (2|M0)               r8.2<4>:d     r8.2<4;1,0>:d     r8.1<4;1,0>:d    {I@2}
(W)     add (2|M0)               r5.1<1>:d     r3.0<1;1,0>:d     r3.2<1;1,0>:d    {I@2}
(W)     add (2|M0)               r8.3<4>:d     r8.3<4;1,0>:d     r8.1<4;1,0>:d    {I@2}
(W)     add (1|M0)               r41.0<1>:d    r5.1<0;1,0>:d     r5.2<0;1,0>:d    {I@2}
(W)     add (4|M0)               r8.4<1>:d     r8.3<0;1,0>:d     r8.4<1;1,0>:d    {I@2}
        mov (8|M0)               r40.0<1>:f    r8.0<1;1,0>:f                    {Compacted,I@1}
(~f0.0) goto (8|M0)                          L3696                  L3696                
L3664:
(W)     mov (1|M0)               r2.0<1>:ud    r17.4<0;1,0>:ud                 
(W)     send.slm (1|M0)          null     r2      r41:1   0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L3696:
        join (8|M0)                          L4528                                
L3712:
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.slm (1|M0)          r2       r16     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r16.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        shl (8|M0)               r44.0<1>:d    r42.0<1;1,0>:uw   2:w              
        add (8|M0)               r9.0<1>:d     r42.0<1;1,0>:uw   8:w              
        add (8|M0)               r6.0<1>:d     r44.0<1;1,0>:d    32:w               {Compacted,I@2}
        send.slm (8|M0)          r7       r44     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r8       r6      null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (lt)f1.1   r43.0<1>:ud   r42.0<1;1,0>:uw   r17.3<0;1,0>:ud 
        cmp (8|M0)    (lt)f1.1   r45.0<1>:ud   r9.0<1;1,0>:ud    r17.3<0;1,0>:ud 
(W)     mov (8|M0)               r2.0<1>:d     0:w                              
        sync.nop                             null                             {Compacted,$3.dst}
        and (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r43.0<1;1,0>:d   {I@3}
        sync.nop                             null                             {Compacted,$5.dst}
        and (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     r45.0<1;1,0>:d   {I@3}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   acc2.0<1;1,0>:d 
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (4|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r2.4<1;1,0>:d    {I@1}
(W)     add (2|M0)               r5.1<1>:d     r3.0<1;1,0>:d     r3.2<1;1,0>:d    {I@1}
(W)     add (1|M0)               r10.0<1>:d    r5.1<0;1,0>:d     r5.2<0;1,0>:d    {I@1}
        add (8|M0)               r46.0<1>:d    r40.0<1;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@1}
        add (8|M0)               r11.0<1>:d    r46.0<1;1,0>:d    r39.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.6<0;1,0>:ud   r11.0<1;1,0>:ud  {I@1}
(~f1.1) cmp (8|M0)    (ge)f1.1   null<1>:ud    r46.0<1;1,0>:ud   r17.6<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L4208                  L4208                
L4112:
        add (8|M0)               r2.0<1>:d     r46.0<1;1,0>:d    r38.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r3.0<1>:ud    0x840:uw                             
        cmp (8|M0)    (gt)f1.1   r8.0<1>:ud    r17.6<0;1,0>:ud   r2.0<1;1,0>:ud   {I@2}
        add3 (8|M0)              r6.0<1>:d     255:w                -r27.0<1;0>:d     r8.0<1>:d        {I@1}
        and (8|M0)               r8.0<1>:d     r38.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted}
        add3 (8|M0)              r7.0<1>:d     r17.6<0;0>:d      -r46.0<1;0>:d     -r8.0<1>:d       {I@1}
        send.slm (8|M0)          null     r3      r6:2    0x0            0x02001504           {A@1,$7} // wr:1+2, rd:0; store.slm.d32x2.a32
L4208:
        join (8|M0)                          L4528                                
L4224:
(W)     send.slm (1|M0)          r2       r16     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$7.src}
(W)     mov (2|M0)               r3.10<1>:ub   r16.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    0x840:uw                             
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r17.5<0;1,0>:ud   0x3:uw             
(W)     send.slm (1|M0)          r47      r6      null:0  0x0            0x02109500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x2t.a32
(W)     shl (1|M0)               r5.1<1>:d     r47.0<0;1,0>:d    r17.7<0;1,0>:d   {$15.dst}
(W)     mov (1|M0)               r19.5<1>:d    r47.1<0;1,0>:d                  
(W)     or (1|M0)                r20.5<1>:d    r20.5<0;1,0>:d    r5.1<0;1,0>:d    {I@2}
(~f1.1) goto (8|M0)                          L4528                  L4528                
L4424:
(W)     mov (1|M0)               r2.0<1>:hf    0xFF:hf                             
(W)     add (1|M0)               r17.5<1>:d    r17.5<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:w     r17.7<0;1,0>:d   {F@1}
(W)     mov (1|M0)               r17.6<1>:d    r47.1<0;1,0>:d                  
(W)     or (1|M0)                r20.4<1>:d    r20.4<0;1,0>:d    r3.0<0;1,0>:d    {I@2}
(W)     jmpi                                 L1424                                
L4528:
        join (8|M0)                          L6744                                
L4544:
(W)     mov (2|M0)               r21.4<1>:d    0:w                              
(W)     mov (1|M0)               r19.6<1>:d    0:w                              
L4576:
        add (8|M0)               r48.0<1>:d    r21.4<0;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r48.0<1;1,0>:ud   r17.1<0;1,0>:ud  {I@1}
(f1.0)  goto (8|M0)                          L4648                  L4648                
L4616:
        mov (8|M0)               r49.0<1>:d    0:w                              
        goto (8|M0)                          L4648                  L4856                
L4648:
        join (8|M0)                          L4856                                
L4664:
        sync.allrd                           ($0,$2,$4,$13,$14)                
        shl (8|M0)               r2.0<1>:d     r48.0<1;1,0>:d    2:w               {Compacted,$12.src}
        shr (8|M0)               r8.0<1>:ud    r48.0<1;1,0>:ud   30:w               {$11.src}
        sync.allrd                           ($7,$9)                
        addc (8|M0)              r3.0<1>:ud    r19.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r19.1<0;0>:ud     r8.0<1>:ud       {I@3}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f0.1   null<1>:f     r9.0<1;1,0>:f     r9.0<1;1,0>:f    {$5.dst}
        mov (8|M0)               r12.0<1>:f    (abs)r9.0<1;1,0>:f               {Compacted}
(~f0.1) sel (8|M0)               r49.0<1>:d    r12.0<1;1,0>:d    0:w               {F@1}
L4856:
        join (8|M0)                          L6360                                
L4872:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r49.0<1;1,0>:ud   r20.5<0;1,0>:ud  {I@2}
        sync.allrd                           ($0,$2,$4,$13,$14)                
(W)     mov (1|M0)               r2.0<1>:f     9.18355e-41:f                               {$12.src}
(W)     mov (1|M0)               r5.2<1>:hf    0x1:hf                             
(W)     mov (8|M0)               r8.0<1>:d     0:w                               {$11.src}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r48.0<1;1,0>:ud   r17.1<0;1,0>:ud 
(W)     mov (1|M0)               r9.0<1>:d     0:w                               {$3.src}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r49.0<1;1,0>:ud   r20.5<0;1,0>:ud 
        cmp (8|M0)    (eq)f1.1   null<1>:d     r49.0<1;1,0>:d    r20.5<0;1,0>:d  
(f1.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     0:w               {F@2}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r49.0<1;1,0>:d    r20.5<0;1,0>:d  
(W)     mov (8|M0)               r2.0<1>:d     0:w                              
(W)     shr (1|M0)               r7.0<1>:ud    r21.4<0;1,0>:ud   1:w               {$7.src}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r48.0<1;1,0>:ud   r17.1<0;1,0>:ud 
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r48.0<1;1,0>:ud   r17.1<0;1,0>:ud 
(W)     and (1|M0)               r19.7<1>:d    r7.0<0;1,0>:d     64:w               {Compacted,I@3}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r48.0<1;1,0>:ud   r17.1<0;1,0>:ud 
(W)     add (1|M0)               r22.2<1>:d    r19.7<0;1,0>:d    2120:w               {I@2}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r5.2<0;1,0>:w     0:w               {F@1}
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   acc2.0<1;1,0>:d 
(W)     mov (4|M0)               r9.1<1>:d     r8.0<1;1,0>:d                    {I@1}
(W)     mov (2|M0)               r9.5<1>:d     r8.4<1;1,0>:d                   
(W)     mov (1|M0)               r9.7<1>:d     r8.6<0;1,0>:d                   
        mov (8|M0)               r2.0<1>:f     r8.0<1;1,0>:f                    {Compacted}
(W)     add (4|M0)               r9.1<2>:d     r9.0<2;1,0>:d     r9.1<2;1,0>:d    {I@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (4|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r2.4<1;1,0>:d    {F@1}
(W)     add (2|M0)               r9.2<4>:d     r9.2<4;1,0>:d     r9.1<4;1,0>:d    {I@2}
(W)     add (2|M0)               r5.1<1>:d     r3.0<1;1,0>:d     r3.2<1;1,0>:d    {I@2}
(W)     add (2|M0)               r9.3<4>:d     r9.3<4;1,0>:d     r9.1<4;1,0>:d    {I@2}
(W)     add (1|M0)               r51.0<1>:d    r5.1<0;1,0>:d     r5.2<0;1,0>:d    {I@2}
(W)     add (4|M0)               r9.4<1>:d     r9.3<0;1,0>:d     r9.4<1;1,0>:d    {I@2}
        mov (8|M0)               r50.0<1>:f    r9.0<1;1,0>:f                    {Compacted,I@1}
(~f0.0) goto (8|M0)                          L5416                  L5416                
L5384:
(W)     add3 (1|M0)              r2.0<1>:d     r19.7<0;0>:d      r17.4<0;0>:d      2120:w              
(W)     send.slm (1|M0)          null     r2      r51:1   0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5416:
        join (8|M0)                          L6360                                
L5432:
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r2       r16     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r16.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        add3 (8|M0)              r6.0<1>:d     r19.7<0;0>:d      r44.0<1;0>:d      2120:w               {$10.src}
        add3 (8|M0)              r7.0<1>:d     r22.2<0;0>:d      r44.0<1;0>:d      32:w              
        send.slm (8|M0)          r8       r6      null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r9       r7      null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (8|M0)               r10.0<1>:d    0:w                              
(W)     mov (8|M0)               r2.0<1>:d     0:w                              
(W)     add (1|M0)               r3.2<1>:d     r19.5<0;1,0>:d    -r21.5<0;1,0>:d  {$1.src}
(W)     mov (1|M0)               r6.0<1>:hf    0x1:hf                              {$5.src}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r19.5<0;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted,$5.dst}
        and (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r43.0<1;1,0>:d  
        and (8|M0)               acc2.0<1>:d   r9.0<1;1,0>:d     r45.0<1;1,0>:d  
(W&~f1.0) sel (1|M0)             r20.2<1>:d    r3.2<0;1,0>:d     0:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   acc2.0<1;1,0>:d 
(f1.1)  sel (8|M0)               r8.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw              {F@1}
(W)     add (4|M0)               r5.1<1>:d     r2.0<1;1,0>:d     r2.4<1;1,0>:d    {I@2}
(f0.1)  sel (8|M0)               r2.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw             
(W)     add (2|M0)               r3.0<1>:d     r5.1<1;1,0>:d     r5.3<1;1,0>:d    {I@2}
(W)     add (4|M0)               r2.4<1>:d     r10.0<1;1,0>:d    r10.4<1;1,0>:d  
(W)     add (1|M0)               r11.0<1>:d    r3.0<0;1,0>:d     r3.1<0;1,0>:d    {Compacted,I@2}
(W)     add (2|M0)               r5.1<1>:d     r2.4<1;1,0>:d     r2.6<1;1,0>:d    {I@2}
        add (8|M0)               r52.0<1>:d    r50.0<1;1,0>:d    r11.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r20.1<1>:d    r5.1<0;1,0>:d     r5.2<0;1,0>:d    {I@2}
        and (8|M0)               r53.0<1>:d    r52.0<1;1,0>:d    0xFFFF:uw              {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r53.0<1;1,0>:ud   r20.2<0;1,0>:ud  {I@1}
(f1.0)  sel (8|M0)               r7.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
(f1.0)  sel (8|M0)               r9.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f0.1   null<1>:uw    r2.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
(~f0.1) goto (8|M0)                          L6200                  L6200                
L5992:
        shr (8|M0)               r2.0<1>:ud    r52.0<1;1,0>:ud   16:w              
        sel (8|M0)    (lt)f0.0   r8.0<1>:ud    r53.0<1;1,0>:ud   r20.2<0;1,0>:ud  {Compacted}
        shl (8|M0)               r9.0<1>:d     r48.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M0)              acc0.0<1>:d   r19.6<0;0>:d      r2.0<1;0>:d       r8.0<1>:d        {I@2}
        add (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     1:w               {Compacted,I@2}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@2}
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r21.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r13.0<1>:ud   acc0.0<1;0>:ud    r17.2<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r14.1<2>:ud   r13.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r14     r9:4    0x0            0x04003584           {A@1,$3} // wr:2+4, rd:0; store.ugm.d32x4.a64
L6200:
        join (8|M0)                          L6360                                
L6216:
(W)     add (1|M0)               r21.4<1>:d    r21.4<0;1,0>:d    128:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r21.4<0;1,0>:ud   r17.1<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L6360                  L6360                
L6264:
(W)     and (1|M0)               r2.1<1>:d     r20.1<0;1,0>:d    0xFFFF:uw             
(W)     shr (1|M0)               r2.0<1>:ud    r20.1<0;1,0>:ud   16:w              
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r2.1<0;1,0>:ud    r20.2<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r21.5<1>:d    r21.5<0;1,0>:d    r20.2<0;1,0>:uw 
(W)     add3 (1|M0)              r19.6<1>:d    r19.6<0;0>:d      r2.0<0;0>:d       r5.1<0>:d        {I@2}
(W)     jmpi                                 L4576                                
L6360:
        join (8|M0)                          L6744                                
L6376:
(W)     and (1|M0)               r22.3<1>:d    r20.0<0;1,0>:d    -4:w               {Compacted}
        add (8|M0)               r54.0<1>:d    r22.3<0;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r54.0<1;1,0>:ud   r17.0<0;1,0>:ud  {I@1}
(f1.0)  goto (8|M0)                          L6616                  L6616                
L6424:
(W)     shl (1|M0)               r5.1<1>:d     r4.6<0;1,0>:d     2:w              
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r8.0<1>:d     r5.1<0;0>:d       r18.0<1;0>:d      1:w               {I@1}
        sync.allrd                           ($0,$2,$4,$8,$12,$13,$14)                
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        sync.allrd                           ($7,$9)                
        addc (8|M0)              r3.0<1>:ud    r21.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r17.2<0;0>:ud     r8.0<1>:ud       {I@3}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r54:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
L6616:
        join (8|M0)                          L6744                                
L6632:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.1) goto (8|M0)                          L6744                  L6744                
L6664:
        sync.allrd                           ($0,$2,$4,$8,$13,$14)                
(W)     shl (1|M0)               r2.0<1>:d     r4.6<0;1,0>:d     2:w               {Compacted,$12.src}
(W)     add (1|M0)               r5.1<1>:d     r2.0<0;1,0>:d     r17.0<0;1,0>:d   {Compacted,I@1}
        sync.allrd                           ($7,$10)                
(W)     add3 (1|M0)              r6.0<1>:d     r5.1<0;0>:d       -r22.3<0;0>:d     1:w               {I@1}
(W)     send.ugm (1|M0)          null     r22     r6:1    0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6744:
        join (8|M0)                          L6760                                
L6760:
(W)     mov (8|M0)               r127.0<1>:f   r16.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6784:
(W)     mov (16|M0)              null<1>:ud    0x9421F268:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC031285C:ud                             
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
