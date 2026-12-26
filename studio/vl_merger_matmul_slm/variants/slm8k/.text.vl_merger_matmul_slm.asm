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
(W)     mov (8|M0)               r106.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r3.0<1>:w     0x76543210:v                               {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shl (1|M0)               r5.4<1>:d     r106.6<0;1,0>:d   6:w               {I@3}
        shr (8|M0)               r7.0<1>:ud    r1.0<1;1,0>:uw    3:w               {$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r106.1<0;1,0>:d   7:w               {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r106.8<0;1,0>:ub  3:w              
(W)     add (1|M0)               r4.0<1>:d     r4.6<0;1,0>:d     -1:w               {Compacted}
        mov (8|M0)               r6.0<1>:d     r3.0<1;1,0>:w                    {I@6}
        or (8|M0)                r7.0<1>:d     r7.0<1;1,0>:d     r5.4<0;1,0>:d    {Compacted,I@5}
        add (8|M0)               r8.0<1>:d     r1.0<1;1,0>:uw    256:w              
        add3 (8|M0)              r115.0<1>:d   r2.0<0;0>:d       r2.1<0;0>:d       r6.0<1>:d        {I@3}
        sel (8|M0)    (lt)f0.0   r112.0<1>:ud  r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@3}
        add (8|M0)               r2.0<1>:d     r1.0<1;1,0>:uw    128:w              
        add (8|M0)               r7.0<1>:d     r1.0<1;1,0>:uw    384:w              
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
        shl (8|M0)               r113.0<1>:d   r6.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r2.0<1;1,0>:ud    3:w               {I@4}
        shr (8|M0)               r9.0<1>:ud    r7.0<1;1,0>:ud    3:w               {I@4}
        shr (8|M0)               r6.0<1>:ud    r8.0<1;1,0>:ud    3:w              
        or (8|M0)                r3.0<1>:d     r3.0<1;1,0>:d     r5.4<0;1,0>:d    {Compacted,I@3}
        or (8|M0)                r9.0<1>:d     r9.0<1;1,0>:d     r5.4<0;1,0>:d    {Compacted,I@3}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r5.4<0;1,0>:d    {Compacted,I@3}
        and (8|M0)               r114.0<1>:w   r1.0<1;1,0>:w     7:w              
        shl (8|M0)               r111.0<1>:d   r1.0<1;1,0>:uw    2:w              
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw             
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
        mov (8|M0)               r98.0<1>:ud   0x0:ud                             
        mov (8|M0)               r99.0<1>:ud   0x0:ud                             
        mov (8|M0)               r100.0<1>:ud  0x0:ud                             
        mov (8|M0)               r101.0<1>:ud  0x0:ud                             
        mov (8|M0)               r102.0<1>:ud  0x0:ud                             
        mov (8|M0)               r103.0<1>:ud  0x0:ud                             
        mov (8|M0)               r104.0<1>:ud  0x0:ud                             
        mov (8|M0)               r105.0<1>:ud  0x0:ud                             
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r92.0<1>:ud   0x0:ud                             
        mov (8|M0)               r93.0<1>:ud   0x0:ud                             
        mov (8|M0)               r94.0<1>:ud   0x0:ud                             
        mov (8|M0)               r95.0<1>:ud   0x0:ud                             
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r5.6<1>:d     0:w                              
        shl (8|M0)               r107.0<1>:d   r8.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r109.0<1>:d   r2.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r118.0<1>:d   r7.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r5.6<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sel (8|M0)    (lt)f0.0   r110.0<1>:ud  r3.0<1;1,0>:ud    r4.0<0;1,0>:ud   {Compacted}
        sel (8|M0)    (lt)f0.0   r119.0<1>:ud  r9.0<1;1,0>:ud    r4.0<0;1,0>:ud   {Compacted}
        sel (8|M0)    (lt)f0.0   r108.0<1>:ud  r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
L1360:
(W)     mov (1|M0)               f1.1<1>:uw    r5.6<0;1,0>:uw                   {I@5}
(f1.1)  goto (8|M0)                          L1424                  L1424                
L1392:
(W)     shl (1|M0)               r2.0<1>:d     r5.6<0;1,0>:d     3:w               {Compacted,$3.src}
        mov (8|M0)               r116.0<1>:f   r2.0<0;1,0>:f                    {Compacted,I@1}
        goto (8|M0)                          L1424                  L2096                
L1424:
        join (8|M0)                          L2096                                
L1440:
(W)     shl (1|M0)               r5.5<1>:d     r5.6<0;1,0>:d     3:w              
        mov (8|M0)               r117.0<1>:d   r114.0<1;1,0>:uw                
        mad (8|M0)               acc0.0<1>:d   r5.5<0;0>:d       r112.0<1;0>:d     2304:w               {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.0<0;1,0>:d                    {A@1}
        or (8|M0)                acc0.0<1>:d   acc0.0<1;1,0>:d   r117.0<1;1,0>:d  {I@3}
        sync.nop                             null                             {Compacted,$3.src}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {F@1}
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.slm (8|M0)          null     r111    r3:1    0x0            0x02000504           {$11} // wr:1+1, rd:0; store.slm.d32.a32
(f1.0)  goto (8|M0)                          L1624                  L1624                
L1592:
        mov (8|M0)               r116.0<1>:d   r5.5<0;1,0>:d                   
        goto (8|M0)                          L1624                  L2096                
L1624:
        join (8|M0)                          L2096                                
L1640:
        mad (8|M0)               acc0.0<1>:d   r5.5<0;0>:d       r110.0<1;0>:d     2304:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.0<0;1,0>:d                    {A@1}
        or (8|M0)                acc0.0<1>:d   acc0.0<1;1,0>:d   r117.0<1;1,0>:d 
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$11.src}
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.slm (8|M0)          null     r109    r3:1    0x0            0x02000504           {$12} // wr:1+1, rd:0; store.slm.d32.a32
(f0.1)  goto (8|M0)                          L1792                  L1792                
L1760:
        mov (8|M0)               r116.0<1>:d   r5.5<0;1,0>:d                   
        goto (8|M0)                          L1792                  L2096                
L1792:
        join (8|M0)                          L2096                                
L1808:
        mad (8|M0)               acc0.0<1>:d   r5.5<0;0>:d       r108.0<1;0>:d     2304:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.0<0;1,0>:d                    {A@1}
        or (8|M0)                acc0.0<1>:d   acc0.0<1;1,0>:d   r117.0<1;1,0>:d 
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$12.src}
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.slm (8|M0)          null     r107    r3:1    0x0            0x02000504           {$13} // wr:1+1, rd:0; store.slm.d32.a32
(f0.0)  goto (8|M0)                          L1960                  L1960                
L1928:
        mov (8|M0)               r116.0<1>:d   r5.5<0;1,0>:d                   
        goto (8|M0)                          L1960                  L2096                
L1960:
        join (8|M0)                          L2096                                
L1976:
        mad (8|M0)               acc0.0<1>:d   r5.5<0;0>:d       r119.0<1;0>:d     2304:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.0<0;1,0>:d                    {A@1}
        or (8|M0)                acc0.0<1>:d   acc0.0<1;1,0>:d   r117.0<1;1,0>:d 
        mov (8|M0)               r116.0<1>:d   r5.5<0;1,0>:d                   
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$13.src}
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.slm (8|M0)          null     r118    r3:1    0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
L2096:
        join (8|M0)                          L4216                                
