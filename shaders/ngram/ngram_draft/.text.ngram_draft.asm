L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@2}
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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (2|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(W)     send.ugm (1|M0)          r3       r5      null:0  0x0            0x0210A580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x3t.a64
(~f0.0) goto (8|M0)                          L376                  L376                
L336:
(W)     mov (1|M0)               r6.0<1>:f     2.524355e-29:f                               {Compacted}
(W)     mov (1|M0)               r7.0<1>:d     0:w                              
(W)     send.slm (1|M0)          null     r6      r7:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L376:
        join (8|M0)                          L392                                
L392:
(W)     send.slm (1|M0)          r8       r2      null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r9.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r9.10<1>:ub   r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                   {$3.dst}
(W)     send.gtwy (1|M0)         null     r9      null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r3.3<1>:d     r3.1<0;1,0>:d     1:w               {$1.dst}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    r3.3<0;1,0>:ud   {I@1}
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r3.1<0;1,0>:d     0:w              
(f0.1)  goto (8|M0)                          L1344                  L1344                
L544:
        mov (8|M0)               r12.0<1>:d    r1.0<1;1,0>:uw                  
        add (8|M0)               r10.0<1>:d    r3.1<0;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   r3.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L1344                  L1344                
L600:
        add3 (8|M0)              r11.0<1>:d    r3.1<0;0>:d       r12.0<1;0>:d      -1:w              
(W)     mov (1|M0)               r3.4<1>:d     r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.5<1>:d     r4.1<0;1,0>:d                   
L648:
        mov (8|M0)               r13.0<1>:d    0:w                              
(W)     mov (1|M0)               r3.6<1>:d     0:w                              
L680:
        cmp (8|M0)    (ne)f0.1   null<1>:d     r13.0<1;1,0>:d    0:w               {I@2}
(~f0.1) goto (8|M0)                          L744                  L744                
L712:
        mov (8|M0)               r14.0<1>:d    -1:w                              
        goto (8|M0)                          L744                  L1008                
L744:
        join (8|M0)                          L1008                                
L760:
        add (8|M0)               r16.0<1>:d    r11.0<1;1,0>:d    -r3.6<0;1,0>:d   {Compacted,I@6}
(W)     not (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d                   
        shl (8|M0)               r15.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r4.6<1>:d     r3.0<0;1,0>:d     r3.7<0;1,0>:d    {I@2}
        addc (8|M0)              r17.0<1>:ud   r15.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r4.7<1>:d     r4.6<0;1,0>:d     2:w               {I@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r4.7<0;1,0>:ud    r3.4<0;1,0>:ud   {AccWrEn,I@2}
        shr (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   30:w              
(W)     shr (1|M0)               r5.2<1>:ud    r4.6<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r24.0<2>:f    r21.0<0;1,0>:f                   {Compacted,I@4}
        add3 (8|M0)              r18.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r3.5<0>:ud       {I@3}
(W)     add3 (1|M0)              r24.1<2>:ud   r23.0<0;0>:ud     r5.2<0;0>:ud      r3.5<0>:ud       {I@2}
        mov (8|M0)               r18.0<2>:d    r17.0<1;1,0>:d                  
(W)     send.ugm (1|M0)          r25      r24     null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04100580           {A@1,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$7.dst}
        cmp (8|M0)    (ne)f1.1   r14.0<1>:d    r20.0<1;1,0>:d    r25.0<0;1,0>:d   {$6.dst}
L1008:
        join (8|M0)                          L1120                                
L1024:
(W)     add (1|M0)               r3.6<1>:d     r3.6<0;1,0>:d     1:w              
        cmp (8|M0)    (ne)f0.1   null<1>:d     r14.0<1;1,0>:d    0:w               {I@3}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.6<0;1,0>:ud    r3.1<0;1,0>:ud   {I@2}
(~f1.1) goto (8|M0)                          L1120                  L1120                
L1088:
        cmp (8|M0)    (ne)f1.0   r13.0<1>:d    r14.0<1;1,0>:d    0:w              
(W)     jmpi                                 L680                                
L1120:
        join (8|M0)                          L1344                                
L1136:
(f0.1)  goto (8|M0)                          L1264                  L1264                
L1152:
(W)     mov (8|M0)               r29.0<1>:ud   0x0:uw                             
        mov (8|M0)               r29.0<1>:f    r10.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (1|M0)               r27.0<1>:f    2.524355e-29:f                               {Compacted,$5.src}
(W)     sel (4|M0)    (ge)f0.0   r5.3<1>:ud    r29.0<1;1,0>:ud   r29.4<1;1,0>:ud  {F@2}
(W)     mov (1|M0)               r26.0<1>:f    2.524355e-29:f                               {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
(W)     sel (2|M0)    (ge)f0.0   r6.1<1>:ud    r5.3<1;1,0>:ud    r5.5<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.0<1>:ud   r6.1<0;1,0>:ud    r6.2<0;1,0>:ud   {I@1}
(W)     send.slm (1|M0)          null     r27     r28:1   0x0            0x02000511           {A@1,$5} // wr:1+1, rd:0; atomic_umax.slm.d32.a32
L1264:
        join (8|M0)                          L1344                                
L1280:
        add (8|M0)               r10.0<1>:d    r11.0<1;1,0>:d    129:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   r3.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L1344                  L1344                
L1320:
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    128:w               {Compacted}
(W)     jmpi                                 L648                                
L1344:
        join (8|M0)                          L1360                                
L1360:
(W)     send.slm (1|M0)          r30      r2      null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r31.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r31.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r30.0<1;1,0>:ud                  {$8.dst}
(W)     send.gtwy (1|M0)         null     r31     null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L2536                  L2536                
L1464:
(W)     mov (1|M0)               r32.0<1>:f    2.524355e-29:f                               {Compacted}
(W)     send.slm (1|M0)          r34      r32     null:0  0x0            0x02108500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r34.0<0;1,0>:d    0:w               {$10.dst}
(~f0.1) goto (8|M0)                          L1552                  L1552                
L1520:
(W)     mov (2|M0)               r24.4<1>:d    0:w                              
        goto (8|M0)                          L1552                  L2440                
L1552:
        join (8|M0)                          L2440                                
L1568:
(W)     add (1|M0)               r5.7<1>:d     r34.0<0;1,0>:d    -1:w               {Compacted}
(W)     add (1|M0)               r6.3<1>:d     r3.0<0;1,0>:d     -r34.0<0;1,0>:d  {Compacted,$2.src}
(W)     mov (1|M0)               r6.5<1>:d     r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r6.6<1>:d     r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r24.5<1>:d    0:w                              
(W)     sel (1|M0)    (lt)f0.0   r6.4<1>:ud    r5.7<0;1,0>:ud    0x3F:uw              {I@5}
(W)     sel (1|M0)    (lt)f0.0   r24.4<1>:ud   r3.2<0;1,0>:ud    r6.3<0;1,0>:ud   {I@5}
L1664:
(W)     add3 (1|M0)              r6.7<1>:d     r34.0<0;0>:d      -r24.5<0;0>:d     -1:w               {I@3}
(W)     not (1|M0)               r7.2<1>:d     r24.5<0;1,0>:d                  
(W)     shl (1|M0)               r7.1<1>:d     r6.7<0;1,0>:d     2:w               {I@2}
(W)     add (1|M0)               r7.3<1>:d     r3.0<0;1,0>:d     r7.2<0;1,0>:d    {I@2}
(W)     addc (1|M0)              r33.0<1>:ud   r7.1<0;1,0>:ud    r6.5<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r7.4<1>:d     r7.3<0;1,0>:d     2:w               {I@2}
(W)     mov (1|M0)               r35.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r38.0<1>:ud   r7.4<0;1,0>:ud    r6.5<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r21.1<1>:ud   r6.7<0;1,0>:ud    30:w              
(W)     shr (1|M0)               r21.2<1>:ud   r7.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r36.0<2>:f    r33.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r40.0<2>:f    r38.0<0;1,0>:f                   {Compacted,I@4}
(W)     add3 (1|M0)              r36.1<2>:ud   r35.0<0;0>:ud     r21.1<0;0>:ud     r6.6<0>:ud       {I@3}
(W)     add3 (1|M0)              r40.1<2>:ud   r39.0<0;0>:ud     r21.2<0;0>:ud     r6.6<0>:ud       {I@2}
(W)     send.ugm (1|M0)          r37      r36     null:0  0x0            0x02108580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r41      r40     null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$12.dst}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r37.0<0;1,0>:d    r41.0<0;1,0>:d   {$11.dst}
(~f0.0) goto (8|M0)                          L2056                  L2056                
L1944:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r24.5<0;1,0>:ud   r6.4<0;1,0>:ud  
(f1.1)  goto (8|M0)                          L2008                  L2008                
L1976:
(W)     add (1|M0)               r24.5<1>:d    r6.4<0;1,0>:d     1:w              
        goto (8|M0)                          L2008                  L2056                
L2008:
        join (8|M0)                          L2056                                
L2024:
(W)     add (1|M0)               r24.5<1>:d    r24.5<0;1,0>:d    1:w               {I@3}
(W)     jmpi                                 L1664                                
L2056:
        join (8|M0)                          L2440                                
L2072:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r24.4<0;1,0>:d    0:w              
(f1.0)  goto (8|M0)                          L2440                  L2440                
L2104:
(W)     mov (1|M0)               r7.5<1>:d     r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r7.6<1>:d     r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r7.7<1>:d     0:w                              
L2152:
(W)     add (1|M0)               r21.3<1>:d    r34.0<0;1,0>:d    r7.7<0;1,0>:d    {I@1}
(W)     add (1|M0)               r21.6<1>:d    r7.7<0;1,0>:d     2:w              
(W)     shl (1|M0)               r21.4<1>:d    r21.3<0;1,0>:d    2:w               {I@2}
(W)     shr (1|M0)               r21.5<1>:ud   r21.3<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r42.0<1>:ud   r21.4<0;1,0>:ud   r6.5<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r21.7<1>:d    r21.6<0;1,0>:d    2:w              
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r44.0<2>:f    r42.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r44.1<2>:ud   r43.0<0;0>:ud     r21.5<0;0>:ud     r6.6<0>:ud       {I@1}
(W)     add (1|M0)               r7.7<1>:d     r7.7<0;1,0>:d     1:w              
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.ugm (1|M0)          r46      r44     null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     addc (1|M0)              r45.0<1>:ud   r21.7<0;1,0>:ud   r7.5<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r24.2<1>:ud   r21.6<0;1,0>:ud   30:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.7<0;1,0>:ud    r24.4<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r47.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r48.0<2>:f    r45.0<0;1,0>:f                   {Compacted,I@4}
(W)     add3 (1|M0)              r48.1<2>:ud   r47.0<0;0>:ud     r24.2<0;0>:ud     r7.6<0>:ud       {I@1}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     send.ugm (1|M0)          null     r48     r46:1   0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(f0.1)  goto.b (8|M0)                        L2440                  L2152                
L2440:
        join (8|M0)                          L2536                                
L2456:
(W)     mov (1|M0)               r23.1<1>:d    r24.4<0;1,0>:d                  
(W)     mov (1|M0)               r23.2<1>:d    r24.5<0;1,0>:d                  
(W)     mov (2|M0)               r49.0<1>:ud   r4.2<1;1,0>:ud                  
(W)     mov (2|M0)               r50.0<1>:d    r23.1<1;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r49     r50:1   0x0            0x02009584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L2536:
        join (8|M0)                          L2552                                
L2552:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2576:
(W)     mov (16|M0)              null<1>:ud    0x1A5C9616:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB004BE3F:ud                             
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
