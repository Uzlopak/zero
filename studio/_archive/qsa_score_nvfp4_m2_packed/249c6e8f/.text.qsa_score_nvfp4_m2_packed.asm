L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r72.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r3.7<1>:f     r72.7<0;1,0>:f                   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.7<0;1,0>:d     5:w               {Compacted,F@1}
(W)     shl (1|M0)               r3.4<1>:d     r3.7<0;1,0>:d     1:w              
(W)     mov (1|M0)               r6.0<1>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r3.3<1>:d     r3.4<0;1,0>:d     1:w               {I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r5       r6      null:0  a0.0        0x22108500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.3<0;1,0>:ud    r2.2<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r4.1<1>:d     r5.0<0;1,0>:d                    {$1.dst}
(f1.0)  goto (8|M0)                          L296                  L296                
L264:
(W)     mov (1|M0)               r3.2<1>:d     0:w                              
        goto (8|M0)                          L296                  L384                
L296:
        join (8|M0)                          L384                                
L312:
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r6.0<1>:ud    r4.0<0;1,0>:d     16:w              
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r3.1<1>:d     r4.0<0;1,0>:d     1:w               {Compacted,$2.dst}
(W)     shr (1|M0)               r3.2<1>:ud    r3.1<0;1,0>:ud    2:w               {I@1}
L384:
        join (8|M0)                          L400                                
L400:
(W)     add (1|M0)               r3.1<1>:d     r4.1<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (le)f1.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud   {I@3}
(W)     shr (1|M0)               r5.1<1>:ud    r3.1<0;1,0>:ud    2:w               {I@2}
(W&f1.1) cmp (8|M0)   (le)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r2.0<0;1,0>:ud   {I@1}
(f1.1)  goto (8|M0)                          L12072                  L12072                
L472:
(W)     mov (1|M0)               r4.0<1>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.1<1>:d     r4.0<0;1,0>:d     1:w               {Compacted,F@1}
(W)     cmp (1|M0)    (le)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     shr (1|M0)               r4.1<1>:ud    r3.1<0;1,0>:ud    2:w               {I@2}
(W)     add (1|M0)               r3.1<1>:d     r4.0<0;1,0>:d     1:w               {Compacted}
(W)     shr (1|M0)               r3.1<1>:ud    r3.1<0;1,0>:ud    2:w               {I@1}
(W&~f0.0) sel (1|M0)             r3.5<1>:d     r3.2<0;1,0>:d     0:w              
(W)     cmp (1|M0)    (le)f0.1   null<1>:ud    r3.1<0;1,0>:ud    r2.0<0;1,0>:ud   {I@2}
(W)     shl (1|M0)               r3.1<1>:d     r3.7<0;1,0>:d     8:w              
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W&~f0.1) sel (1|M0)             r3.6<1>:d     r4.1<0;1,0>:d     0:w              
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
        or (8|M0)                acc0.0<1>:d   r3.1<0;1,0>:d     r4.0<1;1,0>:uw   {Compacted,I@1}
(W)     mov (1|M0)               r3.1<1>:f     -qnan(0x3F0000):f                               {I@1}
        shl (8|M0)               r64.0<1>:d    acc0.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r68      r64     null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L776                  L776                
L728:
        mov (8|M0)               r127.0<1>:d   0:w                              
        mov (8|M0)               r126.0<1>:d   0:w                              
        goto (8|M0)                          L776                  L904                
L776:
        join (8|M0)                          L904                                
L792:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        or (8|M0)                r4.0<1>:d     r64.0<1;1,0>:d    2048:w              
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r5.0<1;1,0>:ud    16:w               {$4.dst}
        bfn.0xEA (8|M0)          r127.0<1>:ud  acc0.0<1;0>:ud    r6.0<1;0>:ud      r3.1<0>:ud       {F@1} // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r126.0<1>:ud  acc0.0<1;0>:ud    r8.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L904:
        join (8|M0)                          L12072                                
L920:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    128:w               {Compacted}
(W)     cmp (8|M0)    (le)f1.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r60      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L1040                  L1040                
L992:
        mov (8|M0)               r84.0<1>:d    0:w                              
        mov (8|M0)               r83.0<1>:d    0:w                              
        goto (8|M0)                          L1040                  L1168                
L1040:
        join (8|M0)                          L1168                                
L1056:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    2176:w               {$5.src}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r5.0<1;1,0>:ud    16:w               {$6.dst}
        bfn.0xEA (8|M0)          r84.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r83.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L1168:
        join (8|M0)                          L12072                                
L1184:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    256:w               {Compacted,$5.src}
(W)     cmp (8|M0)    (le)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r56      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L1304                  L1304                
L1256:
        mov (8|M0)               r82.0<1>:d    0:w                              
        mov (8|M0)               r81.0<1>:d    0:w                              
        goto (8|M0)                          L1304                  L1432                
L1304:
        join (8|M0)                          L1432                                
L1320:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    2304:w               {$7.src}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22403500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r5.0<1;1,0>:ud    16:w               {$8.dst}
        bfn.0xEA (8|M0)          r82.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r81.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L1432:
        join (8|M0)                          L12072                                
L1448:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    384:w               {Compacted,$7.src}
(W)     cmp (8|M0)    (le)f0.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r52      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L1568                  L1568                
L1520:
        mov (8|M0)               r80.0<1>:d    0:w                              
        mov (8|M0)               r79.0<1>:d    0:w                              
        goto (8|M0)                          L1568                  L1696                
L1568:
        join (8|M0)                          L1696                                
L1584:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    2432:w              
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$10.dst}
        bfn.0xEA (8|M0)          r80.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r79.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L1696:
        join (8|M0)                          L12072                                
L1712:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        or (8|M0)                r4.0<1>:d     r64.0<1;1,0>:d    512:w               {Compacted,$9.src}
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r48      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L1832                  L1832                
L1784:
        mov (8|M0)               r78.0<1>:d    0:w                              
        mov (8|M0)               r77.0<1>:d    0:w                              
        goto (8|M0)                          L1832                  L1960                
L1832:
        join (8|M0)                          L1960                                
L1848:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        or (8|M0)                r8.0<1>:d     r64.0<1;1,0>:d    2560:w              
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$12.dst}
        bfn.0xEA (8|M0)          r78.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r77.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L1960:
        join (8|M0)                          L12072                                
L1976:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    640:w               {Compacted,$11.src}
(W)     cmp (8|M0)    (le)f1.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r44      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L2096                  L2096                
L2048:
        mov (8|M0)               r76.0<1>:d    0:w                              
        mov (8|M0)               r75.0<1>:d    0:w                              
        goto (8|M0)                          L2096                  L2224                
L2096:
        join (8|M0)                          L2224                                
L2112:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    2688:w              
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$14.dst}
        bfn.0xEA (8|M0)          r76.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r75.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L2224:
        join (8|M0)                          L12072                                
