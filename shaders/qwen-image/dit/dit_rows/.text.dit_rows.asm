L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r27.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw              {A@1}
        mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r27.1<0;1,0>:ud   r1.14<0;1,0>:uw  {I@4}
        mov (8|M0)               r29.0<1>:d    r3.0<1;1,0>:w                    {I@2}
(W)     mach (1|M0)              r31.0<1>:ud   r27.1<0;1,0>:ud   r1.7<0;1,0>:ud  
(f0.1)  goto (8|M0)                          L248                  L248                
L208:
(W)     mov (1|M0)               r31.1<1>:ud   0x0:ud                             
(W)     mov (1|M0)               r31.2<1>:f    1.0:f                               {Compacted}
        goto (8|M0)                          L248                  L1568                
L248:
        join (8|M0)                          L1568                                
L264:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L320                  L320                
L296:
(W)     mov (1|M0)               r31.1<1>:f    0.0:f                               {Compacted,I@5}
        goto (8|M0)                          L320                  L928                
L320:
        join (8|M0)                          L928                                
L336:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r1.7<0;1,0>:ud    r29.0<1;1,0>:ud 
(f1.1)  goto (8|M0)                          L392                  L392                
L368:
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L392                  L592                
L392:
        join (8|M0)                          L592                                
L408:
        mov (8|M0)               r33.0<1>:d    r29.0<1;1,0>:d                  
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
L432:
        add (8|M0)               acc0.0<1>:d   r33.0<1;1,0>:d    r31.0<0;1,0>:d   {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r34.0<1>:d    r33.0<1;1,0>:d    8:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r2.2<0;1,0>:d    {Compacted,I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r34.0<1;1,0>:ud   r1.7<0;1,0>:ud   {I@2}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r32.0<1>:f    r32.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(~f1.0) goto (8|M0)                          L592                  L592                
L560:
        mov (8|M0)               r33.0<1>:d    r34.0<1;1,0>:d                  
(W)     jmpi                                 L432                                
L592:
        join (8|M0)                          L928                                
L608:
(W)     mov (1|M0)               r6.0<1>:f     r1.7<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r6.2<1>:ud    0x4F800000:ud                             
(W)     and (1|M0)    (eq)f1.0   r6.1<1>:d     r6.0<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f1.1   null<1>:d     r6.0<0;1,0>:d     8388607:d              
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r32.0<1;1,0>:ud                 
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r6.1<0;1,0>:ud    0x64000000:ud              {I@4}
(W&f1.0) sel (1|M0)              r7.0<1>:f     r6.2<0;1,0>:f     1.0:f              
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@2}
(W&~f1.1) cmp (1|M0)  (eq)f1.1   null<1>:d     r6.1<0;1,0>:d     0:w              
(W&~f0.0) sel (1|M0)             r8.0<1>:f     r7.0<0;1,0>:f     0x2F800000:f               {F@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
(W)     mul (1|M0)               r8.1<1>:f     r6.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r8.1<0;1,0>:f                    {@3,$2}
(W)     add (1|M0)               r2.7<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               r3.0<1>:f     r9.0<0;1,0>:f     r2.7<0;1,0>:f    {Compacted,F@1}
(W&f1.0) cmp (1|M0)   (eq)f1.0   null<1>:f     r2.7<0;1,0>:f     r6.0<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W&~f1.0) sel (1|M0)             r31.1<1>:f    r4.0<0;1,0>:f     1.0:f               {F@1}
L928:
        join (8|M0)                          L1568                                
L944:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r1.7<0;1,0>:ud    r29.0<1;1,0>:ud 
(f1.1)  goto (8|M0)                          L1000                  L1000                
L976:
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1000                  L1200                
L1000:
        join (8|M0)                          L1200                                
L1016:
        mov (8|M0)               r35.0<1>:d    r29.0<1;1,0>:d                  
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
L1040:
        add (8|M0)               acc0.0<1>:d   r35.0<1;1,0>:d    r31.0<0;1,0>:d   {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r36.0<1>:d    r35.0<1;1,0>:d    8:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r2.2<0;1,0>:d    {Compacted,I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r36.0<1;1,0>:ud   r1.7<0;1,0>:ud   {A@2}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r5.0<1>:f     r4.0<1;1,0>:f     -r31.1<0;1,0>:f  {Compacted,$3.dst}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r5.0<1;0>:f       r5.0<1>:f        {Compacted,F@1}
(~f1.0) goto (8|M0)                          L1200                  L1200                
L1168:
        mov (8|M0)               r35.0<1>:d    r36.0<1;1,0>:d                  
(W)     jmpi                                 L1040                                
L1200:
        join (8|M0)                          L1568                                
L1216:
(W)     mov (1|M0)               r6.0<1>:f     r1.7<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r6.2<1>:ud    0x4F800000:ud                             
(W)     and (1|M0)    (eq)f0.0   r6.1<1>:d     r6.0<0;1,0>:d     2139095040:d               {F@1}
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r42.0<1;1,0>:ud                 
(W&f0.0) sel (1|M0)              r7.0<1>:f     r6.2<0;1,0>:f     1.0:f               {I@4}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r6.1<0;1,0>:ud    0x64000000:ud              {A@1}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W&~f0.0) sel (1|M0)             r8.0<1>:f     r7.0<0;1,0>:f     0x2F800000:f              
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     8388607:d               {F@1}
(W)     mul (1|M0)               r8.1<1>:f     r6.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f   
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W&~f0.0) cmp (1|M0)  (eq)f0.0   null<1>:d     r6.1<0;1,0>:d     0:w              
(W)     math.inv (1|M0)          r9.0<1>:f     r8.1<0;1,0>:f                    {@3,$4}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r2.7<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mul (1|M0)               r3.0<1>:f     r9.0<0;1,0>:f     r2.7<0;1,0>:f    {Compacted,F@1}
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r2.7<0;1,0>:f     r6.0<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W&~f1.1) sel (1|M0)             r5.0<1>:f     r4.0<0;1,0>:f     1.0:f               {F@1}
(W)     add (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     1e-06:f               {F@1}
(W)     math.rsqt (1|M0)         r31.2<1>:f    r10.0<0;1,0>:f                   {@1,$5}
L1568:
        join (8|M0)                          L1584                                
L1584:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r1.7<0;1,0>:ud    r29.0<1;1,0>:ud 
(~f1.1) goto (8|M0)                          L15224                  L15224                
L1616:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r2.0<0;1,0>:d     5:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     5:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r2.0<0;1,0>:d     7:w              
(W)     shr (1|M0)               r31.4<1>:ud   r1.7<0;1,0>:ud    1:w              
(W)     mov (1|M0)               r40.14<1>:uw  f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<0;1,0>:d     7:w              
(W)     mov (1|M0)               r40.13<1>:uw  f1.0<0;1,0>:uw                  
(W)     mov (1|M0)               r40.12<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r2.0<0;1,0>:d     3:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     4:w              
(W)     mov (1|M0)               r40.11<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<0;1,0>:d     2:w              
(W)     shl (1|M0)               r31.3<1>:d    r2.1<0;1,0>:d     2:w              
(W)     mov (1|M0)               r31.6<1>:ud   0xB5BFBE8E:ud                             
(W)     mov (1|M0)               r31.7<1>:ud   0xBF317200:ud                             
(W)     mov (1|M0)               r37.0<1>:ud   0x3F800000:ud                             
(W)     mov (1|M0)               r38.0<1>:ud   0x3F000000:ud                             
(W)     mov (1|M0)               r37.1<1>:f    0x3D2AAAAB:f                              
(W)     mov (1|M0)               r37.2<1>:f    0xBAB60B60:f                              
(W)     mov (1|M0)               r37.3<1>:f    2.48006e-05:f                              
(W)     mov (1|M0)               r37.4<1>:f    0xB492923A:f                              
(W)     mov (1|M0)               r37.5<1>:f    0xAD47D74E:f                              
(W)     mov (1|M0)               r37.6<1>:f    0x310F74F6:f                              
(W)     mov (1|M0)               r38.1<1>:d    -2147483648:d                              
(W)     mov (1|M0)               r37.7<1>:f    0x3E2AAAAB:f                              
(W)     mov (1|M0)               r38.2<1>:f    8.333332e-03:f                              
(W)     mov (1|M0)               r38.3<1>:f    0xB95009D4:f                              
(W)     mov (1|M0)               r38.4<1>:f    2.725e-06:f                              
(W)     mov (1|M0)               r40.0<1>:f    1.589691e-10:f                              
(W)     mov (1|M0)               r38.5<1>:f    -2.505076e-08:f                              
(W)     mov (1|M0)               r38.6<1>:f    0x3FC90FDA:f                              
(W)     mov (1|M0)               r38.7<1>:f    0x33A22168:f                              
(W)     mov (1|M0)               r39.0<1>:d    31:w                              
(W)     mov (1|M0)               r39.1<1>:d    8388607:d                              
(W)     mov (1|M0)               r40.1<1>:d    8388608:d                              
(W)     mov (1|M0)               r39.2<1>:f    -1.666666e-01:f                              
(W)     mov (1|M0)               r39.3<1>:f    0x3C08876A:f                              
(W)     mov (1|M0)               r39.4<1>:f    0x362EDEF8:f                              
(W)     mov (1|M0)               r39.5<1>:f    0xB94FB7FF:f                              
(W)     mov (1|M0)               r39.6<1>:f    -5.126688e-12:f                              
(W)     mov (1|M0)               r39.7<1>:f    0xB4222000:f                              
(W)     mov (1|M0)               r40.2<1>:f    -9.675026e-04:f                              
(W)     mov (1|M0)               r43.0<1>:f    -3.140625e+00:f                              
(W)     mov (1|M0)               r43.1<1>:f    0x3EA2F983:f                              
(W)     mov (1|M0)               r40.3<1>:f    0x4B400000:f                               {Compacted}
(W)     mov (1|M0)               r31.5<1>:f    r31.4<0;1,0>:ud                  {$5.dst}
(W)     mov (1|M0)               r40.10<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r40.9<1>:uw   f0.0<0;1,0>:uw                  
(W)     mov (1|M0)               r40.8<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r31.4<0;1,0>:d    0:w              
L2384:
(f0.1)  goto (8|M0)                          L14904                  L14904                
L2400:
(W)     mov (1|M0)               f1.0<1>:uw    r40.14<0;1,0>:uw                
(f1.0)  goto (8|M0)                          L3232                  L3232                
L2432:
(W)     mov (1|M0)               f1.1<1>:uw    r40.13<0;1,0>:uw                
(f1.1)  goto (8|M0)                          L2960                  L2960                
L2464:
(W)     mov (1|M0)               f1.0<1>:uw    r40.12<0;1,0>:uw                
(f1.0)  goto (8|M0)                          L2736                  L2736                
L2496:
(W)     mov (1|M0)               f1.1<1>:uw    r40.11<0;1,0>:uw                
(~f1.1) goto (8|M0)                          L2736                  L7568                
L2528:
        add (8|M0)               acc0.0<1>:d   r29.0<1;1,0>:d    r31.0<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($7,$9,$11,$12)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$13.src}