L2112:
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r2       r106    null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
        sync.allrd                           ($12,$13,$14)                
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$11.src}
(W)     mov (2|M0)               r3.10<1>:ub   r106.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        shl (8|M0)               r6.0<1>:d     r116.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        mad (8|M0)               r6.0<1>:d     r6.0<1;0>:d       r115.0<1;0>:d     9216:w               {I@2}
        add (8|M0)               r23.0<1>:d    r113.0<1;1,0>:d   32:w               {Compacted,$5.src}
        add (8|M0)               r2.0<1>:d     r113.0<1;1,0>:d   64:w               {Compacted}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22804500           {ExBSO,A@3,$1} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        add (8|M0)               r24.0<1>:d    r113.0<1;1,0>:d   96:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r113.0<1;1,0>:d   128:w               {Compacted,$0.src}
        add (8|M0)               r25.0<1>:d    r113.0<1;1,0>:d   160:w               {Compacted}
        add (8|M0)               r26.0<1>:d    r113.0<1;1,0>:d   192:w               {Compacted}
        add (8|M0)               r6.0<1>:d     r113.0<1;1,0>:d   224:w               {Compacted,$1.src}
// Logical subgroup 8 maps its eight native SIMD8 lanes to consecutive packed words;
// the eight-word row stride keeps these loads contiguous across SLM banks.
        send.slm (8|M0)          r15      r113    null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r16      r23     null:0  0x0            0x02100500           {A@7,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r2      null:0  0x0            0x02100500           {A@6,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r18      r24     null:0  0x0            0x02100500           {A@5,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r19      r3      null:0  0x0            0x02100500           {A@4,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r20      r25     null:0  0x0            0x02100500           {A@3,$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r26     null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r6      null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r2.0<1>:d     r113.0<1;1,0>:d   288:w               {Compacted,$7.src}
        add (8|M0)               r24.0<1>:d    r113.0<1;1,0>:d   320:w               {Compacted,$4.src}
        send.slm (8|M0)          r28      r2      null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r3.0<1>:d     r113.0<1;1,0>:d   352:w               {Compacted,$5.src}
        add (8|M0)               r25.0<1>:d    r113.0<1;1,0>:d   384:w               {Compacted,$10.src}
        add (8|M0)               r26.0<1>:d    r113.0<1;1,0>:d   416:w               {Compacted,$3.src}
        add (8|M0)               r6.0<1>:d     r113.0<1;1,0>:d   448:w               {Compacted,$11.src}
        add (8|M0)               r2.0<1>:d     r113.0<1;1,0>:d   512:w               {Compacted,$12.src}
        send.slm (8|M0)          r29      r24     null:0  0x0            0x02100500           {A@6,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r30      r3      null:0  0x0            0x02100500           {A@5,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r31      r25     null:0  0x0            0x02100500           {A@4,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r32      r26     null:0  0x0            0x02100500           {A@3,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r33      r6      null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r23.0<1>:d    r113.0<1;1,0>:d   256:w               {Compacted,$15.src}
        add (8|M0)               r24.0<1>:d    r113.0<1;1,0>:d   544:w               {Compacted,$13.src}
        add (8|M0)               r3.0<1>:d     r113.0<1;1,0>:d   576:w               {Compacted,$14.src}
        add (8|M0)               r25.0<1>:d    r113.0<1;1,0>:d   608:w               {Compacted,$6.src}
        add (8|M0)               r26.0<1>:d    r113.0<1;1,0>:d   640:w               {Compacted,$0.src}
        add (8|M0)               r6.0<1>:d     r113.0<1;1,0>:d   672:w               {Compacted,$9.src}
        send.slm (8|M0)          r27      r23     null:0  0x0            0x02100500           {A@6,$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($1,$2,$3,$4,$5,$7,$10,$11,$15)                
        dpas.8x8 (8|M0)          r42:f         r42:f             r7:hf             r15.0:hf         {$8}
        add (8|M0)               r15.0<1>:d    r113.0<1;1,0>:d   480:w               {Compacted,$8.src}
        send.slm (8|M0)          r16      r2      null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r34      r15     null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r2.0<1>:d     r113.0<1;1,0>:d   736:w               {Compacted,$1.src}
        add (8|M0)               r15.0<1>:d    r113.0<1;1,0>:d   704:w               {Compacted,$15.src}
        send.slm (8|M0)          r17      r24     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r18      r3      null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r19      r25     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r20      r26     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r6      null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r23      r2      null:0  0x0            0x02100500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r15     null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r3.0<1>:d     r113.0<1;1,0>:d   800:w               {Compacted,$4.src}
        add (8|M0)               r25.0<1>:d    r113.0<1;1,0>:d   832:w               {Compacted,$5.src}
        sync.allwr                           ($0,$6,$12,$13,$14,$15)                
        dpas.8x8 (8|M0)          r50:f         r50:f             r7:hf             r27.0:hf         {$9}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r28      r3      null:0  0x0            0x02100500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r26.0<1>:d    r113.0<1;1,0>:d   864:w               {Compacted,$10.src}
        add (8|M0)               r6.0<1>:d     r113.0<1;1,0>:d   896:w               {Compacted,$3.src}
        add (8|M0)               r2.0<1>:d     r113.0<1;1,0>:d   960:w               {Compacted,$11.src}
        add (8|M0)               r15.0<1>:d    r113.0<1;1,0>:d   928:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r113.0<1;1,0>:d   1024:w               {Compacted,$0.src}
        sync.allwr                           ($1,$3,$4,$5,$7,$10,$11)                
        dpas.8x8 (8|M0)          r58:f         r58:f             r7:hf             r16.0:hf         {$6}
        add (8|M0)               r16.0<1>:d    r113.0<1;1,0>:d   992:w               {Compacted,$6.src}
        send.slm (8|M0)          r29      r25     null:0  0x0            0x02100500           {A@7,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r30      r26     null:0  0x0            0x02100500           {A@6,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r31      r6      null:0  0x0            0x02100500           {A@5,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r33      r2      null:0  0x0            0x02100500           {A@4,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r32      r15     null:0  0x0            0x02100500           {A@3,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r3      null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r34      r16     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r24.0<1>:d    r113.0<1;1,0>:d   768:w               {Compacted}
        add (8|M0)               r25.0<1>:d    r113.0<1;1,0>:d   1056:w               {Compacted,$2.src}
        add (8|M0)               r26.0<1>:d    r113.0<1;1,0>:d   1088:w               {Compacted,$15.src}
        add (8|M0)               r6.0<1>:d     r113.0<1;1,0>:d   1120:w               {Compacted,$1.src}
        add (8|M0)               r2.0<1>:d     r113.0<1;1,0>:d   1184:w               {Compacted,$13.src}
        add (8|M0)               r15.0<1>:d    r113.0<1;1,0>:d   1152:w               {Compacted,$14.src}
        add (8|M0)               r3.0<1>:d     r113.0<1;1,0>:d   1248:w               {Compacted,$7.src}
        add (8|M0)               r16.0<1>:d    r113.0<1;1,0>:d   1216:w               {Compacted,$4.src}
        send.slm (8|M0)          r27      r24     null:0  0x0            0x02100500           {A@7,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r18      r25     null:0  0x0            0x02100500           {A@7,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r19      r26     null:0  0x0            0x02100500           {A@6,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r20      r6      null:0  0x0            0x02100500           {A@5,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r2      null:0  0x0            0x02100500           {A@4,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r15     null:0  0x0            0x02100500           {A@3,$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r23      r16     null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r24      r3      null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r25.0<1>:d    r113.0<1;1,0>:d   1280:w               {Compacted,$3.src}
        add (8|M0)               r6.0<1>:d     r113.0<1;1,0>:d   1344:w               {Compacted,$12.src}
        add (8|M0)               r2.0<1>:d     r113.0<1;1,0>:d   1408:w               {Compacted,$0.src}
        add (8|M0)               r15.0<1>:d    r113.0<1;1,0>:d   1376:w               {Compacted,$8.src}
        sync.allwr                           ($0,$1,$2,$4,$5,$13,$14,$15)                
        dpas.8x8 (8|M0)          r66:f         r66:f             r7:hf             r27.0:hf         {$10}
        add (8|M0)               r16.0<1>:d    r113.0<1;1,0>:d   1440:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r113.0<1;1,0>:d   1472:w               {Compacted}
        add (8|M0)               r34.0<1>:d    r113.0<1;1,0>:d   1312:w               {Compacted,$10.src}
        sync.allwr                           ($3,$8,$11,$12)                
        dpas.8x8 (8|M0)          r74:f         r74:f             r7:hf             r17.0:hf         {$7}
        add (8|M0)               r17.0<1>:d    r113.0<1;1,0>:d   1504:w               {Compacted,$7.src}
        send.slm (8|M0)          r26      r25     null:0  0x0            0x02100500           {A@7,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r28      r6      null:0  0x0            0x02100500           {A@7,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r29      r15     null:0  0x0            0x02100500           {A@5,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r30      r2      null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r31      r16     null:0  0x0            0x02100500           {A@4,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r32      r3      null:0  0x0            0x02100500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r27      r34     null:0  0x0            0x02100500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r33      r17     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r18.0<1>:d    r113.0<1;1,0>:d   1536:w               {Compacted}
        add (8|M0)               r6.0<1>:d     r113.0<1;1,0>:d   1568:w               {Compacted,$2.src}
        send.slm (8|M0)          r34      r18     null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r35      r6      null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r15.0<1>:d    r113.0<1;1,0>:d   1600:w               {Compacted,$15.src}
        add (8|M0)               r2.0<1>:d     r113.0<1;1,0>:d   1632:w               {Compacted,$0.src}
        add (8|M0)               r16.0<1>:d    r113.0<1;1,0>:d   1664:w               {Compacted,$13.src}
        add (8|M0)               r3.0<1>:d     r113.0<1;1,0>:d   1696:w               {Compacted,$9.src}
        add (8|M0)               r17.0<1>:d    r113.0<1;1,0>:d   1728:w               {Compacted,$4.src}
        add (8|M0)               r18.0<1>:d    r113.0<1;1,0>:d   1760:w               {Compacted,$5.src}
        add (8|M0)               r6.0<1>:d     r113.0<1;1,0>:d   1792:w               {Compacted,$3.src}
        send.slm (8|M0)          r36      r15     null:0  0x0            0x02100500           {A@7,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r37      r2      null:0  0x0            0x02100500           {A@6,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r38      r16     null:0  0x0            0x02100500           {A@5,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r39      r3      null:0  0x0            0x02100500           {A@4,$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r40      r17     null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r41      r18     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r19      r6      null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r15.0<1>:d    r113.0<1;1,0>:d   1824:w               {Compacted,$6.src}
        add (8|M0)               r2.0<1>:d     r113.0<1;1,0>:d   1856:w               {Compacted,$11.src}
        add (8|M0)               r16.0<1>:d    r113.0<1;1,0>:d   1888:w               {Compacted,$12.src}
        add (8|M0)               r3.0<1>:d     r113.0<1;1,0>:d   1920:w               {Compacted,$8.src}
        add (8|M0)               r17.0<1>:d    r113.0<1;1,0>:d   1952:w               {Compacted,$1.src}
        add (8|M0)               r18.0<1>:d    r113.0<1;1,0>:d   1984:w               {Compacted,$2.src}
        add (8|M0)               r6.0<1>:d     r113.0<1;1,0>:d   2016:w               {Compacted,$15.src}
        send.slm (8|M0)          r20      r15     null:0  0x0            0x02100500           {A@7,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r2      null:0  0x0            0x02100500           {A@6,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r16     null:0  0x0            0x02100500           {A@5,$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r23      r3      null:0  0x0            0x02100500           {A@4,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r24      r17     null:0  0x0            0x02100500           {A@3,$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r25      r18     null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$1,$2,$9,$13,$14,$15)                
        dpas.8x8 (8|M0)          r82:f         r82:f             r7:hf             r26.0:hf         {$4}
        sync.nop                             null                             {Compacted,$4.src}
        send.slm (8|M0)          r26      r6      null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($3,$5,$6,$7,$8,$10,$11,$12)                
        dpas.8x8 (8|M0)          r90:f         r90:f             r7:hf             r34.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r98:f         r98:f             r7:hf             r19.0:hf         {$5}
(W)     send.slm (1|M0)          r15      r106    null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r2.10<1>:ub   r106.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r15.0<1;1,0>:ud                  {$1.dst}
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.6<0;1,0>:ud    0x11F:uw             
(~f1.1) goto (8|M0)                          L4216                  L4216                
L4184:
(W)     add (1|M0)               r5.6<1>:d     r5.6<0;1,0>:d     1:w              
(W)     jmpi                                 L1360                                
L4216:
        join (8|M0)                          L4232                                
L4232:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.4<0;1,0>:ud    r4.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L4384                  L4384                
L4264:
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r4.14<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r5.4<0;1,0>:d     r4.7<0;1,0>:d    {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($12,$13,$14)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r3      r42:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4384:
        join (8|M0)                          L4400                                
L4400:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L4544                  L4544                
L4440:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($2,$12,$13,$14)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r3      r43:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4544:
        join (8|M0)                          L4560                                
L4560:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L4704                  L4704                
L4600:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($2,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r3      r44:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4704:
        join (8|M0)                          L4720                                
L4720:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L4864                  L4864                
L4760:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$2,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r3      r45:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4864:
        join (8|M0)                          L4880                                
L4880:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     4:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L5024                  L5024                
L4920:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r3      r46:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5024:
        join (8|M0)                          L5040                                
L5040:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     5:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L5184                  L5184                
L5080:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r3      r47:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5184:
        join (8|M0)                          L5200                                
L5200:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     6:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L5336                  L5336                
L5240:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        send.ugm (8|M0)          null     r3      r48:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5336:
        join (8|M0)                          L5352                                
L5352:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L5496                  L5496                
L5392:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$8,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r3      r49:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5496:
        join (8|M0)                          L5512                                
L5512:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     8:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L5648                  L5648                
L5552:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$8,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        send.ugm (8|M0)          null     r3      r50:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5648:
        join (8|M0)                          L5664                                
L5664:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     9:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L5808                  L5808                
L5704:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$8,$9,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r3      r51:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5808:
        join (8|M0)                          L5824                                
L5824:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     10:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L5968                  L5968                
L5864:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$8,$9,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r3      r52:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5968:
        join (8|M0)                          L5984                                
L5984:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     11:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L6128                  L6128                
L6024:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r3      r53:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6128:
        join (8|M0)                          L6144                                
L6144:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     12:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L6288                  L6288                
L6184:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r3      r54:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6288:
        join (8|M0)                          L6304                                
L6304:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     13:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L6448                  L6448                
L6344:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$4,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r3      r55:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6448:
        join (8|M0)                          L6464                                
L6464:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     14:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L6608                  L6608                
L6504:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$4,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r3      r56:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6608:
        join (8|M0)                          L6624                                
L6624:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     15:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L6768                  L6768                
L6664:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r3      r57:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6768:
        join (8|M0)                          L6784                                
L6784:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     16:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L6928                  L6928                
L6824:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r3      r58:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6928:
        join (8|M0)                          L6944                                
L6944:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     17:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L7088                  L7088                
L6984:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r3      r59:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7088:
        join (8|M0)                          L7104                                
L7104:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     18:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L7248                  L7248                
L7144:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r3      r60:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7248:
        join (8|M0)                          L7264                                
L7264:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     19:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L7408                  L7408                
L7304:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r3      r61:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7408:
        join (8|M0)                          L7424                                
L7424:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     20:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L7568                  L7568                
L7464:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r3      r62:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7568:
        join (8|M0)                          L7584                                
L7584:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     21:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L7728                  L7728                
L7624:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r3      r63:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7728:
        join (8|M0)                          L7744                                
L7744:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     22:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L7888                  L7888                
L7784:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r3      r64:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7888:
        join (8|M0)                          L7904                                
L7904:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     23:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L8048                  L8048                
L7944:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r3      r65:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8048:
        join (8|M0)                          L8064                                
L8064:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     24:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L8208                  L8208                
L8104:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r3      r66:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8208:
        join (8|M0)                          L8224                                
L8224:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     25:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L8368                  L8368                
L8264:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r3      r67:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8368:
        join (8|M0)                          L8384                                
L8384:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     26:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L8520                  L8520                
L8424:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        send.ugm (8|M0)          null     r3      r68:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8520:
        join (8|M0)                          L8536                                
L8536:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     27:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L8680                  L8680                
L8576:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r3      r69:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8680:
        join (8|M0)                          L8696                                
L8696:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     28:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L8840                  L8840                
L8736:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r3      r70:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8840:
        join (8|M0)                          L8856                                
L8856:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     29:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L9000                  L9000                
L8896:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r3      r71:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9000:
        join (8|M0)                          L9016                                
L9016:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     30:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L9160                  L9160                
L9056:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r3      r72:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9160:
        join (8|M0)                          L9176                                
L9176:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     31:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L9320                  L9320                
L9216:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r3      r73:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9320:
        join (8|M0)                          L9336                                
L9336:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     32:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L9480                  L9480                
L9376:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$7.dst}
        send.ugm (8|M0)          null     r3      r74:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9480:
        join (8|M0)                          L9496                                
L9496:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     33:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L9640                  L9640                
L9536:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$7.dst}
        send.ugm (8|M0)          null     r3      r75:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9640:
        join (8|M0)                          L9656                                
L9656:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     34:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L9800                  L9800                
L9696:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$7.dst}
        send.ugm (8|M0)          null     r3      r76:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9800:
        join (8|M0)                          L9816                                
L9816:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     35:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L9960                  L9960                
L9856:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$7.dst}
        send.ugm (8|M0)          null     r3      r77:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9960:
        join (8|M0)                          L9976                                
L9976:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     36:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L10120                  L10120                
L10016:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$7.dst}
        send.ugm (8|M0)          null     r3      r78:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10120:
        join (8|M0)                          L10136                                
L10136:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     37:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L10280                  L10280                
L10176:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$7.dst}
        send.ugm (8|M0)          null     r3      r79:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10280:
        join (8|M0)                          L10296                                
L10296:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     38:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L10440                  L10440                
L10336:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$7.dst}
        send.ugm (8|M0)          null     r3      r80:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10440:
        join (8|M0)                          L10456                                
L10456:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     39:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L10600                  L10600                
L10496:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$7.dst}
        send.ugm (8|M0)          null     r3      r81:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10600:
        join (8|M0)                          L10616                                
L10616:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     40:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L10760                  L10760                
L10656:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r3      r82:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10760:
        join (8|M0)                          L10776                                
L10776:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     41:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L10920                  L10920                
L10816:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r3      r83:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10920:
        join (8|M0)                          L10936                                
L10936:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     42:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L11080                  L11080                
L10976:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r3      r84:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11080:
        join (8|M0)                          L11096                                
L11096:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     43:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L11240                  L11240                
L11136:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r3      r85:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11240:
        join (8|M0)                          L11256                                
L11256:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     44:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L11392                  L11392                
L11296:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        send.ugm (8|M0)          null     r3      r86:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11392:
        join (8|M0)                          L11408                                
L11408:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     45:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L11552                  L11552                
L11448:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r3      r87:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11552:
        join (8|M0)                          L11568                                
L11568:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     46:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L11712                  L11712                
L11608:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r3      r88:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11712:
        join (8|M0)                          L11728                                
L11728:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     47:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L11872                  L11872                
L11768:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r3      r89:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11872:
        join (8|M0)                          L11888                                
L11888:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     48:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L12032                  L12032                
L11928:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r90:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12032:
        join (8|M0)                          L12048                                
L12048:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     49:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L12192                  L12192                
L12088:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r91:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12192:
        join (8|M0)                          L12208                                
L12208:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     50:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L12352                  L12352                
L12248:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r92:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12352:
        join (8|M0)                          L12368                                
L12368:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     51:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L12512                  L12512                
L12408:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r93:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12512:
        join (8|M0)                          L12528                                
L12528:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     52:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L12672                  L12672                
L12568:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r94:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12672:
        join (8|M0)                          L12688                                
L12688:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     53:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L12832                  L12832                
L12728:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r95:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12832:
        join (8|M0)                          L12848                                
L12848:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     54:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L12992                  L12992                
L12888:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r96:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12992:
        join (8|M0)                          L13008                                
L13008:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     55:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L13152                  L13152                
L13048:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r97:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13152:
        join (8|M0)                          L13168                                
L13168:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     56:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L13312                  L13312                
L13208:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r98:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13312:
        join (8|M0)                          L13328                                
L13328:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     57:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L13472                  L13472                
L13368:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r99:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13472:
        join (8|M0)                          L13488                                
L13488:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     58:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L13632                  L13632                
L13528:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r100:1  a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13632:
        join (8|M0)                          L13648                                
L13648:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     59:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L13792                  L13792                
L13688:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r101:1  a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13792:
        join (8|M0)                          L13808                                
L13808:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     60:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L13952                  L13952                
L13848:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r102:1  a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13952:
        join (8|M0)                          L13968                                
L13968:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     61:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L14112                  L14112                
L14008:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r103:1  a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14112:
        join (8|M0)                          L14128                                
L14128:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     62:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L14264                  L14264                
L14168:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        send.ugm (8|M0)          null     r3      r104:1  a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14264:
        join (8|M0)                          L14280                                
L14280:
(W)     add (1|M0)               r5.0<1>:d     r5.4<0;1,0>:d     63:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L14424                  L14424                
L14320:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r115.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r3      r105:1  a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14424:
        join (8|M0)                          L14440                                
L14440:
(W)     mov (8|M0)               r127.0<1>:f   r106.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14464:
(W)     mov (16|M0)              null<1>:ud    0xD00FB226:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4A816122:ud                             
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
