L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        mov (8|M0)               r53.0<1>:w    0x76543210:v                               {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,I@3}
        mov (8|M0)               r8.0<1>:d     r53.0<1;1,0>:w                   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r1.2<0;1,0>:d     2:w              
        add (8|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.6<0;1,0>:ud    r1.10<0;1,0>:uw 
(W)     mach (1|M0)              r6.0<1>:ud    r2.6<0;1,0>:ud    r1.5<0;1,0>:ud   {AccWrEn}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r4.0<1;1,0>:ud    r3.1<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.3<1>:d     r6.0<0;1,0>:d                    {I@3}
(W)     mov (1|M0)               r3.2<1>:ud    r5.0<0;1,0>:ud                   {I@2}
(~f0.1) goto (8|M0)                          L912                  L912                
L248:
(W)     add (1|M0)               r3.4<1>:d     r1.3<0;1,0>:d     1:w              
        add (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     r3.2<0;1,0>:d    {Compacted,I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.4<0;1,0>:ud    r1.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r19.0<1>:ud   r3.4<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               a0.0<1>:ud    r1.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     5:w               {Compacted,I@5}
(W)     add (1|M0)               r3.6<1>:d     r3.2<0;1,0>:d     r18.0<0;1,0>:d   {I@2}
        mov (8|M0)               r10.0<1>:d    0:w                              
        add (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r3.6<0;1,0>:d    {I@2}
        add (8|M0)               r7.0<1>:d     r1.6<0;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        shl (8|M0)               r20.0<1>:d    acc0.0<1;1,0>:d   5:w              
        add3 (8|M0)              r11.0<1>:d    r1.6<0;0>:d       r9.0<1;0>:d       4:w              
        add3 (8|M0)              r12.0<1>:d    r1.6<0;0>:d       r9.0<1;0>:d       8:w              
        add3 (8|M0)              r13.0<1>:d    r1.6<0;0>:d       r9.0<1;0>:d       12:w              
        add3 (8|M0)              r14.0<1>:d    r1.6<0;0>:d       r9.0<1;0>:d       16:w              
        add3 (8|M0)              r15.0<1>:d    r1.6<0;0>:d       r9.0<1;0>:d       20:w              
        add3 (8|M0)              r16.0<1>:d    r1.6<0;0>:d       r9.0<1;0>:d       24:w              
        add3 (8|M0)              r17.0<1>:d    r1.6<0;0>:d       r9.0<1;0>:d       28:w              
        add (8|M0)               r21.0<1>:d    r1.6<0;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@7}
        add3 (8|M0)              r22.0<1>:d    r1.6<0;0>:d       r20.0<1;0>:d      4:w              
        add3 (8|M0)              r23.0<1>:d    r1.6<0;0>:d       r20.0<1;0>:d      8:w              
        add3 (8|M0)              r24.0<1>:d    r1.6<0;0>:d       r20.0<1;0>:d      12:w              
        add3 (8|M0)              r25.0<1>:d    r1.6<0;0>:d       r20.0<1;0>:d      16:w              
        add3 (8|M0)              r26.0<1>:d    r1.6<0;0>:d       r20.0<1;0>:d      20:w              
        add3 (8|M0)              r27.0<1>:d    r1.6<0;0>:d       r20.0<1;0>:d      24:w              
        add3 (8|M0)              r28.0<1>:d    r1.6<0;0>:d       r20.0<1;0>:d      28:w              
        send.ugm (8|M0)          null     r7      r10:1   a0.0        0x22000504           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r11     r10:1   a0.0        0x22000504           {ExBSO,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r12     r10:1   a0.0        0x22000504           {ExBSO,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r13     r10:1   a0.0        0x22000504           {ExBSO,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r14     r10:1   a0.0        0x22000504           {ExBSO,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r15     r10:1   a0.0        0x22000504           {ExBSO,A@7,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r16     r10:1   a0.0        0x22000504           {ExBSO,A@7,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r17     r10:1   a0.0        0x22000504           {ExBSO,A@7,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r21     r10:1   a0.0        0x22000504           {ExBSO,A@7,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r22     r10:1   a0.0        0x22000504           {ExBSO,A@7,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r23     r10:1   a0.0        0x22000504           {ExBSO,A@6,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r24     r10:1   a0.0        0x22000504           {ExBSO,A@5,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r25     r10:1   a0.0        0x22000504           {ExBSO,A@4,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r26     r10:1   a0.0        0x22000504           {ExBSO,A@3,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r27     r10:1   a0.0        0x22000504           {ExBSO,A@2,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r28     r10:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r3.5<1>:d     r19.0<0;1,0>:d                  
L912:
        join (8|M0)                          L928                                
L928:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r4.0<1;1,0>:ud    r1.3<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L1616                  L1616                
L960:
        add3 (8|M0)              r29.0<1>:d    r3.0<0;0>:d       r8.0<1;0>:d       1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r1.7<0;1,0>:d                    {A@1}
        mul (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   r1.8<0;1,0>:uw   {I@2}
        mach (8|M0)              r32.0<1>:ud   r29.0<1;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r35.0<1>:d    0:w                              
        mov (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r30.0<1>:f    r32.0<1;1,0>:f                   {Compacted,I@3}
        add (8|M0)               acc0.0<1>:d   r3.2<0;1,0>:d     r31.0<1;1,0>:d   {I@1}
        add (8|M0)               acc2.0<1>:d   r1.2<0;1,0>:d     acc0.0<1;1,0>:d 
        shl (8|M0)               r36.0<1>:d    acc0.0<1;1,0>:d   5:w              
        shl (8|M0)               r44.0<1>:d    acc2.0<1;1,0>:d   5:w              
        add (8|M0)               r34.0<1>:d    r1.6<0;1,0>:d     r36.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r37.0<1>:d    r1.6<0;0>:d       r36.0<1;0>:d      4:w              
        add3 (8|M0)              r38.0<1>:d    r1.6<0;0>:d       r36.0<1;0>:d      8:w              
        add3 (8|M0)              r39.0<1>:d    r1.6<0;0>:d       r36.0<1;0>:d      12:w              
        add3 (8|M0)              r40.0<1>:d    r1.6<0;0>:d       r36.0<1;0>:d      16:w              
        add3 (8|M0)              r41.0<1>:d    r1.6<0;0>:d       r36.0<1;0>:d      20:w              
        add3 (8|M0)              r42.0<1>:d    r1.6<0;0>:d       r36.0<1;0>:d      24:w              
        add3 (8|M0)              r43.0<1>:d    r1.6<0;0>:d       r36.0<1;0>:d      28:w              
        add3 (8|M0)              r45.0<1>:d    r1.6<0;0>:d       r44.0<1;0>:d      32:w               {I@7}
        add3 (8|M0)              r46.0<1>:d    r1.6<0;0>:d       r44.0<1;0>:d      36:w              
        add3 (8|M0)              r47.0<1>:d    r1.6<0;0>:d       r44.0<1;0>:d      40:w              
        add3 (8|M0)              r48.0<1>:d    r1.6<0;0>:d       r44.0<1;0>:d      44:w              
        add3 (8|M0)              r49.0<1>:d    r1.6<0;0>:d       r44.0<1;0>:d      48:w              
        add3 (8|M0)              r50.0<1>:d    r1.6<0;0>:d       r44.0<1;0>:d      52:w              
        add3 (8|M0)              r51.0<1>:d    r1.6<0;0>:d       r44.0<1;0>:d      56:w              
        add3 (8|M0)              r52.0<1>:d    r1.6<0;0>:d       r44.0<1;0>:d      60:w              
        send.ugm (8|M0)          null     r34     r35:1   a0.0        0x22000504           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r37     r35:1   a0.0        0x22000504           {ExBSO,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r38     r35:1   a0.0        0x22000504           {ExBSO,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r39     r35:1   a0.0        0x22000504           {ExBSO,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r40     r35:1   a0.0        0x22000504           {ExBSO,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r41     r35:1   a0.0        0x22000504           {ExBSO,A@7,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r42     r35:1   a0.0        0x22000504           {ExBSO,A@7,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r43     r35:1   a0.0        0x22000504           {ExBSO,A@7,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r45     r35:1   a0.0        0x22000504           {ExBSO,A@7,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r46     r35:1   a0.0        0x22000504           {ExBSO,A@7,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r47     r35:1   a0.0        0x22000504           {ExBSO,A@6,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r48     r35:1   a0.0        0x22000504           {ExBSO,A@5,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r49     r35:1   a0.0        0x22000504           {ExBSO,A@4,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r50     r35:1   a0.0        0x22000504           {ExBSO,A@3,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r51     r35:1   a0.0        0x22000504           {ExBSO,A@2,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r52     r35:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L1616:
        join (8|M0)                          L1632                                
L1632:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1656:
(W)     mov (16|M0)              null<1>:ud    0x8540C208:ud                             
(W)     mov (16|M0)              null<1>:ud    0x47125733:ud                             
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
