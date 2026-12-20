// Eight subgroups reduce consecutive K blocks. SLM rows stride eight words so lanes access adjacent output channels.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r51.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r55.0<1>:d    r51.7<0;1,0>:d    3:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r55.0<0;1,0>:ud   r5.5<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L5456                  L5456
L336:
(W)     mov (1|M0)               r55.1<1>:d    r2.0<0;1,0>:uw                   {$0.dst}
(W)     shl (1|M0)               r3.0<1>:d     r51.1<0;1,0>:d    3:w               {Compacted,$1.dst}
(W)     shl (1|M0)               r55.2<1>:d    r55.1<0;1,0>:d    9:w               {I@2}
        mov (8|M0)               r75.0<1>:d    r1.0<1;1,0>:uw
(W)     sel (1|M0)    (lt)f0.0   r4.3<1>:ud    r55.2<0;1,0>:ud   0xD00:uw              {I@2}
        add3 (8|M0)              r67.0<1>:d    r3.0<0;0>:d       r75.0<1;0>:d      r4.0<0>:d        {I@2}
(W)     add (1|M0)               r55.3<1>:d    r4.3<0;1,0>:d     512:w               {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r55.2<0;1,0>:ud   r55.3<0;1,0>:ud  {I@1}
(f0.1)  goto (8|M0)                          L576                  L576
L464:
        mov (8|M0)               r71.0<1>:ud   0x0:ud
        mov (8|M0)               r78.0<1>:ud   0x0:ud
        mov (8|M0)               r101.0<1>:ud  0x0:ud
        mov (8|M0)               r102.0<1>:ud  0x0:ud
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L576                  L4344
L576:
        join (8|M0)                          L4344
L592:
(W)     add (1|M0)               r3.0<1>:d     r5.5<0;1,0>:d     -1:w               {Compacted}
(W)     add (1|M0)               r4.3<1>:d     r55.0<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r5.0<1>:d     r55.0<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r6.4<1>:d     r55.0<0;1,0>:d    3:w               {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r55.0<0;1,0>:d    4:w               {Compacted}
(W)     add (1|M0)               r8.0<1>:d     r55.0<0;1,0>:d    5:w               {Compacted}
(W)     add (1|M0)               r9.0<1>:d     r55.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r10.0<1>:d    r55.0<0;1,0>:d    7:w               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted,I@7}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r55.4<1>:ud   r55.0<0;1,0>:ud   r3.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r55.5<1>:ud   r4.3<0;1,0>:ud    r3.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r55.6<1>:ud   r5.0<0;1,0>:ud    r3.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r55.7<1>:ud   r6.4<0;1,0>:ud    r3.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r79.0<1>:ud   r7.0<0;1,0>:ud    r3.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r79.1<1>:ud   r8.0<0;1,0>:ud    r3.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r79.2<1>:ud   r9.0<0;1,0>:ud    r3.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r79.3<1>:ud   r10.0<0;1,0>:ud   r3.0<0;1,0>:ud   {I@7}
L848:
(W)     shl (1|M0)               r4.3<1>:d     r55.2<0;1,0>:d    2:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r5.0<1>:d     r55.2<0;1,0>:d    896:w               {Compacted}
(W)     mad (1|M0)               r7.0<1>:ud    r4.3<0;0>:d       r55.4<0;0>:d      15360:w               {I@3}
(W)     mad (1|M0)               r8.0<1>:ud    r4.3<0;0>:d       r55.5<0;0>:d      15360:w
(W)     mad (1|M0)               r9.0<1>:ud    r4.3<0;0>:d       r55.6<0;0>:d      15360:w
(W)     mad (1|M0)               r10.0<1>:ud   r4.3<0;0>:d       r55.7<0;0>:d      15360:w
(W)     mad (1|M0)               r11.0<1>:ud   r4.3<0;0>:d       r79.0<0;0>:d      15360:w
(W)     mad (1|M0)               r12.0<1>:ud   r4.3<0;0>:d       r79.1<0;0>:d      15360:w
(W)     mad (1|M0)               r13.0<1>:ud   r4.3<0;0>:d       r79.2<0;0>:d      15360:w
(W)     mad (1|M0)               r14.0<1>:ud   r4.3<0;0>:d       r79.3<0;0>:d      15360:w
(W)     send.ugm (1|M0)          r16      r7      null:0  a0.0        0x2210C500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r17      r8      null:0  a0.0        0x2210C500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r9      null:0  a0.0        0x2210C500           {ExBSO,A@6,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r19      r10     null:0  a0.0        0x2210C500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r20      r11     null:0  a0.0        0x2210C500           {ExBSO,A@4,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r21      r12     null:0  a0.0        0x2210C500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r22      r13     null:0  a0.0        0x2210C500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r23      r14     null:0  a0.0        0x2210C500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r67.0<1;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r25.0<1>:d    r5.0<0;1,0>:d     896:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    acc0.0<1;1,0>:d   2:w
        add (8|M0)               acc0.0<1>:d   r25.0<0;1,0>:d    r67.0<1;1,0>:d   {I@2}
        send.ugm (8|M0)          r26      r24     null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r27.0<1>:d    acc0.0<1;1,0>:d   2:w
        add (8|M0)               r29.0<1>:d    r24.0<1;1,0>:d    7168:w
        send.ugm (8|M0)          r28      r27     null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r30      r29     null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r31.0<1>:d    r24.0<1;1,0>:d    10752:w
        add (8|M0)               r33.0<1>:d    r24.0<1;1,0>:d    14336:w
        send.ugm (8|M0)          r32      r31     null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r34      r33     null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r35.0<1>:d    r24.0<1;1,0>:d    17920:w
        add (8|M0)               r37.0<1>:d    r24.0<1;1,0>:d    21504:w
        send.ugm (8|M0)          r36      r35     null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r38      r37     null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r39.0<1>:d    r24.0<1;1,0>:d    25088:w
(W)     add (1|M0)               r55.2<1>:d    r55.2<0;1,0>:d    8:w
        send.ugm (8|M0)          r40      r39     null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r55.2<0;1,0>:ud   r55.3<0;1,0>:ud  {I@1}
(W)     mov (8|M0)               r41.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$3.dst}
(W)     mov (8|M0)               r42.0<1>:f    r17.0<1;1,0>:f                   {Compacted,$4.dst}
(W)     mov (8|M0)               r43.0<1>:f    r18.0<1;1,0>:f                   {Compacted,$5.dst}
(W)     mov (8|M0)               r44.0<1>:f    r19.0<1;1,0>:f                   {Compacted,$6.dst}
(W)     mov (8|M0)               r45.0<1>:f    r20.0<1;1,0>:f                   {Compacted,$7.dst}
(W)     mov (8|M0)               r46.0<1>:f    r21.0<1;1,0>:f                   {Compacted,$8.dst}
(W)     mov (8|M0)               r47.0<1>:f    r22.0<1;1,0>:f                   {Compacted,$9.dst}
(W)     mov (8|M0)               r48.0<1>:f    r23.0<1;1,0>:f                   {Compacted,$10.dst}
(W)     shl (1|M0)               r52.0<1>:d    r41.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r53.0<1>:d    r42.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r56.0<1>:d    r43.0<0;1,0>:d    16:w               {Compacted,F@6}
(W)     shl (1|M0)               r57.0<1>:d    r44.0<0;1,0>:d    16:w               {Compacted,F@5}
(W)     shl (1|M0)               r60.0<1>:d    r45.0<0;1,0>:d    16:w               {Compacted,F@4}
(W)     shl (1|M0)               r61.0<1>:d    r46.0<0;1,0>:d    16:w               {Compacted,F@3}
(W)     shl (1|M0)               r64.0<1>:d    r47.0<0;1,0>:d    16:w               {Compacted,F@2}
(W)     shl (1|M0)               r65.0<1>:d    r48.0<0;1,0>:d    16:w               {Compacted,F@1}
        shl (8|M0)               r50.0<1>:d    r26.0<1;1,0>:d    16:w               {Compacted,$11.dst}
(W)     and (1|M0)               r69.0<1>:d    r41.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r72.0<1>:d    r42.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r76.0<1>:d    r43.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r80.0<1>:d    r44.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r84.0<1>:d    r45.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r88.0<1>:d    r46.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r92.0<1>:d    r47.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r96.0<1>:d    r48.0<0;1,0>:d    -65536:d
        and (8|M0)               r66.0<1>:d    r26.0<1;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   r71.0<1;0>:f      r50.0<1;0>:f      r52.0<0>:f       {Compacted,I@7}
        mad (8|M0)               acc1.0<1>:f   r78.0<1;0>:f      r50.0<1;0>:f      r53.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r101.0<1;0>:f     r50.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r102.0<1;0>:f     r50.0<1;0>:f      r57.0<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r103.0<1;0>:f     r50.0<1;0>:f      r60.0<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r104.0<1;0>:f     r50.0<1;0>:f      r61.0<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r105.0<1;0>:f     r50.0<1;0>:f      r64.0<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r106.0<1;0>:f     r50.0<1;0>:f      r65.0<0>:f       {Compacted}
(W)     shl (1|M0)               r16.0<1>:d    r41.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r17.0<1>:d    r42.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r20.0<1>:d    r43.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r21.0<1>:d    r44.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r24.0<1>:d    r45.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r25.0<1>:d    r46.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r29.0<1>:d    r47.1<0;1,0>:d    16:w               {Compacted,$13.src}
(W)     shl (1|M0)               r33.0<1>:d    r48.1<0;1,0>:d    16:w               {Compacted,$15.src}
        shl (8|M0)               r14.0<1>:d    r28.0<1;1,0>:d    16:w               {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r69.0<0>:f       {Compacted,I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r76.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r81.0<1;0>:f      r66.0<1;0>:f      r84.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r7.0<1>:f     r85.0<1;0>:f      r66.0<1;0>:f      r88.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r89.0<1;0>:f      r66.0<1;0>:f      r92.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     r93.0<1;0>:f      r66.0<1;0>:f      r96.0<0>:f       {Compacted,F@7}
        and (8|M0)               r35.0<1>:d    r28.0<1;1,0>:d    -65536:d               {$0.src}
(W)     and (1|M0)               r52.0<1>:d    r41.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r56.0<1>:d    r42.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r60.0<1>:d    r43.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r64.0<1>:d    r44.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r73.0<1>:d    r45.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r76.0<1>:d    r46.1<0;1,0>:d    -65536:d               {F@6}
(W)     and (1|M0)               r80.0<1>:d    r47.1<0;1,0>:d    -65536:d               {F@5}
(W)     and (1|M0)               r84.0<1>:d    r48.1<0;1,0>:d    -65536:d               {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r16.0<0>:f       {Compacted,I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r20.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r21.0<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r3.0<1;0>:f       r14.0<1;0>:f      r24.0<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r7.0<1;0>:f       r14.0<1;0>:f      r25.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r77.0<1>:f    r8.0<1;0>:f       r14.0<1;0>:f      r29.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r81.0<1>:f    r9.0<1;0>:f       r14.0<1;0>:f      r33.0<0>:f       {Compacted,F@7}
(W)     shl (1|M0)               r4.3<1>:d     r42.2<0;1,0>:d    16:w
(W)     shl (1|M0)               r5.0<1>:d     r43.2<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r12.0<1>:d    r46.2<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r13.0<1>:d    r47.2<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r16.0<1>:d    r48.2<0;1,0>:d    16:w               {Compacted,F@7}
        shl (8|M0)               r98.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted,$13.dst}
(W)     shl (1|M0)               r100.0<1>:d   r41.2<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r44.2<0;1,0>:d    16:w               {Compacted,F@2}
(W)     shl (1|M0)               r9.0<1>:d     r45.2<0;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r52.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r60.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r35.0<1;0>:f      r64.0<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r72.0<1;0>:f      r35.0<1;0>:f      r73.0<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r74.0<1;0>:f      r35.0<1;0>:f      r76.0<0>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r77.0<1;0>:f      r35.0<1;0>:f      r80.0<0>:f       {Compacted,I@7}
        mad (8|M0)               r92.0<1>:f    r81.0<1;0>:f      r35.0<1;0>:f      r84.0<0>:f       {Compacted,I@7}
(W)     and (1|M0)               r37.0<1>:d    r45.2<0;1,0>:d    -65536:d               {$1.src}
        and (8|M0)               r18.0<1>:d    r30.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r28.0<1>:d    r43.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r21.0<1>:d    r41.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r24.0<1>:d    r42.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r33.0<1>:d    r44.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r49.0<1>:d    r46.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r53.0<1>:d    r47.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r56.0<1>:d    r48.2<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r100.0<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r98.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r98.0<1;0>:f      r8.0<0>:f        {Compacted,I@7}
        mad (8|M0)               r35.0<1>:f    r89.0<1;0>:f      r98.0<1;0>:f      r9.0<0>:f        {Compacted,A@7}
        sync.nop                             null                             {Compacted,$2.src}
        mad (8|M0)               r39.0<1>:f    r90.0<1;0>:f      r98.0<1;0>:f      r12.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r52.0<1>:f    r91.0<1;0>:f      r98.0<1;0>:f      r13.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    r92.0<1;0>:f      r98.0<1;0>:f      r16.0<0>:f       {Compacted,F@7}
        shl (8|M0)               r70.0<1>:d    r32.0<1;1,0>:d    16:w               {Compacted,$14.dst}
(W)     shl (1|M0)               r72.0<1>:d    r41.3<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r73.0<1>:d    r42.3<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r76.0<1>:d    r43.3<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r77.0<1>:d    r44.3<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r80.0<1>:d    r45.3<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r81.0<1>:d    r46.3<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r84.0<1>:d    r47.3<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r85.0<1>:d    r48.3<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r21.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r24.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r28.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r18.0<1;0>:f      r33.0<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r35.0<1;0>:f      r18.0<1;0>:f      r37.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r62.0<1>:f    r39.0<1;0>:f      r18.0<1;0>:f      r49.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r63.0<1>:f    r52.0<1;0>:f      r18.0<1;0>:f      r53.0<0>:f       {Compacted,A@7}
        mad (8|M0)               r64.0<1>:f    r54.0<1;0>:f      r18.0<1;0>:f      r56.0<0>:f       {Compacted,A@7}
(W)     and (1|M0)               r96.0<1>:d    r43.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r100.0<1>:d   r44.3<0;1,0>:d    -65536:d
        and (8|M0)               r86.0<1>:d    r32.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r4.3<1>:d     r45.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.0<1>:d     r46.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r89.0<1>:d    r41.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.0<1>:d    r47.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r92.0<1>:d    r42.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.0<1>:d    r48.3<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r73.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r76.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r70.0<1;0>:f      r77.0<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r61.0<1;0>:f      r70.0<1;0>:f      r80.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r7.0<1>:f     r62.0<1;0>:f      r70.0<1;0>:f      r81.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     r63.0<1;0>:f      r70.0<1;0>:f      r84.0<0>:f       {Compacted,A@7}
        mad (8|M0)               r13.0<1>:f    r64.0<1;0>:f      r70.0<1;0>:f      r85.0<0>:f       {Compacted,A@7}
        shl (8|M0)               r30.0<1>:d    r34.0<1;1,0>:d    16:w               {Compacted,$15.dst}
(W)     shl (1|M0)               r33.0<1>:d    r42.4<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r37.0<1>:d    r43.4<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r49.0<1>:d    r44.4<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r52.0<1>:d    r45.4<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r53.0<1>:d    r46.4<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r56.0<1>:d    r47.4<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r32.0<1>:d    r41.4<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r57.0<1>:d    r48.4<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r89.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r92.0<0>:f       {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r96.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r86.0<1;0>:f      r100.0<0>:f      {Compacted}
        mad (8|M0)               r21.0<1>:f    r3.0<1;0>:f       r86.0<1;0>:f      r4.3<0>:f        {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r7.0<1;0>:f       r86.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r9.0<1;0>:f       r86.0<1;0>:f      r12.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r13.0<1;0>:f      r86.0<1;0>:f      r16.0<0>:f       {Compacted,A@7}
(W)     and (1|M0)               r68.0<1>:d    r43.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r72.0<1>:d    r44.4<0;1,0>:d    -65536:d
        and (8|M0)               r58.0<1>:d    r34.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r76.0<1>:d    r45.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r61.0<1>:d    r41.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r80.0<1>:d    r46.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r84.0<1>:d    r47.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r64.0<1>:d    r42.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r88.0<1>:d    r48.4<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r32.0<0>:f       {Compacted,I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r33.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r37.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r49.0<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r21.0<1;0>:f      r30.0<1;0>:f      r52.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r77.0<1>:f    r22.0<1;0>:f      r30.0<1;0>:f      r53.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r81.0<1>:f    r23.0<1;0>:f      r30.0<1;0>:f      r56.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r85.0<1>:f    r24.0<1;0>:f      r30.0<1;0>:f      r57.0<0>:f       {Compacted,A@7}
(W)     shl (1|M0)               r5.0<1>:d     r43.5<0;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r98.0<1>:d    r36.0<1;1,0>:d    16:w               {Compacted,$0.dst}
(W)     shl (1|M0)               r100.0<1>:d   r41.5<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r42.5<0;1,0>:d    16:w
(W)     shl (1|M0)               r8.0<1>:d     r44.5<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r45.5<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r12.0<1>:d    r46.5<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r13.0<1>:d    r47.5<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r16.0<1>:d    r48.5<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r61.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r64.0<0>:f       {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r68.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r58.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r73.0<1;0>:f      r58.0<1;0>:f      r76.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r94.0<1>:f    r77.0<1;0>:f      r58.0<1;0>:f      r80.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r95.0<1>:f    r81.0<1;0>:f      r58.0<1;0>:f      r84.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r96.0<1>:f    r85.0<1;0>:f      r58.0<1;0>:f      r88.0<0>:f       {Compacted,A@7}
(W)     and (1|M0)               r28.0<1>:d    r43.5<0;1,0>:d    -65536:d
(W)     and (1|M0)               r32.0<1>:d    r44.5<0;1,0>:d    -65536:d
        and (8|M0)               r18.0<1>:d    r36.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r49.0<1>:d    r46.5<0;1,0>:d    -65536:d
(W)     and (1|M0)               r21.0<1>:d    r41.5<0;1,0>:d    -65536:d
(W)     and (1|M0)               r53.0<1>:d    r47.5<0;1,0>:d    -65536:d
(W)     and (1|M0)               r56.0<1>:d    r48.5<0;1,0>:d    -65536:d
(W)     and (1|M0)               r24.0<1>:d    r42.5<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r100.0<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r98.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r98.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               r33.0<1>:f    r93.0<1;0>:f      r98.0<1;0>:f      r9.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r37.0<1>:f    r94.0<1;0>:f      r98.0<1;0>:f      r12.0<0>:f       {Compacted,A@7}
        mad (8|M0)               r52.0<1>:f    r95.0<1;0>:f      r98.0<1;0>:f      r13.0<0>:f       {Compacted,A@7}
        mad (8|M0)               r54.0<1>:f    r96.0<1;0>:f      r98.0<1;0>:f      r16.0<0>:f       {Compacted,A@7}
(W)     and (1|M0)               r36.0<1>:d    r45.5<0;1,0>:d    -65536:d
        shl (8|M0)               r70.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted,$1.dst}
(W)     shl (1|M0)               r72.0<1>:d    r41.6<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r73.0<1>:d    r42.6<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r76.0<1>:d    r43.6<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r77.0<1>:d    r44.6<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r80.0<1>:d    r45.6<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r81.0<1>:d    r46.6<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r84.0<1>:d    r47.6<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r85.0<1>:d    r48.6<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r21.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r24.0<0>:f       {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r28.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r18.0<1;0>:f      r32.0<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r33.0<1;0>:f      r18.0<1;0>:f      r36.0<0>:f       {Compacted,A@7}
        mad (8|M0)               r62.0<1>:f    r37.0<1;0>:f      r18.0<1;0>:f      r49.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r63.0<1>:f    r52.0<1;0>:f      r18.0<1;0>:f      r53.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r64.0<1>:f    r54.0<1;0>:f      r18.0<1;0>:f      r56.0<0>:f       {Compacted,F@7}
        and (8|M0)               r86.0<1>:d    r38.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r89.0<1>:d    r41.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r100.0<1>:d   r44.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.3<1>:d     r45.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r92.0<1>:d    r42.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.0<1>:d     r46.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.0<1>:d    r47.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r96.0<1>:d    r43.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.0<1>:d    r48.6<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r73.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r76.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r70.0<1;0>:f      r77.0<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r61.0<1;0>:f      r70.0<1;0>:f      r80.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r7.0<1>:f     r62.0<1;0>:f      r70.0<1;0>:f      r81.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     r63.0<1;0>:f      r70.0<1;0>:f      r84.0<0>:f       {Compacted,A@7}
        mad (8|M0)               r13.0<1>:f    r64.0<1;0>:f      r70.0<1;0>:f      r85.0<0>:f       {Compacted,A@7}
        shl (8|M0)               r30.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted,$2.dst}
(W)     shl (1|M0)               r32.0<1>:d    r41.7<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r33.0<1>:d    r42.7<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r36.0<1>:d    r43.7<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r37.0<1>:d    r44.7<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r49.0<1>:d    r45.7<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r52.0<1>:d    r46.7<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r53.0<1>:d    r47.7<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r56.0<1>:d    r48.7<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r89.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r92.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r96.0<0>:f       {Compacted,I@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r86.0<1;0>:f      r100.0<0>:f      {Compacted}
        mad (8|M0)               r21.0<1>:f    r3.0<1;0>:f       r86.0<1;0>:f      r4.3<0>:f        {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r7.0<1;0>:f       r86.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r9.0<1;0>:f       r86.0<1;0>:f      r12.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r13.0<1;0>:f      r86.0<1;0>:f      r16.0<0>:f       {Compacted,A@7}
(W)     and (1|M0)               r68.0<1>:d    r43.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r72.0<1>:d    r44.7<0;1,0>:d    -65536:d
        and (8|M0)               r58.0<1>:d    r40.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r76.0<1>:d    r45.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r61.0<1>:d    r41.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r80.0<1>:d    r46.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r84.0<1>:d    r47.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r64.0<1>:d    r42.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r88.0<1>:d    r48.7<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r32.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r33.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r36.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r37.0<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r21.0<1;0>:f      r30.0<1;0>:f      r49.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r77.0<1>:f    r22.0<1;0>:f      r30.0<1;0>:f      r52.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r81.0<1>:f    r23.0<1;0>:f      r30.0<1;0>:f      r53.0<0>:f       {Compacted,A@7}
        mad (8|M0)               r85.0<1>:f    r24.0<1;0>:f      r30.0<1;0>:f      r56.0<0>:f       {Compacted,A@7}
        mad (8|M0)               r71.0<1>:f    acc0.0<1;0>:f     r58.0<1;0>:f      r61.0<0>:f       {Compacted,A@5}
        mad (8|M0)               r78.0<1>:f    acc1.0<1;0>:f     r58.0<1;0>:f      r64.0<0>:f       {Compacted,I@2}
        mad (8|M0)               r101.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r68.0<0>:f       {Compacted}
        mad (8|M0)               r102.0<1>:f   acc3.0<1;0>:f     r58.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r73.0<1;0>:f      r58.0<1;0>:f      r76.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r104.0<1>:f   r77.0<1;0>:f      r58.0<1;0>:f      r80.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r105.0<1>:f   r81.0<1;0>:f      r58.0<1;0>:f      r84.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r106.0<1>:f   r85.0<1;0>:f      r58.0<1;0>:f      r88.0<0>:f       {Compacted,A@1}
(f1.1)  goto.b (8|M0)                        L4344                  L848
L4344:
        join (8|M0)                          L5456
L4360:
(W)     shl (1|M0)               r4.3<1>:d     r55.1<0;1,0>:d    5:w
        shl (8|M0)               r82.0<1>:d    r75.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r7.0<1>:d     r4.3<0;1,0>:d     r82.0<1;1,0>:d   {Compacted,I@1}
        add3 (8|M0)              r8.0<1>:d     r4.3<0;0>:d       r82.0<1;0>:d      256:w
        add3 (8|M0)              r9.0<1>:d     r4.3<0;0>:d       r82.0<1;0>:d      512:w
        add3 (8|M0)              r10.0<1>:d    r4.3<0;0>:d       r82.0<1;0>:d      768:w
        add3 (8|M0)              r11.0<1>:d    r4.3<0;0>:d       r82.0<1;0>:d      1024:w
        add3 (8|M0)              r12.0<1>:d    r4.3<0;0>:d       r82.0<1;0>:d      1280:w
        add3 (8|M0)              r13.0<1>:d    r4.3<0;0>:d       r82.0<1;0>:d      1536:w
        add3 (8|M0)              r14.0<1>:d    r4.3<0;0>:d       r82.0<1;0>:d      1792:w
        send.slm (8|M0)          null     r7      r71:1   0x0            0x02000504           {A@7,$3} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r8      r78:1   0x0            0x02000504           {A@7,$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r101:1  0x0            0x02000504           {A@6,$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r10     r102:1  0x0            0x02000504           {A@5,$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r103:1  0x0            0x02000504           {A@4,$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r12     r104:1  0x0            0x02000504           {A@3,$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r13     r105:1  0x0            0x02000504           {A@2,$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r14     r106:1  0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r15      r51     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r16.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r16.10<1>:ub  r51.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r15.0<1;1,0>:ud                  {$11.dst}
(W)     send.gtwy (1|M0)         null     r16     null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     add (1|M0)               r108.0<1>:d   r55.0<0;1,0>:d    r55.1<0;1,0>:d   {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r108.0<0;1,0>:ud  r5.5<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L5456                  L5456
L4760:
        mad (8|M0)               acc0.0<1>:d   r67.0<1;0>:d      r108.0<0;0>:d     896:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   1:w
(W)     shl (1|M0)               r8.0<1>:d     r55.1<0;1,0>:d    8:w               {Compacted,$4.src}
        add (8|M0)               r3.0<1>:d     r5.6<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r9.0<1>:d     r8.0<0;1,0>:d     r82.0<1;1,0>:d   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.src}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22100B00           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        add3 (8|M0)              r10.0<1>:d    r8.0<0;0>:d       r82.0<1;0>:d      32:w               {$6.src}
        send.slm (8|M0)          r11      r9      null:0  0x0            0x02100500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r12      r10     null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r13.0<1>:d    r8.0<0;0>:d       r82.0<1;0>:d      64:w               {$9.src}
        add3 (8|M0)              r15.0<1>:d    r8.0<0;0>:d       r82.0<1;0>:d      96:w
        send.slm (8|M0)          r14      r13     null:0  0x0            0x02100500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.src}
        send.slm (8|M0)          r16      r15     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r17.0<1>:d    r8.0<0;0>:d       r82.0<1;0>:d      128:w
        add3 (8|M0)              r21.0<1>:d    r8.0<0;0>:d       r82.0<1;0>:d      160:w
        send.slm (8|M0)          r20      r17     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r22      r21     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r23.0<1>:d    r8.0<0;0>:d       r82.0<1;0>:d      192:w
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r25      r23     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r26.0<1>:d    r8.0<0;0>:d       r82.0<1;0>:d      224:w
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r27      r26     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,$2.dst}
(W)     add3 (1|M0)              r40.0<1>:d    r5.4<0;0>:d       r55.0<0;0>:d      r55.1<0>:d
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:d   r67.0<1;0>:d      r40.0<0;0>:d      896:w               {I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted,$4.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted,$5.dst}
        shl (8|M0)               r42.0<1>:d    acc2.0<1;1,0>:d   1:w
        shr (8|M0)               r30.0<1>:ud   r20.0<1;1,0>:ud   16:w               {F@1}
        add (8|M0)               r42.0<1>:d    r5.7<0;1,0>:d     r42.0<1;1,0>:d   {Compacted,I@2}
        and (8|M0)               acc0.0<1>:d   r30.0<1;1,0>:d    1:w               {Compacted,I@2}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r20.0<1;0>:d      32767:w
        and (8|M0)               r31.0<1>:d    acc0.0<1;1,0>:d   -65536:d
        mov (8|M0)               acc0.0<1>:d   r7.0<2;1,0>:uw                   {$13.dst}
        shl (8|M0)               r32.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r33.0<1>:f    r31.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r38.0<1>:ud   r33.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r38.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r41.0<1>:d    acc0.0<1;0>:d     r33.0<1;0>:d      32767:w
        shr (8|M0)               r41.0<1>:ud   r41.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r43.0<1>:ud   r41.0<2;1,0>:uw                  {I@1}
        send.ugm (8|M0)          null     r42     r43:1   a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L5456:
        join (8|M0)                          L5472
L5472:
(W)     mov (8|M0)               r127.0<1>:f   r51.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5496:
(W)     mov (16|M0)              null<1>:ud    0x308431AE:ud
(W)     mov (16|M0)              null<1>:ud    0x92AEDCDA:ud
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
