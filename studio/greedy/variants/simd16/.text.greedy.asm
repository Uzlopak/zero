// Variant simd16: the shipped greedy.cl rebuilt with logical subgroup 16 (8 subgroups per group, 8-entry subgroup merge). Compiled from a throwaway .cl with ocloc, not hand-edited.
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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r4.7<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r3.1<1>:d     r2.6<0;1,0>:d                    {I@3}
(W)     mov (8|M0)               r8.0<1>:w     0x76543210:v                              
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r5.0<0;1,0>:uw   {I@2}
(W)     mov (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d                   
        mov (16|M0)              r6.0<1>:d     r1.0<1;1,0>:uw                  
(W)     mach (1|M0)              r4.0<1>:ud    r3.1<0;1,0>:ud    r5.0<0;1,0>:ud   {Compacted}
(W)     add (8|M0)               r8.8<1>:w     r8.0<1;1,0>:w     8:w               {I@5}
(f0.1)  goto (16|M0)                         L872                  L872                
L440:
        cmp (16|M0)   (gt)f1.0   null<1>:d     r5.0<0;1,0>:ud    r6.0<1;1,0>:ud   {I@4}
(f1.0)  goto (16|M0)                         L520                  L520                
L472:
        mov (16|M0)              r9.0<1>:f     -inf:f                               {Compacted}
        mov (16|M0)              r11.0<1>:d    -1:w                              
        mov (16|M0)              r13.0<1>:f    0x800000:f                               {Compacted}
        goto (16|M0)                         L520                  L1680                
L520:
        join (16|M0)                         L872                                
L536:
        mov (16|M0)              r15.0<1>:f    0x800000:f                               {Compacted}
        mov (16|M0)              r9.0<1>:f     -inf:f                               {Compacted}
        mov (16|M0)              r11.0<1>:d    -1:w                              
L568:
        add (16|M0)              r17.0<1>:d    r6.0<1;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@7}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (16|M0)              r17.0<1>:d    r17.0<1;1,0>:d    3:w               {Compacted,I@2}
        add (16|M0)              r17.0<1>:d    r17.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted,I@1}
        send.ugm (16|M0)         r19      r17     null:0  a0.0        0x24401500           {ExBSO,A@1,$3} // wr:2+0, rd:4; load.ugm.d32x2.a32.bss[a0.0]
        cmp (16|M0)   (lt)f0.0   null<1>:d     r21.0<1;1,0>:d    0:w               {Compacted,$3.dst}
        or (16|M0)               r23.0<1>:d    r21.0<1;1,0>:d    -2147483648:d              
(f0.0)  sel (16|M0)              r25.0<1>:d    -r21.0<1;1,0>:d   r23.0<1;1,0>:d   {Compacted,I@1}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r25.0<1;1,0>:ud   r15.0<1;1,0>:ud  {A@1}
(f1.1)  goto (16|M0)                         L736                  L736                
L688:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r19.0<1;1,0>:ud   r11.0<1;1,0>:ud 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:d     r25.0<1;1,0>:d    r15.0<1;1,0>:d  
(~f1.0) goto (16|M0)                         L736                  L784                
L736:
        join (16|M0)                         L784                                
L752:
        mov (16|M0)              r11.0<1>:f    r19.0<1;1,0>:f                   {Compacted,I@4}
        mov (16|M0)              r9.0<1>:f     r21.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r15.0<1>:d    r25.0<1;1,0>:d                  
L784:
        join (16|M0)                         L840                                
