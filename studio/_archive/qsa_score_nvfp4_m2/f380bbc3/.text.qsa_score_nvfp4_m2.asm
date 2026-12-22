L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r72.0<1>:ud   r0.0<1;1,0>:ud                  
        sync.nop                             null                             {Compacted,$0.dst}
(W)     and (1|M0)               r3.2<1>:ud    r72.5<0;1,0>:ud   0xFFFFFC00:ud              {I@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:d     r72.7<0;1,0>:d                   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     mov (8|M0)               r68.0<1>:f    r4.0<1;1,0>:f                    {Compacted,I@2}
(W)     shl (1|M0)               r124.1<1>:d   r68.0<0;1,0>:d    5:w               {Compacted,F@1}
(W)     shl (1|M0)               r5.0<1>:d     r68.0<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r124.0<1>:ud  r124.1<0;1,0>:d                  {I@2}
(W)     mov (8|M0)               r97.0<1>:f    r5.0<1;1,0>:f                    {Compacted,I@2}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r125     r124    null:0  a0.0        0x22108500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r124.0<1>:d   r97.0<0;1,0>:d    1:w               {Compacted,F@1}
(W)     send.dc0 (16|M0)         null     r72     r4:2    0x0            0x020F1000           {$2} // wr:1h+2, rd:0; hword scratch block write x2
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r124.0<0;1,0>:ud  r2.2<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r125.1<1>:d   r125.0<0;1,0>:d                  {$1.dst}
(f0.0)  goto (8|M0)                          L336                  L336                
L304:
(W)     mov (1|M0)               r117.4<1>:d   0:w                              
        goto (8|M0)                          L336                  L424                
L336:
        join (8|M0)                          L424                                
L352:
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r117.0<1>:ud  r124.1<0;1,0>:d   16:w              
(W)     send.ugm (1|M0)          r123     r117    null:0  a0.0        0x22108500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r122.0<1>:d   r123.0<0;1,0>:d   1:w               {Compacted,$3.dst}
(W)     shr (1|M0)               r117.4<1>:ud  r122.0<0;1,0>:ud  2:w               {I@1}
L424:
        join (8|M0)                          L440                                
L440:
(W)     add (1|M0)               r121.0<1>:d   r125.1<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (le)f0.1   null<1>:ud    r117.4<0;1,0>:ud  r2.0<0;1,0>:ud   {I@3}
(W)     shr (1|M0)               r127.0<1>:ud  r121.0<0;1,0>:ud  2:w               {I@2}
(W&f0.1) cmp (8|M0)   (le)f0.1   null<1>:ud    r127.0<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(f0.1)  goto (8|M0)                          L9248                  L9248                
L512:
(W)     send.dc0 (16|M0)         r94      r72     null:0  0x0            0x021C0000           {$4} // wr:1h+0, rd:1; hword scratch block read x1
(W)     mov (1|M0)               r117.0<1>:f   r125.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r120.0<1>:d   r117.0<0;1,0>:d   1:w               {Compacted,F@1}
(W)     add (1|M0)               r119.0<1>:d   r117.0<0;1,0>:d   1:w               {Compacted}
(W)     mov (8|M0)               r117.0<1>:w   0x76543210:v                              
(W)     shr (1|M0)               r118.0<1>:ud  r119.0<0;1,0>:ud  2:w               {I@2}
(W)     cmp (1|M0)    (le)f1.0   null<1>:ud    r117.4<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     cmp (1|M0)    (le)f1.1   null<1>:ud    r118.0<0;1,0>:ud  r2.0<0;1,0>:ud   {I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r120.0<0;1,0>:ud  2:w              
(W)     cmp (8|M0)    (le)f0.1   null<1>:ud    r117.4<0;1,0>:ud  r2.0<0;1,0>:ud  
(W&~f1.0) sel (1|M0)             r11.0<1>:d    r117.4<0;1,0>:d   0:w              
(W&~f1.1) sel (1|M0)             r10.0<1>:d    r3.1<0;1,0>:d     0:w               {I@3}
(W)     send.dc0 (16|M0)         null     r72     r10:2   0x0            0x020F1002           {A@1,$5} // wr:1h+2, rd:0; hword scratch block write x2
(W)     shl (1|M0)               r126.0<1>:d   r94.0<0;1,0>:d    8:w               {Compacted,$4.dst}
        or (8|M0)                r65.0<1>:d    r126.0<0;1,0>:d   r117.0<1;1,0>:uw {I@1}
        shl (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    4:w               {Compacted,I@1}
        send.ugm (8|M0)          r68      r64     null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L1560                  L1560                
L776:
        mov (8|M0)               r73.0<1>:ud   0x0:ud                             
        mov (8|M0)               r74.0<1>:ud   0x0:ud                             
        mov (8|M0)               r75.0<1>:ud   0x0:ud                             
        mov (8|M0)               r76.0<1>:ud   0x0:ud                             
        mov (8|M0)               r60.0<1>:ud   0x0:ud                             
        mov (8|M0)               r61.0<1>:ud   0x0:ud                             
        mov (8|M0)               r62.0<1>:ud   0x0:ud                             
        mov (8|M0)               r63.0<1>:ud   0x0:ud                             
        mov (8|M0)               r56.0<1>:ud   0x0:ud                             
        mov (8|M0)               r57.0<1>:ud   0x0:ud                             
        mov (8|M0)               r58.0<1>:ud   0x0:ud                             
        mov (8|M0)               r59.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:ud   0x0:ud                             
        mov (8|M0)               r53.0<1>:ud   0x0:ud                             
        mov (8|M0)               r54.0<1>:ud   0x0:ud                             
        mov (8|M0)               r55.0<1>:ud   0x0:ud                             
        mov (8|M0)               r48.0<1>:ud   0x0:ud                             
        mov (8|M0)               r49.0<1>:ud   0x0:ud                             
        mov (8|M0)               r50.0<1>:ud   0x0:ud                             
        mov (8|M0)               r51.0<1>:ud   0x0:ud                             
        mov (8|M0)               r44.0<1>:ud   0x0:ud                             
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r46.0<1>:ud   0x0:ud                             
        mov (8|M0)               r47.0<1>:ud   0x0:ud                             
        mov (8|M0)               r40.0<1>:ud   0x0:ud                             
        mov (8|M0)               r41.0<1>:ud   0x0:ud                             
        mov (8|M0)               r42.0<1>:ud   0x0:ud                             
        mov (8|M0)               r43.0<1>:ud   0x0:ud                             
        mov (8|M0)               r36.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r39.0<1>:ud   0x0:ud                             
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted,$5.src}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted,$2.src}
        mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted}
        goto (8|M0)                          L1560                  L2112                
L1560:
        join (8|M0)                          L2112                                
