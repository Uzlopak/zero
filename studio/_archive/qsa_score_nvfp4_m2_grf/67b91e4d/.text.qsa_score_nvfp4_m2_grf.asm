L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r39.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r40.0<1>:d    r39.7<0;1,0>:d                   {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     mov (8|M0)               r41.0<1>:w    0x76543210:v                              
(W)     shl (1|M0)               r4.0<1>:ud    r40.0<0;1,0>:d    5:w               {I@3}
(W)     shl (1|M0)               r236.4<1>:d   r40.0<0;1,0>:d    1:w               {Compacted}
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x2210C500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add (1|M0)               r236.5<1>:d   r236.4<0;1,0>:d   1:w               {I@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r236.5<0;1,0>:ud  r2.2<0;1,0>:ud   {I@1}
(W)     mov (8|M0)               r42.0<1>:f    r5.0<1;1,0>:f                    {Compacted,$1.dst}
(W)     add (1|M0)               r3.2<1>:d     r42.0<0;1,0>:d    1:w               {Compacted,F@1}
(W)     shr (1|M0)               r40.1<1>:ud   r3.2<0;1,0>:ud    2:w               {I@1}
(f1.1)  goto (8|M0)                          L304                  L304                
L272:
(W)     mov (1|M0)               r40.2<1>:d    0:w                              
        goto (8|M0)                          L304                  L352                
L304:
        join (8|M0)                          L352                                
L320:
(W)     add (1|M0)               r3.2<1>:d     r42.4<0;1,0>:d    1:w              
(W)     shr (1|M0)               r40.2<1>:ud   r3.2<0;1,0>:ud    2:w               {I@1}
L352:
        join (8|M0)                          L368                                
L368:
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r40.2<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W&f0.0) cmp (8|M0)   (le)f0.0   null<1>:ud    r40.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(f0.0)  goto (8|M0)                          L8144                  L8144                
L416:
(W)     shl (1|M0)               r3.2<1>:d     r40.0<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     cmp (1|M0)    (le)f1.0   null<1>:ud    r40.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     cmp (1|M0)    (le)f0.1   null<1>:ud    r40.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r40.2<0;1,0>:ud   r2.0<0;1,0>:ud  
        or (8|M0)                acc0.0<1>:d   r3.2<0;1,0>:d     r41.0<1;1,0>:uw  {Compacted,I@5}
        shl (8|M0)               r43.0<1>:d    acc0.0<1;1,0>:d   4:w              
(W&~f1.0) sel (1|M0)             r40.3<1>:d    r40.1<0;1,0>:d    0:w              
(W&~f0.1) sel (1|M0)             r40.4<1>:d    r40.2<0;1,0>:d    0:w              
        send.ugm (8|M0)          r44      r43     null:0  a0.0        0x22403500           {ExBSO,A@3,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L1360                  L1360                
L576:
        mov (8|M0)               r48.0<1>:ud   0x0:ud                             
        mov (8|M0)               r49.0<1>:ud   0x0:ud                             
        mov (8|M0)               r50.0<1>:ud   0x0:ud                             
        mov (8|M0)               r51.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:ud   0x0:ud                             
        mov (8|M0)               r53.0<1>:ud   0x0:ud                             
        mov (8|M0)               r54.0<1>:ud   0x0:ud                             
        mov (8|M0)               r55.0<1>:ud   0x0:ud                             
        mov (8|M0)               r56.0<1>:ud   0x0:ud                             
        mov (8|M0)               r57.0<1>:ud   0x0:ud                             
        mov (8|M0)               r58.0<1>:ud   0x0:ud                             
        mov (8|M0)               r59.0<1>:ud   0x0:ud                             
        mov (8|M0)               r60.0<1>:ud   0x0:ud                             
        mov (8|M0)               r61.0<1>:ud   0x0:ud                             
        mov (8|M0)               r62.0<1>:ud   0x0:ud                             
        mov (8|M0)               r63.0<1>:ud   0x0:ud                             
        mov (8|M0)               r64.0<1>:ud   0x0:ud                             
        mov (8|M0)               r65.0<1>:ud   0x0:ud                             
        mov (8|M0)               r66.0<1>:ud   0x0:ud                             
        mov (8|M0)               r67.0<1>:ud   0x0:ud                             
        mov (8|M0)               r68.0<1>:ud   0x0:ud                             
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r70.0<1>:ud   0x0:ud                             
        mov (8|M0)               r71.0<1>:ud   0x0:ud                             
        mov (8|M0)               r72.0<1>:ud   0x0:ud                             
        mov (8|M0)               r73.0<1>:ud   0x0:ud                             
        mov (8|M0)               r74.0<1>:ud   0x0:ud                             
        mov (8|M0)               r75.0<1>:ud   0x0:ud                             
        mov (8|M0)               r76.0<1>:ud   0x0:ud                             
        mov (8|M0)               r77.0<1>:ud   0x0:ud                             
        mov (8|M0)               r78.0<1>:ud   0x0:ud                             
        mov (8|M0)               r79.0<1>:ud   0x0:ud                             
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L1360                  L1904                
L1360:
        join (8|M0)                          L1904                                
L1376:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        or (8|M0)                r4.0<1>:d     r43.0<1;1,0>:d    2048:w              
        add (8|M0)               r5.0<1>:d     r43.0<1;1,0>:d    2176:w              
        add (8|M0)               r6.0<1>:d     r43.0<1;1,0>:d    2304:w              
        add (8|M0)               r7.0<1>:d     r43.0<1;1,0>:d    2432:w              
        or (8|M0)                r8.0<1>:d     r43.0<1;1,0>:d    2560:w              
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    2688:w              
        add (8|M0)               r10.0<1>:d    r43.0<1;1,0>:d    2816:w              
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    2944:w              
        or (8|M0)                r12.0<1>:d    r43.0<1;1,0>:d    3072:w              
        add (8|M0)               r13.0<1>:d    r43.0<1;1,0>:d    3200:w              
        add (8|M0)               r14.0<1>:d    r43.0<1;1,0>:d    3328:w              
        add (8|M0)               r15.0<1>:d    r43.0<1;1,0>:d    3456:w              
        or (8|M0)                r16.0<1>:d    r43.0<1;1,0>:d    3584:w              
        add (8|M0)               r17.0<1>:d    r43.0<1;1,0>:d    3712:w              
        add (8|M0)               r18.0<1>:d    r43.0<1;1,0>:d    3840:w              
        add (8|M0)               r19.0<1>:d    r43.0<1;1,0>:d    3968:w              
        send.ugm (8|M0)          r76      r4      null:0  a0.0        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r80      r5      null:0  a0.0        0x22403500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r72      r6      null:0  a0.0        0x22403500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r84      r7      null:0  a0.0        0x22403500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r68      r8      null:0  a0.0        0x22403500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r88      r9      null:0  a0.0        0x22403500           {ExBSO,A@7,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r64      r10     null:0  a0.0        0x22403500           {ExBSO,A@7,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r92      r11     null:0  a0.0        0x22403500           {ExBSO,A@7,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r60      r12     null:0  a0.0        0x22403500           {ExBSO,A@7,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r96      r13     null:0  a0.0        0x22403500           {ExBSO,A@7,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r56      r14     null:0  a0.0        0x22403500           {ExBSO,A@6,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r100     r15     null:0  a0.0        0x22403500           {ExBSO,A@5,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r52      r16     null:0  a0.0        0x22403500           {ExBSO,A@4,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r104     r17     null:0  a0.0        0x22403500           {ExBSO,A@3,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r48      r18     null:0  a0.0        0x22403500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r108     r19     null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
L1904:
        join (8|M0)                          L8144                                
L1920:
(W)     shl (1|M0)               r3.2<1>:d     r39.1<0;1,0>:d    4:w              
(W)     sel (1|M0)    (ge)f0.0   r40.6<1>:ud   r40.3<0;1,0>:ud   r40.4<0;1,0>:ud 
(W)     add (1|M0)               r40.5<1>:d    r39.8<0;1,0>:ub   r3.2<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r40.5<0;1,0>:ud   r40.6<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L8144                  L8144                
L2000:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r43.0<1;1,0>:d    1792:w               {Compacted,$3.src}
        or (8|M0)                r5.0<1>:d     r43.0<1;1,0>:d    1536:w               {Compacted,$4.src}
        add (8|M0)               r6.0<1>:d     r43.0<1;1,0>:d    1280:w               {Compacted,$5.src}
        or (8|M0)                r7.0<1>:d     r43.0<1;1,0>:d    1024:w               {Compacted,$6.src}
        add (8|M0)               r8.0<1>:d     r43.0<1;1,0>:d    768:w               {Compacted,$7.src}
        or (8|M0)                r9.0<1>:d     r43.0<1;1,0>:d    512:w               {Compacted,$8.src}
        add (8|M0)               r10.0<1>:d    r43.0<1;1,0>:d    256:w               {Compacted,$9.src}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    128:w               {Compacted,$10.src}
        add (8|M0)               r12.0<1>:d    r43.0<1;1,0>:d    384:w               {Compacted,$11.src}
        add (8|M0)               r13.0<1>:d    r43.0<1;1,0>:d    640:w               {Compacted,$12.src}
        add (8|M0)               r14.0<1>:d    r43.0<1;1,0>:d    896:w               {Compacted,$13.src}
        add (8|M0)               r15.0<1>:d    r43.0<1;1,0>:d    1152:w               {Compacted,$14.src}
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    1408:w               {Compacted,$15.src}
        add (8|M0)               r17.0<1>:d    r43.0<1;1,0>:d    1664:w               {Compacted,$0.src}
        add (8|M0)               r18.0<1>:d    r43.0<1;1,0>:d    1920:w               {Compacted,$1.src}
(W)     mul (2|M0)               acc0.0<1>:d   r236.4<1;1,0>:d   r2.2<0;1,0>:uw  
        send.ugm (8|M0)          r176     r4      null:0  a0.0        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r180     r5      null:0  a0.0        0x22403500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r184     r6      null:0  a0.0        0x22403500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r188     r7      null:0  a0.0        0x22403500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r192     r8      null:0  a0.0        0x22403500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r196     r9      null:0  a0.0        0x22403500           {ExBSO,A@7,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r200     r10     null:0  a0.0        0x22403500           {ExBSO,A@7,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r204     r11     null:0  a0.0        0x22403500           {ExBSO,A@7,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r208     r12     null:0  a0.0        0x22403500           {ExBSO,A@7,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r212     r13     null:0  a0.0        0x22403500           {ExBSO,A@7,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r216     r14     null:0  a0.0        0x22403500           {ExBSO,A@6,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r220     r15     null:0  a0.0        0x22403500           {ExBSO,A@5,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r224     r16     null:0  a0.0        0x22403500           {ExBSO,A@4,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r228     r17     null:0  a0.0        0x22403500           {ExBSO,A@3,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r232     r18     null:0  a0.0        0x22403500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r112.0<1>:ud  r108.0<1;1,0>:ud                 {$2.dst}
        mov (8|M0)               r113.0<1>:ud  r109.0<1;1,0>:ud                
        mov (8|M0)               r114.0<1>:ud  r110.0<1;1,0>:ud                
        mov (8|M0)               r115.0<1>:ud  r111.0<1;1,0>:ud                
        mov (8|M0)               r116.0<1>:ud  r104.0<1;1,0>:ud                 {$0.dst}
        mov (8|M0)               r117.0<1>:ud  r105.0<1;1,0>:ud                
        mov (8|M0)               r118.0<1>:ud  r106.0<1;1,0>:ud                
        mov (8|M0)               r119.0<1>:ud  r107.0<1;1,0>:ud                
        mov (8|M0)               r120.0<1>:ud  r100.0<1;1,0>:ud                 {$14.dst}
        mov (8|M0)               r121.0<1>:ud  r101.0<1;1,0>:ud                
        mov (8|M0)               r122.0<1>:ud  r102.0<1;1,0>:ud                
        mov (8|M0)               r123.0<1>:ud  r103.0<1;1,0>:ud                
        mov (8|M0)               r124.0<1>:ud  r96.0<1;1,0>:ud                  {$12.dst}
        mov (8|M0)               r125.0<1>:ud  r97.0<1;1,0>:ud                 
        mov (8|M0)               r126.0<1>:f   r98.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r127.0<1>:f   r99.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r128.0<1>:f   r92.0<1;1,0>:f                   {Compacted,$10.dst}
        mov (8|M0)               r129.0<1>:f   r93.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r130.0<1>:f   r94.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r131.0<1>:f   r95.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r132.0<1>:f   r88.0<1;1,0>:f                   {Compacted,$8.dst}
        mov (8|M0)               r133.0<1>:f   r89.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r134.0<1>:f   r90.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r135.0<1>:f   r91.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r136.0<1>:f   r84.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r137.0<1>:f   r85.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r138.0<1>:f   r86.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r139.0<1>:f   r87.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r140.0<1>:f   r80.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r141.0<1>:f   r81.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r142.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r143.0<1>:f   r83.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r144.0<1>:f   r79.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r145.0<1>:f   r78.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r146.0<1>:f   r77.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r147.0<1>:f   r76.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r148.0<1>:f   r75.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r149.0<1>:f   r74.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r150.0<1>:f   r73.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r151.0<1>:f   r72.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r152.0<1>:f   r71.0<1;1,0>:f                   {Compacted,$7.dst}
        mov (8|M0)               r153.0<1>:f   r70.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r154.0<1>:f   r69.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r155.0<1>:f   r68.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r156.0<1>:f   r67.0<1;1,0>:f                   {Compacted,$9.dst}
        mov (8|M0)               r157.0<1>:f   r66.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r158.0<1>:f   r65.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r159.0<1>:f   r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r160.0<1>:f   r63.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (8|M0)               r161.0<1>:f   r62.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r162.0<1>:f   r61.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r163.0<1>:f   r60.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r164.0<1>:f   r59.0<1;1,0>:f                   {Compacted,$13.dst}
        mov (8|M0)               r165.0<1>:f   r58.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r166.0<1>:f   r57.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r167.0<1>:f   r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r168.0<1>:f   r55.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r169.0<1>:f   r54.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r170.0<1>:f   r53.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r171.0<1>:f   r52.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r172.0<1>:f   r51.0<1;1,0>:f                   {Compacted,$1.dst}
        mov (8|M0)               r173.0<1>:f   r50.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r174.0<1>:f   r49.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r175.0<1>:f   r48.0<1;1,0>:f                   {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r41.0<1;1,0>:w    0:w              
(W)     shl (1|M0)               r40.7<1>:d    r2.3<0;1,0>:d     4:w              
(W)     mach (2|M0)              r237.0<1>:d   r236.4<1;1,0>:d   r2.1<0;1,0>:d   
L3064:
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:d     r40.5<0;1,0>:d    7:w               {Compacted,$3.src}
        sync.allrd                           ($2,$5,$6,$7)                
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        shl (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     20:w               {Compacted,$8.src}
        and (8|M0)               r11.0<1>:d    r5.0<1;1,0>:d     127:w               {Compacted,$10.src}
        and (8|M0)    (eq)f1.0   null<1>:d     r5.0<1;1,0>:d     128:w              
        shl (8|M0)               r13.0<1>:d    r5.0<1;1,0>:d     12:w               {Compacted,$12.src}
        and (8|M0)               r15.0<1>:d    r5.0<1;1,0>:d     32512:w               {$14.src}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     133169152:d               {I@5}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r11.0<1;1,0>:d    127:w               {I@5}
        and (8|M0)    (eq)f1.1   null<1>:d     r5.0<1;1,0>:d     0x8000:uw             
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    133169152:d               {I@5}
        shr (8|M0)               r16.0<1>:ud   r5.0<1;1,0>:ud    4:w               {$15.src}
        sync.nop                             null                             {Compacted,$9.src}
        mul (8|M0)               r10.0<1>:f    r9.0<1;1,0>:f     1.329228e+36:f               {Compacted,I@5}
        shl (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,F@1}
        shl (8|M0)               r17.0<1>:d    r6.0<1;1,0>:d     20:w               {Compacted,$0.src}
        sync.nop                             null                             {Compacted,$13.src}
        mul (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    133169152:d               {I@3}
(~f1.0) mov (8|M0)               r10.0<1>:f    -r10.0<1;1,0>:f                 
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     133169152:d               {I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r15.0<1;1,0>:d    32512:w               {F@1}
(~f1.1) mov (8|M0)               r14.0<1>:f    -r14.0<1;1,0>:f                 
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    133169152:d               {I@4}
(~f0.1) sel (8|M0)               r12.0<1>:f    r10.0<1;1,0>:f    qnan(0x3FFFFF):f               {$11.src}
        and (8|M0)               r10.0<1>:d    r5.0<1;1,0>:d     8323072:d               {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r5.0<1;1,0>:d     8388608:d              
        mul (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f     1.329228e+36:f               {Compacted,I@5}
        mul (8|M0)               r15.0<1>:f    r16.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
(~f1.0) sel (8|M0)               r4.0<1>:f     r14.0<1;1,0>:f    qnan(0x3FFFFF):f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    8323072:d               {I@2}
        and (8|M0)               r14.0<1>:d    r5.0<1;1,0>:d     2130706432:d               {F@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r5.0<1;1,0>:d     0:w              
        shl (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     12:w               {Compacted,$1.src}
(~f0.1) mov (8|M0)               r11.0<1>:f    -r11.0<1;1,0>:f                 
        mul (8|M0)               r10.0<1>:f    r17.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r14.0<1;1,0>:d    2130706432:d               {A@2}
        shl (8|M0)               r19.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    133169152:d               {I@3}
(~f1.1) sel (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     127:w               {Compacted,F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     128:w              
(f1.0)  mov (8|M0)               r15.0<1>:f    -r15.0<1;1,0>:f                 
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    133169152:d               {I@4}
        mul (8|M0)               r14.0<1>:f    r18.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r11.0<1;1,0>:d    127:w               {A@2}
        shr (8|M0)               r20.0<1>:ud   r6.0<1;1,0>:ud    4:w              
(~f0.1) sel (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r15.0<1>:d    r6.0<1;1,0>:d     32512:w               {F@1}
(~f1.1) mov (8|M0)               r10.0<1>:f    -r10.0<1;1,0>:f                 
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     0x8000:uw             
        mul (8|M0)               r11.0<1>:f    r19.0<1;1,0>:f    1.329228e+36:f               {Compacted,A@4}
        shl (8|M0)               r21.0<1>:d    r7.0<1;1,0>:d     20:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r15.0<1;1,0>:d    32512:w               {A@2}
(~f1.0) sel (8|M0)               r16.0<1>:f    r10.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     8323072:d               {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r6.0<1;1,0>:d     8388608:d              
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    133169152:d              
(~f0.1) mov (8|M0)               r14.0<1>:f    -r14.0<1;1,0>:f                 
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    133169152:d               {I@5}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    8323072:d               {A@1}
        shl (8|M0)               r22.0<1>:d    r7.0<1;1,0>:d     12:w               {Compacted}
        mul (8|M0)               r15.0<1>:f    r20.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
(~f1.1) sel (8|M0)               acc5.0<1>:f   r14.0<1;1,0>:f    qnan(0x3FFFFF):f              
(~f1.0) mov (8|M0)               r11.0<1>:f    -r11.0<1;1,0>:f                 
        and (8|M0)               r14.0<1>:d    r6.0<1;1,0>:d     2130706432:d               {F@2}
        cmp (8|M0)    (lt)f1.1   null<1>:d     r6.0<1;1,0>:d     0:w              
        mul (8|M0)               r10.0<1>:f    r21.0<1;1,0>:f    1.329228e+36:f               {Compacted,A@4}
        shl (8|M0)               r23.0<1>:d    r7.0<1;1,0>:d     4:w               {Compacted}
(~f0.1) sel (8|M0)               acc6.0<1>:f   r11.0<1;1,0>:f    qnan(0x3FFFFF):f               {F@2}
        and (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     127:w               {Compacted,F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r7.0<1;1,0>:d     128:w              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r14.0<1;1,0>:d    2130706432:d               {I@5}
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    133169152:d              
(f1.1)  mov (8|M0)               r15.0<1>:f    -r15.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f1.1   null<1>:d     r11.0<1;1,0>:d    127:w               {A@1}
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    133169152:d              
        shr (8|M0)               r24.0<1>:ud   r7.0<1;1,0>:ud    4:w              
        mul (8|M0)               r14.0<1>:f    r22.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
(~f0.1) mov (8|M0)               r10.0<1>:f    -r10.0<1;1,0>:f                 
(~f1.0) sel (8|M0)               acc7.0<1>:f   r15.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r15.0<1>:d    r7.0<1;1,0>:d     32512:w               {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r7.0<1;1,0>:d     0x8000:uw             
        mul (8|M0)               r11.0<1>:f    r23.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
(~f1.1) sel (8|M0)               r20.0<1>:f    r10.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     8323072:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r7.0<1;1,0>:d     8388608:d              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r15.0<1;1,0>:d    32512:w               {I@4}
        shl (8|M0)               r25.0<1>:d    r8.0<1;1,0>:d     20:w               {Compacted}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    133169152:d              
(~f1.0) mov (8|M0)               r14.0<1>:f    -r14.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f1.0   null<1>:d     r10.0<1;1,0>:d    8323072:d               {A@1}
        shl (8|M0)               r26.0<1>:d    r8.0<1;1,0>:d     12:w               {Compacted}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    133169152:d               {I@4}
(~f1.1) mov (8|M0)               r11.0<1>:f    -r11.0<1;1,0>:f                 
(~f0.1) sel (8|M0)               r21.0<1>:f    r14.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r14.0<1>:d    r7.0<1;1,0>:d     2130706432:d               {F@1}
        cmp (8|M0)    (lt)f0.1   null<1>:d     r7.0<1;1,0>:d     0:w              
        mul (8|M0)               r15.0<1>:f    r24.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@6}
(~f1.0) sel (8|M0)               acc4.0<1>:f   r11.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r11.0<1>:d    r8.0<1;1,0>:d     127:w               {Compacted,F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r8.0<1;1,0>:d     128:w              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r14.0<1;1,0>:d    2130706432:d               {I@4}
        mul (8|M0)               r10.0<1>:f    r25.0<1;1,0>:f    1.329228e+36:f               {Compacted}
        shl (8|M0)               r27.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted}
(f0.1)  mov (8|M0)               r15.0<1>:f    -r15.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f0.1   null<1>:d     r11.0<1;1,0>:d    127:w               {A@1}
        and (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    133169152:d              
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$2.dst}
(~f1.0) mov (8|M0)               r10.0<1>:f    -r10.0<1;1,0>:f                 
(~f1.1) sel (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     32512:w               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r8.0<1;1,0>:d     0x8000:uw             
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    133169152:d               {I@5}
        mul (8|M0)               r14.0<1>:f    r26.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
(~f0.1) sel (8|M0)               r24.0<1>:f    r10.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     8323072:d               {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r8.0<1;1,0>:d     8388608:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r15.0<1;1,0>:d    32512:w               {I@5}
        shr (8|M0)               r28.0<1>:ud   r8.0<1;1,0>:ud    4:w              
        mul (8|M0)               r11.0<1>:f    r27.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r46.0<1>:f      
(~f1.1) mov (8|M0)               r14.0<1>:f    -r14.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    8323072:d               {A@1}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    133169152:d               {I@2}
(~f0.1) mov (8|M0)               r11.0<1>:f    -r11.0<1;1,0>:f                 
        mul (8|M0)               r7.0<1>:f     acc3.0<1;1,0>:f   r199.0<1;1,0>:f  {Compacted,$8.dst}
        mad (8|M0)               r10.0<1>:f    acc1.0<1;0>:f     r4.0<1;0>:f       r45.0<1>:f       {I@2}
(~f1.0) sel (8|M0)               r25.0<1>:f    r14.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     2130706432:d               {F@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r8.0<1;1,0>:d     0:w              
        mul (8|M0)               r15.0<1>:f    r28.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@3}
(~f1.1) sel (8|M0)               r26.0<1>:f    r11.0<1;1,0>:f    qnan(0x3FFFFF):f              
        mad (8|M0)               acc1.0<1>:f   r7.0<1;0>:f       acc2.0<1;0>:f     r198.0<1>:f      {Compacted}
        mad (8|M0)               r11.0<1>:f    r10.0<1;0>:f      r12.0<1;0>:f      r44.0<1>:f       {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r14.0<1;1,0>:d    2130706432:d               {I@2}
        mul (8|M0)               r10.0<1>:f    acc3.0<1;1,0>:f   r152.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r32.0<1>:f    acc3.0<1;1,0>:f   r144.0<1;1,0>:f  {Compacted}
(f1.0)  mov (8|M0)               r15.0<1>:f    -r15.0<1;1,0>:f                  {F@6}
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     r4.0<1;0>:f       r197.0<1>:f      {I@1}
        add (8|M0)               r31.0<1>:f    r11.0<1;1,0>:f    0.0:f               {Compacted,F@5}
        mad (8|M0)               r11.0<1>:f    r10.0<1;0>:f      acc2.0<1;0>:f     r153.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r28.0<1>:f    r32.0<1;0>:f      acc2.0<1;0>:f     r145.0<1>:f      {Compacted,F@5}
(~f0.1) sel (8|M0)               acc1.0<1>:f   r15.0<1;1,0>:f    qnan(0x3FFFFF):f               {F@5}
        mad (8|M0)               r15.0<1>:f    r14.0<1;0>:f      r12.0<1;0>:f      r196.0<1>:f      {Compacted,F@5}
        mul (8|M0)               r14.0<1>:f    acc3.0<1;1,0>:f   r160.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r30.0<1>:f    r11.0<1;0>:f      r4.0<1;0>:f       r154.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r33.0<1>:f    r28.0<1;0>:f      r4.0<1;0>:f       r146.0<1>:f      {Compacted,F@5}
        add (8|M0)               r29.0<1>:f    r15.0<1;1,0>:f    0.0:f               {Compacted,F@4}
        mad (8|M0)               r15.0<1>:f    r14.0<1;0>:f      acc2.0<1;0>:f     r161.0<1>:f      {Compacted,F@4}
        mad (8|M0)               r32.0<1>:f    r30.0<1;0>:f      r12.0<1;0>:f      r155.0<1>:f      {Compacted,F@4}
        mul (8|M0)               r30.0<1>:f    acc3.0<1;1,0>:f   r183.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r5.0<1>:f     r33.0<1;0>:f      r12.0<1;0>:f      r147.0<1>:f      {Compacted,F@5}
        mul (8|M0)               r33.0<1>:f    acc3.0<1;1,0>:f   r191.0<1;1,0>:f  {Compacted,$6.dst}
        mad (8|M0)               r35.0<1>:f    r15.0<1;0>:f      r4.0<1;0>:f       r162.0<1>:f      {Compacted,F@5}
        add (8|M0)               r28.0<1>:f    r32.0<1;1,0>:f    0.0:f               {Compacted,F@5}
        mad (8|M0)               r32.0<1>:f    r30.0<1;0>:f      acc2.0<1;0>:f     r182.0<1>:f      {Compacted,F@5}
        add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     0.0:f               {Compacted,F@5}
        mad (8|M0)               r5.0<1>:f     r33.0<1;0>:f      acc2.0<1;0>:f     r190.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r10.0<1>:f    r35.0<1;0>:f      r12.0<1;0>:f      r163.0<1>:f      {Compacted,F@5}
        mul (8|M0)               r35.0<1>:f    acc7.0<1;1,0>:f   r207.0<1;1,0>:f  {Compacted,$10.dst}
        mad (8|M0)               r36.0<1>:f    r32.0<1;0>:f      r4.0<1;0>:f       r181.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r34.0<1>:f    r5.0<1;0>:f       r4.0<1;0>:f       r189.0<1>:f      {Compacted,F@4}
        add (8|M0)               r11.0<1>:f    r10.0<1;1,0>:f    0.0:f               {Compacted,F@4}
        mad (8|M0)               r10.0<1>:f    r35.0<1;0>:f      acc6.0<1;0>:f     r206.0<1>:f      {Compacted,F@4}
        mad (8|M0)               r33.0<1>:f    r36.0<1;0>:f      r12.0<1;0>:f      r180.0<1>:f      {Compacted,F@4}
        mul (8|M0)               r36.0<1>:f    acc7.0<1;1,0>:f   r143.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r7.0<1>:f     r34.0<1;0>:f      r12.0<1;0>:f      r188.0<1>:f      {Compacted,F@5}
        mul (8|M0)               r34.0<1>:f    acc3.0<1;1,0>:f   r168.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      acc5.0<1;0>:f     r205.0<1>:f      {Compacted,F@5}
        add (8|M0)               r5.0<1>:f     r33.0<1;1,0>:f    0.0:f               {Compacted,F@5}
        mad (8|M0)               r33.0<1>:f    r36.0<1;0>:f      acc6.0<1;0>:f     r142.0<1>:f      {Compacted,F@5}
        mul (8|M0)               r35.0<1>:f    acc7.0<1;1,0>:f   r135.0<1;1,0>:f  {Compacted}
        add (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     0.0:f               {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r204.0<1>:f     
        mad (8|M0)               r7.0<1>:f     r34.0<1;0>:f      acc2.0<1;0>:f     r169.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r33.0<1;0>:f      acc5.0<1;0>:f     r141.0<1>:f      {Compacted,F@5}
        add (8|M0)               r32.0<1>:f    r31.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r35.0<1;0>:f      acc6.0<1;0>:f     r134.0<1>:f      {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r140.0<1>:f     
        mul (8|M0)               r9.0<1>:f     acc7.0<1;1,0>:f   r223.0<1;1,0>:f  {Compacted,$14.dst}
        mad (8|M0)               r37.0<1>:f    r7.0<1;0>:f       r4.0<1;0>:f       r170.0<1>:f      {Compacted,F@6}
        mul (8|M0)               r7.0<1>:f     acc7.0<1;1,0>:f   r215.0<1;1,0>:f  {Compacted,$12.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc5.0<1;0>:f     r133.0<1>:f     
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   r9.0<1;0>:f       acc6.0<1;0>:f     r222.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r14.0<1>:f    r37.0<1;0>:f      r12.0<1;0>:f      r171.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r12.0<1>:f    r7.0<1;0>:f       acc6.0<1;0>:f     r214.0<1>:f      {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r132.0<1>:f     
        mul (8|M0)               r31.0<1>:f    acc7.0<1;1,0>:f   r231.0<1;1,0>:f  {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc5.0<1;0>:f     r221.0<1>:f     
        add (8|M0)               r15.0<1>:f    r14.0<1;1,0>:f    0.0:f               {Compacted,F@5}
        mad (8|M0)               r14.0<1>:f    r12.0<1;0>:f      acc5.0<1;0>:f     r213.0<1>:f      {Compacted,F@5}
        add (8|M0)               r33.0<1>:f    r28.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r31.0<1;0>:f      acc6.0<1;0>:f     r230.0<1>:f      {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r220.0<1>:f     
        mul (8|M0)               r13.0<1>:f    acc7.0<1;1,0>:f   r119.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r34.0<1>:f    r14.0<1;0>:f      r16.0<1;0>:f      r212.0<1>:f      {Compacted,F@5}
        mul (8|M0)               acc7.0<1>:f   acc7.0<1;1,0>:f   r127.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc5.0<1;0>:f     r229.0<1>:f     
        add (8|M0)               r12.0<1>:f    r8.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   r13.0<1;0>:f      acc6.0<1;0>:f     r118.0<1>:f      {Compacted,F@5}
        add (8|M0)               r10.0<1>:f    r29.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc6.0<1>:f   acc7.0<1;0>:f     acc6.0<1;0>:f     r126.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r228.0<1>:f     
        mul (8|M0)               acc7.0<1>:f   acc0.0<1;1,0>:f   r148.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc5.0<1;0>:f     r117.0<1>:f     
        mad (8|M0)               acc5.0<1>:f   acc6.0<1;0>:f     acc5.0<1;0>:f     r125.0<1>:f     
        add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     acc3.0<1;1,0>:f 
        mad (8|M0)               acc6.0<1>:f   acc7.0<1;0>:f     acc4.0<1;0>:f     r149.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r116.0<1>:f     
        mul (8|M0)               acc7.0<1>:f   acc0.0<1;1,0>:f   r195.0<1;1,0>:f  {Compacted,$7.dst}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r16.0<1;0>:f      r124.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   r203.0<1;1,0>:f  {Compacted,$9.dst}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r21.0<1;0>:f      r150.0<1>:f     
        add (8|M0)               r29.0<1>:f    r15.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     acc4.0<1;0>:f     r194.0<1>:f     
        add (8|M0)               r30.0<1>:f    r11.0<1;1,0>:f    acc5.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc4.0<1;0>:f     r202.0<1>:f     
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r20.0<1;0>:f      r151.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r156.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   acc0.0<1;1,0>:f   r187.0<1;1,0>:f  {Compacted,$5.dst}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r21.0<1;0>:f      r193.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r201.0<1>:f     
        add (8|M0)               r7.0<1>:f     r4.0<1;1,0>:f     acc6.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc4.0<1;0>:f     r157.0<1>:f     
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     acc4.0<1;0>:f     r186.0<1>:f     
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r20.0<1;0>:f      r192.0<1>:f     
        mul (8|M0)               acc6.0<1>:f   acc0.0<1;1,0>:f   r164.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r200.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r158.0<1>:f     
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r21.0<1;0>:f      r185.0<1>:f     
        add (8|M0)               r11.0<1>:f    r10.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     acc4.0<1;0>:f     r165.0<1>:f     
        add (8|M0)               r28.0<1>:f    r32.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r159.0<1>:f     
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r20.0<1;0>:f      r184.0<1>:f     
        mul (8|M0)               acc7.0<1>:f   acc0.0<1;1,0>:f   r179.0<1;1,0>:f  {Compacted,$3.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r172.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r21.0<1;0>:f      r166.0<1>:f     
        add (8|M0)               r5.0<1>:f     r33.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r14.0<1>:f    r12.0<1;1,0>:f    acc5.0<1;1,0>:f 
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     acc4.0<1;0>:f     r178.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc4.0<1;0>:f     r173.0<1>:f     
        mad (8|M0)               acc4.0<1>:f   acc6.0<1;0>:f     r20.0<1;0>:f      r167.0<1>:f     
        mul (8|M0)               acc6.0<1>:f   acc1.0<1;1,0>:f   r211.0<1;1,0>:f  {Compacted,$11.dst}
        mul (8|M0)               acc5.0<1>:f   acc1.0<1;1,0>:f   r219.0<1;1,0>:f  {Compacted,$13.dst}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r21.0<1;0>:f      r177.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r174.0<1>:f     
        add (8|M0)               r18.0<1>:f    r30.0<1;1,0>:f    acc4.0<1;1,0>:f 
        mul (8|M0)               acc4.0<1>:f   acc1.0<1;1,0>:f   r139.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r26.0<1;0>:f      r210.0<1>:f     
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r20.0<1;0>:f      r176.0<1>:f     
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r175.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r131.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r26.0<1;0>:f      r138.0<1>:f     
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r25.0<1;0>:f      r209.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   acc1.0<1;1,0>:f   r235.0<1;1,0>:f  {Compacted,$1.dst}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r26.0<1;0>:f      r218.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r130.0<1>:f     
        mul (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   r227.0<1;1,0>:f  {Compacted,$15.dst}
        mad (8|M0)               r19.0<1>:f    acc6.0<1;0>:f     r24.0<1;0>:f      r208.0<1>:f     
        mul (8|M0)               acc6.0<1>:f   acc1.0<1;1,0>:f   r123.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r26.0<1;0>:f      r234.0<1>:f     
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc7.0<1;1,0>:f 
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r25.0<1;0>:f      r137.0<1>:f     
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r25.0<1;0>:f      r217.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r25.0<1;0>:f      r129.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r226.0<1>:f     
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r26.0<1;0>:f      r122.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r233.0<1>:f     
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r115.0<1;1,0>:f  {Compacted}
(W)     mov (8|M0)               r33.0<1>:ud   0x0:ud                             
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r24.0<1;0>:f      r136.0<1>:f     
        add (8|M0)               acc7.0<1>:f   r29.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r33.0<1>:f    r28.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r128.0<1>:f     
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r24.0<1;0>:f      r216.0<1>:f     
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r25.0<1;0>:f      r121.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r25.0<1;0>:f      r225.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r232.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r114.0<1>:f     
(W)     mov (8|M0)               r16.0<1>:ud   0x0:ud                             
        add (8|M0)               r16.0<1>:f    r7.0<1;1,0>:f     acc4.0<1;1,0>:f  {I@1}
(W)     mov (8|M0)               r19.0<1>:ud   0x0:ud                              {F@7}
(W)     mov (4|M0)               r13.0<1>:ud   r33.4<1;1,0>:ud                 
(W)     mov (8|M0)               r7.0<1>:ud    0x0:ud                              {F@1}
        add (8|M0)               r19.0<1>:f    r11.0<1;1,0>:f    acc5.0<1;1,0>:f  {I@3}
        add (8|M0)               r7.0<1>:f     r5.0<1;1,0>:f     acc2.0<1;1,0>:f  {I@1}
        mad (8|M0)               acc2.0<1>:f   acc6.0<1;0>:f     r24.0<1;0>:f      r120.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r224.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r25.0<1;0>:f      r113.0<1>:f     
(W)     mov (4|M0)               r20.0<1>:ud   r16.4<1;1,0>:ud                 
(W)     add (4|M0)               r8.0<1>:f     r33.0<1;1,0>:f    r13.0<1;1,0>:f  
(W)     mov (8|M0)               r11.0<1>:ud   0x0:ud                              {F@6}
(W)     mov (8|M0)               r5.0<1>:ud    0x0:ud                              {F@5}
(W)     mov (4|M0)               r9.0<1>:ud    r7.4<1;1,0>:ud                  
(W)     mov (4|M0)               r13.0<1>:ud   r19.4<1;1,0>:ud                  {F@1}
        add (8|M0)               r11.0<1>:f    r14.0<1;1,0>:f    acc0.0<1;1,0>:f  {I@4}
        add (8|M0)               r5.0<1>:f     r18.0<1;1,0>:f    acc2.0<1;1,0>:f  {I@3}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r24.0<1;0>:f      r112.0<1>:f     
(W)     add (4|M0)               r22.0<1>:f    r16.0<1;1,0>:f    r20.0<1;1,0>:f  
(W)     add (1|M0)               r3.2<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f   
(W)     add (1|M0)               r3.3<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (4|M0)               r16.0<1>:f    r7.0<1;1,0>:f     r9.0<1;1,0>:f    {I@2}
(W)     add (4|M0)               r8.0<1>:f     r19.0<1;1,0>:f    r13.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r6.0<1>:ud    0x0:ud                             
(W)     mov (8|M0)               r12.0<1>:ud   0x0:ud                             
(W)     mov (4|M0)               r7.0<1>:ud    r5.4<1;1,0>:ud                   {A@2}
(W)     mov (4|M0)               r13.0<1>:ud   r11.4<1;1,0>:ud                  {F@1}
        add (8|M0)               r6.0<1>:f     r4.0<1;1,0>:f     acc3.0<1;1,0>:f  {I@4}
        add (8|M0)               r12.0<1>:f    acc7.0<1;1,0>:f   acc0.0<1;1,0>:f  {I@3}
(W)     add (1|M0)               r41.4<1>:f    r3.2<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r3.2<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f   
(W)     add (1|M0)               r3.3<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (4|M0)               r9.0<1>:f     r5.0<1;1,0>:f     r7.0<1;1,0>:f    {I@2}
(W)     add (4|M0)               r8.0<1>:f     r11.0<1;1,0>:f    r13.0<1;1,0>:f   {I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r12.4<1;1,0>:ud                  {A@2}
(W)     mov (4|M0)               r11.0<1>:ud   r6.4<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r41.6<1>:f    r3.2<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r22.4<1>:f    r22.0<0;1,0>:f    r22.2<0;1,0>:f  
(W)     add (1|M0)               r3.2<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f   
(W)     add (1|M0)               r3.3<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (4|M0)               r7.0<1>:f     r12.0<1;1,0>:f    r5.0<1;1,0>:f    {I@2}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r11.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r22.5<1>:f    r22.1<0;1,0>:f    r22.3<0;1,0>:f  
(W)     add (1|M0)               r16.4<1>:f    r16.0<0;1,0>:f    r16.2<0;1,0>:f  
(W)     add (1|M0)               r236.0<1>:f   r3.2<0;1,0>:f     r3.3<0;1,0>:f    {F@5}
(W)     add (1|M0)               r16.5<1>:f    r16.1<0;1,0>:f    r16.3<0;1,0>:f  
(W)     add (1|M0)               r9.4<1>:f     r9.0<0;1,0>:f     r9.2<0;1,0>:f   
(W)     add (1|M0)               r9.5<1>:f     r9.1<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@7}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.2<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@7}
(W)     add (1|M0)               r3.3<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (1|M0)               r41.5<1>:f    r22.4<0;1,0>:f    r22.5<0;1,0>:f   {F@7}
(W)     add (1|M0)               r41.7<1>:f    r16.4<0;1,0>:f    r16.5<0;1,0>:f   {F@7}
(W)     add (1|M0)               r236.1<1>:f   r9.4<0;1,0>:f     r9.5<0;1,0>:f    {F@7}
(W)     add (1|M0)               r236.3<1>:f   r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@6}
(W)     add (1|M0)               r236.2<1>:f   r3.2<0;1,0>:f     r3.3<0;1,0>:f    {F@5}
(~f0.0) goto (8|M0)                          L8080                  L8080                
L7680:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r40.5<0;1,0>:ud   r40.3<0;1,0>:ud 
(~f1.1) goto (8|M0)                          L7872                  L7872                
L7712:
(W)     sel (1|M0)    (ge)f0.0   r3.2<1>:f     r41.4<0;1,0>:f    0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r41.6<0;1,0>:f    0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r5.1<1>:f     r236.0<0;1,0>:f   0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r6.1<1>:f     r236.2<0;1,0>:f   0.0:f               {F@4}
(W)     add (1|M0)               r7.1<1>:d     r237.0<0;1,0>:d   r40.5<0;1,0>:d  
(W)     add (1|M0)               r4.0<1>:f     r3.2<0;1,0>:f     0.0:f               {Compacted,F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r8.0<1>:ud    r7.1<0;1,0>:d     2:w               {I@2}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r8      r7:1    a0.0        0x22008504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L7872:
        join (8|M0)                          L8080                                
L7888:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r40.5<0;1,0>:ud   r40.4<0;1,0>:ud 
(~f1.0) goto (8|M0)                          L8080                  L8080                
L7920:
(W)     sel (1|M0)    (ge)f0.0   r3.2<1>:f     r41.5<0;1,0>:f    0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r41.7<0;1,0>:f    0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r5.1<1>:f     r236.1<0;1,0>:f   0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r6.1<1>:f     r236.3<0;1,0>:f   0.0:f              
(W)     add (1|M0)               r7.1<1>:d     r237.1<0;1,0>:d   r40.5<0;1,0>:d   {$2.src}
(W)     add (1|M0)               r4.0<1>:f     r3.2<0;1,0>:f     0.0:f               {Compacted,F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r8.0<1>:ud    r7.1<0;1,0>:d     2:w               {I@2}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r8      r7:1    a0.0        0x22008504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L8080:
        join (8|M0)                          L8144                                
L8096:
(W)     add (1|M0)               r40.5<1>:d    r40.7<0;1,0>:d    r40.5<0;1,0>:d  
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r40.5<0;1,0>:ud   r40.6<0;1,0>:ud  {I@1}
(f0.1)  goto.b (8|M0)                        L8144                  L3064                
L8144:
        join (8|M0)                          L8160                                
L8160:
(W)     mov (8|M0)               r255.0<1>:f   r39.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8184:
(W)     mov (16|M0)              null<1>:ud    0xED74E4AB:ud                             
(W)     mov (16|M0)              null<1>:ud    0xF963DB6D:ud                             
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