L800:
        add (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     128:w               {Compacted}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(f1.0)  goto.b (16|M0)                       L840                  L568                
L840:
        join (16|M0)                         L872                                
L856:
        goto (16|M0)                         L872                  L1624                
L872:
        join (16|M0)                         L1624                                
L888:
(W)     shl (1|M0)               r3.2<1>:d     r3.0<0;1,0>:d     10:w               {Compacted}
(W)     add (1|M0)               r3.3<1>:d     r3.2<0;1,0>:d     1024:w               {I@1}
        add (16|M0)              r11.0<1>:d    r3.2<0;1,0>:d     r6.0<1;1,0>:d    {Compacted,F@2}
(W)     sel (1|M0)    (lt)f0.0   r3.4<1>:ud    r3.3<0;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r11.0<1;1,0>:ud   r3.4<0;1,0>:ud   {I@1}
(f0.0)  goto (16|M0)                         L1016                  L1016                
L968:
        mov (16|M0)              r9.0<1>:f     -inf:f                               {Compacted}
        mov (16|M0)              r11.0<1>:d    -1:w                              
        mov (16|M0)              r13.0<1>:f    0x800000:f                               {Compacted}
        goto (16|M0)                         L1016                  L1680                
L1016:
        join (16|M0)                         L1624                                
L1032:
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r4.12<0;1,0>:uw 
        mov (16|M0)              r28.0<1>:f    r11.0<1;1,0>:f                   {Compacted,I@4}
        mov (16|M0)              r30.0<1>:f    0x800000:f                               {Compacted}
        mov (16|M0)              r9.0<1>:f     -inf:f                               {Compacted}
        mov (16|M0)              r32.0<1>:d    -1:w                              
(W)     mach (1|M0)              r27.0<1>:d    r3.1<0;1,0>:d     r4.6<0;1,0>:d   
L1104:
        add (16|M0)              r34.0<1>:d    r27.0<0;1,0>:d    r28.0<1;1,0>:d   {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted,I@1}
        send.ugm (16|M0)         r36      r34     null:0  a0.0        0x24200500           {ExBSO,A@1,$4} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        and (16|M0)              r38.0<1>:d    r36.0<1;1,0>:d    2139095040:d               {$4.dst}
        cmp (16|M0)   (eq)f1.1   null<1>:d     r38.0<1;1,0>:d    2139095040:d               {I@1}
(f1.1)  goto (16|M0)                         L1440                  L1440                
L1208:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r36.0<1;1,0>:d    0:w               {Compacted}
        or (16|M0)               r40.0<1>:d    r36.0<1;1,0>:d    -2147483648:d              
(f1.0)  sel (16|M0)              r42.0<1>:d    -r36.0<1;1,0>:d   r40.0<1;1,0>:d   {Compacted,I@1}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r42.0<1;1,0>:ud   r30.0<1;1,0>:ud  {A@1}
(f0.0)  goto (16|M0)                         L1360                  L1360                
L1272:
        cmp (16|M0)   (lt)f0.0   null<1>:d     r28.0<1;1,0>:ud   r32.0<1;1,0>:ud 
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:d     r42.0<1;1,0>:d    r30.0<1;1,0>:d  
(f0.0)  goto (16|M0)                         L1360                  L1360                
L1320:
        mov (16|M0)              r11.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r44.0<1>:d    -1:w                              
        goto (16|M0)                         L1360                  L1512                
L1360:
        join (16|M0)                         L1440                                
L1376:
        mov (16|M0)              r11.0<1>:f    r28.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r9.0<1>:f     r36.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r30.0<1>:d    r42.0<1;1,0>:d                  
        mov (16|M0)              r44.0<1>:d    -1:w                              
        goto (16|M0)                         L1440                  L1512                
L1440:
        join (16|M0)                         L1512                                
L1456:
        cmp (16|M0)   (eq)f1.1   null<1>:d     r36.0<1;1,0>:d    -8388608:d              
        cmp (16|M0)   (eq)f1.0   r44.0<1>:d    r36.0<1;1,0>:d    -8388608:d              
(f1.1)  sel (16|M0)              r11.0<1>:d    r32.0<1;1,0>:d    -1:w               {Compacted,F@2}
(~f1.1) mov (16|M0)              r9.0<1>:f     inf:f                              
L1512:
        join (16|M0)                         L1624                                
L1528:
        add (16|M0)              r46.0<1>:d    r28.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r46.0<1;1,0>:ud   r3.4<0;1,0>:ud   {A@1}
(f1.1)  cmp (16|M0)   (ne)f1.1   null<1>:d     r44.0<1;1,0>:d    0:w              
(~f1.1) goto (16|M0)                         L1624                  L1624                
L1584:
        mov (16|M0)              r28.0<1>:f    r46.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r32.0<1>:d    r11.0<1;1,0>:d                  
(W)     jmpi                                 L1104                                
L1624:
        join (16|M0)                         L1680                                
L1640:
        cmp (16|M0)   (lt)f1.1   null<1>:d     r9.0<1;1,0>:d     0:w              
        or (16|M0)               r48.0<1>:d    r9.0<1;1,0>:d     -2147483648:d              
(f1.1)  sel (16|M0)              r13.0<1>:d    -r9.0<1;1,0>:d    r48.0<1;1,0>:d   {Compacted,I@1}
L1680:
        join (16|M0)                         L1696                                
L1696:
(W)     mov (16|M0)              r50.0<1>:ud   0x0:uw                             
        mov (16|M0)              r50.0<1>:f    r13.0<1;1,0>:f                   {Compacted,A@1}
(W)     sel (8|M0)    (ge)f0.0   r52.0<1>:ud   r50.0<1;1,0>:ud   r51.0<1;1,0>:ud  {F@1}
(W)     mov (16|M0)              r53.0<1>:f    -qnan(0x3FFFFF):f                              
(W)     sel (4|M0)    (ge)f0.0   r4.1<1>:ud    r52.0<1;1,0>:ud   r52.4<1;1,0>:ud  {I@1}
(W)     mov (16|M0)              r56.0<1>:ud   0x0:uw                             
(W)     sel (2|M0)    (ge)f0.0   r3.6<1>:ud    r4.1<1;1,0>:ud    r4.3<1;1,0>:ud   {I@2}
(W)     mov (1|M0)               r4.20<2>:b    r2.8<0;1,0>:b                   
(W)     sel (1|M0)    (ge)f0.0   r3.5<1>:d     r3.6<0;1,0>:ud    r3.7<0;1,0>:ud   {I@2}
        cmp (16|M0)   (eq)f1.1   null<1>:d     r13.0<1;1,0>:d    r3.5<0;1,0>:d    {I@1}
(f1.1)  sel (16|M0)              r53.0<1>:d    r11.0<1;1,0>:d    -1:w               {Compacted,F@1}
(W)     sel (8|M0)    (lt)f0.0   r55.0<1>:ud   r53.0<1;1,0>:ud   r54.0<1;1,0>:ud  {I@1}
(W)     sel (4|M0)    (lt)f0.0   r27.1<1>:ud   r55.0<1;1,0>:ud   r55.4<1;1,0>:ud  {I@1}
(W)     sel (2|M0)    (lt)f0.0   r5.6<1>:ud    r27.1<1;1,0>:ud   r27.3<1;1,0>:ud  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r89.4<1>:d    r5.6<0;1,0>:ud    r5.7<0;1,0>:ud   {I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:d     r11.0<1;1,0>:d    r89.4<0;1,0>:d   {I@1}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:d     r13.0<1;1,0>:d    r3.5<0;1,0>:d   
(f0.0)  sel (16|M0)              r56.0<1>:d    r9.0<1;1,0>:d     0:w               {Compacted}
(W)     sel (8|M0)    (ge)f0.0   r58.0<1>:ud   r56.0<1;1,0>:ud   r57.0<1;1,0>:ud  {I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r8.0<1;1,0>:w     0:w              
(W)     sel (4|M0)    (ge)f0.0   r59.0<1>:ud   r58.0<1;1,0>:ud   r58.4<1;1,0>:ud  {I@2}
(W)     sel (2|M0)    (ge)f0.0   r27.5<1>:ud   r59.0<1;1,0>:ud   r59.2<1;1,0>:ud  {I@1}
(W)     sel (1|M0)    (ge)f0.0   r89.5<1>:d    r27.5<0;1,0>:ud   r27.6<0;1,0>:ud  {I@1}
(~f0.0) goto (16|M0)                         L2120                  L2120                
L2056:
(W)     mov (2|M0)               r59.4<1>:f    r89.4<1;1,0>:f                   {I@2}
(W)     shl (1|M0)               r60.0<1>:d    r4.20<0;1,0>:ub   3:w              
(W)     mov (2|M0)               r61.0<1>:d    r59.4<1;1,0>:d                   {F@1}
(W)     send.slm (1|M0)          null     r60     r61:1   0x0            0x02009504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x2t.a32
L2120:
        join (16|M0)                         L2136                                
L2136:
(W)     send.slm (1|M0)          r62      r2      null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r63.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r63.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r62.0<1;1,0>:ud                  {$6.dst}
(W)     send.gtwy (1|M0)         null     r63     null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (16|M0)   (eq)f1.0   null<1>:w     r4.20<0;1,0>:b    0:w              
(~f1.0) goto (16|M0)                         L3136                  L3136                
L2256:
        cmp (16|M0)   (lt)f1.1   null<1>:w     r8.0<1;1,0>:uw    0x8:uw             
(f1.1)  goto (16|M0)                         L2336                  L2336                
L2288:
        mov (16|M0)              r64.0<1>:f    -inf:f                               {Compacted}
        mov (16|M0)              r66.0<1>:d    -1:w                              
        mov (16|M0)              r68.0<1>:f    0x800000:f                               {Compacted}
        goto (16|M0)                         L2336                  L2568                
L2336:
        join (16|M0)                         L2568                                
L2352:
        shl (16|M0)              r70.0<1>:w    r8.0<1;1,0>:w     3:w              
        mov (16|M0)              r71.0<1>:ud   r70.0<1;1,0>:uw                  {I@1}
        send.slm (16|M0)         r73      r71     null:0  0x0            0x04401500           {A@1,$8} // wr:2+0, rd:4; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$8.dst}
        mov (16|M0)   (lt)f1.1   r64.0<1>:d    r75.0<1;1,0>:d                   {F@2}
        mov (16|M0)              r66.0<1>:f    r73.0<1;1,0>:f                   {Compacted}
        or (16|M0)               r77.0<1>:d    r64.0<1;1,0>:d    -2147483648:d               {I@1}
(f1.1)  sel (16|M0)              r68.0<1>:d    -r64.0<1;1,0>:d   r77.0<1;1,0>:d   {Compacted,A@1}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r68.0<1;1,0>:ud   0x800000:ud              {I@1}
(f1.0)  goto (16|M0)                         L2568                  L2568                
L2488:
        cmp (16|M0)   (ne)f1.0   null<1>:d     r66.0<1;1,0>:d    -1:w               {F@1}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:d     r68.0<1;1,0>:d    8388608:d              
(~f1.0) mov (16|M0)              r64.0<1>:f    -inf:f                              
(~f1.0) mov (16|M0)              r66.0<1>:d    -1:w                              
(~f1.0) mov (16|M0)              r68.0<1>:f    0x800000:f                               {I@2}
L2568:
        join (16|M0)                         L3136                                
L2584:
(W)     mov (16|M0)              r79.0<1>:ud   0x0:uw                             
        mov (16|M0)              r79.0<1>:f    r68.0<1;1,0>:f                   {Compacted,A@1}
(W)     sel (8|M0)    (ge)f0.0   r81.0<1>:ud   r79.0<1;1,0>:ud   r80.0<1;1,0>:ud  {F@1}
(W)     mov (16|M0)              r82.0<1>:f    -qnan(0x3FFFFF):f                              
        sync.nop                             null                             {Compacted,$5.src}
(W)     sel (4|M0)    (ge)f0.0   r60.1<1>:ud   r81.0<1;1,0>:ud   r81.4<1;1,0>:ud  {I@1}
(W)     mov (16|M0)              r85.0<1>:ud   0x0:uw                             
(W)     sel (2|M0)    (ge)f0.0   r59.6<1>:ud   r60.1<1;1,0>:ud   r60.3<1;1,0>:ud  {I@2}
(W)     sel (1|M0)    (ge)f0.0   r27.7<1>:d    r59.6<0;1,0>:ud   r59.7<0;1,0>:ud  {I@1}
        cmp (16|M0)   (eq)f1.0   null<1>:d     r68.0<1;1,0>:d    r27.7<0;1,0>:d   {I@1}
(f1.0)  sel (16|M0)              r82.0<1>:d    r66.0<1;1,0>:d    -1:w               {Compacted,F@1}
(W)     sel (8|M0)    (lt)f0.0   r84.0<1>:ud   r82.0<1;1,0>:ud   r83.0<1;1,0>:ud  {I@1}
(W)     sel (4|M0)    (lt)f0.0   r61.2<1>:ud   r84.0<1;1,0>:ud   r84.4<1;1,0>:ud  {I@1}
(W)     sel (2|M0)    (lt)f0.0   r60.5<1>:ud   r61.2<1;1,0>:ud   r61.4<1;1,0>:ud  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r90.4<1>:d    r60.5<0;1,0>:ud   r60.6<0;1,0>:ud  {I@1}
        cmp (16|M0)   (eq)f1.1   null<1>:d     r66.0<1;1,0>:d    r90.4<0;1,0>:d   {I@1}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:d     r68.0<1;1,0>:d    r27.7<0;1,0>:d  
(f1.1)  sel (16|M0)              r85.0<1>:d    r64.0<1;1,0>:d    0:w               {Compacted}
(W)     sel (8|M0)    (ge)f0.0   r87.0<1>:ud   r85.0<1;1,0>:ud   r86.0<1;1,0>:ud  {I@1}
(W)     sel (4|M0)    (ge)f0.0   r88.0<1>:ud   r87.0<1;1,0>:ud   r87.4<1;1,0>:ud  {I@1}
(W)     sel (2|M0)    (ge)f0.0   r61.6<1>:ud   r88.0<1;1,0>:ud   r88.2<1;1,0>:ud  {I@1}
(W)     sel (1|M0)    (ge)f0.0   r90.5<1>:d    r61.6<0;1,0>:ud   r61.7<0;1,0>:ud  {I@1}
(~f0.0) goto (16|M0)                         L3136                  L3136                
L2920:
(f0.1)  goto (16|M0)                         L3016                  L3016                
L2936:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r89.0<1>:ud   r3.1<0;1,0>:d     6:w              
(W)     mov (1|M0)               r90.0<1>:d    r90.4<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r89     r90:1   a0.0        0x22008504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
        goto (16|M0)                         L3016                  L3136                
L3016:
        join (16|M0)                         L3136                                
L3032:
(W)     add (1|M0)               r60.7<1>:d    r3.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted}
(W)     mov (2|M0)               r88.4<1>:f    r90.4<1;1,0>:f                  
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r88.6<1>:d    r60.7<0;1,0>:d    3:w               {I@2}
(W)     mov (2|M0)               r92.0<1>:d    r88.4<1;1,0>:d                   {F@1}
(W)     add (1|M0)               r91.0<1>:ud   r88.6<0;1,0>:d    r5.2<0;1,0>:d    {I@2}
(W)     send.ugm (1|M0)          null     r91     r92:1   a0.0        0x22009504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L3136:
        join (16|M0)                         L3152                                
L3152:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3176:
(W)     mov (16|M0)              null<1>:ud    0x284C024F:ud                             
(W)     mov (16|M0)              null<1>:ud    0x19CA8BA2:ud                             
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
