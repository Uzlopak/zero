L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x60:ud              {I@2}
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
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$2.src}
(W)     send.dc0 (8|M0)          r7       r127    null:0  0x0            0x021842FD           {A@1,$3} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r92.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.7<0;1,0>:d     1:w               {A@1}
        mov (8|M0)               r107.0<1>:d   r1.0<1;1,0>:uw                   {$0.dst}
(W)     mov (1|M0)               r95.1<1>:d    r2.0<0;1,0>:uw
(f1.0)  goto (8|M0)                          L11664                  L11664
L400:
(W)     shl (1|M0)               r95.0<1>:d    r92.7<0;1,0>:d    3:w               {Compacted,I@6}
(W)     add (1|M0)               r5.0<1>:d     r5.7<0;1,0>:d     -1:w               {Compacted}
(W)     add (1|M0)               r93.5<1>:d    r95.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     add (1|M0)               r93.3<1>:d    r95.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r92.1<0;1,0>:d    6:w               {Compacted,$1.dst}
(W)     shl (1|M0)               r4.3<1>:d     r95.1<0;1,0>:d    3:w
(W)     add (1|M0)               r93.1<1>:d    r95.0<0;1,0>:d    3:w               {Compacted}
(W)     add (1|M0)               r91.7<1>:d    r95.0<0;1,0>:d    4:w               {Compacted}
(W)     add (1|M0)               r91.5<1>:d    r95.0<0;1,0>:d    5:w               {Compacted}
(W)     add (1|M0)               r91.3<1>:d    r95.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r95.2<1>:d    r95.0<0;1,0>:d    7:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r95.0<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     sel (1|M0)    (lt)f0.0   r7.1<1>:ud    r93.5<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r93.3<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
        add3 (8|M0)              r98.0<1>:d    r3.0<0;0>:d       r4.3<0;0>:d       r107.0<1>:d      {I@7}
