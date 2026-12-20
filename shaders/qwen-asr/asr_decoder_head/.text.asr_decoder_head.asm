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
(W)     mov (8|M0)               r100.0<1>:ud  r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (8|M0)               r102.0<1>:w   0x76543210:v                               {A@1}
(W)     mov (1|M0)               r101.0<1>:d   r100.1<0;1,0>:d                  {I@3}
        sync.nop                             null                             {Compacted,$1.dst}
        shl (8|M0)               r3.0<1>:w     r102.0<1;1,0>:w   3:w               {I@2}
(W)     mov (1|M0)               r101.1<1>:d   r100.8<0;1,0>:ub
        mov (8|M0)               r103.0<1>:d   r3.0<1;1,0>:uw                   {I@2}
(W)     shl (1|M0)               r2.0<1>:d     r101.0<0;1,0>:d   4:w               {Compacted,$0.dst}
        shr (8|M0)               r6.0<1>:ud    r103.0<1;1,0>:ud  6:w               {I@2}
(W)     add (1|M0)               r101.2<1>:d   r2.0<0;1,0>:d     r101.1<0;1,0>:d  {I@2}
        mov (8|M0)               acc0.0<1>:d   -r6.0<1;1,0>:d                   {I@2}
(W)     shl (1|M0)               r4.0<1>:d     r101.2<0;1,0>:d   11:w               {Compacted,I@2}
        and (8|M0)    (eq)f0.0   r104.0<1>:d   acc0.0<1;1,0>:d   3:w
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r102.4<1>:d   r5.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@2}
(~f0.0) goto (8|M0)                          L600                  L600
L488:
        mov (8|M0)               r105.0<1>:ud  0x0:ud
        mov (8|M0)               r106.0<1>:ud  0x0:ud
        mov (8|M0)               r107.0<1>:ud  0x0:ud
        mov (8|M0)               r112.0<1>:ud  0x0:ud
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L600                  L1520
L600:
        join (8|M0)                          L1520
