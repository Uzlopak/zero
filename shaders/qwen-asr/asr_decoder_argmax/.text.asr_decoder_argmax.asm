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
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.4<0;1,0>:d     0:w               {A@1}
(W)     mov (1|M0)               r3.1<1>:f     2.12908e-40:f                               {$1.dst}
        mov (8|M0)               r6.0<1>:d     r1.0<1;1,0>:uw
(W&f0.0) sel (1|M0)              r3.0<1>:d     r3.1<0;1,0>:d     9496:w               {F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r6.0<1;1,0>:ud   {I@1}
(f1.1)  goto (8|M0)                          L424                  L424
L384:
        mov (8|M0)               r7.0<1>:d     -1:w
        mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted}
        goto (8|M0)                          L424                  L936
L424:
        join (8|M0)                          L936
L440:
        mov (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d
        mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted}
        mov (8|M0)               r10.0<1>:d    -1:w
L480:
(f0.0)  goto (8|M0)                          L576                  L576
L496:
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r4.7<0;1,0>:d                    {A@1}
        add (8|M0)               r11.0<1>:d    r4.6<0;1,0>:d     r11.0<1;1,0>:d   {Compacted,I@2}
        send.ugm (8|M0)          r12      r11     null:0  a0.0        0x22201500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r14.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r7.0<1>:f     r13.0<1;1,0>:f                   {Compacted}
        goto (8|M0)                          L576                  L680
L576:
        join (8|M0)                          L680