(W)     mul (8|M0)               acc0.0<1>:d   r29.0<1;1,0>:d    r1.12<0;1,0>:uw  {Compacted}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r2.2<0;1,0>:d    {Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
        mach (8|M0)              r5.0<1>:d     r29.0<1;1,0>:d    r1.6<0;1,0>:d    {Compacted,$6.src}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:d   r27.1<0;1,0>:d    r5.0<1;1,0>:d    {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     r2.3<0;1,0>:d    {Compacted,I@1}
        sync.nop                             null                             {Compacted,$14.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L2736                  L15168                
L2736:
        join (8|M0)                          L2960                                
L2752:
(W)     mul (8|M0)               acc0.0<1>:d   r29.0<1;1,0>:d    r1.12<0;1,0>:uw  {Compacted}
        sync.allrd                           ($7,$9,$11,$12)                
        mach (8|M0)              r3.0<1>:d     r29.0<1;1,0>:d    r1.6<0;1,0>:d    {Compacted,$13.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r27.1<0;1,0>:d    r3.0<1;1,0>:d    {I@2}
        add (8|M0)               acc2.0<1>:d   r29.0<1;1,0>:d    r31.0<0;1,0>:d  
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r5.0<1>:d     acc2.0<1;1,0>:d   2:w               {$6.src}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r2.2<0;1,0>:d    {Compacted,I@2}
        add (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     r2.3<0;1,0>:d    {Compacted,I@2}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@2,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L2960                  L15168                
L2960:
        join (8|M0)                          L3232                                
L2976:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r29.0<1;1,0>:d    r31.0<0;1,0>:d  
        sync.allrd                           ($8,$11)                
(W)     mov (1|M0)               r4.0<1>:ud    r31.3<0;1,0>:d                   {$6.src}
        sync.allrd                           ($7,$9,$12)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$13.src}
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.ugm (1|M0)          r8       r4      null:0  a0.0        0x22108500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     r2.2<0;1,0>:d    {Compacted,I@2}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r2.3<0;1,0>:d    {Compacted}
        send.ugm (8|M0)          r6       r5      null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r9       r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($1,$2)                
        mad (8|M0)               r7.0<1>:f     r9.0<1;0>:f       r6.0<1;0>:f       r8.0<0>:f        {Compacted,$0.dst}
        send.ugm (8|M0)          null     r3      r7:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L3232                  L15168                
L3232:
        join (8|M0)                          L7568                                
L3248:
(W)     mov (1|M0)               f1.0<1>:uw    r40.10<0;1,0>:uw                
(f1.0)  goto (8|M0)                          L7520                  L7520                
L3280:
(W)     mov (1|M0)               f1.1<1>:uw    r40.9<0;1,0>:uw                 
(f1.1)  goto (8|M0)                          L5408                  L5408                
L3312:
        add (8|M0)               acc0.0<1>:d   r29.0<1;1,0>:d    r31.0<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r41.0<1>:d    acc0.0<1;1,0>:d   2:w              
        sync.allrd                           ($6,$8,$11)                
        add (8|M0)               r4.0<1>:d     r41.0<1;1,0>:d    r2.2<0;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r6       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     0.044715:f               {$3.dst}
        mul (8|M0)               acc1.0<1>:f   r6.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r37.0<0;0>:f      acc0.0<1;0>:f     r6.0<1>:f        {Compacted,$13.src}
        mul (8|M0)               r44.0<1>:f    r6.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r45.0<1>:f    acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f1.0   null<1>:f     r45.0<1;1,0>:f    r45.0<1;1,0>:f   {F@1}
(f1.0)  goto (8|M0)                          L3520                  L3520                
L3488:
        mov (8|M0)               r45.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L3520                  L5296                
L3520:
        join (8|M0)                          L5296                                
L3536:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r45.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L5296                  L5296                
L3568:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r45.0<1;1,0>:f  0x3EACB527:f            {I@4}
(f1.0)  goto (8|M0)                          L4408                  L4408                
L3600:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r45.0<1;1,0>:f  0x41987E0C:f            {I@2}
(f1.1)  goto (8|M0)                          L3696                  L3696                
L3632:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r45.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r2.7<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r45.0<1>:f    r2.7<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L3696                  L5296                
L3696:
        join (8|M0)                          L4408                                
L3712:
        mul (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r2.7<1>:ud    0x4F800000:ud                             
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0.5:f               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.7<0>:f      
        add (8|M0)               r4.0<1>:f     acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r5.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r31.6<0>:f      
        sync.nop                             null                             {Compacted,$7.src}
        math.exp (8|M0)          r6.0<1>:f     r4.0<1;1,0>:f                    {@2,$4}
        mul (8|M0)               acc1.0<1>:f   r5.0<1;1,0>:f     0x39506967:f               {F@1}
        mul (8|M0)               acc2.0<1>:f   r5.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0x3AB743CE:f              
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r3.0<1>:uw    0x1:uw                              {$12.src}
        mul (8|M0)               acc1.0<1>:f   r5.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   8.333452e-03:f              
        mul (8|M0)               acc1.0<1>:f   r5.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0x3D2AA9C1:f              
        mul (8|M0)               acc1.0<1>:f   r5.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0x3E2AAAAA:f              
        mul (8|M0)               acc1.0<1>:f   r5.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   0.5:f               {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r5.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
(f1.0)  mov (8|M0)               r6.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r6.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r11.0<1>:f    r6.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r7.0<1>:d     r11.0<1;1,0>:d    2139095040:d               {F@2}
(f1.0)  sel (8|M0)               r5.0<1>:f     r2.7<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r7.0<1;1,0>:ud    0x64000000:ud              {A@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r7.0<1;1,0>:d     0:w              
(f1.0)  mov (8|M0)               r5.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r11.0<1;1,0>:d    8388607:d              
(f1.1)  sel (8|M0)               r6.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r11.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw              {$10.src}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$5}
        or (8|M0)     (ne)f1.1   null<1>:uw    r6.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {I@1}
(~f1.0) sel (8|M0)               r45.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L4408                  L5296                
L4408:
        join (8|M0)                          L5296                                
L4424:
        mul (8|M0)               acc0.0<1>:f   (abs)r45.0<1;1,0>:f  1.442695e+00:f            {F@1}
        mul (8|M0)               acc1.0<1>:f   r45.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0.5:f               {Compacted}
        mul (8|M0)               r4.0<1>:f     r45.0<1;1,0>:f    acc1.0<1;1,0>:f 
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        sync.allrd                           ($7,$9,$12)                
        mul (8|M0)               r3.0<1>:f     acc1.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc3.0<1>:f   (abs)r45.0<1;0>:f  acc0.0<1;0>:f    r31.7<0>:f      
        cmp (8|M0)    (ge)f1.1   null<1>:f     r45.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r31.6<0>:f      
        cmp (8|M0)    (le)f1.0   null<1>:f     r45.0<1;1,0>:f    0.0:f              
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   0x39506967:f              
        mul (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     0x3E2AAAAB:f              
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   0x3AB743CE:f              
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     8.333334e-03:f               {F@7}
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@2}
(W)     mov (1|M0)               r2.7<1>:ud    0xC0000000:ud                             
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   8.333452e-03:f              
        add (8|M0)               acc2.0<1>:f   r4.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@2}
(f1.0)  sel (8|M0)               r11.0<1>:f    r2.7<0;1,0>:f     2.0:f               {I@1}
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   0x3D2AA9C1:f              
        add (8|M0)               r5.0<1>:f     r45.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@2}
(f1.1)  sel (8|M0)               acc2.0<1>:f   r2.7<0;1,0>:f     2.0:f              
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   0x3E2AAAAA:f              
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@2}
        add (8|M0)               r4.0<1>:f     acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   0.5:f               {Compacted}
        math.exp (8|M0)          r6.0<1>:f     r4.0<1;1,0>:f                    {@2,$14}
        mul (8|M0)               r9.0<1>:f     acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        mul (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r2.14<1>:uw   0x1:uw                             
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        math.exp (8|M0)          r7.0<1>:f     r11.0<1;1,0>:f                   {$15}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        math.inv (8|M0)          r10.0<1>:f    r6.0<1;1,0>:f                    {@2,$0}
        math.inv (8|M0)          r9.0<1>:f     r7.0<1;1,0>:f                    {@1,$1}
(~f1.1) mov (8|M0)               r6.0<1>:ud    r10.0<1;1,0>:ud                  {$0.dst}
(~f1.0) mov (8|M0)               r7.0<1>:ud    r9.0<1;1,0>:ud                   {$1.dst}
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,A@1}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r4.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w              
(f1.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f1.1   null<1>:d     r4.0<1;1,0>:d     8388607:d              
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.14<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r8.0<1>:f     r4.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f1.1)  sel (8|M0)               r6.0<1>:uw    r2.14<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {$2}
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r6.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r5.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r45.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L5296:
        join (8|M0)                          L5408                                
L5312:
        add (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r41.0<1;1,0>:d    r2.3<0;1,0>:d    {Compacted}
        sync.allrd                           ($9,$12)                
        mul (8|M0)               r3.0<1>:f     r44.0<1;1,0>:f    acc0.0<1;1,0>:f  {$7.src}
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L5408                  L15168                
L5408:
        join (8|M0)                          L7520                                
L5424:
        add (8|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r29.0<1;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        sync.allrd                           ($7,$9,$11,$12)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$13.src}
        send.ugm (8|M0)          r46      r3      null:0  a0.0        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (eq)f1.0   null<1>:f     r46.0<1;1,0>:f    r46.0<1;1,0>:f   {$3.dst}
(f1.0)  goto (8|M0)                          L5568                  L5568                
L5536:
        mov (8|M0)               r46.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L5568                  L7328                
L5568:
        join (8|M0)                          L7328                                
L5584:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r46.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L7328                  L7328                
L5616:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r46.0<1;1,0>:f  0x3EACB527:f            {I@4}
(f1.0)  goto (8|M0)                          L6448                  L6448                
L5648:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r46.0<1;1,0>:f  0x41987E0C:f            {I@2}
(f1.1)  goto (8|M0)                          L5744                  L5744                
L5680:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r46.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.7<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r46.0<1>:f    r2.7<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L5744                  L7328                
L5744:
        join (8|M0)                          L6448                                
L5760:
        mul (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r2.7<1>:ud    0x4F800000:ud                             
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0.5:f               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.7<0>:f      
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r4.0<1>:f     acc1.0<1;1,0>:f   0.0:f               {Compacted,$6.src}
        mad (8|M0)               r5.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r31.6<0>:f      
        math.exp (8|M0)          r6.0<1>:f     r4.0<1;1,0>:f                    {@2,$4}
        mul (8|M0)               acc1.0<1>:f   r5.0<1;1,0>:f     0x39506967:f               {F@1}
        mul (8|M0)               acc2.0<1>:f   r5.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0x3AB743CE:f              
(W)     mov (1|M0)               r3.0<1>:uw    0x1:uw                             
        mul (8|M0)               acc1.0<1>:f   r5.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   8.333452e-03:f              
        mul (8|M0)               acc1.0<1>:f   r5.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0x3D2AA9C1:f              
        mul (8|M0)               acc1.0<1>:f   r5.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0x3E2AAAAA:f              
        mul (8|M0)               acc1.0<1>:f   r5.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   0.5:f               {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r5.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
(f1.0)  mov (8|M0)               r6.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r6.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r11.0<1>:f    r6.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r7.0<1>:d     r11.0<1;1,0>:d    2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r7.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r5.0<1>:f     r2.7<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r7.0<1;1,0>:d     0:w               {F@1}
(f1.0)  mov (8|M0)               r5.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r11.0<1;1,0>:d    8388607:d              
(f1.1)  sel (8|M0)               r6.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r11.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw              {$10.src}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$5}
        or (8|M0)     (ne)f1.1   null<1>:uw    r6.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {I@1}
(~f1.0) sel (8|M0)               r46.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L6448                  L7328                
L6448:
        join (8|M0)                          L7328                                
L6464:
        mul (8|M0)               acc0.0<1>:f   (abs)r46.0<1;1,0>:f  1.442695e+00:f            {F@1}
        mul (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0.5:f               {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        mul (8|M0)               r4.0<1>:f     r46.0<1;1,0>:f    acc1.0<1;1,0>:f  {$6.src}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               r3.0<1>:f     acc1.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc3.0<1>:f   (abs)r46.0<1;0>:f  acc0.0<1;0>:f    r31.7<0>:f      
        cmp (8|M0)    (ge)f1.1   null<1>:f     r46.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r31.6<0>:f      
        cmp (8|M0)    (le)f1.0   null<1>:f     r46.0<1;1,0>:f    0.0:f              
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   0x39506967:f              
        mul (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     0x3E2AAAAB:f              
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   0x3AB743CE:f              
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     8.333334e-03:f               {F@7}
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@2}
(W)     mov (1|M0)               r2.7<1>:ud    0xC0000000:ud                             
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   8.333452e-03:f              
        add (8|M0)               acc2.0<1>:f   r4.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@2}
(f1.0)  sel (8|M0)               r11.0<1>:f    r2.7<0;1,0>:f     2.0:f               {I@1}
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   0x3D2AA9C1:f              
        add (8|M0)               r5.0<1>:f     r46.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@2}
(f1.1)  sel (8|M0)               acc2.0<1>:f   r2.7<0;1,0>:f     2.0:f              
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   0x3E2AAAAA:f              
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@2}
        add (8|M0)               r4.0<1>:f     acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   0.5:f               {Compacted}
        math.exp (8|M0)          r6.0<1>:f     r4.0<1;1,0>:f                    {@2,$14}
        mul (8|M0)               r9.0<1>:f     acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        mul (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r2.14<1>:uw   0x1:uw                             
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        math.exp (8|M0)          r7.0<1>:f     r11.0<1;1,0>:f                   {$15}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        math.inv (8|M0)          r10.0<1>:f    r6.0<1;1,0>:f                    {@2,$0}
        math.inv (8|M0)          r9.0<1>:f     r7.0<1;1,0>:f                    {@1,$1}
(~f1.1) mov (8|M0)               r6.0<1>:ud    r10.0<1;1,0>:ud                  {$0.dst}
(~f1.0) mov (8|M0)               r7.0<1>:ud    r9.0<1;1,0>:ud                   {$1.dst}
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,A@1}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r4.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {F@1}
(f1.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f1.1   null<1>:d     r4.0<1;1,0>:d     8388607:d              
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.14<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r8.0<1>:f     r4.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f1.1)  sel (8|M0)               r6.0<1>:uw    r2.14<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {$2}
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r6.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r5.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r46.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L7328:
        join (8|M0)                          L7520                                
L7344:
        add (8|M0)               acc0.0<1>:d   r29.0<1;1,0>:d    r31.0<0;1,0>:d   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        sync.allrd                           ($6,$8)                
        add (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     r2.2<0;1,0>:d    {Compacted,I@1}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r2.3<0;1,0>:d    {Compacted}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r10      r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        mad (8|M0)               r6.0<1>:f     r10.0<1;0>:f      r5.0<1;0>:f       r46.0<1>:f       {Compacted,$3.dst}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L7520                  L15168                
L7520:
        join (8|M0)                          L7568                                
L7536:
(W)     mov (1|M0)               f1.0<1>:uw    r40.8<0;1,0>:uw                 
(f1.0)  goto (8|M0)                          L7568                  L14296                
L7568:
        join (8|M0)                          L14296                                
L7584:
(~f0.0) goto (8|M0)                          L7632                  L7632                
L7600:
        mov (8|M0)               r47.0<1>:f    -3.955811e+10:f                              
        goto (8|M0)                          L7632                  L8064                
L7632:
        join (8|M0)                          L8064                                
L7648:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allrd                           ($6,$8,$11)                
(W)     mov (1|M0)               r4.0<1>:f     r31.4<0;1,0>:ud                  {Compacted,A@1}
        sync.allrd                           ($7,$9,$12)                
(W)     mov (1|M0)               r3.1<1>:f     0xB4C00000:f                               {Compacted,$13.src}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$5}
        mov (8|M0)               r5.0<1>:f     r29.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mad (1|M0)               r6.0<1>:f     r4.1<0;0>:f       r3.1<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r4.0<0;1,0>:f                   
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r8.0<1>:ud    r5.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r31.4<0;1,0>:d    -r2.7<0;1,0>:d   {I@2}
        add (8|M0)               r8.0<1>:d     r29.0<1;1,0>:d    -r8.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    r7.0<1;1,0>:f                    {F@1}
(W)     mov (1|M0)               r12.0<1>:f    r3.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r10.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@2}
        mov (8|M0)               r18.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r5.0<1;0>:f       r18.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r10.0<1;0>:f      r18.0<1;0>:f      -r12.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r15.0<1>:f    r6.0<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r19.0<1>:ud   r15.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r31.8<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r31.4<0;1,0>:d   {Compacted}
        add (8|M0)               r3.0<1>:d     r29.0<1;1,0>:d    -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    r31.4<0;1,0>:ud  {I@1}
(~f1.0) sel (8|M0)               r8.0<1>:d     r31.4<0;1,0>:d    0:w              
        add3 (8|M0)              r8.0<1>:d     r29.0<1;0>:d      -r19.0<1;0>:d     -r8.0<1>:d       {I@1}
        mov (8|M0)               r4.0<1>:f     r8.0<1;1,0>:ud                   {Compacted,I@1}
        mul (8|M0)               r47.0<1>:f    r4.0<1;1,0>:f     0xC1135D8E:f               {F@1}
L8064:
        join (8|M0)                          L14296                                
L8080:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        sync.allrd                           ($7,$9,$11,$12)                
(W)     mov (1|M0)               r3.0<1>:ud    r31.3<0;1,0>:d                   {$13.src}
        sync.nop                             null                             {Compacted,$8.src}
(W)     and (1|M0)    (eq)f1.1   r5.0<1>:d     r31.5<0;1,0>:d    2139095040:d               {$6.src}
(W)     mov (1|M0)               r5.1<1>:ud    0x4F800000:ud                             
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     and (1|M0)               r10.0<1>:d    r31.5<0;1,0>:d    8388607:d              
(W&f1.1) sel (1|M0)              r6.0<1>:f     r5.1<0;1,0>:f     1.0:f               {I@2}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r5.0<0;1,0>:ud    0x64000000:ud              {F@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r10.0<0;1,0>:d    0:w               {I@2}
(W&~f1.1) sel (1|M0)             r7.0<1>:f     r6.0<0;1,0>:f     0x2F800000:f              
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r5.0<0;1,0>:d     0:w              
(W)     mul (1|M0)               r7.1<1>:f     r31.5<0;1,0>:f    r7.0<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     math.inv (1|M0)          r8.0<1>:f     r7.1<0;1,0>:f                    {@1,$15}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r8.0<0;1,0>:f     r47.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<0;1,0>:f    {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r47.0<1;1,0>:f    r31.5<0;1,0>:f   {I@1}
(~f1.1) sel (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
(W)     mul (1|M0)               r2.7<1>:f     r4.0<0;1,0>:f     1000.0:f               {$14.dst}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
        rndz (8|M0)              r12.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r31.7<0>:f       {Compacted,F@1}
        math.exp (8|M0)          r7.0<1>:f     r12.0<1;1,0>:f                   {$0}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r31.6<0>:f       {Compacted}
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r8.0<1>:f     r11.0<1;1,0>:f                   {@1,$1}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,$0.dst}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r7.0<1>:f     inf:f                               {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r29.0<1;1,0>:ud   r31.4<0;1,0>:ud 
        mul (8|M0)               r48.0<1>:f    r2.7<0;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r50.0<1>:f    (abs)r48.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:f     (abs)r48.0<1;1,0>:f  10000.0:f           
(f1.0)  goto (8|M0)                          L11416                  L11416                
L8624:
(f1.1)  goto (8|M0)                          L8832                  L8832                
L8640:
        mad (8|M0)               r4.0<1>:f     r40.3<0;0>:f      (abs)r48.0<1;0>:f  r43.1<0>:f     
        shl (8|M0)               r3.0<1>:d     r4.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:f     0xCB400000:f               {Compacted}
        mad (8|M0)               acc1.0<1>:f   (abs)r48.0<1;0>:f  acc0.0<1;0>:f    r43.0<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r40.2<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r39.7<0>:f      
        mad (8|M0)               r5.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r39.6<0>:f      
        mul (8|M0)               r8.0<1>:f     r5.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@1}
        xor (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r39.5<0;0>:f      r8.0<1;0>:f       r39.4<0>:f       {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   r39.3<0;0>:f      acc0.0<1;0>:f     r8.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r39.2<0;0>:f      acc0.0<1;0>:f     r8.0<1>:f        {Compacted}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               r9.0<1>:f     r3.0<1;0>:f       acc0.0<1;0>:f     r3.0<1>:f        {Compacted,I@1}
        bfn.0x78 (8|M0)          r49.0<1>:ud   r48.0<1;0>:ud     r38.1<0;0>:ud     r9.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L8832                  L14192                
L8832:
        join (8|M0)                          L11416                                
L8848:
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r50.0<1;0>:ud     r39.1<0;0>:ud     r40.1<0>:ud      // s0&s1|s2
        shr (8|M0)               r4.0<1>:ud    r50.0<1;1,0>:ud   23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r5.0<1>:d     r3.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r6.0<1>:d     r3.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r7.0<1>:d     r3.0<1;1,0>:d     1011060801:d              
        add (8|M0)               r25.0<1>:d    r4.0<1;1,0>:d     -120:w               {Compacted,I@7}
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r25.0<1;1,0>:ud   0x1F:uw              {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r10.0<1>:d    r3.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r3.0<1;1,0>:d     -614296167:d              
(W)     mov (1|M0)               r2.14<1>:hf   -qnan(0x1E0):hf                             
        addc (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
(f1.1)  sel (8|M0)               r30.0<1>:d    r2.14<0;1,0>:w    0:w               {F@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r15.0<1>:d    r3.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r6.0<1>:d     r3.0<1;1,0>:d     -181084736:d              
        add3 (8|M0)              r28.0<1>:d    r30.0<1;0>:d      r4.0<1;0>:d       -120:w              
        addc (8|M0)              r17.0<1>:ud   r16.0<1;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   -r4.0<1;1,0>:d    24:w               {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r7.0<1>:d     r3.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     r18.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r11.0<1>:d    r3.0<1;1,0>:d     -64530479:d              
(f1.1)  sel (8|M0)               r26.0<1>:d    r13.0<1;1,0>:d    r17.0<1;1,0>:d  
        addc (8|M0)              r19.0<1>:ud   r10.0<1;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   31:w              
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r12.0<1>:d    r3.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r15.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r6.0<1>:d     r3.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r21.0<1>:ud   r15.0<1;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(f1.1)  sel (8|M0)               r15.0<1>:d    r17.0<1;1,0>:d    r19.0<1;1,0>:d  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r7.0<1>:d     r3.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r10.0<1>:d    r3.0<1;1,0>:d     -1560706194:d              
(f1.1)  sel (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        addc (8|M0)              r23.0<1>:ud   r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(f1.1)  sel (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     r13.0<1;1,0>:d  
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r11.0<1>:d    r3.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.1)  sel (8|M0)               r16.0<1>:d    r5.0<1;1,0>:d     r8.0<1;1,0>:d   
(f1.1)  sel (8|M0)               r6.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d   {I@6}
        add (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@3}
(f1.1)  mov (8|M0)               r12.0<1>:f    r23.0<1;1,0>:f                   {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r28.0<1;1,0>:ud   0x1F:uw              {F@1}
        and (8|M0)               r17.0<1>:d    r25.0<1;1,0>:d    31:w               {Compacted}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r2.14<0;1,0>:w    0:w              
(f1.1)  mov (8|M0)               r12.0<1>:f    r6.0<1;1,0>:f                   
        add3 (8|M0)              r5.0<1>:d     acc2.0<1;0>:d     r30.0<1;0>:d      r25.0<1>:d      
(~f1.1) mov (8|M0)               r16.0<1>:f    r10.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r6.0<1>:f     r7.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r7.0<1>:f     r15.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r26.0<1>:f    r10.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.1)  sel (8|M0)               r8.0<1>:d     r2.14<0;1,0>:w    0:w              
(f1.1)  mov (8|M0)               r12.0<1>:f    r6.0<1;1,0>:f                   
        add3 (8|M0)              r8.0<1>:d     r8.0<1;0>:d       acc2.0<1;0>:d     r28.0<1>:d       {I@1}
(~f1.1) mov (8|M0)               r16.0<1>:f    r26.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r6.0<1>:f     r7.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r7.0<1>:f     r15.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.1)  sel (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     r12.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     r6.0<1;1,0>:d   
(f1.1)  sel (8|M0)               r13.0<1>:d    r2.14<0;1,0>:w    0:w              
        shl (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r17.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r19.0<1>:ud   r10.0<1;1,0>:ud   r14.0<1;1,0>:d   {I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r13.0<1;1,0>:d    -r8.0<1;1,0>:d   {I@3}
        or (8|M0)                r18.0<1>:d    r18.0<1;1,0>:d    r19.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  sel (8|M0)               r11.0<1>:d    r15.0<1;1,0>:d    r7.0<1;1,0>:d   
(f1.1)  sel (8|M0)               r5.0<1>:d     r16.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r4.0<1>:d     r9.0<1;1,0>:d     r18.0<1;1,0>:d   {I@3}
        shl (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r12.0<1>:ud   r11.0<1;1,0>:ud   r14.0<1;1,0>:d   {I@4}
        shr (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:ud    29:w               {I@3}
        shr (8|M0)               r14.0<1>:ud   r5.0<1;1,0>:ud    r14.0<1;1,0>:d  
        or (8|M0)                r3.0<1>:d     r3.0<1;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r6.0<1;1,0>:d     1:w               {Compacted,I@3}
(f1.0)  mov (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r7.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -r5.0<1;1,0>:d                   {I@2}
        shr (8|M0)               acc2.0<1>:ud  r3.0<1;1,0>:ud    30:w               {F@1}
        shl (8|M0)               r17.0<1>:d    r11.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r8.0<1>:ud    r7.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@3} // (s0|s1)^s2
        or (8|M0)                r17.0<1>:d    r17.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  mov (8|M0)               r17.0<1>:f    r11.0<1;1,0>:f                   {I@1}
        lzd (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:ud                  
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r17.0<1;1,0>:ud   30:w               {F@1}
        add (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    1:w               {Compacted,I@3}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r12.0<1>:ud   r10.0<1;0>:ud     r39.0<0;0>:ud     r39.0<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r9.0<1>:ud    r3.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r11.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r13.0<1>:ud   r9.0<1;1,0>:ud    r12.0<1;1,0>:d   {I@3}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     acc2.0<1;1,0>:d 
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     acc2.0<1;1,0>:d 
        shr (8|M0)               r17.0<1>:ud   r17.0<1;1,0>:ud   r12.0<1;1,0>:d   {I@4}
        shl (8|M0)               r14.0<1>:d    r6.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r6.0<1>:d     r9.0<1;1,0>:d     r17.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r7.0<1>:ud    r8.0<1;1,0>:ud    9:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     23:w               {Compacted}
        shr (8|M0)               r15.0<1>:ud   r6.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    23:w               {Compacted}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r15.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r16.0<1>:f    0.5:f                               {Compacted}
        lzd (8|M0)               r13.0<1>:ud   r8.0<1;1,0>:ud                   {I@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     -r3.0<1;1,0>:d   {Compacted}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r9.0<1>:ud    r13.0<1;0>:ud     r39.0<0;0>:ud     r39.0<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r9.0<1>:ud    r6.0<1;1,0>:ud    r9.0<1;1,0>:d    {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     acc2.0<1;1,0>:d 
        add3 (8|M0)              acc2.0<1>:d   r10.0<1;0>:d      r13.0<1;0>:d      1:w              
        add3 (8|M0)              r20.0<1>:d    r7.0<1;0>:d       r14.0<1;0>:d      r16.0<0>:d       {F@1}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r12.0<1>:f    -4.056482e+31:f                               {Compacted}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   23:w              
        mul (8|M0)               acc2.0<1>:f   r20.0<1;1,0>:f    0x3FC90FDA:f               {A@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    9:w              
(W)     mov (1|M0)               r16.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r20.0<1;0>:f      r38.6<0>:f      
        add3 (8|M0)              r8.0<1>:d     r8.0<1;0>:d       -r3.0<1;0>:d      r12.0<0>:d       {A@1}
        shr (8|M0)               r9.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r38.7<0>:f       {Compacted}
        add3 (8|M0)              r17.0<1>:d    r8.0<1;0>:d       r14.0<1;0>:d      r16.0<0>:d       {A@2}
        add (8|M0)               r53.0<1>:d    r5.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r38.6<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r53.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r51.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r51.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r54.0<1>:f    r51.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        add (8|M0)               r52.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.1)  goto (8|M0)                          L11184                  L11184                
L10928:
        mad (8|M0)               acc0.0<1>:f   r37.6<0;0>:f      r54.0<1;0>:f      r37.5<0>:f       {F@2}
        mov (8|M0)               r6.0<1>:f     (abs)r51.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r37.4<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r37.3<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r37.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r37.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r52.0<1;1,0>:f    -r51.0<1;1,0>:f  {Compacted}
(f1.0)  sel (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r13.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r13.0<1;0>:f     r54.0<1;0>:f      r38.0<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r13.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r55.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L11184                  L11312                
L11184:
        join (8|M0)                          L11312                                
L11200:
        mad (8|M0)               acc0.0<1>:f   r38.5<0;0>:f      r54.0<1;0>:f      r40.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r38.4<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r38.3<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r38.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r38.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r52.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r37.7<0>:f      
        add (8|M0)               r55.0<1>:f    r51.0<1;1,0>:f    -acc0.0<1;1,0>:f
L11312:
        join (8|M0)                          L11416                                
L11328:
        shl (8|M0)               r3.0<1>:d     r53.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r50.0<1;1,0>:ud   0x7F7FFFFF:ud             
        bfn.0x78 (8|M0)          acc0.0<1>:ud  r3.0<1;0>:ud      r38.1<0;0>:ud     r48.0<1>:ud      {A@1} // (~s0|~s1)^~s2
        bfn.0x96 (8|M0)          r5.0<1>:ud    acc0.0<1;0>:ud    r55.0<1;0>:ud     r50.0<1>:ud      // s0^s1^s2
(~f1.0) sel (8|M0)               r49.0<1>:f    r5.0<1;1,0>:f     qnan(0x0):f               {I@1}
        goto (8|M0)                          L11416                  L14192                
L11416:
        join (8|M0)                          L14192                                
L11432:
(f1.1)  goto (8|M0)                          L11632                  L11632                
L11448:
        add (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    0x3FC90FDB:f              
        mad (8|M0)               r5.0<1>:f     r40.3<0;0>:f      acc0.0<1;0>:f     r43.1<0>:f       {Compacted}
        shl (8|M0)               r3.0<1>:d     r5.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r5.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc1.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r43.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r40.2<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r39.7<0>:f      
        mad (8|M0)               r6.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r39.6<0>:f      
        mul (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
        xor (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r39.5<0;0>:f      r8.0<1;0>:f       r39.4<0>:f       {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   r39.3<0;0>:f      acc0.0<1;0>:f     r8.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r39.2<0;0>:f      acc0.0<1;0>:f     r8.0<1>:f        {Compacted}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               r49.0<1>:f    r3.0<1;0>:f       acc0.0<1;0>:f     r3.0<1>:f        {Compacted,I@1}
        goto (8|M0)                          L11632                  L14192                
L11632:
        join (8|M0)                          L14192                                
L11648:
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r50.0<1;0>:ud     r39.1<0;0>:ud     r40.1<0>:ud      {F@1} // s0&s1|s2
        shr (8|M0)               r4.0<1>:ud    r50.0<1;1,0>:ud   23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r5.0<1>:d     r3.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r6.0<1>:d     r3.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r7.0<1>:d     r3.0<1;1,0>:d     1011060801:d              
        add (8|M0)               r25.0<1>:d    r4.0<1;1,0>:d     -120:w               {Compacted,I@7}
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r25.0<1;1,0>:ud   0x1F:uw              {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r10.0<1>:d    r3.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r3.0<1;1,0>:d     -614296167:d              
(W)     mov (1|M0)               r2.14<1>:hf   -qnan(0x1E0):hf                             
        addc (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
(f1.0)  sel (8|M0)               r30.0<1>:d    r2.14<0;1,0>:w    0:w               {F@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r15.0<1>:d    r3.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r6.0<1>:d     r3.0<1;1,0>:d     -181084736:d              
        add3 (8|M0)              r28.0<1>:d    r30.0<1;0>:d      r4.0<1;0>:d       -120:w              
        addc (8|M0)              r17.0<1>:ud   r16.0<1;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   -r4.0<1;1,0>:d    24:w               {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r7.0<1>:d     r3.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     r18.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r11.0<1>:d    r3.0<1;1,0>:d     -64530479:d              
(f1.0)  sel (8|M0)               r26.0<1>:d    r13.0<1;1,0>:d    r17.0<1;1,0>:d  
        addc (8|M0)              r19.0<1>:ud   r10.0<1;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   31:w              
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r12.0<1>:d    r3.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r15.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r6.0<1>:d     r3.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r21.0<1>:ud   r15.0<1;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(f1.0)  sel (8|M0)               r15.0<1>:d    r17.0<1;1,0>:d    r19.0<1;1,0>:d  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r7.0<1>:d     r3.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r10.0<1>:d    r3.0<1;1,0>:d     -1560706194:d              
(f1.0)  sel (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        addc (8|M0)              r23.0<1>:ud   r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(f1.0)  sel (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     r13.0<1;1,0>:d  
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r11.0<1>:d    r3.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.0)  sel (8|M0)               r16.0<1>:d    r5.0<1;1,0>:d     r8.0<1;1,0>:d   
(f1.0)  sel (8|M0)               r6.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d   {I@6}
        add (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@3}
(f1.0)  mov (8|M0)               r12.0<1>:f    r23.0<1;1,0>:f                   {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r28.0<1;1,0>:ud   0x1F:uw              {F@1}
        and (8|M0)               r17.0<1>:d    r25.0<1;1,0>:d    31:w               {Compacted}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r2.14<0;1,0>:w    0:w              
(f1.0)  mov (8|M0)               r12.0<1>:f    r6.0<1;1,0>:f                   
        add3 (8|M0)              r5.0<1>:d     acc2.0<1;0>:d     r30.0<1;0>:d      r25.0<1>:d      
(~f1.0) mov (8|M0)               r16.0<1>:f    r10.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r6.0<1>:f     r7.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r7.0<1>:f     r15.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r26.0<1>:f    r10.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.0)  sel (8|M0)               r8.0<1>:d     r2.14<0;1,0>:w    0:w              
(f1.0)  mov (8|M0)               r12.0<1>:f    r6.0<1;1,0>:f                   
        add3 (8|M0)              r8.0<1>:d     r8.0<1;0>:d       acc2.0<1;0>:d     r28.0<1>:d       {I@1}
(~f1.0) mov (8|M0)               r16.0<1>:f    r26.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r6.0<1>:f     r7.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r7.0<1>:f     r15.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.0)  sel (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     r12.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     r6.0<1;1,0>:d   
(f1.0)  sel (8|M0)               r13.0<1>:d    r2.14<0;1,0>:w    0:w              
        shl (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r17.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r19.0<1>:ud   r10.0<1;1,0>:ud   r14.0<1;1,0>:d   {I@3}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r13.0<1;1,0>:d    -r8.0<1;1,0>:d   {I@3}
        or (8|M0)                r18.0<1>:d    r18.0<1;1,0>:d    r19.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  sel (8|M0)               r11.0<1>:d    r15.0<1;1,0>:d    r7.0<1;1,0>:d   
(f1.0)  sel (8|M0)               r5.0<1>:d     r16.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r4.0<1>:d     r9.0<1;1,0>:d     r18.0<1;1,0>:d   {I@3}
        shl (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r12.0<1>:ud   r11.0<1;1,0>:ud   r14.0<1;1,0>:d   {I@4}
        shr (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:ud    29:w               {I@3}
        shr (8|M0)               r14.0<1>:ud   r5.0<1;1,0>:ud    r14.0<1;1,0>:d  
        or (8|M0)                r3.0<1>:d     r3.0<1;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r6.0<1;1,0>:d     1:w               {Compacted,I@3}
(f1.1)  mov (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r7.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -r5.0<1;1,0>:d                   {I@2}
        shr (8|M0)               acc2.0<1>:ud  r3.0<1;1,0>:ud    30:w               {F@1}
        shl (8|M0)               r17.0<1>:d    r11.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r8.0<1>:ud    r7.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@3} // (s0|s1)^s2
        or (8|M0)                r17.0<1>:d    r17.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  mov (8|M0)               r17.0<1>:f    r11.0<1;1,0>:f                   {I@1}
        lzd (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:ud                  
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r17.0<1;1,0>:ud   30:w               {F@1}
        add (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    1:w               {Compacted,I@3}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r12.0<1>:ud   r10.0<1;0>:ud     r39.0<0;0>:ud     r39.0<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r9.0<1>:ud    r3.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r11.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r13.0<1>:ud   r9.0<1;1,0>:ud    r12.0<1;1,0>:d   {I@3}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     acc2.0<1;1,0>:d 
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     acc2.0<1;1,0>:d 
        shr (8|M0)               r17.0<1>:ud   r17.0<1;1,0>:ud   r12.0<1;1,0>:d   {I@4}
        shl (8|M0)               r14.0<1>:d    r6.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r6.0<1>:d     r9.0<1;1,0>:d     r17.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r7.0<1>:ud    r8.0<1;1,0>:ud    9:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     23:w               {Compacted}
        shr (8|M0)               r15.0<1>:ud   r6.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    23:w               {Compacted}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r15.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r16.0<1>:f    0.5:f                               {Compacted}
        lzd (8|M0)               r13.0<1>:ud   r8.0<1;1,0>:ud                   {I@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     -r3.0<1;1,0>:d   {Compacted}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r9.0<1>:ud    r13.0<1;0>:ud     r39.0<0;0>:ud     r39.0<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r9.0<1>:ud    r6.0<1;1,0>:ud    r9.0<1;1,0>:d    {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     acc2.0<1;1,0>:d 
        add3 (8|M0)              acc2.0<1>:d   r10.0<1;0>:d      r13.0<1;0>:d      1:w              
        add3 (8|M0)              r20.0<1>:d    r7.0<1;0>:d       r14.0<1;0>:d      r16.0<0>:d       {F@1}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r12.0<1>:f    -4.056482e+31:f                               {Compacted}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   23:w              
        mul (8|M0)               acc2.0<1>:f   r20.0<1;1,0>:f    0x3FC90FDA:f               {A@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    9:w              
(W)     mov (1|M0)               r16.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r20.0<1;0>:f      r38.6<0>:f      
        add3 (8|M0)              r8.0<1>:d     r8.0<1;0>:d       -r3.0<1;0>:d      r12.0<0>:d       {A@1}
        shr (8|M0)               r9.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r38.7<0>:f       {Compacted}
        add3 (8|M0)              r17.0<1>:d    r8.0<1;0>:d       r14.0<1;0>:d      r16.0<0>:d       {A@2}
        add (8|M0)               r58.0<1>:d    r5.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r38.6<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r58.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r56.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r56.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r59.0<1>:f    r56.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted}
        add (8|M0)               r57.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.1)  goto (8|M0)                          L13864                  L13864                
L13728:
        mad (8|M0)               acc0.0<1>:f   r38.5<0;0>:f      r59.0<1;0>:f      r40.0<0>:f       {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r38.4<0;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r38.3<0;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r38.2<0;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r57.0<1;0>:f      r38.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r57.0<1;0>:f     acc0.0<1;0>:f     r59.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r37.7<0>:f      
        add (8|M0)               acc0.0<1>:f   r56.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r60.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L13864                  L14120                
L13864:
        join (8|M0)                          L14120                                
L13880:
        mad (8|M0)               acc0.0<1>:f   r37.6<0;0>:f      r59.0<1;0>:f      r37.5<0>:f      
        mov (8|M0)               r6.0<1>:f     (abs)r56.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r37.4<0;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r37.3<0;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r37.2<0;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r37.1<0;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r57.0<1;1,0>:f    -r56.0<1;1,0>:f  {Compacted}
(f1.0)  sel (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r59.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r13.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r59.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r13.0<1;0>:f     r59.0<1;0>:f      r38.0<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r13.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r60.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L14120:
        join (8|M0)                          L14192                                
L14136:
        shl (8|M0)               r4.0<1>:d     r58.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r50.0<1;1,0>:ud   0x7F7FFFFF:ud             
        bfn.0x78 (8|M0)          r3.0<1>:ud    r4.0<1;0>:ud      r38.1<0;0>:ud     r60.0<1>:ud      {A@1} // (~s0|~s1)^~s2
(~f1.0) sel (8|M0)               r49.0<1>:f    r3.0<1;1,0>:f     qnan(0x0):f               {I@1}
L14192:
        join (8|M0)                          L14296                                
L14208:
        add (8|M0)               acc0.0<1>:d   r29.0<1;1,0>:d    r31.0<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {F@1}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r2.3<0;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r3      r49:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L14296                  L15168                
L14296:
        join (8|M0)                          L14904                                
L14312:
        add (8|M0)               acc0.0<1>:d   r29.0<1;1,0>:d    r31.0<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($8,$11)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$6.src}
(W)     mov (1|M0)               r2.7<1>:f     0x4F800000:f                               {Compacted}
        add (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     r2.2<0;1,0>:d    {Compacted,I@1}
        add (8|M0)               r12.0<1>:d    r4.0<1;1,0>:d     r2.3<0;1,0>:d    {Compacted,$10.src}
        send.ugm (8|M0)          r6       r5      null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        mul (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     -1.442695e+00:f               {$2.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r6.0<1;1,0>:f     105.0:f              
        rndz (8|M0)              r8.0<1>:f     acc0.0<1;1,0>:f                  {Compacted,$9.src}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r6.0<1;1,0>:f     -105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r6.0<1;0>:f      r8.0<1;0>:f       r31.7<0>:f       {Compacted,F@2}
        math.exp (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {$3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r31.6<0>:f       {Compacted}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r11.0<1>:f    r9.0<1;1,0>:f                    {@1,$4}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$3.dst}
(W)     mov (1|M0)               r9.0<1>:hf    0x1:hf                             
        add (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r10.0<1>:f    1.0:f                              
        sync.allrd                           ($7,$12,$13)                
(~f1.0) sel (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f1.0   r5.0<1>:d     r3.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r5.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r7.0<1>:f     r2.7<0;1,0>:f     1.0:f              
        and (8|M0)    (eq)f1.0   null<1>:d     r3.0<1;1,0>:d     8388607:d               {F@1}
(f1.1)  mov (8|M0)               r7.0<1>:f     0x2F800000:f                              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r5.0<1;1,0>:d     0:w               {F@1}
(f1.0)  sel (8|M0)               r11.0<1>:uw   r9.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r8.0<1>:f     r3.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
(f1.1)  sel (8|M0)               r10.0<1>:uw   r9.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {$5}
        or (8|M0)     (ne)f1.1   null<1>:uw    r10.0<1;1,0>:uw   r11.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r6.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(f1.0)  mov (8|M0)               r8.0<1>:f     1.0:f                              
        send.ugm (8|M0)          null     r12     r8:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L14904                  L15168                
L14904:
        join (8|M0)                          L15168                                
L14920:
        add (8|M0)               acc0.0<1>:d   r29.0<1;1,0>:d    r31.0<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($7,$9,$11,$12)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$13.src}
        add (8|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r29.0<1;1,0>:d  
        sync.allrd                           ($6,$8)                
        add (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     r2.2<0;1,0>:d    {Compacted,I@2}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          r6       r4      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r2.3<0;1,0>:d    {Compacted}
        send.ugm (8|M0)          r7       r5      null:0  a0.0        0x22100500           {ExBSO,A@3,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     -r31.1<0;1,0>:f  {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r31.2<0;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$10.src}
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15168:
        join (8|M0)                          L15224                                
L15184:
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    8:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r29.0<1;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(f1.0)  goto.b (8|M0)                        L15224                  L2384                
L15224:
        join (8|M0)                          L15240                                
L15240:
(W)     mov (8|M0)               r127.0<1>:f   r27.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15264:
(W)     mov (16|M0)              null<1>:ud    0x26D90572:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9978CA1F:ud                             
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
