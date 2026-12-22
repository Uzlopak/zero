// As ocloc compiled sample_mass.cl without -cl-intel-greater-than-4GB-buffer-required: stateful 32-bit
// addressing (ExBSO, a0) in place of the 64-bit stateless loads. Not hand-edited.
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
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (2|M0)               r5.0<1>:ud    r4.6<1;1,0>:ud                   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r4       r5      null:0  0x0            0x0210B580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r6.0<1>:ud    4:w                              
(W)     mov (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d                    {$1.dst}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x22108500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r3.2<1>:d     r3.0<0;1,0>:d     12:w               {Compacted,I@1}
(W)     add (1|M0)               r3.3<1>:d     r3.2<0;1,0>:d     4096:w               {I@1}
(W)     sel (1|M0)    (lt)f0.0   r3.4<1>:ud    r3.3<0;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (ge)f0.0   null<1>:f     r4.1<0;1,0>:f     1.0:f               {$3.dst}
(W)     mov (1|M0)               r3.1<1>:f     r7.0<0;1,0>:f                    {Compacted,$4.dst}
(~f0.0) goto (8|M0)                          L512                  L512                
L480:
(W)     mov (1|M0)               r3.5<1>:d     2139095040:d                              
        goto (8|M0)                          L512                  L592                
L512:
        join (8|M0)                          L592                                
L528:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r8.0<1>:ud    8:w                              
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x22108500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r3.5<1>:d     r9.0<0;1,0>:d                    {$5.dst}
L592:
        join (8|M0)                          L608                                
L608:
        add (8|M0)               r10.0<1>:d    r3.2<0;1,0>:d     r1.0<1;1,0>:uw  
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   r3.4<0;1,0>:ud   {I@1}
(f1.0)  goto (8|M0)                          L696                  L696                
L656:
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:d    0:w                              
        goto (8|M0)                          L696                  L2616                
L696:
        join (8|M0)                          L2616                                
L712:
(W)     mov (1|M0)               r3.7<1>:f     r4.3<0;1,0>:f                   
(W)     mov (1|M0)               r3.6<1>:f     r4.0<0;1,0>:f                    {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r3.1<0;1,0>:f     0.0:f               {F@4}
(W)     mul (1|M0)               r4.4<1>:f     r3.1<0;1,0>:f     0.5:f              
(W)     mov (1|M0)               r5.3<1>:d     2147483647:d                              
(W)     mov (1|M0)               r5.7<1>:d     8388607:d                              
(W)     mov (1|M0)               r6.1<1>:d     1056964608:d                              
        mov (8|M0)               r12.0<1>:d    0:w                              
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
(W)     add (1|M0)               r4.5<1>:d     r3.7<0;1,0>:d     1:w               {F@5}
L856:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        send.ugm (8|M0)          r14      r13     null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (eq)f0.1   null<1>:f     (abs)r14.0<1;1,0>:f  inf:f            {$6.dst}
(~f0.1) goto (8|M0)                          L960                  L960                
L928:
        mov (8|M0)               r15.0<1>:d    2139095040:d                              
        goto (8|M0)                          L960                  L2360                
L960:
        join (8|M0)                          L2360                                
L976:
        cmp (8|M0)    (eq)f1.1   null<1>:f     r14.0<1;1,0>:f    r3.1<0;1,0>:f   
(~f1.1) goto (8|M0)                          L1040                  L1040                
L1008:
        mov (8|M0)               r15.0<1>:d    0:w                              
        goto (8|M0)                          L1040                  L2360                
L1040:
        join (8|M0)                          L2360                                
L1056:
        cmp (8|M0)    (lt)f1.1   null<1>:f     r14.0<1;1,0>:f    0.0:f               {I@4}
(W)     mov (1|M0)               r48.2<1>:hf   0x1:hf                             
(f0.0)  sel (8|M0)               r52.2<1>:uw   r48.2<0;1,0>:uw   0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r51.2<1>:uw   r48.2<0;1,0>:uw   0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r51.2<1;1,0>:uw   r52.2<1;1,0>:uw  {I@1}
(~f1.1) goto (8|M0)                          L1192                  L1192                
L1152:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r3.1<0;1,0>:f     -r14.0<1;1,0>:f  {Compacted}
        cmp (8|M0)    (ge)f1.0   null<1>:f     acc0.0<1;1,0>:f   1.7e+38:f              
(f1.0)  goto (8|M0)                          L1192                  L1248                
L1192:
        join (8|M0)                          L1248                                
L1208:
        add (8|M0)               r17.0<1>:f    r3.1<0;1,0>:f     -r14.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r18.0<1>:d    r3.7<0;1,0>:d                   
        goto (8|M0)                          L1248                  L1304                
L1248:
        join (8|M0)                          L1304                                
L1264:
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    0.5:f               {Compacted}
        mov (8|M0)               r18.0<1>:d    r4.5<0;1,0>:d                   
        add (8|M0)               r17.0<1>:f    r4.4<0;1,0>:f     -acc0.0<1;1,0>:f
L1304:
        join (8|M0)                          L2360                                
L1320:
        mov (8|M0)               r20.0<1>:f    (abs)r17.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:f     (abs)r17.0<1;1,0>:f  inf:f            {I@7}
        add (8|M0)               r21.0<1>:d    r20.0<1;1,0>:d    -2139095041:d               {F@2}
(~f1.0) cmp (8|M0)    (lt)f1.0   null<1>:ud    r21.0<1;1,0>:ud   0x80FFFFFF:ud              {A@1}
(f1.0)  goto (8|M0)                          L1528                  L1528                
L1392:
        bfn.0xF8 (8|M0)          r22.0<1>:ud   r17.0<1;0>:ud     r5.7<0;0>:ud      r6.1<0>:ud       // s0&s1|s2
        shr (8|M0)               r25.0<1>:ud   r17.0<1;1,0>:ud   23:w              
        cmp (8|M0)    (ne)f0.1   null<1>:f     r22.0<1;1,0>:f    1.0:f               {I@2}
        and (8|M0)               r23.0<1>:d    r17.0<1;1,0>:d    -2147483648:d              
        and (8|M0)               acc0.0<1>:d   r25.0<1;1,0>:d    255:w               {Compacted,I@2}
(f0.1)  sel (8|M0)               r24.0<1>:f    r22.0<1;1,0>:f    0.5:f              
        add (8|M0)               r26.0<1>:d    acc0.0<1;1,0>:d   -126:w              
        bfn.0xF8 (8|M0)          r23.0<1>:ud   r24.0<1;0>:ud     r5.3<0;0>:ud      r23.0<1>:ud      {A@1} // s0&s1|s2
        goto (8|M0)                          L1528                  L1864                
L1528:
        join (8|M0)                          L1864                                
L1544:
        cmp (8|M0)    (ne)f1.1   null<1>:f     (abs)r17.0<1;1,0>:f  inf:f           
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     (abs)r17.0<1;1,0>:f  (abs)r17.0<1;1,0>:f
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:f     r17.0<1;1,0>:f    0.0:f              
(f1.1)  goto (8|M0)                          L1656                  L1656                
L1608:
        sel (8|M0)    (ne)f0.0   r23.0<1>:f    r17.0<1;1,0>:f    0.0:f               {I@4}
        mov (8|M0)               r26.0<1>:d    0:w                              
        goto (8|M0)                          L1656                  L1864                
L1656:
        join (8|M0)                          L1864                                
L1672:
        and (8|M0)               r27.0<1>:d    r17.0<1;1,0>:d    8388607:d              
        shr (8|M0)               r34.0<1>:ud   r17.0<1;1,0>:ud   23:w              
        lzd (8|M0)               r28.0<1>:ud   r27.0<1;1,0>:ud                  {I@2}
        and (8|M0)               r32.0<1>:d    r17.0<1;1,0>:d    -2147483648:d              
        add (8|M0)               acc0.0<1>:d   r28.0<1;1,0>:d    24:w               {Compacted,I@2}
        and (8|M0)               acc2.0<1>:d   r34.0<1;1,0>:d    255:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   31:w              
        add3 (8|M0)              r26.0<1>:d    acc2.0<1;0>:d     -r28.0<1;0>:d     -117:w              
        shl (8|M0)               r29.0<1>:d    r17.0<1;1,0>:d    acc0.0<1;1,0>:d 
        bfn.0xF8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r5.7<0;0>:ud      r6.1<0>:ud       {I@1} // s0&s1|s2
        cmp (8|M0)    (ne)f1.1   null<1>:f     r30.0<1;1,0>:f    1.0:f               {I@1}
(f1.1)  sel (8|M0)               r31.0<1>:f    r30.0<1;1,0>:f    0.5:f              
        bfn.0xF8 (8|M0)          r23.0<1>:ud   r31.0<1;0>:ud     r5.3<0;0>:ud      r32.0<1>:ud      {F@1} // s0&s1|s2
L1864:
        join (8|M0)                          L2360                                
L1880:
        add (8|M0)               r33.0<1>:d    r26.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:d     r33.0<1;1,0>:d    10:w               {I@1}
(~f1.0) goto (8|M0)                          L1952                  L1952                
L1920:
        mov (8|M0)               r15.0<1>:d    2139095040:d                              
        goto (8|M0)                          L1952                  L2360                
L1952:
        join (8|M0)                          L2360                                
L1968:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r33.0<1;1,0>:d    -149:w              
(~f0.1) goto (8|M0)                          L2032                  L2032                
L2000:
        mov (8|M0)               r15.0<1>:d    0:w                              
        goto (8|M0)                          L2032                  L2360                
L2032:
        join (8|M0)                          L2360                                
L2048:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r33.0<1;1,0>:d    -124:w              
(W)     mov (1|M0)               r48.3<1>:hf   7.390976e-06:hf                             
(W)     mov (1|M0)               r48.2<1>:f    0x1800000:f                               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    r3.6<0;1,0>:f    {Compacted}
(f0.1)  sel (8|M0)               r37.0<2>:b    r48.3<0;1,0>:w    0:w               {F@3}
(f0.1)  sel (8|M0)               acc1.0<1>:f   r48.2<0;1,0>:f    1.0:f               {F@2}
        add (8|M0)               r38.0<1>:d    r37.0<2;1,0>:ub   r33.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:d     r38.0<1;1,0>:d    -124:w               {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:d     r38.0<1;1,0>:d    127:w              
(f1.1)  sel (8|M0)               r41.0<2>:b    r48.3<0;1,0>:w    0:w              
(f1.1)  sel (8|M0)               acc2.0<1>:f   r48.2<0;1,0>:f    1.0:f              
(~f1.0) sel (8|M0)               r42.0<1>:d    r41.0<2;1,0>:ub   -127:w               {I@1}
(~f1.0) sel (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x7F000000:f              
        add (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    r38.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r43.0<1>:d    r42.0<1;1,0>:d    23:w               {Compacted,I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:d     r42.0<1;1,0>:d    -124:w               {F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:d     r42.0<1;1,0>:d    127:w               {F@1}
        add (8|M0)               r43.0<1>:d    r43.0<1;1,0>:d    1065353216:d               {I@3}
(~f1.1) sel (8|M0)               r44.0<1>:f    r43.0<1;1,0>:f    0x1800000:f               {I@1}
(f1.0)  mov (8|M0)               r44.0<1>:f    0x7F000000:f                              
        mul (8|M0)               r44.0<1>:f    acc0.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               r44.0<1>:f    acc1.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               r15.0<1>:f    acc2.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,F@1}
L2360:
        join (8|M0)                          L2616                                
L2376:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r15.0<1;1,0>:ud   r3.5<0;1,0>:ud   {F@1}
(f0.1)  goto (8|M0)                          L2504                  L2504                
L2408:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r15.0<1;1,0>:ud   0x7F800000:ud             
(W)     mov (1|M0)               r48.6<1>:hf   0x1:hf                             
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:d     r15.0<1;1,0>:d    r3.5<0;1,0>:d   
(f0.1)  sel (8|M0)               acc0.0<1>:d   r48.6<0;1,0>:w    0:w               {F@1}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    acc0.0<1;1,0>:d 
        goto (8|M0)                          L2504                  L2560                
L2504:
        join (8|M0)                          L2560                                
L2520:
        mul (8|M0)               r46.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r47.0<1>:f    r46.0<1;1,0>:f                   {@1,$7}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,$7.dst}
L2560:
        join (8|M0)                          L2616                                
L2576:
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   r3.4<0;1,0>:ud   {I@1}
(f1.1)  goto.b (8|M0)                        L2616                  L856                
L2616:
        join (8|M0)                          L2632                                
L2632:
(W)     mov (8|M0)               r49.0<1>:d    0:w                              
        mov (8|M0)               r50.8<1>:w    0x76543210:v                              
        mov (8|M0)               r49.0<1>:f    r12.0<1;1,0>:f                   {Compacted,I@2}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r50.8<1;1,0>:w    0:w               {I@1}
(W)     add (4|M0)               r6.2<1>:d     r49.0<1;1,0>:d    r49.4<1;1,0>:d   {F@1}
(W)     mov (4|M0)               r65.0<1>:f    r11.0<1;1,0>:f                  
(W)     add (2|M0)               r6.6<1>:d     r6.2<1;1,0>:d     r6.4<1;1,0>:d    {I@1}
(W)     mov (4|M0)               r48.4<1>:f    r11.4<1;1,0>:f                  
(W)     add (1|M0)               r48.0<1>:d    r6.6<0;1,0>:d     r6.7<0;1,0>:d    {I@1}
(~f1.0) goto (8|M0)                          L2976                  L2976                
L2784:
(W)     add (1|M0)               r7.1<1>:f     r65.0<0;1,0>:f    r65.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r7.2<1>:f     r65.2<0;1,0>:f    r65.3<0;1,0>:f  
(W)     add (1|M0)               r7.4<1>:f     r48.4<0;1,0>:f    r48.5<0;1,0>:f   {F@3}
(W)     add (1|M0)               r7.5<1>:f     r48.6<0;1,0>:f    r48.7<0;1,0>:f  
(W)     shl (1|M0)               r7.7<1>:d     r2.8<0;1,0>:ub    2:w              
(W)     add (1|M0)               r7.3<1>:f     r7.1<0;1,0>:f     r7.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.6<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@2}
(W)     mov (1|M0)               r51.0<1>:ud   r7.7<0;1,0>:ud                   {I@1}
(W)     add (1|M0)               r52.0<1>:d    r7.7<0;1,0>:d     64:w               {Compacted}
(W)     add (1|M0)               r50.0<1>:f    r7.3<0;1,0>:f     r7.6<0;1,0>:f    {F@1}
(W)     send.slm (1|M0)          null     r51     r50:1   0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          null     r52     r48:1   0x0            0x02008504           {$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L2976:
        join (8|M0)                          L2992                                
L2992:
(W)     send.slm (1|M0)          r53      r2      null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r54.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r54.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r53.0<1;1,0>:ud                  {$10.dst}
(W)     send.gtwy (1|M0)         null     r54     null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.1) goto (8|M0)                          L3720                  L3720                
L3112:
(W)     mov (1|M0)               r56.0<1>:ud   0x0:uw                             
(W)     mov (1|M0)               r57.0<1>:ud   0x40:uw                             
(W)     send.slm (1|M0)          r55      r56     null:0  0x0            0x0210C500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r59.0<1>:ud   0x20:uw                             
(W)     send.slm (1|M0)          r58      r57     null:0  0x0            0x0210C500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r60      r59     null:0  0x0            0x0210C500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r61.0<1>:ud   0x60:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r62      r61     null:0  0x0            0x0210C500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r8.1<1>:f     r55.0<0;1,0>:f    r55.1<0;1,0>:f   {$12.dst}
(W)     add (1|M0)               r8.3<1>:f     r55.2<0;1,0>:f    r55.3<0;1,0>:f  
(W)     add (1|M0)               r8.2<1>:f     r8.1<0;1,0>:f     0.0:f               {F@2}
(W)     add (1|M0)               r8.7<1>:f     r55.4<0;1,0>:f    r55.5<0;1,0>:f  
(W)     add (1|M0)               r8.4<1>:f     r8.2<0;1,0>:f     r8.3<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.2<1>:f     r55.6<0;1,0>:f    r55.7<0;1,0>:f  
(W)     add (1|M0)               r9.1<1>:f     r8.4<0;1,0>:f     r8.7<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.5<1>:d     r58.2<0;1,0>:d    r58.3<0;1,0>:d   {$13.dst}
(W)     add (1|M0)               r9.6<1>:f     r60.0<0;1,0>:f    r60.1<0;1,0>:f   {$14.dst}
(W)     add (1|M0)               r9.3<1>:f     r9.1<0;1,0>:f     r9.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r50.1<1>:d    r58.4<0;1,0>:d    r58.5<0;1,0>:d   {$8.src}
(W)     add (1|M0)               r9.4<1>:d     r58.6<0;1,0>:d    r58.7<0;1,0>:d  
(W)     add (1|M0)               r37.4<1>:f    r60.2<0;1,0>:f    r60.3<0;1,0>:f  
(W)     add3 (1|M0)              r8.6<1>:d     r58.0<0;0>:d      r58.1<0;0>:d      r8.5<0>:d        {I@3}
(W)     add (1|M0)               r9.7<1>:f     r9.3<0;1,0>:f     r9.6<0;1,0>:f    {F@2}
(W)     add (1|M0)               r41.4<1>:f    r60.4<0;1,0>:f    r60.5<0;1,0>:f  
(W)     add (1|M0)               r50.2<1>:d    r62.0<0;1,0>:d    r62.1<0;1,0>:d   {$15.dst}
(W)     add (1|M0)               r37.6<1>:d    r62.2<0;1,0>:d    r62.3<0;1,0>:d  
(W)     add3 (1|M0)              r9.5<1>:d     r8.6<0;0>:d       r50.1<0;0>:d      r9.4<0>:d        {I@3}
(W)     add (1|M0)               r37.5<1>:f    r9.7<0;1,0>:f     r37.4<0;1,0>:f   {F@2}
(W)     add (1|M0)               r41.6<1>:f    r60.6<0;1,0>:f    r60.7<0;1,0>:f  
(W)     add (1|M0)               r50.3<1>:d    r62.4<0;1,0>:d    r62.5<0;1,0>:d  
(W)     add (1|M0)               r41.7<1>:d    r62.6<0;1,0>:d    r62.7<0;1,0>:d  
(W)     add3 (1|M0)              r37.7<1>:d    r9.5<0;0>:d       r50.2<0;0>:d      r37.6<0>:d       {I@3}
(W)     add (1|M0)               r41.5<1>:f    r37.5<0;1,0>:f    r41.4<0;1,0>:f   {F@2}
(W)     shl (1|M0)               r64.0<1>:ud   r3.0<0;1,0>:d     3:w              
(W)     add3 (1|M0)              r63.1<1>:d    r37.7<0;0>:d      r50.3<0;0>:d      r41.7<0>:d       {I@2}
(W)     add (1|M0)               r63.0<1>:f    r41.5<0;1,0>:f    r41.6<0;1,0>:f   {F@1}
(W)     send.ugm (1|M0)          null     r64     r63:1   a0.0        0x22009504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L3720:
        join (8|M0)                          L3736                                
L3736:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3760:
(W)     mov (16|M0)              null<1>:ud    0xD4422967:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8B6FC0B2:ud                             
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