L2240:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    768:w               {Compacted,$13.src}
(W)     cmp (8|M0)    (le)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r40      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L2360                  L2360                
L2312:
        mov (8|M0)               r74.0<1>:d    0:w                              
        mov (8|M0)               r73.0<1>:d    0:w                              
        goto (8|M0)                          L2360                  L2488                
L2360:
        join (8|M0)                          L2488                                
L2376:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    2816:w              
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r74.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r73.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L2488:
        join (8|M0)                          L12072                                
L2504:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    896:w               {Compacted,$15.src}
(W)     cmp (8|M0)    (le)f0.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r36      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L2624                  L2624                
L2576:
        mov (8|M0)               r86.0<1>:d    0:w                              
        mov (8|M0)               r85.0<1>:d    0:w                              
        goto (8|M0)                          L2624                  L2752                
L2624:
        join (8|M0)                          L2752                                
L2640:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    2944:w              
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$2.dst}
        bfn.0xEA (8|M0)          r86.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r85.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L2752:
        join (8|M0)                          L12072                                
L2768:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        or (8|M0)                r4.0<1>:d     r64.0<1;1,0>:d    1024:w               {Compacted,$1.src}
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r32      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L2888                  L2888                
L2840:
        mov (8|M0)               r88.0<1>:d    0:w                              
        mov (8|M0)               r87.0<1>:d    0:w                              
        goto (8|M0)                          L2888                  L3016                
L2888:
        join (8|M0)                          L3016                                
L2904:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        or (8|M0)                r8.0<1>:d     r64.0<1;1,0>:d    3072:w              
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$6.dst}
        bfn.0xEA (8|M0)          r88.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r87.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L3016:
        join (8|M0)                          L12072                                
L3032:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    1152:w               {Compacted,$4.src}
(W)     cmp (8|M0)    (le)f1.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r28      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L3152                  L3152                
L3104:
        mov (8|M0)               r90.0<1>:d    0:w                              
        mov (8|M0)               r89.0<1>:d    0:w                              
        goto (8|M0)                          L3152                  L3280                
L3152:
        join (8|M0)                          L3280                                
L3168:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    3200:w              
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$10.dst}
        bfn.0xEA (8|M0)          r90.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r89.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L3280:
        join (8|M0)                          L12072                                
L3296:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    1280:w               {Compacted,$8.src}
(W)     cmp (8|M0)    (le)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r24      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L3416                  L3416                
L3368:
        mov (8|M0)               r92.0<1>:d    0:w                              
        mov (8|M0)               r91.0<1>:d    0:w                              
        goto (8|M0)                          L3416                  L3544                
L3416:
        join (8|M0)                          L3544                                
L3432:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    3328:w              
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$14.dst}
        bfn.0xEA (8|M0)          r92.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r91.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L3544:
        join (8|M0)                          L12072                                
L3560:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    1408:w               {Compacted,$12.src}
(W)     cmp (8|M0)    (le)f0.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r20      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L3680                  L3680                
L3632:
        mov (8|M0)               r94.0<1>:d    0:w                              
        mov (8|M0)               r93.0<1>:d    0:w                              
        goto (8|M0)                          L3680                  L3808                
L3680:
        join (8|M0)                          L3808                                
L3696:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    3456:w              
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$2.dst}
        bfn.0xEA (8|M0)          r94.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r93.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L3808:
        join (8|M0)                          L12072                                
L3824:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        or (8|M0)                r4.0<1>:d     r64.0<1;1,0>:d    1536:w               {Compacted,$0.src}
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r16      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L3944                  L3944                
L3896:
        mov (8|M0)               r96.0<1>:d    0:w                              
        mov (8|M0)               r95.0<1>:d    0:w                              
        goto (8|M0)                          L3944                  L4072                
L3944:
        join (8|M0)                          L4072                                
L3960:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        or (8|M0)                r8.0<1>:d     r64.0<1;1,0>:d    3584:w              
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$10.dst}
        bfn.0xEA (8|M0)          r96.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r95.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L4072:
        join (8|M0)                          L12072                                
L4088:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    1664:w               {Compacted,$6.src}
(W)     cmp (8|M0)    (le)f1.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r12      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L4208                  L4208                
L4160:
        mov (8|M0)               r98.0<1>:d    0:w                              
        mov (8|M0)               r97.0<1>:d    0:w                              
        goto (8|M0)                          L4208                  L4336                
L4208:
        join (8|M0)                          L4336                                
L4224:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    3712:w              
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$2.dst}
        bfn.0xEA (8|M0)          r98.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r97.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L4336:
        join (8|M0)                          L12072                                
L4352:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    1792:w               {Compacted,$14.src}
(W)     cmp (8|M0)    (le)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r8       r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L4472                  L4472                
L4424:
        mov (8|M0)               r100.0<1>:d   0:w                              
        mov (8|M0)               r99.0<1>:d    0:w                              
        goto (8|M0)                          L4472                  L4600                
L4472:
        join (8|M0)                          L4600                                
L4488:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r65.0<1>:d    r64.0<1;1,0>:d    3840:w              
        send.ugm (8|M0)          r4       r65     null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$2.dst}
        bfn.0xEA (8|M0)          r100.0<1>:ud  acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r99.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L4600:
        join (8|M0)                          L12072                                