(W)     mul (1|M0)               r93.6<1>:d    r5.1<0;1,0>:d     448:w               {I@4}
(W)     mul (1|M0)               r93.4<1>:d    r7.1<0;1,0>:d     448:w               {I@4}
(W)     mul (1|M0)               r93.2<1>:d    r8.0<0;1,0>:d     448:w               {Compacted,I@4}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r93.1<0;1,0>:ud   r5.0<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r4.3<1>:ud    r91.7<0;1,0>:ud   r5.0<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r91.5<0;1,0>:ud   r5.0<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r7.1<1>:ud    r91.3<0;1,0>:ud   r5.0<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r95.2<0;1,0>:ud   r5.0<0;1,0>:ud
(W)     mul (1|M0)               r93.7<1>:d    r92.6<0;1,0>:d    448:w
(W)     mov (1|M0)               r91.0<1>:d    0:w
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               r93.0<1>:d    r3.0<0;1,0>:d     448:w               {Compacted,I@7}
(W)     mul (1|M0)               r91.6<1>:d    r4.3<0;1,0>:d     448:w               {I@7}
(W)     mul (1|M0)               r91.4<1>:d    r5.1<0;1,0>:d     448:w               {I@7}
(W)     mul (1|M0)               r91.2<1>:d    r7.1<0;1,0>:d     448:w               {I@7}
(W)     mul (1|M0)               r91.1<1>:d    r8.0<0;1,0>:d     448:w               {Compacted,I@7}
L848:
(W)     add (1|M0)               r4.3<1>:d     r93.7<0;1,0>:d    r91.0<0;1,0>:d   {I@6}
(W)     add (1|M0)               r5.0<1>:d     r93.6<0;1,0>:d    r91.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r5.1<1>:d     r93.4<0;1,0>:d    r91.0<0;1,0>:d
(W)     add (1|M0)               r5.2<1>:d     r93.2<0;1,0>:d    r91.0<0;1,0>:d
(W)     add (1|M0)               r5.3<1>:d     r93.0<0;1,0>:d    r91.0<0;1,0>:d   {Compacted,I@7}
(W)     add (1|M0)               r5.4<1>:d     r91.6<0;1,0>:d    r91.0<0;1,0>:d   {I@7}
(W)     add (1|M0)               r5.5<1>:d     r91.4<0;1,0>:d    r91.0<0;1,0>:d   {I@7}
(W)     add (1|M0)               r7.1<1>:d     r91.2<0;1,0>:d    r91.0<0;1,0>:d   {I@7}
(W)     add (1|M0)               r7.2<1>:d     r91.1<0;1,0>:d    r91.0<0;1,0>:d   {I@7}
(W)     or (1|M0)                r7.3<1>:d     r91.0<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.2<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r98.0<1;0>:d      r4.3<0;0>:d       896:w
(W)     shl (1|M0)               r8.0<1>:ud    r5.0<0;1,0>:d     2:w
(W)     shl (1|M0)               r9.0<1>:ud    r5.1<0;1,0>:d     2:w
(W)     shl (1|M0)               r10.0<1>:ud   r5.2<0;1,0>:d     2:w
(W)     shl (1|M0)               r11.0<1>:ud   r5.3<0;1,0>:d     2:w
(W)     shl (1|M0)               r12.0<1>:ud   r5.4<0;1,0>:d     2:w
(W)     shl (1|M0)               r13.0<1>:ud   r5.5<0;1,0>:d     2:w
(W)     shl (1|M0)               r14.0<1>:ud   r7.1<0;1,0>:d     2:w
(W)     shl (1|M0)               r15.0<1>:ud   r7.2<0;1,0>:d     2:w
(W)     add (1|M0)               r4.3<1>:d     r93.7<0;1,0>:d    r7.3<0;1,0>:d
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w
(W)     send.ugm (1|M0)          r17      r8      null:0  a0.0        0x22108500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r9      null:0  a0.0        0x22108500           {ExBSO,A@7,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r19      r10     null:0  a0.0        0x22108500           {ExBSO,A@7,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r20      r11     null:0  a0.0        0x22108500           {ExBSO,A@7,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r21      r12     null:0  a0.0        0x22108500           {ExBSO,A@6,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r5       r13     null:0  a0.0        0x22108500           {ExBSO,A@5,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r22      r14     null:0  a0.0        0x22108500           {ExBSO,A@4,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r23      r15     null:0  a0.0        0x22108500           {ExBSO,A@3,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r16      r3      null:0  a0.2        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     add (1|M0)               r5.1<1>:d     r93.6<0;1,0>:d    r7.3<0;1,0>:d    {$9.dst}
(W)     add (1|M0)               r5.2<1>:d     r93.4<0;1,0>:d    r7.3<0;1,0>:d
        mad (8|M0)               acc0.0<1>:d   r98.0<1;0>:d      r4.3<0;0>:d       896:w
(W)     add (1|M0)               r3.0<1>:d     r93.2<0;1,0>:d    r7.3<0;1,0>:d    {$12.src}
(W)     add (1|M0)               r3.1<1>:d     r93.0<0;1,0>:d    r7.3<0;1,0>:d
(W)     add (1|M0)               r3.2<1>:d     r91.6<0;1,0>:d    r7.3<0;1,0>:d
(W)     add (1|M0)               r3.3<1>:d     r91.4<0;1,0>:d    r7.3<0;1,0>:d
(W)     add (1|M0)               r3.4<1>:d     r91.2<0;1,0>:d    r7.3<0;1,0>:d
(W)     add (1|M0)               r3.5<1>:d     r91.1<0;1,0>:d    r7.3<0;1,0>:d
(W)     or (1|M0)                r3.6<1>:d     r91.0<0;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r8.0<1>:ud    r5.1<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$5.src}
(W)     shl (1|M0)               r9.0<1>:ud    r5.2<0;1,0>:d     2:w               {I@7}
        shl (8|M0)               r24.0<1>:d    acc0.0<1;1,0>:d   2:w
        sync.nop                             null                             {Compacted,$6.src}
(W)     shl (1|M0)               r10.0<1>:ud   r3.0<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r11.0<1>:ud   r3.1<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$8.src}
(W)     shl (1|M0)               r12.0<1>:ud   r3.2<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r13.0<1>:ud   r3.3<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$10.src}
(W)     shl (1|M0)               r14.0<1>:ud   r3.4<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$11.src}
(W)     shl (1|M0)               r15.0<1>:ud   r3.5<0;1,0>:d     2:w               {I@7}
(W)     add (1|M0)               r4.3<1>:d     r93.7<0;1,0>:d    r3.6<0;1,0>:d    {I@7}
(W)     send.ugm (1|M0)          r26      r8      null:0  a0.0        0x22108500           {ExBSO,A@7,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r27      r9      null:0  a0.0        0x22108500           {ExBSO,A@7,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r25      r24     null:0  a0.2        0x22100500           {ExBSO,A@7,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r28      r10     null:0  a0.0        0x22108500           {ExBSO,A@7,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r29      r11     null:0  a0.0        0x22108500           {ExBSO,A@6,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r30      r12     null:0  a0.0        0x22108500           {ExBSO,A@5,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r31      r13     null:0  a0.0        0x22108500           {ExBSO,A@4,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r14     null:0  a0.0        0x22108500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r33      r15     null:0  a0.0        0x22108500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r3.7<1>:d     r91.2<0;1,0>:d    r3.6<0;1,0>:d
(W)     add (1|M0)               r5.1<1>:d     r91.1<0;1,0>:d    r3.6<0;1,0>:d
(W)     or (1|M0)                r5.2<1>:d     r91.0<0;1,0>:d    3:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r93.6<0;1,0>:d    r3.6<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r3.1<1>:d     r93.4<0;1,0>:d    r3.6<0;1,0>:d
(W)     add (1|M0)               r3.2<1>:d     r93.2<0;1,0>:d    r3.6<0;1,0>:d
(W)     add (1|M0)               r3.3<1>:d     r93.0<0;1,0>:d    r3.6<0;1,0>:d
(W)     add (1|M0)               r3.4<1>:d     r91.6<0;1,0>:d    r3.6<0;1,0>:d
(W)     add (1|M0)               r3.5<1>:d     r91.4<0;1,0>:d    r3.6<0;1,0>:d
        mad (8|M0)               acc0.0<1>:d   r98.0<1;0>:d      r4.3<0;0>:d       896:w               {I@7}
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r14.0<1>:ud   r3.7<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r15.0<1>:ud   r5.1<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shl (1|M0)               r8.0<1>:ud    r3.0<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r9.0<1>:ud    r3.1<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r10.0<1>:ud   r3.2<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$2.src}
(W)     shl (1|M0)               r11.0<1>:ud   r3.3<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r12.0<1>:ud   r3.4<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r13.0<1>:ud   r3.5<0;1,0>:d     2:w               {I@7}
(W)     add (1|M0)               r4.3<1>:d     r93.7<0;1,0>:d    r5.2<0;1,0>:d
        shl (8|M0)               r34.0<1>:d    acc0.0<1;1,0>:d   2:w
(W)     send.ugm (1|M0)          r41      r14     null:0  a0.0        0x22108500           {ExBSO,A@7,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r42      r15     null:0  a0.0        0x22108500           {ExBSO,A@7,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r35      r8      null:0  a0.0        0x22108500           {ExBSO,A@7,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r9      null:0  a0.0        0x22108500           {ExBSO,A@7,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r37      r10     null:0  a0.0        0x22108500           {ExBSO,A@6,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r38      r11     null:0  a0.0        0x22108500           {ExBSO,A@5,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r39      r12     null:0  a0.0        0x22108500           {ExBSO,A@4,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r40      r13     null:0  a0.0        0x22108500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r24      r34     null:0  a0.2        0x22100500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     or (1|M0)                r7.5<1>:d     r91.0<0;1,0>:d    4:w               {Compacted}
(W)     add (1|M0)               r5.3<1>:d     r93.4<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r5.4<1>:d     r93.2<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r5.5<1>:d     r93.0<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r7.1<1>:d     r91.6<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r7.2<1>:d     r91.4<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r7.3<1>:d     r91.2<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r7.4<1>:d     r91.1<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r5.1<1>:d     r93.6<0;1,0>:d    r5.2<0;1,0>:d
        mad (8|M0)               acc0.0<1>:d   r98.0<1;0>:d      r4.3<0;0>:d       896:w
        sync.nop                             null                             {Compacted,$8.src}
(W)     shl (1|M0)               r9.0<1>:ud    r5.3<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$10.src}
(W)     shl (1|M0)               r10.0<1>:ud   r5.4<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$11.src}
(W)     shl (1|M0)               r11.0<1>:ud   r5.5<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r12.0<1>:ud   r7.1<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shl (1|M0)               r13.0<1>:ud   r7.2<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$5.src}
(W)     shl (1|M0)               r14.0<1>:ud   r7.3<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$6.src}
(W)     shl (1|M0)               r15.0<1>:ud   r7.4<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r8.0<1>:ud    r5.1<0;1,0>:d     2:w               {I@7}
(W)     add (1|M0)               r4.3<1>:d     r93.7<0;1,0>:d    r7.5<0;1,0>:d
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w
(W)     send.ugm (1|M0)          r44      r9      null:0  a0.0        0x22108500           {ExBSO,A@7,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r45      r10     null:0  a0.0        0x22108500           {ExBSO,A@7,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r46      r11     null:0  a0.0        0x22108500           {ExBSO,A@7,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r47      r12     null:0  a0.0        0x22108500           {ExBSO,A@7,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r13     null:0  a0.0        0x22108500           {ExBSO,A@6,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r49      r14     null:0  a0.0        0x22108500           {ExBSO,A@5,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r50      r15     null:0  a0.0        0x22108500           {ExBSO,A@4,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r43      r8      null:0  a0.0        0x22108500           {ExBSO,A@3,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r34      r3      null:0  a0.2        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     add (1|M0)               r5.2<1>:d     r93.4<0;1,0>:d    r7.5<0;1,0>:d
(W)     add (1|M0)               r5.3<1>:d     r93.2<0;1,0>:d    r7.5<0;1,0>:d
(W)     add (1|M0)               r5.1<1>:d     r93.6<0;1,0>:d    r7.5<0;1,0>:d
        mad (8|M0)               acc0.0<1>:d   r98.0<1;0>:d      r4.3<0;0>:d       896:w
(W)     add (1|M0)               r3.0<1>:d     r93.0<0;1,0>:d    r7.5<0;1,0>:d    {Compacted,$6.src}
(W)     add (1|M0)               r3.1<1>:d     r91.6<0;1,0>:d    r7.5<0;1,0>:d
(W)     add (1|M0)               r3.2<1>:d     r91.4<0;1,0>:d    r7.5<0;1,0>:d
(W)     add (1|M0)               r3.3<1>:d     r91.2<0;1,0>:d    r7.5<0;1,0>:d
(W)     add (1|M0)               r3.4<1>:d     r91.1<0;1,0>:d    r7.5<0;1,0>:d
(W)     or (1|M0)                r3.5<1>:d     r91.0<0;1,0>:d    5:w               {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     shl (1|M0)               r9.0<1>:ud    r5.2<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r10.0<1>:ud   r5.3<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$5.src}
(W)     shl (1|M0)               r8.0<1>:ud    r5.1<0;1,0>:d     2:w               {I@7}
        shl (8|M0)               r51.0<1>:d    acc0.0<1;1,0>:d   2:w
        sync.nop                             null                             {Compacted,$2.src}
(W)     shl (1|M0)               r11.0<1>:ud   r3.0<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r12.0<1>:ud   r3.1<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r13.0<1>:ud   r3.2<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r14.0<1>:ud   r3.3<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r15.0<1>:ud   r3.4<0;1,0>:d     2:w               {I@7}
(W)     add (1|M0)               r4.3<1>:d     r93.7<0;1,0>:d    r3.5<0;1,0>:d    {I@7}
(W)     send.ugm (1|M0)          r54      r9      null:0  a0.0        0x22108500           {ExBSO,A@7,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r55      r10     null:0  a0.0        0x22108500           {ExBSO,A@7,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r53      r8      null:0  a0.0        0x22108500           {ExBSO,A@7,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r52      r51     null:0  a0.2        0x22100500           {ExBSO,A@7,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r56      r11     null:0  a0.0        0x22108500           {ExBSO,A@6,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r57      r12     null:0  a0.0        0x22108500           {ExBSO,A@5,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r58      r13     null:0  a0.0        0x22108500           {ExBSO,A@4,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r59      r14     null:0  a0.0        0x22108500           {ExBSO,A@3,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r60      r15     null:0  a0.0        0x22108500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r3.6<1>:d     r91.4<0;1,0>:d    r3.5<0;1,0>:d
(W)     add (1|M0)               r3.7<1>:d     r91.2<0;1,0>:d    r3.5<0;1,0>:d
(W)     or (1|M0)                r5.2<1>:d     r91.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r5.1<1>:d     r91.1<0;1,0>:d    r3.5<0;1,0>:d
(W)     add (1|M0)               r3.0<1>:d     r93.6<0;1,0>:d    r3.5<0;1,0>:d
(W)     add (1|M0)               r3.1<1>:d     r93.4<0;1,0>:d    r3.5<0;1,0>:d
(W)     add (1|M0)               r3.2<1>:d     r93.2<0;1,0>:d    r3.5<0;1,0>:d
(W)     add (1|M0)               r3.3<1>:d     r93.0<0;1,0>:d    r3.5<0;1,0>:d
(W)     add (1|M0)               r3.4<1>:d     r91.6<0;1,0>:d    r3.5<0;1,0>:d
        mad (8|M0)               acc0.0<1>:d   r98.0<1;0>:d      r4.3<0;0>:d       896:w               {I@7}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r13.0<1>:ud   r3.6<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$15.src}
(W)     shl (1|M0)               r14.0<1>:ud   r3.7<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r15.0<1>:ud   r5.1<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$10.src}
(W)     shl (1|M0)               r8.0<1>:ud    r3.0<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r9.0<1>:ud    r3.1<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$8.src}
(W)     shl (1|M0)               r10.0<1>:ud   r3.2<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r11.0<1>:ud   r3.3<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shl (1|M0)               r12.0<1>:ud   r3.4<0;1,0>:d     2:w               {I@7}
(W)     add (1|M0)               r4.3<1>:d     r93.7<0;1,0>:d    r5.2<0;1,0>:d
        shl (8|M0)               r61.0<1>:d    acc0.0<1;1,0>:d   2:w
(W)     send.ugm (1|M0)          r67      r13     null:0  a0.0        0x22108500           {ExBSO,A@7,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r68      r14     null:0  a0.0        0x22108500           {ExBSO,A@7,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r69      r15     null:0  a0.0        0x22108500           {ExBSO,A@7,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r62      r8      null:0  a0.0        0x22108500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r63      r9      null:0  a0.0        0x22108500           {ExBSO,A@6,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r64      r10     null:0  a0.0        0x22108500           {ExBSO,A@5,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r65      r11     null:0  a0.0        0x22108500           {ExBSO,A@4,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r66      r12     null:0  a0.0        0x22108500           {ExBSO,A@3,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r51      r61     null:0  a0.2        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     or (1|M0)                r7.5<1>:d     r91.0<0;1,0>:d    7:w               {Compacted}
(W)     add (1|M0)               r5.3<1>:d     r93.4<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r5.4<1>:d     r93.2<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r5.5<1>:d     r93.0<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r7.1<1>:d     r91.6<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r7.2<1>:d     r91.4<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r7.3<1>:d     r91.2<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r7.4<1>:d     r91.1<0;1,0>:d    r5.2<0;1,0>:d
(W)     add (1|M0)               r5.1<1>:d     r93.6<0;1,0>:d    r5.2<0;1,0>:d
        mad (8|M0)               acc0.0<1>:d   r98.0<1;0>:d      r4.3<0;0>:d       896:w
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r9.0<1>:ud    r5.3<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$5.src}
(W)     shl (1|M0)               r10.0<1>:ud   r5.4<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$6.src}
(W)     shl (1|M0)               r11.0<1>:ud   r5.5<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r12.0<1>:ud   r7.1<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$2.src}
(W)     shl (1|M0)               r13.0<1>:ud   r7.2<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r14.0<1>:ud   r7.3<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r15.0<1>:ud   r7.4<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r8.0<1>:ud    r5.1<0;1,0>:d     2:w               {I@7}
(W)     add (1|M0)               r4.3<1>:d     r93.7<0;1,0>:d    r7.5<0;1,0>:d
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w
(W)     send.ugm (1|M0)          r71      r9      null:0  a0.0        0x22108500           {ExBSO,A@7,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r72      r10     null:0  a0.0        0x22108500           {ExBSO,A@7,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r73      r11     null:0  a0.0        0x22108500           {ExBSO,A@7,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r74      r12     null:0  a0.0        0x22108500           {ExBSO,A@7,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r75      r13     null:0  a0.0        0x22108500           {ExBSO,A@6,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r76      r14     null:0  a0.0        0x22108500           {ExBSO,A@5,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r77      r15     null:0  a0.0        0x22108500           {ExBSO,A@4,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r70      r8      null:0  a0.0        0x22108500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r61      r3      null:0  a0.2        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     add (1|M0)               r5.2<1>:d     r93.4<0;1,0>:d    r7.5<0;1,0>:d
(W)     add (1|M0)               r5.3<1>:d     r93.2<0;1,0>:d    r7.5<0;1,0>:d
(W)     add (1|M0)               r5.1<1>:d     r93.6<0;1,0>:d    r7.5<0;1,0>:d
        mad (8|M0)               acc0.0<1>:d   r98.0<1;0>:d      r4.3<0;0>:d       896:w
(W)     add (1|M0)               r3.0<1>:d     r93.0<0;1,0>:d    r7.5<0;1,0>:d    {Compacted,$9.src}
(W)     add (1|M0)               r3.1<1>:d     r91.6<0;1,0>:d    r7.5<0;1,0>:d
(W)     add (1|M0)               r3.2<1>:d     r91.4<0;1,0>:d    r7.5<0;1,0>:d
(W)     add (1|M0)               r3.3<1>:d     r91.2<0;1,0>:d    r7.5<0;1,0>:d
(W)     add (1|M0)               r3.4<1>:d     r91.1<0;1,0>:d    r7.5<0;1,0>:d
        sync.nop                             null                             {Compacted,$10.src}
(W)     shl (1|M0)               r9.0<1>:ud    r5.2<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$11.src}
(W)     shl (1|M0)               r10.0<1>:ud   r5.3<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$2.src}
(W)     shl (1|M0)               r8.0<1>:ud    r5.1<0;1,0>:d     2:w               {I@7}
        shl (8|M0)               r78.0<1>:d    acc0.0<1;1,0>:d   2:w
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r11.0<1>:ud   r3.0<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shl (1|M0)               r12.0<1>:ud   r3.1<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r13.0<1>:ud   r3.2<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$15.src}
(W)     shl (1|M0)               r14.0<1>:ud   r3.3<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r15.0<1>:ud   r3.4<0;1,0>:d     2:w               {I@7}
(W)     send.ugm (1|M0)          r81      r9      null:0  a0.0        0x22108500           {ExBSO,A@7,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r82      r10     null:0  a0.0        0x22108500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r80      r8      null:0  a0.0        0x22108500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r79      r78     null:0  a0.2        0x22100500           {ExBSO,A@6,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r83      r11     null:0  a0.0        0x22108500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r84      r12     null:0  a0.0        0x22108500           {ExBSO,A@4,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r85      r13     null:0  a0.0        0x22108500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r86      r14     null:0  a0.0        0x22108500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r87      r15     null:0  a0.0        0x22108500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r4.4<1>:d     r18.0<0;1,0>:d    16:w               {Compacted,$5.dst}
(W)     shl (1|M0)               r4.5<1>:d     r19.0<0;1,0>:d    16:w               {Compacted,$6.dst}
(W)     shl (1|M0)               r4.6<1>:d     r20.0<0;1,0>:d    16:w               {Compacted,$7.dst}
(W)     shl (1|M0)               r4.7<1>:d     r21.0<0;1,0>:d    16:w               {Compacted,$8.dst}
        shl (8|M0)               r90.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted,$12.dst}
(W)     shl (1|M0)               r4.3<1>:d     r17.0<0;1,0>:d    16:w               {Compacted,$4.dst}
(W)     shl (1|M0)               r5.2<1>:d     r22.0<0;1,0>:d    16:w               {Compacted,$10.dst}
(W)     shl (1|M0)               r5.3<1>:d     r23.0<0;1,0>:d    16:w               {Compacted,$11.dst}
(W)     shl (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     16:w               {Compacted}
(W)     and (1|M0)               r12.1<1>:d    r20.0<0;1,0>:d    -65536:d               {$7.src}
(W)     and (1|M0)               r12.2<1>:d    r21.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.3<1>:d    r5.0<0;1,0>:d     -65536:d
(W)     and (1|M0)               r12.4<1>:d    r22.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.5<1>:d    r23.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.4<1>:d     r17.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.5<1>:d     r18.0<0;1,0>:d    -65536:d
        and (8|M0)               r3.0<1>:d     r16.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r12.0<1>:d    r19.0<0;1,0>:d    -65536:d
        sync.nop                             null                             {Compacted,$1.src}
        mad (8|M0)               r9.0<1>:f     r100.0<1;0>:f     r90.0<1;0>:f      r4.4<0>:f        {Compacted,F@2}
        mad (8|M0)               r10.0<1>:f    r101.0<1;0>:f     r90.0<1;0>:f      r4.5<0>:f        {Compacted,$3.src}
        mad (8|M0)               r11.0<1>:f    r102.0<1;0>:f     r90.0<1;0>:f      r4.6<0>:f        {Compacted,$6.src}
        mad (8|M0)               r13.0<1>:f    r103.0<1;0>:f     r90.0<1;0>:f      r4.7<0>:f        {Compacted,$8.src}
        mad (8|M0)               acc0.0<1>:f   r99.0<1;0>:f      r90.0<1;0>:f      r4.3<0>:f        {Compacted,F@5}
        mad (8|M0)               r15.0<1>:f    r105.0<1;0>:f     r90.0<1;0>:f      r5.2<0>:f        {Compacted,$11.src}
        mad (8|M0)               acc1.0<1>:f   r104.0<1;0>:f     r90.0<1;0>:f      r5.1<0>:f        {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   r106.0<1;0>:f     r90.0<1;0>:f      r5.3<0>:f        {Compacted}
        shl (8|M0)               r94.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted,$15.dst}
(W)     shl (1|M0)               r5.0<1>:d     r31.0<0;1,0>:d    16:w               {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     shl (1|M0)               r4.4<1>:d     r27.0<0;1,0>:d    16:w               {Compacted,F@7}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r4.5<1>:d     r28.0<0;1,0>:d    16:w               {Compacted,F@7}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shl (1|M0)               r4.6<1>:d     r29.0<0;1,0>:d    16:w               {Compacted,F@6}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     shl (1|M0)               r4.7<1>:d     r30.0<0;1,0>:d    16:w               {Compacted,F@5}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     shl (1|M0)               r4.3<1>:d     r26.0<0;1,0>:d    16:w               {Compacted,F@4}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     shl (1|M0)               r5.2<1>:d     r33.0<0;1,0>:d    16:w               {Compacted,F@3}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     shl (1|M0)               r5.1<1>:d     r32.0<0;1,0>:d    16:w               {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r5.4<0>:f        {Compacted,I@7}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r3.0<1;0>:f       r5.5<0>:f        {Compacted}
        mad (8|M0)               r19.0<1>:f    r10.0<1;0>:f      r3.0<1;0>:f       r12.0<0>:f       {Compacted,I@7}
        mad (8|M0)               r20.0<1>:f    r11.0<1;0>:f      r3.0<1;0>:f       r12.1<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r13.0<1;0>:f      r3.0<1;0>:f       r12.2<0>:f       {Compacted,$5.src}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r3.0<1;0>:f       r12.3<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r15.0<1;0>:f      r3.0<1;0>:f       r12.4<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r3.0<1;0>:f       r12.5<0>:f       {Compacted}
(W)     and (1|M0)               r5.3<1>:d     r26.0<0;1,0>:d    -65536:d               {F@7}
        and (8|M0)               r10.0<1>:d    r25.0<1;1,0>:d    -65536:d               {F@6}
(W)     and (1|M0)               r5.4<1>:d     r27.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.5<1>:d     r28.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.0<1>:d     r29.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.1<1>:d     r30.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.2<1>:d     r31.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.3<1>:d     r32.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.4<1>:d     r33.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r94.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r12.0<1>:f    r19.0<1;0>:f      r94.0<1;0>:f      r4.5<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        mad (8|M0)               r14.0<1>:f    r20.0<1;0>:f      r94.0<1;0>:f      r4.6<0>:f        {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r78.0<1;0>:f      r94.0<1;0>:f      r4.7<0>:f        {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r94.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r17.0<1>:f    r88.0<1;0>:f      r94.0<1;0>:f      r5.1<0>:f        {Compacted,A@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r94.0<1;0>:f      r5.2<0>:f        {Compacted}
        shl (8|M0)               r30.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     shl (1|M0)               r4.3<1>:d     r35.0<0;1,0>:d    16:w               {Compacted,F@7}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     shl (1|M0)               r4.4<1>:d     r36.0<0;1,0>:d    16:w               {Compacted,F@7}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     shl (1|M0)               r4.5<1>:d     r37.0<0;1,0>:d    16:w               {Compacted,F@6}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     shl (1|M0)               r4.6<1>:d     r38.0<0;1,0>:d    16:w               {Compacted,F@5}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     shl (1|M0)               r4.7<1>:d     r39.0<0;1,0>:d    16:w               {Compacted,F@4}
(W)     shl (1|M0)               r5.0<1>:d     r40.0<0;1,0>:d    16:w               {Compacted,F@3}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     shl (1|M0)               r5.1<1>:d     r41.0<0;1,0>:d    16:w               {Compacted,F@2}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     shl (1|M0)               r5.2<1>:d     r42.0<0;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r5.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r5.4<0>:f        {Compacted}
        mad (8|M0)               r19.0<1>:f    r12.0<1;0>:f      r10.0<1;0>:f      r5.5<0>:f        {Compacted}
        mad (8|M0)               r20.0<1>:f    r14.0<1;0>:f      r10.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               r22.0<1>:f    r15.0<1;0>:f      r10.0<1;0>:f      r8.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               r21.0<1>:f    r17.0<1;0>:f      r10.0<1;0>:f      r8.3<0>:f        {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r8.4<0>:f        {Compacted,I@7}
        and (8|M0)               r3.0<1>:d     r24.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r5.3<1>:d     r35.0<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.4<1>:d     r36.0<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.5<1>:d     r37.0<0;1,0>:d    -65536:d               {F@6}
(W)     and (1|M0)               r16.0<1>:d    r38.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.1<1>:d    r39.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.2<1>:d    r40.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.3<1>:d    r41.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.4<1>:d    r42.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r10.0<1>:f    r19.0<1;0>:f      r30.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r13.0<1>:f    r20.0<1;0>:f      r30.0<1;0>:f      r4.6<0>:f        {Compacted,F@7}
        mad (8|M0)               r14.0<1>:f    r22.0<1;0>:f      r30.0<1;0>:f      r4.7<0>:f        {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r9.0<1>:f     r21.0<1;0>:f      r30.0<1;0>:f      r5.1<0>:f        {Compacted,A@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
        shl (8|M0)               r31.0<1>:d    r34.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r43.0<0;1,0>:d    16:w               {Compacted,F@7}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     shl (1|M0)               r4.4<1>:d     r44.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r4.5<1>:d     r45.0<0;1,0>:d    16:w               {Compacted,F@6}
(W)     shl (1|M0)               r4.6<1>:d     r46.0<0;1,0>:d    16:w               {Compacted,F@5}
(W)     shl (1|M0)               r4.7<1>:d     r47.0<0;1,0>:d    16:w               {Compacted,F@4}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r5.0<1>:d     r48.0<0;1,0>:d    16:w               {Compacted,F@3}
(W)     shl (1|M0)               r5.1<1>:d     r49.0<0;1,0>:d    16:w               {Compacted,F@2}
(W)     shl (1|M0)               r5.2<1>:d     r50.0<0;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r5.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r3.0<1;0>:f       r5.4<0>:f        {Compacted}
        mad (8|M0)               r19.0<1>:f    r10.0<1;0>:f      r3.0<1;0>:f       r5.5<0>:f        {Compacted}
        mad (8|M0)               r20.0<1>:f    r13.0<1;0>:f      r3.0<1;0>:f       r16.0<0>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r14.0<1;0>:f      r3.0<1;0>:f       r16.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r3.0<1;0>:f       r16.2<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r9.0<1;0>:f       r3.0<1;0>:f       r16.3<0>:f       {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r3.0<1;0>:f       r16.4<0>:f       {Compacted,I@7}
        and (8|M0)               r10.0<1>:d    r34.0<1;1,0>:d    -65536:d               {F@6}
(W)     and (1|M0)               r5.3<1>:d     r43.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.4<1>:d     r44.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.5<1>:d     r45.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.0<1>:d     r46.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.1<1>:d     r47.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.2<1>:d     r48.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.3<1>:d     r49.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.4<1>:d     r50.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r31.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r13.0<1>:f    r19.0<1;0>:f      r31.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r14.0<1>:f    r20.0<1;0>:f      r31.0<1;0>:f      r4.6<0>:f        {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r22.0<1;0>:f      r31.0<1;0>:f      r4.7<0>:f        {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r17.0<1>:f    r23.0<1;0>:f      r31.0<1;0>:f      r5.1<0>:f        {Compacted,A@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
        shl (8|M0)               r30.0<1>:d    r52.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r53.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r4.4<1>:d     r54.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r4.5<1>:d     r55.0<0;1,0>:d    16:w               {Compacted,F@6}
(W)     shl (1|M0)               r4.6<1>:d     r56.0<0;1,0>:d    16:w               {Compacted,F@5}
(W)     shl (1|M0)               r4.7<1>:d     r57.0<0;1,0>:d    16:w               {Compacted,F@4}
(W)     shl (1|M0)               r5.0<1>:d     r58.0<0;1,0>:d    16:w               {Compacted,F@3}
(W)     shl (1|M0)               r5.1<1>:d     r59.0<0;1,0>:d    16:w               {Compacted,F@2}
(W)     shl (1|M0)               r5.2<1>:d     r60.0<0;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r5.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r5.4<0>:f        {Compacted}
        mad (8|M0)               r19.0<1>:f    r13.0<1;0>:f      r10.0<1;0>:f      r5.5<0>:f        {Compacted}
        mad (8|M0)               r20.0<1>:f    r14.0<1;0>:f      r10.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               r21.0<1>:f    r15.0<1;0>:f      r10.0<1;0>:f      r8.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               r24.0<1>:f    r17.0<1;0>:f      r10.0<1;0>:f      r8.3<0>:f        {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r8.4<0>:f        {Compacted,I@7}
        and (8|M0)               r3.0<1>:d     r52.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r5.3<1>:d     r53.0<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.4<1>:d     r54.0<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.5<1>:d     r55.0<0;1,0>:d    -65536:d               {F@6}
(W)     and (1|M0)               r16.0<1>:d    r56.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.1<1>:d    r57.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.2<1>:d    r58.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.3<1>:d    r59.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.4<1>:d    r60.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r10.0<1>:f    r19.0<1;0>:f      r30.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r13.0<1>:f    r20.0<1;0>:f      r30.0<1;0>:f      r4.6<0>:f        {Compacted,F@7}
        mad (8|M0)               r14.0<1>:f    r21.0<1;0>:f      r30.0<1;0>:f      r4.7<0>:f        {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r9.0<1>:f     r24.0<1;0>:f      r30.0<1;0>:f      r5.1<0>:f        {Compacted,A@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
        shl (8|M0)               r31.0<1>:d    r51.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r62.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r4.4<1>:d     r63.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r4.5<1>:d     r64.0<0;1,0>:d    16:w               {Compacted,F@6}
(W)     shl (1|M0)               r4.6<1>:d     r65.0<0;1,0>:d    16:w               {Compacted,F@5}
(W)     shl (1|M0)               r4.7<1>:d     r66.0<0;1,0>:d    16:w               {Compacted,F@4}
(W)     shl (1|M0)               r5.0<1>:d     r67.0<0;1,0>:d    16:w               {Compacted,F@3}
(W)     shl (1|M0)               r5.1<1>:d     r68.0<0;1,0>:d    16:w               {Compacted,F@2}
(W)     shl (1|M0)               r5.2<1>:d     r69.0<0;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r5.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r3.0<1;0>:f       r5.4<0>:f        {Compacted}
        mad (8|M0)               r19.0<1>:f    r10.0<1;0>:f      r3.0<1;0>:f       r5.5<0>:f        {Compacted}
        mad (8|M0)               r20.0<1>:f    r13.0<1;0>:f      r3.0<1;0>:f       r16.0<0>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r14.0<1;0>:f      r3.0<1;0>:f       r16.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r3.0<1;0>:f       r16.2<0>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r9.0<1;0>:f       r3.0<1;0>:f       r16.3<0>:f       {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r3.0<1;0>:f       r16.4<0>:f       {Compacted,I@7}
        and (8|M0)               r10.0<1>:d    r51.0<1;1,0>:d    -65536:d               {F@6}
(W)     and (1|M0)               r5.3<1>:d     r62.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.4<1>:d     r63.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.5<1>:d     r64.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.0<1>:d     r65.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.1<1>:d     r66.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.2<1>:d     r67.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.3<1>:d     r68.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.4<1>:d     r69.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r31.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r13.0<1>:f    r19.0<1;0>:f      r31.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r14.0<1>:f    r20.0<1;0>:f      r31.0<1;0>:f      r4.6<0>:f        {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r21.0<1;0>:f      r31.0<1;0>:f      r4.7<0>:f        {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r17.0<1>:f    r22.0<1;0>:f      r31.0<1;0>:f      r5.1<0>:f        {Compacted,A@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
        shl (8|M0)               r30.0<1>:d    r61.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r70.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r4.4<1>:d     r71.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r4.5<1>:d     r72.0<0;1,0>:d    16:w               {Compacted,F@6}
(W)     shl (1|M0)               r4.6<1>:d     r73.0<0;1,0>:d    16:w               {Compacted,F@5}
(W)     shl (1|M0)               r4.7<1>:d     r74.0<0;1,0>:d    16:w               {Compacted,F@4}
(W)     shl (1|M0)               r5.0<1>:d     r75.0<0;1,0>:d    16:w               {Compacted,F@3}
(W)     shl (1|M0)               r5.1<1>:d     r76.0<0;1,0>:d    16:w               {Compacted,F@2}
(W)     shl (1|M0)               r5.2<1>:d     r77.0<0;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r5.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r5.4<0>:f        {Compacted}
        mad (8|M0)               r19.0<1>:f    r13.0<1;0>:f      r10.0<1;0>:f      r5.5<0>:f        {Compacted}
        mad (8|M0)               r20.0<1>:f    r14.0<1;0>:f      r10.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               r21.0<1>:f    r15.0<1;0>:f      r10.0<1;0>:f      r8.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               r23.0<1>:f    r17.0<1;0>:f      r10.0<1;0>:f      r8.3<0>:f        {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r8.4<0>:f        {Compacted,I@7}
        and (8|M0)               r3.0<1>:d     r61.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r5.3<1>:d     r70.0<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.4<1>:d     r71.0<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.5<1>:d     r72.0<0;1,0>:d    -65536:d               {F@6}
(W)     and (1|M0)               r16.0<1>:d    r73.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.1<1>:d    r74.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.2<1>:d    r75.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.3<1>:d    r76.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.4<1>:d    r77.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r10.0<1>:f    r19.0<1;0>:f      r30.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r13.0<1>:f    r20.0<1;0>:f      r30.0<1;0>:f      r4.6<0>:f        {Compacted,F@7}
        mad (8|M0)               r14.0<1>:f    r21.0<1;0>:f      r30.0<1;0>:f      r4.7<0>:f        {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    acc1.0<1;0>:f     r30.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r9.0<1>:f     r23.0<1;0>:f      r30.0<1;0>:f      r5.1<0>:f        {Compacted,A@7}
        mad (8|M0)               r11.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.5<0;1,0>:ud    0x1BF:uw
        shl (8|M0)               r31.0<1>:d    r79.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r80.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r4.4<1>:d     r81.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r4.5<1>:d     r82.0<0;1,0>:d    16:w               {Compacted,F@6}
(W)     shl (1|M0)               r4.6<1>:d     r83.0<0;1,0>:d    16:w               {Compacted,F@5}
(W)     shl (1|M0)               r4.7<1>:d     r84.0<0;1,0>:d    16:w               {Compacted,F@4}
(W)     shl (1|M0)               r5.0<1>:d     r85.0<0;1,0>:d    16:w               {Compacted,F@3}
(W)     shl (1|M0)               r5.1<1>:d     r86.0<0;1,0>:d    16:w               {Compacted,F@2}
(W)     shl (1|M0)               r5.2<1>:d     r87.0<0;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r5.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r3.0<1;0>:f       r5.4<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r10.0<1;0>:f      r3.0<1;0>:f       r5.5<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r13.0<1;0>:f      r3.0<1;0>:f       r16.0<0>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r14.0<1;0>:f      r3.0<1;0>:f       r16.1<0>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r15.0<1;0>:f      r3.0<1;0>:f       r16.2<0>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r9.0<1;0>:f       r3.0<1;0>:f       r16.3<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r11.0<1;0>:f      r3.0<1;0>:f       r16.4<0>:f       {Compacted,I@7}
        and (8|M0)               r10.0<1>:d    r79.0<1;1,0>:d    -65536:d               {F@6}
(W)     and (1|M0)               r5.3<1>:d     r80.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.4<1>:d     r81.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.5<1>:d     r82.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.0<1>:d     r83.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.1<1>:d     r84.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.2<1>:d     r85.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.3<1>:d     r86.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.4<1>:d     r87.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r31.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r4.6<0>:f        {Compacted}
        mad (8|M0)               r15.0<1>:f    r21.0<1;0>:f      r31.0<1;0>:f      r4.7<0>:f        {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r22.0<1;0>:f      r31.0<1;0>:f      r5.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r24.0<1;0>:f      r31.0<1;0>:f      r5.1<0>:f        {Compacted,A@7}
        mad (8|M0)               r18.0<1>:f    r26.0<1;0>:f      r31.0<1;0>:f      r5.2<0>:f        {Compacted,A@7}
        mad (8|M0)               r99.0<1>:f    acc0.0<1;0>:f     r10.0<1;0>:f      r5.3<0>:f        {Compacted,A@7}
        mad (8|M0)               r100.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r5.4<0>:f        {Compacted,I@7}
        mad (8|M0)               r101.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r5.5<0>:f        {Compacted,I@6}
        mad (8|M0)               r102.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r8.0<0>:f        {Compacted,I@5}
        mad (8|M0)               r103.0<1>:f   r15.0<1;0>:f      r10.0<1;0>:f      r8.1<0>:f        {Compacted,A@4}
        mad (8|M0)               r104.0<1>:f   r16.0<1;0>:f      r10.0<1;0>:f      r8.2<0>:f        {Compacted,A@3}
        mad (8|M0)               r105.0<1>:f   r17.0<1;0>:f      r10.0<1;0>:f      r8.3<0>:f        {Compacted,A@2}
        mad (8|M0)               r106.0<1>:f   r18.0<1;0>:f      r10.0<1;0>:f      r8.4<0>:f        {Compacted,A@1}
(~f0.0) goto (8|M0)                          L7872                  L7872
L7848:
(W)     add (1|M0)               r91.0<1>:d    r91.0<0;1,0>:d    8:w               {Compacted}
(W)     jmpi                                 L848
L7872:
        join (8|M0)                          L11664
L7888:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     0:w
(W)     mul (1|M0)               acc0.0<1>:d   r92.6<0;1,0>:d    r5.14<0;1,0>:uw  {A@6}
        mad (8|M0)               acc2.0<1>:d   r98.0<1;0>:d      r92.6<0;0>:d      896:w               {F@5}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r95.0<0;1,0>:ud   r5.7<0;1,0>:ud
(W)     mach (1|M0)              r5.0<1>:d     r92.6<0;1,0>:d    r5.7<0;1,0>:d
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   1:w
(W&f0.0) sel (1|M0)              r4.3<1>:d     r5.0<0;1,0>:d     r5.6<0;1,0>:d    {I@2}
        add (8|M0)               r11.0<1>:d    r6.1<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r7.1<1>:d     r4.3<0;1,0>:d     r95.0<0;1,0>:d   {I@2}
(~f0.1) goto (8|M0)                          L8424                  L8424
L8040:
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        mad (8|M0)               r52.0<1>:d    r98.0<1;0>:d      r7.1<0;0>:d       896:w               {I@3}
        send.ugm (8|M0)          r3       r11     null:0  a0.0        0x22100B00           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r3.0<2;1,0>:uw                   {$9.dst}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   16:w               {A@1}
        add (8|M0)               r9.0<1>:f     r99.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r44.0<1>:d    acc0.0<1;0>:d     r9.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L8328                  L8328
L8184:
        shl (8|M0)               r8.0<1>:d     r52.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r44.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$10.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r44.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
L8328:
        join (8|M0)                          L8424
L8344:
        shr (8|M0)               r3.0<1>:ud    r44.0<1;1,0>:ud   16:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r52.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r9.0<1>:ud    r3.0<2;1,0>:uw                   {I@3}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r8      r9:1    a0.0        0x22000B04           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L8424:
        join (8|M0)                          L11664
L8440:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r93.5<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.1) goto (8|M0)                          L8872                  L8872
L8472:
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r4.3<1>:d     r7.1<0;1,0>:d     896:w
        add3 (8|M0)              r51.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      896:w               {I@1}
        send.ugm (8|M0)          r3       r11     null:0  a0.0        0x22100B00           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r3.0<2;1,0>:uw                   {$12.dst}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   16:w               {$11.src}
        add (8|M0)               r9.0<1>:f     r100.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r43.0<1>:d    acc0.0<1;0>:d     r9.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L8776                  L8776
L8632:
        shl (8|M0)               r8.0<1>:d     r51.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r43.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$13.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r43.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
L8776:
        join (8|M0)                          L8872
L8792:
        shr (8|M0)               r3.0<1>:ud    r43.0<1;1,0>:ud   16:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r51.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r9.0<1>:ud    r3.0<2;1,0>:uw                   {I@3}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r8      r9:1    a0.0        0x22000B04           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L8872:
        join (8|M0)                          L11664
L8888:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r93.3<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.0) goto (8|M0)                          L9328                  L9328
L8920:
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r4.3<1>:d     r7.1<0;1,0>:d     896:w
        add3 (8|M0)              r50.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      1792:w               {I@1}
        send.ugm (8|M0)          r3       r11     null:0  a0.0        0x22100B00           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r3.0<2;1,0>:uw                   {$15.dst}
        sync.nop                             null                             {Compacted,$14.src}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   16:w               {$11.src}
        add (8|M0)               r9.0<1>:f     r101.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r42.0<1>:d    acc0.0<1;0>:d     r9.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L9232                  L9232
L9088:
        shl (8|M0)               r8.0<1>:d     r50.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r42.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$0.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r42.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
L9232:
        join (8|M0)                          L9328
L9248:
        shr (8|M0)               r3.0<1>:ud    r42.0<1;1,0>:ud   16:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r50.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r9.0<1>:ud    r3.0<2;1,0>:uw                   {I@3}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r8      r9:1    a0.0        0x22000B04           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L9328:
        join (8|M0)                          L11664
L9344:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r93.1<0;1,0>:ud   r5.7<0;1,0>:ud
(~f0.1) goto (8|M0)                          L9792                  L9792
L9376:
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r4.3<1>:d     r7.1<0;1,0>:d     896:w
        add3 (8|M0)              r49.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      2688:w               {I@1}
        send.ugm (8|M0)          r3       r11     null:0  a0.0        0x22100B00           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r3.0<2;1,0>:uw                   {$4.dst}
        sync.allrd                           ($2,$14)
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   16:w               {$11.src}
        add (8|M0)               r9.0<1>:f     r102.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r41.0<1>:d    acc0.0<1;0>:d     r9.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L9696                  L9696
L9552:
        shl (8|M0)               r8.0<1>:d     r49.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r41.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$5.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r41.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
L9696:
        join (8|M0)                          L9792
L9712:
        shr (8|M0)               r3.0<1>:ud    r41.0<1;1,0>:ud   16:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r49.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r9.0<1>:ud    r3.0<2;1,0>:uw                   {I@3}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r8      r9:1    a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L9792:
        join (8|M0)                          L11664
L9808:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r91.7<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.1) goto (8|M0)                          L10256                  L10256
L9840:
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r4.3<1>:d     r7.1<0;1,0>:d     896:w
        add3 (8|M0)              r48.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      3584:w               {I@1}
        send.ugm (8|M0)          r3       r11     null:0  a0.0        0x22100B00           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r3.0<2;1,0>:uw                   {$7.dst}
        sync.allrd                           ($2,$6,$14)
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   16:w               {$11.src}
        add (8|M0)               r9.0<1>:f     r103.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r40.0<1>:d    acc0.0<1;0>:d     r9.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L10160                  L10160
L10016:
        shl (8|M0)               r8.0<1>:d     r48.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r40.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$8.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r40.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
L10160:
        join (8|M0)                          L10256
L10176:
        shr (8|M0)               r3.0<1>:ud    r40.0<1;1,0>:ud   16:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r48.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r9.0<1>:ud    r3.0<2;1,0>:uw                   {I@3}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r8      r9:1    a0.0        0x22000B04           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L10256:
        join (8|M0)                          L11664
L10272:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r91.5<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.0) goto (8|M0)                          L10720                  L10720
L10304:
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r4.3<1>:d     r7.1<0;1,0>:d     896:w
        add3 (8|M0)              r47.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      4480:w               {I@1}
        send.ugm (8|M0)          r3       r11     null:0  a0.0        0x22100B00           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r3.0<2;1,0>:uw                   {$10.dst}
        sync.allrd                           ($2,$6,$9,$14)
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   16:w               {$11.src}
        add (8|M0)               r9.0<1>:f     r104.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r39.0<1>:d    acc0.0<1;0>:d     r9.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L10624                  L10624
L10480:
        shl (8|M0)               r8.0<1>:d     r47.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r39.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$12.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r39.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
L10624:
        join (8|M0)                          L10720
L10640:
        shr (8|M0)               r3.0<1>:ud    r39.0<1;1,0>:ud   16:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r47.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r9.0<1>:ud    r3.0<2;1,0>:uw                   {I@3}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r8      r9:1    a0.0        0x22000B04           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L10720:
        join (8|M0)                          L11664
L10736:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r91.3<0;1,0>:ud   r5.7<0;1,0>:ud
(~f0.1) goto (8|M0)                          L11184                  L11184
L10768:
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r4.3<1>:d     r7.1<0;1,0>:d     896:w
        add3 (8|M0)              r46.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      5376:w               {I@1}
        send.ugm (8|M0)          r3       r11     null:0  a0.0        0x22100B00           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r3.0<2;1,0>:uw                   {$15.dst}
        sync.allrd                           ($2,$6,$9,$13,$14)
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   16:w               {$11.src}
        add (8|M0)               r9.0<1>:f     r105.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r38.0<1>:d    acc0.0<1;0>:d     r9.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L11088                  L11088
L10944:
        shl (8|M0)               r8.0<1>:d     r46.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r38.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$0.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r38.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
L11088:
        join (8|M0)                          L11184
L11104:
        shr (8|M0)               r3.0<1>:ud    r38.0<1;1,0>:ud   16:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r46.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r9.0<1>:ud    r3.0<2;1,0>:uw                   {I@3}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r8      r9:1    a0.0        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L11184:
        join (8|M0)                          L11664
L11200:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r95.2<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.1) goto (8|M0)                          L11664                  L14328
L11232:
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r4.3<1>:d     r7.1<0;1,0>:d     896:w
        add3 (8|M0)              r45.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      6272:w               {I@1}
        send.ugm (8|M0)          r3       r11     null:0  a0.0        0x22100B00           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r3.0<2;1,0>:uw                   {$5.dst}
        sync.allrd                           ($2,$4,$6,$9,$13,$14)
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   16:w               {$11.src}
        add (8|M0)               r9.0<1>:f     r106.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r37.0<1>:d    acc0.0<1;0>:d     r9.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L11552                  L11552
L11408:
        shl (8|M0)               r8.0<1>:d     r45.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r37.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$7.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r37.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
L11552:
        join (8|M0)                          L11664
L11568:
        shr (8|M0)               r3.0<1>:ud    r37.0<1;1,0>:ud   16:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r45.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r9.0<1>:ud    r3.0<2;1,0>:uw                   {I@3}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r8      r9:1    a0.0        0x22000B04           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        goto (8|M0)                          L11664                  L14328
L11664:
        join (8|M0)                          L14328
L11680:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:uw    r2.0<1;1,0>:uw    0x70:uw
(W)     shl (1|M0)               r3.0<1>:d     r92.1<0;1,0>:d    3:w               {Compacted,$1.dst}
        add3 (8|M0)              r34.0<1>:d    r3.0<0;0>:d       r107.0<1;0>:d     r4.0<0>:d        {I@1}
(f1.0)  goto (8|M0)                          L11848                  L11848
L11736:
        mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$3.src}
        mov (8|M0)               r126.0<1>:ud  0x0:ud
        mov (8|M0)               r125.0<1>:ud  0x0:ud
        mov (8|M0)               r124.0<1>:ud  0x0:ud
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L11848                  L12560
L11848:
        join (8|M0)                          L12560
L11864:
(W)     shl (1|M0)               r7.1<1>:d     r95.1<0;1,0>:d    2:w               {Compacted,$3.dst}
        mov (8|M0)               r111.0<1>:ud  0x0:ud                              {F@1}
        mov (8|M0)               r112.0<1>:ud  0x0:ud
        mov (8|M0)               r113.0<1>:ud  0x0:ud
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r124.0<1>:f   0.0:f                               {Compacted,I@7}
        mov (8|M0)               r125.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r126.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r127.0<1>:f   0.0:f                               {Compacted}
L11960:
(W)     mad (1|M0)               r4.3<1>:d     r7.1<0;0>:d       r92.6<0;0>:d      448:w               {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:ud    r7.1<0;1,0>:d     2:w
        mad (8|M0)               acc0.0<1>:d   r34.0<1;0>:d      r4.3<0;0>:d       896:w               {I@3}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r7.1<0;1,0>:ud    0x1A0:uw
        sync.allrd                           ($2,$4,$6,$8,$9,$11,$13,$14)
(W)     send.ugm (1|M0)          r9       r5      null:0  a0.0        0x2210B500           {ExBSO,A@3,$10} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     3584:w               {I@2}
        add (8|M0)               r11.0<1>:d    r8.0<1;1,0>:d     7168:w
        add (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     10752:w
        send.ugm (8|M0)          r13      r8      null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r14      r10     null:0  a0.0        0x22100500           {ExBSO,A@3,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r15      r11     null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r16      r12     null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (4|M0)               r4.3<1>:d     r9.0<1;1,0>:d                    {$10.dst}
(W)     shl (1|M0)               r4.7<1>:d     r4.3<0;1,0>:d     16:w               {I@1}
(W)     and (1|M0)               r5.0<1>:d     r4.3<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r5.1<1>:d     r4.4<0;1,0>:d     16:w
(W)     and (1|M0)               r5.2<1>:d     r4.4<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r5.3<1>:d     r4.5<0;1,0>:d     16:w
(W)     and (1|M0)               r5.4<1>:d     r4.5<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r5.5<1>:d     r4.6<0;1,0>:d     16:w
(W)     and (1|M0)               r8.0<1>:d     r4.6<0;1,0>:d     -65536:d               {$12.src}
        shl (8|M0)               r18.0<1>:d    r13.0<1;1,0>:d    16:w               {Compacted,$12.dst}
        and (8|M0)               r19.0<1>:d    r13.0<1;1,0>:d    -65536:d
        shl (8|M0)               r22.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted,$15.dst}
        and (8|M0)               r23.0<1>:d    r14.0<1;1,0>:d    -65536:d
        shl (8|M0)               r10.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted,$0.dst}
        and (8|M0)               r11.0<1>:d    r15.0<1;1,0>:d    -65536:d
        shl (8|M0)               r26.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted,$1.dst}
        and (8|M0)               r3.0<1>:d     r16.0<1;1,0>:d    -65536:d
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     r18.0<1;0>:f      r4.7<0>:f        {Compacted,A@1}
        mad (8|M0)               r126.0<1>:f   r126.0<1;0>:f     r19.0<1;0>:f      r5.0<0>:f        {Compacted,I@7}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     r22.0<1;0>:f      r5.1<0>:f        {Compacted,I@6}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     r23.0<1;0>:f      r5.2<0>:f        {Compacted,I@5}
        mad (8|M0)               r114.0<1>:f   r114.0<1;0>:f     r10.0<1;0>:f      r5.3<0>:f        {Compacted,I@4}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r11.0<1;0>:f      r5.4<0>:f        {Compacted,I@3}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r26.0<1;0>:f      r5.5<0>:f        {Compacted,I@2}
        mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r3.0<1;0>:f       r8.0<0>:f        {Compacted,I@1}
(~f1.1) goto (8|M0)                          L12560                  L12560
L12536:
(W)     add (1|M0)               r7.1<1>:d     r7.1<0;1,0>:d     32:w               {Compacted}
(W)     jmpi                                 L11960
L12560:
        join (8|M0)                          L14328
L12576:
(W)     shl (1|M0)               r4.3<1>:d     r95.1<0;1,0>:d    8:w
        shl (8|M0)               r110.0<1>:d   r107.0<1;1,0>:d   2:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r4.3<0;1,0>:d     r110.0<1;1,0>:d  {Compacted,A@1}
        sync.allrd                           ($2,$4,$6,$8,$9,$13,$14)
        add3 (8|M0)              r8.0<1>:d     r4.3<0;0>:d       r110.0<1;0>:d     32:w               {$11.src}
        send.slm (8|M0)          null     r3      r127:1  0x0            0x02000504           {A@2,$5} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r9.0<1>:d     r4.3<0;0>:d       r110.0<1;0>:d     64:w
        add3 (8|M0)              r10.0<1>:d    r4.3<0;0>:d       r110.0<1;0>:d     96:w
        add3 (8|M0)              r11.0<1>:d    r4.3<0;0>:d       r110.0<1;0>:d     128:w
        add3 (8|M0)              r12.0<1>:d    r4.3<0;0>:d       r110.0<1;0>:d     160:w
        add3 (8|M0)              r13.0<1>:d    r4.3<0;0>:d       r110.0<1;0>:d     192:w
        add3 (8|M0)              r3.0<1>:d     r4.3<0;0>:d       r110.0<1;0>:d     224:w               {$5.src}
        send.slm (8|M0)          null     r8      r126:1  0x0            0x02000504           {A@7,$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r125:1  0x0            0x02000504           {A@6,$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r10     r124:1  0x0            0x02000504           {A@5,$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r114:1  0x0            0x02000504           {A@4,$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r12     r113:1  0x0            0x02000504           {A@3,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r13     r112:1  0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r111:1  0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r8       r92     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r14.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r14.10<1>:ub  r92.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     shl (1|M0)               r5.0<1>:d     r95.1<0;1,0>:d    5:w               {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add (8|M0)               r9.0<1>:d     r5.0<0;1,0>:d     r110.0<1;1,0>:d  {Compacted,I@1}
        add3 (8|M0)              r10.0<1>:d    r5.0<0;0>:d       r110.0<1;0>:d     256:w               {$8.src}
        add3 (8|M0)              r11.0<1>:d    r5.0<0;0>:d       r110.0<1;0>:d     512:w               {$9.src}
        add3 (8|M0)              r12.0<1>:d    r5.0<0;0>:d       r110.0<1;0>:d     768:w               {$10.src}
        add3 (8|M0)              r13.0<1>:d    r5.0<0;0>:d       r110.0<1;0>:d     1024:w               {$11.src}
        add3 (8|M0)              r15.0<1>:d    r5.0<0;0>:d       r110.0<1;0>:d     1280:w
        add3 (8|M0)              r3.0<1>:d     r5.0<0;0>:d       r110.0<1;0>:d     1536:w               {$12.src}
        add3 (8|M0)              r8.0<1>:d     r5.0<0;0>:d       r110.0<1;0>:d     1792:w
        send.slm (8|M0)          r16      r9      null:0  0x0            0x02100500           {A@7,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r10     null:0  0x0            0x02100500           {A@7,$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$14.src}
        send.slm (8|M0)          r14      r11     null:0  0x0            0x02100500           {A@6,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r18      r12     null:0  0x0            0x02100500           {A@5,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r19      r13     null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r20      r15     null:0  0x0            0x02100500           {A@3,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r3      null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r8      null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
(W)     send.slm (1|M0)          r10      r92     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r11.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r11.10<1>:ub  r92.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r10.0<1;1,0>:ud                  {$8.dst}
(W)     send.gtwy (1|M0)         null     r11     null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        add (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r9      r19:1   0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r3       r92     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r8.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r8.10<1>:ub   r92.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r8      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (eq)f0.1   null<1>:w     r2.0<1;1,0>:w     0:w
(~f0.1) goto (8|M0)                          L14328                  L14328
L13568:
        mad (8|M0)               r36.0<1>:d    r34.0<1;0>:d      r92.6<0;0>:d      896:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     r36.0<1;1,0>:d    1:w               {Compacted,I@2}
        add (8|M0)               r9.0<1>:d     r110.0<1;1,0>:d   32:w               {Compacted,$10.src}
        add (8|M0)               r3.0<1>:d     r6.1<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        add (8|M0)               r10.0<1>:d    r110.0<1;1,0>:d   64:w               {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        send.ugm (8|M0)          r8       r3      null:0  a0.0        0x22100B00           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        add (8|M0)               r11.0<1>:d    r110.0<1;1,0>:d   96:w               {Compacted,$9.src}
        add (8|M0)               r12.0<1>:d    r110.0<1;1,0>:d   128:w               {Compacted}
        add (8|M0)               r13.0<1>:d    r110.0<1;1,0>:d   160:w               {Compacted}
        add (8|M0)               r14.0<1>:d    r110.0<1;1,0>:d   192:w               {Compacted}
        add (8|M0)               r15.0<1>:d    r110.0<1;1,0>:d   224:w               {Compacted}
        send.slm (8|M0)          r16      r110    null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r9      null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r18      r10     null:0  0x0            0x02100500           {A@6,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r19      r11     null:0  0x0            0x02100500           {A@5,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r20      r12     null:0  0x0            0x02100500           {A@4,$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$13.src}
        send.slm (8|M0)          r3       r13     null:0  0x0            0x02100500           {A@3,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r14     null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r15     null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r6.0<0;1,0>:d     0:w
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$1.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        sync.nop                             null                             {Compacted,$13.dst}
        mov (8|M0)               acc2.0<1>:d   r8.0<2;1,0>:uw                   {A@2}
        shl (8|M0)               r9.0<1>:d     acc2.0<1;1,0>:d   16:w
        add (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,I@1}
        shr (8|M0)               r10.0<1>:ud   r20.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r35.0<1>:d    acc0.0<1;0>:d     r20.0<1;0>:d      32767:w
(f0.1)  goto (8|M0)                          L14224                  L14224
L14064:
        mad (8|M0)               r36.0<1>:d    r34.0<1;0>:d      r5.6<0;0>:d       896:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        shl (8|M0)               r8.0<1>:d     r36.0<1;1,0>:d    1:w               {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r35.0<1;1,0>:d    -65536:d
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$7.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r35.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
L14224:
        join (8|M0)                          L14328
L14240:
        shr (8|M0)               r3.0<1>:ud    r35.0<1;1,0>:ud   16:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r36.0<1;1,0>:d    1:w               {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r9.0<1>:ud    r3.0<2;1,0>:uw                   {I@3}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r8      r9:1    a0.0        0x22000B04           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L14328:
        join (8|M0)                          L14344
L14344:
(W)     mov (8|M0)               r127.0<1>:f   r92.0<1;1,0>:f                   {Compacted,$3.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14368:
(W)     mov (16|M0)              null<1>:ud    0x4642A5B5:ud
(W)     mov (16|M0)              null<1>:ud    0x9C68D9A2:ud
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
