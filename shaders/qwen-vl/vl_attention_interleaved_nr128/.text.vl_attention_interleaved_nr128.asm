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
(W)     mov (8|M0)               r46.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$1)                
        mov (8|M0)               r3.0<1>:d     r1.0<1;1,0>:uw                   {A@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x20:uw             
        shr (8|M0)               r2.0<1>:ud    r3.0<1;1,0>:ud    3:w               {I@2}
        shr (8|M0)               r9.0<1>:ud    r3.0<1;1,0>:ud    5:w              
(W)     shl (1|M0)               r5.4<1>:d     r46.1<0;1,0>:d    5:w               {$2.dst}
        and (8|M0)               r102.0<1>:d   r2.0<1;1,0>:d     3:w               {Compacted,I@3}
        shl (8|M0)               r122.0<1>:d   r9.0<1;1,0>:d     3:w               {Compacted,I@3}
        and (8|M0)               r64.0<1>:d    r3.0<1;1,0>:d     7:w               {Compacted}
(W)     mov (1|M0)               r5.5<1>:d     r102.0<0;1,0>:d                  {I@3}
        add (8|M0)               r2.0<1>:d     r5.4<0;1,0>:d     r122.0<1;1,0>:d  {Compacted,I@3}
(f0.1)  goto (8|M0)                          L616                  L616                
L456:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
(~f0.0) goto (8|M0)                          L616                  L848                
L488:
        shl (8|M0)               r6.0<1>:w     r1.0<1;1,0>:w     2:w              
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
        add (8|M0)               r6.0<1>:w     r6.0<1;1,0>:w     17152:w               {I@2}
        mov (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:uw                   {I@1}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,I@1}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L616                  L848                
L592:
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     128:w               {Compacted,$3.src}
        goto (8|M0)                          L616                  L776                
L616:
        join (8|M0)                          L776                                
L632:
        shl (8|M0)               r8.0<1>:w     r1.0<1;1,0>:w     2:w              
        sync.nop                             null                             {Compacted,$3.src}
        or (8|M0)                r6.0<1>:w     r8.0<1;1,0>:w     16896:w               {I@1}
        or (8|M0)                r8.0<1>:w     r8.0<1;1,0>:w     17152:w              
        mov (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:uw                   {I@2}
        mov (8|M0)               r6.0<1>:f     -inf:f                               {Compacted,I@1}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r7.0<1>:ud    r8.0<1;1,0>:uw                   {$4.src}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                r7.0<1>:d     r3.0<1;1,0>:d     128:w               {Compacted,$5.src}
L776:
        join (8|M0)                          L848                                
L792:
        sync.nop                             null                             {Compacted,$3.src}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@2}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     17152:w               {I@1}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
L848:
        join (8|M0)                          L864                                
L864:
        sync.allrd                           ($3,$6)                
(W)     send.slm (1|M0)          r6       r46     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$7.dst}
(W)     mov (1|M0)               r6.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r6.10<1>:ub   r46.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.6<0;1,0>:d     0:w              
(W)     mov (1|M0)               r5.4<1>:d     31:w                              
(~f1.1) goto (8|M0)                          L1320                  L1320                
L1016:
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r92.0<1>:ud   0x0:ud                             
        mov (8|M0)               r93.0<1>:ud   0x0:ud                             
        mov (8|M0)               r94.0<1>:ud   0x0:ud                             
        mov (8|M0)               r95.0<1>:ud   0x0:ud                             
        mov (8|M0)               r96.0<1>:ud   0x0:ud                             
        mov (8|M0)               r97.0<1>:ud   0x0:ud                             
        mov (8|M0)               r82.0<1>:ud   0x0:ud                             
        mov (8|M0)               r83.0<1>:ud   0x0:ud                             
        mov (8|M0)               r84.0<1>:ud   0x0:ud                             
        mov (8|M0)               r85.0<1>:ud   0x0:ud                             
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1320                  L14424                
L1320:
        join (8|M0)                          L14424                                
