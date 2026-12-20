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
(W)     mov (8|M0)               r51.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r56.0<1>:d    r1.0<1;1,0>:uw                   {A@1}
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x20:uw             
        shr (8|M0)               r2.0<1>:ud    r56.0<1;1,0>:ud   3:w               {I@2}
        shr (8|M0)               r54.0<1>:ud   r56.0<1;1,0>:ud   5:w              
(W)     shl (1|M0)               r5.4<1>:d     r51.1<0;1,0>:d    5:w               {$2.dst}
        and (8|M0)               r107.0<1>:d   r2.0<1;1,0>:d     3:w               {Compacted,I@3}
        shl (8|M0)               r53.0<1>:d    r54.0<1;1,0>:d    3:w               {Compacted,I@3}
        and (8|M0)               r55.0<1>:d    r56.0<1;1,0>:d    7:w               {Compacted}
(W)     mov (1|M0)               r81.6<1>:d    r107.0<0;1,0>:d                  {I@3}
        add (8|M0)               r52.0<1>:d    r5.4<0;1,0>:d     r53.0<1;1,0>:d   {Compacted,I@3}
(f1.1)  goto (8|M0)                          L680                  L680                
L448:
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
(f1.0)  goto (8|M0)                          L528                  L528                
L480:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x500:uw             
(~f0.1) goto (8|M0)                          L528                  L1424                
L512:
        goto (8|M0)                          L528                  L920                
L528:
        join (8|M0)                          L680                                
L544:
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w              
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
        add (8|M0)               r2.0<1>:w     r2.0<1;1,0>:w     17152:w               {I@2}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r3.0<1>:ud    r2.0<1;1,0>:uw                   {I@1}
        send.slm (8|M0)          null     r3      r6:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.0) goto (8|M0)                          L680                  L920                
L656:
        add (8|M0)               r6.0<1>:d     r56.0<1;1,0>:d    128:w               {Compacted,$3.src}
        goto (8|M0)                          L680                  L848                
L680:
        join (8|M0)                          L848                                