L616:
        mov (8|M0)               r105.0<1>:ud  0x0:ud
        mov (8|M0)               r106.0<1>:ud  0x0:ud
        mov (8|M0)               r107.0<1>:ud  0x0:ud
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted,I@6}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r101.3<1>:d   0:w
L720:
        shl (8|M0)               r8.0<1>:d     r103.0<1;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               r9.0<1>:d     r4.7<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r10.0<1>:d    r4.7<0;0>:d       r8.0<1;0>:d       4:w
        add3 (8|M0)              r11.0<1>:d    r4.7<0;0>:d       r8.0<1;0>:d       8:w
        add3 (8|M0)              r12.0<1>:d    r4.7<0;0>:d       r8.0<1;0>:d       12:w
        send.ugm (8|M0)          r17      r9      null:0  a0.0        0x22100500           {ExBSO,A@4,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r10     null:0  a0.0        0x22100500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r11     null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r20      r12     null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r13.0<1>:d    r102.4<0;1,0>:d   r8.0<1;1,0>:d    {Compacted}
        add3 (8|M0)              r14.0<1>:d    r102.4<0;0>:d     r8.0<1;0>:d       4:w
        add3 (8|M0)              r15.0<1>:d    r102.4<0;0>:d     r8.0<1;0>:d       8:w
        add3 (8|M0)              r16.0<1>:d    r102.4<0;0>:d     r8.0<1;0>:d       12:w
        send.ugm (8|M0)          r21      r13     null:0  a0.0        0x22100500           {ExBSO,A@4,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r22      r14     null:0  a0.0        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r23      r15     null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r24      r16     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     add (1|M0)               r101.3<1>:d   r101.3<0;1,0>:d   1:w               {Compacted}
        add (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   64:w               {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r101.3<0;1,0>:d   r104.0<1;1,0>:d  {I@2}
        mov (8|M0)               acc0.0<1>:d   r17.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               r32.0<1>:d    r17.1<2;1,0>:uw
        mov (8|M0)               r40.0<1>:d    r18.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r48.0<1>:d    r18.1<2;1,0>:uw
        mov (8|M0)               r56.0<1>:d    r19.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r64.0<1>:d    r19.1<2;1,0>:uw
        mov (8|M0)               r72.0<1>:d    r20.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r80.0<1>:d    r20.1<2;1,0>:uw
        shl (8|M0)               r25.0<1>:d    acc0.0<1;1,0>:d   16:w
        mov (8|M0)               acc0.0<1>:d   r21.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               acc2.0<1>:d   r21.1<2;1,0>:uw
        mov (8|M0)               r46.0<1>:d    r22.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r54.0<1>:d    r22.1<2;1,0>:uw
        mov (8|M0)               r62.0<1>:d    r23.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r70.0<1>:d    r23.1<2;1,0>:uw
        mov (8|M0)               r78.0<1>:d    r24.0<2;1,0>:uw                  {$10.dst}
        mov (8|M0)               r86.0<1>:d    r24.1<2;1,0>:uw
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r72.0<1>:d    r72.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r80.0<1>:d    r80.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r30.0<1>:d    acc0.0<1;1,0>:d   16:w
        shl (8|M0)               r38.0<1>:d    acc2.0<1;1,0>:d   16:w
        shl (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r62.0<1>:d    r62.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r86.0<1>:d    r86.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r114.0<1>:f   r114.0<1;0>:f     r30.0<1;0>:f      r25.0<1>:f       {Compacted,A@1}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r38.0<1;0>:f      r32.0<1>:f       {Compacted,I@7}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r46.0<1;0>:f      r40.0<1>:f       {Compacted,I@6}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r54.0<1;0>:f      r48.0<1>:f       {Compacted,I@5}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r62.0<1;0>:f      r56.0<1>:f       {Compacted,I@4}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r70.0<1;0>:f      r64.0<1>:f       {Compacted,I@3}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r78.0<1;0>:f      r72.0<1>:f       {Compacted,I@2}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r86.0<1;0>:f      r80.0<1>:f       {Compacted,I@1}
(~f0.1) goto.b (8|M0)                        L1520                  L720
L1520:
        join (8|M0)                          L1536
L1536:
        shl (8|M0)               r116.0<1>:d   r103.0<1;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               a0.2<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r2.0<1>:d     r4.7<0;1,0>:d     r116.0<1;1,0>:d  {Compacted,I@3}
        add3 (8|M0)              r3.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     4:w
        add3 (8|M0)              r6.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     8:w
        add3 (8|M0)              r7.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     12:w
        add (8|M0)               r8.0<1>:d     r102.4<0;1,0>:d   r116.0<1;1,0>:d  {Compacted}
        add3 (8|M0)              r9.0<1>:d     r102.4<0;0>:d     r116.0<1;0>:d     4:w
        add3 (8|M0)              r10.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     8:w
        add3 (8|M0)              r11.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     12:w
        add (8|M0)               acc0.0<1>:d   r116.0<1;1,0>:d   128:w               {Compacted}
        send.ugm (8|M0)          r13      r2      null:0  a0.2        0x22100500           {ExBSO,A@7,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r14      r3      null:0  a0.2        0x22100500           {ExBSO,A@7,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r15      r6      null:0  a0.2        0x22100500           {ExBSO,A@7,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r16      r7      null:0  a0.2        0x22100500           {ExBSO,A@6,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r17      r8      null:0  a0.0        0x22100500           {ExBSO,A@5,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r9      null:0  a0.0        0x22100500           {ExBSO,A@4,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r10     null:0  a0.0        0x22100500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r20      r11     null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r21.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     128:w
        add (8|M0)               acc2.0<1>:d   r116.0<1;1,0>:d   256:w               {Compacted}
        add3 (8|M0)              r22.0<1>:d    r4.7<0;0>:d       acc0.0<1;0>:d     4:w
        add3 (8|M0)              r23.0<1>:d    r4.7<0;0>:d       acc0.0<1;0>:d     8:w
        add3 (8|M0)              r24.0<1>:d    r4.7<0;0>:d       acc0.0<1;0>:d     12:w
        add (8|M0)               r25.0<1>:d    r102.4<0;1,0>:d   acc0.0<1;1,0>:d  {F@7}
        add3 (8|M0)              r26.0<1>:d    r102.4<0;0>:d     acc0.0<1;0>:d     4:w
        add3 (8|M0)              r27.0<1>:d    r102.4<0;0>:d     acc0.0<1;0>:d     8:w
        add3 (8|M0)              r28.0<1>:d    r102.4<0;0>:d     acc0.0<1;0>:d     12:w
        send.ugm (8|M0)          r30      r21     null:0  a0.2        0x22100500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r31      r22     null:0  a0.2        0x22100500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r32      r23     null:0  a0.2        0x22100500           {ExBSO,A@6,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r33      r24     null:0  a0.2        0x22100500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r34      r25     null:0  a0.0        0x22100500           {ExBSO,A@4,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r35      r26     null:0  a0.0        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r36      r27     null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r37      r28     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r38.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     256:w
        add (8|M0)               acc0.0<1>:d   r116.0<1;1,0>:d   384:w               {Compacted}
        add3 (8|M0)              r39.0<1>:d    r4.7<0;0>:d       acc2.0<1;0>:d     4:w
        add3 (8|M0)              r40.0<1>:d    r4.7<0;0>:d       acc2.0<1;0>:d     8:w               {F@6}
        add3 (8|M0)              r41.0<1>:d    r4.7<0;0>:d       acc2.0<1;0>:d     12:w
        add (8|M0)               r42.0<1>:d    r102.4<0;1,0>:d   acc2.0<1;1,0>:d
        add3 (8|M0)              r43.0<1>:d    r102.4<0;0>:d     acc2.0<1;0>:d     4:w
        add3 (8|M0)              r44.0<1>:d    r102.4<0;0>:d     acc2.0<1;0>:d     8:w
        add3 (8|M0)              r45.0<1>:d    r102.4<0;0>:d     acc2.0<1;0>:d     12:w
        send.ugm (8|M0)          r49      r38     null:0  a0.2        0x22100500           {ExBSO,A@7,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r50      r39     null:0  a0.2        0x22100500           {ExBSO,A@7,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r51      r40     null:0  a0.2        0x22100500           {ExBSO,A@6,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r52      r41     null:0  a0.2        0x22100500           {ExBSO,A@5,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r53      r42     null:0  a0.0        0x22100500           {ExBSO,A@4,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r54      r43     null:0  a0.0        0x22100500           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r55      r44     null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r56      r45     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r57.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     384:w
        add3 (8|M0)              r58.0<1>:d    r4.7<0;0>:d       acc0.0<1;0>:d     4:w
        add3 (8|M0)              r59.0<1>:d    r4.7<0;0>:d       acc0.0<1;0>:d     8:w
        add3 (8|M0)              r60.0<1>:d    r4.7<0;0>:d       acc0.0<1;0>:d     12:w
        add (8|M0)               r61.0<1>:d    r102.4<0;1,0>:d   acc0.0<1;1,0>:d
        add3 (8|M0)              r62.0<1>:d    r102.4<0;0>:d     acc0.0<1;0>:d     4:w
        add3 (8|M0)              r63.0<1>:d    r102.4<0;0>:d     acc0.0<1;0>:d     8:w
        add3 (8|M0)              r64.0<1>:d    r102.4<0;0>:d     acc0.0<1;0>:d     12:w               {F@3}
        send.ugm (8|M0)          r65      r57     null:0  a0.2        0x22100500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r66      r58     null:0  a0.2        0x22100500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r67      r59     null:0  a0.2        0x22100500           {ExBSO,A@6,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r68      r60     null:0  a0.2        0x22100500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r69      r61     null:0  a0.0        0x22100500           {ExBSO,A@4,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r70      r62     null:0  a0.0        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r71      r63     null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r72      r64     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r13.0<2;1,0>:uw                  {$11.dst}
        mov (8|M0)               acc2.0<1>:d   r13.1<2;1,0>:uw
        mov (8|M0)               r88.0<1>:d    r14.0<2;1,0>:uw                  {$12.dst}
        mov (8|M0)               r96.0<1>:d    r14.1<2;1,0>:uw
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r8.0<1>:d     r15.0<2;1,0>:uw                  {$13.dst}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r24.0<1>:d    r16.0<2;1,0>:uw                  {$14.dst}
        mov (8|M0)               r40.0<1>:d    r16.1<2;1,0>:uw                  {$13.src}
        mov (8|M0)               r78.0<1>:d    r17.0<2;1,0>:uw                  {$15.dst}
        mov (8|M0)               r86.0<1>:d    r17.1<2;1,0>:uw                  {F@1}
        mov (8|M0)               r94.0<1>:d    r18.0<2;1,0>:uw                  {$0.dst}
        mov (8|M0)               r98.0<1>:d    r18.1<2;1,0>:uw
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r22.0<1>:d    r19.1<2;1,0>:uw                  {$1.dst}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r38.0<1>:d    r20.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r46.0<1>:d    r20.1<2;1,0>:uw
        mov (8|M0)               r14.0<1>:d    r19.0<2;1,0>:uw
        mov (8|M0)               r17.0<1>:d    r15.1<2;1,0>:uw
        shl (8|M0)               r73.0<1>:d    acc0.0<1;1,0>:d   16:w
        shl (8|M0)               r80.0<1>:d    acc2.0<1;1,0>:d   16:w
        shl (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r30.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               acc2.0<1>:d   r30.1<2;1,0>:uw
        shl (8|M0)               r86.0<1>:d    r86.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r76.0<1>:d    r31.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r84.0<1>:d    r31.1<2;1,0>:uw
        shl (8|M0)               r94.0<1>:d    r94.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r92.0<1>:d    r32.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r9.0<1>:d     r32.1<2;1,0>:uw
        shl (8|M0)               r98.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r16.0<1>:d    r33.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r25.0<1>:d    r33.1<2;1,0>:uw                  {$7.src}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r58.0<1>:d    r34.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r74.0<1>:d    r34.1<2;1,0>:uw
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r82.0<1>:d    r35.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r90.0<1>:d    r35.1<2;1,0>:uw
        shl (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r99.0<1>:d    r36.0<2;1,0>:uw                  {$9.dst}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r15.0<1>:d    r36.1<2;1,0>:uw
        mov (8|M0)               r23.0<1>:d    r37.0<2;1,0>:uw                  {$10.dst}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r30.0<1>:d    r37.1<2;1,0>:uw
        shl (8|M0)               r48.0<1>:d    acc0.0<1;1,0>:d   16:w
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r45.0<1>:d    r49.0<2;1,0>:uw                  {$11.dst}
        mov (8|M0)               r61.0<1>:d    r49.1<2;1,0>:uw                  {$7.src}
        shl (8|M0)               r60.0<1>:d    acc2.0<1;1,0>:d   16:w
        mov (8|M0)               r77.0<1>:d    r50.0<2;1,0>:uw                  {$12.dst}
        mov (8|M0)               r85.0<1>:d    r50.1<2;1,0>:uw
        mov (8|M0)               r93.0<1>:d    r51.0<2;1,0>:uw                  {$13.dst}
        mad (8|M0)               r31.0<1>:f    r114.0<1;0>:f     r78.0<1;0>:f      r73.0<1>:f       {Compacted}
        shl (8|M0)               r76.0<1>:d    r76.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    16:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r59.0<1>:d    r53.0<2;1,0>:uw                  {$15.dst}
        mov (8|M0)               r75.0<1>:d    r53.1<2;1,0>:uw
        mov (8|M0)               r83.0<1>:d    r54.0<2;1,0>:uw                  {$0.dst}
        mov (8|M0)               r91.0<1>:d    r54.1<2;1,0>:uw
        mad (8|M0)               r32.0<1>:f    r109.0<1;0>:f     r86.0<1;0>:f      r80.0<1>:f       {Compacted}
        shl (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     16:w               {Compacted}
        mad (8|M0)               r33.0<1>:f    r113.0<1;0>:f     r94.0<1;0>:f      r88.0<1>:f       {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r34.0<1>:f    r108.0<1;0>:f     r98.0<1;0>:f      r96.0<1>:f       {Compacted}
        shl (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r43.0<1>:f    r106.0<1;0>:f     r38.0<1;0>:f      r24.0<1>:f       {Compacted}
        shl (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc2.0<1>:d   r56.1<2;1,0>:uw                  {$2.dst}
        shl (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r44.0<1>:f    r105.0<1;0>:f     r46.0<1;0>:f      r40.0<1>:f       {Compacted,$1.src}
        shl (8|M0)               r99.0<1>:d    r99.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   r112.0<1;0>:f     r14.0<1;0>:f      r8.0<1>:f        {Compacted}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r42.0<1>:f    r107.0<1;0>:f     r22.0<1;0>:f      r17.0<1>:f       {Compacted}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r98.0<1>:d    r55.0<2;1,0>:uw                  {F@5}
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r24.0<1>:d    r52.1<2;1,0>:uw                  {F@4}
        mov (8|M0)               r8.0<1>:d     r51.1<2;1,0>:uw                  {F@2}
        mov (8|M0)               r14.0<1>:d    r55.1<2;1,0>:uw
        mov (8|M0)               r17.0<1>:d    r52.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r22.0<1>:d    r56.0<2;1,0>:uw
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r103.0<1;1,0>:ud  0x300:uw
        shl (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r77.0<1>:d    r77.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r50.0<1>:d    r69.0<2;1,0>:uw                  {$7.dst}
        shl (8|M0)               r85.0<1>:d    r85.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r93.0<1>:d    r93.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r59.0<1>:d    r59.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r75.0<1>:d    r75.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r91.0<1>:d    r91.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r36.0<1>:f    r31.0<1;0>:f      r58.0<1;0>:f      r48.0<1>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r32.0<1;0>:f      r74.0<1;0>:f      r60.0<1>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r33.0<1;0>:f      r82.0<1;0>:f      r76.0<1>:f       {Compacted}
        shl (8|M0)               r35.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               r39.0<1>:f    r34.0<1;0>:f      r90.0<1;0>:f      r84.0<1>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    acc0.0<1;0>:f     r99.0<1;0>:f      r92.0<1>:f
        shl (8|M0)               r98.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r52.0<1>:d    r65.1<2;1,0>:uw                  {$3.dst}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r58.0<1>:d    r69.1<2;1,0>:uw                  {F@5}
        sync.nop                             null                             {Compacted,$4.dst}
        mov (8|M0)               r60.0<1>:d    r66.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r74.0<1>:d    r70.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r76.0<1>:d    r66.1<2;1,0>:uw                  {F@3}
        mov (8|M0)               r82.0<1>:d    r70.1<2;1,0>:uw
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r84.0<1>:d    r67.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r90.0<1>:d    r71.0<2;1,0>:uw                  {$9.dst}
        mad (8|M0)               r41.0<1>:f    r42.0<1;0>:f      r15.0<1;0>:f      r9.0<1>:f        {Compacted}
        mov (8|M0)               r92.0<1>:d    r67.1<2;1,0>:uw                  {F@2}
        mov (8|M0)               r99.0<1>:d    r71.1<2;1,0>:uw
        mad (8|M0)               r42.0<1>:f    r43.0<1;0>:f      r23.0<1;0>:f      r16.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r9.0<1>:d     r68.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r15.0<1>:d    r72.0<2;1,0>:uw                  {$10.dst}
        mad (8|M0)               r43.0<1>:f    r44.0<1;0>:f      r30.0<1;0>:f      r25.0<1>:f       {Compacted}
        mov (8|M0)               r16.0<1>:d    r68.1<2;1,0>:uw                  {F@2}
        mov (8|M0)               r23.0<1>:d    r72.1<2;1,0>:uw
        mov (8|M0)               r44.0<1>:d    r65.0<2;1,0>:uw                  {F@1}
        shl (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r28.0<1>:f    r37.0<1;0>:f      r75.0<1;0>:f      r61.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r38.0<1;0>:f      r83.0<1;0>:f      r77.0<1>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r40.0<1;0>:f      r98.0<1;0>:f      r93.0<1>:f       {Compacted}
        shl (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r76.0<1>:d    r76.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r99.0<1>:d    r99.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     16:w               {Compacted}
        mad (8|M0)               r25.0<1>:f    r36.0<1;0>:f      r59.0<1;0>:f      r45.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r39.0<1;0>:f      r91.0<1;0>:f      r85.0<1>:f       {Compacted}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   r41.0<1;0>:f      r14.0<1;0>:f      r8.0<1>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r42.0<1;0>:f      r22.0<1;0>:f      r17.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r43.0<1;0>:f      r35.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r28.0<1;0>:f      r58.0<1;0>:f      r52.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r111.0<1>:f   r29.0<1;0>:f      r74.0<1;0>:f      r60.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r120.0<1>:f   r31.0<1;0>:f      r90.0<1;0>:f      r84.0<1>:f       {Compacted,A@7}
        mad (8|M0)               r115.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r76.0<1>:f
        mad (8|M0)               r110.0<1>:f   r25.0<1;0>:f      r50.0<1;0>:f      r44.0<1>:f       {Compacted,A@1}
        mad (8|M0)               r118.0<1>:f   acc1.0<1;0>:f     r99.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               r121.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r9.0<1>:f
        mad (8|M0)               r119.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r16.0<1>:f
(~f1.0) goto (8|M0)                          L13760                  L13760
L4600:
(W)     mov (1|M0)               a0.2<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add3 (8|M0)              r2.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     512:w
        add3 (8|M0)              r3.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     516:w
        add3 (8|M0)              r6.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     520:w
        add3 (8|M0)              r7.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     524:w
        add3 (8|M0)              r8.0<1>:d     r102.4<0;0>:d     r116.0<1;0>:d     512:w               {F@7}
        add3 (8|M0)              r9.0<1>:d     r102.4<0;0>:d     r116.0<1;0>:d     516:w               {F@2}
        add3 (8|M0)              r10.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     520:w
        add3 (8|M0)              r11.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     524:w
        send.ugm (8|M0)          r12      r2      null:0  a0.2        0x22100500           {ExBSO,A@7,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r13      r3      null:0  a0.2        0x22100500           {ExBSO,A@7,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r14      r6      null:0  a0.2        0x22100500           {ExBSO,A@6,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r15      r7      null:0  a0.2        0x22100500           {ExBSO,A@5,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r16      r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r17      r9      null:0  a0.0        0x22100500           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r10     null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r11     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     640:w
        add3 (8|M0)              r21.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     644:w
        add3 (8|M0)              r22.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     648:w
        add3 (8|M0)              r23.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     652:w
        add3 (8|M0)              r24.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     640:w
        add3 (8|M0)              r25.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     644:w
        add3 (8|M0)              r26.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     648:w
        add3 (8|M0)              r27.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     652:w
        send.ugm (8|M0)          r28      r20     null:0  a0.2        0x22100500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r29      r21     null:0  a0.2        0x22100500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r30      r22     null:0  a0.2        0x22100500           {ExBSO,A@6,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r31      r23     null:0  a0.2        0x22100500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r32      r24     null:0  a0.0        0x22100500           {ExBSO,A@4,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r33      r25     null:0  a0.0        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r34      r26     null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r35      r27     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r36.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     768:w
        add3 (8|M0)              r37.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     772:w
        add3 (8|M0)              r38.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     776:w
        add3 (8|M0)              r39.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     780:w
        add3 (8|M0)              r40.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     768:w
        add3 (8|M0)              r41.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     772:w
        add3 (8|M0)              r42.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     776:w
        add3 (8|M0)              r43.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     780:w
        send.ugm (8|M0)          r44      r36     null:0  a0.2        0x22100500           {ExBSO,A@7,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r45      r37     null:0  a0.2        0x22100500           {ExBSO,A@7,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r46      r38     null:0  a0.2        0x22100500           {ExBSO,A@6,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r47      r39     null:0  a0.2        0x22100500           {ExBSO,A@5,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r48      r40     null:0  a0.0        0x22100500           {ExBSO,A@4,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r49      r41     null:0  a0.0        0x22100500           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r50      r42     null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r51      r43     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r52.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     896:w
        add3 (8|M0)              r53.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     900:w
        add3 (8|M0)              r54.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     904:w
        add3 (8|M0)              r55.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     908:w
        add3 (8|M0)              r56.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     896:w
        add3 (8|M0)              r57.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     900:w
        add3 (8|M0)              r58.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     904:w
        add3 (8|M0)              r59.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     908:w
        send.ugm (8|M0)          r60      r52     null:0  a0.2        0x22100500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r61      r53     null:0  a0.2        0x22100500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r62      r54     null:0  a0.2        0x22100500           {ExBSO,A@6,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r63      r55     null:0  a0.2        0x22100500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r64      r56     null:0  a0.0        0x22100500           {ExBSO,A@4,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r65      r57     null:0  a0.0        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r66      r58     null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r67      r59     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r12.0<2;1,0>:uw                  {$11.dst}
        mov (8|M0)               acc2.0<1>:d   r12.1<2;1,0>:uw
        mov (8|M0)               r84.0<1>:d    r13.0<2;1,0>:uw                  {$12.dst}
        mov (8|M0)               r92.0<1>:d    r13.1<2;1,0>:uw
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r8.0<1>:d     r14.0<2;1,0>:uw                  {$13.dst}
        mov (8|M0)               r24.0<1>:d    r14.1<2;1,0>:uw                  {$7.src}
        mov (8|M0)               r40.0<1>:d    r15.0<2;1,0>:uw                  {$14.dst}
        mov (8|M0)               r56.0<1>:d    r15.1<2;1,0>:uw                  {$7.src}
        mov (8|M0)               r74.0<1>:d    r16.0<2;1,0>:uw                  {$15.dst}
        mov (8|M0)               r82.0<1>:d    r16.1<2;1,0>:uw
        mov (8|M0)               r90.0<1>:d    r17.0<2;1,0>:uw                  {$0.dst}
        mov (8|M0)               r98.0<1>:d    r17.1<2;1,0>:uw
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r22.0<1>:d    r18.0<2;1,0>:uw                  {$1.dst}
        mov (8|M0)               r38.0<1>:d    r18.1<2;1,0>:uw                  {$13.src}
        mov (8|M0)               r54.0<1>:d    r19.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r70.0<1>:d    r19.1<2;1,0>:uw
        shl (8|M0)               r68.0<1>:d    acc0.0<1;1,0>:d   16:w
        shl (8|M0)               r76.0<1>:d    acc2.0<1;1,0>:d   16:w
        shl (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r28.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               acc2.0<1>:d   r28.1<2;1,0>:uw
        shl (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r88.0<1>:d    r29.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r96.0<1>:d    r29.1<2;1,0>:uw
        shl (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r9.0<1>:d     r30.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r16.0<1>:d    r30.1<2;1,0>:uw
        shl (8|M0)               r98.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r25.0<1>:d    r31.0<2;1,0>:uw                  {$6.dst}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r78.0<1>:d    r32.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r86.0<1>:d    r32.1<2;1,0>:uw
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r94.0<1>:d    r33.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r99.0<1>:d    r33.1<2;1,0>:uw
        shl (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r14.0<1>:d    r34.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r23.0<1>:d    r34.1<2;1,0>:uw
        shl (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    16:w               {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r39.0<1>:d    r35.1<2;1,0>:uw                  {$10.dst}
        mov (8|M0)               r30.0<1>:d    r35.0<2;1,0>:uw
        mov (8|M0)               r32.0<1>:d    r31.1<2;1,0>:uw
        mad (8|M0)               r41.0<1>:f    r110.0<1;0>:f     r74.0<1;0>:f      r68.0<1>:f       {Compacted,$0.src}
        mov (8|M0)               r77.0<1>:d    r44.0<2;1,0>:uw                  {$11.dst}
        shl (8|M0)               r72.0<1>:d    acc0.0<1;1,0>:d   16:w
        shl (8|M0)               r80.0<1>:d    acc2.0<1;1,0>:d   16:w
        mov (8|M0)               r17.0<1>:d    r46.0<2;1,0>:uw                  {$13.dst}
        mad (8|M0)               r42.0<1>:f    r117.0<1;0>:f     r82.0<1;0>:f      r76.0<1>:f       {Compacted,$1.src}
        shl (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r15.0<1>:d    r49.1<2;1,0>:uw                  {$0.dst}
        mad (8|M0)               r43.0<1>:f    r111.0<1;0>:f     r90.0<1;0>:f      r84.0<1>:f       {Compacted,$2.src}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r52.0<1>:f    r115.0<1;0>:f     r98.0<1;0>:f      r92.0<1>:f       {Compacted,$3.src}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r53.0<1>:f    r120.0<1;0>:f     r22.0<1;0>:f      r8.0<1>:f        {Compacted,$4.src}
        shl (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r86.0<1>:d    r86.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r94.0<1>:d    r94.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc2.0<1>:d   r47.0<2;1,0>:uw                  {$14.dst}
        shl (8|M0)               r99.0<1>:d    r99.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   r121.0<1;0>:f     r54.0<1;0>:f      r40.0<1>:f       {Compacted}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r31.0<1>:d    r50.1<2;1,0>:uw                  {$1.dst}
        mad (8|M0)               acc1.0<1>:f   r118.0<1;0>:f     r38.0<1;0>:f      r24.0<1>:f       {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r76.0<1>:f    r119.0<1;0>:f     r70.0<1;0>:f      r56.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r82.0<1>:d    r48.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r84.0<1>:d    r44.1<2;1,0>:uw                  {F@6}
        mov (8|M0)               r90.0<1>:d    r48.1<2;1,0>:uw
        sync.nop                             null                             {Compacted,$12.dst}
        mov (8|M0)               r92.0<1>:d    r45.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r98.0<1>:d    r49.0<2;1,0>:uw
        mov (8|M0)               r8.0<1>:d     r45.1<2;1,0>:uw                  {F@4}
        mov (8|M0)               r22.0<1>:d    r50.0<2;1,0>:uw
        mov (8|M0)               r40.0<1>:d    r47.1<2;1,0>:uw                  {F@3}
        mov (8|M0)               r24.0<1>:d    r46.1<2;1,0>:uw                  {F@2}
        mov (8|M0)               r38.0<1>:d    r51.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r46.0<1>:d    r51.1<2;1,0>:uw
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r103.0<1;1,0>:ud  0x200:uw
        mov (8|M0)               r81.0<1>:d    r60.0<2;1,0>:uw                  {$3.dst}
        shl (8|M0)               r77.0<1>:d    r77.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r71.0<1>:f    r43.0<1;0>:f      r94.0<1;0>:f      r88.0<1>:f       {Compacted}
        shl (8|M0)               r33.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc2.0<1>:f   r41.0<1;0>:f      r78.0<1;0>:f      r72.0<1>:f       {Compacted,I@1}
        mad (8|M0)               r73.0<1>:f    r53.0<1;0>:f      r14.0<1;0>:f      r9.0<1>:f        {Compacted}
        mad (8|M0)               r75.0<1>:f    acc0.0<1;0>:f     r30.0<1;0>:f      r25.0<1>:f
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r74.0<1>:f    acc1.0<1;0>:f     r23.0<1;0>:f      r16.0<1>:f
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      r86.0<1;0>:f      r80.0<1>:f       {Compacted}
        shl (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r98.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r47.0<1>:d    r67.1<2;1,0>:uw                  {$10.dst}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r88.0<1>:d    r60.1<2;1,0>:uw                  {F@6}
        mov (8|M0)               r94.0<1>:d    r64.1<2;1,0>:uw                  {$7.dst}
        mad (8|M0)               acc1.0<1>:f   r52.0<1;0>:f      r99.0<1;0>:f      r96.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r41.0<1>:d    r63.1<2;1,0>:uw                  {F@6}
        sync.nop                             null                             {Compacted,$4.dst}
        mov (8|M0)               r9.0<1>:d     r61.1<2;1,0>:uw                  {F@5}
        mov (8|M0)               r14.0<1>:d    r65.1<2;1,0>:uw                  {$8.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r25.0<1>:d    r62.1<2;1,0>:uw                  {F@4}
        mov (8|M0)               r30.0<1>:d    r66.1<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r16.0<1>:d    r62.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r23.0<1>:d    r66.0<2;1,0>:uw
        mad (8|M0)               r80.0<1>:f    r76.0<1;0>:f      r39.0<1;0>:f      r32.0<1>:f       {Compacted}
        mov (8|M0)               r86.0<1>:d    r64.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r96.0<1>:d    r61.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r99.0<1>:d    r65.0<2;1,0>:uw
        mov (8|M0)               r32.0<1>:d    r63.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r39.0<1>:d    r67.0<2;1,0>:uw
        shl (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r48.0<1>:f    acc2.0<1;0>:f     r82.0<1;0>:f      r77.0<1>:f
        mad (8|M0)               r49.0<1>:f    acc0.0<1;0>:f     r90.0<1;0>:f      r84.0<1>:f
        mad (8|M0)               r50.0<1>:f    r71.0<1;0>:f      r98.0<1;0>:f      r92.0<1>:f       {Compacted}
        shl (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r60.0<1>:f    r73.0<1;0>:f      r22.0<1;0>:f      r17.0<1>:f       {Compacted}
        shl (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r94.0<1>:d    r94.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r8.0<1>:f
        shl (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r74.0<1;0>:f      r31.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r80.0<1;0>:f      r46.0<1;0>:f      r40.0<1>:f       {Compacted}
        shl (8|M0)               r86.0<1>:d    r86.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   r75.0<1;0>:f      r38.0<1;0>:f      r33.0<1>:f       {Compacted}
        shl (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r99.0<1>:d    r99.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r117.0<1>:f   r49.0<1;0>:f      r94.0<1;0>:f      r88.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r115.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r9.0<1>:f        {I@7}
        mad (8|M0)               r120.0<1>:f   r60.0<1;0>:f      r23.0<1;0>:f      r16.0<1>:f       {Compacted,A@6}
        mad (8|M0)               r118.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r25.0<1>:f
        mad (8|M0)               r119.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r41.0<1>:f
        mad (8|M0)               r110.0<1>:f   r48.0<1;0>:f      r86.0<1;0>:f      r81.0<1>:f       {Compacted,I@5}
        mad (8|M0)               r111.0<1>:f   r50.0<1;0>:f      r99.0<1;0>:f      r96.0<1>:f       {Compacted,I@3}
        mad (8|M0)               r121.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r32.0<1>:f       {I@1}
(~f0.1) goto (8|M0)                          L13760                  L13760
L7664:
(W)     mov (1|M0)               a0.2<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add3 (8|M0)              r2.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     1024:w
        add3 (8|M0)              r3.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     1028:w
        add3 (8|M0)              r6.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     1032:w
        add3 (8|M0)              r7.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     1036:w
        add3 (8|M0)              r8.0<1>:d     r102.4<0;0>:d     r116.0<1;0>:d     1024:w
        add3 (8|M0)              r9.0<1>:d     r102.4<0;0>:d     r116.0<1;0>:d     1028:w               {F@7}
        add3 (8|M0)              r10.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1032:w
        add3 (8|M0)              r11.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1036:w
        send.ugm (8|M0)          r12      r2      null:0  a0.2        0x22100500           {ExBSO,A@7,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r13      r3      null:0  a0.2        0x22100500           {ExBSO,A@7,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r14      r6      null:0  a0.2        0x22100500           {ExBSO,A@6,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r15      r7      null:0  a0.2        0x22100500           {ExBSO,A@5,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r16      r8      null:0  a0.0        0x22100500           {ExBSO,A@4,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r17      r9      null:0  a0.0        0x22100500           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r10     null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r11     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1152:w
        add3 (8|M0)              r21.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1156:w
        add3 (8|M0)              r22.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1160:w
        add3 (8|M0)              r23.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1164:w
        add3 (8|M0)              r24.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1152:w
        add3 (8|M0)              r25.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1156:w               {F@5}
        add3 (8|M0)              r26.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1160:w
        add3 (8|M0)              r27.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1164:w
        send.ugm (8|M0)          r28      r20     null:0  a0.2        0x22100500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r29      r21     null:0  a0.2        0x22100500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r30      r22     null:0  a0.2        0x22100500           {ExBSO,A@6,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r31      r23     null:0  a0.2        0x22100500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r32      r24     null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r33      r25     null:0  a0.0        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r34      r26     null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r35      r27     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r36.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1280:w
        add3 (8|M0)              r37.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1284:w
        add3 (8|M0)              r38.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1288:w
        add3 (8|M0)              r39.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1292:w
        add3 (8|M0)              r40.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1280:w
        add3 (8|M0)              r41.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1284:w
        add3 (8|M0)              r42.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1288:w
        add3 (8|M0)              r43.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1292:w
        send.ugm (8|M0)          r44      r36     null:0  a0.2        0x22100500           {ExBSO,A@7,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r45      r37     null:0  a0.2        0x22100500           {ExBSO,A@7,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r46      r38     null:0  a0.2        0x22100500           {ExBSO,A@6,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r47      r39     null:0  a0.2        0x22100500           {ExBSO,A@5,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r48      r40     null:0  a0.0        0x22100500           {ExBSO,A@4,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r49      r41     null:0  a0.0        0x22100500           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r50      r42     null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r51      r43     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r52.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1408:w
        add3 (8|M0)              r53.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1412:w
        add3 (8|M0)              r54.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1416:w
        add3 (8|M0)              r55.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1420:w
        add3 (8|M0)              r56.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1408:w
        add3 (8|M0)              r57.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1412:w
        add3 (8|M0)              r58.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1416:w
        add3 (8|M0)              r59.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1420:w
        send.ugm (8|M0)          r60      r52     null:0  a0.2        0x22100500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r61      r53     null:0  a0.2        0x22100500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r62      r54     null:0  a0.2        0x22100500           {ExBSO,A@6,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r63      r55     null:0  a0.2        0x22100500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r64      r56     null:0  a0.0        0x22100500           {ExBSO,A@4,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r65      r57     null:0  a0.0        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r66      r58     null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r67      r59     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r12.0<2;1,0>:uw                  {$11.dst}
        mov (8|M0)               acc2.0<1>:d   r12.1<2;1,0>:uw
        mov (8|M0)               r84.0<1>:d    r13.0<2;1,0>:uw                  {$12.dst}
        mov (8|M0)               r92.0<1>:d    r13.1<2;1,0>:uw
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r8.0<1>:d     r14.0<2;1,0>:uw                  {$13.dst}
        mov (8|M0)               r24.0<1>:d    r14.1<2;1,0>:uw                  {$7.src}
        mov (8|M0)               r40.0<1>:d    r15.0<2;1,0>:uw                  {$14.dst}
        mov (8|M0)               r56.0<1>:d    r15.1<2;1,0>:uw                  {$7.src}
        mov (8|M0)               r74.0<1>:d    r16.0<2;1,0>:uw                  {$15.dst}
        mov (8|M0)               r82.0<1>:d    r16.1<2;1,0>:uw
        mov (8|M0)               r90.0<1>:d    r17.0<2;1,0>:uw                  {$0.dst}
        mov (8|M0)               r98.0<1>:d    r17.1<2;1,0>:uw
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r22.0<1>:d    r18.0<2;1,0>:uw                  {$1.dst}
        mov (8|M0)               r38.0<1>:d    r18.1<2;1,0>:uw                  {$13.src}
        mov (8|M0)               r54.0<1>:d    r19.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r70.0<1>:d    r19.1<2;1,0>:uw
        shl (8|M0)               r68.0<1>:d    acc0.0<1;1,0>:d   16:w
        shl (8|M0)               r76.0<1>:d    acc2.0<1;1,0>:d   16:w
        shl (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r28.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               acc2.0<1>:d   r28.1<2;1,0>:uw
        shl (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r88.0<1>:d    r29.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r96.0<1>:d    r29.1<2;1,0>:uw
        shl (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r9.0<1>:d     r30.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r16.0<1>:d    r30.1<2;1,0>:uw
        shl (8|M0)               r98.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r25.0<1>:d    r31.0<2;1,0>:uw                  {$6.dst}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r78.0<1>:d    r32.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r86.0<1>:d    r32.1<2;1,0>:uw
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r94.0<1>:d    r33.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r99.0<1>:d    r33.1<2;1,0>:uw
        shl (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r14.0<1>:d    r34.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r23.0<1>:d    r34.1<2;1,0>:uw
        shl (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    16:w               {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r39.0<1>:d    r35.1<2;1,0>:uw                  {$10.dst}
        mov (8|M0)               r30.0<1>:d    r35.0<2;1,0>:uw
        mov (8|M0)               r32.0<1>:d    r31.1<2;1,0>:uw
        mad (8|M0)               r41.0<1>:f    r110.0<1;0>:f     r74.0<1;0>:f      r68.0<1>:f       {Compacted,$0.src}
        mov (8|M0)               r77.0<1>:d    r44.0<2;1,0>:uw                  {$11.dst}
        shl (8|M0)               r72.0<1>:d    acc0.0<1;1,0>:d   16:w
        shl (8|M0)               r80.0<1>:d    acc2.0<1;1,0>:d   16:w
        mov (8|M0)               r17.0<1>:d    r46.0<2;1,0>:uw                  {$13.dst}
        mad (8|M0)               r42.0<1>:f    r117.0<1;0>:f     r82.0<1;0>:f      r76.0<1>:f       {Compacted,$1.src}
        shl (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r15.0<1>:d    r49.1<2;1,0>:uw                  {$0.dst}
        mad (8|M0)               r43.0<1>:f    r111.0<1;0>:f     r90.0<1;0>:f      r84.0<1>:f       {Compacted,$2.src}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r52.0<1>:f    r115.0<1;0>:f     r98.0<1;0>:f      r92.0<1>:f       {Compacted,$3.src}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r53.0<1>:f    r120.0<1;0>:f     r22.0<1;0>:f      r8.0<1>:f        {Compacted,$4.src}
        shl (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r86.0<1>:d    r86.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r94.0<1>:d    r94.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc2.0<1>:d   r47.0<2;1,0>:uw                  {$14.dst}
        shl (8|M0)               r99.0<1>:d    r99.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   r121.0<1;0>:f     r54.0<1;0>:f      r40.0<1>:f       {Compacted}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r31.0<1>:d    r50.1<2;1,0>:uw                  {$1.dst}
        mad (8|M0)               acc1.0<1>:f   r118.0<1;0>:f     r38.0<1;0>:f      r24.0<1>:f       {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r76.0<1>:f    r119.0<1;0>:f     r70.0<1;0>:f      r56.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r82.0<1>:d    r48.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r84.0<1>:d    r44.1<2;1,0>:uw                  {F@6}
        mov (8|M0)               r90.0<1>:d    r48.1<2;1,0>:uw
        sync.nop                             null                             {Compacted,$12.dst}
        mov (8|M0)               r92.0<1>:d    r45.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r98.0<1>:d    r49.0<2;1,0>:uw
        mov (8|M0)               r8.0<1>:d     r45.1<2;1,0>:uw                  {F@4}
        mov (8|M0)               r22.0<1>:d    r50.0<2;1,0>:uw
        mov (8|M0)               r40.0<1>:d    r47.1<2;1,0>:uw                  {F@3}
        mov (8|M0)               r24.0<1>:d    r46.1<2;1,0>:uw                  {F@2}
        mov (8|M0)               r38.0<1>:d    r51.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r46.0<1>:d    r51.1<2;1,0>:uw
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r103.0<1;1,0>:ud  0x100:uw
        mov (8|M0)               r81.0<1>:d    r60.0<2;1,0>:uw                  {$3.dst}
        shl (8|M0)               r77.0<1>:d    r77.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r71.0<1>:f    r43.0<1;0>:f      r94.0<1;0>:f      r88.0<1>:f       {Compacted}
        shl (8|M0)               r33.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc2.0<1>:f   r41.0<1;0>:f      r78.0<1;0>:f      r72.0<1>:f       {Compacted,I@1}
        mad (8|M0)               r73.0<1>:f    r53.0<1;0>:f      r14.0<1;0>:f      r9.0<1>:f        {Compacted}
        mad (8|M0)               r75.0<1>:f    acc0.0<1;0>:f     r30.0<1;0>:f      r25.0<1>:f
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r74.0<1>:f    acc1.0<1;0>:f     r23.0<1;0>:f      r16.0<1>:f
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      r86.0<1;0>:f      r80.0<1>:f       {Compacted}
        shl (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r98.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r47.0<1>:d    r67.1<2;1,0>:uw                  {$10.dst}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r88.0<1>:d    r60.1<2;1,0>:uw                  {F@6}
        mov (8|M0)               r94.0<1>:d    r64.1<2;1,0>:uw                  {$7.dst}
        mad (8|M0)               acc1.0<1>:f   r52.0<1;0>:f      r99.0<1;0>:f      r96.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r41.0<1>:d    r63.1<2;1,0>:uw                  {F@6}
        sync.nop                             null                             {Compacted,$4.dst}
        mov (8|M0)               r9.0<1>:d     r61.1<2;1,0>:uw                  {F@5}
        mov (8|M0)               r14.0<1>:d    r65.1<2;1,0>:uw                  {$8.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r25.0<1>:d    r62.1<2;1,0>:uw                  {F@4}
        mov (8|M0)               r30.0<1>:d    r66.1<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r16.0<1>:d    r62.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r23.0<1>:d    r66.0<2;1,0>:uw
        mad (8|M0)               r80.0<1>:f    r76.0<1;0>:f      r39.0<1;0>:f      r32.0<1>:f       {Compacted}
        mov (8|M0)               r86.0<1>:d    r64.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r96.0<1>:d    r61.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r99.0<1>:d    r65.0<2;1,0>:uw
        mov (8|M0)               r32.0<1>:d    r63.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r39.0<1>:d    r67.0<2;1,0>:uw
        shl (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r48.0<1>:f    acc2.0<1;0>:f     r82.0<1;0>:f      r77.0<1>:f
        mad (8|M0)               r49.0<1>:f    acc0.0<1;0>:f     r90.0<1;0>:f      r84.0<1>:f
        mad (8|M0)               r50.0<1>:f    r71.0<1;0>:f      r98.0<1;0>:f      r92.0<1>:f       {Compacted}
        shl (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r60.0<1>:f    r73.0<1;0>:f      r22.0<1;0>:f      r17.0<1>:f       {Compacted}
        shl (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r94.0<1>:d    r94.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r8.0<1>:f
        shl (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r74.0<1;0>:f      r31.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r80.0<1;0>:f      r46.0<1;0>:f      r40.0<1>:f       {Compacted}
        shl (8|M0)               r86.0<1>:d    r86.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   r75.0<1;0>:f      r38.0<1;0>:f      r33.0<1>:f       {Compacted}
        shl (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r99.0<1>:d    r99.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r117.0<1>:f   r49.0<1;0>:f      r94.0<1;0>:f      r88.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r115.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r9.0<1>:f        {I@7}
        mad (8|M0)               r120.0<1>:f   r60.0<1;0>:f      r23.0<1;0>:f      r16.0<1>:f       {Compacted,A@6}
        mad (8|M0)               r118.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r25.0<1>:f
        mad (8|M0)               r119.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r41.0<1>:f
        mad (8|M0)               r110.0<1>:f   r48.0<1;0>:f      r86.0<1;0>:f      r81.0<1>:f       {Compacted,I@5}
        mad (8|M0)               r111.0<1>:f   r50.0<1;0>:f      r99.0<1;0>:f      r96.0<1>:f       {Compacted,I@3}
        mad (8|M0)               r121.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r32.0<1>:f       {I@1}
(~f0.0) goto (8|M0)                          L13760                  L13760
L10728:
(W)     mov (1|M0)               a0.2<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add3 (8|M0)              r2.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     1536:w
        add3 (8|M0)              r3.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     1540:w
        add3 (8|M0)              r6.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     1544:w
        add3 (8|M0)              r7.0<1>:d     r4.7<0;0>:d       r116.0<1;0>:d     1548:w
        add3 (8|M0)              r8.0<1>:d     r102.4<0;0>:d     r116.0<1;0>:d     1536:w
        add3 (8|M0)              r9.0<1>:d     r102.4<0;0>:d     r116.0<1;0>:d     1540:w               {F@7}
        add3 (8|M0)              r10.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1544:w
        add3 (8|M0)              r11.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1548:w
        send.ugm (8|M0)          r12      r2      null:0  a0.2        0x22100500           {ExBSO,A@7,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r13      r3      null:0  a0.2        0x22100500           {ExBSO,A@7,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r14      r6      null:0  a0.2        0x22100500           {ExBSO,A@6,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r15      r7      null:0  a0.2        0x22100500           {ExBSO,A@5,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r16      r8      null:0  a0.0        0x22100500           {ExBSO,A@4,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r17      r9      null:0  a0.0        0x22100500           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r10     null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r11     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r20.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1664:w
        add3 (8|M0)              r21.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1668:w
        add3 (8|M0)              r22.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1672:w
        add3 (8|M0)              r23.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1676:w
        add3 (8|M0)              r24.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1664:w
        add3 (8|M0)              r25.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1668:w               {F@5}
        add3 (8|M0)              r26.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1672:w
        add3 (8|M0)              r27.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1676:w
        send.ugm (8|M0)          r28      r20     null:0  a0.2        0x22100500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r29      r21     null:0  a0.2        0x22100500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r30      r22     null:0  a0.2        0x22100500           {ExBSO,A@6,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r31      r23     null:0  a0.2        0x22100500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r32      r24     null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r33      r25     null:0  a0.0        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r34      r26     null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r35      r27     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r36.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1792:w
        add3 (8|M0)              r37.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1796:w
        add3 (8|M0)              r38.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1800:w
        add3 (8|M0)              r39.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1804:w
        add3 (8|M0)              r40.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1792:w
        add3 (8|M0)              r41.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1796:w
        add3 (8|M0)              r42.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1800:w
        add3 (8|M0)              r43.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1804:w
        send.ugm (8|M0)          r44      r36     null:0  a0.2        0x22100500           {ExBSO,A@7,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r45      r37     null:0  a0.2        0x22100500           {ExBSO,A@7,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r46      r38     null:0  a0.2        0x22100500           {ExBSO,A@6,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r47      r39     null:0  a0.2        0x22100500           {ExBSO,A@5,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r48      r40     null:0  a0.0        0x22100500           {ExBSO,A@4,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r49      r41     null:0  a0.0        0x22100500           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r50      r42     null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r51      r43     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r52.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1920:w
        add3 (8|M0)              r53.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1924:w
        add3 (8|M0)              r54.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1928:w
        add3 (8|M0)              r55.0<1>:d    r4.7<0;0>:d       r116.0<1;0>:d     1932:w
        add3 (8|M0)              r56.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1920:w
        add3 (8|M0)              r57.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1924:w
        add3 (8|M0)              r58.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1928:w
        add3 (8|M0)              r59.0<1>:d    r102.4<0;0>:d     r116.0<1;0>:d     1932:w
        send.ugm (8|M0)          r60      r52     null:0  a0.2        0x22100500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r61      r53     null:0  a0.2        0x22100500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r62      r54     null:0  a0.2        0x22100500           {ExBSO,A@6,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r63      r55     null:0  a0.2        0x22100500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r64      r56     null:0  a0.0        0x22100500           {ExBSO,A@4,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r65      r57     null:0  a0.0        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r66      r58     null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r67      r59     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r12.0<2;1,0>:uw                  {$11.dst}
        mov (8|M0)               acc2.0<1>:d   r12.1<2;1,0>:uw
        mov (8|M0)               r84.0<1>:d    r13.0<2;1,0>:uw                  {$12.dst}
        mov (8|M0)               r92.0<1>:d    r13.1<2;1,0>:uw
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r8.0<1>:d     r14.0<2;1,0>:uw                  {$13.dst}
        mov (8|M0)               r24.0<1>:d    r14.1<2;1,0>:uw                  {$7.src}
        mov (8|M0)               r40.0<1>:d    r15.0<2;1,0>:uw                  {$14.dst}
        mov (8|M0)               r56.0<1>:d    r15.1<2;1,0>:uw                  {$7.src}
        mov (8|M0)               r74.0<1>:d    r16.0<2;1,0>:uw                  {$15.dst}
        mov (8|M0)               r82.0<1>:d    r16.1<2;1,0>:uw
        mov (8|M0)               r90.0<1>:d    r17.0<2;1,0>:uw                  {$0.dst}
        mov (8|M0)               r98.0<1>:d    r17.1<2;1,0>:uw
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r22.0<1>:d    r18.0<2;1,0>:uw                  {$1.dst}
        mov (8|M0)               r38.0<1>:d    r18.1<2;1,0>:uw                  {$13.src}
        mov (8|M0)               r54.0<1>:d    r19.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r70.0<1>:d    r19.1<2;1,0>:uw
        shl (8|M0)               r68.0<1>:d    acc0.0<1;1,0>:d   16:w
        shl (8|M0)               r76.0<1>:d    acc2.0<1;1,0>:d   16:w
        shl (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r28.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               acc2.0<1>:d   r28.1<2;1,0>:uw
        shl (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r88.0<1>:d    r29.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r96.0<1>:d    r29.1<2;1,0>:uw
        shl (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r9.0<1>:d     r30.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r16.0<1>:d    r30.1<2;1,0>:uw
        shl (8|M0)               r98.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r25.0<1>:d    r31.0<2;1,0>:uw                  {$6.dst}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r78.0<1>:d    r32.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r86.0<1>:d    r32.1<2;1,0>:uw
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r94.0<1>:d    r33.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r99.0<1>:d    r33.1<2;1,0>:uw
        shl (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r14.0<1>:d    r34.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r23.0<1>:d    r34.1<2;1,0>:uw
        shl (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    16:w               {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r39.0<1>:d    r35.1<2;1,0>:uw                  {$10.dst}
        mov (8|M0)               r30.0<1>:d    r35.0<2;1,0>:uw
        mov (8|M0)               r32.0<1>:d    r31.1<2;1,0>:uw
        mad (8|M0)               r41.0<1>:f    r110.0<1;0>:f     r74.0<1;0>:f      r68.0<1>:f       {Compacted,$0.src}
        mov (8|M0)               r77.0<1>:d    r44.0<2;1,0>:uw                  {$11.dst}
        shl (8|M0)               r72.0<1>:d    acc0.0<1;1,0>:d   16:w
        shl (8|M0)               r80.0<1>:d    acc2.0<1;1,0>:d   16:w
        mov (8|M0)               r17.0<1>:d    r46.0<2;1,0>:uw                  {$13.dst}
        mad (8|M0)               r42.0<1>:f    r117.0<1;0>:f     r82.0<1;0>:f      r76.0<1>:f       {Compacted,$1.src}
        shl (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r15.0<1>:d    r49.1<2;1,0>:uw                  {$0.dst}
        mad (8|M0)               r43.0<1>:f    r111.0<1;0>:f     r90.0<1;0>:f      r84.0<1>:f       {Compacted,$2.src}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r52.0<1>:f    r115.0<1;0>:f     r98.0<1;0>:f      r92.0<1>:f       {Compacted,$3.src}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r53.0<1>:f    r120.0<1;0>:f     r22.0<1;0>:f      r8.0<1>:f        {Compacted,$4.src}
        shl (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r86.0<1>:d    r86.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r94.0<1>:d    r94.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc2.0<1>:d   r47.0<2;1,0>:uw                  {$14.dst}
        shl (8|M0)               r99.0<1>:d    r99.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   r121.0<1;0>:f     r54.0<1;0>:f      r40.0<1>:f       {Compacted}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r31.0<1>:d    r50.1<2;1,0>:uw                  {$1.dst}
        mad (8|M0)               acc1.0<1>:f   r118.0<1;0>:f     r38.0<1;0>:f      r24.0<1>:f       {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r76.0<1>:f    r119.0<1;0>:f     r70.0<1;0>:f      r56.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r82.0<1>:d    r48.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r84.0<1>:d    r44.1<2;1,0>:uw                  {F@6}
        mov (8|M0)               r90.0<1>:d    r48.1<2;1,0>:uw
        sync.nop                             null                             {Compacted,$12.dst}
        mov (8|M0)               r92.0<1>:d    r45.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r98.0<1>:d    r49.0<2;1,0>:uw
        mov (8|M0)               r8.0<1>:d     r45.1<2;1,0>:uw                  {F@4}
        mov (8|M0)               r22.0<1>:d    r50.0<2;1,0>:uw
        mov (8|M0)               r40.0<1>:d    r47.1<2;1,0>:uw                  {F@3}
        mov (8|M0)               r24.0<1>:d    r46.1<2;1,0>:uw                  {F@2}
        mov (8|M0)               r38.0<1>:d    r51.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r46.0<1>:d    r51.1<2;1,0>:uw
        mov (8|M0)               r81.0<1>:d    r60.0<2;1,0>:uw                  {$3.dst}
        shl (8|M0)               r77.0<1>:d    r77.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r71.0<1>:f    r43.0<1;0>:f      r94.0<1;0>:f      r88.0<1>:f       {Compacted}
        shl (8|M0)               r33.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc2.0<1>:f   r41.0<1;0>:f      r78.0<1;0>:f      r72.0<1>:f       {Compacted,I@1}
        mad (8|M0)               r73.0<1>:f    r53.0<1;0>:f      r14.0<1;0>:f      r9.0<1>:f        {Compacted}
        mad (8|M0)               r75.0<1>:f    acc0.0<1;0>:f     r30.0<1;0>:f      r25.0<1>:f
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r74.0<1>:f    acc1.0<1;0>:f     r23.0<1;0>:f      r16.0<1>:f
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      r86.0<1;0>:f      r80.0<1>:f       {Compacted}
        shl (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r98.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r47.0<1>:d    r67.1<2;1,0>:uw                  {$10.dst}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r88.0<1>:d    r60.1<2;1,0>:uw                  {F@6}
        mov (8|M0)               r94.0<1>:d    r64.1<2;1,0>:uw                  {$7.dst}
        mad (8|M0)               acc1.0<1>:f   r52.0<1;0>:f      r99.0<1;0>:f      r96.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r41.0<1>:d    r63.1<2;1,0>:uw                  {F@6}
        sync.nop                             null                             {Compacted,$4.dst}
        mov (8|M0)               r9.0<1>:d     r61.1<2;1,0>:uw                  {F@5}
        mov (8|M0)               r14.0<1>:d    r65.1<2;1,0>:uw                  {$8.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r25.0<1>:d    r62.1<2;1,0>:uw                  {F@4}
        mov (8|M0)               r30.0<1>:d    r66.1<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r16.0<1>:d    r62.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r23.0<1>:d    r66.0<2;1,0>:uw
        mad (8|M0)               r80.0<1>:f    r76.0<1;0>:f      r39.0<1;0>:f      r32.0<1>:f       {Compacted}
        mov (8|M0)               r86.0<1>:d    r64.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r96.0<1>:d    r61.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r99.0<1>:d    r65.0<2;1,0>:uw
        mov (8|M0)               r32.0<1>:d    r63.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r39.0<1>:d    r67.0<2;1,0>:uw
        shl (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r48.0<1>:f    acc2.0<1;0>:f     r82.0<1;0>:f      r77.0<1>:f
        mad (8|M0)               r49.0<1>:f    acc0.0<1;0>:f     r90.0<1;0>:f      r84.0<1>:f
        mad (8|M0)               r50.0<1>:f    r71.0<1;0>:f      r98.0<1;0>:f      r92.0<1>:f       {Compacted}
        shl (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r60.0<1>:f    r73.0<1;0>:f      r22.0<1;0>:f      r17.0<1>:f       {Compacted}
        shl (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r94.0<1>:d    r94.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r8.0<1>:f
        shl (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r74.0<1;0>:f      r31.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r80.0<1;0>:f      r46.0<1;0>:f      r40.0<1>:f       {Compacted}
        shl (8|M0)               r86.0<1>:d    r86.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   r75.0<1;0>:f      r38.0<1;0>:f      r33.0<1>:f       {Compacted}
        shl (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r99.0<1>:d    r99.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r117.0<1>:f   r49.0<1;0>:f      r94.0<1;0>:f      r88.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r115.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r9.0<1>:f        {I@7}
        mad (8|M0)               r120.0<1>:f   r60.0<1;0>:f      r23.0<1;0>:f      r16.0<1>:f       {Compacted,A@6}
        mad (8|M0)               r118.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r25.0<1>:f
        mad (8|M0)               r119.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r41.0<1>:f
        mad (8|M0)               r110.0<1>:f   r48.0<1;0>:f      r86.0<1;0>:f      r81.0<1>:f       {Compacted,I@5}
        mad (8|M0)               r111.0<1>:f   r50.0<1;0>:f      r99.0<1;0>:f      r96.0<1>:f       {Compacted,I@3}
        mad (8|M0)               r121.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r32.0<1>:f       {I@1}
L13760:
        join (8|M0)                          L13776
L13776:
(W)     mov (4|M0)               r2.0<1>:ud    r110.4<1;1,0>:ud                 {F@3}
(W)     mov (4|M0)               r2.4<1>:ud    r110.0<1;1,0>:ud
(W)     mov (4|M0)               r6.0<1>:ud    r117.4<1;1,0>:ud
(W)     mov (4|M0)               r6.4<1>:ud    r117.0<1;1,0>:ud
(W)     mov (4|M0)               r8.0<1>:ud    r111.4<1;1,0>:ud                 {F@2}
(W)     mov (4|M0)               r8.4<1>:ud    r111.0<1;1,0>:ud
(W)     mov (4|M0)               r10.0<1>:ud   r115.4<1;1,0>:ud
(W)     mov (4|M0)               r10.4<1>:ud   r115.0<1;1,0>:ud
(W)     mov (4|M0)               r12.0<1>:ud   r120.4<1;1,0>:ud
(W)     mov (4|M0)               r12.4<1>:ud   r120.0<1;1,0>:ud
(W)     mov (4|M0)               r14.0<1>:ud   r118.4<1;1,0>:ud
(W)     mov (4|M0)               r14.4<1>:ud   r118.0<1;1,0>:ud
(W)     mov (4|M0)               r16.0<1>:ud   r121.4<1;1,0>:ud                 {F@1}
(W)     mov (4|M0)               r16.4<1>:ud   r121.0<1;1,0>:ud
(W)     mov (4|M0)               r18.0<1>:ud   r119.4<1;1,0>:ud
(W)     mov (4|M0)               r18.4<1>:ud   r119.0<1;1,0>:ud
        add (8|M0)               r3.0<1>:f     r110.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        add (8|M0)               r7.0<1>:f     r117.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        add (8|M0)               r9.0<1>:f     r111.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@7}
        add (8|M0)               r11.0<1>:f    r115.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,A@7}
        add (8|M0)               r13.0<1>:f    r120.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,A@7}
        add (8|M0)               r15.0<1>:f    r118.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,A@5}
        add (8|M0)               r17.0<1>:f    r121.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r19.0<1>:f    r119.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,A@1}
(W)     mov (2|M0)               r20.0<4>:ud   r3.2<4;1,0>:ud                   {F@7}
(W)     mov (2|M0)               r22.0<4>:ud   r7.2<4;1,0>:ud                   {F@7}
(W)     mov (2|M0)               r24.0<4>:ud   r9.2<4;1,0>:ud                   {F@6}
(W)     mov (2|M0)               r26.0<4>:ud   r11.2<4;1,0>:ud                  {F@5}
(W)     mov (2|M0)               r28.0<4>:ud   r13.2<4;1,0>:ud                  {F@4}
(W)     mov (2|M0)               r30.0<4>:ud   r15.2<4;1,0>:ud                  {F@3}
(W)     mov (2|M0)               r32.0<4>:ud   r17.2<4;1,0>:ud                  {F@2}
(W)     mov (2|M0)               r20.2<4>:ud   r3.0<4;1,0>:ud
(W)     mov (2|M0)               r34.0<4>:ud   r19.2<4;1,0>:ud                  {F@1}
(W)     mov (2|M0)               r22.2<4>:ud   r7.0<4;1,0>:ud
(W)     mov (2|M0)               r24.2<4>:ud   r9.0<4;1,0>:ud
(W)     mov (2|M0)               r26.2<4>:ud   r11.0<4;1,0>:ud
(W)     mov (2|M0)               r28.2<4>:ud   r13.0<4;1,0>:ud
(W)     mov (2|M0)               r30.2<4>:ud   r15.0<4;1,0>:ud
(W)     mov (2|M0)               r32.2<4>:ud   r17.0<4;1,0>:ud
(W)     mov (2|M0)               r20.1<4>:ud   r3.3<4;1,0>:ud
(W)     mov (2|M0)               r34.2<4>:ud   r19.0<4;1,0>:ud
(W)     mov (2|M0)               r22.1<4>:ud   r7.3<4;1,0>:ud
(W)     mov (2|M0)               r24.1<4>:ud   r9.3<4;1,0>:ud
(W)     mov (2|M0)               r26.1<4>:ud   r11.3<4;1,0>:ud
(W)     mov (2|M0)               r28.1<4>:ud   r13.3<4;1,0>:ud
(W)     mov (2|M0)               r30.1<4>:ud   r15.3<4;1,0>:ud
(W)     mov (2|M0)               r32.1<4>:ud   r17.3<4;1,0>:ud
(W)     mov (2|M0)               r20.3<4>:ud   r3.1<4;1,0>:ud
(W)     mov (2|M0)               r34.1<4>:ud   r19.3<4;1,0>:ud
(W)     mov (2|M0)               r22.3<4>:ud   r7.1<4;1,0>:ud
(W)     mov (2|M0)               r24.3<4>:ud   r9.1<4;1,0>:ud
(W)     mov (2|M0)               r26.3<4>:ud   r11.1<4;1,0>:ud
(W)     mov (2|M0)               r28.3<4>:ud   r13.1<4;1,0>:ud
(W)     mov (2|M0)               r30.3<4>:ud   r15.1<4;1,0>:ud
(W)     mov (2|M0)               r32.3<4>:ud   r17.1<4;1,0>:ud
(W)     mov (2|M0)               r34.3<4>:ud   r19.1<4;1,0>:ud
        add (8|M0)               r21.0<1>:f    r3.0<1;1,0>:f     r20.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r23.0<1>:f    r7.0<1;1,0>:f     r22.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r25.0<1>:f    r9.0<1;1,0>:f     r24.0<1;1,0>:f   {Compacted,I@6}
        add (8|M0)               r27.0<1>:f    r11.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,I@5}
        add (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,I@4}
        add (8|M0)               r31.0<1>:f    r15.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,I@3}
        add (8|M0)               r33.0<1>:f    r17.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,I@2}
        add (8|M0)               r35.0<1>:f    r19.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,I@1}
(W)     mov (4|M0)               r36.0<2>:ud   r21.1<2;1,0>:ud                  {F@7}
(W)     mov (4|M0)               r38.0<2>:ud   r23.1<2;1,0>:ud                  {F@7}
(W)     mov (4|M0)               r40.0<2>:ud   r25.1<2;1,0>:ud                  {F@6}
(W)     mov (4|M0)               r42.0<2>:ud   r27.1<2;1,0>:ud                  {F@5}
(W)     mov (4|M0)               r44.0<2>:ud   r29.1<2;1,0>:ud                  {F@4}
(W)     mov (4|M0)               r46.0<2>:ud   r31.1<2;1,0>:ud                  {F@3}
(W)     mov (4|M0)               r48.0<2>:ud   r33.1<2;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r36.1<2>:ud   r21.0<2;1,0>:ud
(W)     mov (4|M0)               r50.0<2>:ud   r35.1<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r38.1<2>:ud   r23.0<2;1,0>:ud
(W)     mov (4|M0)               r40.1<2>:ud   r25.0<2;1,0>:ud
(W)     mov (4|M0)               r42.1<2>:ud   r27.0<2;1,0>:ud
(W)     mov (4|M0)               r44.1<2>:ud   r29.0<2;1,0>:ud
(W)     mov (4|M0)               r46.1<2>:ud   r31.0<2;1,0>:ud
(W)     mov (4|M0)               r48.1<2>:ud   r33.0<2;1,0>:ud
(W)     mov (4|M0)               r50.1<2>:ud   r35.0<2;1,0>:ud
        add (8|M0)               r37.0<1>:f    r21.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r39.0<1>:f    r23.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r41.0<1>:f    r25.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,I@6}
        add (8|M0)               r43.0<1>:f    r27.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,I@5}
        add (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,I@4}
        add (8|M0)               acc1.0<1>:f   r31.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,I@3}
        add (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,I@2}
        add (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r37.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@7}
        add (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@7}
        add (8|M0)               acc2.0<1>:f   r41.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@7}
        add (8|M0)               acc3.0<1>:f   r43.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@7}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.6<0;1,0>:d     0:w
        add (8|M0)               r45.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        cmp (8|M0)    (eq)f0.0   null<1>:w     r102.0<1;1,0>:w   0:w
        shr (8|M0)               r54.0<1>:ud   r45.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r54.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r55.0<1>:d    acc0.0<1;0>:d     r45.0<1;0>:d      32767:w
        shr (8|M0)               r55.0<1>:ud   r55.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r122.0<1>:w   r55.0<2;1,0>:w                   {I@1}
(f1.1)  goto (8|M0)                          L17400                  L17400
L15224:
(~f0.0) goto (8|M0)                          L15368                  L15368
L15240:
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw
        cmp (8|M0)    (eq)f1.1   null<1>:uw    r101.8<0;1,0>:uw  r101.8<0;1,0>:uw
(W)     shl (1|M0)               r2.0<1>:d     r101.1<0;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     fbl (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:uw                   {I@1}
(W)     shl (1|M0)               r4.0<1>:ud    r4.0<0;1,0>:ud    1:w               {I@1}
(W)     add (1|M0)               a0.0<1>:uw    r4.0<0;1,0>:uw    0xF40:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r[a0.0]<0;1,0>:uw
(W)     send.slm (1|M0)          null     r2      r6:1    0x0            0x02000B04           {A@1,$11} // wr:1+1, rd:0; store.slm.d16u32.a32
L15368:
        join (8|M0)                          L17400
L15384:
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.slm (1|M0)          r2       r100    null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r100.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w
(~f1.0) goto (8|M0)                          L17400                  L17600
L15512:
(W)     mov (4|M0)               r2.0<1>:ud    0xC080400:uv
(W)     mov (1|M0)               r8.0<1>:hf    0x2:hf
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.slm (4|M0)          r3       r2      null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (1|M0)               r51.0<1>:hf   9.536743e-07:hf
(W)     mov (1|M0)               r83.0<1>:ud   0x18:uw
(W)     add (2|M0)               r53.0<1>:ud   r51.0<0;1,0>:uw   0x400:uv              {F@1}
(W)     send.slm (1|M0)          r85      r83     null:0  0x0            0x02100B00           {A@2,$15} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     send.slm (2|M0)          r55      r53     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (1|M0)               r92.0<1>:ud   0x1A:uw
(W)     mov (1|M0)               r4.0<1>:d     r3.1<0;1,0>:uw                   {$14.dst}
(W)     mov (1|M0)               r5.5<1>:d     r3.0<0;1,0>:uw
(W)     shl (1|M0)               r6.0<1>:d     r4.0<0;1,0>:d     16:w               {Compacted,I@2}
(W)     shl (1|M0)               r7.0<1>:d     r5.5<0;1,0>:d     16:w               {Compacted,I@2}
(W)     mov (1|M0)               r11.0<1>:d    r3.2<0;1,0>:uw
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {A@2}
(W)     shl (1|M0)               r13.0<1>:d    r11.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.0   r15.0<1>:f    r6.0<0;1,0>:f     r7.0<0;1,0>:f
(W)     mov (1|M0)               r19.0<1>:d    r3.3<0;1,0>:uw
(W&f0.1) sel (1|M0)              r9.0<1>:ud    r8.0<0;1,0>:uw    0x0:uw
(W)     shl (1|M0)               r21.0<1>:d    r19.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r10      r9      null:0  0x0            0x02100B00           {A@2,$1} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r26.0<1>:d    r3.4<0;1,0>:uw
(W)     mov (1|M0)               r33.0<1>:d    r3.5<0;1,0>:uw
(W)     shl (1|M0)               r28.0<1>:d    r26.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     shl (1|M0)               r35.0<1>:d    r33.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r40.0<1>:d    r3.6<0;1,0>:uw
(W)     mov (1|M0)               r47.0<1>:d    r3.7<0;1,0>:uw
(W)     mov (1|M0)               r12.0<1>:d    r10.0<0;1,0>:uw                  {$1.dst}
(W)     shl (1|M0)               r42.0<1>:d    r40.0<0;1,0>:d    16:w               {Compacted,I@3}
(W)     shl (1|M0)               r14.0<1>:d    r12.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     shl (1|M0)               r49.0<1>:d    r47.0<0;1,0>:d    16:w               {Compacted}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r13.0<0;1,0>:f    r14.0<0;1,0>:f   {I@2}
(W)     mov (1|M0)               r57.0<1>:d    r55.0<0;1,0>:uw                  {$0.dst}
(W)     mov (1|M0)               r64.0<1>:d    r55.1<0;1,0>:uw
(W)     shl (1|M0)               r59.0<1>:d    r57.0<0;1,0>:d    16:w               {Compacted,I@2}
(W&~f0.1) sel (1|M0)             r16.0<1>:d    -r15.0<0;1,0>:d   2:w               {F@2}
(W)     shl (1|M0)               r66.0<1>:d    r64.0<0;1,0>:d    16:w               {Compacted,I@3}
(W)     shl (1|M0)               r17.0<1>:d    r16.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     mov (1|M0)               r71.0<1>:d    r55.2<0;1,0>:uw
(W)     send.slm (1|M0)          r18      r17     null:0  0x0            0x02100B00           {A@2,$2} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     shl (1|M0)               r73.0<1>:d    r71.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r78.0<1>:d    r55.3<0;1,0>:uw
(W)     mov (1|M0)               r87.0<1>:d    r85.0<0;1,0>:uw                  {$15.dst}
(W)     shl (1|M0)               r80.0<1>:d    r78.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     shl (1|M0)               r89.0<1>:d    r87.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r94      r92     null:0  0x0            0x02100B00           {$3} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r20.0<1>:d    r18.0<0;1,0>:uw                  {$2.dst}
(W)     mov (1|M0)               r4.0<1>:ud    0x1C:uw
(W)     shl (1|M0)               r22.0<1>:d    r20.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r7       r4      null:0  0x0            0x02100500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32.a32
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r21.0<0;1,0>:f    r22.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r96.0<1>:d    r94.0<0;1,0>:uw                  {$3.dst}
(W&~f1.1) sel (1|M0)             r23.0<1>:d    r16.0<0;1,0>:d    3:w
(W)     shl (1|M0)               r98.0<1>:d    r96.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     shl (1|M0)               r24.0<1>:d    r23.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     mov (1|M0)               r9.0<1>:d     r7.0<0;1,0>:uw                   {$4.dst}
(W)     send.slm (1|M0)          r25      r24     null:0  0x0            0x02100B00           {A@2,$5} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     shl (1|M0)               r11.0<1>:d    r9.0<0;1,0>:d     16:w               {Compacted,I@1}
(W)     mov (1|M0)               r16.0<1>:d    r7.1<0;1,0>:uw
(W)     shl (1|M0)               r24.0<1>:d    r101.0<0;1,0>:d   3:w               {Compacted,$5.src}
(W)     shl (1|M0)               r18.0<1>:d    r16.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r27.0<1>:d    r25.0<0;1,0>:uw                  {$5.dst}
(W)     add (1|M0)               r25.0<1>:ud   r5.1<0;1,0>:d     r24.0<0;1,0>:d   {I@3}
(W)     shl (1|M0)               r29.0<1>:d    r27.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r28.0<0;1,0>:f    r29.0<0;1,0>:f   {I@1}
(W&~f1.0) sel (1|M0)             r30.0<1>:d    r23.0<0;1,0>:d    4:w
(W)     shl (1|M0)               r31.0<1>:d    r30.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r32      r31     null:0  0x0            0x02100B00           {A@1,$6} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r34.0<1>:d    r32.0<0;1,0>:uw                  {$6.dst}
(W)     shl (1|M0)               r36.0<1>:d    r34.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r35.0<0;1,0>:f    r36.0<0;1,0>:f   {I@1}
(W&~f0.1) sel (1|M0)             r37.0<1>:d    r30.0<0;1,0>:d    5:w
(W)     shl (1|M0)               r38.0<1>:d    r37.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r39      r38     null:0  0x0            0x02100B00           {A@1,$7} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r41.0<1>:d    r39.0<0;1,0>:uw                  {$7.dst}
(W)     shl (1|M0)               r43.0<1>:d    r41.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r42.0<0;1,0>:f    r43.0<0;1,0>:f   {I@1}
(W&~f1.1) sel (1|M0)             r44.0<1>:d    r37.0<0;1,0>:d    6:w
(W)     shl (1|M0)               r45.0<1>:d    r44.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r46      r45     null:0  0x0            0x02100B00           {A@1,$8} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r48.0<1>:d    r46.0<0;1,0>:uw                  {$8.dst}
(W)     shl (1|M0)               r50.0<1>:d    r48.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r49.0<0;1,0>:f    r50.0<0;1,0>:f   {I@1}
(W&~f1.1) sel (1|M0)             r52.0<1>:d    r44.0<0;1,0>:d    7:w
(W)     shl (1|M0)               r54.0<1>:d    r52.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r56      r54     null:0  0x0            0x02100B00           {A@1,$9} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r58.0<1>:d    r56.0<0;1,0>:uw                  {$9.dst}
(W)     shl (1|M0)               r60.0<1>:d    r58.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r59.0<0;1,0>:f    r60.0<0;1,0>:f   {I@1}
(W&~f1.0) sel (1|M0)             r61.0<1>:d    r52.0<0;1,0>:d    8:w
(W)     shl (1|M0)               r62.0<1>:d    r61.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r63      r62     null:0  0x0            0x02100B00           {A@1,$10} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r65.0<1>:d    r63.0<0;1,0>:uw                  {$10.dst}
(W)     shl (1|M0)               r67.0<1>:d    r65.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r66.0<0;1,0>:f    r67.0<0;1,0>:f   {I@1}
(W&~f0.1) sel (1|M0)             r68.0<1>:d    r61.0<0;1,0>:d    9:w
(W)     shl (1|M0)               r69.0<1>:d    r68.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r70      r69     null:0  0x0            0x02100B00           {A@1,$12} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r72.0<1>:d    r70.0<0;1,0>:uw                  {$12.dst}
(W)     shl (1|M0)               r74.0<1>:d    r72.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r73.0<0;1,0>:f    r74.0<0;1,0>:f   {I@1}
(W&~f1.1) sel (1|M0)             r75.0<1>:d    r68.0<0;1,0>:d    10:w
(W)     shl (1|M0)               r76.0<1>:d    r75.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r77      r76     null:0  0x0            0x02100B00           {A@1,$14} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r79.0<1>:d    r77.0<0;1,0>:uw                  {$14.dst}
(W)     shl (1|M0)               r81.0<1>:d    r79.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r80.0<0;1,0>:f    r81.0<0;1,0>:f   {I@1}
(W&~f1.0) sel (1|M0)             r82.0<1>:d    r75.0<0;1,0>:d    11:w
(W)     shl (1|M0)               r84.0<1>:d    r82.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r86      r84     null:0  0x0            0x02100B00           {A@1,$15} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r88.0<1>:d    r86.0<0;1,0>:uw                  {$15.dst}
(W)     shl (1|M0)               r90.0<1>:d    r88.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r89.0<0;1,0>:f    r90.0<0;1,0>:f   {I@1}
(W&~f0.1) sel (1|M0)             r91.0<1>:d    r82.0<0;1,0>:d    12:w
(W)     shl (1|M0)               r93.0<1>:d    r91.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r95      r93     null:0  0x0            0x02100B00           {A@1,$0} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r97.0<1>:d    r95.0<0;1,0>:uw                  {$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r97.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r98.0<0;1,0>:f    r2.0<0;1,0>:f    {I@1}
(W&~f1.1) sel (1|M0)             r3.0<1>:d     r91.0<0;1,0>:d    13:w
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r8       r6      null:0  0x0            0x02100B00           {A@1,$1} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r10.0<1>:d    r8.0<0;1,0>:uw                   {$1.dst}
(W)     shl (1|M0)               r12.0<1>:d    r10.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r11.0<0;1,0>:f    r12.0<0;1,0>:f   {I@1}
(W&~f1.0) sel (1|M0)             r13.0<1>:d    r3.0<0;1,0>:d     14:w
(W)     shl (1|M0)               r14.0<1>:d    r13.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r15      r14     null:0  0x0            0x02100B00           {A@1,$2} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r17.0<1>:d    r15.0<0;1,0>:uw                  {$2.dst}
(W)     shl (1|M0)               r19.0<1>:d    r17.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r18.0<0;1,0>:f    r19.0<0;1,0>:f   {I@1}
(W&~f0.1) sel (1|M0)             r20.0<1>:d    r13.0<0;1,0>:d    15:w
(W)     shl (1|M0)               r21.0<1>:d    r20.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     add (1|M0)               r23.1<1>:d    r101.2<0;1,0>:d   r20.0<0;1,0>:d
(W)     send.slm (1|M0)          r22      r21     null:0  0x0            0x02100B00           {A@2,$3} // wr:1+0, rd:1; load.slm.d16u32.a32
(W)     mov (1|M0)               r23.0<1>:d    r22.0<0;1,0>:uw                  {$3.dst}
(W)     mov (2|M0)               r26.0<1>:f    r23.0<1;1,0>:f                   {Compacted,A@1}
(W)     send.ugm (1|M0)          null     r25     r26:1   a0.0        0x22009504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
        goto (8|M0)                          L17400                  L17600
L17400:
        join (8|M0)                          L17600
L17416:
(~f0.0) goto (8|M0)                          L17600                  L17600
L17432:
(W)     mov (1|M0)               f1.0<1>:uw    0x0:uw
        cmp (8|M0)    (eq)f1.0   null<1>:uw    r101.9<0;1,0>:uw  r101.9<0;1,0>:uw
(W)     shl (1|M0)               r2.0<1>:d     r101.2<0;1,0>:d   1:w               {Compacted,$11.src}
        sync.nop                             null                             {Compacted,$13.src}
(W)     add (1|M0)               r3.0<1>:ud    r5.1<0;1,0>:d     r2.0<0;1,0>:d    {I@1}
(W)     mov (1|M0)               r4.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     fbl (1|M0)               r5.5<1>:ud    r4.0<0;1,0>:uw                   {I@1}
(W)     shl (1|M0)               r5.5<1>:ud    r5.5<0;1,0>:ud    1:w               {I@1}
(W)     add (1|M0)               a0.0<1>:uw    r5.10<0;1,0>:uw   0xF40:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r[a0.0]<0;1,0>:uw
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@2,$5} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L17600:
        join (8|M0)                          L17616
L17616:
(W)     mov (8|M0)               r127.0<1>:f   r100.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17640:
(W)     mov (16|M0)              null<1>:ud    0x8145EF4E:ud
(W)     mov (16|M0)              null<1>:ud    0xB5DC1737:ud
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