L4616:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r65.0<1>:d    r64.0<1;1,0>:d    1920:w               {Compacted}
(W)     cmp (8|M0)    (le)f0.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
        send.ugm (8|M0)          r4       r65     null:0  a0.0        0x22403500           {ExBSO,A@2,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L4736                  L4736                
L4688:
        mov (8|M0)               r102.0<1>:d   0:w                              
        mov (8|M0)               r101.0<1>:d   0:w                              
        goto (8|M0)                          L4736                  L4864                
L4736:
        join (8|M0)                          L4864                                
L4752:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r101.0<1>:d   r64.0<1;1,0>:d    3968:w              
        send.ugm (8|M0)          r64      r101    null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r64.0<1;1,0>:ud   16:w               {$3.dst}
        bfn.0xEA (8|M0)          r102.0<1>:ud  acc0.0<1;0>:ud    r65.0<1;0>:ud     r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r66.0<1;1,0>:ud   16:w              
        bfn.0xEA (8|M0)          r101.0<1>:ud  acc0.0<1;0>:ud    r67.0<1;0>:ud     r3.1<0>:ud       // s0|s1&s2
L4864:
        join (8|M0)                          L12072                                
L4880:
(W)     shl (1|M0)               r3.1<1>:d     r72.1<0;1,0>:d    4:w               {Compacted}
(W)     sel (1|M0)    (ge)f0.0   r3.2<1>:ud    r3.6<0;1,0>:ud    r3.5<0;1,0>:ud  
(W)     add (1|M0)               r3.1<1>:d     r72.8<0;1,0>:ub   r3.1<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.1<0;1,0>:ud    r3.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L12072                  L12072                
L4952:
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r103.0<1>:d   r3.1<0;1,0>:d     7:w               {Compacted}
        and (8|M0)               r117.0<1>:d   r71.0<1;1,0>:d    -65536:d               {$3.dst}
        and (8|M0)               r116.0<1>:d   r68.0<1;1,0>:d    -65536:d              
        sync.allrd                           ($2,$5,$7)                
(W)     send.ugm (1|M0)          r64      r103    null:0  a0.0        0x2240E500           {ExBSO,A@3,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        shl (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    20:w               {Compacted,$3.dst}
        and (8|M0)    (eq)f1.1   null<1>:d     r64.0<1;1,0>:d    128:w              
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   133169152:d               {I@2}
        and (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    0x8000:uw             
        mul (8|M0)               r104.0<1>:f   r103.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@2}
        and (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    127:w               {Compacted,F@1}
(~f1.1) mov (8|M0)               r104.0<1>:f   -r104.0<1;1,0>:f                
        cmp (8|M0)    (eq)f1.0   null<1>:d     r103.0<1;1,0>:d   127:w               {I@1}
        shl (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    12:w               {Compacted}
        and (8|M0)    (eq)f1.1   null<1>:d     r64.0<1;1,0>:d    8388608:d               {F@1}
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   133169152:d               {I@2}
(~f1.0) sel (8|M0)               acc0.0<1>:f   r104.0<1;1,0>:f   qnan(0x3FFFFF):f              
        mul (8|M0)               r104.0<1>:f   r103.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@1}
        and (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    32512:w               {F@1}
(~f0.1) mov (8|M0)               r104.0<1>:f   -r104.0<1;1,0>:f                
        cmp (8|M0)    (eq)f0.0   null<1>:d     r103.0<1;1,0>:d   32512:w               {I@1}
        shl (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    4:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:d     r64.0<1;1,0>:d    0:w               {F@1}
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   133169152:d               {I@2}
(~f0.0) sel (8|M0)               acc1.0<1>:f   r104.0<1;1,0>:f   qnan(0x3FFFFF):f              
        mul (8|M0)               r104.0<1>:f   r103.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@1}
        and (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    8323072:d               {F@1}
(~f1.1) mov (8|M0)               r104.0<1>:f   -r104.0<1;1,0>:f                
        cmp (8|M0)    (eq)f1.0   null<1>:d     r103.0<1;1,0>:d   8323072:d               {I@1}
        shr (8|M0)               r103.0<1>:ud  r64.0<1;1,0>:ud   4:w              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    2130706432:d              
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   133169152:d               {I@2}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    2130706432:d               {I@2}
        mul (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@2}
        shl (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    20:w               {Compacted}
(f0.1)  mov (8|M0)               r103.0<1>:f   -r103.0<1;1,0>:f                 {F@1}
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r65.0<1;1,0>:d    128:w              
(~f0.0) sel (8|M0)               acc2.0<1>:f   r103.0<1;1,0>:f   qnan(0x3FFFFF):f               {F@1}
        mul (8|M0)               r103.0<1>:f   r64.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@2}
        and (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    127:w               {Compacted,F@1}
(~f1.0) sel (8|M0)               acc3.0<1>:f   r104.0<1;1,0>:f   qnan(0x3FFFFF):f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    127:w               {A@1}
        shl (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    12:w               {Compacted}
(~f1.1) mov (8|M0)               r103.0<1>:f   -r103.0<1;1,0>:f                
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r65.0<1;1,0>:d    0x8000:uw             
(~f1.0) sel (8|M0)               r110.0<1>:f   r103.0<1;1,0>:f   qnan(0x3FFFFF):f               {F@1}
        mul (8|M0)               r103.0<1>:f   r64.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@2}
        and (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    32512:w               {F@1}
(~f0.1) mov (8|M0)               r103.0<1>:f   -r103.0<1;1,0>:f                
        cmp (8|M0)    (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    32512:w               {I@1}
        shl (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    4:w               {Compacted}
        and (8|M0)    (eq)f1.1   null<1>:d     r65.0<1;1,0>:d    8388608:d              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@2}
(~f0.0) sel (8|M0)               r109.0<1>:f   r103.0<1;1,0>:f   qnan(0x3FFFFF):f               {F@1}
        mul (8|M0)               r103.0<1>:f   r64.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@1}
        and (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    8323072:d               {F@1}
(~f1.1) mov (8|M0)               r103.0<1>:f   -r103.0<1;1,0>:f                
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    8323072:d               {I@1}
        shr (8|M0)               r64.0<1>:ud   r65.0<1;1,0>:ud   4:w              
        cmp (8|M0)    (lt)f0.1   null<1>:d     r65.0<1;1,0>:d    0:w              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@2}
(~f1.0) sel (8|M0)               r108.0<1>:f   r103.0<1;1,0>:f   qnan(0x3FFFFF):f               {F@1}
        mul (8|M0)               r103.0<1>:f   r64.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@1}
        and (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    2130706432:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r66.0<1;1,0>:d    128:w              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    2130706432:d               {I@2}
        shl (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    20:w               {Compacted}
(f0.1)  mov (8|M0)               r103.0<1>:f   -r103.0<1;1,0>:f                
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r66.0<1;1,0>:d    0x8000:uw              {F@1}
        mul (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@2}
        and (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    127:w               {Compacted,F@1}
(~f1.1) mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    127:w               {I@1}
        shl (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    12:w               {Compacted}
(~f0.0) sel (8|M0)               r107.0<1>:f   r103.0<1;1,0>:f   qnan(0x3FFFFF):f              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@1}
(~f1.0) sel (8|M0)               r106.0<1>:f   r65.0<1;1,0>:f    qnan(0x3FFFFF):f               {F@2}
        mul (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@1}
        and (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    32512:w               {F@1}
(~f0.1) mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    32512:w               {I@1}
        shl (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    4:w               {Compacted}
        and (8|M0)    (eq)f1.1   null<1>:d     r66.0<1;1,0>:d    8388608:d              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@2}
(~f0.0) sel (8|M0)               r105.0<1>:f   r65.0<1;1,0>:f    qnan(0x3FFFFF):f               {F@1}
        mul (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@1}
        and (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    8323072:d               {F@1}
(~f1.1) mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    8323072:d               {I@1}
        shr (8|M0)               r64.0<1>:ud   r66.0<1;1,0>:ud   4:w              
        cmp (8|M0)    (lt)f0.1   null<1>:d     r66.0<1;1,0>:d    0:w              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@2}
(~f1.0) sel (8|M0)               r104.0<1>:f   r65.0<1;1,0>:f    qnan(0x3FFFFF):f               {F@1}
        mul (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@1}
        and (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    2130706432:d               {F@1}
(f0.1)  mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    2130706432:d               {I@1}
        shl (8|M0)               r64.0<1>:d    r67.0<1;1,0>:d    20:w               {Compacted}
        and (8|M0)    (eq)f1.1   null<1>:d     r67.0<1;1,0>:d    128:w              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@2}
(~f0.0) sel (8|M0)               r103.0<1>:f   r65.0<1;1,0>:f    qnan(0x3FFFFF):f               {F@1}
        mul (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@1}
        and (8|M0)               r64.0<1>:d    r67.0<1;1,0>:d    127:w               {Compacted,F@1}
(~f1.1) mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    127:w               {I@1}
        shl (8|M0)               r64.0<1>:d    r67.0<1;1,0>:d    12:w               {Compacted}
        and (8|M0)    (eq)f1.1   null<1>:d     r67.0<1;1,0>:d    8388608:d               {F@1}
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@2}
(~f1.0) sel (8|M0)               r66.0<1>:f    r65.0<1;1,0>:f    qnan(0x3FFFFF):f              
        mul (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@1}
        and (8|M0)               r64.0<1>:d    r67.0<1;1,0>:d    32512:w               {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r67.0<1;1,0>:d    0x8000:uw             
        cmp (8|M0)    (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    32512:w               {I@2}
        shl (8|M0)               r64.0<1>:d    r67.0<1;1,0>:d    4:w               {Compacted}
        mul (8|M0)               r117.0<1>:f   acc2.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted}
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@1}
(~f0.1) mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                 
        mul (8|M0)               r115.0<1>:f   r64.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@1}
        and (8|M0)               r64.0<1>:d    r67.0<1;1,0>:d    8323072:d               {F@1}
(~f1.1) mov (8|M0)               r115.0<1>:f   -r115.0<1;1,0>:f                
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    8323072:d               {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:d     r67.0<1;1,0>:d    0:w              
(~f0.0) sel (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    qnan(0x3FFFFF):f              
(~f1.0) sel (8|M0)               r64.0<1>:f    r115.0<1;1,0>:f   qnan(0x3FFFFF):f               {A@2}
        shr (8|M0)               r115.0<1>:ud  r67.0<1;1,0>:ud   4:w               {F@1}
        and (8|M0)               r67.0<1>:d    r67.0<1;1,0>:d    2130706432:d              
        and (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   133169152:d               {I@2}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r67.0<1;1,0>:d    2130706432:d               {I@2}
        mul (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@2}
        and (8|M0)               r67.0<1>:d    r70.0<1;1,0>:d    -65536:d              
(f0.1)  mov (8|M0)               r115.0<1>:f   -r115.0<1;1,0>:f                 {F@1}
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     acc3.0<1;0>:f     r67.0<1>:f       {Compacted,I@1}
(~f0.0) sel (8|M0)               r125.0<1>:f   r115.0<1;1,0>:f   qnan(0x3FFFFF):f               {F@2}
        and (8|M0)               r115.0<1>:d   r69.0<1;1,0>:d    -65536:d               {F@1}
        and (8|M0)               r117.0<1>:d   r126.0<1;1,0>:d   -65536:d              
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc1.0<1;0>:f     r115.0<1>:f      {Compacted,I@2}
        mul (8|M0)               r117.0<1>:f   acc2.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted,I@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc0.0<1;0>:f     r116.0<1>:f      {Compacted,F@2}
        and (8|M0)               r115.0<1>:d   r127.0<1;1,0>:d   -65536:d              
        add (8|M0)               r124.0<1>:f   r67.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        shl (8|M0)               r67.0<1>:d    r126.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r116.0<1>:d   r127.0<1;1,0>:d   16:w               {Compacted}
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     acc3.0<1;0>:f     r67.0<1>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$11.dst}
        and (8|M0)               r117.0<1>:d   r51.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc1.0<1;0>:f     r115.0<1>:f      {Compacted}
        mul (8|M0)               r117.0<1>:f   acc2.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted,I@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc0.0<1;0>:f     r116.0<1>:f      {Compacted,F@2}
        and (8|M0)               r115.0<1>:d   r49.0<1;1,0>:d    -65536:d              
        add (8|M0)               r123.0<1>:f   r67.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        and (8|M0)               r67.0<1>:d    r50.0<1;1,0>:d    -65536:d               {F@1}
        and (8|M0)               r116.0<1>:d   r48.0<1;1,0>:d    -65536:d              
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     acc3.0<1;0>:f     r67.0<1>:f       {Compacted,I@2}
        and (8|M0)               r117.0<1>:d   r77.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc1.0<1;0>:f     r115.0<1>:f      {Compacted}
        mul (8|M0)               r117.0<1>:f   acc2.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted,I@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc0.0<1;0>:f     r116.0<1>:f      {Compacted,F@2}
        and (8|M0)               r115.0<1>:d   r78.0<1;1,0>:d    -65536:d              
        add (8|M0)               r122.0<1>:f   r67.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        shl (8|M0)               r67.0<1>:d    r77.0<1;1,0>:d    16:w               {Compacted,F@1}
        shl (8|M0)               r116.0<1>:d   r78.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     acc3.0<1;0>:f     r67.0<1>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$4.dst}
        and (8|M0)               r117.0<1>:d   r35.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc1.0<1;0>:f     r115.0<1>:f      {Compacted}
        mul (8|M0)               r117.0<1>:f   acc2.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted,I@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc0.0<1;0>:f     r116.0<1>:f      {Compacted,F@2}
        and (8|M0)               r115.0<1>:d   r33.0<1;1,0>:d    -65536:d              
        add (8|M0)               r121.0<1>:f   r67.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        and (8|M0)               r67.0<1>:d    r34.0<1;1,0>:d    -65536:d               {F@1}
        and (8|M0)               r116.0<1>:d   r32.0<1;1,0>:d    -65536:d              
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     acc3.0<1;0>:f     r67.0<1>:f       {Compacted,I@2}
        and (8|M0)               r117.0<1>:d   r87.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc1.0<1;0>:f     r115.0<1>:f      {Compacted}
        mul (8|M0)               r117.0<1>:f   acc2.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted,I@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc0.0<1;0>:f     r116.0<1>:f      {Compacted,F@2}
        and (8|M0)               r115.0<1>:d   r88.0<1;1,0>:d    -65536:d              
        add (8|M0)               r120.0<1>:f   r67.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        shl (8|M0)               r67.0<1>:d    r87.0<1;1,0>:d    16:w               {Compacted,F@1}
        shl (8|M0)               r116.0<1>:d   r88.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     acc3.0<1;0>:f     r67.0<1>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$6.dst}
        and (8|M0)               r117.0<1>:d   r19.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc1.0<1;0>:f     r115.0<1>:f      {Compacted}
        mul (8|M0)               r117.0<1>:f   acc2.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted,I@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc0.0<1;0>:f     r116.0<1>:f      {Compacted,F@2}
        and (8|M0)               r115.0<1>:d   r17.0<1;1,0>:d    -65536:d              
        add (8|M0)               r119.0<1>:f   r67.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        and (8|M0)               r67.0<1>:d    r18.0<1;1,0>:d    -65536:d               {F@1}
        and (8|M0)               r116.0<1>:d   r16.0<1;1,0>:d    -65536:d              
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     acc3.0<1;0>:f     r67.0<1>:f       {Compacted,I@2}
        shl (8|M0)               r117.0<1>:d   r96.0<1;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc1.0<1;0>:f     r115.0<1>:f      {Compacted}
        shl (8|M0)               r115.0<1>:d   r95.0<1;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc0.0<1;0>:f     r116.0<1>:f      {Compacted,I@3}
        and (8|M0)               r116.0<1>:d   r96.0<1;1,0>:d    -65536:d               {F@1}
        add (8|M0)               r118.0<1>:f   r67.0<1;1,0>:f    0.0:f               {Compacted}
        and (8|M0)               r67.0<1>:d    r95.0<1;1,0>:d    -65536:d               {F@1}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r67.0<1;1,0>:f   {Compacted,I@1}
        and (8|M0)               r111.0<1>:d   r62.0<1;1,0>:d    -65536:d               {$5.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r115.0<1>:f     
        and (8|M0)               r112.0<1>:d   r61.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r116.0<1>:f     
        and (8|M0)               r115.0<1>:d   r83.0<1;1,0>:d    -65536:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r117.0<1>:f     
        and (8|M0)               r114.0<1>:d   r63.0<1;1,0>:d    -65536:d              
        and (8|M0)               r113.0<1>:d   r60.0<1;1,0>:d    -65536:d              
        mul (8|M0)               acc1.0<1>:f   r107.0<1;1,0>:f   r114.0<1;1,0>:f  {Compacted,I@2}
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r115.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r108.0<1;0>:f     r111.0<1>:f     
        sync.nop                             null                             {Compacted,$13.dst}
        and (8|M0)               r116.0<1>:d   r47.0<1;1,0>:d    -65536:d               {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r109.0<1;0>:f     r112.0<1>:f     
        shl (8|M0)               r112.0<1>:d   r83.0<1;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r110.0<1;0>:f     r113.0<1>:f      {I@3}
        and (8|M0)               r113.0<1>:d   r84.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r112.0<1>:f      {I@2}
        shl (8|M0)               r114.0<1>:d   r84.0<1;1,0>:d    16:w               {Compacted}
        mul (8|M0)               acc3.0<1>:f   r107.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r109.0<1;0>:f     r113.0<1>:f      {I@2}
        and (8|M0)               r113.0<1>:d   r46.0<1;1,0>:d    -65536:d               {F@1}
        and (8|M0)               r117.0<1>:d   r75.0<1;1,0>:d    -65536:d              
        mad (8|M0)               r112.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r114.0<1>:f      {I@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r108.0<1;0>:f     r113.0<1>:f      {I@2}
        and (8|M0)               r114.0<1>:d   r45.0<1;1,0>:d    -65536:d               {F@2}
        and (8|M0)               r115.0<1>:d   r44.0<1;1,0>:d    -65536:d              
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted,I@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r109.0<1;0>:f     r114.0<1>:f      {I@2}
        shl (8|M0)               r114.0<1>:d   r75.0<1;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               r113.0<1>:f   acc3.0<1;0>:f     r110.0<1;0>:f     r115.0<1>:f      {I@2}
        and (8|M0)               r115.0<1>:d   r76.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r114.0<1>:f      {I@2}
        shl (8|M0)               r116.0<1>:d   r76.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r109.0<1;0>:f     r115.0<1>:f      {I@2}
        sync.nop                             null                             {Compacted,$8.dst}
        and (8|M0)               r115.0<1>:d   r30.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r116.0<1>:f      {I@2}
        and (8|M0)               r116.0<1>:d   r29.0<1;1,0>:d    -65536:d               {F@1}
        add (8|M0)               r114.0<1>:f   r121.0<1;1,0>:f   acc2.0<1;1,0>:f 
        and (8|M0)               r121.0<1>:d   r31.0<1;1,0>:d    -65536:d               {F@1}
        and (8|M0)               r117.0<1>:d   r28.0<1;1,0>:d    -65536:d              
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r121.0<1;1,0>:f  {Compacted,I@2}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r115.0<1>:f     
        and (8|M0)               r121.0<1>:d   r89.0<1;1,0>:d    -65536:d               {F@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r109.0<1;0>:f     r116.0<1>:f     
        shl (8|M0)               r116.0<1>:d   r89.0<1;1,0>:d    16:w               {Compacted,F@1}
        mul (8|M0)               acc3.0<1>:f   r107.0<1;1,0>:f   r121.0<1;1,0>:f  {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r117.0<1>:f     
        and (8|M0)               r117.0<1>:d   r90.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r108.0<1;0>:f     r116.0<1>:f      {I@2}
        add (8|M0)               r115.0<1>:f   r120.0<1;1,0>:f   acc2.0<1;1,0>:f 
        and (8|M0)               r121.0<1>:d   r15.0<1;1,0>:d    -65536:d               {$14.dst}
        shl (8|M0)               r120.0<1>:d   r90.0<1;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r109.0<1;0>:f     r117.0<1>:f      {I@3}
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r121.0<1;1,0>:f  {Compacted,I@2}
        and (8|M0)               r117.0<1>:d   r14.0<1;1,0>:d    -65536:d               {F@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r110.0<1;0>:f     r120.0<1>:f      {I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r117.0<1>:f      {I@1}
        add (8|M0)               r116.0<1>:f   r119.0<1;1,0>:f   acc3.0<1;1,0>:f 
        and (8|M0)               r119.0<1>:d   r13.0<1;1,0>:d    -65536:d               {F@1}
        and (8|M0)               r120.0<1>:d   r12.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r109.0<1;0>:f     r119.0<1>:f      {I@2}
        and (8|M0)               r119.0<1>:d   r98.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r120.0<1>:f      {I@2}
        shl (8|M0)               r120.0<1>:d   r98.0<1;1,0>:d    16:w               {Compacted,F@1}
        add (8|M0)               r121.0<1>:f   r118.0<1;1,0>:f   acc2.0<1;1,0>:f 
        and (8|M0)               r117.0<1>:d   r97.0<1;1,0>:d    -65536:d              
        shl (8|M0)               r118.0<1>:d   r97.0<1;1,0>:d    16:w               {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted,I@2}
        add (8|M0)               acc1.0<1>:f   r124.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r118.0<1>:f      {I@1}
        sync.nop                             null                             {Compacted,$7.dst}
        and (8|M0)               r108.0<1>:d   r56.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r109.0<1;0>:f     r119.0<1>:f     
        and (8|M0)               r109.0<1>:d   r59.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r120.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r103.0<1;1,0>:f   r109.0<1;1,0>:f  {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        and (8|M0)               r67.0<1>:d    r58.0<1;1,0>:d    -65536:d              
        and (8|M0)               r107.0<1>:d   r57.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r104.0<1;0>:f     r67.0<1>:f       {I@2}
        and (8|M0)               r110.0<1>:d   r81.0<1;1,0>:d    -65536:d               {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r105.0<1;0>:f     r107.0<1>:f      {I@2}
        shl (8|M0)               r107.0<1>:d   r81.0<1;1,0>:d    16:w               {Compacted,F@1}
        mul (8|M0)               acc3.0<1>:f   r103.0<1;1,0>:f   r110.0<1;1,0>:f  {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r108.0<1>:f     
        and (8|M0)               r108.0<1>:d   r82.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r104.0<1;0>:f     r107.0<1>:f      {I@2}
        add (8|M0)               r67.0<1>:f    acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        and (8|M0)               r111.0<1>:d   r43.0<1;1,0>:d    -65536:d               {$15.dst}
        shl (8|M0)               r109.0<1>:d   r82.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r105.0<1;0>:f     r108.0<1>:f      {I@3}
        mul (8|M0)               acc3.0<1>:f   r103.0<1;1,0>:f   r111.0<1;1,0>:f  {Compacted,I@2}
        and (8|M0)               r108.0<1>:d   r42.0<1;1,0>:d    -65536:d               {F@2}
        add (8|M0)               acc1.0<1>:f   r123.0<1;1,0>:f   r112.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r109.0<1>:f      {I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r104.0<1;0>:f     r108.0<1>:f      {I@1}
        and (8|M0)               r109.0<1>:d   r41.0<1;1,0>:d    -65536:d               {F@2}
        and (8|M0)               r110.0<1>:d   r40.0<1;1,0>:d    -65536:d              
        add (8|M0)               r107.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r105.0<1;0>:f     r109.0<1>:f      {I@2}
        and (8|M0)               r112.0<1>:d   r73.0<1;1,0>:d    -65536:d              
        add (8|M0)               acc3.0<1>:f   r122.0<1;1,0>:f   r113.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r109.0<1>:d   r73.0<1;1,0>:d    16:w               {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r110.0<1>:f      {I@3}
        mul (8|M0)               acc1.0<1>:f   r103.0<1;1,0>:f   r112.0<1;1,0>:f  {Compacted,I@2}
        and (8|M0)               r110.0<1>:d   r74.0<1;1,0>:d    -65536:d               {F@2}
        add (8|M0)               r108.0<1>:f   acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r104.0<1;0>:f     r109.0<1>:f      {I@2}
        and (8|M0)               r113.0<1>:d   r27.0<1;1,0>:d    -65536:d               {$12.dst}
        shl (8|M0)               r111.0<1>:d   r74.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r105.0<1;0>:f     r110.0<1>:f      {I@3}
        mul (8|M0)               acc3.0<1>:f   r103.0<1;1,0>:f   r113.0<1;1,0>:f  {Compacted,I@2}
        and (8|M0)               r110.0<1>:d   r26.0<1;1,0>:d    -65536:d               {F@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r106.0<1;0>:f     r111.0<1>:f      {I@2}
        and (8|M0)               r111.0<1>:d   r25.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r104.0<1;0>:f     r110.0<1>:f      {I@2}
        and (8|M0)               r112.0<1>:d   r24.0<1;1,0>:d    -65536:d              
        add (8|M0)               r109.0<1>:f   r114.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r105.0<1;0>:f     r111.0<1>:f      {I@2}
        and (8|M0)               r114.0<1>:d   r91.0<1;1,0>:d    -65536:d               {F@2}
        shl (8|M0)               r111.0<1>:d   r91.0<1;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r106.0<1;0>:f     r112.0<1>:f      {I@3}
        mul (8|M0)               acc1.0<1>:f   r103.0<1;1,0>:f   r114.0<1;1,0>:f  {Compacted,I@2}
        and (8|M0)               r112.0<1>:d   r92.0<1;1,0>:d    -65536:d               {F@2}
        add (8|M0)               r110.0<1>:f   r115.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r104.0<1;0>:f     r111.0<1>:f      {I@2}
        sync.nop                             null                             {Compacted,$10.dst}
        and (8|M0)               r115.0<1>:d   r11.0<1;1,0>:d    -65536:d               {F@2}
        shl (8|M0)               r113.0<1>:d   r92.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r105.0<1;0>:f     r112.0<1>:f      {I@3}
        mul (8|M0)               acc3.0<1>:f   r103.0<1;1,0>:f   r115.0<1;1,0>:f  {Compacted,I@2}
        and (8|M0)               r112.0<1>:d   r10.0<1;1,0>:d    -65536:d               {F@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r106.0<1;0>:f     r113.0<1>:f      {I@2}
        and (8|M0)               r113.0<1>:d   r9.0<1;1,0>:d     -65536:d               {F@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r104.0<1;0>:f     r112.0<1>:f      {I@2}
        and (8|M0)               r114.0<1>:d   r8.0<1;1,0>:d     -65536:d              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r105.0<1;0>:f     r113.0<1>:f      {I@2}
        and (8|M0)               r113.0<1>:d   r99.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r106.0<1;0>:f     r114.0<1>:f      {I@2}
        shl (8|M0)               r114.0<1>:d   r99.0<1;1,0>:d    16:w               {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r103.0<1;1,0>:f   r113.0<1;1,0>:f  {Compacted,I@2}
        and (8|M0)               r115.0<1>:d   r100.0<1;1,0>:d   -65536:d              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r104.0<1;0>:f     r114.0<1>:f      {I@2}
        add (8|M0)               r111.0<1>:f   r116.0<1;1,0>:f   acc1.0<1;1,0>:f 
        shl (8|M0)               r116.0<1>:d   r100.0<1;1,0>:d   16:w               {Compacted,F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r105.0<1;0>:f     r115.0<1>:f      {I@2}
        and (8|M0)               r104.0<1>:d   r54.0<1;1,0>:d    -65536:d               {$9.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r116.0<1>:f      {I@2}
        and (8|M0)               r105.0<1>:d   r53.0<1;1,0>:d    -65536:d               {F@2}
        add (8|M0)               r120.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        and (8|M0)               r103.0<1>:d   r55.0<1;1,0>:d    -65536:d              
        and (8|M0)               r106.0<1>:d   r52.0<1;1,0>:d    -65536:d               {F@2}
        mul (8|M0)               acc2.0<1>:f   r125.0<1;1,0>:f   r103.0<1;1,0>:f  {Compacted,I@2}
        add (8|M0)               r112.0<1>:f   r121.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r104.0<1>:f     
        and (8|M0)               r104.0<1>:d   r79.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r105.0<1>:f     
        shl (8|M0)               r105.0<1>:d   r79.0<1;1,0>:d    16:w               {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   r125.0<1;1,0>:f   r104.0<1;1,0>:f  {Compacted,I@2}
        mad (8|M0)               r119.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r106.0<1>:f     
        and (8|M0)               r106.0<1>:d   r80.0<1;1,0>:d    -65536:d               {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r105.0<1>:f      {I@2}
        sync.nop                             null                             {Compacted,$1.dst}
        and (8|M0)               r105.0<1>:d   r39.0<1;1,0>:d    -65536:d               {F@1}
        shl (8|M0)               r103.0<1>:d   r80.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r106.0<1>:f      {I@3}
        mul (8|M0)               acc1.0<1>:f   r125.0<1;1,0>:f   r105.0<1;1,0>:f  {Compacted,I@2}
        and (8|M0)               r106.0<1>:d   r38.0<1;1,0>:d    -65536:d               {F@2}
        mad (8|M0)               r118.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r103.0<1>:f      {I@2}
        and (8|M0)               r104.0<1>:d   r37.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r64.0<1;0>:f      r106.0<1>:f      {I@2}
        and (8|M0)               r106.0<1>:d   r85.0<1;1,0>:d    -65536:d               {F@1}
        and (8|M0)               r103.0<1>:d   r36.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r65.0<1;0>:f      r104.0<1>:f      {I@3}
        mul (8|M0)               acc3.0<1>:f   r125.0<1;1,0>:f   r106.0<1;1,0>:f  {Compacted,I@2}
        shl (8|M0)               r105.0<1>:d   r85.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r103.0<1>:f      {I@2}
        and (8|M0)               r104.0<1>:d   r86.0<1;1,0>:d    -65536:d               {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r64.0<1;0>:f      r105.0<1>:f      {I@2}
        shl (8|M0)               r103.0<1>:d   r86.0<1;1,0>:d    16:w               {Compacted,F@2}
        and (8|M0)               r106.0<1>:d   r23.0<1;1,0>:d    -65536:d               {$0.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r104.0<1>:f      {I@3}
        mul (8|M0)               acc2.0<1>:f   r125.0<1;1,0>:f   r106.0<1;1,0>:f  {Compacted,I@1}
        mad (8|M0)               r116.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r103.0<1>:f     
        and (8|M0)               r103.0<1>:d   r22.0<1;1,0>:d    -65536:d               {F@1}
        and (8|M0)               r104.0<1>:d   r21.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r103.0<1>:f      {I@2}
        and (8|M0)               r105.0<1>:d   r20.0<1;1,0>:d    -65536:d              
        and (8|M0)               r106.0<1>:d   r93.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r104.0<1>:f      {I@3}
        mul (8|M0)               acc0.0<1>:f   r125.0<1;1,0>:f   r106.0<1;1,0>:f  {Compacted,I@1}
        mad (8|M0)               r115.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r105.0<1>:f     
        shl (8|M0)               r103.0<1>:d   r93.0<1;1,0>:d    16:w               {Compacted,F@4}
        and (8|M0)               r104.0<1>:d   r94.0<1;1,0>:d    -65536:d               {F@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r103.0<1>:f      {I@2}
        shl (8|M0)               r105.0<1>:d   r94.0<1;1,0>:d    16:w               {Compacted,F@2}
        and (8|M0)               r106.0<1>:d   r7.0<1;1,0>:d     -65536:d               {$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r104.0<1>:f      {I@3}
        mul (8|M0)               acc3.0<1>:f   r125.0<1;1,0>:f   r106.0<1;1,0>:f  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r105.0<1>:f     
        and (8|M0)               r103.0<1>:d   r6.0<1;1,0>:d     -65536:d               {F@4}
        and (8|M0)               r104.0<1>:d   r5.0<1;1,0>:d     -65536:d               {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r64.0<1;0>:f      r103.0<1>:f      {I@2}
        and (8|M0)               r105.0<1>:d   r4.0<1;1,0>:d     -65536:d               {F@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r104.0<1>:f      {I@2}
        shl (8|M0)               r104.0<1>:d   r101.0<1;1,0>:d   16:w               {Compacted,F@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r105.0<1>:f      {I@2}
        and (8|M0)               r103.0<1>:d   r101.0<1;1,0>:d   -65536:d              
        and (8|M0)               r105.0<1>:d   r102.0<1;1,0>:d   -65536:d               {F@1}
        mul (8|M0)               acc2.0<1>:f   r125.0<1;1,0>:f   r103.0<1;1,0>:f  {Compacted,I@2}
        shl (8|M0)               r106.0<1>:d   r102.0<1;1,0>:d   16:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r105.0<1>:f      {I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r106.0<1>:f      {I@1}
(W)     mov (8|M0)               r66.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r66.0<1>:f    r67.0<1;1,0>:f    r119.0<1;1,0>:f  {Compacted,I@1}
(W)     mov (8|M0)               r67.0<1>:ud   0x0:ud                              {F@1}
(W)     mov (4|M0)               r65.0<1>:ud   r66.4<1;1,0>:ud                 
        add (8|M0)               r67.0<1>:f    r108.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@2}
(W)     add (4|M0)               r65.0<1>:f    r66.0<1;1,0>:f    r65.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r66.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r66.0<1>:f    r107.0<1;1,0>:f   r118.0<1;1,0>:f  {Compacted,I@1}
(W)     add (1|M0)               r65.4<1>:f    r65.0<0;1,0>:f    r65.2<0;1,0>:f  
(W)     add (1|M0)               r65.5<1>:f    r65.1<0;1,0>:f    r65.3<0;1,0>:f  
(W)     mov (4|M0)               r65.0<1>:ud   r66.4<1;1,0>:ud                  {A@1}
(W)     add (1|M0)               r3.7<1>:f     r65.4<0;1,0>:f    r65.5<0;1,0>:f  
(W)     add (4|M0)               r65.0<1>:f    r66.0<1;1,0>:f    r65.0<1;1,0>:f   {I@1}
(W)     mov (4|M0)               r66.0<1>:ud   r67.4<1;1,0>:ud                  {F@1}
(W)     add (1|M0)               r65.4<1>:f    r65.0<0;1,0>:f    r65.2<0;1,0>:f  
(W)     add (4|M0)               r66.0<1>:f    r67.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r67.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r67.0<1>:f    r109.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,I@1}
(W)     add (1|M0)               r65.5<1>:f    r65.1<0;1,0>:f    r65.3<0;1,0>:f  
(W)     add (1|M0)               r65.2<1>:f    r66.1<0;1,0>:f    r66.3<0;1,0>:f  
(W)     add (1|M0)               r65.1<1>:f    r66.0<0;1,0>:f    r66.2<0;1,0>:f  
(W)     mov (4|M0)               r66.0<1>:ud   r67.4<1;1,0>:ud                  {A@1}
(W)     add (1|M0)               r65.1<1>:f    r65.1<0;1,0>:f    r65.2<0;1,0>:f  
(W)     add (4|M0)               r66.0<1>:f    r67.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r67.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r67.0<1>:f    r110.0<1;1,0>:f   r115.0<1;1,0>:f  {Compacted,I@1}
(W)     add (1|M0)               r65.2<1>:f    r66.0<0;1,0>:f    r66.2<0;1,0>:f  
(W)     add (1|M0)               r65.3<1>:f    r66.1<0;1,0>:f    r66.3<0;1,0>:f  
(W)     mov (4|M0)               r66.0<1>:ud   r67.4<1;1,0>:ud                  {A@1}
(W)     add (1|M0)               r65.0<1>:f    r65.4<0;1,0>:f    r65.5<0;1,0>:f  
(W)     add (4|M0)               r66.0<1>:f    r67.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r67.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r67.0<1>:f    r111.0<1;1,0>:f   acc0.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r65.2<1>:f    r65.2<0;1,0>:f    r65.3<0;1,0>:f  
(W)     add (1|M0)               r65.4<1>:f    r66.1<0;1,0>:f    r66.3<0;1,0>:f  
(W)     add (1|M0)               r65.3<1>:f    r66.0<0;1,0>:f    r66.2<0;1,0>:f  
(W)     mov (4|M0)               r66.0<1>:ud   r67.4<1;1,0>:ud                  {A@1}
(W)     add (1|M0)               r65.4<1>:f    r65.3<0;1,0>:f    r65.4<0;1,0>:f  
(W)     add (4|M0)               r66.0<1>:f    r67.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r67.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r67.0<1>:f    r112.0<1;1,0>:f   acc3.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r65.5<1>:f    r66.0<0;1,0>:f    r66.2<0;1,0>:f  
(W)     add (1|M0)               r65.6<1>:f    r66.1<0;1,0>:f    r66.3<0;1,0>:f  
(W)     mov (4|M0)               r66.0<1>:ud   r67.4<1;1,0>:ud                  {A@1}
(W)     add (1|M0)               r65.3<1>:f    r65.5<0;1,0>:f    r65.6<0;1,0>:f  
(W)     add (4|M0)               r66.0<1>:f    r67.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r65.5<1>:f    r66.0<0;1,0>:f    r66.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r65.6<1>:f    r66.1<0;1,0>:f    r66.3<0;1,0>:f  
(W)     mov (8|M0)               r66.0<1>:ud   0x0:ud                              {A@1}
        add (8|M0)               r66.0<1>:f    r120.0<1;1,0>:f   acc2.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r65.6<1>:f    r65.5<0;1,0>:f    r65.6<0;1,0>:f  
(W)     mov (4|M0)               r64.0<1>:ud   r66.4<1;1,0>:ud                  {F@2}
(W)     add (4|M0)               r64.0<1>:f    r66.0<1;1,0>:f    r64.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r64.4<1>:f    r64.0<0;1,0>:f    r64.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r64.5<1>:f    r64.1<0;1,0>:f    r64.3<0;1,0>:f  
(W)     mov (8|M0)               r64.0<1>:w    0x76543210:v                               {A@1}
(W)     add (1|M0)               r65.5<1>:f    r64.4<0;1,0>:f    r64.5<0;1,0>:f  
        cmp (8|M0)    (eq)f1.1   null<1>:w     r64.0<1;1,0>:w    0:w               {I@1}
(~f1.1) goto (8|M0)                          L11992                  L11992                
L11496:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.1<0;1,0>:ud    r3.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L11752                  L11752                
L11528:
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r3.7<0;1,0>:f     0.0:f              
(W)     mul (1|M0)               acc0.0<1>:d   r3.4<0;1,0>:d     r2.2<0;1,0>:uw  
(W)     add (1|M0)               r65.7<1>:f    r3.7<0;1,0>:f     0.0:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.1<0;1,0>:f    0.0:f              
(W)     mach (1|M0)              r64.0<1>:d    r3.4<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r65.1<1>:f    r65.7<0;1,0>:f    r3.7<0;1,0>:f    {F@1}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.4<0;1,0>:f    0.0:f              
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r65.1<1>:f    r65.1<0;1,0>:f    r3.7<0;1,0>:f    {F@1}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.6<0;1,0>:f    0.0:f              
(W)     add (1|M0)               r66.0<1>:f    r65.1<0;1,0>:f    r3.7<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.7<1>:d     r64.0<0;1,0>:d    r3.1<0;1,0>:d    {A@1}
(W)     shl (1|M0)               r64.0<1>:ud   r3.7<0;1,0>:d     2:w               {I@1}
(W)     send.ugm (1|M0)          null     r64     r66:1   a0.0        0x22008504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L11752:
        join (8|M0)                          L11992                                
L11768:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.1<0;1,0>:ud    r3.5<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L11992                  L11992                
L11800:
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.0<0;1,0>:f    0.0:f              
(W)     mul (1|M0)               acc0.0<1>:d   r3.3<0;1,0>:d     r2.2<0;1,0>:uw  
(W)     add (1|M0)               r65.0<1>:f    r3.7<0;1,0>:f     0.0:f               {Compacted,F@1}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.2<0;1,0>:f    0.0:f              
(W)     mach (1|M0)              r64.0<1>:d    r3.3<0;1,0>:d     r2.1<0;1,0>:d    {$5.src}
(W)     add (1|M0)               r65.0<1>:f    r65.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.3<0;1,0>:f    0.0:f              
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r65.0<1>:f    r65.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.5<0;1,0>:f    0.0:f              
(W)     add (1|M0)               r65.0<1>:f    r65.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.7<1>:d     r64.0<0;1,0>:d    r3.1<0;1,0>:d    {A@1}
(W)     shl (1|M0)               r64.0<1>:ud   r3.7<0;1,0>:d     2:w               {I@1}
(W)     send.ugm (1|M0)          null     r64     r65:1   a0.0        0x22008504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L11992:
        join (8|M0)                          L12072                                
L12008:
(W)     shl (1|M0)               r3.7<1>:d     r2.3<0;1,0>:d     4:w              
(W)     add (1|M0)               r3.1<1>:d     r3.7<0;1,0>:d     r3.1<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.1<0;1,0>:ud    r3.2<0;1,0>:ud   {I@1}
(f0.0)  goto.b (8|M0)                        L12072                  L4952                
L12072:
        join (8|M0)                          L12088                                
L12088:
(W)     mov (8|M0)               r112.0<1>:f   r72.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L12112:
(W)     mov (16|M0)              null<1>:ud    0xCE555898:ud                             
(W)     mov (16|M0)              null<1>:ud    0xD204B7F:ud                             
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