L696:
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w              
        mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$3.src}
        or (8|M0)                r3.0<1>:w     r2.0<1;1,0>:w     16896:w               {I@1}
        or (8|M0)                r2.0<1>:w     r2.0<1;1,0>:w     17152:w              
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:uw                   {I@2}
        mov (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:uw                   {I@2}
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {A@2,$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r8      r9:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                r6.0<1>:d     r56.0<1;1,0>:d    128:w               {Compacted,$4.src}
L848:
        join (8|M0)                          L920                                
L864:
        shl (8|M0)               r2.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted,$1.dst}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     17152:w               {I@1}
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
L920:
        join (8|M0)                          L1424                                
L936:
(W)     mul (1|M0)               r5.5<1>:d     r51.6<0;1,0>:d    288:w              
        mov (8|M0)               r9.0<1>:f     r56.0<1;1,0>:f                   {Compacted,$5.src}
L960:
        sync.nop                             null                             {Compacted,$6.src}
        and (8|M0)               r2.0<1>:d     r9.0<1;1,0>:d     0xFFFF:uw              {F@1}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xCCCD:uw              {I@1}
        sync.allrd                           ($3,$7)                
        mach (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    0xCCCCCCCD:ud              {AccWrEn,$1.dst}
        shr (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:ud    5:w               {I@1}
        mad (8|M0)               r81.0<1>:w    r9.0<4;2>:w       r6.0<4;2>:w       -40:w               {I@1}
        add (8|M0)               r3.0<1>:d     r5.4<0;1,0>:d     r6.0<2;1,0>:uw  
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r81.0<1;1,0>:uw   0x24:uw              {I@2}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
(f1.1)  goto (8|M0)                          L1168                  L1168                
L1128:
        mov (8|M0)               r7.0<1>:ud    0x0:ud                             
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        goto (8|M0)                          L1168                  L1264                
L1168:
        join (8|M0)                          L1264                                
L1184:
        shl (8|M0)               r2.0<1>:w     r81.0<1;1,0>:w    3:w              
        mul (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     13824:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        add3 (8|M0)              r6.0<1>:d     r5.5<0;0>:d       r2.0<1;0>:uw      r3.0<1>:d        {I@2}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22201500           {ExBSO,A@1,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
L1264:
        join (8|M0)                          L1424                                
L1280:
        mov (8|M0)               r2.0<2>:hf    r8.0<1;1,0>:f                    {$8.dst}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0x480:uw             
        mov (8|M0)               r3.1<2>:uw    r2.0<2;1,0>:uw                   {F@1}
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     18176:w               {I@3}
        mov (8|M0)               r3.0<2>:hf    r7.0<1;1,0>:f                    {I@2}
        send.slm (8|M0)          null     r6      r3:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L1424                  L1424                
L1400:
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     128:w               {Compacted}
(W)     jmpi                                 L960                                
L1424:
        join (8|M0)                          L1440                                
L1440:
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r2       r51     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
        sync.allrd                           ($3,$7)                
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r51.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.6<0;1,0>:d     0:w              
(W)     mov (1|M0)               r81.4<1>:d    31:w                              
(~f0.0) goto (8|M0)                          L1904                  L1904                
L1600:
        mov (8|M0)               r102.0<1>:ud  0x0:ud                             
        mov (8|M0)               r101.0<1>:ud  0x0:ud                             
        mov (8|M0)               r100.0<1>:ud  0x0:ud                             
        mov (8|M0)               r77.0<1>:ud   0x0:ud                             
        mov (8|M0)               r76.0<1>:ud   0x0:ud                             
        mov (8|M0)               r75.0<1>:ud   0x0:ud                             
        mov (8|M0)               r74.0<1>:ud   0x0:ud                             
        mov (8|M0)               r73.0<1>:ud   0x0:ud                             
        mov (8|M0)               r72.0<1>:ud   0x0:ud                             
        mov (8|M0)               r71.0<1>:ud   0x0:ud                             
        mov (8|M0)               r70.0<1>:ud   0x0:ud                             
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1904                  L13400                
L1904:
        join (8|M0)                          L13400                                
L1920:
(W)     add (1|M0)               r2.0<1>:d     r4.6<0;1,0>:d     127:w               {Compacted}
        and (8|M0)               r6.0<1>:d     r56.0<1;1,0>:d    0xFFE0:uw              {$8.src}
(W)     shr (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:ud    3:w               {I@2}
        or (8|M0)                acc2.0<1>:d   r53.0<1;1,0>:d    r55.0<1;1,0>:d  
        sync.nop                             null                             {Compacted,$10.src}
(W)     and (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     536870896:d               {I@2}
(W)     shr (1|M0)               r4.0<1>:ud    r2.0<0;1,0>:ud    4:w              
        or (8|M0)                r2.0<1>:d     r6.0<1;1,0>:d     r107.0<1;1,0>:d  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r51.6<0;1,0>:d    r3.0<0;1,0>:uw   {Compacted,I@3}
        shl (8|M0)               r78.0<1>:d    acc2.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$8.dst}
        shl (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   4:w               {$5.src}
        shl (8|M0)               r9.0<1>:d     acc2.0<1;1,0>:d   9:w              
(W)     mach (1|M0)              r125.0<1>:d   r51.6<0;1,0>:d    r3.0<0;1,0>:d    {Compacted}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   5:w              
        shl (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@7}
        shl (8|M0)               r2.0<1>:d     r107.0<1;1,0>:d   7:w               {Compacted}
(W)     math.inv (1|M0)          r81.0<1>:f    r5.0<0;1,0>:f                    {$11}
        shl (8|M0)               r80.0<1>:d    r107.0<1;1,0>:d   3:w               {Compacted}
        shl (8|M0)               r79.0<1>:d    r54.0<1;1,0>:d    10:w               {Compacted}
        shl (8|M0)               r10.0<1>:d    r55.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r96.0<1>:d    r53.0<1;1,0>:d    4:w               {Compacted}
        add (8|M0)               r104.0<1>:d   r2.0<1;1,0>:d     64:w               {Compacted,I@5}
(W)     and (1|M0)               r5.4<1>:d     r4.0<0;1,0>:d     67108856:d              
        add (8|M0)               r99.0<1>:d    r53.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r98.0<1>:d    r53.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r97.0<1>:d    r53.0<1;1,0>:d    3:w               {Compacted}
        add (8|M0)               r95.0<1>:d    r53.0<1;1,0>:d    5:w               {Compacted}
        add (8|M0)               r94.0<1>:d    r53.0<1;1,0>:d    6:w               {Compacted}
        add (8|M0)               r93.0<1>:d    r53.0<1;1,0>:d    7:w               {Compacted}
        add (8|M0)               r124.0<1>:d   r6.0<1;1,0>:d     17024:w              
        add (8|M0)               r123.0<1>:d   r6.0<1;1,0>:d     17040:w              
        add (8|M0)               r92.0<1>:d    r6.0<1;1,0>:d     16896:w              
        or (8|M0)                r106.0<1>:d   r2.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        or (8|M0)                r83.0<1>:d    r3.0<1;1,0>:d     r80.0<1;1,0>:d   {Compacted}
        or (8|M0)                r11.0<1>:d    r10.0<1;1,0>:d    r79.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r87.0<1>:d    r96.0<1;1,0>:d    2:w               {Compacted}
        or (8|M0)                r104.0<1>:d   r104.0<1;1,0>:d   r9.0<1;1,0>:d    {Compacted}
        or (8|M0)                r6.0<1>:d     r80.0<1;1,0>:d    64:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r51.6<0;1,0>:d    r5.8<0;1,0>:uw  
        cmp (8|M0)    (eq)f0.1   null<1>:d     r55.0<1;1,0>:d    0:w              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r107.0<1;1,0>:d   0:w               {Compacted}
(W)     shl (1|M0)               r81.2<1>:d    r4.7<0;1,0>:d     2:w              
(W)     or (1|M0)                r103.1<1>:d   r81.6<0;1,0>:d    4:w               {$11.dst}
(W)     or (1|M0)                r81.7<1>:d    r81.6<0;1,0>:d    8:w              
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r81.1<1>:d    0:w                              
        add (8|M0)               r105.0<1>:d   r78.0<1;1,0>:d    16896:w              
        add (8|M0)               r114.0<1>:d   r8.0<1;1,0>:d     16384:w              
        add (8|M0)               r122.0<1>:d   r7.0<1;1,0>:d     16384:w              
        add (8|M0)               r121.0<1>:d   r7.0<1;1,0>:d     16400:w              
        add (8|M0)               r120.0<1>:d   r7.0<1;1,0>:d     16416:w              
        add (8|M0)               r119.0<1>:d   r7.0<1;1,0>:d     16432:w              
        add (8|M0)               r118.0<1>:d   r7.0<1;1,0>:d     16448:w              
        add (8|M0)               r117.0<1>:d   r7.0<1;1,0>:d     16464:w              
        add (8|M0)               r116.0<1>:d   r7.0<1;1,0>:d     16480:w              
        add (8|M0)               r115.0<1>:d   r7.0<1;1,0>:d     16496:w              
(W)     mul (1|M0)               r103.5<1>:f   r81.0<0;1,0>:f    1.442695e+00:f              
        shl (8|M0)               r88.0<1>:d    r96.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r91.0<1>:d    r99.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r90.0<1>:d    r98.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r89.0<1>:d    r97.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r86.0<1>:d    r95.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r85.0<1>:d    r94.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    r93.0<1;1,0>:d    7:w               {Compacted}
        or (8|M0)                r113.0<1>:d   r106.0<1;1,0>:d   16:w               {Compacted}
        or (8|M0)                r112.0<1>:d   r106.0<1;1,0>:d   32:w               {Compacted}
        or (8|M0)                r111.0<1>:d   r106.0<1;1,0>:d   48:w               {Compacted}
        add (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    17152:w              
        shl (8|M0)               r82.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r87.0<1>:d    r87.0<1;1,0>:d    16896:w              
        or (8|M0)                r110.0<1>:d   r104.0<1;1,0>:d   16:w               {Compacted}
        or (8|M0)                r109.0<1>:d   r104.0<1;1,0>:d   32:w               {Compacted}
        or (8|M0)                r108.0<1>:d   r104.0<1;1,0>:d   48:w               {Compacted}
(W)     mach (1|M0)              r103.0<1>:d   r51.6<0;1,0>:d    r5.4<0;1,0>:d   
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x48:uw             
        add (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    17024:w              
L3008:
        mov (8|M0)               r40.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r39.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r38.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r37.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    -inf:f                               {Compacted}
(W)     mov (1|M0)               r103.4<1>:d   0:w                              
L3112:
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r2.0<1>:d     r103.4<0;1,0>:d   5:w               {Compacted,I@1}
        mov (8|M0)               r24.0<1>:ud   0x0:ud                             
        or (8|M0)                r32.0<1>:d    r2.0<0;1,0>:d     r80.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        sync.allrd                           ($12,$13)                
(W)     or (1|M0)                r3.0<1>:d     r32.0<0;1,0>:d    r81.1<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    3:w               {I@1}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r103.2<1>:d   0:w                              
(W)     add (1|M0)               r103.3<1>:d   r125.0<0;1,0>:d   r4.0<0;1,0>:d    {Compacted,I@2}
L3272:
(W)     shl (1|M0)               r2.0<1>:d     r103.2<0;1,0>:d   8:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r2.0<0;0>:d       r103.3<0;0>:d     1280:w               {I@2}
(W)     shl (1|M0)               r5.4<1>:d     r103.2<0;1,0>:d   3:w              
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@2}
        sync.allrd                           ($1,$14)                
(W)     send.ugm (1|M0)          r6       r3      null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r10      r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (8|M0)               acc0.0<1>:d   r5.4<0;0>:d       r54.0<1;0>:d      320:w              
        mad (8|M0)               acc2.0<1>:d   r5.4<0;0>:d       r99.0<1;0>:d      40:w              
        mad (8|M0)               r2.0<1>:d     r5.4<0;0>:d       r98.0<1;0>:d      40:w              
        mad (8|M0)               r3.0<1>:d     r5.4<0;0>:d       r97.0<1;0>:d      40:w               {$2.src}
        or (8|M0)                acc0.0<1>:d   acc0.0<1;1,0>:d   r55.0<1;1,0>:d  
        or (8|M0)                acc2.0<1>:d   acc2.0<1;1,0>:d   r55.0<1;1,0>:d  
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r55.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r3.0<1>:d     r3.0<1;1,0>:d     r55.0<1;1,0>:d   {Compacted,I@4}
        shl (8|M0)               r14.0<1>:d    acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r23.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@4}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@4}
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    18176:w               {I@4}
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    18176:w               {I@4}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     18176:w               {I@4}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     18176:w               {I@4}
        send.slm (8|M0)          r15      r14     null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r16      r23     null:0  0x0            0x02100500           {A@3,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r2      null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r18      r3      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        mad (8|M0)               acc0.0<1>:d   r5.4<0;0>:d       r96.0<1;0>:d      40:w              
        mad (8|M0)               acc2.0<1>:d   r5.4<0;0>:d       r95.0<1;0>:d      40:w              
        mad (8|M0)               r2.0<1>:d     r5.4<0;0>:d       r94.0<1;0>:d      40:w               {$7.src}
        mad (8|M0)               r3.0<1>:d     r5.4<0;0>:d       r93.0<1;0>:d      40:w               {$9.src}
        or (8|M0)                acc0.0<1>:d   acc0.0<1;1,0>:d   r55.0<1;1,0>:d  
        or (8|M0)                acc2.0<1>:d   acc2.0<1;1,0>:d   r55.0<1;1,0>:d  
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r55.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r3.0<1>:d     r3.0<1;1,0>:d     r55.0<1;1,0>:d   {Compacted,I@4}
        shl (8|M0)               r14.0<1>:d    acc0.0<1;1,0>:d   2:w               {$4.src}
        shl (8|M0)               r23.0<1>:d    acc2.0<1;1,0>:d   2:w               {$6.src}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@4}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@4}
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    18176:w               {I@4}
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    18176:w               {I@4}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     18176:w               {I@4}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     18176:w               {I@4}
        send.slm (8|M0)          r19      r14     null:0  0x0            0x02100500           {A@4,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r20      r23     null:0  0x0            0x02100500           {A@3,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r2      null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r3      null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r103.2<0;1,0>:ud  0x4:uw             
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($2,$3,$4,$5,$6,$7,$9,$10,$11,$12)                
        dpas.8x8 (8|M0)          r24:f         r24:f             r6:hf             r15.0:hf         {$1}
(~f1.0) goto (8|M0)                          L4080                  L4080                
L4048:
(W)     add (1|M0)               r103.2<1>:d   r103.2<0;1,0>:d   1:w              
(W)     jmpi                                 L3272                                
L4080:
        join (8|M0)                          L4624                                
L4096:
        bfn.0xFE (8|M0)          r2.0<1>:ud    r81.1<0;0>:ud     r32.0<1;0>:ud     r55.0<1>:ud      // s0|s1|s2
        bfn.0xFE (8|M0)          r6.0<1>:ud    r32.0<1;0>:ud     r55.0<1;0>:ud     r79.0<1>:ud      {$1.src} // s0|s1|s2
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@2}
        or (8|M0)                r9.0<1>:d     r7.0<1;1,0>:d     512:w               {Compacted,I@1}
        or (8|M0)                r11.0<1>:d    r7.0<1;1,0>:d     1024:w               {Compacted}
        or (8|M0)                r6.0<1>:d     r7.0<1;1,0>:d     1536:w               {Compacted}
(f1.0)  sel (8|M0)               r3.0<1>:f     r24.0<1;1,0>:f    -inf:f               {$1.dst}
(f1.0)  sel (8|M0)               r8.0<1>:f     r25.0<1;1,0>:f    -inf:f              
(f1.0)  sel (8|M0)               r10.0<1>:f    r26.0<1;1,0>:f    -inf:f              
(f1.0)  sel (8|M0)               r2.0<1>:f     r27.0<1;1,0>:f    -inf:f              
        send.slm (8|M0)          null     r7      r3:1    0x0            0x02000504           {A@4,$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r8:1    0x0            0x02000504           {A@3,$3} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r10:1   0x0            0x02000504           {A@2,$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r6      r2:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
        sel (8|M0)    (ge)f0.0   r33.0<1>:f    r33.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        sel (8|M0)    (ge)f0.0   r34.0<1>:f    r34.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        sel (8|M0)    (ge)f0.0   r35.0<1>:f    r35.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        sel (8|M0)    (ge)f0.0   r36.0<1>:f    r36.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
(f1.0)  sel (8|M0)               r3.0<1>:f     r28.0<1;1,0>:f    -inf:f               {$2.src}
(f1.0)  sel (8|M0)               r8.0<1>:f     r29.0<1;1,0>:f    -inf:f               {$3.src}
(f1.0)  sel (8|M0)               r10.0<1>:f    r30.0<1;1,0>:f    -inf:f               {$4.src}
(f1.0)  sel (8|M0)               r2.0<1>:f     r31.0<1;1,0>:f    -inf:f               {$6.src}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r103.4<0;1,0>:ud  0x3:uw              {F@1}
        or (8|M0)                r12.0<1>:d    r7.0<1;1,0>:d     2048:w              
        or (8|M0)                r9.0<1>:d     r7.0<1;1,0>:d     2560:w              
        or (8|M0)                r11.0<1>:d    r7.0<1;1,0>:d     3072:w              
        or (8|M0)                r6.0<1>:d     r7.0<1;1,0>:d     3584:w              
        send.slm (8|M0)          null     r12     r3:1    0x0            0x02000504           {A@4,$13} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r8:1    0x0            0x02000504           {A@3,$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r10:1   0x0            0x02000504           {A@2,$15} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r6      r2:1    0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
        sel (8|M0)    (ge)f0.0   r37.0<1>:f    r37.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        sel (8|M0)    (ge)f0.0   r38.0<1>:f    r38.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        sel (8|M0)    (ge)f0.0   r39.0<1>:f    r39.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        sel (8|M0)    (ge)f0.0   r40.0<1>:f    r40.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
(~f1.0) goto (8|M0)                          L4624                  L4624                
L4592:
(W)     add (1|M0)               r103.4<1>:d   r103.4<0;1,0>:d   1:w              
(W)     jmpi                                 L3112                                
L4624:
        join (8|M0)                          L13400                                
L4640:
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                              {F@1}
        mov (8|M0)               r2.0<1>:f     r33.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.0<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4808                  L4808                
L4784:
        mov (8|M0)               r2.0<1>:f     r4.0<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r122    r2:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
L4808:
        join (8|M0)                          L13400                                
L4824:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:f     r34.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.0<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4968                  L4968                
L4944:
        mov (8|M0)               r2.0<1>:f     r4.0<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r121    r2:1    0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
L4968:
        join (8|M0)                          L13400                                
L4984:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:f     r35.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.0<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5128                  L5128                
L5104:
        mov (8|M0)               r2.0<1>:f     r4.0<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r120    r2:1    0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
L5128:
        join (8|M0)                          L13400                                
L5144:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                              {$11.src}
        mov (8|M0)               r2.0<1>:f     r36.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.0<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5288                  L5288                
L5264:
        mov (8|M0)               r2.0<1>:f     r4.0<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r119    r2:1    0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
L5288:
        join (8|M0)                          L13400                                
L5304:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                              {$2.src}
        mov (8|M0)               r2.0<1>:f     r37.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.0<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5448                  L5448                
L5424:
        mov (8|M0)               r2.0<1>:f     r4.0<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r118    r2:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
L5448:
        join (8|M0)                          L13400                                
L5464:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                              {$3.src}
        mov (8|M0)               r2.0<1>:f     r38.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.0<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5608                  L5608                
L5584:
        mov (8|M0)               r2.0<1>:f     r4.0<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r117    r2:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L5608:
        join (8|M0)                          L13400                                
L5624:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                              {$4.src}
        mov (8|M0)               r2.0<1>:f     r39.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.0<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5768                  L5768                
L5744:
        mov (8|M0)               r2.0<1>:f     r4.0<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r116    r2:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
L5768:
        join (8|M0)                          L13400                                
L5784:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                              {$6.src}
        mov (8|M0)               r2.0<1>:f     r40.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.0<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5928                  L5928                
L5904:
        mov (8|M0)               r2.0<1>:f     r4.0<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r115    r2:1    0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
L5928:
        join (8|M0)                          L13400                                
L5944:
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r2       r51     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r51.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L6232                  L6232                
L6056:
        send.slm (8|M0)          r2       r105    null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r6       r114    null:0  0x0            0x02403500           {$13} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r81.1<0;1,0>:d    0:w              
        sync.nop                             null                             {Compacted,$13.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r2.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,$1.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        sel (8|M0)    (ge)f0.0   r12.0<1>:f    acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     -r12.0<1;1,0>:f  {Compacted,F@1}
        mul (8|M0)               r2.0<1>:f     r103.5<0;1,0>:f   acc0.0<1;1,0>:f 
        math.exp (8|M0)          r13.0<1>:f    r2.0<1;1,0>:f                    {@1,$14}
(f1.0)  mov (8|M0)               r13.0<1>:f    0.0:f                               {$14.dst}
        send.slm (8|M0)          null     r78     r13:1   0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r105    r12:1   0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
L6232:
        join (8|M0)                          L13400                                
L6248:
(W)     send.slm (1|M0)          r2       r51     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r3.10<1>:ub   r51.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r4.0<1>:d     0:w                              
L6352:
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r2.0<1>:d     r4.0<0;1,0>:d     5:w               {Compacted,I@1}
        bfn.0xEA (8|M0)          r21.0<1>:ud   r2.0<0;0>:ud      r56.0<1;0>:ud     r81.4<0>:ud      {I@1} // s0|s1&s2
        sync.allrd                           ($7,$11)                
        or (8|M0)                r3.0<1>:d     r81.1<0;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@1}
        or (8|M0)                r10.0<1>:d    r79.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,$15.src}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
(f1.0)  goto (8|M0)                          L6768                  L6768                
L6456:
        or (8|M0)                acc0.0<1>:d   r91.0<1;1,0>:d    r21.0<1;1,0>:d  
        mov (8|M0)               r2.0<1>:f     0.0:f                               {Compacted}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.slm (8|M0)          null     r10     r2:1    0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r2:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r90.0<1;1,0>:d    r21.0<1;1,0>:d  
        or (8|M0)                acc2.0<1>:d   r89.0<1;1,0>:d    r21.0<1;1,0>:d  
        sync.nop                             null                             {Compacted,$4.src}
        or (8|M0)                r8.0<1>:d     r88.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,$14.src}
        or (8|M0)                r9.0<1>:d     r86.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,$6.src}
        or (8|M0)                r3.0<1>:d     r85.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,$5.src}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$2.src}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2:w               {$3.src}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@5}
        send.slm (8|M0)          null     r6      r2:1    0x0            0x02000504           {A@5,$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r7      r2:1    0x0            0x02000504           {A@4,$3} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r8      r2:1    0x0            0x02000504           {A@3,$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r2:1    0x0            0x02000504           {A@2,$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r2:1    0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                r3.0<1>:d     r84.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,$10.src}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted,$8.src}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@1}
        goto (8|M0)                          L6768                  L7752                
L6768:
        join (8|M0)                          L7752                                
L6784:
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          r2       r10     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r6       r92     null:0  0x0            0x02403500           {$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                acc0.0<1>:d   r90.0<1;1,0>:d    r21.0<1;1,0>:d  
        or (8|M0)                acc2.0<1>:d   r89.0<1;1,0>:d    r21.0<1;1,0>:d  
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   2:w               {$0.src}
        shl (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   2:w              
        or (8|M0)                acc0.0<1>:d   r88.0<1;1,0>:d    r21.0<1;1,0>:d  
        sync.allwr                           ($1,$13)                
        add (8|M0)               acc2.0<1>:f   r2.0<1;1,0>:f     -r6.0<1;1,0>:f   {Compacted,A@2}
        shl (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   2:w              
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r81.0<0;1,0>:f   {Compacted,A@1}
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$14}
        send.slm (8|M0)          null     r10     r3:1    0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r91.0<1;1,0>:d    r21.0<1;1,0>:d  
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   2:w               {$14.src}
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    -r7.0<1;1,0>:f   {Compacted,$15.dst}
        or (8|M0)                acc2.0<1>:d   r85.0<1;1,0>:d    r21.0<1;1,0>:d  
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r81.0<0;1,0>:f   {Compacted}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2:w               {F@2}
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$15.src}
        math.exp (8|M0)          r13.0<1>:f    r11.0<1;1,0>:f                   {@1,$0}
        send.slm (8|M0)          null     r10     r13:1   0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          r2       r12     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     -r8.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r81.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$7}
        send.slm (8|M0)          null     r12     r3:1    0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r86.0<1;1,0>:d    r21.0<1;1,0>:d  
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$7.src}
        send.slm (8|M0)          r15      r14     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    -r9.0<1;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r81.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$0.src}
        math.exp (8|M0)          r10.0<1>:f    r15.0<1;1,0>:f                   {@1,$2}
        send.slm (8|M0)          null     r14     r10:1   0x0            0x02000504           {$2} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r84.0<1;1,0>:d    r21.0<1;1,0>:d  
        send.slm (8|M0)          r11      r16     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r87     null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:f    -r17.0<1;1,0>:f  {Compacted,$3.dst}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r81.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r11.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r2.0<1>:f     r11.0<1;1,0>:f                   {@1,$6}
        send.slm (8|M0)          null     r16     r2:1    0x0            0x02000504           {$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          r6       r3      null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:f   r6.0<1;1,0>:f     -r18.0<1;1,0>:f  {Compacted,$10.dst}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r81.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@1,$1}
        send.slm (8|M0)          null     r3      r8:1    0x0            0x02000504           {$1} // wr:1+1, rd:0; store.slm.d32.a32
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$1.src}
        send.slm (8|M0)          r9       r7      null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     -r19.0<1;1,0>:f  {Compacted,A@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r81.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$6.src}
        math.exp (8|M0)          r2.0<1>:f     r9.0<1;1,0>:f                    {@1,$14}
        sync.nop                             null                             {Compacted,$14.dst}
        send.slm (8|M0)          null     r7      r2:1    0x0            0x02000504           {$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          r11      r3      null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    -r20.0<1;1,0>:f  {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r81.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$2.src}
        math.exp (8|M0)          r10.0<1>:f    r11.0<1;1,0>:f                   {@1,$0}
L7752:
        join (8|M0)                          L7848                                
L7768:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.0<0;1,0>:ud    0x3:uw             
        sync.nop                             null                             {Compacted,$0.dst}
        send.slm (8|M0)          null     r3      r10:1   0x0            0x02000504           {$11} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L7848                  L7848                
L7824:
(W)     add (1|M0)               r4.0<1>:d     r4.0<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L6352                                
L7848:
        join (8|M0)                          L13400                                
L7864:
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r2       r51     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$11.src}
(W)     mov (2|M0)               r3.10<1>:ub   r51.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        send.slm (8|M0)          r7       r106    null:0  0x0            0x02403500           {$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r12      r113    null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r16      r112    null:0  0x0            0x02403500           {$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r20      r111    null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$1.dst}
        send.slm (8|M0)          r24      r108    null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r6       r78     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.src}
        send.slm (8|M0)          r2       r83     null:0  0x0            0x02201500           {A@1,$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        add (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     0.0:f               {Compacted,$0.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r12      r104    null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:f    0.0:f               {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r16      r110    null:0  0x0            0x02403500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$1.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r20      r109    null:0  0x0            0x02403500           {A@1,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        send.slm (8|M0)          null     r83     r8:2    0x0            0x02001504           {A@1,$14} // wr:1+2, rd:0; store.slm.d32x2.a32
(W)     send.slm (1|M0)          r11      r51     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r12.2<1>:ud   0x0:ud                             
(W)     mov (2|M0)               r12.10<1>:ub  r51.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r11.0<1;1,0>:ud                  {$9.dst}
(W)     send.gtwy (1|M0)         null     r12     null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r5.0<1>:d     0:w                              
L8584:
(W)     shl (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     5:w               {Compacted,I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    0x3:uw             
        bfn.0xEA (8|M0)          r3.0<1>:ud    r2.0<0;0>:ud      r56.0<1;0>:ud     r81.4<0>:ud      {I@2} // s0|s1&s2
        or (8|M0)                acc0.0<1>:d   r79.0<1;1,0>:d    r3.0<1;1,0>:d    {I@1}
        or (8|M0)                acc2.0<1>:d   r91.0<1;1,0>:d    r3.0<1;1,0>:d   
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$2.src}
        shl (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   2:w               {$14.src}
        send.slm (8|M0)          r7       r6      null:0  0x0            0x02100500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r90.0<1;1,0>:d    r3.0<1;1,0>:d   
        or (8|M0)                acc2.0<1>:d   r89.0<1;1,0>:d    r3.0<1;1,0>:d   
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   2:w               {$12.src}
        mov (8|M0)               r4.0<1>:hf    r7.0<1;1,0>:f                    {$0.dst}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r9.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.slm (8|M0)          null     r6      r9:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          r10      r8      null:0  0x0            0x02100500           {A@5,$5} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r2.0<1>:hf    r10.0<1;1,0>:f                   {$5.dst}
        or (8|M0)                acc0.0<1>:d   r86.0<1;1,0>:d    r3.0<1;1,0>:d   
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r12.0<1>:f    r2.0<1;1,0>:hf                   {F@1}
        or (8|M0)                acc2.0<1>:d   r88.0<1;1,0>:d    r3.0<1;1,0>:d   
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          null     r8      r12:1   0x0            0x02000504           {$2} // wr:1+1, rd:0; store.slm.d32.a32
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.slm (8|M0)          r13      r11     null:0  0x0            0x02100500           {A@6,$3} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r7.0<1>:hf    r13.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r15.0<1>:f    r7.0<1;1,0>:hf                   {F@1}
        send.slm (8|M0)          null     r11     r15:1   0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@5}
        send.slm (8|M0)          r6       r14     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r4.0<1>:hf    r6.0<1;1,0>:f                    {$6.dst}
        or (8|M0)                acc0.0<1>:d   r85.0<1;1,0>:d    r3.0<1;1,0>:d   
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r9.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          null     r14     r9:1    0x0            0x02000504           {$10} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r84.0<1;1,0>:d    r3.0<1;1,0>:d   
        shl (8|M0)               r14.0<1>:d    acc0.0<1;1,0>:d   2:w               {$10.src}
        send.slm (8|M0)          r8       r2      null:0  0x0            0x02100500           {A@6,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r12.0<1>:hf   r8.0<1;1,0>:f                    {$2.src}
        mov (8|M0)               r7.0<1>:f     r12.0<1;1,0>:hf                  {F@1}
        send.slm (8|M0)          null     r2      r7:1    0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@5}
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r4.0<1>:hf    r11.0<1;1,0>:f                   {$14.dst}
        mov (8|M0)               r9.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.slm (8|M0)          null     r10     r9:1    0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
        send.slm (8|M0)          r13      r6      null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r8.0<1>:hf    r13.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r12.0<1>:f    r8.0<1;1,0>:hf                   {F@1}
        send.slm (8|M0)          null     r6      r12:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r2       r14     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r7.0<1>:hf    r2.0<1;1,0>:f                    {$13.src}
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r15.0<1>:f    r7.0<1;1,0>:hf                   {F@1}
        send.slm (8|M0)          null     r14     r15:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L9536                  L9536                
L9512:
(W)     add (1|M0)               r5.0<1>:d     r5.0<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L8584                                
L9536:
        join (8|M0)                          L13400                                
L9552:
(W)     send.slm (1|M0)          r2       r51     null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r3.10<1>:ub   r51.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$0.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        send.slm (8|M0)          r43      r124    null:0  0x0            0x02403500           {$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r47      r123    null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     shr (1|M0)               r81.3<1>:ud   r81.1<0;1,0>:ud   4:w              
(W)     mov (1|M0)               r81.5<1>:d    0:w                              
        mov (8|M0)               r35.0<1>:ud   0x0:ud                             
        mov (8|M0)               r36.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mul (8|M0)               r64.0<1>:f    r64.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r63.0<1>:f    r63.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r62.0<1>:f    r62.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r61.0<1>:f    r61.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r60.0<1>:f    r60.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r59.0<1>:f    r59.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r58.0<1>:f    r58.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r57.0<1>:f    r57.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
L9872:
(W)     or (1|M0)                r2.0<1>:d     r81.3<0;1,0>:d    r81.5<0;1,0>:d   {I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r3.0<1>:d     r103.0<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r16.0<1>:d    r81.5<0;1,0>:d    6:w               {Compacted}
(W)     mad (1|M0)               r4.0<1>:d     r81.6<0;0>:d      r3.0<0;0>:d       9:w               {I@2}
        or (8|M0)                r17.0<1>:d    r16.0<0;1,0>:d    r82.0<1;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r5.4<1>:d     r4.0<0;1,0>:d     8:w               {Compacted,I@2}
        send.slm (8|M0)          r18      r17     null:0  0x0            0x02201500           {A@2,$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r6.0<1>:d     r81.2<0;1,0>:d    r5.4<0;1,0>:d    {I@1}
        add (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    512:w               {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (1|M0)               r15.0<1>:ud   r6.0<0;1,0>:ud    0x80:uw              {I@2}
        sync.allrd                           ($3,$11)                
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x2240E500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r11      r15     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add (8|M0)               r6.0<1>:d     r17.0<1;1,0>:d    1024:w               {Compacted,$6.src}
        add (8|M0)               r15.0<1>:d    r17.0<1;1,0>:d    1536:w               {Compacted,$10.src}
        send.slm (8|M0)          r21      r20     null:0  0x0            0x02201500           {$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r31      r6      null:0  0x0            0x02201500           {A@2,$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r33      r15     null:0  0x0            0x02201500           {A@1,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
        mov (8|M0)               r2.0<2>:hf    r19.0<1;1,0>:f                   {$4.dst}
        mov (8|M0)               r23.0<2>:hf   r18.0<1;1,0>:f                  
        mov (8|M0)               r23.1<2>:uw   r2.0<2;1,0>:uw                   {A@1}
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    2048:w              
        mov (8|M0)               r3.0<2>:hf    r22.0<1;1,0>:f                   {$1.dst}
        mov (8|M0)               r16.0<2>:hf   r32.0<1;1,0>:f                   {$13.dst}
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r2.0<2>:hf    r34.0<1;1,0>:f                   {I@2}
        mov (8|M0)               r24.0<2>:hf   r21.0<1;1,0>:f                  
        mov (8|M0)               r25.0<2>:hf   r31.0<1;1,0>:f                  
        mov (8|M0)               r26.0<2>:hf   r33.0<1;1,0>:f                  
        mov (8|M0)               r24.1<2>:uw   r3.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r25.1<2>:uw   r16.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r26.1<2>:uw   r2.0<2;1,0>:uw                   {F@1}
        add (8|M0)               r3.0<1>:d     r17.0<1;1,0>:d    2560:w              
        add (8|M0)               r16.0<1>:d    r17.0<1;1,0>:d    3072:w              
        add (8|M0)               r2.0<1>:d     r17.0<1;1,0>:d    3584:w              
        send.slm (8|M0)          r19      r18     null:0  0x0            0x02201500           {A@7,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r21      r3      null:0  0x0            0x02201500           {A@3,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r31      r16     null:0  0x0            0x02201500           {A@2,$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r33      r2      null:0  0x0            0x02201500           {A@1,$15} // wr:1+0, rd:2; load.slm.d32x2.a32
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r81.5<0;1,0>:ud   0x7:uw             
        mov (8|M0)               r6.0<2>:hf    r20.0<1;1,0>:f                   {$11.dst}
        mov (8|M0)               r15.0<2>:hf   r22.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r18.0<2>:hf   r32.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r3.0<2>:hf    r34.0<1;1,0>:f                   {$15.dst}
        mov (8|M0)               r27.0<2>:hf   r19.0<1;1,0>:f                  
        mov (8|M0)               r28.0<2>:hf   r21.0<1;1,0>:f                  
        mov (8|M0)               r29.0<2>:hf   r31.0<1;1,0>:f                  
        mov (8|M0)               r30.0<2>:hf   r33.0<1;1,0>:f                  
        mov (8|M0)               r27.1<2>:uw   r6.0<2;1,0>:uw                   {A@4}
        mov (8|M0)               r28.1<2>:uw   r15.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r29.1<2>:uw   r18.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r30.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($6,$10)                
        dpas.8x8 (8|M0)          r35:f         r35:f             r7:hf             r23.0:hf         {$3}
(~f1.0) goto (8|M0)                          L10776                  L10776                
L10744:
(W)     add (1|M0)               r81.5<1>:d    r81.5<0;1,0>:d    1:w              
(W)     jmpi                                 L9872                                
L10776:
        join (8|M0)                          L13400                                
L10792:
        add (8|M0)               r64.0<1>:f    r64.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r63.0<1>:f    r63.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        add (8|M0)               r62.0<1>:f    r62.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        add (8|M0)               r61.0<1>:f    r61.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               r60.0<1>:f    r60.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        add (8|M0)               r59.0<1>:f    r59.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               r58.0<1>:f    r58.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
        add (8|M0)               r57.0<1>:f    r57.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r72.0<1>:f    r72.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r71.0<1>:f    r71.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r70.0<1>:f    r70.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r69.0<1>:f    r69.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    r68.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r81.5<1>:d    0:w                              
        mov (8|M0)               r35.0<1>:ud   0x0:ud                             
        mov (8|M0)               r36.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r39.0<1>:ud   0x0:ud                             
        mov (8|M0)               r40.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r41.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r42.0<1>:ud   0x0:ud                              {F@7}
L11064:
(W)     or (1|M0)                r2.0<1>:d     r81.3<0;1,0>:d    r81.5<0;1,0>:d   {I@7}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r103.0<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r16.0<1>:d    r81.5<0;1,0>:d    6:w               {Compacted}
(W)     mad (1|M0)               r4.0<1>:d     r103.1<0;0>:d     r3.0<0;0>:d       9:w               {I@2}
        or (8|M0)                r17.0<1>:d    r16.0<0;1,0>:d    r82.0<1;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r5.4<1>:d     r4.0<0;1,0>:d     8:w               {Compacted,I@2}
        send.slm (8|M0)          r18      r17     null:0  0x0            0x02201500           {A@2,$12} // wr:1+0, rd:2; load.slm.d32x2.a32
(W)     add (1|M0)               r6.0<1>:d     r81.2<0;1,0>:d    r5.4<0;1,0>:d    {I@1}
        add (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    512:w               {Compacted}
(W)     add (1|M0)               r15.0<1>:ud   r6.0<0;1,0>:ud    0x80:uw              {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x2240E500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r11      r15     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add (8|M0)               r6.0<1>:d     r17.0<1;1,0>:d    1024:w               {Compacted,$6.src}
        add (8|M0)               r15.0<1>:d    r17.0<1;1,0>:d    1536:w               {Compacted,$10.src}
        send.slm (8|M0)          r21      r20     null:0  0x0            0x02201500           {$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r31      r6      null:0  0x0            0x02201500           {A@2,$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r33      r15     null:0  0x0            0x02201500           {A@1,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
        mov (8|M0)               r2.0<2>:hf    r19.0<1;1,0>:f                   {$12.dst}
        mov (8|M0)               r23.0<2>:hf   r18.0<1;1,0>:f                  
        mov (8|M0)               r23.1<2>:uw   r2.0<2;1,0>:uw                   {A@1}
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    2048:w              
        mov (8|M0)               r3.0<2>:hf    r22.0<1;1,0>:f                   {$1.dst}
        mov (8|M0)               r16.0<2>:hf   r32.0<1;1,0>:f                   {$13.dst}
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r2.0<2>:hf    r34.0<1;1,0>:f                   {I@2}
        mov (8|M0)               r24.0<2>:hf   r21.0<1;1,0>:f                  
        mov (8|M0)               r25.0<2>:hf   r31.0<1;1,0>:f                  
        mov (8|M0)               r26.0<2>:hf   r33.0<1;1,0>:f                  
        mov (8|M0)               r24.1<2>:uw   r3.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r25.1<2>:uw   r16.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r26.1<2>:uw   r2.0<2;1,0>:uw                   {F@1}
        add (8|M0)               r3.0<1>:d     r17.0<1;1,0>:d    2560:w              
        add (8|M0)               r16.0<1>:d    r17.0<1;1,0>:d    3072:w              
        add (8|M0)               r2.0<1>:d     r17.0<1;1,0>:d    3584:w              
        send.slm (8|M0)          r19      r18     null:0  0x0            0x02201500           {A@7,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r21      r3      null:0  0x0            0x02201500           {A@3,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r31      r16     null:0  0x0            0x02201500           {A@2,$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r33      r2      null:0  0x0            0x02201500           {A@1,$15} // wr:1+0, rd:2; load.slm.d32x2.a32
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r81.5<0;1,0>:ud   0x7:uw             
        mov (8|M0)               r6.0<2>:hf    r20.0<1;1,0>:f                   {$11.dst}
        mov (8|M0)               r15.0<2>:hf   r22.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r18.0<2>:hf   r32.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r3.0<2>:hf    r34.0<1;1,0>:f                   {$15.dst}
        mov (8|M0)               r27.0<2>:hf   r19.0<1;1,0>:f                  
        mov (8|M0)               r28.0<2>:hf   r21.0<1;1,0>:f                  
        mov (8|M0)               r29.0<2>:hf   r31.0<1;1,0>:f                  
        mov (8|M0)               r30.0<2>:hf   r33.0<1;1,0>:f                  
        mov (8|M0)               r27.1<2>:uw   r6.0<2;1,0>:uw                   {A@4}
        mov (8|M0)               r28.1<2>:uw   r15.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r29.1<2>:uw   r18.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r30.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($6,$10)                
        dpas.8x8 (8|M0)          r35:f         r35:f             r7:hf             r23.0:hf         {$4}
(~f1.0) goto (8|M0)                          L11928                  L11928                
L11896:
(W)     add (1|M0)               r81.5<1>:d    r81.5<0;1,0>:d    1:w              
(W)     jmpi                                 L11064                                
L11928:
        join (8|M0)                          L13400                                
L11944:
        add (8|M0)               r72.0<1>:f    r72.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r71.0<1>:f    r71.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        add (8|M0)               r70.0<1>:f    r70.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        add (8|M0)               r69.0<1>:f    r69.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               r68.0<1>:f    r68.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r46.0<1>:f    r77.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r43.0<1>:f    r74.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r44.0<1>:f    r75.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r45.0<1>:f    r76.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r47.0<1>:f    r73.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
(f1.1)  goto (8|M0)                          L12200                  L12200                
L12088:
        mov (8|M0)               r35.0<1>:ud   0x0:ud                             
        mov (8|M0)               r36.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L12200                  L13184                
L12200:
        join (8|M0)                          L13184                                
L12216:
(W)     mov (1|M0)               r81.5<1>:d    0:w                              
        mov (8|M0)               r35.0<1>:ud   0x0:ud                             
        mov (8|M0)               r36.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
L12320:
(W)     or (1|M0)                r2.0<1>:d     r81.3<0;1,0>:d    r81.5<0;1,0>:d   {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r103.0<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r16.0<1>:d    r81.5<0;1,0>:d    6:w               {Compacted}
(W)     mad (1|M0)               r4.0<1>:d     r81.7<0;0>:d      r3.0<0;0>:d       9:w               {I@2}
        or (8|M0)                r17.0<1>:d    r16.0<0;1,0>:d    r82.0<1;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r5.4<1>:d     r4.0<0;1,0>:d     8:w               {Compacted,I@2}
        send.slm (8|M0)          r18      r17     null:0  0x0            0x02201500           {A@2,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
(W)     add (1|M0)               r6.0<1>:d     r81.2<0;1,0>:d    r5.4<0;1,0>:d    {I@1}
        add (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    512:w               {Compacted}
(W)     add (1|M0)               r15.0<1>:ud   r6.0<0;1,0>:ud    0x80:uw              {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r11      r15     null:0  a0.0        0x2240E500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add (8|M0)               r6.0<1>:d     r17.0<1;1,0>:d    1024:w               {Compacted,$7.src}
        add (8|M0)               r15.0<1>:d    r17.0<1;1,0>:d    1536:w               {Compacted,$5.src}
        send.slm (8|M0)          r21      r20     null:0  0x0            0x02201500           {$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r31      r6      null:0  0x0            0x02201500           {A@2,$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r33      r15     null:0  0x0            0x02201500           {A@1,$10} // wr:1+0, rd:2; load.slm.d32x2.a32
        mov (8|M0)               r2.0<2>:hf    r19.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r23.0<2>:hf   r18.0<1;1,0>:f                  
        mov (8|M0)               r23.1<2>:uw   r2.0<2;1,0>:uw                   {A@1}
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    2048:w              
        mov (8|M0)               r3.0<2>:hf    r22.0<1;1,0>:f                   {$2.dst}
        mov (8|M0)               r16.0<2>:hf   r32.0<1;1,0>:f                   {$6.dst}
        sync.nop                             null                             {Compacted,$10.dst}
        mov (8|M0)               r2.0<2>:hf    r34.0<1;1,0>:f                   {I@2}
        mov (8|M0)               r24.0<2>:hf   r21.0<1;1,0>:f                  
        mov (8|M0)               r25.0<2>:hf   r31.0<1;1,0>:f                  
        mov (8|M0)               r26.0<2>:hf   r33.0<1;1,0>:f                  
        mov (8|M0)               r24.1<2>:uw   r3.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r25.1<2>:uw   r16.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r26.1<2>:uw   r2.0<2;1,0>:uw                   {F@1}
        add (8|M0)               r3.0<1>:d     r17.0<1;1,0>:d    2560:w              
        add (8|M0)               r16.0<1>:d    r17.0<1;1,0>:d    3072:w              
        add (8|M0)               r2.0<1>:d     r17.0<1;1,0>:d    3584:w              
        send.slm (8|M0)          r19      r18     null:0  0x0            0x02201500           {A@7,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r21      r3      null:0  0x0            0x02201500           {A@3,$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r31      r16     null:0  0x0            0x02201500           {A@2,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r33      r2      null:0  0x0            0x02201500           {A@1,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r81.5<0;1,0>:ud   0x7:uw             
        mov (8|M0)               r6.0<2>:hf    r20.0<1;1,0>:f                   {$1.dst}
        mov (8|M0)               r15.0<2>:hf   r22.0<1;1,0>:f                   {$13.dst}
        mov (8|M0)               r18.0<2>:hf   r32.0<1;1,0>:f                   {$14.dst}
        mov (8|M0)               r3.0<2>:hf    r34.0<1;1,0>:f                   {$11.dst}
        mov (8|M0)               r27.0<2>:hf   r19.0<1;1,0>:f                  
        mov (8|M0)               r28.0<2>:hf   r21.0<1;1,0>:f                  
        mov (8|M0)               r29.0<2>:hf   r31.0<1;1,0>:f                  
        mov (8|M0)               r30.0<2>:hf   r33.0<1;1,0>:f                  
        mov (8|M0)               r27.1<2>:uw   r6.0<2;1,0>:uw                   {A@4}
        mov (8|M0)               r28.1<2>:uw   r15.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r29.1<2>:uw   r18.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r30.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($5,$7)                
        dpas.8x8 (8|M0)          r35:f         r35:f             r7:hf             r23.0:hf         {$3}
(~f1.0) goto (8|M0)                          L13184                  L13184                
L13152:
(W)     add (1|M0)               r81.5<1>:d    r81.5<0;1,0>:d    1:w              
(W)     jmpi                                 L12320                                
L13184:
        join (8|M0)                          L13400                                
L13200:
        add (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted}
        add (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted}
        add (8|M0)               r77.0<1>:f    r46.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               r76.0<1>:f    r45.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        add (8|M0)               r75.0<1>:f    r44.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               r74.0<1>:f    r43.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
        add (8|M0)               r73.0<1>:f    r47.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
(W)     send.slm (1|M0)          r2       r51     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r3.10<1>:ub   r51.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r81.1<1>:d    r81.1<0;1,0>:d    128:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r81.1<0;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(f1.0)  goto.b (8|M0)                        L13400                  L3008                
L13400:
        join (8|M0)                          L13416                                
L13416:
        cmp (8|M0)    (eq)f0.0   null<1>:d     r107.0<1;1,0>:d   0:w               {Compacted}
(~f0.0) goto (8|M0)                          L13720                  L13720                
L13440:
        or (8|M0)                acc0.0<1>:d   r53.0<1;1,0>:d    r55.0<1;1,0>:d  
        sync.allrd                           ($11,$12,$13)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   5:w               {$10.src}
        shl (8|M0)               r17.0<1>:d    acc0.0<1;1,0>:d   2:w               {$1.src}
        sync.allrd                           ($0,$2,$8)                
        add (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     17152:w               {I@2}
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     17168:w               {$3.src}
        sync.nop                             null                             {Compacted,$0.dst}
        send.slm (8|M0)          r7       r6      null:0  0x0            0x02403500           {A@2,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r13      r12     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    17024:w              
        add (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     0.0:f               {Compacted,$8.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$15.src}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@1,$4}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r17     r11:1   0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
L13720:
        join (8|M0)                          L13736                                
L13736:
        sync.allrd                           ($0,$2,$3,$4,$6,$8,$9,$11)                
(W)     send.slm (1|M0)          r2       r51     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
        sync.allrd                           ($12,$13)                
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r3.10<1>:ub   r51.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r52.0<1;1,0>:ud   r4.6<0;1,0>:ud  
(W)     mul (1|M0)               r5.0<1>:d     r51.6<0;1,0>:d    72:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    31:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r107.0<1;1,0>:d   3:w               {Compacted,$1.src}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.allrd                           ($5,$14)                
        add (8|M0)               r8.0<1>:d     r5.0<0;1,0>:d     acc0.0<1;1,0>:d  {I@3}
(W)     mov (1|M0)               r5.8<1>:uw    f0.1<0;1,0>:uw                  
(~f0.1) goto (8|M0)                          L14144                  L14144                
L13968:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r52.0<1;0>:d      1152:w               {I@4}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17024:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.src}
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r64.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14144:
        join (8|M0)                          L14160                                
L14160:
        or (8|M0)                r15.0<1>:d    r52.0<1;1,0>:d    1:w               {Compacted,$12.src}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r15.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r5.5<1>:uw    f1.1<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L14400                  L14400                
L14216:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r15.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17028:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($2,$13)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r63.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$14.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14400:
        join (8|M0)                          L14416                                
L14416:
        or (8|M0)                r14.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r14.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r5.4<1>:uw    f0.1<0;1,0>:uw                  
(~f0.1) goto (8|M0)                          L14656                  L14656                
L14472:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r14.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17032:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($1,$2,$13)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r62.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$5.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14656:
        join (8|M0)                          L14672                                
L14672:
        or (8|M0)                r13.0<1>:d    r52.0<1;1,0>:d    3:w               {Compacted,$15.src}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r5.3<1>:uw    f1.1<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L14912                  L14912                
L14728:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r13.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17036:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($1,$2,$7,$13)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r61.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14912:
        join (8|M0)                          L14928                                
L14928:
        sync.nop                             null                             {Compacted,$8.src}
        or (8|M0)                r12.0<1>:d    r52.0<1;1,0>:d    4:w               {Compacted,$0.src}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r5.2<1>:uw    f0.1<0;1,0>:uw                  
(~f0.1) goto (8|M0)                          L15176                  L15176                
L14992:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r12.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17040:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($1,$2,$7,$12,$13)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r60.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$14.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15176:
        join (8|M0)                          L15192                                
L15192:
        sync.allrd                           ($0,$4)                
        or (8|M0)                r11.0<1>:d    r52.0<1;1,0>:d    5:w               {Compacted,$15.src}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L15432                  L15432                
L15248:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r11.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17044:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($1,$2,$5,$7,$12,$13)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r59.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15432:
        join (8|M0)                          L15448                                
L15448:
        sync.nop                             null                             {Compacted,$11.src}
        or (8|M0)                r10.0<1>:d    r52.0<1;1,0>:d    6:w               {Compacted,$0.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r10.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L15680                  L15680                
L15496:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r10.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17048:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($1,$2,$5,$7,$12,$13,$14)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r58.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15680:
        join (8|M0)                          L15696                                
L15696:
        or (8|M0)                r9.0<1>:d     r52.0<1;1,0>:d    7:w               {Compacted,$6.src}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L15920                  L15920                
L15736:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r9.0<1;0>:d       1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17052:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$5,$7,$12,$13,$14)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r57.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15920:
        join (8|M0)                          L15936                                
L15936:
(W)     mov (1|M0)               r2.0<1>:d     32:w                              
(W)     mov (1|M0)               f1.1<1>:uw    r5.8<0;1,0>:uw                  
        sync.nop                             null                             {Compacted,$9.src}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r56.0<1;0>:ud     r81.4<0;0>:ud     r2.0<0>:ud       {I@2} // s0&s1|s2
        add (8|M0)               r8.0<1>:d     r5.0<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
(~f1.1) goto (8|M0)                          L16192                  L16192                
L16016:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r52.0<1;0>:d      1152:w               {I@3}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17024:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$5,$6,$7,$12,$13,$14)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r72.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16192:
        join (8|M0)                          L16208                                
L16208:
(W)     mov (1|M0)               f1.1<1>:uw    r5.5<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L16416                  L16416                
L16240:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r15.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17028:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$5,$6,$7,$11,$12,$13,$14)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r71.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16416:
        join (8|M0)                          L16432                                
L16432:
(W)     mov (1|M0)               f1.1<1>:uw    r5.4<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L16640                  L16640                
L16464:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r14.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17032:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$11,$12,$13,$14)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r70.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16640:
        join (8|M0)                          L16656                                
L16656:
(W)     mov (1|M0)               f1.1<1>:uw    r5.3<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L16864                  L16864                
L16688:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r13.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17036:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$10,$11,$12,$13,$14)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r69.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16864:
        join (8|M0)                          L16880                                
L16880:
(W)     mov (1|M0)               f1.1<1>:uw    r5.2<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L17088                  L17088                
L16912:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r12.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17040:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r68.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17088:
        join (8|M0)                          L17104                                
L17104:
(~f1.0) goto (8|M0)                          L17296                  L17296                
L17120:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r11.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17044:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r67.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17296:
        join (8|M0)                          L17312                                
L17312:
(~f0.1) goto (8|M0)                          L17496                  L17496                
L17328:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r10.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17048:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r66.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$8.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17496:
        join (8|M0)                          L17512                                
L17512:
(~f0.0) goto (8|M0)                          L17696                  L17696                
L17528:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r9.0<1;0>:d       1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17052:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r65.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17696:
        join (8|M0)                          L17712                                
L17712:
        or (8|M0)                r2.0<1>:d     r16.0<1;1,0>:d    64:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x48:uw              {I@1}
(~f1.1) goto (8|M0)                          L19456                  L19456                
L17752:
(W)     mov (1|M0)               r2.0<1>:d     64:w                              
(W)     mov (1|M0)               f1.1<1>:uw    r5.8<0;1,0>:uw                  
        bfn.0xFE (8|M0)          r3.0<1>:ud    r16.0<1;0>:ud     r2.0<0;0>:ud      r55.0<1>:ud      {I@2} // s0|s1|s2
        add (8|M0)               r8.0<1>:d     r5.0<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
(~f1.1) goto (8|M0)                          L17992                  L17992                
L17824:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r52.0<1;0>:d      1152:w               {I@3}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17024:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r102.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$12.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17992:
        join (8|M0)                          L19456                                
L18008:
(W)     mov (1|M0)               f1.1<1>:uw    r5.5<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L18208                  L18208                
L18040:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r15.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17028:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r101.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$14.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18208:
        join (8|M0)                          L19456                                
L18224:
(W)     mov (1|M0)               f1.1<1>:uw    r5.4<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L18424                  L18424                
L18256:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r14.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17032:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r100.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$6.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18424:
        join (8|M0)                          L19456                                
L18440:
(W)     mov (1|M0)               f1.1<1>:uw    r5.3<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L18640                  L18640                
L18472:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r13.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17036:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r77.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18640:
        join (8|M0)                          L19456                                
L18656:
(W)     mov (1|M0)               f1.1<1>:uw    r5.2<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L18856                  L18856                
L18688:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r12.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17040:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r76.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18856:
        join (8|M0)                          L19456                                
L18872:
(~f1.0) goto (8|M0)                          L19056                  L19056                
L18888:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r11.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17044:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r75.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19056:
        join (8|M0)                          L19456                                
L19072:
(~f0.1) goto (8|M0)                          L19256                  L19256                
L19088:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r10.0<1;0>:d      1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17048:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r74.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$8.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19256:
        join (8|M0)                          L19456                                
L19272:
(~f0.0) goto (8|M0)                          L19456                  L19456                
L19288:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r8.0<1;0>:d       r9.0<1;0>:d       1152:w              
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   17052:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        mul (8|M0)               r3.0<1>:f     r73.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        mov (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19456:
        join (8|M0)                          L19472                                
L19472:
(W)     mov (8|M0)               r127.0<1>:f   r51.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L19496:
(W)     mov (8|M0)              null<1>:ud    0x6D2B5F07:ud                             
(W)     mov (8|M0)              null<1>:ud    0x3498E662:ud                             
(W)     mov (8|M0)              null<1>:ud    0x0:ud                             
(W)     mov (8|M0)              null<1>:ud    0x1:ud                             
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