L1336:
        and (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     0xFFE0:uw             
        or (8|M0)                acc2.0<1>:d   r122.0<1;1,0>:d   r64.0<1;1,0>:d  
        shl (8|M0)               r47.0<1>:d    r9.0<1;1,0>:d     10:w               {Compacted}
        shl (8|M0)               r68.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r9.0<1>:d     acc2.0<1;1,0>:d   4:w              
        shl (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   9:w              
        shl (8|M0)               r10.0<1>:d    acc2.0<1;1,0>:d   5:w              
        or (8|M0)                acc2.0<1>:d   r7.0<1;1,0>:d     r102.0<1;1,0>:d  {I@7}
(W)     add (1|M0)               r5.7<1>:d     r4.6<0;1,0>:d     127:w              
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
(W)     shr (1|M0)               r5.6<1>:ud    r5.7<0;1,0>:ud    3:w               {I@2}
        add (8|M0)               r118.0<1>:d   r6.0<1;1,0>:d     16384:w               {I@2}
        add (8|M0)               r117.0<1>:d   r6.0<1;1,0>:d     16400:w              
        add (8|M0)               r116.0<1>:d   r6.0<1;1,0>:d     16416:w              
        add (8|M0)               r115.0<1>:d   r6.0<1;1,0>:d     16432:w              
        add (8|M0)               r114.0<1>:d   r6.0<1;1,0>:d     16448:w              
        add (8|M0)               r113.0<1>:d   r6.0<1;1,0>:d     16464:w              
        add (8|M0)               r112.0<1>:d   r6.0<1;1,0>:d     16480:w              
        add (8|M0)               r111.0<1>:d   r6.0<1;1,0>:d     16496:w              
        shl (8|M0)               r6.0<1>:d     r102.0<1;1,0>:d   7:w               {Compacted}
(W)     shr (1|M0)               r5.7<1>:ud    r5.7<0;1,0>:ud    4:w              
(W)     math.inv (1|M0)          r5.0<1>:f     r5.0<0;1,0>:f                    {$9}
        shl (8|M0)               r66.0<1>:d    r102.0<1;1,0>:d   3:w               {Compacted}
        shl (8|M0)               r48.0<1>:d    r64.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r65.0<1>:d    r122.0<1;1,0>:d   4:w               {Compacted}
(W)     and (1|M0)               r5.6<1>:d     r5.6<0;1,0>:d     536870896:d               {$9.dst}
        add (8|M0)               r99.0<1>:d    r6.0<1;1,0>:d     64:w               {Compacted,I@6}
(W)     and (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     67108856:d               {I@6}
        or (8|M0)                r101.0<1>:d   r6.0<1;1,0>:d     r8.0<1;1,0>:d    {Compacted}
        or (8|M0)                r69.0<1>:d    r10.0<1;1,0>:d    r66.0<1;1,0>:d   {Compacted,I@7}
        or (8|M0)                acc2.0<1>:d   r48.0<1;1,0>:d    r47.0<1;1,0>:d   {I@7}
        shl (8|M0)               r53.0<1>:d    r65.0<1;1,0>:d    7:w               {Compacted,I@7}
(W)     mul (1|M0)               acc0.0<1>:d   r46.6<0;1,0>:d    r5.12<0;1,0>:uw  {Compacted,I@7}
        or (8|M0)                r99.0<1>:d    r99.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@7}
        or (8|M0)                r6.0<1>:d     r66.0<1;1,0>:d    64:w               {Compacted}
        shl (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    2:w               {Compacted}
(W)     mach (1|M0)              r123.0<1>:d   r46.6<0;1,0>:d    r5.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r46.6<0;1,0>:d    r5.14<0;1,0>:uw  {I@7}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    0:w              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r102.0<1;1,0>:d   0:w               {Compacted}
(W)     shl (1|M0)               r4.2<1>:d     r4.7<0;1,0>:d     2:w              
        or (8|M0)                r61.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted}
        or (8|M0)                r60.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
        or (8|M0)                r59.0<1>:d    r2.0<1;1,0>:d     3:w               {Compacted}
        or (8|M0)                r58.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted}
        or (8|M0)                r57.0<1>:d    r2.0<1;1,0>:d     5:w               {Compacted}
        or (8|M0)                r56.0<1>:d    r2.0<1;1,0>:d     6:w               {Compacted}
        or (8|M0)                r55.0<1>:d    r2.0<1;1,0>:d     7:w               {Compacted}
(W)     or (1|M0)                r4.5<1>:d     r5.5<0;1,0>:d     8:w              
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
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
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.0<1>:d     0:w                              
        add (8|M0)               r121.0<1>:d   r7.0<1;1,0>:d     17024:w              
        add (8|M0)               r120.0<1>:d   r7.0<1;1,0>:d     17040:w              
        add (8|M0)               r67.0<1>:d    r7.0<1;1,0>:d     16896:w              
        add (8|M0)               r63.0<1>:d    r47.0<1;1,0>:d    128:w               {Compacted}
        add (8|M0)               r62.0<1>:d    r47.0<1;1,0>:d    256:w               {Compacted}
        add (8|M0)               r54.0<1>:d    r47.0<1;1,0>:d    384:w               {Compacted}
        add (8|M0)               r52.0<1>:d    r47.0<1;1,0>:d    640:w               {Compacted}
        add (8|M0)               r51.0<1>:d    r47.0<1;1,0>:d    768:w               {Compacted}
        add (8|M0)               r50.0<1>:d    r47.0<1;1,0>:d    896:w               {Compacted}
        add (8|M0)               r100.0<1>:d   r68.0<1;1,0>:d    16896:w              
        add (8|M0)               r110.0<1>:d   r9.0<1;1,0>:d     16384:w              
        or (8|M0)                r108.0<1>:d   r101.0<1;1,0>:d   16:w               {Compacted}
        or (8|M0)                r107.0<1>:d   r101.0<1;1,0>:d   32:w               {Compacted}
        or (8|M0)                r106.0<1>:d   r101.0<1;1,0>:d   48:w               {Compacted}
        add (8|M0)               r69.0<1>:d    r69.0<1;1,0>:d    17152:w              
        shl (8|M0)               r49.0<1>:d    acc2.0<1;1,0>:d   2:w              
        or (8|M0)                r105.0<1>:d   r99.0<1;1,0>:d    16:w               {Compacted}
        or (8|M0)                r104.0<1>:d   r99.0<1;1,0>:d    32:w               {Compacted}
        or (8|M0)                r103.0<1>:d   r99.0<1;1,0>:d    48:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x48:uw             
(W)     mul (1|M0)               r5.6<1>:f     r5.0<0;1,0>:f     1.442695e+00:f              
        add (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    16896:w              
(W)     mach (1|M0)              r98.0<1>:d    r46.6<0;1,0>:d    r5.7<0;1,0>:d   
(W)     or (1|M0)                r4.7<1>:d     r5.5<0;1,0>:d     4:w              
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    17024:w              
L2456:
        mov (8|M0)               r41.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r40.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r39.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r38.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    -inf:f                               {Compacted}
(W)     mov (1|M0)               r4.4<1>:d     0:w                              
L2560:
(W)     shl (1|M0)               r5.7<1>:d     r4.4<0;1,0>:d     5:w               {I@1}
        mov (8|M0)               r22.0<1>:ud   0x0:ud                             
        or (8|M0)                r33.0<1>:d    r5.7<0;1,0>:d     r66.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
(W)     or (1|M0)                r5.7<1>:d     r33.0<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@1}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
(W)     shr (1|M0)               r5.7<1>:ud    r5.7<0;1,0>:ud    3:w               {I@1}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.1<1>:d     0:w                              
(W)     add (1|M0)               r4.3<1>:d     r123.0<0;1,0>:d   r5.7<0;1,0>:d    {I@2}
L2712:
(W)     shl (1|M0)               r5.7<1>:d     r4.1<0;1,0>:d     8:w               {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        sync.allwr                           ($0,$2,$3,$11,$12,$13,$14,$15)                
(W)     mad (1|M0)               r30.0<1>:d    r5.7<0;0>:d       r4.3<0;0>:d       1280:w               {I@2}
(W)     shl (1|M0)               r5.7<1>:d     r4.1<0;1,0>:d     4:w              
        sync.allrd                           ($1,$4,$10)                
(W)     send.ugm (1|M0)          r14      r30     null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x80:uw              {$5.src}
        or (8|M0)                r42.0<1>:d    r5.7<0;1,0>:d     r48.0<1;1,0>:d   {Compacted,I@2}
(W)     send.ugm (1|M0)          r18      r30     null:0  a0.0        0x2240E500           {ExBSO,A@2,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r42.0<1;1,0>:ud   0x48:uw              {I@1}
        shl (8|M0)               r30.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted,$6.src}
        mad (8|M0)               r32.0<1>:d    r30.0<1;0>:d      r46.6<0;0>:d      288:w               {I@1}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    r4.6<0;1,0>:ud  
(f1.0)  goto (8|M0)                          L2976                  L2976                
L2936:
        mov (8|M0)               r30.0<1>:ud   0x0:ud                             
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L2976                  L3056                
L2976:
        join (8|M0)                          L3056                                
L2992:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$2,$3,$11,$12,$14,$15)                
        mad (8|M0)               r43.0<1>:d    r32.0<1;0>:d      r2.0<1;0>:d       13824:w               {I@7}
        send.ugm (8|M0)          r30      r43     null:0  a0.0        0x22201500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
L3056:
        join (8|M0)                          L4808                                
L3072:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r42.0<1;1,0>:ud   0x48:uw             
        sync.allrd                           ($0,$3,$11,$12,$14,$15)                
        mov (8|M0)               r43.0<2>:hf   r31.0<1;1,0>:f                   {$2.dst}
        mov (8|M0)               r6.1<2>:uw    r43.0<2;1,0>:uw                  {F@1}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r61.0<1;1,0>:ud   r4.6<0;1,0>:ud  
        mov (8|M0)               r6.0<2>:hf    r30.0<1;1,0>:f                   {I@2}
(f1.0)  goto (8|M0)                          L3224                  L3224                
L3184:
        mov (8|M0)               r30.0<1>:ud   0x0:ud                              {F@1}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L3224                  L3288                
L3224:
        join (8|M0)                          L3288                                
L3240:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        mad (8|M0)               r43.0<1>:d    r32.0<1;0>:d      r61.0<1;0>:d      13824:w              
        send.ugm (8|M0)          r30      r43     null:0  a0.0        0x22201500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
L3288:
        join (8|M0)                          L4808                                
L3304:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r42.0<1;1,0>:ud   0x48:uw             
        mov (8|M0)               r43.0<2>:hf   r31.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r43.1<2>:uw   r43.0<2;1,0>:uw                  {F@1}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r60.0<1;1,0>:ud   r4.6<0;1,0>:ud  
        mov (8|M0)               r43.0<2>:hf   r30.0<1;1,0>:f                   {I@2}
        mov (8|M0)               r7.0<1>:f     r43.0<1;1,0>:f                   {Compacted,F@1}
(f1.0)  goto (8|M0)                          L3448                  L3448                
L3408:
        mov (8|M0)               r30.0<1>:ud   0x0:ud                             
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L3448                  L3512                
L3448:
        join (8|M0)                          L3512                                
L3464:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        mad (8|M0)               r43.0<1>:d    r32.0<1;0>:d      r60.0<1;0>:d      13824:w               {F@2}
        send.ugm (8|M0)          r30      r43     null:0  a0.0        0x22201500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
L3512:
        join (8|M0)                          L4808                                
L3528:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r42.0<1;1,0>:ud   0x48:uw             
        mov (8|M0)               r43.0<2>:hf   r31.0<1;1,0>:f                   {$11.dst}
        mov (8|M0)               r43.1<2>:uw   r43.0<2;1,0>:uw                  {F@1}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r59.0<1;1,0>:ud   r4.6<0;1,0>:ud  
        mov (8|M0)               r43.0<2>:hf   r30.0<1;1,0>:f                   {I@2}
        mov (8|M0)               r8.0<1>:f     r43.0<1;1,0>:f                   {Compacted,F@1}
(f1.0)  goto (8|M0)                          L3672                  L3672                
L3632:
        mov (8|M0)               r30.0<1>:ud   0x0:ud                             
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L3672                  L3736                
L3672:
        join (8|M0)                          L3736                                
L3688:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        mad (8|M0)               r43.0<1>:d    r32.0<1;0>:d      r59.0<1;0>:d      13824:w               {F@2}
        send.ugm (8|M0)          r30      r43     null:0  a0.0        0x22201500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
L3736:
        join (8|M0)                          L4808                                
L3752:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r42.0<1;1,0>:ud   0x48:uw             
        mov (8|M0)               r43.0<2>:hf   r31.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r43.1<2>:uw   r43.0<2;1,0>:uw                  {F@1}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r58.0<1;1,0>:ud   r4.6<0;1,0>:ud  
        mov (8|M0)               r43.0<2>:hf   r30.0<1;1,0>:f                   {I@2}
        mov (8|M0)               r9.0<1>:f     r43.0<1;1,0>:f                   {Compacted,F@1}
(f1.0)  goto (8|M0)                          L3896                  L3896                
L3856:
        mov (8|M0)               r30.0<1>:ud   0x0:ud                             
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L3896                  L3960                
L3896:
        join (8|M0)                          L3960                                
L3912:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        mad (8|M0)               r43.0<1>:d    r32.0<1;0>:d      r58.0<1;0>:d      13824:w               {F@2}
        send.ugm (8|M0)          r30      r43     null:0  a0.0        0x22201500           {ExBSO,A@1,$14} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
L3960:
        join (8|M0)                          L4808                                
L3976:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r42.0<1;1,0>:ud   0x48:uw             
        mov (8|M0)               r43.0<2>:hf   r31.0<1;1,0>:f                   {$14.dst}
        mov (8|M0)               r43.1<2>:uw   r43.0<2;1,0>:uw                  {F@1}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r57.0<1;1,0>:ud   r4.6<0;1,0>:ud  
        mov (8|M0)               r43.0<2>:hf   r30.0<1;1,0>:f                   {I@2}
        mov (8|M0)               r10.0<1>:f    r43.0<1;1,0>:f                   {Compacted,F@1}
(f1.0)  goto (8|M0)                          L4120                  L4120                
L4080:
        mov (8|M0)               r30.0<1>:ud   0x0:ud                             
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L4120                  L4184                
L4120:
        join (8|M0)                          L4184                                
L4136:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        mad (8|M0)               r43.0<1>:d    r32.0<1;0>:d      r57.0<1;0>:d      13824:w               {F@2}
        send.ugm (8|M0)          r30      r43     null:0  a0.0        0x22201500           {ExBSO,A@1,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
L4184:
        join (8|M0)                          L4808                                
L4200:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r42.0<1;1,0>:ud   0x48:uw             
        mov (8|M0)               r43.0<2>:hf   r31.0<1;1,0>:f                   {$12.dst}
        mov (8|M0)               r43.1<2>:uw   r43.0<2;1,0>:uw                  {F@1}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r56.0<1;1,0>:ud   r4.6<0;1,0>:ud  
        mov (8|M0)               r43.0<2>:hf   r30.0<1;1,0>:f                   {I@2}
        mov (8|M0)               r11.0<1>:f    r43.0<1;1,0>:f                   {Compacted,F@1}
(f1.0)  goto (8|M0)                          L4344                  L4344                
L4304:
        mov (8|M0)               r30.0<1>:ud   0x0:ud                             
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L4344                  L4408                
L4344:
        join (8|M0)                          L4408                                
L4360:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        mad (8|M0)               r43.0<1>:d    r32.0<1;0>:d      r56.0<1;0>:d      13824:w               {F@2}
        send.ugm (8|M0)          r30      r43     null:0  a0.0        0x22201500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
L4408:
        join (8|M0)                          L4808                                
L4424:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r42.0<1;1,0>:ud   0x48:uw             
        mov (8|M0)               r43.0<2>:hf   r31.0<1;1,0>:f                   {$15.dst}
        mov (8|M0)               r43.1<2>:uw   r43.0<2;1,0>:uw                  {F@1}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r55.0<1;1,0>:ud   r4.6<0;1,0>:ud  
        mov (8|M0)               r43.0<2>:hf   r30.0<1;1,0>:f                   {I@2}
        mov (8|M0)               r12.0<1>:f    r43.0<1;1,0>:f                   {Compacted,F@1}
(f1.0)  goto (8|M0)                          L4568                  L4568                
L4528:
        mov (8|M0)               r30.0<1>:ud   0x0:ud                             
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L4568                  L4632                
L4568:
        join (8|M0)                          L4632                                
L4584:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        mad (8|M0)               r32.0<1>:d    r32.0<1;0>:d      r55.0<1;0>:d      13824:w              
        send.ugm (8|M0)          r30      r32     null:0  a0.0        0x22201500           {ExBSO,A@1,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
L4632:
        join (8|M0)                          L4808                                
L4648:
        mov (8|M0)               r32.0<2>:hf   r31.0<1;1,0>:f                   {$13.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.1<0;1,0>:ud    0x4:uw             
        mov (8|M0)               r32.1<2>:uw   r32.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r32.0<2>:hf   r30.0<1;1,0>:f                   {I@1}
        mov (8|M0)               r13.0<1>:d    r32.0<1;1,0>:d                   {F@1}
        sync.nop                             null                             {Compacted,I@1}
        sync.allwr                           ($5,$6)                
        dpas.8x8 (8|M0)          r22:f         r22:f             r14:hf            r6.0:hf          {$4}
(~f1.0) goto (8|M0)                          L4808                  L4808                
L4784:
(W)     add (1|M0)               r4.1<1>:d     r4.1<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L2712                                
L4808:
        join (8|M0)                          L5376                                
L4824:
        sync.nop                             null                             {Compacted,$4.src}
        bfn.0xFE (8|M0)          r14.0<1>:ud   r4.0<0;0>:ud      r33.0<1;0>:ud     r64.0<1>:ud      {$5.dst} // s0|s1|s2
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r14.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
        bfn.0xFE (8|M0)          r14.0<1>:ud   r33.0<1;0>:ud     r64.0<1;0>:ud     r47.0<1>:ud      // s0|s1|s2
        shl (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
(f1.0)  sel (8|M0)               r16.0<1>:f    r22.0<1;1,0>:f    -inf:f               {$4.dst}
        or (8|M0)                r14.0<1>:d    r15.0<1;1,0>:d    512:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          null     r15     r16:1   0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
        sel (8|M0)    (ge)f0.0   r34.0<1>:f    r34.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
(f1.0)  sel (8|M0)               r16.0<1>:f    r23.0<1;1,0>:f    -inf:f               {$7.src}
        send.slm (8|M0)          null     r14     r16:1   0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
        sel (8|M0)    (ge)f0.0   r35.0<1>:f    r35.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        or (8|M0)                r14.0<1>:d    r15.0<1;1,0>:d    1024:w               {Compacted,$9.src}
(f1.0)  sel (8|M0)               r16.0<1>:f    r24.0<1;1,0>:f    -inf:f              
        send.slm (8|M0)          null     r14     r16:1   0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
        sel (8|M0)    (ge)f0.0   r36.0<1>:f    r36.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        or (8|M0)                r14.0<1>:d    r15.0<1;1,0>:d    1536:w               {Compacted,$10.src}
(f1.0)  sel (8|M0)               r16.0<1>:f    r25.0<1;1,0>:f    -inf:f              
        send.slm (8|M0)          null     r14     r16:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        sel (8|M0)    (ge)f0.0   r37.0<1>:f    r37.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        or (8|M0)                r14.0<1>:d    r15.0<1;1,0>:d    2048:w               {$8.src}
(f1.0)  sel (8|M0)               r16.0<1>:f    r26.0<1;1,0>:f    -inf:f              
        send.slm (8|M0)          null     r14     r16:1   0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
        sel (8|M0)    (ge)f0.0   r38.0<1>:f    r38.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        or (8|M0)                r14.0<1>:d    r15.0<1;1,0>:d    2560:w               {$5.src}
(f1.0)  sel (8|M0)               r16.0<1>:f    r27.0<1;1,0>:f    -inf:f              
        send.slm (8|M0)          null     r14     r16:1   0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
        sel (8|M0)    (ge)f0.0   r39.0<1>:f    r39.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        or (8|M0)                r14.0<1>:d    r15.0<1;1,0>:d    3072:w               {$6.src}
(f1.0)  sel (8|M0)               r16.0<1>:f    r28.0<1;1,0>:f    -inf:f              
        send.slm (8|M0)          null     r14     r16:1   0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
        sel (8|M0)    (ge)f0.0   r40.0<1>:f    r40.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
(f1.0)  sel (8|M0)               r16.0<1>:f    r29.0<1;1,0>:f    -inf:f               {$2.src}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.4<0;1,0>:ud    0x3:uw              {F@1}
        or (8|M0)                r14.0<1>:d    r15.0<1;1,0>:d    3584:w              
        sel (8|M0)    (ge)f0.0   r41.0<1>:f    r41.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r14     r16:1   0x0            0x02000504           {$1} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L5376                  L5376                
L5344:
(W)     add (1|M0)               r4.4<1>:d     r4.4<0;1,0>:d     1:w              
(W)     jmpi                                 L2560                                
L5376:
        join (8|M0)                          L14424                                
L5392:
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (8|M0)               r15.0<1>:ud   0xFF800000:ud                              {$5.dst}
        mov (8|M0)               r15.0<1>:f    r34.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (4|M0)               r14.0<1>:ud   r15.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r14.0<1>:ud   r15.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r14.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r14.0<0;1,0>:f    r14.1<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L5552                  L5552                
L5528:
        mov (8|M0)               r14.0<1>:f    r5.7<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r118    r14:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
L5552:
        join (8|M0)                          L14424                                
L5568:
(W)     mov (8|M0)               r15.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r15.0<1>:f    r35.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (4|M0)               r14.0<1>:ud   r15.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r14.0<1>:ud   r15.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r14.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r14.0<0;1,0>:f    r14.1<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L5720                  L5720                
L5696:
        mov (8|M0)               r14.0<1>:f    r5.7<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r117    r14:1   0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
L5720:
        join (8|M0)                          L14424                                
L5736:
(W)     mov (8|M0)               r15.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r15.0<1>:f    r36.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (4|M0)               r14.0<1>:ud   r15.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r14.0<1>:ud   r15.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r14.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r14.0<0;1,0>:f    r14.1<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L5888                  L5888                
L5864:
        mov (8|M0)               r14.0<1>:f    r5.7<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r116    r14:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
L5888:
        join (8|M0)                          L14424                                
L5904:
(W)     mov (8|M0)               r15.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r15.0<1>:f    r37.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (4|M0)               r14.0<1>:ud   r15.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r14.0<1>:ud   r15.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r14.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r14.0<0;1,0>:f    r14.1<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L6056                  L6056                
L6032:
        mov (8|M0)               r14.0<1>:f    r5.7<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r115    r14:1   0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
L6056:
        join (8|M0)                          L14424                                
L6072:
(W)     mov (8|M0)               r15.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r15.0<1>:f    r38.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (4|M0)               r14.0<1>:ud   r15.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r14.0<1>:ud   r15.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r14.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r14.0<0;1,0>:f    r14.1<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L6224                  L6224                
L6200:
        mov (8|M0)               r14.0<1>:f    r5.7<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r114    r14:1   0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
L6224:
        join (8|M0)                          L14424                                
L6240:
(W)     mov (8|M0)               r15.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r15.0<1>:f    r39.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (4|M0)               r14.0<1>:ud   r15.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r14.0<1>:ud   r15.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r14.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r14.0<0;1,0>:f    r14.1<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L6392                  L6392                
L6368:
        mov (8|M0)               r14.0<1>:f    r5.7<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r113    r14:1   0x0            0x02000504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32.a32
L6392:
        join (8|M0)                          L14424                                
L6408:
(W)     mov (8|M0)               r15.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r15.0<1>:f    r40.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (4|M0)               r14.0<1>:ud   r15.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r14.0<1>:ud   r15.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r14.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r14.0<0;1,0>:f    r14.1<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L6560                  L6560                
L6536:
        mov (8|M0)               r14.0<1>:f    r5.7<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r112    r14:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L6560:
        join (8|M0)                          L14424                                
L6576:
(W)     mov (8|M0)               r15.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r15.0<1>:f    r41.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (4|M0)               r14.0<1>:ud   r15.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r14.0<1>:ud   r15.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r14.0<1>:f    r15.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r14.0<0;1,0>:f    r14.1<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L6728                  L6728                
L6704:
        mov (8|M0)               r14.0<1>:f    r5.7<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r111    r14:1   0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
L6728:
        join (8|M0)                          L14424                                
L6744:
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r14      r46     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r14.0<1;1,0>:ud                  {$13.dst}
(W)     mov (1|M0)               r14.2<1>:f    0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r14.10<1>:ub  r46.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@1,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L7048                  L7048                
L6856:
        sync.nop                             null                             {Compacted,$6.dst}
        send.slm (8|M0)          r18      r100    null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.src}
        send.slm (8|M0)          r14      r110    null:0  0x0            0x02403500           {$5} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w              
        sync.nop                             null                             {Compacted,$5.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r18.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$8.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        sel (8|M0)    (ge)f0.0   r15.0<1>:f    acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r18.0<1;1,0>:f    -r15.0<1;1,0>:f  {Compacted,F@1}
        mul (8|M0)               r18.0<1>:f    r5.6<0;1,0>:f     acc0.0<1;1,0>:f 
        math.exp (8|M0)          r14.0<1>:f    r18.0<1;1,0>:f                   {@1,$6}
(f1.0)  mov (8|M0)               r14.0<1>:f    0.0:f                               {$6.dst}
        send.slm (8|M0)          null     r68     r14:1   0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r100    r15:1   0x0            0x02000504           {$1} // wr:1+1, rd:0; store.slm.d32.a32
L7048:
        join (8|M0)                          L14424                                
L7064:
        sync.allrd                           ($2,$4)                
(W)     send.slm (1|M0)          r14      r46     null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r14.0<1;1,0>:ud                  {$10.dst}
(W)     mov (1|M0)               r14.2<1>:f    0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r14.10<1>:ub  r46.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@1,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r5.7<1>:d     0:w                              
L7184:
(W)     shl (1|M0)               r98.1<1>:d    r5.7<0;1,0>:d     5:w               {I@1}
        sync.nop                             null                             {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$9.src}
        bfn.0xEA (8|M0)          r18.0<1>:ud   r98.1<0;0>:ud     r3.0<1;0>:ud      r5.4<0>:ud       {I@1} // s0|s1&s2
        sync.allrd                           ($3,$7)                
        or (8|M0)                r14.0<1>:d    r4.0<0;1,0>:d     r18.0<1;1,0>:d   {Compacted,I@1}
        or (8|M0)                r20.0<1>:d    r47.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r14.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@2}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@2}
(f1.0)  goto (8|M0)                          L7656                  L7656                
L7304:
        or (8|M0)                acc0.0<1>:d   r63.0<1;1,0>:d    r18.0<1;1,0>:d  
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted,I@4}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w               {$1.src}
        send.slm (8|M0)          null     r20     r14:1   0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r15     r14:1   0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r62.0<1;1,0>:d    r18.0<1;1,0>:d  
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted,$6.src}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w               {$11.src}
        send.slm (8|M0)          null     r15     r14:1   0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r54.0<1;1,0>:d    r18.0<1;1,0>:d  
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w               {$0.src}
        send.slm (8|M0)          null     r15     r14:1   0x0            0x02000504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r53.0<1;1,0>:d    r18.0<1;1,0>:d  
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w               {$14.src}
        send.slm (8|M0)          null     r15     r14:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r52.0<1;1,0>:d    r18.0<1;1,0>:d  
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w               {$12.src}
        send.slm (8|M0)          null     r15     r14:1   0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r51.0<1;1,0>:d    r18.0<1;1,0>:d  
        or (8|M0)                r18.0<1>:d    r50.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w               {$15.src}
        shl (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted,I@2}
        send.slm (8|M0)          null     r15     r14:1   0x0            0x02000504           {A@2,$3} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L7656                  L8656                
L7656:
        join (8|M0)                          L8656                                
L7672:
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          r19      r20     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r67     null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                acc0.0<1>:d   r54.0<1;1,0>:d    r18.0<1;1,0>:d   {I@3}
        sync.nop                             null                             {Compacted,$3.src}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w               {$1.src}
        sync.allwr                           ($4,$13)                
        add (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    -r22.0<1;1,0>:f  {Compacted,A@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r14.0<1>:f    r19.0<1;1,0>:f                   {@1,$6}
        send.slm (8|M0)          null     r20     r14:1   0x0            0x02000504           {$6} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r63.0<1;1,0>:d    r18.0<1;1,0>:d  
        or (8|M0)                acc2.0<1>:d   r62.0<1;1,0>:d    r18.0<1;1,0>:d  
        shl (8|M0)               r19.0<1>:d    acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r20.0<1>:d    acc2.0<1;1,0>:d   2:w               {$6.src}
        send.slm (8|M0)          r14      r19     null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    -r23.0<1;1,0>:f  {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@1,$5}
        send.slm (8|M0)          null     r19     r14:1   0x0            0x02000504           {$5} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r21      r20     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    -r24.0<1;1,0>:f  {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$5.src}
        math.exp (8|M0)          r14.0<1>:f    r21.0<1;1,0>:f                   {@1,$1}
        send.slm (8|M0)          null     r20     r14:1   0x0            0x02000504           {$1} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r53.0<1;1,0>:d    r18.0<1;1,0>:d  
        shl (8|M0)               r20.0<1>:d    acc0.0<1;1,0>:d   2:w               {$1.src}
        send.slm (8|M0)          r16      r15     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -r25.0<1;1,0>:f  {Compacted,A@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r14.0<1>:f    r16.0<1;1,0>:f                   {@1,$7}
        send.slm (8|M0)          null     r15     r14:1   0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          r19      r20     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r26      r65     null:0  0x0            0x02403500           {$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    -r26.0<1;1,0>:f  {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$7.src}
        math.exp (8|M0)          r14.0<1>:f    r19.0<1;1,0>:f                   {@1,$6}
        send.slm (8|M0)          null     r20     r14:1   0x0            0x02000504           {$6} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r52.0<1;1,0>:d    r18.0<1;1,0>:d  
        or (8|M0)                acc2.0<1>:d   r51.0<1;1,0>:d    r18.0<1;1,0>:d  
        shl (8|M0)               r19.0<1>:d    acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r20.0<1>:d    acc2.0<1;1,0>:d   2:w               {$6.src}
        send.slm (8|M0)          r14      r19     null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    -r27.0<1;1,0>:f  {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@1,$3}
        send.slm (8|M0)          null     r19     r14:1   0x0            0x02000504           {$3} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r50.0<1;1,0>:d    r18.0<1;1,0>:d  
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,I@3}
        send.slm (8|M0)          r15      r20     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    -r28.0<1;1,0>:f  {Compacted,A@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$3.src}
        math.exp (8|M0)          r14.0<1>:f    r15.0<1;1,0>:f                   {@1,$13}
        send.slm (8|M0)          null     r20     r14:1   0x0            0x02000504           {$13} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          r16      r18     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -r29.0<1;1,0>:f  {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$13.src}
        math.exp (8|M0)          r20.0<1>:f    r16.0<1;1,0>:f                   {@1,$5}
L8656:
        join (8|M0)                          L8760                                
L8672:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.7<0;1,0>:ud    0x3:uw             
        sync.nop                             null                             {Compacted,$5.dst}
        send.slm (8|M0)          null     r18     r20:1   0x0            0x02000504           {$9} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L8760                  L8760                
L8728:
(W)     add (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     1:w              
(W)     jmpi                                 L7184                                
L8760:
        join (8|M0)                          L14424                                
L8776:
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r14      r46     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r14.0<1;1,0>:ud                  {$6.dst}
(W)     mov (1|M0)               r14.2<1>:ud   0x0:ud                             
(W)     mov (2|M0)               r14.10<1>:ub  r46.11<0;1,0>:ub                
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@1,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        sync.allrd                           ($5,$6)                
        send.slm (8|M0)          r14      r101    null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$4.dst}
        send.slm (8|M0)          r22      r108    null:0  0x0            0x02403500           {$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r107    null:0  0x0            0x02403500           {$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r21      r68     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r18      r69     null:0  0x0            0x02201500           {$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        add (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    0.0:f               {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r14      r106    null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r22      r99     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r26      r105    null:0  0x0            0x02403500           {A@1,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               acc2.0<1>:f   r22.0<1;1,0>:f    0.0:f               {Compacted,$7.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f  {$5.dst}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted,$0.dst}
        send.slm (8|M0)          r14      r104    null:0  0x0            0x02403500           {A@4,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r22      r103    null:0  0x0            0x02403500           {A@4,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        send.slm (8|M0)          null     r69     r20:2   0x0            0x02001504           {A@1,$4} // wr:1+2, rd:0; store.slm.d32x2.a32
(W)     send.slm (1|M0)          r15      r46     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r14.2<1>:ud   0x0:ud                             
(W)     mov (2|M0)               r14.10<1>:ub  r46.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r15.0<1;1,0>:ud                  {$13.dst}
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r5.7<1>:d     0:w                              
L9512:
(W)     shl (1|M0)               r98.1<1>:d    r5.7<0;1,0>:d     5:w               {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.7<0;1,0>:ud    0x3:uw             
        sync.nop                             null                             {Compacted,$5.src}
        bfn.0xEA (8|M0)          r15.0<1>:ud   r98.1<0;0>:ud     r3.0<1;0>:ud      r5.4<0>:ud       {I@2} // s0|s1&s2
        or (8|M0)                acc0.0<1>:d   r47.0<1;1,0>:d    r15.0<1;1,0>:d   {I@1}
        or (8|M0)                acc2.0<1>:d   r63.0<1;1,0>:d    r15.0<1;1,0>:d  
        shl (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$6.src}
        send.slm (8|M0)          r14      r16     null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r62.0<1;1,0>:d    r15.0<1;1,0>:d  
        shl (8|M0)               r17.0<1>:d    acc0.0<1;1,0>:d   2:w               {$8.src}
        mov (8|M0)               r14.0<1>:hf   r14.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r14.0<1>:f    r14.0<1;1,0>:hf                  {F@1}
        send.slm (8|M0)          null     r16     r14:1   0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          r16      r18     null:0  0x0            0x02100500           {A@3,$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r14.0<1>:hf   r16.0<1;1,0>:f                   {$11.src}
        or (8|M0)                acc0.0<1>:d   r54.0<1;1,0>:d    r15.0<1;1,0>:d  
        mov (8|M0)               r14.0<1>:f    r14.0<1;1,0>:hf                  {F@1}
        shl (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          null     r18     r14:1   0x0            0x02000504           {$12} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
        send.slm (8|M0)          r18      r17     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.dst}
        mov (8|M0)               r14.0<1>:hf   r18.0<1;1,0>:f                   {$12.src}
        mov (8|M0)               r14.0<1>:f    r14.0<1;1,0>:hf                  {F@1}
        send.slm (8|M0)          null     r17     r14:1   0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r52.0<1;1,0>:d    r15.0<1;1,0>:d  
        shl (8|M0)               r17.0<1>:d    acc0.0<1;1,0>:d   2:w               {$1.src}
        send.slm (8|M0)          r14      r16     null:0  0x0            0x02100500           {A@3,$10} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r14.0<1>:hf   r14.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r14.0<1>:f    r14.0<1;1,0>:hf                  {F@1}
        send.slm (8|M0)          null     r16     r14:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r53.0<1;1,0>:d    r15.0<1;1,0>:d  
        shl (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   2:w               {$7.src}
        send.slm (8|M0)          r19      r16     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r14.0<1>:hf   r19.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r14.0<1>:f    r14.0<1;1,0>:hf                  {F@1}
        send.slm (8|M0)          null     r16     r14:1   0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                acc0.0<1>:d   r51.0<1;1,0>:d    r15.0<1;1,0>:d  
        or (8|M0)                acc2.0<1>:d   r50.0<1;1,0>:d    r15.0<1;1,0>:d  
        shl (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   2:w               {$15.src}
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w              
        send.slm (8|M0)          r18      r17     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r14.0<1>:hf   r18.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r14.0<1>:f    r14.0<1;1,0>:hf                  {F@1}
        send.slm (8|M0)          null     r17     r14:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r14      r16     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r14.0<1>:hf   r14.0<1;1,0>:f                   {$4.dst}
        mov (8|M0)               r14.0<1>:f    r14.0<1;1,0>:hf                  {F@1}
        send.slm (8|M0)          null     r16     r14:1   0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r16      r15     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r14.0<1>:hf   r16.0<1;1,0>:f                   {$13.src}
        mov (8|M0)               r14.0<1>:f    r14.0<1;1,0>:hf                  {F@1}
        send.slm (8|M0)          null     r15     r14:1   0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L10448                  L10448                
L10416:
(W)     add (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     1:w              
(W)     jmpi                                 L9512                                
L10448:
        join (8|M0)                          L14424                                
L10464:
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r14      r46     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r14.0<1;1,0>:ud                  {$6.dst}
(W)     mov (1|M0)               r14.2<1>:ud   0x0:ud                             
(W)     mov (2|M0)               r14.10<1>:ub  r46.11<0;1,0>:ub                
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@1,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        sync.allrd                           ($0,$2,$3,$11,$12,$14,$15)                
        send.slm (8|M0)          r42      r121    null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r38      r120    null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     shr (1|M0)               r4.1<1>:ud    r4.0<0;1,0>:ud    4:w              
(W)     mov (1|M0)               r4.3<1>:d     0:w                              
        mov (8|M0)               r22.0<1>:ud   0x0:ud                             
        mov (8|M0)               r23.0<1>:ud   0x0:ud                             
        mov (8|M0)               r24.0<1>:ud   0x0:ud                             
        mov (8|M0)               r25.0<1>:ud   0x0:ud                             
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mul (8|M0)               r70.0<1>:f    r70.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r71.0<1>:f    r71.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r72.0<1>:f    r72.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r73.0<1>:f    r73.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
L10808:
(W)     or (1|M0)                r5.7<1>:d     r4.1<0;1,0>:d     r4.3<0;1,0>:d    {I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.7<1>:d     r98.0<0;1,0>:d    r5.7<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r4.4<1>:d     r4.3<0;1,0>:d     6:w              
(W)     mad (1|M0)               r5.7<1>:d     r5.5<0;0>:d       r5.7<0;0>:d       9:w               {I@2}
        or (8|M0)                r109.0<1>:d   r4.4<0;1,0>:d     r49.0<1;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     8:w               {I@2}
        add (8|M0)               r119.0<1>:d   r109.0<1;1,0>:d   1536:w               {Compacted,I@2}
        sync.allwr                           ($0,$2,$3,$11,$12,$13,$14,$15)                
(W)     add (1|M0)               r30.0<1>:d    r4.2<0;1,0>:d     r5.7<0;1,0>:d    {I@2}
        send.slm (8|M0)          r76      r109    null:0  0x0            0x02201500           {$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.allrd                           ($6,$8)                
(W)     send.ugm (1|M0)          r14      r30     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x80:uw              {$2.src}
        send.slm (8|M0)          r126     r119    null:0  0x0            0x02201500           {$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.ugm (1|M0)          r18      r30     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add (8|M0)               r30.0<1>:d    r109.0<1;1,0>:d   512:w               {Compacted,$10.src}
        add (8|M0)               r119.0<1>:d   r109.0<1;1,0>:d   2560:w               {$1.src}
        send.slm (8|M0)          r74      r30     null:0  0x0            0x02201500           {A@2,$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r30.0<2>:hf   r76.0<1;1,0>:f                   {$12.dst}
        mov (8|M0)               r76.0<2>:hf   r77.0<1;1,0>:f                  
        mov (8|M0)               r33.0<2>:hf   r126.0<1;1,0>:f                  {$1.dst}
        mov (8|M0)               r30.1<2>:uw   r76.0<2;1,0>:uw                  {F@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.3<0;1,0>:ud    0x7:uw             
        mov (8|M0)               r31.0<2>:hf   r74.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r74.0<2>:hf   r75.0<1;1,0>:f                  
        mov (8|M0)               r31.1<2>:uw   r74.0<2;1,0>:uw                  {F@1}
        add (8|M0)               r74.0<1>:d    r109.0<1;1,0>:d   1024:w               {Compacted}
        send.slm (8|M0)          r124     r74     null:0  0x0            0x02201500           {A@1,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        mov (8|M0)               r74.0<2>:hf   r127.0<1;1,0>:f                  {$0.src}
        mov (8|M0)               r33.1<2>:uw   r74.0<2;1,0>:uw                  {F@1}
        add (8|M0)               r74.0<1>:d    r109.0<1;1,0>:d   2048:w              
        mov (8|M0)               r76.0<2>:hf   r125.0<1;1,0>:f                  {$0.dst}
        mov (8|M0)               r32.0<2>:hf   r124.0<1;1,0>:f                 
        mov (8|M0)               r32.1<2>:uw   r76.0<2;1,0>:uw                  {A@1}
        send.slm (8|M0)          r76      r74     null:0  0x0            0x02201500           {A@1,$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r74      r119    null:0  0x0            0x02201500           {$15} // wr:1+0, rd:2; load.slm.d32x2.a32
        mov (8|M0)               r34.0<2>:hf   r76.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               r35.0<2>:hf   r74.0<1;1,0>:f                   {$15.dst}
        mov (8|M0)               r74.0<2>:hf   r75.0<1;1,0>:f                  
        mov (8|M0)               r76.0<2>:hf   r77.0<1;1,0>:f                  
        mov (8|M0)               r35.1<2>:uw   r74.0<2;1,0>:uw                  {F@2}
        add (8|M0)               r74.0<1>:d    r109.0<1;1,0>:d   3072:w              
        add (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   3584:w              
        send.slm (8|M0)          r124     r74     null:0  0x0            0x02201500           {A@2,$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r126     r109    null:0  0x0            0x02201500           {A@1,$3} // wr:1+0, rd:2; load.slm.d32x2.a32
        mov (8|M0)               r34.1<2>:uw   r76.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r76.0<2>:hf   r125.0<1;1,0>:f                  {I@1}
        mov (8|M0)               r74.0<2>:hf   r127.0<1;1,0>:f                  {$3.dst}
        mov (8|M0)               r36.0<2>:hf   r124.0<1;1,0>:f                 
        mov (8|M0)               r37.0<2>:hf   r126.0<1;1,0>:f                 
        mov (8|M0)               r36.1<2>:uw   r76.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r37.1<2>:uw   r74.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($2,$10)                
        dpas.8x8 (8|M0)          r22:f         r22:f             r14:hf            r30.0:hf         {$14}
(~f1.0) goto (8|M0)                          L11728                  L11728                
L11704:
(W)     add (1|M0)               r4.3<1>:d     r4.3<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L10808                                
L11728:
        join (8|M0)                          L14424                                
L11744:
        add (8|M0)               r70.0<1>:f    r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$14.dst}
        add (8|M0)               r71.0<1>:f    r71.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               r72.0<1>:f    r72.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r73.0<1>:f    r73.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        add (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r4.3<1>:d     0:w                              
        mov (8|M0)               r22.0<1>:ud   0x0:ud                             
        mov (8|M0)               r23.0<1>:ud   0x0:ud                             
        mov (8|M0)               r24.0<1>:ud   0x0:ud                             
        mov (8|M0)               r25.0<1>:ud   0x0:ud                             
        mov (8|M0)               r26.0<1>:ud   0x0:ud                             
        mov (8|M0)               r27.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r28.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r29.0<1>:ud   0x0:ud                              {F@7}
L12016:
(W)     or (1|M0)                r5.7<1>:d     r4.1<0;1,0>:d     r4.3<0;1,0>:d    {I@7}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.7<1>:d     r98.0<0;1,0>:d    r5.7<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r4.4<1>:d     r4.3<0;1,0>:d     6:w              
(W)     mad (1|M0)               r5.7<1>:d     r4.7<0;0>:d       r5.7<0;0>:d       9:w               {I@2}
        or (8|M0)                r109.0<1>:d   r4.4<0;1,0>:d     r49.0<1;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     8:w               {I@2}
        add (8|M0)               r119.0<1>:d   r109.0<1;1,0>:d   1536:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r30.0<1>:d    r4.2<0;1,0>:d     r5.7<0;1,0>:d    {I@2}
        send.slm (8|M0)          r76      r109    null:0  0x0            0x02201500           {$8} // wr:1+0, rd:2; load.slm.d32x2.a32
(W)     send.ugm (1|M0)          r14      r30     null:0  a0.0        0x2240E500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x80:uw              {$4.src}
        send.slm (8|M0)          r126     r119    null:0  0x0            0x02201500           {$13} // wr:1+0, rd:2; load.slm.d32x2.a32
(W)     send.ugm (1|M0)          r18      r30     null:0  a0.0        0x2240E500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add (8|M0)               r30.0<1>:d    r109.0<1;1,0>:d   512:w               {Compacted,$5.src}
        add (8|M0)               r119.0<1>:d   r109.0<1;1,0>:d   2560:w               {$13.src}
        send.slm (8|M0)          r74      r30     null:0  0x0            0x02201500           {A@2,$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r30.0<2>:hf   r76.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r76.0<2>:hf   r77.0<1;1,0>:f                  
        mov (8|M0)               r33.0<2>:hf   r126.0<1;1,0>:f                  {$13.dst}
        mov (8|M0)               r30.1<2>:uw   r76.0<2;1,0>:uw                  {F@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.3<0;1,0>:ud    0x7:uw             
        mov (8|M0)               r31.0<2>:hf   r74.0<1;1,0>:f                   {$12.dst}
        mov (8|M0)               r74.0<2>:hf   r75.0<1;1,0>:f                  
        mov (8|M0)               r31.1<2>:uw   r74.0<2;1,0>:uw                  {F@1}
        add (8|M0)               r74.0<1>:d    r109.0<1;1,0>:d   1024:w               {Compacted}
        send.slm (8|M0)          r124     r74     null:0  0x0            0x02201500           {A@1,$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        mov (8|M0)               r74.0<2>:hf   r127.0<1;1,0>:f                  {$2.src}
        mov (8|M0)               r33.1<2>:uw   r74.0<2;1,0>:uw                  {F@1}
        add (8|M0)               r74.0<1>:d    r109.0<1;1,0>:d   2048:w              
        mov (8|M0)               r76.0<2>:hf   r125.0<1;1,0>:f                  {$2.dst}
        mov (8|M0)               r32.0<2>:hf   r124.0<1;1,0>:f                 
        mov (8|M0)               r32.1<2>:uw   r76.0<2;1,0>:uw                  {A@1}
        send.slm (8|M0)          r76      r74     null:0  0x0            0x02201500           {A@1,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r74      r119    null:0  0x0            0x02201500           {$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        mov (8|M0)               r34.0<2>:hf   r76.0<1;1,0>:f                   {$1.dst}
        mov (8|M0)               r35.0<2>:hf   r74.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r74.0<2>:hf   r75.0<1;1,0>:f                  
        mov (8|M0)               r76.0<2>:hf   r77.0<1;1,0>:f                  
        mov (8|M0)               r35.1<2>:uw   r74.0<2;1,0>:uw                  {F@2}
        add (8|M0)               r74.0<1>:d    r109.0<1;1,0>:d   3072:w              
        add (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   3584:w              
        send.slm (8|M0)          r124     r74     null:0  0x0            0x02201500           {A@2,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r126     r109    null:0  0x0            0x02201500           {A@1,$15} // wr:1+0, rd:2; load.slm.d32x2.a32
        mov (8|M0)               r34.1<2>:uw   r76.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r76.0<2>:hf   r125.0<1;1,0>:f                  {I@1}
        mov (8|M0)               r74.0<2>:hf   r127.0<1;1,0>:f                  {$15.dst}
        mov (8|M0)               r36.0<2>:hf   r124.0<1;1,0>:f                 
        mov (8|M0)               r37.0<2>:hf   r126.0<1;1,0>:f                 
        mov (8|M0)               r36.1<2>:uw   r76.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r37.1<2>:uw   r74.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($4,$5)                
        dpas.8x8 (8|M0)          r22:f         r22:f             r14:hf            r30.0:hf         {$6}
(~f1.0) goto (8|M0)                          L12904                  L12904                
L12880:
(W)     add (1|M0)               r4.3<1>:d     r4.3<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L12016                                
L12904:
        join (8|M0)                          L14424                                
L12920:
        add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$6.dst}
        add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        add (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r76.0<1>:f    r90.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r75.0<1>:f    r91.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r74.0<1>:f    r92.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r45.0<1>:f    r93.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r77.0<1>:f    r97.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r42.0<1>:f    r96.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r43.0<1>:f    r95.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r44.0<1>:f    r94.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
(f1.1)  goto (8|M0)                          L13176                  L13176                
L13064:
        mov (8|M0)               r22.0<1>:ud   0x0:ud                             
        mov (8|M0)               r23.0<1>:ud   0x0:ud                             
        mov (8|M0)               r24.0<1>:ud   0x0:ud                             
        mov (8|M0)               r25.0<1>:ud   0x0:ud                             
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L13176                  L14208                
L13176:
        join (8|M0)                          L14208                                
L13192:
(W)     mov (1|M0)               r4.3<1>:d     0:w                              
        mov (8|M0)               r22.0<1>:ud   0x0:ud                             
        mov (8|M0)               r23.0<1>:ud   0x0:ud                             
        mov (8|M0)               r24.0<1>:ud   0x0:ud                             
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
L13296:
(W)     or (1|M0)                r5.7<1>:d     r4.1<0;1,0>:d     r4.3<0;1,0>:d    {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.7<1>:d     r98.0<0;1,0>:d    r5.7<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.3<0;1,0>:ud    0x7:uw             
(W)     mad (1|M0)               r5.7<1>:d     r4.5<0;0>:d       r5.7<0;0>:d       9:w               {I@2}
(W)     shl (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     8:w               {I@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r30.0<1>:d    r4.2<0;1,0>:d     r5.7<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r5.7<1>:d     r4.3<0;1,0>:d     6:w              
(W)     send.ugm (1|M0)          r14      r30     null:0  a0.0        0x2240E500           {ExBSO,A@2,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x80:uw              {$14.src}
        or (8|M0)                r90.0<1>:d    r5.7<0;1,0>:d     r49.0<1;1,0>:d   {Compacted,I@2}
(W)     send.ugm (1|M0)          r18      r30     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r30.0<1>:d    r90.0<1;1,0>:d    512:w               {Compacted,I@1}
        add (8|M0)               r91.0<1>:d    r90.0<1;1,0>:d    1536:w               {Compacted}
        send.slm (8|M0)          r38      r30     null:0  0x0            0x02201500           {A@2,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r40      r90     null:0  0x0            0x02201500           {$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r126     r91     null:0  0x0            0x02201500           {A@1,$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        add (8|M0)               r91.0<1>:d    r90.0<1;1,0>:d    2560:w               {$4.src}
        mov (8|M0)               r31.0<2>:hf   r38.0<1;1,0>:f                   {$11.dst}
        mov (8|M0)               r38.0<2>:hf   r39.0<1;1,0>:f                  
        mov (8|M0)               r30.0<2>:hf   r40.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r31.1<2>:uw   r38.0<2;1,0>:uw                  {F@2}
        add (8|M0)               r38.0<1>:d    r90.0<1;1,0>:d    1024:w               {Compacted}
        mov (8|M0)               r40.0<2>:hf   r41.0<1;1,0>:f                  
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r124     r38     null:0  0x0            0x02201500           {$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r38.0<2>:hf   r127.0<1;1,0>:f                  {$4.dst}
        mov (8|M0)               r33.0<2>:hf   r126.0<1;1,0>:f                 
        mov (8|M0)               r30.1<2>:uw   r40.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r33.1<2>:uw   r38.0<2;1,0>:uw                  {A@1}
        add (8|M0)               r38.0<1>:d    r90.0<1;1,0>:d    2048:w              
        sync.nop                             null                             {Compacted,$13.dst}
        mov (8|M0)               r40.0<2>:hf   r125.0<1;1,0>:f                  {I@3}
        mov (8|M0)               r32.0<2>:hf   r124.0<1;1,0>:f                 
        mov (8|M0)               r32.1<2>:uw   r40.0<2;1,0>:uw                  {A@1}
        send.slm (8|M0)          r40      r38     null:0  0x0            0x02201500           {A@1,$5} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r38      r91     null:0  0x0            0x02201500           {$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        mov (8|M0)               r34.0<2>:hf   r40.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               r35.0<2>:hf   r38.0<1;1,0>:f                   {$12.dst}
        mov (8|M0)               r38.0<2>:hf   r39.0<1;1,0>:f                  
        mov (8|M0)               r40.0<2>:hf   r41.0<1;1,0>:f                  
        mov (8|M0)               r35.1<2>:uw   r38.0<2;1,0>:uw                  {F@2}
        add (8|M0)               r38.0<1>:d    r90.0<1;1,0>:d    3072:w              
        add (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    3584:w              
        send.slm (8|M0)          r124     r38     null:0  0x0            0x02201500           {A@2,$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r126     r90     null:0  0x0            0x02201500           {A@1,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        mov (8|M0)               r34.1<2>:uw   r40.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$2.dst}
        mov (8|M0)               r40.0<2>:hf   r125.0<1;1,0>:f                  {I@1}
        mov (8|M0)               r38.0<2>:hf   r127.0<1;1,0>:f                  {$1.dst}
        mov (8|M0)               r36.0<2>:hf   r124.0<1;1,0>:f                 
        mov (8|M0)               r37.0<2>:hf   r126.0<1;1,0>:f                 
        mov (8|M0)               r36.1<2>:uw   r40.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r37.1<2>:uw   r38.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($9,$14)                
        dpas.8x8 (8|M0)          r22:f         r22:f             r14:hf            r30.0:hf         {$3}
(~f1.0) goto (8|M0)                          L14208                  L14208                
L14184:
(W)     add (1|M0)               r4.3<1>:d     r4.3<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L13296                                
L14208:
        join (8|M0)                          L14424                                
L14224:
        add (8|M0)               r90.0<1>:f    r76.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r91.0<1>:f    r75.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               r92.0<1>:f    r74.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r93.0<1>:f    r45.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r94.0<1>:f    r44.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               r95.0<1>:f    r43.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               r96.0<1>:f    r42.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        add (8|M0)               r97.0<1>:f    r77.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
(W)     send.slm (1|M0)          r14      r46     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r14.0<1;1,0>:ud                  {$7.dst}
(W)     mov (1|M0)               r14.2<1>:ud   0x0:ud                             
(W)     mov (2|M0)               r14.10<1>:ub  r46.11<0;1,0>:ub                
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@1,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r4.0<1>:d     r4.0<0;1,0>:d     128:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(f1.0)  goto.b (8|M0)                        L14424                  L2456                
L14424:
        join (8|M0)                          L14440                                
L14440:
        cmp (8|M0)    (eq)f0.0   null<1>:d     r102.0<1;1,0>:d   0:w               {Compacted}
(~f0.0) goto (8|M0)                          L14728                  L14728                
L14464:
        or (8|M0)                acc0.0<1>:d   r122.0<1;1,0>:d   r64.0<1;1,0>:d  
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   5:w               {$4.src}
        add (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    17152:w               {I@1}
        sync.nop                             null                             {Compacted,$8.src}
        send.slm (8|M0)          r6       r10     null:0  0x0            0x02403500           {A@1,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    17168:w               {$0.src}
        sync.nop                             null                             {Compacted,$5.dst}
        sync.allrd                           ($3,$6,$10,$14)                
        send.slm (8|M0)          r14      r10     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc2.0<1>:f   r6.0<1;1,0>:f     0.0:f               {Compacted,$0.dst}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {F@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     17024:w              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@1,$6}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r6      r11:1   0x0            0x02000504           {$6} // wr:1+1, rd:0; store.slm.d32.a32
L14728:
        join (8|M0)                          L14744                                
L14744:
        sync.allrd                           ($4,$6,$8)                
(W)     send.slm (1|M0)          r6       r46     null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$14.dst}
(W)     mov (1|M0)               r6.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r6.10<1>:ub   r46.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.0<1;1,0>:ud    r4.6<0;1,0>:ud  
(W)     mul (1|M0)               r4.1<1>:d     r46.6<0;1,0>:d    72:w              
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     31:w               {Compacted}
        shl (8|M0)               r13.0<1>:d    r102.0<1;1,0>:d   3:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        sync.allrd                           ($0,$1,$2,$3,$7,$9,$10,$11,$12,$14,$15)                
        add (8|M0)               r14.0<1>:d    r4.1<0;1,0>:d     acc0.0<1;1,0>:d  {I@3}
(W)     mov (1|M0)               r4.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(~f0.1) goto (8|M0)                          L15120                  L15120                
L14960:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   17024:w              
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r70.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$10.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r2.0<1;0>:d       1152:w              
        mov (8|M0)               r7.0<1>:f     r7.0<1;1,0>:hf                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15120:
        join (8|M0)                          L15136                                
L15136:
        or (8|M0)                r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r4.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(~f1.1) goto (8|M0)                          L15344                  L15344                
L15184:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   17028:w               {$7.src}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r71.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$6.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r12.0<1;0>:d      1152:w              
        mov (8|M0)               r7.0<1>:f     r7.0<1;1,0>:hf                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15344:
        join (8|M0)                          L15360                                
L15360:
        or (8|M0)                r11.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r4.4<1>:uw    f0.1<0;1,0>:uw                  
(~f0.1) goto (8|M0)                          L15584                  L15584                
L15416:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   17032:w               {$7.src}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r72.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$6.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r11.0<1;0>:d      1152:w              
        mov (8|M0)               r7.0<1>:f     r7.0<1;1,0>:hf                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15584:
        join (8|M0)                          L15600                                
L15600:
        or (8|M0)                r10.0<1>:d    r2.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r4.5<1>:uw    f1.1<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L15832                  L15832                
L15656:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.allrd                           ($6,$10)                
        add (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   17036:w               {$7.src}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r73.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$11.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r10.0<1;0>:d      1152:w              
        mov (8|M0)               r7.0<1>:f     r7.0<1;1,0>:hf                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15832:
        join (8|M0)                          L15848                                
L15848:
        or (8|M0)                r9.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r4.6<1>:uw    f0.1<0;1,0>:uw                  
(~f0.1) goto (8|M0)                          L16080                  L16080                
L15904:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.allrd                           ($6,$8,$10)                
        add (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   17040:w               {$7.src}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r78.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$4.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r9.0<1;0>:d       1152:w              
        mov (8|M0)               r7.0<1>:f     r7.0<1;1,0>:hf                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16080:
        join (8|M0)                          L16096                                
L16096:
        or (8|M0)                r8.0<1>:d     r2.0<1;1,0>:d     5:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L16312                  L16312                
L16136:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.allrd                           ($6,$8,$10,$13)                
        add (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   17044:w               {$7.src}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r79.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$5.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r8.0<1;0>:d       1152:w              
        mov (8|M0)               r7.0<1>:f     r7.0<1;1,0>:hf                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16312:
        join (8|M0)                          L16328                                
L16328:
        sync.allrd                           ($6,$8,$10,$12,$13)                
        or (8|M0)                r7.0<1>:d     r2.0<1;1,0>:d     6:w               {Compacted,$7.src}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L16544                  L16544                
L16384:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   17048:w               {$1.src}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r6       r15     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r80.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$7.dst}
        mov (8|M0)               r15.0<1>:hf   r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r7.0<1;0>:d       1152:w              
        mov (8|M0)               r15.0<1>:f    r15.0<1;1,0>:hf                  {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r6      r15:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16544:
        join (8|M0)                          L16560                                
L16560:
        sync.nop                             null                             {Compacted,$10.src}
        or (8|M0)                r6.0<1>:d     r2.0<1;1,0>:d     7:w               {Compacted,$9.src}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L16760                  L16760                
L16608:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r14.0<1;0>:d      r6.0<1;0>:d       1152:w              
        add (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   17052:w               {$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   2:w              
        mul (8|M0)               r15.0<1>:f    r81.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$6.dst}
        mov (8|M0)               r15.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r15.0<1>:f    r15.0<1;1,0>:hf                  {F@1}
        send.ugm (8|M0)          null     r14     r15:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16760:
        join (8|M0)                          L16776                                
L16776:
(W)     mov (1|M0)               r4.4<1>:d     32:w                              
(W)     mov (1|M0)               f1.1<1>:uw    r4.0<0;1,0>:uw                  
        sync.nop                             null                             {Compacted,$7.src}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r3.0<1;0>:ud      r5.4<0;0>:ud      r4.4<0>:ud       {I@2} // s0&s1|s2
        add (8|M0)               r14.0<1>:d    r4.1<0;1,0>:d     r14.0<1;1,0>:d   {Compacted,I@1}
(~f1.1) goto (8|M0)                          L17008                  L17008                
L16856:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   17024:w               {$5.src}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r82.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$2.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r2.0<1;0>:d       1152:w              
        mov (8|M0)               r16.0<1>:f    r16.0<1;1,0>:hf                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17008:
        join (8|M0)                          L17024                                
L17024:
(W)     mov (1|M0)               f1.1<1>:uw    r4.1<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L17216                  L17216                
L17056:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   17028:w               {$5.src}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r83.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$3.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r12.0<1;0>:d      1152:w              
        mov (8|M0)               r16.0<1>:f    r16.0<1;1,0>:hf                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17216:
        join (8|M0)                          L17232                                
L17232:
(W)     mov (1|M0)               f1.1<1>:uw    r4.4<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L17432                  L17432                
L17264:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1)                
        add (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   17032:w               {$5.src}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r84.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$10.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r11.0<1;0>:d      1152:w              
        mov (8|M0)               r16.0<1>:f    r16.0<1;1,0>:hf                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17432:
        join (8|M0)                          L17448                                
L17448:
(W)     mov (1|M0)               f1.1<1>:uw    r4.5<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L17648                  L17648                
L17480:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$6)                
        add (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   17036:w               {$5.src}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r85.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$15.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r10.0<1;0>:d      1152:w              
        mov (8|M0)               r16.0<1>:f    r16.0<1;1,0>:hf                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17648:
        join (8|M0)                          L17664                                
L17664:
(W)     mov (1|M0)               f1.1<1>:uw    r4.6<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L17864                  L17864                
L17696:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$6,$7)                
        add (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   17040:w               {$5.src}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r86.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$10.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r9.0<1;0>:d       1152:w              
        mov (8|M0)               r16.0<1>:f    r16.0<1;1,0>:hf                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17864:
        join (8|M0)                          L17880                                
L17880:
(~f1.0) goto (8|M0)                          L18064                  L18064                
L17896:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$6,$7,$10)                
        add (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   17044:w               {$5.src}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r87.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$14.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r8.0<1;0>:d       1152:w              
        mov (8|M0)               r16.0<1>:f    r16.0<1;1,0>:hf                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18064:
        join (8|M0)                          L18080                                
L18080:
(~f0.1) goto (8|M0)                          L18264                  L18264                
L18096:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$6,$7,$9,$10)                
        add (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   17048:w               {$5.src}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r88.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$11.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r7.0<1;0>:d       1152:w              
        mov (8|M0)               r16.0<1>:f    r16.0<1;1,0>:hf                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18264:
        join (8|M0)                          L18280                                
L18280:
(~f0.0) goto (8|M0)                          L18464                  L18464                
L18296:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r14.0<1;0>:d      r6.0<1;0>:d       1152:w              
        sync.allrd                           ($0,$1,$6,$7,$8,$9,$10)                
        add (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   17052:w               {$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   2:w              
        mul (8|M0)               r15.0<1>:f    r89.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$4.dst}
        mov (8|M0)               r15.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r15.0<1>:f    r15.0<1;1,0>:hf                  {F@1}
        send.ugm (8|M0)          null     r14     r15:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18464:
        join (8|M0)                          L18480                                
L18480:
        or (8|M0)                r14.0<1>:d    r13.0<1;1,0>:d    64:w               {Compacted,$13.src}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r14.0<1;1,0>:ud   0x48:uw              {I@1}
(~f1.1) goto (8|M0)                          L20208                  L20208                
L18520:
(W)     mov (1|M0)               r4.4<1>:d     64:w                              
(W)     mov (1|M0)               f1.1<1>:uw    r4.0<0;1,0>:uw                  
        bfn.0xFE (8|M0)          r13.0<1>:ud   r13.0<1;0>:ud     r4.4<0;0>:ud      r64.0<1>:ud      {I@2} // s0|s1|s2
        add (8|M0)               r13.0<1>:d    r4.1<0;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@1}
(~f1.1) goto (8|M0)                          L18760                  L18760                
L18592:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
        mad (8|M0)               acc2.0<1>:d   r13.0<1;0>:d      r2.0<1;0>:d       1152:w               {I@3}
        sync.allrd                           ($0,$6,$7,$8,$9,$10)                
        add (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   17024:w               {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r14      r15     null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   2:w              
        mul (8|M0)               r14.0<1>:f    r90.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$5.dst}
        mov (8|M0)               r14.0<1>:hf   r14.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r14.0<1>:f    r14.0<1;1,0>:hf                  {F@1}
        send.ugm (8|M0)          null     r2      r14:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18760:
        join (8|M0)                          L20208                                
L18776:
(W)     mov (1|M0)               f1.1<1>:uw    r4.1<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L18960                  L18960                
L18808:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r14.0<1>:d    acc0.0<1;1,0>:d   17028:w               {$12.src}
        send.slm (8|M0)          r2       r14     null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r2.0<1>:f     r91.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$2.dst}
        mov (8|M0)               r14.0<1>:hf   r2.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r13.0<1;0>:d      r12.0<1;0>:d      1152:w              
        mov (8|M0)               r12.0<1>:f    r14.0<1;1,0>:hf                  {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r2      r12:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18960:
        join (8|M0)                          L20208                                
L18976:
(W)     mov (1|M0)               f1.1<1>:uw    r4.4<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L19168                  L19168                
L19008:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   17032:w               {$1.src}
        sync.nop                             null                             {Compacted,$12.src}
        send.slm (8|M0)          r2       r12     null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r2.0<1>:f     r92.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$3.dst}
        mov (8|M0)               r12.0<1>:hf   r2.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r13.0<1;0>:d      r11.0<1;0>:d      1152:w              
        mov (8|M0)               r11.0<1>:f    r12.0<1;1,0>:hf                  {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r2      r11:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19168:
        join (8|M0)                          L20208                                
L19184:
(W)     mov (1|M0)               f1.1<1>:uw    r4.5<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L19384                  L19384                
L19216:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   17036:w               {$0.src}
        sync.allrd                           ($1,$12)                
        send.slm (8|M0)          r2       r11     null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r2.0<1>:f     r93.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$6.dst}
        mov (8|M0)               r11.0<1>:hf   r2.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r13.0<1;0>:d      r10.0<1;0>:d      1152:w              
        mov (8|M0)               r10.0<1>:f    r11.0<1;1,0>:hf                  {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r2      r10:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19384:
        join (8|M0)                          L20208                                
L19400:
(W)     mov (1|M0)               f1.1<1>:uw    r4.6<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L19600                  L19600                
L19432:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   17040:w              
        sync.allrd                           ($0,$1,$12,$15)                
        send.slm (8|M0)          r2       r4      null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r2.0<1>:f     r94.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$7.dst}
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r13.0<1;0>:d      r9.0<1;0>:d       1152:w              
        mov (8|M0)               r4.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19600:
        join (8|M0)                          L20208                                
L19616:
(~f1.0) goto (8|M0)                          L19800                  L19800                
L19632:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   17044:w               {$10.src}
        sync.allrd                           ($0,$1,$12,$15)                
        send.slm (8|M0)          r2       r4      null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r2.0<1>:f     r95.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$14.dst}
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r13.0<1;0>:d      r8.0<1;0>:d       1152:w              
        mov (8|M0)               r4.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19800:
        join (8|M0)                          L20208                                
L19816:
(~f0.1) goto (8|M0)                          L20008                  L20008                
L19832:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   17048:w               {$10.src}
        sync.allrd                           ($0,$1,$12,$15)                
        send.slm (8|M0)          r2       r4      null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r2.0<1>:f     r96.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.dst}
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r13.0<1;0>:d      r7.0<1;0>:d       1152:w              
        mov (8|M0)               r4.0<1>:f     r4.0<1;1,0>:hf                   {F@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L20008:
        join (8|M0)                          L20208                                
L20024:
(~f0.0) goto (8|M0)                          L20208                  L20208                
L20040:
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     0xFFE0:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   17052:w              
        sync.allrd                           ($0,$1,$8,$9,$10,$12,$15)                
        send.slm (8|M0)          r2       r3      null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r2.0<1>:f     r97.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$4.dst}
        mov (8|M0)               r3.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r13.0<1;0>:d      r6.0<1;0>:d       1152:w              
        mov (8|M0)               r3.0<1>:f     r3.0<1;1,0>:hf                   {F@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L20208:
        join (8|M0)                          L20224                                
L20224:
(W)     mov (8|M0)               r112.0<1>:f   r46.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L20248:
(W)     mov (8|M0)              null<1>:ud    0x52A95C2C:ud                             
(W)     mov (8|M0)              null<1>:ud    0xE483957:ud                             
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
        illegal                