L1576:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        or (8|M0)                r106.0<1>:d   r64.0<1;1,0>:d    2048:w              
        add (8|M0)               r105.0<1>:d   r64.0<1;1,0>:d    2176:w              
        add (8|M0)               r116.0<1>:d   r64.0<1;1,0>:d    2304:w              
        send.ugm (8|M0)          r36      r106    null:0  a0.0        0x22403500           {ExBSO,A@3,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r32      r105    null:0  a0.0        0x22403500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               r115.0<1>:d   r64.0<1;1,0>:d    2432:w              
        or (8|M0)                r114.0<1>:d   r64.0<1;1,0>:d    2560:w              
        add (8|M0)               r113.0<1>:d   r64.0<1;1,0>:d    2688:w              
        add (8|M0)               r112.0<1>:d   r64.0<1;1,0>:d    2816:w              
        add (8|M0)               r111.0<1>:d   r64.0<1;1,0>:d    2944:w              
        or (8|M0)                r110.0<1>:d   r64.0<1;1,0>:d    3072:w              
        add (8|M0)               r109.0<1>:d   r64.0<1;1,0>:d    3200:w              
        add (8|M0)               r108.0<1>:d   r64.0<1;1,0>:d    3328:w              
        add (8|M0)               r107.0<1>:d   r64.0<1;1,0>:d    3456:w              
        add (8|M0)               r104.0<1>:d   r64.0<1;1,0>:d    3840:w              
        add (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    3968:w              
        or (8|M0)                r106.0<1>:d   r64.0<1;1,0>:d    3584:w               {$7.src}
        add (8|M0)               r105.0<1>:d   r64.0<1;1,0>:d    3712:w               {$8.src}
        send.ugm (8|M0)          r40      r116    null:0  a0.0        0x22403500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r115    null:0  a0.0        0x22403500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r44      r114    null:0  a0.0        0x22403500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r24      r113    null:0  a0.0        0x22403500           {ExBSO,A@7,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r48      r112    null:0  a0.0        0x22403500           {ExBSO,A@7,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r20      r111    null:0  a0.0        0x22403500           {ExBSO,A@7,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r52      r110    null:0  a0.0        0x22403500           {ExBSO,A@7,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r16      r109    null:0  a0.0        0x22403500           {ExBSO,A@7,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r56      r108    null:0  a0.0        0x22403500           {ExBSO,A@6,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r12      r107    null:0  a0.0        0x22403500           {ExBSO,A@5,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r73      r104    null:0  a0.0        0x22403500           {ExBSO,A@4,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r4       r103    null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r60      r106    null:0  a0.0        0x22403500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.src}
        send.ugm (8|M0)          r8       r105    null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
L2112:
        join (8|M0)                          L9248                                
L2128:
(W)     send.dc0 (16|M0)         r66      r72     null:0  0x0            0x022C1002           {$7} // wr:1h+0, rd:2; hword scratch block read x2
(W)     shl (1|M0)               r117.0<1>:d   r72.1<0;1,0>:d    4:w               {Compacted}
(W)     add (1|M0)               r3.1<1>:d     r72.8<0;1,0>:ub   r117.0<0;1,0>:d  {I@1}
(W)     sel (1|M0)    (ge)f0.0   r93.0<1>:ud   r66.0<0;1,0>:ud   r67.0<0;1,0>:ud  {$7.dst}
(W)     mov (8|M0)               r90.0<1>:f    r93.0<1;1,0>:f                   {Compacted,I@1}
(W)     send.dc0 (8|M0)          null     r72     r93:1   0x0            0x020F0004           {$8} // wr:1h+1, rd:0; hword scratch block write x1
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.1<0;1,0>:ud    r90.0<0;1,0>:ud  {F@1}
(~f0.0) goto (8|M0)                          L9248                  L9248                
L2240:
        mov (8|M0)               r85.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$6.dst}
        mov (8|M0)               r84.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        mov (8|M0)               r90.0<1>:f    r76.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r97.0<1>:d    r65.0<1;1,0>:d    4:w               {Compacted}
        shl (8|M0)               r101.0<1>:d   r65.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r8.0<1>:f     r27.0<1;1,0>:f                   {Compacted,$12.dst}
        mov (8|M0)               r9.0<1>:f     r26.0<1;1,0>:f                   {Compacted}
        shl (8|M0)               r76.0<1>:d    r65.0<1;1,0>:d    4:w               {Compacted,F@3}
        send.dc0 (8|M0)          null     r72     r8:1    0x0            0x020F001C           {A@2,$4} // wr:1h+1, rd:0; hword scratch block write x1
        sync.nop                             null                             {Compacted,F@1}
        send.dc0 (8|M0)          null     r72     r9:1    0x0            0x020F001B           {$12} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M0)               r89.0<1>:f    r4.0<1;1,0>:f                    {Compacted,$2.dst}
        mov (8|M0)               r88.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r87.0<1>:f    r6.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r86.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r83.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r82.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r81.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r80.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r79.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r78.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r77.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$0.dst}
        mov (8|M0)               r67.0<1>:f    r17.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r66.0<1>:f    r18.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r104.0<1>:d   r64.0<1;1,0>:d    1792:w               {Compacted}
        or (8|M0)                r116.0<1>:d   r64.0<1;1,0>:d    1536:w               {Compacted,$9.src}
        add (8|M0)               r115.0<1>:d   r64.0<1;1,0>:d    1280:w               {Compacted,$10.src}
        or (8|M0)                r114.0<1>:d   r64.0<1;1,0>:d    1024:w               {Compacted,$11.src}
        add (8|M0)               r113.0<1>:d   r64.0<1;1,0>:d    768:w               {Compacted}
        or (8|M0)                r111.0<1>:d   r64.0<1;1,0>:d    512:w               {Compacted,$14.src}
        add (8|M0)               r110.0<1>:d   r64.0<1;1,0>:d    640:w               {Compacted,$15.src}
        add (8|M0)               r109.0<1>:d   r64.0<1;1,0>:d    896:w               {Compacted}
        add (8|M0)               r108.0<1>:d   r64.0<1;1,0>:d    1152:w               {Compacted,$1.src}
        add (8|M0)               r107.0<1>:d   r64.0<1;1,0>:d    1408:w               {Compacted}
        add (8|M0)               r106.0<1>:d   r64.0<1;1,0>:d    1664:w               {Compacted,$5.src}
        add (8|M0)               r105.0<1>:d   r64.0<1;1,0>:d    1920:w               {Compacted}
        add (8|M0)               r97.0<1>:d    r97.0<1;1,0>:d    128:w               {Compacted}
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   384:w               {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r8.0<1>:f     r33.0<1;1,0>:f                   {Compacted,$8.dst}
        add (8|M0)               r76.0<1>:d    r76.0<1;1,0>:d    256:w               {Compacted}
        mov (8|M0)               r9.0<1>:f     r32.0<1;1,0>:f                   {Compacted,$12.src}
        mov (8|M0)               r4.0<1>:f     r31.0<1;1,0>:f                   {Compacted,$10.dst}
        mov (8|M0)               r5.0<1>:f     r30.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r6.0<1>:f     r29.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r7.0<1>:f     r28.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r10.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r12.0<1>:f    r23.0<1;1,0>:f                   {Compacted,$14.dst}
        mov (8|M0)               r13.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r14.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r15.0<1>:f    r20.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r19.0<1;1,0>:f                   {Compacted}
        send.dc0 (8|M0)          null     r72     r85:1   0x0            0x020F0009           {$3} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r84:1   0x0            0x020F000A           {$0} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r89:1   0x0            0x020F0005           {$9} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r88:1   0x0            0x020F0006           {$10} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r87:1   0x0            0x020F0007           {$11} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r86:1   0x0            0x020F0008           {$13} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r83:1   0x0            0x020F000B           {$14} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r82:1   0x0            0x020F000C           {$4} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r81:1   0x0            0x020F000D           {$12} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r80:1   0x0            0x020F000E           {$2} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r79:1   0x0            0x020F000F           {$15} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r78:1   0x0            0x020F0010           {$1} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r77:1   0x0            0x020F0011           {$5} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r67:1   0x0            0x020F0012           {$6} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r66:1   0x0            0x020F0013           {$7} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r8:1    0x0            0x020F0022           {$8} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r9:1    0x0            0x020F0021           {$3} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r4:1    0x0            0x020F0020           {A@7,$0} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r5:1    0x0            0x020F001F           {A@7,$9} // wr:1h+1, rd:0; hword scratch block write x1
        send.dc0 (8|M0)          null     r72     r6:1    0x0            0x020F001E           {A@7,$10} // wr:1h+1, rd:0; hword scratch block write x1
        send.ugm (8|M0)          r28      r101    null:0  a0.0        0x22403500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.dc0 (8|M0)          null     r72     r7:1    0x0            0x020F001D           {$13} // wr:1h+1, rd:0; hword scratch block write x1
        sync.nop                             null                             {Compacted,F@7}
        send.dc0 (8|M0)          null     r72     r10:1   0x0            0x020F001A           {$14} // wr:1h+1, rd:0; hword scratch block write x1
        sync.nop                             null                             {Compacted,F@6}
        send.ugm (8|M0)          r24      r110    null:0  a0.0        0x22403500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.dc0 (8|M0)          null     r72     r11:1   0x0            0x020F0019           {$12} // wr:1h+1, rd:0; hword scratch block write x1
        sync.nop                             null                             {Compacted,F@5}
        send.dc0 (8|M0)          null     r72     r12:1   0x0            0x020F0018           {$2} // wr:1h+1, rd:0; hword scratch block write x1
        sync.nop                             null                             {Compacted,F@4}
        send.dc0 (8|M0)          null     r72     r13:1   0x0            0x020F0017           {$15} // wr:1h+1, rd:0; hword scratch block write x1
        sync.nop                             null                             {Compacted,F@3}
        send.dc0 (8|M0)          null     r72     r14:1   0x0            0x020F0016           {$1} // wr:1h+1, rd:0; hword scratch block write x1
        sync.nop                             null                             {Compacted,F@2}
        send.ugm (8|M0)          r20      r109    null:0  a0.0        0x22403500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.dc0 (8|M0)          null     r72     r15:1   0x0            0x020F0015           {$6} // wr:1h+1, rd:0; hword scratch block write x1
        sync.nop                             null                             {Compacted,F@1}
        send.dc0 (8|M0)          null     r72     r16:1   0x0            0x020F0014           {$7} // wr:1h+1, rd:0; hword scratch block write x1
        sync.allrd                           ($0,$9,$10,$13)                
        send.ugm (8|M0)          r4       r105    null:0  a0.0        0x22403500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        sync.allrd                           ($8,$12,$14)                
        send.ugm (8|M0)          r8       r106    null:0  a0.0        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        sync.allrd                           ($1,$2,$6,$15)                
        send.ugm (8|M0)          r12      r107    null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.src}
        send.ugm (8|M0)          r16      r108    null:0  a0.0        0x22403500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r127.0<1>:f   r34.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r126.0<1>:f   r35.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          r32      r97     null:0  a0.0        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r125.0<1>:f   r39.0<1;1,0>:f                   {Compacted,$7.dst}
        mov (8|M0)               r124.0<1>:f   r38.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r122.0<1>:f   r37.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r121.0<1>:f   r36.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          r36      r76     null:0  a0.0        0x22403500           {ExBSO,A@1,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r120.0<1>:f   r43.0<1;1,0>:f                   {Compacted,$9.dst}
        mov (8|M0)               r119.0<1>:f   r42.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r118.0<1>:f   r41.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r112.0<1>:f   r40.0<1;1,0>:f                   {Compacted,$13.src}
        send.ugm (8|M0)          r40      r111    null:0  a0.0        0x22403500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r100.0<1>:f   r47.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (8|M0)               r99.0<1>:f    r46.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r98.0<1>:f    r45.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r96.0<1>:f    r44.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          r44      r113    null:0  a0.0        0x22403500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r95.0<1>:f    r51.0<1;1,0>:f                   {Compacted,$13.dst}
        mov (8|M0)               r94.0<1>:f    r50.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r93.0<1>:f    r49.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r92.0<1>:f    r48.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          r48      r114    null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r91.0<1>:f    r60.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r85.0<1>:f    r62.0<1;1,0>:f                   {Compacted,$3.src}
        mov (8|M0)               r84.0<1>:f    r61.0<1;1,0>:f                   {Compacted,$0.src}
        mov (8|M0)               r89.0<1>:f    r75.0<1;1,0>:f                   {Compacted,$9.src}
        mov (8|M0)               r88.0<1>:f    r74.0<1;1,0>:f                   {Compacted,$10.src}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r87.0<1>:f    r56.0<1;1,0>:f                   {Compacted,$1.dst}
        mov (8|M0)               r86.0<1>:f    r63.0<1;1,0>:f                   {Compacted,$13.src}
        send.ugm (8|M0)          r60      r104    null:0  a0.0        0x22403500           {ExBSO,A@1,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r83.0<1>:f    r52.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r82.0<1>:f    r59.0<1;1,0>:f                   {Compacted,$4.src}
        mov (8|M0)               r81.0<1>:f    r58.0<1;1,0>:f                   {Compacted,$12.src}
        mov (8|M0)               r80.0<1>:f    r57.0<1;1,0>:f                   {Compacted,$2.src}
        send.ugm (8|M0)          r56      r116    null:0  a0.0        0x22403500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r79.0<1>:f    r55.0<1;1,0>:f                   {Compacted,$15.src}
        mov (8|M0)               r78.0<1>:f    r54.0<1;1,0>:f                   {Compacted,$1.src}
        mov (8|M0)               r77.0<1>:f    r53.0<1;1,0>:f                   {Compacted,$5.src}
        send.ugm (8|M0)          r52      r115    null:0  a0.0        0x22403500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
L3776:
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r108.0<1>:d   r3.1<0;1,0>:d     7:w               {Compacted,$9.src}
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.ugm (1|M0)          r64      r108    null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$4.src}
        shl (8|M0)               r115.0<1>:d   r64.0<1;1,0>:d    12:w               {Compacted,$11.src}
        shl (8|M0)               r114.0<1>:d   r64.0<1;1,0>:d    20:w               {Compacted,$2.src}
        and (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    0x8000:uw             
        and (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    32512:w              
        and (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   133169152:d               {I@4}
        and (8|M0)    (eq)f1.1   null<1>:d     r64.0<1;1,0>:d    128:w              
        and (8|M0)               r104.0<1>:d   r64.0<1;1,0>:d    127:w               {Compacted,$15.src}
        shr (8|M0)               r117.0<1>:ud  r64.0<1;1,0>:ud   4:w              
        and (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   133169152:d               {I@7}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r103.0<1;1,0>:d   32512:w               {I@6}
        mul (8|M0)               r75.0<1>:f    r115.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@6}
        shl (8|M0)               r116.0<1>:d   r64.0<1;1,0>:d    4:w               {Compacted,$1.src}
        and (8|M0)               r101.0<1>:d   r64.0<1;1,0>:d    2130706432:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r104.0<1;1,0>:d   127:w               {I@6}
        and (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   133169152:d               {I@6}
        mul (8|M0)               r74.0<1>:f    r114.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@6}
(~f0.1) mov (8|M0)               r75.0<1>:f    -r75.0<1;1,0>:f                  {F@2}
        cmp (8|M0)    (lt)f0.1   null<1>:d     r64.0<1;1,0>:d    0:w               {F@1}
        and (8|M0)               r102.0<1>:d   r64.0<1;1,0>:d    8323072:d              
        and (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   133169152:d               {I@6}
        sync.nop                             null                             {Compacted,$10.src}
        mul (8|M0)               r97.0<1>:f    r117.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@4}
(~f1.1) mov (8|M0)               r74.0<1>:f    -r74.0<1;1,0>:f                 
(~f0.0) sel (8|M0)               r110.0<1>:f   r75.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)    (eq)f1.1   null<1>:d     r64.0<1;1,0>:d    8388608:d               {F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r101.0<1;1,0>:d   2130706432:d               {F@1}
        shl (8|M0)               r123.0<1>:d   r65.0<1;1,0>:d    20:w               {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        mul (8|M0)               r76.0<1>:f    r116.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@4}
(f0.1)  mov (8|M0)               r97.0<1>:f    -r97.0<1;1,0>:f                 
(~f1.0) sel (8|M0)               acc1.0<1>:f   r74.0<1;1,0>:f    qnan(0x3FFFFF):f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r102.0<1;1,0>:d   8323072:d               {F@1}
        and (8|M0)               r123.0<1>:d   r123.0<1;1,0>:d   133169152:d               {I@2}
(~f1.1) mov (8|M0)               r76.0<1>:f    -r76.0<1;1,0>:f                 
(~f0.0) sel (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)    (eq)f1.1   null<1>:d     r65.0<1;1,0>:d    128:w               {F@2}
        and (8|M0)               r97.0<1>:d    r65.0<1;1,0>:d    127:w               {Compacted,F@1}
        shl (8|M0)               r74.0<1>:d    r65.0<1;1,0>:d    12:w               {Compacted}
        mul (8|M0)               r101.0<1>:f   r123.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@4}
(~f1.0) sel (8|M0)               acc3.0<1>:f   r76.0<1;1,0>:f    qnan(0x3FFFFF):f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r97.0<1;1,0>:d    127:w               {A@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r65.0<1;1,0>:d    0x8000:uw             
        and (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    133169152:d               {I@3}
(~f1.1) mov (8|M0)               r101.0<1>:f   -r101.0<1;1,0>:f                
        and (8|M0)               r76.0<1>:d    r65.0<1;1,0>:d    32512:w              
        mul (8|M0)               r102.0<1>:f   r74.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@2}
(~f1.0) sel (8|M0)               r108.0<1>:f   r101.0<1;1,0>:f   qnan(0x3FFFFF):f               {F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r76.0<1;1,0>:d    32512:w               {I@1}
        shr (8|M0)               r101.0<1>:ud  r65.0<1;1,0>:ud   4:w               {F@1}
        and (8|M0)               r74.0<1>:d    r65.0<1;1,0>:d    2130706432:d              
(~f0.1) mov (8|M0)               r102.0<1>:f   -r102.0<1;1,0>:f                
        and (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   133169152:d               {I@2}
        cmp (8|M0)    (lt)f0.1   null<1>:d     r65.0<1;1,0>:d    0:w               {F@1}
        shl (8|M0)               r76.0<1>:d    r65.0<1;1,0>:d    4:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(~f0.0) sel (8|M0)               r107.0<1>:f   r102.0<1;1,0>:f   qnan(0x3FFFFF):f               {$0.src}
        mul (8|M0)               r104.0<1>:f   r101.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@3}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r74.0<1;1,0>:d    2130706432:d               {F@2}
        and (8|M0)               r75.0<1>:d    r65.0<1;1,0>:d    8323072:d              
        and (8|M0)    (eq)f1.1   null<1>:d     r65.0<1;1,0>:d    8388608:d              
        and (8|M0)               r76.0<1>:d    r76.0<1;1,0>:d    133169152:d               {I@4}
(f0.1)  mov (8|M0)               r104.0<1>:f   -r104.0<1;1,0>:f                 {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r75.0<1;1,0>:d    8323072:d               {I@3}
        mul (8|M0)               r103.0<1>:f   r76.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(~f0.0) sel (8|M0)               r105.0<1>:f   r104.0<1;1,0>:f   qnan(0x3FFFFF):f               {F@2}
        shl (8|M0)               r104.0<1>:d   r66.0<1;1,0>:d    20:w               {Compacted,F@1}
        and (8|M0)               r65.0<1>:d    r66.0<1;1,0>:d    127:w               {Compacted}
(~f1.1) mov (8|M0)               r103.0<1>:f   -r103.0<1;1,0>:f                
        and (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   133169152:d               {I@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r66.0<1;1,0>:d    128:w               {F@1}
(~f1.0) sel (8|M0)               r106.0<1>:f   r103.0<1;1,0>:f   qnan(0x3FFFFF):f               {$3.src}
        sync.nop                             null                             {Compacted,$12.src}
        mul (8|M0)               r113.0<1>:f   r104.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@2}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r65.0<1;1,0>:d    127:w               {F@2}
(~f1.1) mov (8|M0)               r113.0<1>:f   -r113.0<1;1,0>:f                 {F@1}
        and (8|M0)               r123.0<1>:d   r66.0<1;1,0>:d    32512:w              
        and (8|M0)    (eq)f0.1   null<1>:d     r66.0<1;1,0>:d    0x8000:uw             
(~f1.0) sel (8|M0)               r104.0<1>:f   r113.0<1;1,0>:f   qnan(0x3FFFFF):f               {F@1}
        shl (8|M0)               r113.0<1>:d   r66.0<1;1,0>:d    12:w               {Compacted,F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r123.0<1;1,0>:d   32512:w               {I@3}
        and (8|M0)               r113.0<1>:d   r113.0<1;1,0>:d   133169152:d               {I@2}
        shl (8|M0)               r123.0<1>:d   r66.0<1;1,0>:d    4:w               {Compacted}
        and (8|M0)               r117.0<1>:d   r66.0<1;1,0>:d    8323072:d              
        shr (8|M0)               r74.0<1>:ud   r66.0<1;1,0>:ud   4:w              
        and (8|M0)    (eq)f1.1   null<1>:d     r66.0<1;1,0>:d    8388608:d              
        mul (8|M0)               r114.0<1>:f   r113.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@5}
        and (8|M0)               r123.0<1>:d   r123.0<1;1,0>:d   133169152:d               {I@4}
        and (8|M0)               r116.0<1>:d   r66.0<1;1,0>:d    2130706432:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r117.0<1;1,0>:d   8323072:d               {I@5}
        and (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    133169152:d               {I@5}
(~f0.1) mov (8|M0)               r114.0<1>:f   -r114.0<1;1,0>:f                 {F@1}
        mul (8|M0)               r115.0<1>:f   r123.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@4}
        cmp (8|M0)    (lt)f0.1   null<1>:d     r66.0<1;1,0>:d    0:w               {F@2}
        shl (8|M0)               r76.0<1>:d    r67.0<1;1,0>:d    20:w               {Compacted}
        shl (8|M0)               r113.0<1>:d   r67.0<1;1,0>:d    12:w               {Compacted}
        mul (8|M0)               r117.0<1>:f   r74.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
(~f0.0) sel (8|M0)               r103.0<1>:f   r114.0<1;1,0>:f   qnan(0x3FFFFF):f              
(~f1.1) mov (8|M0)               r115.0<1>:f   -r115.0<1;1,0>:f                 {F@3}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r116.0<1;1,0>:d   2130706432:d               {F@2}
        and (8|M0)               r76.0<1>:d    r76.0<1;1,0>:d    133169152:d               {I@3}
        and (8|M0)               r113.0<1>:d   r113.0<1;1,0>:d   133169152:d               {I@3}
(f0.1)  mov (8|M0)               r117.0<1>:f   -r117.0<1;1,0>:f                
        and (8|M0)               r114.0<1>:d   r67.0<1;1,0>:d    32512:w              
        and (8|M0)    (eq)f1.1   null<1>:d     r67.0<1;1,0>:d    128:w               {F@2}
(~f1.0) sel (8|M0)               r102.0<1>:f   r115.0<1;1,0>:f   qnan(0x3FFFFF):f              
        and (8|M0)    (eq)f0.1   null<1>:d     r67.0<1;1,0>:d    0x8000:uw              {F@2}
        and (8|M0)               r115.0<1>:d   r67.0<1;1,0>:d    127:w               {Compacted,F@1}
        mul (8|M0)               r123.0<1>:f   r76.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@6}
        mul (8|M0)               r65.0<1>:f    r113.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@5}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r117.0<1;1,0>:f   qnan(0x3FFFFF):f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r115.0<1;1,0>:d   127:w               {I@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r114.0<1;1,0>:d   32512:w               {F@1}
        mul (8|M0)               r117.0<1>:f   acc2.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        shr (8|M0)               r115.0<1>:ud  r67.0<1;1,0>:ud   4:w              
        shl (8|M0)               r114.0<1>:d   r67.0<1;1,0>:d    4:w               {Compacted}
        and (8|M0)               r97.0<1>:d    r67.0<1;1,0>:d    2130706432:d              
(~f1.1) mov (8|M0)               r123.0<1>:f   -r123.0<1;1,0>:f                
        and (8|M0)               r113.0<1>:d   r67.0<1;1,0>:d    8323072:d              
(~f0.1) mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                 
        mad (8|M0)               r116.0<1>:f   r117.0<1;0>:f     acc3.0<1;0>:f     r124.0<1>:f      {Compacted,F@3}
        and (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   133169152:d               {I@4}
        and (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   133169152:d               {I@4}
        and (8|M0)    (eq)f1.1   null<1>:d     r67.0<1;1,0>:d    8388608:d               {F@3}
        cmp (8|M0)    (lt)f0.1   null<1>:d     r67.0<1;1,0>:d    0:w               {F@2}
(~f1.0) sel (8|M0)               r76.0<1>:f    r123.0<1;1,0>:f   qnan(0x3FFFFF):f              
(~f0.0) sel (8|M0)               r75.0<1>:f    r65.0<1;1,0>:f    qnan(0x3FFFFF):f              
        mul (8|M0)               r66.0<1>:f    r114.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r113.0<1;1,0>:d   8323072:d               {F@3}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r97.0<1;1,0>:d    2130706432:d               {F@2}
        mul (8|M0)               r113.0<1>:f   r115.0<1;1,0>:f   1.329228e+36:f               {Compacted,I@2}
        mad (8|M0)               r115.0<1>:f   r116.0<1;0>:f     r110.0<1;0>:f     r122.0<1>:f      {Compacted}
        mul (8|M0)               r116.0<1>:f   acc2.0<1;1,0>:f   r100.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r67.0<1>:f    acc2.0<1;1,0>:f   r71.0<1;1,0>:f   {Compacted}
(~f1.1) mov (8|M0)               r66.0<1>:f    -r66.0<1;1,0>:f                  {F@5}
(f0.1)  mov (8|M0)               r113.0<1>:f   -r113.0<1;1,0>:f                 {F@5}
        mad (8|M0)               r114.0<1>:f   r115.0<1;0>:f     acc1.0<1;0>:f     r121.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r115.0<1>:f   r116.0<1;0>:f     acc3.0<1;0>:f     r99.0<1>:f       {Compacted,F@5}
(~f1.0) sel (8|M0)               r74.0<1>:f    r66.0<1;1,0>:f    qnan(0x3FFFFF):f               {F@4}
(~f0.0) sel (8|M0)               r97.0<1>:f    r113.0<1;1,0>:f   qnan(0x3FFFFF):f               {A@1}
        mad (8|M0)               r66.0<1>:f    r67.0<1;0>:f      acc3.0<1;0>:f     r70.0<1>:f       {Compacted}
        mul (8|M0)               r113.0<1>:f   acc2.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted,$14.dst}
        add (8|M0)               r67.0<1>:f    r114.0<1;1,0>:f   0.0:f               {Compacted,F@6}
        mad (8|M0)               r114.0<1>:f   r115.0<1;0>:f     r110.0<1;0>:f     r98.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r65.0<1>:f    r66.0<1;0>:f      r110.0<1;0>:f     r69.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r66.0<1>:f    r113.0<1;0>:f     acc3.0<1;0>:f     r42.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r113.0<1>:f   r114.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r123.0<1>:f   r65.0<1;0>:f      acc1.0<1;0>:f     r68.0<1>:f       {Compacted,F@3}
        add (8|M0)               r115.0<1>:f   r113.0<1;1,0>:f   0.0:f               {Compacted,F@2}
        mul (8|M0)               r113.0<1>:f   acc2.0<1;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        add (8|M0)               r65.0<1>:f    r123.0<1;1,0>:f   0.0:f               {Compacted,F@3}
        mad (8|M0)               r123.0<1>:f   r66.0<1;0>:f      r110.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     acc3.0<1;0>:f     r78.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r117.0<1>:f   r123.0<1;0>:f     acc1.0<1;0>:f     r40.0<1>:f       {Compacted,F@2}
        mul (8|M0)               r123.0<1>:f   acc2.0<1;1,0>:f   r51.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r110.0<1;0>:f     r77.0<1>:f       {Compacted,F@3}
        add (8|M0)               r66.0<1>:f    r117.0<1;1,0>:f   0.0:f               {Compacted,F@3}
        mad (8|M0)               r117.0<1>:f   r123.0<1;0>:f     acc3.0<1;0>:f     r50.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     acc1.0<1;0>:f     r83.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r116.0<1>:f   r117.0<1;0>:f     r110.0<1;0>:f     r49.0<1>:f       {Compacted,F@2}
        add (8|M0)               r117.0<1>:f   r113.0<1;1,0>:f   0.0:f               {Compacted,F@2}
        mul (8|M0)               r113.0<1>:f   acc2.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r86.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     acc3.0<1;0>:f     r58.0<1>:f       {Compacted,F@2}
        mad (8|M0)               r64.0<1>:f    acc2.0<1;0>:f     acc3.0<1;0>:f     r85.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   r113.0<1;0>:f     r110.0<1;0>:f     r57.0<1>:f       {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r116.0<1;0>:f     acc1.0<1;0>:f     r48.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc1.0<1;0>:f     r56.0<1>:f      
        add (8|M0)               r114.0<1>:f   acc2.0<1;1,0>:f   0.0:f               {Compacted}
        add (8|M0)               r116.0<1>:f   acc3.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r64.0<1;0>:f      r110.0<1;0>:f     r84.0<1>:f       {Compacted,F@6}
        mul (8|M0)               acc2.0<1>:f   r105.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     acc1.0<1;0>:f     r91.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r34.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r105.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r107.0<1;0>:f     r33.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r106.0<1;0>:f     r127.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r32.0<1>:f      
        add (8|M0)               r111.0<1>:f   acc1.0<1;1,0>:f   0.0:f               {Compacted}
        add (8|M0)               r110.0<1>:f   r65.0<1;1,0>:f    acc2.0<1;1,0>:f 
(W)     send.dc0 (16|M0)         r64      r72     null:0  0x0            0x022C1021           {A@1,$7} // wr:1h+0, rd:2; hword scratch block read x2
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r107.0<1;0>:f     r65.0<1>:f       {$7.dst}
        mul (8|M0)               acc2.0<1>:f   r105.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r108.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r26.0<1>:f      
        add (8|M0)               r113.0<1>:f   r67.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r107.0<1;0>:f     r25.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r24.0<1>:f      
        add (8|M0)               r109.0<1>:f   r66.0<1;1,0>:f    acc2.0<1;1,0>:f 
(W)     send.dc0 (16|M0)         r64      r72     null:0  0x0            0x024C2019           {A@1,$10} // wr:1h+0, rd:4; hword scratch block read x4
        mul (8|M0)               acc3.0<1>:f   r105.0<1;1,0>:f   r67.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r106.0<1;0>:f     r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r105.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r107.0<1;0>:f     r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r18.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r108.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r107.0<1;0>:f     r17.0<1>:f      
        add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r16.0<1>:f      
(W)     send.dc0 (16|M0)         r64      r72     null:0  0x0            0x024C2011           {A@4,$14} // wr:1h+0, rd:4; hword scratch block read x4
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   r105.0<1;1,0>:f   r67.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r106.0<1;0>:f     r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r105.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r107.0<1;0>:f     r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r10.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r108.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r107.0<1;0>:f     r9.0<1>:f       
        add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r8.0<1>:f       
(W)     send.dc0 (16|M0)         r64      r72     null:0  0x0            0x024C2009           {A@4,$1} // wr:1h+0, rd:4; hword scratch block read x4
        add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   r120.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r105.0<1;1,0>:f   r67.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r66.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r107.0<1;0>:f     r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r64.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r39.0<1;1,0>:f   {Compacted,$13.dst}
        add (8|M0)               r64.0<1>:f    r111.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r102.0<1;0>:f     r38.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r103.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r102.0<1;0>:f     r46.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r104.0<1;0>:f     r36.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r103.0<1;0>:f     r45.0<1>:f      
        add (8|M0)               r111.0<1>:f   r110.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r102.0<1;0>:f     r119.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r104.0<1;0>:f     r44.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r103.0<1;0>:f     r118.0<1>:f     
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r95.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r104.0<1;0>:f     r112.0<1>:f     
        add (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r110.0<1>:f   r113.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r102.0<1;0>:f     r94.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r102.0<1;0>:f     r54.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r82.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r103.0<1;0>:f     r53.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r103.0<1;0>:f     r93.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r104.0<1;0>:f     r52.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r102.0<1;0>:f     r81.0<1>:f      
        add (8|M0)               r107.0<1>:f   r114.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   r90.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r63.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r104.0<1;0>:f     r92.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r103.0<1;0>:f     r80.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r62.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r102.0<1;0>:f     r89.0<1>:f      
        add (8|M0)               r108.0<1>:f   r115.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:f     r61.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r104.0<1;0>:f     r87.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r103.0<1;0>:f     r88.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r60.0<1>:f      
        add (8|M0)               r106.0<1>:f   r117.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r104.0<1;0>:f     r73.0<1>:f      
        add (8|M0)               r105.0<1>:f   r116.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r102.0<1>:f   r64.0<1;1,0>:f    acc3.0<1;1,0>:f 
(W)     send.dc0 (16|M0)         r64      r72     null:0  0x0            0x024C201D           {A@1,$2} // wr:1h+0, rd:4; hword scratch block read x4
        mul (8|M0)               acc3.0<1>:f   r97.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r74.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r75.0<1;0>:f      r29.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r76.0<1;0>:f      r28.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r97.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r66.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r97.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               r104.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r64.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r22.0<1>:f      
(W)     send.dc0 (16|M0)         r64      r72     null:0  0x0            0x024C2015           {A@3,$3} // wr:1h+0, rd:4; hword scratch block read x4
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r75.0<1;0>:f      r21.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r76.0<1;0>:f      r20.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r97.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r14.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r75.0<1;0>:f      r13.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               r113.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:f      r12.0<1>:f      
        mad (8|M0)               r114.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r64.0<1>:f      
(W)     send.dc0 (16|M0)         r64      r72     null:0  0x0            0x024C200D           {A@1,$6} // wr:1h+0, rd:4; hword scratch block read x4
        mul (8|M0)               acc1.0<1>:f   r97.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r75.0<1;0>:f      r65.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r97.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:f      r64.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r6.0<1>:f       
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r5.0<1>:f       
(W)     send.dc0 (16|M0)         r64      r72     null:0  0x0            0x024C2005           {A@3,$7} // wr:1h+0, rd:4; hword scratch block read x4
        mad (8|M0)               r115.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r4.0<1>:f       
        mul (8|M0)               acc0.0<1>:f   r97.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r66.0<1>:f      
(W)     mov (8|M0)               r97.0<1>:ud   0x0:ud                              {F@2}
        add (8|M0)               r97.0<1>:f    r111.0<1;1,0>:f   acc3.0<1;1,0>:f  {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r65.0<1>:f      
(W)     mov (4|M0)               r101.0<1>:ud  r97.4<1;1,0>:ud                  {F@2}
(W)     mov (8|M0)               r65.0<1>:ud   0x0:ud                              {F@1}
(W)     add (4|M0)               r75.0<1>:f    r97.0<1;1,0>:f    r101.0<1;1,0>:f  {I@2}
        add (8|M0)               r65.0<1>:f    r109.0<1;1,0>:f   acc2.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r75.4<1>:f    r75.0<0;1,0>:f    r75.2<0;1,0>:f   {F@2}
(W)     add (1|M0)               r75.5<1>:f    r75.1<0;1,0>:f    r75.3<0;1,0>:f  
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r64.0<1>:f      
(W)     add (1|M0)               r3.3<1>:f     r75.4<0;1,0>:f    r75.5<0;1,0>:f   {F@2}
(W)     mov (4|M0)               r76.0<1>:ud   r65.4<1;1,0>:ud                  {F@2}
(W)     mov (8|M0)               r75.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r75.0<1>:f    r110.0<1;1,0>:f   r104.0<1;1,0>:f  {Compacted,I@1}
(W)     mov (8|M0)               r103.0<1>:ud  0x0:ud                             
(W)     mov (8|M0)               r117.0<1>:ud  0x0:ud                             
(W)     add (4|M0)               r67.0<1>:f    r65.0<1;1,0>:f    r76.0<1;1,0>:f  
(W)     mov (4|M0)               r97.0<1>:ud   r75.4<1;1,0>:ud                  {F@2}
        add (8|M0)               r103.0<1>:f   r106.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@3}
        add (8|M0)               r117.0<1>:f   r108.0<1;1,0>:f   r114.0<1;1,0>:f  {Compacted,I@2}
(W)     add (1|M0)               r67.4<1>:f    r67.0<0;1,0>:f    r67.2<0;1,0>:f   {F@3}
(W)     add (1|M0)               r67.5<1>:f    r67.1<0;1,0>:f    r67.3<0;1,0>:f  
(W)     add (4|M0)               r74.0<1>:f    r75.0<1;1,0>:f    r97.0<1;1,0>:f   {I@1}
(W)     mov (4|M0)               r67.0<1>:ud   r103.4<1;1,0>:ud                 {A@2}
(W)     mov (4|M0)               r75.0<1>:ud   r117.4<1;1,0>:ud                 {F@1}
(W)     mov (8|M0)               r108.0<1>:ud  0x0:ud                             
(W)     mov (8|M0)               r97.0<1>:ud   0x0:ud                             
(W)     add (4|M0)               r123.0<1>:f   r103.0<1;1,0>:f   r67.0<1;1,0>:f   {I@4}
(W)     add (4|M0)               r66.0<1>:f    r117.0<1;1,0>:f   r75.0<1;1,0>:f   {I@3}
        add (8|M0)               r108.0<1>:f   r107.0<1;1,0>:f   r113.0<1;1,0>:f  {Compacted,I@2}
        add (8|M0)               r97.0<1>:f    r105.0<1;1,0>:f   r115.0<1;1,0>:f  {Compacted,I@1}
(W)     mov (8|M0)               r75.0<1>:ud   0x0:ud                              {F@3}
        add (8|M0)               r75.0<1>:f    r102.0<1;1,0>:f   acc0.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r74.4<1>:f    r74.0<0;1,0>:f    r74.2<0;1,0>:f  
(W)     add (1|M0)               r74.5<1>:f    r74.1<0;1,0>:f    r74.3<0;1,0>:f  
(W)     add (1|M0)               r123.4<1>:f   r123.0<0;1,0>:f   r123.2<0;1,0>:f 
(W)     add (1|M0)               r123.5<1>:f   r123.1<0;1,0>:f   r123.3<0;1,0>:f 
(W)     add (1|M0)               r66.4<1>:f    r66.0<0;1,0>:f    r66.2<0;1,0>:f  
(W)     add (1|M0)               r66.5<1>:f    r66.1<0;1,0>:f    r66.3<0;1,0>:f  
(W)     mov (8|M0)               r102.0<1>:w   0x76543210:v                               {F@7}
(W)     mov (4|M0)               r74.0<1>:ud   r108.4<1;1,0>:ud                 {A@5}
(W)     mov (4|M0)               r123.0<1>:ud  r75.4<1;1,0>:ud                  {A@3}
(W)     mov (4|M0)               r66.0<1>:ud   r97.4<1;1,0>:ud                  {A@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r102.0<1;1,0>:w   0:w               {I@4}
(W)     add (4|M0)               r65.0<1>:f    r108.0<1;1,0>:f   r74.0<1;1,0>:f   {I@4}
(W)     add (4|M0)               r116.0<1>:f   r75.0<1;1,0>:f    r123.0<1;1,0>:f  {I@3}
(W)     add (4|M0)               r117.0<1>:f   r97.0<1;1,0>:f    r66.0<1;1,0>:f   {I@2}
(W)     add (1|M0)               r65.4<1>:f    r65.0<0;1,0>:f    r65.2<0;1,0>:f   {F@3}
(W)     add (1|M0)               r65.5<1>:f    r65.1<0;1,0>:f    r65.3<0;1,0>:f  
(W)     add (1|M0)               r116.4<1>:f   r116.0<0;1,0>:f   r116.2<0;1,0>:f  {F@4}
(W)     add (1|M0)               r116.5<1>:f   r116.1<0;1,0>:f   r116.3<0;1,0>:f 
(W)     add (1|M0)               r117.4<1>:f   r117.0<0;1,0>:f   r117.2<0;1,0>:f  {F@5}
(W)     add (1|M0)               r117.5<1>:f   r117.1<0;1,0>:f   r117.3<0;1,0>:f 
(W)     add (1|M0)               r3.6<1>:f     r67.4<0;1,0>:f    r67.5<0;1,0>:f  
(W)     add (1|M0)               r3.4<1>:f     r74.4<0;1,0>:f    r74.5<0;1,0>:f  
(W)     add (1|M0)               r3.7<1>:f     r123.4<0;1,0>:f   r123.5<0;1,0>:f 
(W)     add (1|M0)               r3.5<1>:f     r66.4<0;1,0>:f    r66.5<0;1,0>:f  
(W)     add (1|M0)               r65.0<1>:f    r65.4<0;1,0>:f    r65.5<0;1,0>:f   {F@7}
(W)     add (1|M0)               r65.1<1>:f    r116.4<0;1,0>:f   r116.5<0;1,0>:f  {F@7}
(W)     add (1|M0)               r65.2<1>:f    r117.4<0;1,0>:f   r117.5<0;1,0>:f  {F@7}
(~f1.1) goto (8|M0)                          L9152                  L9152                
L8656:
(W)     send.dc0 (16|M0)         r101     r72     null:0  0x0            0x021C0002           {$8} // wr:1h+0, rd:1; hword scratch block read x1
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.1<0;1,0>:ud    r101.0<0;1,0>:ud {$8.dst}
(~f1.0) goto (8|M0)                          L8896                  L8896                
L8704:
(W)     send.dc0 (16|M0)         r97      r72     null:0  0x0            0x021C0000           {$9} // wr:1h+0, rd:1; hword scratch block read x1
(W)     sel (1|M0)    (ge)f0.0   r115.0<1>:f   r3.3<0;1,0>:f     0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r114.0<1>:f   r3.6<0;1,0>:f     0.0:f               {F@7}
(W)     add (1|M0)               r114.1<1>:f   r115.0<0;1,0>:f   0.0:f               {Compacted,F@2}
(W)     sel (1|M0)    (ge)f0.0   r113.0<1>:f   r65.0<0;1,0>:f    0.0:f              
(W)     add (1|M0)               r113.1<1>:f   r114.1<0;1,0>:f   r114.0<0;1,0>:f  {Compacted,F@2}
(W)     sel (1|M0)    (ge)f0.0   r111.0<1>:f   r65.2<0;1,0>:f    0.0:f              
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r111.1<1>:f   r113.1<0;1,0>:f   r113.0<0;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r115.0<1>:f   r111.1<0;1,0>:f   r111.0<0;1,0>:f  {Compacted,F@1}
(W)     shl (1|M0)               r103.0<1>:d   r97.0<0;1,0>:d    1:w               {Compacted,$9.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r103.0<0;1,0>:d   r2.2<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r110.0<1>:d   r103.0<0;1,0>:d   r2.1<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r109.0<1>:d   r110.0<0;1,0>:d   r3.1<0;1,0>:d    {Compacted,I@1}
(W)     shl (1|M0)               r110.0<1>:ud  r109.0<0;1,0>:d   2:w               {I@1}
(W)     send.ugm (1|M0)          null     r110    r115:1  a0.0        0x22008504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L8896:
        join (8|M0)                          L9152                                
L8912:
(W)     send.dc0 (16|M0)         r76      r72     null:0  0x0            0x021C0003           {$10} // wr:1h+0, rd:1; hword scratch block read x1
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.1<0;1,0>:ud    r76.0<0;1,0>:ud  {$10.dst}
(~f0.1) goto (8|M0)                          L9152                  L9152                
L8960:
(W)     send.dc0 (16|M0)         r75      r72     null:0  0x0            0x021C0001           {$11} // wr:1h+0, rd:1; hword scratch block read x1
(W)     sel (1|M0)    (ge)f0.0   r108.0<1>:f   r3.4<0;1,0>:f     0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r107.0<1>:f   r3.5<0;1,0>:f     0.0:f              
(W)     add (1|M0)               r107.1<1>:f   r108.0<0;1,0>:f   0.0:f               {Compacted,F@2}
(W)     sel (1|M0)    (ge)f0.0   r106.0<1>:f   r3.7<0;1,0>:f     0.0:f              
(W)     add (1|M0)               r65.0<1>:f    r107.1<0;1,0>:f   r107.0<0;1,0>:f  {Compacted,F@2}
(W)     sel (1|M0)    (ge)f0.0   r105.0<1>:f   r65.1<0;1,0>:f    0.0:f              
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r123.0<1>:f   r65.0<0;1,0>:f    r106.0<0;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r109.0<1>:f   r123.0<0;1,0>:f   r105.0<0;1,0>:f  {Compacted,F@1}
(W)     add (1|M0)               r102.0<1>:d   r75.0<0;1,0>:d    1:w               {Compacted,$11.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r102.0<0;1,0>:d   r2.2<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r104.0<1>:d   r102.0<0;1,0>:d   r2.1<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r103.0<1>:d   r104.0<0;1,0>:d   r3.1<0;1,0>:d    {Compacted,I@1}
(W)     shl (1|M0)               r107.0<1>:ud  r103.0<0;1,0>:d   2:w               {I@1}
(W)     send.ugm (1|M0)          null     r107    r109:1  a0.0        0x22008504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L9152:
        join (8|M0)                          L9248                                
L9168:
(W)     send.dc0 (16|M0)         r74      r72     null:0  0x0            0x021C0004           {$12} // wr:1h+0, rd:1; hword scratch block read x1
(W)     shl (1|M0)               r102.0<1>:d   r2.3<0;1,0>:d     4:w               {Compacted}
(W)     add (1|M0)               r3.1<1>:d     r102.0<0;1,0>:d   r3.1<0;1,0>:d    {I@1}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.1<0;1,0>:ud    r74.0<0;1,0>:ud  {I@1}
(f0.0)  goto.b (8|M0)                        L9248                  L3776                
L9248:
        join (8|M0)                          L9264                                
L9264:
(W)     mov (8|M0)               r112.0<1>:f   r72.0<1;1,0>:f                   {Compacted,$13.src}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L9288:
(W)     mov (16|M0)              null<1>:ud    0x26E3B6E4:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC073245F:ud                             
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
