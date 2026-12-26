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
(W)     mov (8|M0)               r38.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r56.0<1>:d    r1.0<1;1,0>:uw                   {A@1}
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x20:uw
        shr (8|M0)               r2.0<1>:ud    r56.0<1;1,0>:ud   3:w               {I@2}
        shr (8|M0)               r11.0<1>:ud   r56.0<1;1,0>:ud   2:w
(W)     shl (1|M0)               r5.6<1>:d     r38.1<0;1,0>:d    5:w               {$2.dst}
        and (8|M0)               r97.0<1>:d    r2.0<1;1,0>:d     3:w               {Compacted,I@3}
        and (8|M0)               r2.0<1>:d     r11.0<1;1,0>:d    16376:w               {I@3}
        and (8|M0)               r3.0<1>:d     r56.0<1;1,0>:d    7:w               {Compacted,$1.dst}
(W)     mov (1|M0)               r5.5<1>:d     r97.0<0;1,0>:d                   {I@3}
        add (8|M0)               r61.0<1>:d    r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@3}
(f1.1)  goto (8|M0)                          L680                  L680
L456:
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw
(f1.0)  goto (8|M0)                          L536                  L536
L488:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x500:uw
(~f0.1) goto (8|M0)                          L536                  L1408
L520:
        goto (8|M0)                          L536                  L912
L536:
        join (8|M0)                          L680
L552:
        shl (8|M0)               r6.0<1>:w     r1.0<1;1,0>:w     2:w
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw
        add (8|M0)               r6.0<1>:w     r6.0<1;1,0>:w     17664:w               {I@2}
        mov (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:uw                   {I@1}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,I@1}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.0) goto (8|M0)                          L680                  L912
L656:
        add (8|M0)               r7.0<1>:d     r56.0<1;1,0>:d    128:w               {Compacted,$3.src}
        goto (8|M0)                          L680                  L840
L680:
        join (8|M0)                          L840
L696:
        shl (8|M0)               r8.0<1>:w     r1.0<1;1,0>:w     2:w
        sync.nop                             null                             {Compacted,$3.src}
        or (8|M0)                r6.0<1>:w     r8.0<1;1,0>:w     17408:w               {I@1}
        or (8|M0)                r8.0<1>:w     r8.0<1;1,0>:w     17664:w
        mov (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:uw                   {I@2}
        mov (8|M0)               r6.0<1>:f     -inf:f                               {Compacted,I@1}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r7.0<1>:ud    r8.0<1;1,0>:uw                   {$4.src}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                r7.0<1>:d     r56.0<1;1,0>:d    128:w               {Compacted,$5.src}
L840:
        join (8|M0)                          L912
L856:
        sync.nop                             null                             {Compacted,$3.src}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@2}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     17664:w               {I@1}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
L912:
        join (8|M0)                          L1408
L928:
(W)     mul (1|M0)               r5.7<1>:d     r38.6<0;1,0>:d    288:w
        mov (8|M0)               r9.0<1>:f     r56.0<1;1,0>:f                   {Compacted}