L592:
        shl (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r4.7<0;1,0>:d                    {A@1}
        add (8|M0)               r15.0<1>:d    r4.6<0;1,0>:d     r15.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r16      r15     null:0  a0.0        0x22100B00           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        mov (8|M0)               r14.0<1>:d    r16.0<2;1,0>:uw                  {F@3}
L680:
        join (8|M0)                          L936
L696:
        shl (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted,I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r8.0<1;1,0>:f     r17.0<1;1,0>:f   {I@1}
(f1.0)  goto (8|M0)                          L816                  L816
L736:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    r10.0<1;1,0>:ud  {F@2}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r8.0<1;1,0>:f     r17.0<1;1,0>:f   {I@1}
(f0.1)  goto (8|M0)                          L816                  L816
L784:
        mov (8|M0)               r7.0<1>:d     r10.0<1;1,0>:d
        goto (8|M0)                          L816                  L840
L816:
        join (8|M0)                          L840
L832:
        mov (8|M0)               r8.0<1>:f     r17.0<1;1,0>:f                   {Compacted}
L840:
        join (8|M0)                          L936
L856:
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     256:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r18.0<1;1,0>:ud   r3.0<0;1,0>:ud   {A@1}
(~f0.1) goto (8|M0)                          L936                  L936
L896:
        mov (8|M0)               r9.0<1>:f     r18.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d
(W)     jmpi                                 L480
L936:
        join (8|M0)                          L952
L952:
        shl (8|M0)               r19.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r20.0<1>:d    r19.0<1;1,0>:d    1024:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@2}
        send.slm (8|M0)          null     r19     r8:1    0x0            0x02000504           {$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r7:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r21      r2      null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r22.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r22.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r21.0<1;1,0>:ud                  {$7.dst}
(W)     send.gtwy (1|M0)         null     r22     null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw
(~f1.1) goto (8|M0)                          L1440                  L1440
L1128:
        or (8|M0)                acc0.0<1>:d   r6.0<1;1,0>:d     128:w               {Compacted}
        send.slm (8|M0)          r26      r19     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r24.0<1>:d    acc0.0<1;1,0>:d   2:w
        send.slm (8|M0)          r25      r24     null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.dst}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r25.0<1;1,0>:f    r26.0<1;1,0>:f   {$9.dst}
(f1.0)  goto (8|M0)                          L1352                  L1352
L1224:
        cmp (8|M0)    (eq)f0.1   null<1>:f     r25.0<1;1,0>:f    r26.0<1;1,0>:f
(~f0.1) goto (8|M0)                          L1352                  L1440
L1256:
        or (8|M0)                r27.0<1>:d    r24.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r29      r20     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r28      r27     null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r28.0<1;1,0>:ud   r29.0<1;1,0>:ud  {$11.dst}
(~f0.0) goto (8|M0)                          L1352                  L1440
L1336:
        goto (8|M0)                          L1352                  L1392
L1352:
        join (8|M0)                          L1392
L1368:
        or (8|M0)                r30.0<1>:d    r24.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r28      r30     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
L1392:
        join (8|M0)                          L1440
L1408:
        send.slm (8|M0)          null     r19     r25:1   0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r28:1   0x0            0x02000504           {$13} // wr:1+1, rd:0; store.slm.d32.a32
L1440:
        join (8|M0)                          L1456
L1456:
(W)     send.slm (1|M0)          r31      r2      null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r32.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r32.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r31.0<1;1,0>:ud                  {$13.dst}
(W)     send.gtwy (1|M0)         null     r32     null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw
(~f1.1) goto (8|M0)                          L1888                  L1888
L1576:
        or (8|M0)                acc0.0<1>:d   r6.0<1;1,0>:d     64:w               {Compacted}
        send.slm (8|M0)          r36      r19     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r34.0<1>:d    acc0.0<1;1,0>:d   2:w
        send.slm (8|M0)          r35      r34     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r35.0<1;1,0>:f    r36.0<1;1,0>:f   {$0.dst}
(f1.0)  goto (8|M0)                          L1800                  L1800
L1672:
        cmp (8|M0)    (eq)f0.1   null<1>:f     r35.0<1;1,0>:f    r36.0<1;1,0>:f
(~f0.1) goto (8|M0)                          L1800                  L1888
L1704:
        or (8|M0)                r37.0<1>:d    r34.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r39      r20     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r38      r37     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r38.0<1;1,0>:ud   r39.0<1;1,0>:ud  {$3.dst}
(~f0.0) goto (8|M0)                          L1800                  L1888
L1784:
        goto (8|M0)                          L1800                  L1840
L1800:
        join (8|M0)                          L1840
L1816:
        or (8|M0)                r40.0<1>:d    r34.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r38      r40     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
L1840:
        join (8|M0)                          L1888
L1856:
        send.slm (8|M0)          null     r19     r35:1   0x0            0x02000504           {$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r38:1   0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
L1888:
        join (8|M0)                          L1904
L1904:
        sync.nop                             null                             {Compacted,$7.dst}
(W)     send.slm (1|M0)          r41      r2      null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r42.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r42.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r41.0<1;1,0>:ud                  {$13.dst}
(W)     send.gtwy (1|M0)         null     r42     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x20:uw
(~f1.1) goto (8|M0)                          L2344                  L2344
L2032:
        or (8|M0)                acc0.0<1>:d   r6.0<1;1,0>:d     32:w               {Compacted}
        send.slm (8|M0)          r46      r19     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r44.0<1>:d    acc0.0<1;1,0>:d   2:w
        send.slm (8|M0)          r45      r44     null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r45.0<1;1,0>:f    r46.0<1;1,0>:f   {$11.dst}
(f1.0)  goto (8|M0)                          L2256                  L2256
L2128:
        cmp (8|M0)    (eq)f0.1   null<1>:f     r45.0<1;1,0>:f    r46.0<1;1,0>:f
(~f0.1) goto (8|M0)                          L2256                  L2344
L2160:
        or (8|M0)                r47.0<1>:d    r44.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r49      r20     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r48      r47     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r48.0<1;1,0>:ud   r49.0<1;1,0>:ud  {$0.dst}
(~f0.0) goto (8|M0)                          L2256                  L2344
L2240:
        goto (8|M0)                          L2256                  L2296
L2256:
        join (8|M0)                          L2296
L2272:
        or (8|M0)                r50.0<1>:d    r44.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r48      r50     null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
L2296:
        join (8|M0)                          L2344
L2312:
        send.slm (8|M0)          null     r19     r45:1   0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r48:1   0x0            0x02000504           {$3} // wr:1+1, rd:0; store.slm.d32.a32
L2344:
        join (8|M0)                          L2360
L2360:
        sync.allwr                           ($3,$13)
(W)     send.slm (1|M0)          r51      r2      null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r52.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r52.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r51.0<1;1,0>:ud                  {$7.dst}
(W)     send.gtwy (1|M0)         null     r52     null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x10:uw
(~f1.1) goto (8|M0)                          L2808                  L2808
L2496:
        or (8|M0)                acc0.0<1>:d   r6.0<1;1,0>:d     16:w               {Compacted}
        send.slm (8|M0)          r56      r19     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r54.0<1>:d    acc0.0<1;1,0>:d   2:w
        send.slm (8|M0)          r55      r54     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$0.dst}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r55.0<1;1,0>:f    r56.0<1;1,0>:f   {$12.dst}
(f1.0)  goto (8|M0)                          L2720                  L2720
L2592:
        cmp (8|M0)    (eq)f0.1   null<1>:f     r55.0<1;1,0>:f    r56.0<1;1,0>:f
(~f0.1) goto (8|M0)                          L2720                  L2808
L2624:
        or (8|M0)                r57.0<1>:d    r54.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r59      r20     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r58      r57     null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r58.0<1;1,0>:ud   r59.0<1;1,0>:ud  {$1.dst}
(~f0.0) goto (8|M0)                          L2720                  L2808
L2704:
        goto (8|M0)                          L2720                  L2760
L2720:
        join (8|M0)                          L2760
L2736:
        or (8|M0)                r60.0<1>:d    r54.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r58      r60     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
L2760:
        join (8|M0)                          L2808
L2776:
        send.slm (8|M0)          null     r19     r55:1   0x0            0x02000504           {$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r58:1   0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
L2808:
        join (8|M0)                          L2824
L2824:
        sync.allwr                           ($0,$7,$13)
(W)     send.slm (1|M0)          r61      r2      null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r62.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r62.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r61.0<1;1,0>:ud                  {$3.dst}
(W)     send.gtwy (1|M0)         null     r62     null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw
(~f1.1) goto (8|M0)                          L3272                  L3272
L2960:
        or (8|M0)                acc0.0<1>:d   r6.0<1;1,0>:d     8:w               {Compacted}
        send.slm (8|M0)          r66      r19     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r64.0<1>:d    acc0.0<1;1,0>:d   2:w
        send.slm (8|M0)          r65      r64     null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$5.dst}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r65.0<1;1,0>:f    r66.0<1;1,0>:f   {$2.dst}
(f1.0)  goto (8|M0)                          L3184                  L3184
L3056:
        cmp (8|M0)    (eq)f0.1   null<1>:f     r65.0<1;1,0>:f    r66.0<1;1,0>:f
(~f0.1) goto (8|M0)                          L3184                  L3272
L3088:
        or (8|M0)                r67.0<1>:d    r64.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r69      r20     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r68      r67     null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$8.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r68.0<1;1,0>:ud   r69.0<1;1,0>:ud  {$6.dst}
(~f0.0) goto (8|M0)                          L3184                  L3272
L3168:
        goto (8|M0)                          L3184                  L3224
L3184:
        join (8|M0)                          L3224
L3200:
        or (8|M0)                r70.0<1>:d    r64.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r68      r70     null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
L3224:
        join (8|M0)                          L3272
L3240:
        send.slm (8|M0)          null     r19     r65:1   0x0            0x02000504           {$15} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r68:1   0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
L3272:
        join (8|M0)                          L3288
L3288:
        sync.allwr                           ($3,$7,$13,$14)
(W)     send.slm (1|M0)          r71      r2      null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r72.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r72.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r71.0<1;1,0>:ud                  {$0.dst}
(W)     send.gtwy (1|M0)         null     r72     null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x4:uw
(~f1.1) goto (8|M0)                          L3736                  L3736
L3424:
        or (8|M0)                acc0.0<1>:d   r6.0<1;1,0>:d     4:w               {Compacted}
        send.slm (8|M0)          r76      r19     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r74.0<1>:d    acc0.0<1;1,0>:d   2:w
        send.slm (8|M0)          r75      r74     null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.dst}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r75.0<1;1,0>:f    r76.0<1;1,0>:f   {$13.dst}
