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
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shr (1|M0)               r3.0<1>:ud    r4.4<0;1,0>:ud    2:w               {A@1}
        mov (8|M0)               r5.0<1>:d     r1.0<1;1,0>:uw                  
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<1;1,0>:ud    r3.0<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L376                  L376                
L352:
        mov (8|M0)               r6.0<1>:f     -inf:f                               {Compacted}
        goto (8|M0)                          L376                  L704                
L376:
        join (8|M0)                          L704                                
L392:
(W)     mov (1|M0)               r3.1<1>:d     r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.2<1>:d     r4.1<0;1,0>:d                   
        mov (8|M0)               r7.0<1>:f     r5.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r8.0<1>:d     0:w                              
        mov (8|M0)               r6.0<1>:f     -inf:f                               {Compacted}
L456:
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,F@2}
        shr (8|M0)               r10.0<1>:ud   r7.0<1;1,0>:ud    28:w              
        shl (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        addc (8|M0)              r11.0<1>:ud   r9.0<1;1,0>:ud    r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r23.0<1>:ud   r7.0<1;1,0>:ud    r4.5<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r13.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M0)               r13.0<2>:d    r11.0<1;1,0>:d                  
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r23.0<1;1,0>:ud   r3.0<0;1,0>:ud   {I@3}
        send.ugm (8|M0)          r19      r13     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud  
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:d     r8.0<1;1,0>:d     0:w               {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r6.0<1;1,0>:f     r19.0<1;1,0>:f   {Compacted,F@1}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        sel (8|M0)    (ge)f0.0   r6.0<1>:f     acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
(~f0.1) goto (8|M0)                          L704                  L704                
L672:
        mov (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d                  
(W)     jmpi                                 L456                                
L704:
        join (8|M0)                          L720                                
L720:
(W)     and (1|M0)               r3.3<1>:d     r4.4<0;1,0>:d     -4:w              
        addc (8|M0)              r24.0<1>:ud   r3.3<0;1,0>:ud    r5.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r24.0<1;1,0>:ud   r4.4<0;1,0>:ud   {I@1}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r25.0<1;1,0>:d    0:w               {I@1}
(~f1.0) goto (8|M0)                          L912                  L912                
L800:
        shl (8|M0)               r26.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r27.0<1>:ud   r24.0<1;1,0>:ud   30:w              
        shl (8|M0)               r28.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r29.0<1>:ud   r26.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r28.0<1>:d    r28.0<1;1,0>:d    r27.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r30.1<2>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r4.1<0>:ud       {I@1}
        mov (8|M0)               r30.0<2>:d    r29.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        sel (8|M0)    (ge)f0.0   r6.0<1>:f     r6.0<1;1,0>:f     r32.0<1;1,0>:f   {Compacted,$3.dst}
L912:
        join (8|M0)                          L928                                
L928:
        mov (8|M0)               r33.0<1>:d    r1.0<1;1,0>:uw                  
        shl (8|M0)               r35.0<1>:d    r33.0<1;1,0>:d    2:w               {Compacted,I@1}
        send.slm (8|M0)          null     r35     r6:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r36      r2      null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r37.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r37.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r36.0<1;1,0>:ud                  {$5.dst}
(W)     send.gtwy (1|M0)         null     r37     null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shr (1|M0)               r3.4<1>:ud    r4.5<0;1,0>:ud    1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r3.4<0;1,0>:d     0:w               {I@1}
(f1.1)  goto (8|M0)                          L1392                  L1392                
L1104:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.4<0;1,0>:ud    r33.0<1;1,0>:ud 
(~f1.0) goto (8|M0)                          L1240                  L1240                
L1136:
        add (8|M0)               acc0.0<1>:d   r3.4<0;1,0>:d     r33.0<1;1,0>:d  
        send.slm (8|M0)          r38      r35     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r39.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.slm (8|M0)          r40      r39     null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$7.src}
        sel (8|M0)    (ge)f0.0   r41.0<1>:f    r38.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,$9.dst}
        send.slm (8|M0)          null     r35     r41:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
L1240:
        join (8|M0)                          L1392                                
L1256:
(W)     send.slm (1|M0)          r42      r2      null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r43.2<1>:f    0.0:f                               {Compacted,$8.src}
(W)     mov (2|M0)               r43.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r42.0<1;1,0>:ud                  {$11.dst}
(W)     send.gtwy (1|M0)         null     r43     null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shr (1|M0)               r3.4<1>:ud    r3.4<0;1,0>:ud    1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r3.4<0;1,0>:d     0:w               {I@1}
(~f0.1) goto.b (8|M0)                        L1392                  L1104                
L1392:
        join (8|M0)                          L1408                                
L1408:
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.0) goto (8|M0)                          L1504                  L1504                
L1440:
(W)     mov (1|M0)               r45.0<1>:ud   0x0:uw                             
(W)     mov (2|M0)               r46.0<1>:ud   r4.2<1;1,0>:ud                  
(W)     send.slm (1|M0)          r44      r45     null:0  0x0            0x02108500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.ugm (1|M0)          null     r46     r44:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1504:
        join (8|M0)                          L1520                                
L1520:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1544:
(W)     mov (16|M0)              null<1>:ud    0xAB5D64CB:ud                             
(W)     mov (16|M0)              null<1>:ud    0x31D85CCF:ud                             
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