L952:
        sync.allrd                           ($3,$6,$7)
        and (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     0xFFFF:uw              {F@1}
(W)     mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    0xCCCD:uw              {I@1}
        mach (8|M0)              r6.0<1>:ud    r6.0<1;1,0>:ud    0xCCCCCCCD:ud              {AccWrEn}
        shr (8|M0)               r6.0<1>:ud    r6.0<1;1,0>:ud    5:w               {I@1}
        mad (8|M0)               r10.0<1>:w    r9.0<4;2>:w       r6.0<4;2>:w       -40:w               {I@1}
        add (8|M0)               r6.0<1>:d     r5.6<0;1,0>:d     r6.0<2;1,0>:uw
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r10.0<1;1,0>:uw   0x24:uw              {I@2}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
(f1.1)  goto (8|M0)                          L1152                  L1152
L1112:
        mov (8|M0)               r7.0<1>:ud    0x0:ud
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        goto (8|M0)                          L1152                  L1248
L1152:
        join (8|M0)                          L1248
L1168:
        shl (8|M0)               r10.0<1>:w    r10.0<1;1,0>:w    3:w
        mul (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     13824:w
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add3 (8|M0)              r6.0<1>:d     r5.7<0;0>:d       r10.0<1;0>:uw     r6.0<1>:d        {I@2}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22201500           {ExBSO,A@1,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
L1248:
        join (8|M0)                          L1408
L1264:
        mov (8|M0)               r6.0<2>:hf    r8.0<1;1,0>:f                    {$8.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0x480:uw
        mov (8|M0)               r10.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r10.0<2>:hf   r7.0<1;1,0>:f                    {I@2}
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     18688:w               {I@1}
        send.slm (8|M0)          null     r6      r10:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L1408                  L1408
L1384:
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     128:w               {Compacted}
(W)     jmpi                                 L952
L1408:
        join (8|M0)                          L1424
L1424:
        sync.allrd                           ($3,$6,$7,$8)
(W)     send.slm (1|M0)          r6       r38     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$9.dst}
(W)     mov (1|M0)               r6.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r6.10<1>:ub   r38.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.6<0;1,0>:d     0:w
(W)     mov (1|M0)               r5.2<1>:d     31:w
(~f0.0) goto (8|M0)                          L1880                  L1880
L1576:
        mov (8|M0)               r79.0<1>:ud   0x0:ud
        mov (8|M0)               r80.0<1>:ud   0x0:ud
        mov (8|M0)               r81.0<1>:ud   0x0:ud
        mov (8|M0)               r82.0<1>:ud   0x0:ud
        mov (8|M0)               r83.0<1>:ud   0x0:ud
        mov (8|M0)               r84.0<1>:ud   0x0:ud
        mov (8|M0)               r85.0<1>:ud   0x0:ud
        mov (8|M0)               r86.0<1>:ud   0x0:ud
        mov (8|M0)               r71.0<1>:ud   0x0:ud
        mov (8|M0)               r72.0<1>:ud   0x0:ud
        mov (8|M0)               r73.0<1>:ud   0x0:ud
        mov (8|M0)               r74.0<1>:ud   0x0:ud
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1880                  L14216
L1880:
        join (8|M0)                          L14216
L1896:
(W)     mov (1|M0)               r4.0<1>:d     0xFFE0:uw
        or (8|M0)                r8.0<1>:d     r2.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$10.src}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r56.0<1;0>:ud     r4.0<0;0>:ud      r97.0<1>:ud      {I@2} // s0&s1|s2
        shl (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:f     0x10000010:f
        add (8|M0)               r116.0<1>:d   r7.0<1;1,0>:d     17536:w               {I@2}
        add (8|M0)               r115.0<1>:d   r7.0<1;1,0>:d     17552:w
        add (8|M0)               r59.0<1>:d    r7.0<1;1,0>:d     17408:w
        add (8|M0)               r114.0<1>:d   r6.0<1;1,0>:d     16896:w               {I@4}
        add (8|M0)               r113.0<1>:d   r6.0<1;1,0>:d     16912:w
        add (8|M0)               r112.0<1>:d   r6.0<1;1,0>:d     16928:w
        add (8|M0)               r111.0<1>:d   r6.0<1;1,0>:d     16944:w
        add (8|M0)               r110.0<1>:d   r6.0<1;1,0>:d     16960:w
        add (8|M0)               r109.0<1>:d   r6.0<1;1,0>:d     16976:w
        add (8|M0)               r108.0<1>:d   r6.0<1;1,0>:d     16992:w
        add (8|M0)               r107.0<1>:d   r6.0<1;1,0>:d     17008:w
        shl (8|M0)               r7.0<1>:d     r97.0<1;1,0>:d    7:w               {Compacted}
        mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     528:w               {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r4.6<0;1,0>:d     127:w
        add3 (8|M0)              r94.0<1>:d    r7.0<1;0>:d       acc0.0<1;0>:d     r4.0<0>:d        {A@1}
(W)     mov (1|M0)               r4.0<1>:f     2.524362e-29:f                               {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted}
        add3 (8|M0)              r104.0<1>:d   r7.0<1;0>:d       acc0.0<1;0>:d     r4.0<0>:d        {F@1}
(W)     mov (1|M0)               r4.0<1>:f     0x10000020:f                               {I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r5.7<0;1,0>:ud    3:w
        add3 (8|M0)              r93.0<1>:d    r7.0<1;0>:d       acc0.0<1;0>:d     r4.0<0>:d        {F@1}
(W)     mov (1|M0)               r4.0<1>:f     2.524367e-29:f                               {I@1}
        add (8|M0)               r106.0<1>:d   r9.0<1;1,0>:d     16896:w
        add3 (8|M0)              r103.0<1>:d   r7.0<1;0>:d       acc0.0<1;0>:d     r4.0<0>:d        {F@1}
(W)     mov (1|M0)               r4.0<1>:f     0x10000030:f                               {I@1}
        add (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     acc0.0<1;1,0>:d
        add3 (8|M0)              r92.0<1>:d    r7.0<1;0>:d       acc0.0<1;0>:d     r4.0<0>:d        {F@1}
(W)     mov (1|M0)               r4.0<1>:f     0x10000038:f                               {I@1}
(W)     and (1|M0)               r5.6<1>:d     r5.6<0;1,0>:d     536870896:d
        add3 (8|M0)              r102.0<1>:d   r7.0<1;0>:d       acc0.0<1;0>:d     r4.0<0>:d        {F@1}
        shl (8|M0)               r6.0<1>:d     r97.0<1;1,0>:d    5:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r38.6<0;1,0>:d    r5.12<0;1,0>:uw  {Compacted,I@3}
        add (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     16:w               {Compacted,I@2}
(W)     mach (1|M0)              r118.0<1>:d   r38.6<0;1,0>:d    r5.6<0;1,0>:d    {Compacted}
        mad (8|M0)               acc0.0<1>:d   acc2.0<1;0>:d     r8.0<1;0>:d       132:w
(W)     shr (1|M0)               r5.6<1>:ud    r5.7<0;1,0>:ud    4:w
(W)     math.inv (1|M0)          r5.0<1>:f     r5.0<0;1,0>:f                    {$11}
        shl (8|M0)               r55.0<1>:d    r97.0<1;1,0>:d    3:w               {Compacted}
        or (8|M0)                r50.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted}
        or (8|M0)                r47.0<1>:d    r11.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     5:w               {Compacted}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w
        sync.nop                             null                             {Compacted,$11.dst}
(W)     and (1|M0)               r5.6<1>:d     r5.6<0;1,0>:d     67108856:d               {I@6}
        or (8|M0)                r53.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted}
        or (8|M0)                r52.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
        or (8|M0)                r51.0<1>:d    r2.0<1;1,0>:d     3:w               {Compacted}
        or (8|M0)                r49.0<1>:d    r2.0<1;1,0>:d     5:w               {Compacted}
        or (8|M0)                r48.0<1>:d    r2.0<1;1,0>:d     6:w               {Compacted}
        shl (8|M0)               r60.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r58.0<1>:d    r50.0<1;1,0>:d    2:w               {Compacted,I@7}
        shl (8|M0)               r57.0<1>:d    r47.0<1;1,0>:d    2:w               {Compacted,I@7}
        or (8|M0)                r62.0<1>:d    r10.0<1;1,0>:d    r55.0<1;1,0>:d   {Compacted,I@7}
        or (8|M0)                r91.0<1>:d    r6.0<1;1,0>:d     268435456:d               {I@7}
        or (8|M0)                r101.0<1>:d   r6.0<1;1,0>:d     268435464:d
        add (8|M0)               r90.0<1>:d    r6.0<1;1,0>:d     268435472:d
        add (8|M0)               r100.0<1>:d   r6.0<1;1,0>:d     268435480:d
        add (8|M0)               r89.0<1>:d    r6.0<1;1,0>:d     268435488:d
        add (8|M0)               r99.0<1>:d    r6.0<1;1,0>:d     268435496:d
        add (8|M0)               r88.0<1>:d    r6.0<1;1,0>:d     268435504:d
        add (8|M0)               r98.0<1>:d    r6.0<1;1,0>:d     268435512:d
        or (8|M0)                r6.0<1>:d     r55.0<1;1,0>:d    64:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r38.6<0;1,0>:d    r5.12<0;1,0>:uw  {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r3.0<1;1,0>:d     0:w
        cmp (8|M0)    (eq)f0.0   null<1>:d     r97.0<1;1,0>:d    0:w               {Compacted}
(W)     shl (1|M0)               r4.2<1>:d     r4.7<0;1,0>:d     2:w
        shl (8|M0)               r54.0<1>:d    r3.0<1;1,0>:d     1:w               {Compacted}
        mul (8|M0)               r46.0<1>:d    r2.0<1;1,0>:d     132:w               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        or (8|M0)                r95.0<1>:d    r9.0<1;1,0>:d     268435456:d
        or (8|M0)                r105.0<1>:d   r9.0<1;1,0>:d     268435464:d
(W)     mov (1|M0)               r4.0<1>:d     0:w
(W)     or (1|M0)                r5.7<1>:d     r5.5<0;1,0>:d     4:w
(W)     mul (1|M0)               r87.1<1>:f    r5.0<0;1,0>:f     1.442695e+00:f
        mul (8|M0)               r42.0<1>:d    r50.0<1;1,0>:d    132:w               {Compacted}
        mul (8|M0)               r39.0<1>:d    r47.0<1;1,0>:d    132:w               {Compacted}
        mul (8|M0)               r45.0<1>:d    r53.0<1;1,0>:d    132:w               {Compacted}
        mul (8|M0)               r44.0<1>:d    r52.0<1;1,0>:d    132:w               {Compacted}
        mul (8|M0)               r43.0<1>:d    r51.0<1;1,0>:d    132:w               {Compacted}
        mul (8|M0)               r41.0<1>:d    r49.0<1;1,0>:d    132:w               {Compacted}
        mul (8|M0)               r40.0<1>:d    r48.0<1;1,0>:d    132:w               {Compacted}
        add (8|M0)               r96.0<1>:d    r60.0<1;1,0>:d    17408:w
        add (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    17408:w
        add (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    17408:w
        add (8|M0)               r62.0<1>:d    r62.0<1;1,0>:d    17664:w
(W)     mach (1|M0)              r87.0<1>:d    r38.6<0;1,0>:d    r5.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x48:uw
        add (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    17536:w
(W)     or (1|M0)                r5.6<1>:d     r5.5<0;1,0>:d     8:w
// resident-queries: each thread's 8 query rows of the QK products, 5 blocks of 8 words, stay in r128-r167: block b of query t
// in r[128+8b+t]. Loaded once per head; the shipped loop gathered them before every dpas. r168-r175 hold the SLM address of
// each query's row (r2 = first query of the thread, r53 to r47 the other seven, r3 the lane).
        mul (8|M0)               r168.0<1>:d   r2.0<1;1,0>:d     40:w               {A@1}
        or (8|M0)                r168.0<1>:d   r168.0<1;1,0>:d   r3.0<1;1,0>:d      {I@1}
        shl (8|M0)               r168.0<1>:d   r168.0<1;1,0>:d   2:w                {I@1}
        add (8|M0)               r168.0<1>:d   r168.0<1;1,0>:d   18688:w            {I@1}
        mul (8|M0)               r169.0<1>:d   r53.0<1;1,0>:d    40:w
        or (8|M0)                r169.0<1>:d   r169.0<1;1,0>:d   r3.0<1;1,0>:d      {I@1}
        shl (8|M0)               r169.0<1>:d   r169.0<1;1,0>:d   2:w                {I@1}
        add (8|M0)               r169.0<1>:d   r169.0<1;1,0>:d   18688:w            {I@1}
        mul (8|M0)               r170.0<1>:d   r52.0<1;1,0>:d    40:w
        or (8|M0)                r170.0<1>:d   r170.0<1;1,0>:d   r3.0<1;1,0>:d      {I@1}
        shl (8|M0)               r170.0<1>:d   r170.0<1;1,0>:d   2:w                {I@1}
        add (8|M0)               r170.0<1>:d   r170.0<1;1,0>:d   18688:w            {I@1}
        mul (8|M0)               r171.0<1>:d   r51.0<1;1,0>:d    40:w
        or (8|M0)                r171.0<1>:d   r171.0<1;1,0>:d   r3.0<1;1,0>:d      {I@1}
        shl (8|M0)               r171.0<1>:d   r171.0<1;1,0>:d   2:w                {I@1}
        add (8|M0)               r171.0<1>:d   r171.0<1;1,0>:d   18688:w            {I@1}
        mul (8|M0)               r172.0<1>:d   r50.0<1;1,0>:d    40:w
        or (8|M0)                r172.0<1>:d   r172.0<1;1,0>:d   r3.0<1;1,0>:d      {I@1}
        shl (8|M0)               r172.0<1>:d   r172.0<1;1,0>:d   2:w                {I@1}
        add (8|M0)               r172.0<1>:d   r172.0<1;1,0>:d   18688:w            {I@1}
        mul (8|M0)               r173.0<1>:d   r49.0<1;1,0>:d    40:w
        or (8|M0)                r173.0<1>:d   r173.0<1;1,0>:d   r3.0<1;1,0>:d      {I@1}
        shl (8|M0)               r173.0<1>:d   r173.0<1;1,0>:d   2:w                {I@1}
        add (8|M0)               r173.0<1>:d   r173.0<1;1,0>:d   18688:w            {I@1}
        mul (8|M0)               r174.0<1>:d   r48.0<1;1,0>:d    40:w
        or (8|M0)                r174.0<1>:d   r174.0<1;1,0>:d   r3.0<1;1,0>:d      {I@1}
        shl (8|M0)               r174.0<1>:d   r174.0<1;1,0>:d   2:w                {I@1}
        add (8|M0)               r174.0<1>:d   r174.0<1;1,0>:d   18688:w            {I@1}
        mul (8|M0)               r175.0<1>:d   r47.0<1;1,0>:d    40:w
        or (8|M0)                r175.0<1>:d   r175.0<1;1,0>:d   r3.0<1;1,0>:d      {I@1}
        shl (8|M0)               r175.0<1>:d   r175.0<1;1,0>:d   2:w                {I@1}
        add (8|M0)               r175.0<1>:d   r175.0<1;1,0>:d   18688:w            {I@1}
// Block 0 of the eight queries.
        send.slm (8|M0)          r128     r168    null:0  0x0            0x02100500           {A@1,$0} // load.slm.d32.a32
        send.slm (8|M0)          r129     r169    null:0  0x0            0x02100500           {$1}
        send.slm (8|M0)          r130     r170    null:0  0x0            0x02100500           {$2}
        send.slm (8|M0)          r131     r171    null:0  0x0            0x02100500           {$3}
        send.slm (8|M0)          r132     r172    null:0  0x0            0x02100500           {$4}
        send.slm (8|M0)          r133     r173    null:0  0x0            0x02100500           {$5}
        send.slm (8|M0)          r134     r174    null:0  0x0            0x02100500           {$6}
        send.slm (8|M0)          r135     r175    null:0  0x0            0x02100500           {$7}
        add (8|M0)               r168.0<1>:d   r168.0<1;1,0>:d   32:w               {$0.src}
        add (8|M0)               r169.0<1>:d   r169.0<1;1,0>:d   32:w               {$1.src}
        add (8|M0)               r170.0<1>:d   r170.0<1;1,0>:d   32:w               {$2.src}
        add (8|M0)               r171.0<1>:d   r171.0<1;1,0>:d   32:w               {$3.src}
        add (8|M0)               r172.0<1>:d   r172.0<1;1,0>:d   32:w               {$4.src}
        add (8|M0)               r173.0<1>:d   r173.0<1;1,0>:d   32:w               {$5.src}
        add (8|M0)               r174.0<1>:d   r174.0<1;1,0>:d   32:w               {$6.src}
        add (8|M0)               r175.0<1>:d   r175.0<1;1,0>:d   32:w               {$7.src}
// Block 1.
        send.slm (8|M0)          r136     r168    null:0  0x0            0x02100500           {A@1,$8}
        send.slm (8|M0)          r137     r169    null:0  0x0            0x02100500           {$9}
        send.slm (8|M0)          r138     r170    null:0  0x0            0x02100500           {$10}
        send.slm (8|M0)          r139     r171    null:0  0x0            0x02100500           {$11}
        send.slm (8|M0)          r140     r172    null:0  0x0            0x02100500           {$12}
        send.slm (8|M0)          r141     r173    null:0  0x0            0x02100500           {$13}
        send.slm (8|M0)          r142     r174    null:0  0x0            0x02100500           {$14}
        send.slm (8|M0)          r143     r175    null:0  0x0            0x02100500           {$15}
        add (8|M0)               r168.0<1>:d   r168.0<1;1,0>:d   32:w               {$8.src}
        add (8|M0)               r169.0<1>:d   r169.0<1;1,0>:d   32:w               {$9.src}
        add (8|M0)               r170.0<1>:d   r170.0<1;1,0>:d   32:w               {$10.src}
        add (8|M0)               r171.0<1>:d   r171.0<1;1,0>:d   32:w               {$11.src}
        add (8|M0)               r172.0<1>:d   r172.0<1;1,0>:d   32:w               {$12.src}
        add (8|M0)               r173.0<1>:d   r173.0<1;1,0>:d   32:w               {$13.src}
        add (8|M0)               r174.0<1>:d   r174.0<1;1,0>:d   32:w               {$14.src}
        add (8|M0)               r175.0<1>:d   r175.0<1;1,0>:d   32:w               {$15.src}
// Block 2.
        send.slm (8|M0)          r144     r168    null:0  0x0            0x02100500           {A@1,$0}
        send.slm (8|M0)          r145     r169    null:0  0x0            0x02100500           {$1}
        send.slm (8|M0)          r146     r170    null:0  0x0            0x02100500           {$2}
        send.slm (8|M0)          r147     r171    null:0  0x0            0x02100500           {$3}
        send.slm (8|M0)          r148     r172    null:0  0x0            0x02100500           {$4}
        send.slm (8|M0)          r149     r173    null:0  0x0            0x02100500           {$5}
        send.slm (8|M0)          r150     r174    null:0  0x0            0x02100500           {$6}
        send.slm (8|M0)          r151     r175    null:0  0x0            0x02100500           {$7}
        add (8|M0)               r168.0<1>:d   r168.0<1;1,0>:d   32:w               {$0.src}
        add (8|M0)               r169.0<1>:d   r169.0<1;1,0>:d   32:w               {$1.src}
        add (8|M0)               r170.0<1>:d   r170.0<1;1,0>:d   32:w               {$2.src}
        add (8|M0)               r171.0<1>:d   r171.0<1;1,0>:d   32:w               {$3.src}
        add (8|M0)               r172.0<1>:d   r172.0<1;1,0>:d   32:w               {$4.src}
        add (8|M0)               r173.0<1>:d   r173.0<1;1,0>:d   32:w               {$5.src}
        add (8|M0)               r174.0<1>:d   r174.0<1;1,0>:d   32:w               {$6.src}
        add (8|M0)               r175.0<1>:d   r175.0<1;1,0>:d   32:w               {$7.src}
// Block 3.
        send.slm (8|M0)          r152     r168    null:0  0x0            0x02100500           {A@1,$8}
        send.slm (8|M0)          r153     r169    null:0  0x0            0x02100500           {$9}
        send.slm (8|M0)          r154     r170    null:0  0x0            0x02100500           {$10}
        send.slm (8|M0)          r155     r171    null:0  0x0            0x02100500           {$11}
        send.slm (8|M0)          r156     r172    null:0  0x0            0x02100500           {$12}
        send.slm (8|M0)          r157     r173    null:0  0x0            0x02100500           {$13}
        send.slm (8|M0)          r158     r174    null:0  0x0            0x02100500           {$14}
        send.slm (8|M0)          r159     r175    null:0  0x0            0x02100500           {$15}
        add (8|M0)               r168.0<1>:d   r168.0<1;1,0>:d   32:w               {$8.src}
        add (8|M0)               r169.0<1>:d   r169.0<1;1,0>:d   32:w               {$9.src}
        add (8|M0)               r170.0<1>:d   r170.0<1;1,0>:d   32:w               {$10.src}
        add (8|M0)               r171.0<1>:d   r171.0<1;1,0>:d   32:w               {$11.src}
        add (8|M0)               r172.0<1>:d   r172.0<1;1,0>:d   32:w               {$12.src}
        add (8|M0)               r173.0<1>:d   r173.0<1;1,0>:d   32:w               {$13.src}
        add (8|M0)               r174.0<1>:d   r174.0<1;1,0>:d   32:w               {$14.src}
        add (8|M0)               r175.0<1>:d   r175.0<1;1,0>:d   32:w               {$15.src}
// Block 4.
        send.slm (8|M0)          r160     r168    null:0  0x0            0x02100500           {A@1,$0}
        send.slm (8|M0)          r161     r169    null:0  0x0            0x02100500           {$1}
        send.slm (8|M0)          r162     r170    null:0  0x0            0x02100500           {$2}
        send.slm (8|M0)          r163     r171    null:0  0x0            0x02100500           {$3}
        send.slm (8|M0)          r164     r172    null:0  0x0            0x02100500           {$4}
        send.slm (8|M0)          r165     r173    null:0  0x0            0x02100500           {$5}
        send.slm (8|M0)          r166     r174    null:0  0x0            0x02100500           {$6}
        send.slm (8|M0)          r167     r175    null:0  0x0            0x02100500           {$7}
        sync.allwr null
        sync.allrd null
L3304:
        mov (8|M0)               r37.0<1>:ud   0xFF800000:ud
        mov (8|M0)               r36.0<1>:ud   0xFF800000:ud
        mov (8|M0)               r35.0<1>:ud   0xFF800000:ud
        mov (8|M0)               r34.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r32.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r30.0<1>:f    -inf:f                               {Compacted}
(W)     mov (1|M0)               r4.7<1>:d     0:w
L3408:
(W)     shl (1|M0)               r4.5<1>:d     r4.7<0;1,0>:d     5:w               {I@1}
(W)     mov (1|M0)               r4.3<1>:d     0:w
        sync.allrd                           ($12,$14)
        or (8|M0)                r6.0<1>:d     r4.5<0;1,0>:d     r55.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   0x0:ud
(W)     or (1|M0)                r87.2<1>:d    r6.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
(W)     shr (1|M0)               r87.2<1>:ud   r87.2<0;1,0>:ud   3:w               {I@1}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
(W)     add (1|M0)               r4.4<1>:d     r118.0<0;1,0>:d   r87.2<0;1,0>:d   {I@1}
L3576:
// The queries are resident (r128-r167), so a step is one key block and one dpas. Blocks alternate between r6-r13 and r22-r29:
// the next one travels while this one is multiplied. r117.0 walks the block's 1280 bytes. The dpas chain keeps token $15.
(W)     mul (1|M0)               r117.0<1>:d   r4.4<0;1,0>:d     1280:w               {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r6       r117    null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // load.ugm.d32x32t, block 0
(W)     add (1|M0)               r117.0<1>:ud  r117.0<0;1,0>:ud  0x80:uw              {$0.src}
(W)     send.ugm (1|M0)          r10      r117    null:0  a0.0        0x2240E500           {ExBSO,A@1,$1}
(W)     add (1|M0)               r117.0<1>:ud  r117.0<0;1,0>:ud  0x80:uw              {$1.src}
(W)     send.ugm (1|M0)          r22      r117    null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // block 1
(W)     add (1|M0)               r117.0<1>:ud  r117.0<0;1,0>:ud  0x80:uw              {$2.src}
(W)     send.ugm (1|M0)          r26      r117    null:0  a0.0        0x2240E500           {ExBSO,A@1,$3}
(W)     add (1|M0)               r117.0<1>:ud  r117.0<0;1,0>:ud  0x80:uw              {$3.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$1)
        dpas.8x8 (8|M0)          r14:f         r14:f             r6:hf             r128.0:hf        {$15}
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r6       r117    null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // block 2
(W)     add (1|M0)               r117.0<1>:ud  r117.0<0;1,0>:ud  0x80:uw              {$0.src}
(W)     send.ugm (1|M0)          r10      r117    null:0  a0.0        0x2240E500           {ExBSO,A@1,$1}
(W)     add (1|M0)               r117.0<1>:ud  r117.0<0;1,0>:ud  0x80:uw              {$1.src}
        sync.allwr                           ($2,$3)
        dpas.8x8 (8|M0)          r14:f         r14:f             r22:hf            r136.0:hf        {$15}
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r22      r117    null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // block 3
(W)     add (1|M0)               r117.0<1>:ud  r117.0<0;1,0>:ud  0x80:uw              {$2.src}
(W)     send.ugm (1|M0)          r26      r117    null:0  a0.0        0x2240E500           {ExBSO,A@1,$3}
(W)     add (1|M0)               r117.0<1>:ud  r117.0<0;1,0>:ud  0x80:uw              {$3.src}
        sync.allwr                           ($0,$1)
        dpas.8x8 (8|M0)          r14:f         r14:f             r6:hf             r144.0:hf        {$15}
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r6       r117    null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // block 4
(W)     add (1|M0)               r117.0<1>:ud  r117.0<0;1,0>:ud  0x80:uw              {$0.src}
(W)     send.ugm (1|M0)          r10      r117    null:0  a0.0        0x2240E500           {ExBSO,A@1,$1}
        sync.allwr                           ($2,$3)
        dpas.8x8 (8|M0)          r14:f         r14:f             r22:hf            r152.0:hf        {$15}
        sync.allwr                           ($0,$1)
        dpas.8x8 (8|M0)          r14:f         r14:f             r6:hf             r160.0:hf        {$15}
L4440:
        join (8|M0)                          L5280
L4456:
        bfn.0xFE (8|M0)          r6.0<1>:ud    r4.5<0;0>:ud      r55.0<1;0>:ud     r3.0<1>:ud       {$15.src} // s0|s1|s2
        or (8|M0)                r7.0<1>:d     r4.0<0;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
        add (8|M0)               acc0.0<1>:d   r46.0<1;1,0>:d    r6.0<1;1,0>:d
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w
(f1.0)  sel (8|M0)               r8.0<1>:f     r14.0<1;1,0>:f    -inf:f               {$15.dst}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        sel (8|M0)    (ge)f0.0   r30.0<1>:f    r30.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r7      r8:1    0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r45.0<1;1,0>:d    r6.0<1;1,0>:d
(f1.0)  sel (8|M0)               r8.0<1>:f     r15.0<1;1,0>:f    -inf:f               {$0.src}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w
        sel (8|M0)    (ge)f0.0   r31.0<1>:f    r31.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        send.slm (8|M0)          null     r7      r8:1    0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r44.0<1;1,0>:d    r6.0<1;1,0>:d
(f1.0)  sel (8|M0)               r8.0<1>:f     r16.0<1;1,0>:f    -inf:f               {$1.src}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w
        sel (8|M0)    (ge)f0.0   r32.0<1>:f    r32.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        send.slm (8|M0)          null     r7      r8:1    0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    r6.0<1;1,0>:d
(f1.0)  sel (8|M0)               r8.0<1>:f     r17.0<1;1,0>:f    -inf:f               {$2.src}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w
        sel (8|M0)    (ge)f0.0   r33.0<1>:f    r33.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        send.slm (8|M0)          null     r7      r8:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r42.0<1;1,0>:d    r6.0<1;1,0>:d
(f1.0)  sel (8|M0)               r8.0<1>:f     r18.0<1;1,0>:f    -inf:f               {$3.src}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w
        sel (8|M0)    (ge)f0.0   r34.0<1>:f    r34.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        send.slm (8|M0)          null     r7      r8:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r41.0<1;1,0>:d    r6.0<1;1,0>:d
(f1.0)  sel (8|M0)               r8.0<1>:f     r19.0<1;1,0>:f    -inf:f               {$4.src}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w
        sel (8|M0)    (ge)f0.0   r35.0<1>:f    r35.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        send.slm (8|M0)          null     r7      r8:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r40.0<1;1,0>:d    r6.0<1;1,0>:d
(f1.0)  sel (8|M0)               r8.0<1>:f     r20.0<1;1,0>:f    -inf:f               {$5.src}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w
        add (8|M0)               acc0.0<1>:d   r39.0<1;1,0>:d    r6.0<1;1,0>:d
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w
        send.slm (8|M0)          null     r7      r8:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
(f1.0)  sel (8|M0)               r7.0<1>:f     r21.0<1;1,0>:f    -inf:f               {$6.src}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.7<0;1,0>:ud    0x3:uw              {F@1}
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     268435456:d               {I@2}
        sel (8|M0)    (ge)f0.0   r36.0<1>:f    r36.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
        sel (8|M0)    (ge)f0.0   r37.0<1>:f    r37.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted}
(~f1.0) goto (8|M0)                          L5280                  L5280
L5248:
(W)     add (1|M0)               r4.7<1>:d     r4.7<0;1,0>:d     1:w
(W)     jmpi                                 L3408
L5280:
        join (8|M0)                          L14216
L5296:
        sync.allrd                           ($14,$15)
(W)     mov (8|M0)               r7.0<1>:ud    0xFF800000:ud                              {F@1}
        mov (8|M0)               r7.0<1>:f     r30.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r6.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5456                  L5456
L5432:
        mov (8|M0)               r6.0<1>:f     r4.1<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r114    r6:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
L5456:
        join (8|M0)                          L14216
L5472:
(W)     mov (8|M0)               r7.0<1>:ud    0xFF800000:ud
        mov (8|M0)               r7.0<1>:f     r31.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (4|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r6.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5624                  L5624
L5600:
        mov (8|M0)               r6.0<1>:f     r4.1<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r113    r6:1    0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
L5624:
        join (8|M0)                          L14216
L5640:
(W)     mov (8|M0)               r7.0<1>:ud    0xFF800000:ud
        mov (8|M0)               r7.0<1>:f     r32.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (4|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r6.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5792                  L5792
L5768:
        mov (8|M0)               r6.0<1>:f     r4.1<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r112    r6:1    0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
L5792:
        join (8|M0)                          L14216
L5808:
(W)     mov (8|M0)               r7.0<1>:ud    0xFF800000:ud
        mov (8|M0)               r7.0<1>:f     r33.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (4|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r6.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5960                  L5960
L5936:
        mov (8|M0)               r6.0<1>:f     r4.1<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r111    r6:1    0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
L5960:
        join (8|M0)                          L14216
L5976:
(W)     mov (8|M0)               r7.0<1>:ud    0xFF800000:ud
        mov (8|M0)               r7.0<1>:f     r34.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (4|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r6.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6128                  L6128
L6104:
        mov (8|M0)               r6.0<1>:f     r4.1<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r110    r6:1    0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
L6128:
        join (8|M0)                          L14216
L6144:
(W)     mov (8|M0)               r7.0<1>:ud    0xFF800000:ud
        mov (8|M0)               r7.0<1>:f     r35.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (4|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r6.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6296                  L6296
L6272:
        mov (8|M0)               r6.0<1>:f     r4.1<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r109    r6:1    0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
L6296:
        join (8|M0)                          L14216
L6312:
(W)     mov (8|M0)               r7.0<1>:ud    0xFF800000:ud
        mov (8|M0)               r7.0<1>:f     r36.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (4|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r6.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6464                  L6464
L6440:
        mov (8|M0)               r6.0<1>:f     r4.1<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r108    r6:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
L6464:
        join (8|M0)                          L14216
L6480:
(W)     mov (8|M0)               r7.0<1>:ud    0xFF800000:ud
        mov (8|M0)               r7.0<1>:f     r37.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (4|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r6.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6632                  L6632
L6608:
        mov (8|M0)               r6.0<1>:f     r4.1<0;1,0>:f                    {Compacted,F@1}
        send.slm (8|M0)          null     r107    r6:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L6632:
        join (8|M0)                          L14216
L6648:
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r6       r38     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$5.dst}
(W)     mov (1|M0)               r6.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r6.10<1>:ub   r38.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(~f0.0) goto (8|M0)                          L6944                  L6944
L6760:
        send.slm (8|M0)          r10      r96     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.src}
        send.slm (8|M0)          r6       r106    null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w
        sync.nop                             null                             {Compacted,$8.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r10.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$5.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        sel (8|M0)    (ge)f0.0   r7.0<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    -r7.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               r10.0<1>:f    r87.1<0;1,0>:f    acc0.0<1;1,0>:f
        math.exp (8|M0)          r6.0<1>:f     r10.0<1;1,0>:f                   {@1,$5}
(f1.0)  mov (8|M0)               r6.0<1>:f     0.0:f                               {$5.dst}
        send.slm (8|M0)          null     r60     r6:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r96     r7:1    0x0            0x02000504           {$10} // wr:1+1, rd:0; store.slm.d32.a32
L6944:
        join (8|M0)                          L14216
L6960:
        sync.allrd                           ($5,$6)
(W)     send.slm (1|M0)          r6       r38     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$15.dst}
(W)     mov (1|M0)               r6.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r6.10<1>:ub   r38.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r4.1<1>:d     0:w
L7080:
(W)     shl (1|M0)               r4.3<1>:d     r4.1<0;1,0>:d     5:w               {I@1}
        sync.nop                             null                             {Compacted,$7.src}
        bfn.0xEA (8|M0)          r10.0<1>:ud   r4.3<0;0>:ud      r56.0<1;0>:ud     r5.2<0>:ud       {I@1} // s0|s1&s2
        sync.allrd                           ($12,$13,$14)
        or (8|M0)                r6.0<1>:d     r4.0<0;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@1}
        add (8|M0)               r12.0<1>:d    r46.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    268435456:d               {I@1}
(f1.0)  goto (8|M0)                          L7680                  L7680
L7208:
        add (8|M0)               acc0.0<1>:d   r45.0<1;1,0>:d    r10.0<1;1,0>:d
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w               {$10.src}
        send.slm (8|M0)          null     r12     r6:1    0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted,$9.src}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {$11} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r44.0<1;1,0>:d    r10.0<1;1,0>:d
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    r10.0<1;1,0>:d
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r42.0<1;1,0>:d    r10.0<1;1,0>:d
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w               {$1.src}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r41.0<1;1,0>:d    r10.0<1;1,0>:d
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w               {$2.src}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r40.0<1;1,0>:d    r10.0<1;1,0>:d
        add (8|M0)               r10.0<1>:d    r39.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@2}
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    268435456:d               {I@2}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@2,$13} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L7680                  L8800
L7680:
        join (8|M0)                          L8800
L7696:
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          r11      r12     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r6       r59     null:0  0x0            0x02403500           {$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    -r6.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r6.0<1>:f     r11.0<1;1,0>:f                   {@1,$8}
        send.slm (8|M0)          null     r12     r6:1    0x0            0x02000504           {$8} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r45.0<1;1,0>:d    r10.0<1;1,0>:d   {I@3}
        add (8|M0)               acc2.0<1>:d   r44.0<1;1,0>:d    r10.0<1;1,0>:d
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   2:w
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   2:w               {$8.src}
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    268435456:d               {I@2}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    268435456:d               {I@2}
        send.slm (8|M0)          r6       r11     null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     -r7.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               acc2.0<1>:d   r43.0<1;1,0>:d    r10.0<1;1,0>:d
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2:w               {F@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r6.0<1>:f     r6.0<1;1,0>:f                    {$10}
        send.slm (8|M0)          null     r11     r6:1    0x0            0x02000504           {$10} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r41.0<1;1,0>:d    r10.0<1;1,0>:d
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   2:w               {$10.src}
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    268435456:d               {I@1}
        send.slm (8|M0)          r13      r12     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r13.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r6.0<1>:f     r13.0<1;1,0>:f                   {@1,$14}
        send.slm (8|M0)          null     r12     r6:1    0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r42.0<1;1,0>:d    r10.0<1;1,0>:d
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   2:w               {$14.src}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    268435456:d               {I@1}
        send.slm (8|M0)          r8       r7      null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     -r9.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r6.0<1>:f     r8.0<1;1,0>:f                    {@1,$0}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r9       r12     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r6       r58     null:0  0x0            0x02302500           {$2} // wr:1+0, rd:3; load.slm.d32x3.a32
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     -r6.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r6.0<1>:f     r9.0<1;1,0>:f                    {@1,$3}
        send.slm (8|M0)          null     r12     r6:1    0x0            0x02000504           {$3} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r39.0<1;1,0>:d    r10.0<1;1,0>:d
        shl (8|M0)               r9.0<1>:d     acc0.0<1;1,0>:d   2:w
        send.slm (8|M0)          r6       r11     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     -r7.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               acc2.0<1>:d   r40.0<1;1,0>:d    r10.0<1;1,0>:d
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2:w               {F@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435456:d               {I@1}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r6.0<1>:f     r6.0<1;1,0>:f                    {$4}
        send.slm (8|M0)          null     r11     r6:1    0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     268435456:d
        send.slm (8|M0)          r11      r7      null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f
        sync.nop                             null                             {Compacted,$4.src}
        math.exp (8|M0)          r6.0<1>:f     r11.0<1;1,0>:f                   {@1,$8}
        sync.nop                             null                             {Compacted,$8.dst}
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {$12} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r7       r10     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r8       r57     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     -r8.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
        sync.nop                             null                             {Compacted,$3.src}
        math.exp (8|M0)          r12.0<1>:f    r7.0<1;1,0>:f                    {@1,$15}
L8800:
        join (8|M0)                          L8896
L8816:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.1<0;1,0>:ud    0x3:uw
        sync.nop                             null                             {Compacted,$15.dst}
        send.slm (8|M0)          null     r10     r12:1   0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L8896                  L8896
L8872:
(W)     add (1|M0)               r4.1<1>:d     r4.1<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L7080
L8896:
        join (8|M0)                          L14216
L8912:
        sync.allrd                           ($12,$13)
(W)     send.slm (1|M0)          r6       r38     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$9.dst}
(W)     mov (1|M0)               r6.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r6.10<1>:ub   r38.11<0;1,0>:ub
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        sync.nop                             null                             {Compacted,$15.dst}
        send.slm (8|M0)          r14      r95     null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r13      r60     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$11.dst}
        mov (8|M0)               r6.0<2>:hf    r15.0<1;1,0>:f                   {$14.src}
        mov (8|M0)               r11.0<2>:hf   r14.0<1;1,0>:f
        mov (8|M0)               r11.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r6.0<2>:hf    r17.0<1;1,0>:f                   {I@1}
        mov (8|M0)               r7.0<2>:hf    r16.0<1;1,0>:f                   {$10.src}
        mov (8|M0)               r7.1<2>:uw    r6.0<2;1,0>:uw                   {A@1}
        send.slm (8|M0)          null     r95     r11:1   0x0            0x02000504           {$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r105    r7:1    0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r18      r94     null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r6.0<2>:hf    r19.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r11.0<2>:hf   r18.0<1;1,0>:f                   {$1.src}
        mov (8|M0)               r11.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r6.0<2>:hf    r21.0<1;1,0>:f                   {I@1}
        mov (8|M0)               r7.0<2>:hf    r20.0<1;1,0>:f                   {$2.src}
        mov (8|M0)               r7.1<2>:uw    r6.0<2;1,0>:uw                   {A@1}
        send.slm (8|M0)          null     r94     r11:1   0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r104    r7:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r22      r93     null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r6.0<2>:hf    r23.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r11.0<2>:hf   r22.0<1;1,0>:f                   {$4.src}
        mov (8|M0)               r11.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r6.0<2>:hf    r25.0<1;1,0>:f                   {I@1}
        mov (8|M0)               r7.0<2>:hf    r24.0<1;1,0>:f                   {$6.src}
        mov (8|M0)               r7.1<2>:uw    r6.0<2;1,0>:uw                   {A@1}
        send.slm (8|M0)          null     r93     r11:1   0x0            0x02000504           {$12} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r103    r7:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r14      r92     null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r6.0<2>:hf    r15.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r11.0<2>:hf   r14.0<1;1,0>:f                   {$12.src}
        mov (8|M0)               r11.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r6.0<2>:hf    r17.0<1;1,0>:f                   {I@1}
        mov (8|M0)               r7.0<2>:hf    r16.0<1;1,0>:f                   {$5.src}
        mov (8|M0)               r7.1<2>:uw    r6.0<2;1,0>:uw                   {A@1}
        send.slm (8|M0)          null     r92     r11:1   0x0            0x02000504           {$13} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r102    r7:1    0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r10      r62     null:0  0x0            0x02201500           {$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r18      r91     null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$0.dst}
        mov (8|M0)               r14.0<2>:hf   r18.0<1;1,0>:f                   {$9.dst}
        add (8|M0)               r12.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f  {$15.dst}
        mov (8|M0)               r6.0<2>:hf    r19.0<1;1,0>:f
        mov (8|M0)               r7.0<2>:hf    r20.0<1;1,0>:f                   {$15.src}
        mov (8|M0)               r14.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r6.0<2>:hf    r21.0<1;1,0>:f                   {I@1}
        send.slm (8|M0)          null     r91     r14:1   0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r7.1<2>:uw    r6.0<2;1,0>:uw                   {F@1}
        add (8|M0)               acc0.0<1>:f   r18.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r101    r7:1    0x0            0x02000504           {$11} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r22      r90     null:0  0x0            0x02403500           {$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        mov (8|M0)               r6.0<2>:hf    r23.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r14.0<2>:hf   r22.0<1;1,0>:f                   {$14.src}
        mov (8|M0)               r14.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r6.0<2>:hf    r25.0<1;1,0>:f                   {I@1}
        mov (8|M0)               r7.0<2>:hf    r24.0<1;1,0>:f                   {$11.src}
        mov (8|M0)               r7.1<2>:uw    r6.0<2;1,0>:uw                   {A@1}
        send.slm (8|M0)          null     r90     r14:1   0x0            0x02000504           {$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r100    r7:1    0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r26      r89     null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r6.0<2>:hf    r27.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r14.0<2>:hf   r26.0<1;1,0>:f                   {$1.src}
        mov (8|M0)               r14.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r6.0<2>:hf    r29.0<1;1,0>:f                   {I@1}
        mov (8|M0)               r7.0<2>:hf    r28.0<1;1,0>:f                   {$2.src}
        mov (8|M0)               r7.1<2>:uw    r6.0<2;1,0>:uw                   {A@1}
        send.slm (8|M0)          null     r89     r14:1   0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r99     r7:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r15      r88     null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$8.dst}
        mov (8|M0)               r6.0<2>:hf    r16.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r14.0<2>:hf   r15.0<1;1,0>:f                   {$4.src}
        mov (8|M0)               r14.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r6.0<2>:hf    r18.0<1;1,0>:f                   {I@1}
        mov (8|M0)               r7.0<2>:hf    r17.0<1;1,0>:f                   {$6.src}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r7.1<2>:uw    r6.0<2;1,0>:uw                   {A@2}
        mul (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          null     r88     r14:1   0x0            0x02000504           {$12} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r13.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r98     r7:1    0x0            0x02000504           {$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r62     r12:2   0x0            0x02001504           {A@1,$10} // wr:1+2, rd:0; store.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r7       r38     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r6.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r6.10<1>:ub   r38.11<0;1,0>:ub
(W)     mov (8|M0)               null<1>:ud    r7.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        send.slm (8|M0)          r34      r116    null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r115    null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     shr (1|M0)               r4.1<1>:ud    r4.0<0;1,0>:ud    4:w
(W)     mov (1|M0)               r4.3<1>:d     0:w
        mov (8|M0)               r14.0<1>:ud   0x0:ud                              {$12.src}
        mov (8|M0)               r15.0<1>:ud   0x0:ud
        mov (8|M0)               r16.0<1>:ud   0x0:ud
        mov (8|M0)               r17.0<1>:ud   0x0:ud
        mov (8|M0)               r18.0<1>:ud   0x0:ud
        mov (8|M0)               r19.0<1>:ud   0x0:ud
        mov (8|M0)               r20.0<1>:ud   0x0:ud
        mov (8|M0)               r21.0<1>:ud   0x0:ud
        mul (8|M0)               r63.0<1>:f    r63.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r64.0<1>:f    r64.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r68.0<1>:f    r68.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r69.0<1>:f    r69.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r70.0<1>:f    r70.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted}
L10928:
(W)     or (1|M0)                r4.4<1>:d     r4.1<0;1,0>:d     r4.3<0;1,0>:d    {I@7}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.4<1>:d     r87.0<0;1,0>:d    r4.4<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.3<0;1,0>:ud    0x7:uw
(W)     mad (1|M0)               r4.4<1>:d     r5.5<0;0>:d       r4.4<0;0>:d       9:w               {I@2}
(W)     shl (1|M0)               r4.4<1>:d     r4.4<0;1,0>:d     8:w               {I@1}
(W)     add (1|M0)               r22.0<1>:d    r4.2<0;1,0>:d     r4.4<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.4<1>:d     r4.3<0;1,0>:d     4:w
        sync.allrd                           ($14,$15)
(W)     send.ugm (1|M0)          r6       r22     null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        or (8|M0)                acc0.0<1>:d   r4.4<0;1,0>:d     r54.0<1;1,0>:d   {I@1}
(W)     add (1|M0)               r22.0<1>:ud   r22.0<0;1,0>:ud   0x80:uw              {$11.src}
        add (8|M0)               acc2.0<1>:d   r46.0<1;1,0>:d    acc0.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.ugm (1|M0)          r10      r22     null:0  a0.0        0x2240E500           {ExBSO,A@2,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r119     r117    null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r45.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w               {$1.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r120     r117    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r44.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w               {$2.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r121     r117    null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r43.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w               {$3.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r122     r117    null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r42.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w               {$4.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r123     r117    null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r41.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w               {$6.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r124     r117    null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r40.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w               {$8.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r125     r117    null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r39.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc0.0<1;1,0>:d   2:w               {$12.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r126     r117    null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$6,$8,$11,$12)
        dpas.8x8 (8|M0)          r14:f         r14:f             r6:hf             r119.0:hf        {$14}
(~f1.0) goto (8|M0)                          L11728                  L11728
L11704:
(W)     add (1|M0)               r4.3<1>:d     r4.3<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L10928
L11728:
        join (8|M0)                          L14216
L11744:
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               r63.0<1>:f    r63.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r64.0<1>:f    r64.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r68.0<1>:f    r68.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r69.0<1>:f    r69.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r70.0<1>:f    r70.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r71.0<1>:f    r71.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r72.0<1>:f    r72.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r73.0<1>:f    r73.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r4.3<1>:d     0:w
        mov (8|M0)               r14.0<1>:ud   0x0:ud
        mov (8|M0)               r15.0<1>:ud   0x0:ud
        mov (8|M0)               r16.0<1>:ud   0x0:ud
        mov (8|M0)               r17.0<1>:ud   0x0:ud
        mov (8|M0)               r18.0<1>:ud   0x0:ud
        mov (8|M0)               r19.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r20.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r21.0<1>:ud   0x0:ud                              {F@7}
L12024:
(W)     or (1|M0)                r4.4<1>:d     r4.1<0;1,0>:d     r4.3<0;1,0>:d    {I@7}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.4<1>:d     r87.0<0;1,0>:d    r4.4<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.3<0;1,0>:ud    0x7:uw
(W)     mad (1|M0)               r4.4<1>:d     r5.7<0;0>:d       r4.4<0;0>:d       9:w               {I@2}
(W)     shl (1|M0)               r4.4<1>:d     r4.4<0;1,0>:d     8:w               {I@1}
(W)     add (1|M0)               r22.0<1>:d    r4.2<0;1,0>:d     r4.4<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.4<1>:d     r4.3<0;1,0>:d     4:w
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.ugm (1|M0)          r6       r22     null:0  a0.0        0x2240E500           {ExBSO,A@2,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        or (8|M0)                acc0.0<1>:d   r4.4<0;1,0>:d     r54.0<1;1,0>:d   {I@1}
(W)     add (1|M0)               r22.0<1>:ud   r22.0<0;1,0>:ud   0x80:uw              {$0.src}
        add (8|M0)               acc2.0<1>:d   r46.0<1;1,0>:d    acc0.0<1;1,0>:d
(W)     send.ugm (1|M0)          r10      r22     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r119     r117    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r45.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w               {$2.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r120     r117    null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r44.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w               {$3.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r121     r117    null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r43.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w               {$4.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r122     r117    null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r42.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w               {$6.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r123     r117    null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r41.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w               {$10.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r124     r117    null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r40.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w               {$8.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r125     r117    null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r39.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r117.0<1>:d   acc0.0<1;1,0>:d   2:w               {$13.src}
        add (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   268435456:d               {I@1}
        send.slm (8|M0)          r126     r117    null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$1,$2,$3,$4,$6,$8,$10,$13,$15)
        dpas.8x8 (8|M0)          r14:f         r14:f             r6:hf             r119.0:hf        {$11}
(~f1.0) goto (8|M0)                          L12808                  L12808
L12784:
(W)     add (1|M0)               r4.3<1>:d     r4.3<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L12024
L12808:
        join (8|M0)                          L14216
L12824:
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               r71.0<1>:f    r71.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r72.0<1>:f    r72.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r73.0<1>:f    r73.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r37.0<1>:f    r82.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r34.0<1>:f    r85.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r35.0<1>:f    r84.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    r83.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r30.0<1>:f    r86.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted}
(f1.1)  goto (8|M0)                          L13088                  L13088
L12976:
        mov (8|M0)               r14.0<1>:ud   0x0:ud
        mov (8|M0)               r15.0<1>:ud   0x0:ud
        mov (8|M0)               r16.0<1>:ud   0x0:ud
        mov (8|M0)               r17.0<1>:ud   0x0:ud
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L13088                  L14000
L13088:
        join (8|M0)                          L14000
L13104:
(W)     mov (1|M0)               r4.3<1>:d     0:w
        mov (8|M0)               r14.0<1>:ud   0x0:ud
        mov (8|M0)               r15.0<1>:ud   0x0:ud
        mov (8|M0)               r16.0<1>:ud   0x0:ud
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
L13208:
(W)     or (1|M0)                r4.4<1>:d     r4.1<0;1,0>:d     r4.3<0;1,0>:d    {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.4<1>:d     r87.0<0;1,0>:d    r4.4<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.3<0;1,0>:ud    0x7:uw
(W)     mad (1|M0)               r4.4<1>:d     r5.6<0;0>:d       r4.4<0;0>:d       9:w               {I@2}
(W)     shl (1|M0)               r4.4<1>:d     r4.4<0;1,0>:d     8:w               {I@1}
(W)     add (1|M0)               r22.0<1>:d    r4.2<0;1,0>:d     r4.4<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.4<1>:d     r4.3<0;1,0>:d     4:w
        sync.nop                             null                             {Compacted,$5.src}
// Only threads with thread % 4 == 0 run this loop. The other thread of an EU pair runs it with its lanes off, where (W) loads
// would fetch a tenth head past the last block: without (W) it sends nothing.
        send.ugm (1|M0)          r6       r22     null:0  a0.0        0x2240E500           {ExBSO,A@2,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        or (8|M0)                acc0.0<1>:d   r4.4<0;1,0>:d     r54.0<1;1,0>:d   {I@1}
(W)     add (1|M0)               r22.0<1>:ud   r22.0<0;1,0>:ud   0x80:uw              {$14.src}
        add (8|M0)               acc2.0<1>:d   r46.0<1;1,0>:d    acc0.0<1;1,0>:d
        send.ugm (1|M0)          r10      r22     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        shl (8|M0)               r31.0<1>:d    acc2.0<1;1,0>:d   2:w
        add (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    268435456:d               {I@1}
        send.slm (8|M0)          r119     r31     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r45.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r31.0<1>:d    acc2.0<1;1,0>:d   2:w               {$9.src}
        add (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    268435456:d               {I@1}
        send.slm (8|M0)          r120     r31     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r44.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r31.0<1>:d    acc2.0<1;1,0>:d   2:w               {$0.src}
        add (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    268435456:d               {I@1}
        send.slm (8|M0)          r121     r31     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r43.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r31.0<1>:d    acc2.0<1;1,0>:d   2:w               {$1.src}
        add (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    268435456:d               {I@1}
        send.slm (8|M0)          r122     r31     null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r42.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r31.0<1>:d    acc2.0<1;1,0>:d   2:w               {$2.src}
        add (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    268435456:d               {I@1}
        send.slm (8|M0)          r123     r31     null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r41.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r31.0<1>:d    acc2.0<1;1,0>:d   2:w               {$3.src}
        add (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    268435456:d               {I@1}
        send.slm (8|M0)          r124     r31     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r40.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r31.0<1>:d    acc2.0<1;1,0>:d   2:w               {$4.src}
        add (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    268435456:d               {I@1}
        send.slm (8|M0)          r125     r31     null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r39.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r31.0<1>:d    acc0.0<1;1,0>:d   2:w               {$6.src}
        add (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    268435456:d               {I@1}
        send.slm (8|M0)          r126     r31     null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$1,$2,$3,$4,$6,$7,$9,$10,$14)
        dpas.8x8 (8|M0)          r14:f         r14:f             r6:hf             r119.0:hf        {$5}
(~f1.0) goto (8|M0)                          L14000                  L14000
L13976:
(W)     add (1|M0)               r4.3<1>:d     r4.3<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L13208
L14000:
        join (8|M0)                          L14216
L14016:
        add (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               r82.0<1>:f    r37.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               r83.0<1>:f    r36.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               r84.0<1>:f    r35.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               r85.0<1>:f    r34.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               r86.0<1>:f    r30.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
(W)     send.slm (1|M0)          r6       r38     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$8.dst}
(W)     mov (1|M0)               r6.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r6.10<1>:ub   r38.11<0;1,0>:ub
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     add (1|M0)               r4.0<1>:d     r4.0<0;1,0>:d     128:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(f1.0)  goto.b (8|M0)                        L14216                  L3304
L14216:
        join (8|M0)                          L14232
L14232:
        cmp (8|M0)    (eq)f0.0   null<1>:d     r97.0<1;1,0>:d    0:w               {Compacted}
(~f0.0) goto (8|M0)                          L14544                  L14544
L14256:
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r3.0<1;1,0>:d
        sync.allrd                           ($5,$7,$11,$14)
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   5:w               {$15.dst}
        add (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    17664:w               {I@1}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.allrd                           ($6,$10,$12)
        send.slm (8|M0)          r6       r10     null:0  0x0            0x02403500           {A@1,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    17680:w               {$13.src}
        sync.allwr                           ($5,$14,$15)
        send.slm (8|M0)          r14      r10     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc2.0<1>:f   r6.0<1;1,0>:f     0.0:f               {Compacted,$13.dst}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {F@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     17536:w
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@1,$15}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r6      r11:1   0x0            0x02000504           {$15} // wr:1+1, rd:0; store.slm.d32.a32
L14544:
        join (8|M0)                          L14560
L14560:
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$13,$14,$15)
(W)     send.slm (1|M0)          r6       r38     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$12.dst}
(W)     mov (1|M0)               r6.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r6.10<1>:ub   r38.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r61.0<1;1,0>:ud   r4.6<0;1,0>:ud
(W)     mul (1|M0)               r4.1<1>:d     r38.6<0;1,0>:d    72:w
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    31:w               {Compacted}
        shl (8|M0)               r13.0<1>:d    r97.0<1;1,0>:d    3:w               {Compacted}
        sync.allwr                           ($5,$11,$14,$15)
        add (8|M0)               r14.0<1>:d    r4.1<0;1,0>:d     acc0.0<1;1,0>:d  {I@3}
(W)     mov (1|M0)               r4.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(~f0.1) goto (8|M0)                          L14944                  L14944
L14768:
        sync.allrd                           ($10,$15)
        shl (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,$8.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     17536:w               {I@2}
        sync.nop                             null                             {Compacted,$0.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r63.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$1.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r61.0<1;0>:d      1152:w
        mov (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:uw                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r6.0<1>:d     r5.1<0;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000B04           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L14944:
        join (8|M0)                          L14960
L14960:
        sync.nop                             null                             {Compacted,$7.src}
        or (8|M0)                r12.0<1>:d    r61.0<1;1,0>:d    1:w               {Compacted,$15.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r4.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(~f1.1) goto (8|M0)                          L15192                  L15192
L15016:
        sync.allrd                           ($2,$10,$15)
        shl (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,$8.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     17540:w               {I@2}
        sync.nop                             null                             {Compacted,$0.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r64.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$3.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r12.0<1;0>:d      1152:w
        mov (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:uw                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r6.0<1>:d     r5.1<0;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L15192:
        join (8|M0)                          L15208
L15208:
        or (8|M0)                r11.0<1>:d    r61.0<1;1,0>:d    2:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r4.4<1>:uw    f0.1<0;1,0>:uw
(~f0.1) goto (8|M0)                          L15440                  L15440
L15264:
        sync.allrd                           ($2,$4,$10,$15)
        shl (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,$8.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     17544:w               {I@2}
        sync.nop                             null                             {Compacted,$0.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r65.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$5.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r11.0<1;0>:d      1152:w
        mov (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:uw                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r6.0<1>:d     r5.1<0;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L15440:
        join (8|M0)                          L15456
L15456:
        or (8|M0)                r10.0<1>:d    r61.0<1;1,0>:d    3:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r4.5<1>:uw    f1.1<0;1,0>:uw
(~f1.1) goto (8|M0)                          L15688                  L15688
L15512:
        sync.allrd                           ($2,$4,$6,$10,$15)
        shl (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,$8.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     17548:w               {I@2}
        sync.nop                             null                             {Compacted,$0.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r66.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$7.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r10.0<1;0>:d      1152:w
        mov (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:uw                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r6.0<1>:d     r5.1<0;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000B04           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L15688:
        join (8|M0)                          L15704
L15704:
        or (8|M0)                r9.0<1>:d     r61.0<1;1,0>:d    4:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r4.6<1>:uw    f0.1<0;1,0>:uw
(~f0.1) goto (8|M0)                          L15936                  L15936
L15760:
        sync.allrd                           ($2,$4,$6,$9,$10,$15)
        shl (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,$8.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     17552:w               {I@2}
        sync.nop                             null                             {Compacted,$0.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r67.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$11.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r9.0<1;0>:d       1152:w
        mov (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:uw                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r6.0<1>:d     r5.1<0;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000B04           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L15936:
        join (8|M0)                          L15952
L15952:
        or (8|M0)                r8.0<1>:d     r61.0<1;1,0>:d    5:w               {Compacted,$8.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L16168                  L16168
L15992:
        sync.allrd                           ($2,$4,$6,$9,$12,$15)
        shl (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,$10.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     17556:w               {I@2}
        sync.nop                             null                             {Compacted,$0.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r68.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$14.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r8.0<1;0>:d       1152:w
        mov (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:uw                   {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r6.0<1>:d     r5.1<0;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r6      r7:1    a0.0        0x22000B04           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L16168:
        join (8|M0)                          L16184
L16184:
        sync.allrd                           ($1,$2,$4,$6,$9,$12,$15)
        or (8|M0)                r7.0<1>:d     r61.0<1;1,0>:d    6:w               {Compacted,$10.src}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L16400                  L16400
L16240:
        shl (8|M0)               r15.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    17560:w               {I@2}
        sync.nop                             null                             {Compacted,$0.src}
        send.slm (8|M0)          r6       r15     null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r6.0<1>:f     r69.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$3.dst}
        mov (8|M0)               r15.0<1>:hf   r6.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r7.0<1;0>:d       1152:w
        mov (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:uw                  {F@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r6.0<1>:d     r5.1<0;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r6      r15:1   a0.0        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L16400:
        join (8|M0)                          L16416
L16416:
        sync.nop                             null                             {Compacted,$4.src}
        or (8|M0)                r6.0<1>:d     r61.0<1;1,0>:d    7:w               {Compacted,$0.src}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L16624                  L16624
L16464:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw
        mad (8|M0)               acc2.0<1>:d   r14.0<1;0>:d      r6.0<1;0>:d       1152:w
        add (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   17564:w
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   1:w
        add (8|M0)               r14.0<1>:d    r5.1<0;1,0>:d     r14.0<1;1,0>:d   {Compacted,I@1}
        mul (8|M0)               r15.0<1>:f    r70.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$5.dst}
        mov (8|M0)               r15.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r14     r15:1   a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L16624:
        join (8|M0)                          L16640
L16640:
(W)     mov (1|M0)               r4.4<1>:d     32:w
(W)     mov (1|M0)               f1.1<1>:uw    r4.0<0;1,0>:uw
        sync.nop                             null                             {Compacted,$6.src}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r56.0<1;0>:ud     r5.2<0;0>:ud      r4.4<0>:ud       {I@2} // s0&s1|s2
        add (8|M0)               r14.0<1>:d    r4.1<0;1,0>:d     r14.0<1;1,0>:d   {Compacted,I@1}
(~f1.1) goto (8|M0)                          L16872                  L16872
L16720:
        shl (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    17536:w               {I@2}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r71.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$7.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r61.0<1;0>:d      1152:w
        mov (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:uw                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   1:w
        add (8|M0)               r15.0<1>:d    r5.1<0;1,0>:d     r15.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000B04           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L16872:
        join (8|M0)                          L16888
L16888:
(W)     mov (1|M0)               f1.1<1>:uw    r4.1<0;1,0>:uw
(~f1.1) goto (8|M0)                          L17072                  L17072
L16920:
        shl (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    17540:w               {I@2}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r72.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$9.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r12.0<1;0>:d      1152:w
        mov (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:uw                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   1:w
        add (8|M0)               r15.0<1>:d    r5.1<0;1,0>:d     r15.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000B04           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L17072:
        join (8|M0)                          L17088
L17088:
(W)     mov (1|M0)               f1.1<1>:uw    r4.4<0;1,0>:uw
(~f1.1) goto (8|M0)                          L17280                  L17280
L17120:
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    17544:w               {I@2}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r73.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$11.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r11.0<1;0>:d      1152:w
        mov (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:uw                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   1:w
        add (8|M0)               r15.0<1>:d    r5.1<0;1,0>:d     r15.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000B04           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L17280:
        join (8|M0)                          L17296
L17296:
(W)     mov (1|M0)               f1.1<1>:uw    r4.5<0;1,0>:uw
(~f1.1) goto (8|M0)                          L17496                  L17496
L17328:
        sync.allrd                           ($10,$12)
        shl (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    17548:w               {I@2}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r74.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$14.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r10.0<1;0>:d      1152:w
        mov (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:uw                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   1:w
        add (8|M0)               r15.0<1>:d    r5.1<0;1,0>:d     r15.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000B04           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L17496:
        join (8|M0)                          L17512
L17512:
(W)     mov (1|M0)               f1.1<1>:uw    r4.6<0;1,0>:uw
(~f1.1) goto (8|M0)                          L17712                  L17712
L17544:
        sync.allrd                           ($10,$12,$15)
        shl (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    17552:w               {I@2}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r75.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$0.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r9.0<1;0>:d       1152:w
        mov (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:uw                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   1:w
        add (8|M0)               r15.0<1>:d    r5.1<0;1,0>:d     r15.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000B04           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L17712:
        join (8|M0)                          L17728
L17728:
(~f1.0) goto (8|M0)                          L17912                  L17912
L17744:
        sync.allrd                           ($1,$10,$12,$15)
        shl (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    17556:w               {I@2}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r76.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$2.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r8.0<1;0>:d       1152:w
        mov (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:uw                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   1:w
        add (8|M0)               r15.0<1>:d    r5.1<0;1,0>:d     r15.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000B04           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L17912:
        join (8|M0)                          L17928
L17928:
(~f0.1) goto (8|M0)                          L18112                  L18112
L17944:
        sync.allrd                           ($1,$3,$10,$12,$15)
        shl (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    17560:w               {I@2}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r77.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$4.dst}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r14.0<1;0>:d      r7.0<1;0>:d       1152:w
        mov (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:uw                  {F@1}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   1:w
        add (8|M0)               r15.0<1>:d    r5.1<0;1,0>:d     r15.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000B04           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L18112:
        join (8|M0)                          L18128
L18128:
(~f0.0) goto (8|M0)                          L18320                  L18320
L18144:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw
        mad (8|M0)               acc2.0<1>:d   r14.0<1;0>:d      r6.0<1;0>:d       1152:w
        sync.allrd                           ($1,$3,$5,$10,$12,$15)
        add (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   17564:w               {$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r15      r16     null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   1:w
        add (8|M0)               r14.0<1>:d    r5.1<0;1,0>:d     r14.0<1;1,0>:d   {Compacted,I@1}
        mul (8|M0)               r15.0<1>:f    r78.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$6.dst}
        mov (8|M0)               r15.0<1>:hf   r15.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r14     r15:1   a0.0        0x22000B04           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L18320:
        join (8|M0)                          L18336
L18336:
        or (8|M0)                r14.0<1>:d    r13.0<1;1,0>:d    64:w               {Compacted,$7.src}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r14.0<1;1,0>:ud   0x48:uw              {I@1}
(~f1.1) goto (8|M0)                          L20000                  L20000
L18376:
(W)     mov (1|M0)               r4.4<1>:d     64:w
(W)     mov (1|M0)               f1.1<1>:uw    r4.0<0;1,0>:uw
        bfn.0xFE (8|M0)          r3.0<1>:ud    r13.0<1;0>:ud     r4.4<0;0>:ud      r3.0<1>:ud       {I@2} // s0|s1|s2
        add (8|M0)               r3.0<1>:d     r4.1<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
(~f1.1) goto (8|M0)                          L18600                  L18600
L18448:
        shl (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    17536:w               {I@2}
        send.slm (8|M0)          r13      r14     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r13.0<1>:f    r79.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$9.dst}
        mov (8|M0)               r14.0<1>:hf   r13.0<1;1,0>:f                   {F@1}
        mad (8|M0)               acc0.0<1>:d   r3.0<1;0>:d       r61.0<1;0>:d      1152:w
        mov (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:uw                  {F@1}
        shl (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   1:w
        add (8|M0)               r13.0<1>:d    r5.1<0;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r13     r14:1   a0.0        0x22000B04           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L18600:
        join (8|M0)                          L20000
L18616:
(W)     mov (1|M0)               f1.1<1>:uw    r4.1<0;1,0>:uw
(~f1.1) goto (8|M0)                          L18800                  L18800
L18648:
        shl (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,$11.src}
        mad (8|M0)               acc0.0<1>:d   r3.0<1;0>:d       r12.0<1;0>:d      1152:w
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    17540:w               {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r13      r14     null:0  0x0            0x02100500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   1:w
        add (8|M0)               r12.0<1>:d    r5.1<0;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@1}
        mul (8|M0)               r13.0<1>:f    r80.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$14.dst}
        mov (8|M0)               r13.0<1>:hf   r13.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r12     r13:1   a0.0        0x22000B04           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L18800:
        join (8|M0)                          L20000
L18816:
(W)     mov (1|M0)               f1.1<1>:uw    r4.4<0;1,0>:uw
(~f1.1) goto (8|M0)                          L19008                  L19008
L18848:
        sync.nop                             null                             {Compacted,$0.src}
        shl (8|M0)               r13.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,$11.src}
        mad (8|M0)               acc0.0<1>:d   r3.0<1;0>:d       r11.0<1;0>:d      1152:w
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    17544:w               {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r12      r13     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   1:w
        add (8|M0)               r11.0<1>:d    r5.1<0;1,0>:d     r11.0<1;1,0>:d   {Compacted,I@1}
        mul (8|M0)               r12.0<1>:f    r81.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$2.dst}
        mov (8|M0)               r12.0<1>:hf   r12.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r11     r12:1   a0.0        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L19008:
        join (8|M0)                          L20000
L19024:
(W)     mov (1|M0)               f1.1<1>:uw    r4.5<0;1,0>:uw
(~f1.1) goto (8|M0)                          L19216                  L19216
L19056:
        sync.nop                             null                             {Compacted,$4.src}
        shl (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,$0.src}
        mad (8|M0)               acc0.0<1>:d   r3.0<1;0>:d       r10.0<1;0>:d      1152:w
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    17548:w               {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r11      r12     null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   1:w
        add (8|M0)               r10.0<1>:d    r5.1<0;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@1}
        mul (8|M0)               r11.0<1>:f    r82.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$6.dst}
        mov (8|M0)               r11.0<1>:hf   r11.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r10     r11:1   a0.0        0x22000B04           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L19216:
        join (8|M0)                          L20000
L19232:
(W)     mov (1|M0)               f1.1<1>:uw    r4.6<0;1,0>:uw
(~f1.1) goto (8|M0)                          L19416                  L19416
L19264:
        shl (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,$7.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    17552:w               {I@2}
        send.slm (8|M0)          r4       r10     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r4.0<1>:f     r83.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,$9.dst}
        mov (8|M0)               r10.0<1>:hf   r4.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r3.0<1;0>:d       r9.0<1;0>:d       1152:w
        mov (8|M0)               r9.0<1>:ud    r10.0<1;1,0>:uw                  {F@1}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r4.0<1>:d     r5.1<0;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r9:1    a0.0        0x22000B04           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L19416:
        join (8|M0)                          L20000
L19432:
(~f1.0) goto (8|M0)                          L19600                  L19600
L19448:
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     17556:w               {I@2}
        send.slm (8|M0)          r4       r9      null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r4.0<1>:f     r84.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,$2.dst}
        mov (8|M0)               r9.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r3.0<1;0>:d       r8.0<1;0>:d       1152:w
        mov (8|M0)               r8.0<1>:ud    r9.0<1;1,0>:uw                   {F@1}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r4.0<1>:d     r5.1<0;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L19600:
        join (8|M0)                          L20000
L19616:
(~f0.1) goto (8|M0)                          L19792                  L19792
L19632:
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r4.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     17560:w               {I@2}
        send.slm (8|M0)          r2       r4      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r2.0<1>:f     r85.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$9.dst}
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r3.0<1;0>:d       r7.0<1;0>:d       1152:w
        mov (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r2.0<1>:d     r5.1<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000B04           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L19792:
        join (8|M0)                          L20000
L19808:
(~f0.0) goto (8|M0)                          L20000                  L20000
L19824:
        and (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    0xFFE0:uw
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($2,$6)
        add (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   17564:w               {$14.src}
        send.slm (8|M0)          r2       r4      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r2.0<1>:f     r86.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$9.dst}
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mad (8|M0)               acc0.0<1>:d   r3.0<1;0>:d       r6.0<1;0>:d       1152:w
        mov (8|M0)               r3.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r2.0<1>:d     r5.1<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L20000:
        join (8|M0)                          L20016
L20016:
(W)     mov (8|M0)               r112.0<1>:f   r38.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L20040:
(W)     mov (16|M0)              null<1>:ud    0x34EB10EB:ud
(W)     mov (16|M0)              null<1>:ud    0x399D070C:ud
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