(f1.0)  goto (8|M0)                          L3648                  L3648
L3520:
        cmp (8|M0)    (eq)f0.1   null<1>:f     r75.0<1;1,0>:f    r76.0<1;1,0>:f
(~f0.1) goto (8|M0)                          L3648                  L3736
L3552:
        or (8|M0)                r77.0<1>:d    r74.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r79      r20     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r78      r77     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r78.0<1;1,0>:ud   r79.0<1;1,0>:ud  {$4.dst}
(~f0.0) goto (8|M0)                          L3648                  L3736
L3632:
        goto (8|M0)                          L3648                  L3688
L3648:
        join (8|M0)                          L3688
L3664:
        or (8|M0)                r80.0<1>:d    r74.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r78      r80     null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
L3688:
        join (8|M0)                          L3736
L3704:
        send.slm (8|M0)          null     r19     r75:1   0x0            0x02000504           {$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r78:1   0x0            0x02000504           {$11} // wr:1+1, rd:0; store.slm.d32.a32
L3736:
        join (8|M0)                          L3752
L3752:
        sync.allwr                           ($0,$3,$7,$11,$13)
(W)     send.slm (1|M0)          r81      r2      null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r82.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r82.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r81.0<1;1,0>:ud                  {$14.dst}
(W)     send.gtwy (1|M0)         null     r82     null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x2:uw
(~f1.1) goto (8|M0)                          L4168                  L4168
L3888:
        or (8|M0)                acc0.0<1>:d   r6.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    acc0.0<1;1,0>:d   2:w
        add (8|M0)               r85.0<1>:d    r84.0<1;1,0>:d    -8:w               {Compacted,I@1}
        send.slm (8|M0)          r86      r85     null:0  0x0            0x02302500           {A@1,$12} // wr:1+0, rd:3; load.slm.d32x3.a32
        cmp (8|M0)    (gt)f1.0   null<1>:f     r88.0<1;1,0>:f    r86.0<1;1,0>:f   {$12.dst}
(f1.0)  goto (8|M0)                          L4080                  L4080
L3968:
        cmp (8|M0)    (eq)f0.1   null<1>:f     r88.0<1;1,0>:f    r86.0<1;1,0>:f
(~f0.1) goto (8|M0)                          L4080                  L4168
L4000:
        add (8|M0)               r89.0<1>:d    r84.0<1;1,0>:d    1016:w               {Compacted}
        send.slm (8|M0)          r90      r89     null:0  0x0            0x02302500           {A@1,$2} // wr:1+0, rd:3; load.slm.d32x3.a32
        mov (8|M0)               r93.0<1>:f    r92.0<1;1,0>:f                   {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r93.0<1;1,0>:ud   r90.0<1;1,0>:ud  {F@1}
(~f0.0) goto (8|M0)                          L4080                  L4168
L4064:
        goto (8|M0)                          L4080                  L4120
L4080:
        join (8|M0)                          L4120
L4096:
        or (8|M0)                r94.0<1>:d    r84.0<1;1,0>:d    1024:w               {Compacted}
        send.slm (8|M0)          r93      r94     null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
L4120:
        join (8|M0)                          L4168
L4136:
        send.slm (8|M0)          null     r19     r88:1   0x0            0x02000504           {$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r93:1   0x0            0x02000504           {$5} // wr:1+1, rd:0; store.slm.d32.a32
L4168:
        join (8|M0)                          L4184
L4184:
        sync.allwr                           ($0,$3,$5,$7,$13,$14)
(W)     send.slm (1|M0)          r95      r2      null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r96.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r96.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r95.0<1;1,0>:ud                  {$11.dst}
(W)     send.gtwy (1|M0)         null     r96     null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w
(~f0.0) goto (8|M0)                          L4720                  L4720
L4320:
(W)     mov (1|M0)               r4.0<1>:ud    0x4:uw
        send.slm (8|M0)          r98      r19     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.slm (1|M0)          r97      r4      null:0  0x0            0x02108500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$0.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r97.0<0;1,0>:f    r98.0<1;1,0>:f   {$15.dst}
(f1.1)  goto (8|M0)                          L4560                  L4560
L4408:
        cmp (8|M0)    (eq)f1.0   null<1>:f     r97.0<0;1,0>:f    r98.0<1;1,0>:f
(~f1.0) goto (8|M0)                          L4560                  L4720
L4440:
(W)     mov (1|M0)               r99.0<1>:ud   0x404:uw
        send.slm (8|M0)          r101     r20     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.slm (1|M0)          r100     r99     null:0  0x0            0x02108500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$13.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r100.0<0;1,0>:ud  r101.0<1;1,0>:ud {$9.dst}
(~f0.1) goto (8|M0)                          L4560                  L4720
L4528:
        mov (8|M0)               r102.0<1>:d   r100.0<0;1,0>:d
        goto (8|M0)                          L4560                  L4616
L4560:
        join (8|M0)                          L4616
L4576:
(W)     mov (1|M0)               r103.0<1>:ud  0x404:uw
(W)     send.slm (1|M0)          r104     r103    null:0  0x0            0x02108500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
        mov (8|M0)               r102.0<1>:f   r104.0<0;1,0>:f                  {Compacted,$10.dst}
L4616:
        join (8|M0)                          L4720
L4632:
        mov (8|M0)               r105.0<1>:f   r97.0<0;1,0>:f                   {Compacted}
        send.slm (8|M0)          null     r19     r105:1  0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r102:1  0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
        sync.allwr                           ($0,$3,$7,$11,$13,$14)
(W)     send.slm (1|M0)          r106     r2      null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r106.0<1;1,0>:ud                 {$5.dst}
L4720:
        join (8|M0)                          L4736
L4736:
(~f0.0) goto (8|M0)                          L4840                  L4840
L4752:
(W)     mov (1|M0)               r107.0<1>:ud  0x400:uw
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.0<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r108     r107    null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r109.0<1>:ud  r4.5<0;1,0>:d     2:w
(W)     send.ugm (1|M0)          null     r109    r108:1  a0.0        0x22008504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4840:
        join (8|M0)                          L4856
L4856:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted,$2.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4880:
(W)     mov (16|M0)              null<1>:ud    0x9FD27E53:ud
(W)     mov (16|M0)              null<1>:ud    0x6FD099BE:ud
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
