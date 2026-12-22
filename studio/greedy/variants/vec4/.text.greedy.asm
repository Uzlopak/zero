// Variant vec4: the shipped greedy.cl with 16-byte logit loads on full 1024-logit tiles (two float4 per work-item) and a scalar tail. Compiled from a throwaway .cl with ocloc, not hand-edited.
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
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r3.1<1>:d     r2.6<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.7<0;1,0>:d     0:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r4.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r3.1<0;1,0>:ud    r4.6<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r5.0<0;1,0>:uw   {$2.dst}
(W)     mov (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d                   
        mov (8|M0)               r7.0<1>:d     r1.0<1;1,0>:uw                  
(W)     mov (8|M0)               r8.0<1>:w     0x76543210:v                              
(W)     mach (1|M0)              r6.0<1>:ud    r3.1<0;1,0>:ud    r5.0<0;1,0>:ud   {Compacted}
(f0.1)  goto (8|M0)                          L944                  L944                
L456:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r7.0<1;1,0>:ud   {I@4}
(f1.1)  goto (8|M0)                          L544                  L544                
L488:
        mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
        mov (8|M0)               r10.0<1>:d    -1:w                              
        mov (8|M0)               r11.0<1>:d    8388608:d                              
        goto (8|M0)                          L544                  L3512                
L544:
        join (8|M0)                          L944                                
L560:
        mov (8|M0)               r12.0<1>:f    0x800000:f                               {Compacted}
        mov (8|M0)               r9.0<1>:d     -8388608:d                               {F@2}
        mov (8|M0)               r10.0<1>:d    -1:w                              
L600:
        add (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r6.0<0;1,0>:d    {I@7}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   3:w              
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r14      r13     null:0  a0.0        0x22201500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        cmp (8|M0)    (lt)f1.0   null<1>:d     r15.0<1;1,0>:d    0:w               {$3.dst}
        or (8|M0)                r16.0<1>:d    r15.0<1;1,0>:d    -2147483648:d              
(f1.0)  sel (8|M0)               r17.0<1>:d    -r15.0<1;1,0>:d   r16.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   r12.0<1;1,0>:ud  {A@1}
(f0.0)  goto (8|M0)                          L800                  L800                
L752:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r14.0<1;1,0>:ud   r10.0<1;1,0>:ud 
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r17.0<1;1,0>:d    r12.0<1;1,0>:d  
(~f1.0) goto (8|M0)                          L800                  L856                
L800:
        join (8|M0)                          L856                                
L816:
        mov (8|M0)               r10.0<1>:f    r14.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r9.0<1>:d     r15.0<1;1,0>:d                  
        mov (8|M0)               r12.0<1>:d    r17.0<1;1,0>:d                  
L856:
        join (8|M0)                          L912                                
L872:
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     128:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(f1.1)  goto.b (8|M0)                        L912                  L600                
L912:
        join (8|M0)                          L944                                
L928:
        goto (8|M0)                          L944                  L3448                
L944:
        join (8|M0)                          L3448                                
L960:
(W)     shl (1|M0)               r3.2<1>:d     r3.0<0;1,0>:d     10:w               {Compacted}
(W)     add (1|M0)               r3.3<1>:d     r3.2<0;1,0>:d     1024:w               {I@1}
(W)     sel (1|M0)    (lt)f0.0   r3.4<1>:ud    r3.3<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r3.5<1>:d     r3.4<0;1,0>:d     -r3.2<0;1,0>:d   {I@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r3.5<0;1,0>:d     1024:w               {I@1}
(f1.0)  goto (8|M0)                          L1736                  L1736                
L1048:
        add (8|M0)               r10.0<1>:d    r3.2<0;1,0>:d     r7.0<1;1,0>:d    {Compacted,F@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<1;1,0>:ud   r3.4<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L1144                  L1144                
L1088:
        mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
        mov (8|M0)               r10.0<1>:d    -1:w                              
        mov (8|M0)               r11.0<1>:d    8388608:d                              
        goto (8|M0)                          L1144                  L3512                
L1144:
        join (8|M0)                          L1736                                
L1160:
        mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r19.0<1>:f    0x800000:f                               {Compacted}
        mov (8|M0)               r9.0<1>:d     -8388608:d                               {F@3}
        mov (8|M0)               r20.0<1>:d    -1:w                              
L1208:
        add (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    r4.0<0;1,0>:d    {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r21.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r22      r21     null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        and (8|M0)               r23.0<1>:d    r22.0<1;1,0>:d    2139095040:d               {$4.dst}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r23.0<1;1,0>:d    2139095040:d               {I@1}
(f1.1)  goto (8|M0)                          L1560                  L1560                
L1328:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r22.0<1;1,0>:d    0:w              
        or (8|M0)                r24.0<1>:d    r22.0<1;1,0>:d    -2147483648:d              
(f1.0)  sel (8|M0)               r25.0<1>:d    -r22.0<1;1,0>:d   r24.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {A@1}
(f0.0)  goto (8|M0)                          L1488                  L1488                
L1408:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r18.0<1;1,0>:ud   r20.0<1;1,0>:ud 
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:d     r25.0<1;1,0>:d    r19.0<1;1,0>:d  
(f0.0)  goto (8|M0)                          L1488                  L1488                
L1456:
        mov (8|M0)               r10.0<1>:d    r20.0<1;1,0>:d                  
        goto (8|M0)                          L1488                  L1640                
L1488:
        join (8|M0)                          L1560                                
L1504:
        mov (8|M0)               r10.0<1>:f    r18.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r9.0<1>:d     r22.0<1;1,0>:d                  
        mov (8|M0)               r19.0<1>:d    r25.0<1;1,0>:d                  
        goto (8|M0)                          L1560                  L1640                
L1560:
        join (8|M0)                          L1640                                
L1576:
        cmp (8|M0)    (eq)f1.1   null<1>:d     r22.0<1;1,0>:d    -8388608:d              
(f1.1)  sel (8|M0)               r10.0<1>:d    r20.0<1;1,0>:d    -1:w               {F@1}
(~f1.1) mov (8|M0)               r9.0<1>:f     inf:f                               {I@6}
(~f1.1) mov (8|M0)               r19.0<1>:f    -inf:f                               {I@5}
L1640:
        join (8|M0)                          L1736                                
L1656:
        add (8|M0)               r26.0<1>:d    r18.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r26.0<1;1,0>:ud   r3.4<0;1,0>:ud   {A@1}
(~f1.1) goto (8|M0)                          L1736                  L3448                
L1696:
        mov (8|M0)               r18.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r20.0<1>:d    r10.0<1;1,0>:d                  
(W)     jmpi                                 L1208                                
L1736:
        join (8|M0)                          L3448                                
L1752:
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
(f1.0)  goto (8|M0)                          L1840                  L1840                
L1784:
        mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
        mov (8|M0)               r10.0<1>:d    -1:w                              
        mov (8|M0)               r11.0<1>:d    8388608:d                              
        goto (8|M0)                          L1840                  L3512                
L1840:
        join (8|M0)                          L3448                                
L1856:
(W)     shl (1|M0)               r3.6<1>:d     r4.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r6.1<1>:d     r3.0<0;1,0>:d     12:w               {Compacted}
        mov (8|M0)               r27.0<1>:f    0x800000:f                               {Compacted}
        mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
        mov (8|M0)               r10.0<1>:d    -1:w                              
(W)     add (1|M0)               r3.7<1>:d     r5.1<0;1,0>:d     r3.6<0;1,0>:d    {I@3}
L1920:
        shl (8|M0)               r28.0<1>:d    r7.0<1;1,0>:d     4:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add3 (8|M0)              r28.0<1>:d    r3.7<0;0>:d       r6.1<0;0>:d       r28.0<1>:d       {I@2}
        shl (8|M0)               r33.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
        send.ugm (8|M0)          r29      r28     null:0  a0.0        0x22403500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        or (8|M0)                r34.0<1>:d    r33.0<1;1,0>:d    r3.2<0;1,0>:d    {Compacted,I@1}
        and (8|M0)               r35.0<1>:d    r29.0<1;1,0>:d    2139095040:d               {$5.dst}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r35.0<1;1,0>:d    2139095040:d               {I@1}
(f0.0)  goto (8|M0)                          L2240                  L2240                
L2040:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r29.0<1;1,0>:d    0:w              
        or (8|M0)                r36.0<1>:d    r29.0<1;1,0>:d    -2147483648:d              
(f1.1)  sel (8|M0)               r37.0<1>:d    -r29.0<1;1,0>:d   r36.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r37.0<1;1,0>:ud   r27.0<1;1,0>:ud  {A@1}
(f1.0)  goto (8|M0)                          L2168                  L2168                
L2120:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r34.0<1;1,0>:ud   r10.0<1;1,0>:ud 
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r37.0<1;1,0>:d    r27.0<1;1,0>:d  
(~f1.0) goto (8|M0)                          L2168                  L2320                
L2168:
        join (8|M0)                          L2240                                
L2184:
        mov (8|M0)               r10.0<1>:f    r34.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r9.0<1>:d     r29.0<1;1,0>:d                   {F@2}
        mov (8|M0)               r27.0<1>:d    r37.0<1;1,0>:d                  
        goto (8|M0)                          L2240                  L2320                
L2240:
        join (8|M0)                          L2320                                
L2256:
        cmp (8|M0)    (eq)f0.0   null<1>:d     r29.0<1;1,0>:d    -8388608:d              
(~f0.0) mov (8|M0)               r10.0<1>:d    -1:w                               {F@1}
(~f0.0) mov (8|M0)               r9.0<1>:f     inf:f                               {I@6}
(~f0.0) mov (8|M0)               r27.0<1>:f    -inf:f                               {I@5}
L2320:
        join (8|M0)                          L3448                                
L2336:
        and (8|M0)               r38.0<1>:d    r30.0<1;1,0>:d    2139095040:d              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r38.0<1;1,0>:d    2139095040:d               {A@1}
(f0.0)  goto (8|M0)                          L2592                  L2592                
L2384:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r30.0<1;1,0>:d    0:w              
        or (8|M0)                r40.0<1>:d    r30.0<1;1,0>:d    -2147483648:d              
        or (8|M0)                r39.0<1>:d    r34.0<1;1,0>:d    1:w               {Compacted}
(f1.1)  sel (8|M0)               r41.0<1>:d    -r30.0<1;1,0>:d   r40.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r41.0<1;1,0>:ud   r27.0<1;1,0>:ud  {I@1}
(f1.0)  goto (8|M0)                          L2520                  L2520                
L2472:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r39.0<1;1,0>:ud   r10.0<1;1,0>:ud 
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r41.0<1;1,0>:d    r27.0<1;1,0>:d  
(~f1.1) goto (8|M0)                          L2520                  L2672                
L2520:
        join (8|M0)                          L2592                                
L2536:
        mov (8|M0)               r10.0<1>:f    r39.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r9.0<1>:d     r30.0<1;1,0>:d                  
        mov (8|M0)               r27.0<1>:d    r41.0<1;1,0>:d                  
        goto (8|M0)                          L2592                  L2672                
L2592:
        join (8|M0)                          L2672                                
L2608:
        cmp (8|M0)    (eq)f1.0   null<1>:d     r30.0<1;1,0>:d    -8388608:d              
(~f1.0) mov (8|M0)               r10.0<1>:d    -1:w                               {F@1}
(~f1.0) mov (8|M0)               r9.0<1>:f     inf:f                               {I@6}
(~f1.0) mov (8|M0)               r27.0<1>:f    -inf:f                               {I@5}
L2672:
        join (8|M0)                          L3448                                
L2688:
        and (8|M0)               r42.0<1>:d    r31.0<1;1,0>:d    2139095040:d              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r42.0<1;1,0>:d    2139095040:d               {I@1}
(f0.0)  goto (8|M0)                          L2944                  L2944                
L2736:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r31.0<1;1,0>:d    0:w              
        or (8|M0)                r44.0<1>:d    r31.0<1;1,0>:d    -2147483648:d              
        or (8|M0)                r43.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted}
(f1.1)  sel (8|M0)               r45.0<1>:d    -r31.0<1;1,0>:d   r44.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r45.0<1;1,0>:ud   r27.0<1;1,0>:ud  {A@1}
(f1.0)  goto (8|M0)                          L2872                  L2872                
L2824:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r43.0<1;1,0>:ud   r10.0<1;1,0>:ud 
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:d     r45.0<1;1,0>:d    r27.0<1;1,0>:d  
(~f0.0) goto (8|M0)                          L2872                  L3024                
L2872:
        join (8|M0)                          L2944                                
L2888:
        mov (8|M0)               r10.0<1>:f    r43.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r9.0<1>:d     r31.0<1;1,0>:d                  
        mov (8|M0)               r27.0<1>:d    r45.0<1;1,0>:d                  
        goto (8|M0)                          L2944                  L3024                
L2944:
        join (8|M0)                          L3024                                
L2960:
        cmp (8|M0)    (eq)f1.1   null<1>:d     r31.0<1;1,0>:d    -8388608:d              
(~f1.1) mov (8|M0)               r10.0<1>:d    -1:w                               {F@1}
(~f1.1) mov (8|M0)               r9.0<1>:f     inf:f                               {I@6}
(~f1.1) mov (8|M0)               r27.0<1>:f    -inf:f                               {I@5}
L3024:
        join (8|M0)                          L3448                                
L3040:
        and (8|M0)               r46.0<1>:d    r32.0<1;1,0>:d    2139095040:d              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r46.0<1;1,0>:d    2139095040:d               {I@1}
(f0.0)  goto (8|M0)                          L3296                  L3296                
L3088:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r32.0<1;1,0>:d    0:w               {F@1}
        or (8|M0)                r48.0<1>:d    r32.0<1;1,0>:d    -2147483648:d              
        or (8|M0)                r47.0<1>:d    r34.0<1;1,0>:d    3:w               {Compacted}
(f1.1)  sel (8|M0)               r49.0<1>:d    -r32.0<1;1,0>:d   r48.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r49.0<1;1,0>:ud   r27.0<1;1,0>:ud  {I@1}
(f1.0)  goto (8|M0)                          L3224                  L3224                
L3176:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r47.0<1;1,0>:ud   r10.0<1;1,0>:ud 
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r49.0<1;1,0>:d    r27.0<1;1,0>:d  
(~f1.0) goto (8|M0)                          L3224                  L3376                
L3224:
        join (8|M0)                          L3296                                
L3240:
        mov (8|M0)               r10.0<1>:f    r47.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r9.0<1>:d     r32.0<1;1,0>:d                  
        mov (8|M0)               r27.0<1>:d    r49.0<1;1,0>:d                  
        goto (8|M0)                          L3296                  L3376                
L3296:
        join (8|M0)                          L3376                                
L3312:
        cmp (8|M0)    (eq)f0.0   null<1>:d     r32.0<1;1,0>:d    -8388608:d              
(~f0.0) mov (8|M0)               r10.0<1>:d    -1:w                               {F@1}
(~f0.0) mov (8|M0)               r9.0<1>:f     inf:f                               {I@6}
(~f0.0) mov (8|M0)               r27.0<1>:f    -inf:f                               {I@5}
L3376:
        join (8|M0)                          L3448                                
L3392:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.0<1;1,0>:ud    0x80:uw              {F@1}
(~f0.0) goto (8|M0)                          L3448                  L3448                
L3424:
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     128:w               {Compacted}
(W)     jmpi                                 L1920                                
L3448:
        join (8|M0)                          L3512                                
L3464:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r9.0<1;1,0>:d     0:w              
        or (8|M0)                r50.0<1>:d    r9.0<1;1,0>:d     -2147483648:d              
(f1.1)  sel (8|M0)               r11.0<1>:d    -r9.0<1;1,0>:d    r50.0<1;1,0>:d   {I@1}
L3512:
        join (8|M0)                          L3528                                
L3528:
(W)     mov (8|M0)               r51.0<1>:ud   0x0:uw                             
        mov (8|M0)               r51.0<1>:f    r11.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (8|M0)               r52.0<1>:f    -qnan(0x3FFFFF):f                              
(W)     sel (4|M0)    (ge)f0.0   r4.2<1>:ud    r51.0<1;1,0>:ud   r51.4<1;1,0>:ud  {F@2}
(W)     mov (8|M0)               r53.0<1>:ud   0x0:uw                             
(W)     sel (2|M0)    (ge)f0.0   r5.6<1>:ud    r4.2<1;1,0>:ud    r4.4<1;1,0>:ud   {I@2}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r8.0<1;1,0>:w     0:w              
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:d     r5.6<0;1,0>:ud    r5.7<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r54.8<2>:b    r2.8<0;1,0>:b                   
        cmp (8|M0)    (eq)f1.1   null<1>:d     r11.0<1;1,0>:d    r4.1<0;1,0>:d    {I@2}
(f1.1)  sel (8|M0)               r52.0<1>:d    r10.0<1;1,0>:d    -1:w               {F@1}
(W)     sel (4|M0)    (lt)f0.0   r6.2<1>:ud    r52.0<1;1,0>:ud   r52.4<1;1,0>:ud  {I@1}
(W)     sel (2|M0)    (lt)f0.0   r6.6<1>:ud    r6.2<1;1,0>:ud    r6.4<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r78.4<1>:d    r6.6<0;1,0>:ud    r6.7<0;1,0>:ud   {I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    r78.4<0;1,0>:d   {I@1}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r11.0<1;1,0>:d    r4.1<0;1,0>:d   
(f1.1)  sel (8|M0)               r53.0<1>:d    r9.0<1;1,0>:d     0:w              
(W)     sel (4|M0)    (ge)f0.0   r8.4<1>:ud    r53.0<1;1,0>:ud   r53.4<1;1,0>:ud  {I@1}
(W)     sel (2|M0)    (ge)f0.0   r54.0<1>:ud   r8.4<1;1,0>:ud    r8.6<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r78.5<1>:d    r54.0<0;1,0>:ud   r54.1<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L3920                  L3920                
L3856:
(W)     mov (2|M0)               r54.3<1>:d    r78.4<1;1,0>:d                   {I@2}
(W)     shl (1|M0)               r55.0<1>:d    r54.8<0;1,0>:ub   3:w              
(W)     mov (2|M0)               r56.0<1>:d    r54.3<1;1,0>:d                   {I@2}
(W)     send.slm (1|M0)          null     r55     r56:1   0x0            0x02009504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x2t.a32
L3920:
        join (8|M0)                          L3936                                
L3936:
(W)     send.slm (1|M0)          r57      r2      null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r58.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r58.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r57.0<1;1,0>:ud                  {$7.dst}
(W)     send.gtwy (1|M0)         null     r58     null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (eq)f1.0   null<1>:w     r54.8<0;1,0>:b    0:w              
(~f1.0) goto (8|M0)                          L5256                  L5256                
L4056:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r8.0<1;1,0>:uw    0x10:uw             
(f1.1)  goto (8|M0)                          L4144                  L4144                
L4088:
        mov (8|M0)               r59.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r60.0<1>:d    -1:w                              
        mov (8|M0)               r61.0<1>:d    8388608:d                              
        goto (8|M0)                          L4144                  L4720                
L4144:
        join (8|M0)                          L4720                                
L4160:
        shl (8|M0)               r62.0<1>:w    r8.0<1;1,0>:w     3:w              
        mov (8|M0)               r63.0<1>:ud   r62.0<1;1,0>:uw                  {I@1}
        send.slm (8|M0)          r64      r63     null:0  0x0            0x02201500           {A@1,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)    (lt)f1.1   r59.0<1>:d    r65.0<1;1,0>:d                   {F@1}
        mov (8|M0)               r60.0<1>:f    r64.0<1;1,0>:f                   {Compacted}
        or (8|M0)                r66.0<1>:d    r59.0<1;1,0>:d    -2147483648:d               {I@1}
(f1.1)  sel (8|M0)               r67.0<1>:d    -r59.0<1;1,0>:d   r66.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r67.0<1;1,0>:ud   0x800000:ud              {I@1}
(f1.0)  goto (8|M0)                          L4384                  L4384                
L4304:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r60.0<1;1,0>:d    -1:w               {F@1}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r67.0<1;1,0>:d    8388608:d              
(~f1.0) mov (8|M0)               r60.0<1>:d    -1:w                              
(~f1.0) mov (8|M0)               r59.0<1>:f    -inf:f                              
(~f1.0) mov (8|M0)               r67.0<1>:f    0x800000:f                               {I@2}
L4384:
        join (8|M0)                          L4720                                
L4400:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r8.0<1;1,0>:uw    0x8:uw             
(~f1.1) goto (8|M0)                          L4656                  L4656                
L4432:
        or (8|M0)                r68.0<1>:w    r62.0<1;1,0>:w    64:w              
        mov (8|M0)               r69.0<1>:ud   r68.0<1;1,0>:uw                  {I@1}
        send.slm (8|M0)          r70      r69     null:0  0x0            0x02201500           {A@1,$10} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$10.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r71.0<1;1,0>:d    0:w               {F@1}
        or (8|M0)                r72.0<1>:d    r71.0<1;1,0>:d    -2147483648:d              
(f1.0)  sel (8|M0)               r73.0<1>:d    -r71.0<1;1,0>:d   r72.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r73.0<1;1,0>:ud   r67.0<1;1,0>:ud  {I@1}
(f1.1)  goto (8|M0)                          L4616                  L4616                
L4568:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r70.0<1;1,0>:ud   r60.0<1;1,0>:ud 
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r73.0<1;1,0>:d    r67.0<1;1,0>:d  
(~f1.1) goto (8|M0)                          L4616                  L4656                
L4616:
        join (8|M0)                          L4656                                
L4632:
        mov (8|M0)               r60.0<1>:f    r70.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r59.0<1>:d    r71.0<1;1,0>:d                  
L4656:
        join (8|M0)                          L4720                                
L4672:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r59.0<1;1,0>:d    0:w               {I@2}
        or (8|M0)                r74.0<1>:d    r59.0<1;1,0>:d    -2147483648:d              
(f1.0)  sel (8|M0)               r61.0<1>:d    -r59.0<1;1,0>:d   r74.0<1;1,0>:d   {I@1}
L4720:
        join (8|M0)                          L5256                                
L4736:
(W)     mov (8|M0)               r75.0<1>:ud   0x0:uw                             
        mov (8|M0)               r75.0<1>:f    r61.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (8|M0)               r76.0<1>:f    -qnan(0x3FFFFF):f                              
        sync.nop                             null                             {Compacted,$6.src}
(W)     sel (4|M0)    (ge)f0.0   r55.1<1>:ud   r75.0<1;1,0>:ud   r75.4<1;1,0>:ud  {F@2}
(W)     mov (8|M0)               r77.0<1>:ud   0x0:uw                             
(W)     sel (2|M0)    (ge)f0.0   r54.6<1>:ud   r55.1<1;1,0>:ud   r55.3<1;1,0>:ud  {I@2}
(W)     sel (1|M0)    (ge)f0.0   r54.5<1>:d    r54.6<0;1,0>:ud   r54.7<0;1,0>:ud  {I@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r61.0<1;1,0>:d    r54.5<0;1,0>:d   {I@1}
(f1.0)  sel (8|M0)               r76.0<1>:d    r60.0<1;1,0>:d    -1:w               {F@1}
(W)     sel (4|M0)    (lt)f0.0   r56.2<1>:ud   r76.0<1;1,0>:ud   r76.4<1;1,0>:ud  {I@1}
(W)     sel (2|M0)    (lt)f0.0   r55.5<1>:ud   r56.2<1;1,0>:ud   r56.4<1;1,0>:ud  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r79.4<1>:d    r55.5<0;1,0>:ud   r55.6<0;1,0>:ud  {I@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r60.0<1;1,0>:d    r79.4<0;1,0>:d   {I@1}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r61.0<1;1,0>:d    r54.5<0;1,0>:d  
(f1.0)  sel (8|M0)               r77.0<1>:d    r59.0<1;1,0>:d    0:w              
(W)     sel (4|M0)    (ge)f0.0   r62.4<1>:ud   r77.0<1;1,0>:ud   r77.4<1;1,0>:ud  {I@1}
(W)     sel (2|M0)    (ge)f0.0   r56.6<1>:ud   r62.4<1;1,0>:ud   r62.6<1;1,0>:ud  {I@1}
(W)     sel (1|M0)    (ge)f0.0   r79.5<1>:d    r56.6<0;1,0>:ud   r56.7<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L5256                  L5256                
L5040:
(f0.1)  goto (8|M0)                          L5136                  L5136                
L5056:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r78.0<1>:ud   r3.1<0;1,0>:d     6:w              
(W)     mov (1|M0)               r79.0<1>:d    r79.4<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r78     r79:1   a0.0        0x22008504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
        goto (8|M0)                          L5136                  L5256                
L5136:
        join (8|M0)                          L5256                                
L5152:
(W)     add (1|M0)               r55.7<1>:d    r3.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
(W)     mov (2|M0)               r68.4<1>:f    r79.4<1;1,0>:f                  
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r68.6<1>:d    r55.7<0;1,0>:d    3:w               {I@2}
(W)     mov (2|M0)               r81.0<1>:d    r68.4<1;1,0>:d                   {F@1}
(W)     add (1|M0)               r80.0<1>:ud   r68.6<0;1,0>:d    r5.2<0;1,0>:d    {I@2}
(W)     send.ugm (1|M0)          null     r80     r81:1   a0.0        0x22009504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L5256:
        join (8|M0)                          L5272                                
L5272:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5296:
(W)     mov (16|M0)              null<1>:ud    0x243FDE2C:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE4E16B78:ud                             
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
