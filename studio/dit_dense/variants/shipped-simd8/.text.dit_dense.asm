L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r1.7<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.7<1>:d     r3.1<0;1,0>:d     2:w               {I@3}
(~f0.0) goto (8|M0)                          L232                  L232                
L152:
        mov (8|M0)               r4.0<1>:d     0:w                              
        mov (8|M0)               r5.0<1>:d     0:w                              
        mov (8|M0)               r6.0<1>:d     0:w                              
        mov (8|M0)               r7.0<1>:d     0:w                              
        goto (8|M0)                          L232                  L1064                
L232:
        join (8|M0)                          L1064                                
L248:
(W)     shl (1|M0)               r8.0<1>:d     r3.6<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r8.2<1>:d     r2.7<0;1,0>:d     1:w               {I@7}
(W)     add (1|M0)               r8.3<1>:d     r1.6<0;1,0>:d     -1:w              
(W)     add (1|M0)               r8.5<1>:d     r2.7<0;1,0>:d     2:w              
(W)     add (1|M0)               r8.7<1>:d     r2.7<0;1,0>:d     3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r1.14<0;1,0>:uw  {Compacted,I@5}
(W)     sel (1|M0)    (lt)f0.0   r8.4<1>:ud    r8.2<0;1,0>:ud    r8.3<0;1,0>:ud   {I@4}
(W)     sel (1|M0)    (lt)f0.0   r8.6<1>:ud    r8.5<0;1,0>:ud    r8.3<0;1,0>:ud   {I@4}
(W)     mach (1|M0)              r9.0<1>:d     r8.0<0;1,0>:d     r1.7<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.7<0;1,0>:d     r1.14<0;1,0>:uw 
(W)     sel (1|M0)    (lt)f0.0   r9.1<1>:ud    r8.7<0;1,0>:ud    r8.3<0;1,0>:ud   {I@6}
(W)     mach (1|M0)              r10.0<1>:d    r2.7<0;1,0>:d     r1.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r8.4<0;1,0>:d     r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r11.0<1>:d    r8.4<0;1,0>:d     r1.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r8.6<0;1,0>:d     r1.14<0;1,0>:uw  {I@7}
(W)     mach (1|M0)              r12.0<1>:d    r8.6<0;1,0>:d     r1.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r9.1<0;1,0>:d     r1.14<0;1,0>:uw  {I@6}
(W)     mov (1|M0)               r9.2<1>:d     0:w                              
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r8.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted}
(W)     mach (1|M0)              r13.0<1>:d    r9.1<0;1,0>:d     r1.7<0;1,0>:d   
L568:
(W)     shl (1|M0)               r9.3<1>:d     r9.2<0;1,0>:d     5:w               {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r9.4<1>:d     r10.0<0;1,0>:d    r9.2<0;1,0>:d   
(W)     add (1|M0)               r9.6<1>:d     r11.0<0;1,0>:d    r9.2<0;1,0>:d   
(W)     add (1|M0)               r10.1<1>:d    r12.0<0;1,0>:d    r9.2<0;1,0>:d   
(W)     add (1|M0)               r10.3<1>:d    r13.0<0;1,0>:d    r9.2<0;1,0>:d    {I@6}
(W)     add3 (1|M0)              r18.0<1>:d    r2.2<0;0>:d       r8.1<0;0>:d       r9.3<0>:d        {I@6}
(W)     shl (1|M0)               r9.5<1>:d     r9.4<0;1,0>:d     2:w               {I@5}
(W)     send.ugm (1|M0)          r22      r18     null:0  a0.0        0x2210C500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     shl (1|M0)               r9.7<1>:d     r9.6<0;1,0>:d     2:w              
(W)     shl (1|M0)               r10.2<1>:d    r10.1<0;1,0>:d    2:w              
(W)     shl (1|M0)               r10.4<1>:d    r10.3<0;1,0>:d    2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r19.0<1>:ud   r9.5<0;1,0>:d     r2.1<0;1,0>:d    {I@5}
(W)     add (1|M0)               r21.0<1>:ud   r9.7<0;1,0>:d     r2.1<0;1,0>:d    {I@5}
(W)     add (1|M0)               r23.0<1>:ud   r10.2<0;1,0>:d    r2.1<0;1,0>:d    {I@5}
(W)     add (1|M0)               r26.0<1>:ud   r10.4<0;1,0>:d    r2.1<0;1,0>:d    {I@5}
(W)     send.ugm (1|M0)          r20      r19     null:0  a0.0        0x22108500           {ExBSO,A@4,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r21     null:0  a0.0        0x22108500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r25      r23     null:0  a0.0        0x22108500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r28      r26     null:0  a0.0        0x22108500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r9.2<1>:d     r9.2<0;1,0>:d     1:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r9.2<0;1,0>:ud    r1.7<0;1,0>:ud   {I@1}
        sync.allwr                           ($1,$2)                
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r22.0<1;0>:f      r20.0<0>:f       {Compacted,F@1}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r22.0<1;0>:f      r24.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r22.0<1;0>:f      r25.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r14.0<1>:f    r14.0<1;0>:f      r22.0<1;0>:f      r28.0<0>:f       {Compacted,$5.dst}
(f0.1)  goto.b (8|M0)                        L1000                  L568                
L1000:
        join (8|M0)                          L1064                                
L1016:
        mov (8|M0)               r4.0<1>:ud    r17.0<1;1,0>:ud                  {F@4}
        mov (8|M0)               r5.0<1>:ud    r16.0<1;1,0>:ud                  {F@3}
        mov (8|M0)               r6.0<1>:f     r15.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r7.0<1>:f     r14.0<1;1,0>:f                   {Compacted,F@2}
L1064:
        join (8|M0)                          L1080                                
L1080:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.7<0;1,0>:ud    r1.6<0;1,0>:ud  
(W)     shl (1|M0)               r10.5<1>:d    r3.6<0;1,0>:d     5:w              
(W)     add (1|M0)               r10.6<1>:d    r2.3<0;1,0>:d     r10.5<0;1,0>:d   {I@1}
(~f1.1) goto (8|M0)                          L1224                  L1224                
L1144:
(W)     mul (1|M0)               acc0.0<1>:d   r2.7<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r27.0<1>:d    r2.7<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r10.7<1>:d    r27.0<0;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r29.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r30.0<1>:d    r10.6<0;1,0>:d    r10.7<0;1,0>:d   {I@1}
(W)     send.ugm (1|M0)          null     r30     r29:1   a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L1224:
        join (8|M0)                          L1240                                
L1240:
(W)     add (1|M0)               r11.1<1>:d    r2.7<0;1,0>:d     1:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.1<0;1,0>:ud   r1.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L1368                  L1368                
L1288:
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r2.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r31.0<1>:d    r11.1<0;1,0>:d    r2.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r11.2<1>:d    r31.0<0;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r32.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r33.0<1>:d    r10.6<0;1,0>:d    r11.2<0;1,0>:d   {I@1}
(W)     send.ugm (1|M0)          null     r33     r32:1   a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L1368:
        join (8|M0)                          L1384                                
L1384:
(W)     add (1|M0)               r11.3<1>:d    r2.7<0;1,0>:d     2:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.3<0;1,0>:ud   r1.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L1512                  L1512                
L1432:
(W)     mul (1|M0)               acc0.0<1>:d   r11.3<0;1,0>:d    r2.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r34.0<1>:d    r11.3<0;1,0>:d    r2.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r11.4<1>:d    r34.0<0;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r35.0<1>:f    r6.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r36.0<1>:d    r10.6<0;1,0>:d    r11.4<0;1,0>:d   {I@1}
(W)     send.ugm (1|M0)          null     r36     r35:1   a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L1512:
        join (8|M0)                          L1528                                
L1528:
(W)     add (1|M0)               r11.5<1>:d    r2.7<0;1,0>:d     3:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r11.5<0;1,0>:ud   r1.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L1648                  L1648                
L1576:
(W)     mul (1|M0)               acc0.0<1>:d   r11.5<0;1,0>:d    r2.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r37.0<1>:d    r11.5<0;1,0>:d    r2.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r11.6<1>:d    r37.0<0;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r38.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r39.0<1>:d    r10.6<0;1,0>:d    r11.6<0;1,0>:d   {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r39     r38:1   a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L1648:
        join (8|M0)                          L1664                                
L1664:
(W)     mov (8|M0)               r127.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1688:
(W)     mov (16|M0)              null<1>:ud    0xB4985CD7:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1D92081E:ud                             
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
