// Each lane shares eight vertical positions and two channels. Accumulate each tap in increasing BF16 channel order.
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
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mad (8|M0)               r55.0<1>:d    r1.0<1;0>:uw      r51.1<0;0>:d      96:w               {A@1}
(W)     shl (1|M0)               r49.4<1>:d    r51.7<0;1,0>:d    1:w
(W)     shl (1|M0)               r49.3<1>:d    r51.6<0;1,0>:d    4:w
(W)     mov (1|M0)               r49.2<1>:d    255:w
(W)     mov (1|M0)               r48.1<1>:d    0:w
        mov (8|M0)               r56.0<1>:ud   0x0:ud
        mov (8|M0)               r58.0<1>:ud   0x0:ud
        mov (8|M0)               r60.0<1>:ud   0x0:ud
        mov (8|M0)               r70.0<1>:ud   0x0:ud
        mov (8|M0)               r68.0<1>:ud   0x0:ud
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
L552:
(W)     and (1|M0)               r2.0<1>:d     r48.1<0;1,0>:d    255:w               {Compacted,I@6}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xAAAB:uw              {I@1}
(W)     mach (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    0xAAAAAAAB:ud              {AccWrEn,$1.dst}
(W)     shr (1|M0)               r48.2<1>:ud   r3.0<0;1,0>:ud    1:w               {I@1}
(W)     mad (1|M0)               r4.0<1>:d     r48.1<0;0>:d      r48.2<0;0>:d      253:w               {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     and (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     255:w               {Compacted,I@1}
(W)     add3 (1|M0)              r48.0<1>:d    r5.0<0;0>:d       r49.4<0;0>:d      -1:w               {I@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r48.0<0;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L4088                  L4088
L688:
(W)     bfn.0xEA (1|M0)          r2.0<1>:ud    r49.3<0;0>:ud     r48.2<0;0>:ud     r49.2<0>:ud      // s0|s1&s2
(W)     mul (1|M0)               acc0.0<1>:d   r48.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted,I@2}
(W)     add (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted}
(W)     add (1|M0)               r6.4<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r48.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (ge)f0.0   r3.1<1>:d     r2.1<0;1,0>:d     0:w               {I@4}
(W)     sel (1|M0)    (ge)f0.0   r5.0<1>:d     r4.0<0;1,0>:d     0:w               {I@4}
(W)     sel (1|M0)    (ge)f0.0   r7.0<1>:d     r6.4<0;1,0>:d     0:w               {I@4}
(W)     add (1|M0)               r8.0<1>:d     r2.0<0;1,0>:d     5:w               {Compacted}
(W)     add (1|M0)               r10.0<1>:d    r2.0<0;1,0>:d     7:w               {Compacted}
(W)     add (1|M0)               r49.1<1>:d    r3.0<0;1,0>:d     r3.1<0;1,0>:d    {I@5}
(W)     add (1|M0)               r49.0<1>:d    r3.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@5}
(W)     add (1|M0)               r48.7<1>:d    r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@5}
(W)     add (1|M0)               r3.1<1>:d     r2.0<0;1,0>:d     9:w               {Compacted}
(W)     add (1|M0)               r5.0<1>:d     r2.0<0;1,0>:d     11:w               {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r2.0<0;1,0>:d     13:w               {Compacted}
(W)     sel (1|M0)    (ge)f0.0   r9.0<1>:d     r8.0<0;1,0>:d     0:w               {I@7}
(W)     sel (1|M0)    (ge)f0.0   r2.1<1>:d     r10.0<0;1,0>:d    0:w               {I@7}
(W)     sel (1|M0)    (ge)f0.0   r4.0<1>:d     r3.1<0;1,0>:d     0:w               {I@5}
(W)     sel (1|M0)    (ge)f0.0   r6.4<1>:d     r5.0<0;1,0>:d     0:w               {I@5}
(W)     sel (1|M0)    (ge)f0.0   r8.0<1>:d     r7.0<0;1,0>:d     0:w               {I@5}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r2.0<0;1,0>:d     1:w
(W)     mov (1|M0)               r48.0<1>:d    0:w
(W)     add (1|M0)               r48.6<1>:d    r3.0<0;1,0>:d     r9.0<0;1,0>:d    {Compacted,I@7}
(W)     add (1|M0)               r48.5<1>:d    r3.0<0;1,0>:d     r2.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r48.4<1>:d    r3.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@7}
(W)     add (1|M0)               r48.3<1>:d    r3.0<0;1,0>:d     r6.4<0;1,0>:d    {I@7}
(W)     add (1|M0)               r48.2<1>:d    r3.0<0;1,0>:d     r8.0<0;1,0>:d    {Compacted,I@7}
L1032:
(W)     shl (1|M0)               r4.0<1>:d     r48.0<0;1,0>:d    2:w               {Compacted,I@6}
(W)     mad (1|M0)               r4.1<1>:d     r48.0<0;0>:d      r48.1<0;0>:d      240:w
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r2.0<1>:ud    r4.0<0;0>:d       r49.1<0;0>:d      960:w               {I@3}
(W)     mad (1|M0)               r5.0<1>:ud    r4.0<0;0>:d       r49.0<0;0>:d      960:w
(W)     mad (1|M0)               r8.0<1>:ud    r4.0<0;0>:d       r48.7<0;0>:d      960:w
(W)     mad (1|M0)               r9.0<1>:ud    r4.0<0;0>:d       r48.6<0;0>:d      960:w
(W)     mad (1|M0)               r10.0<1>:ud   r4.0<0;0>:d       r48.5<0;0>:d      960:w
(W)     mad (1|M0)               r11.0<1>:ud   r4.0<0;0>:d       r48.4<0;0>:d      960:w
(W)     mad (1|M0)               r12.0<1>:ud   r4.0<0;0>:d       r48.3<0;0>:d      960:w
(W)     mad (1|M0)               r13.0<1>:ud   r4.0<0;0>:d       r48.2<0;0>:d      960:w
        mad (8|M0)               acc0.0<1>:d   r55.0<1;0>:d      r4.1<0;0>:d       480:w               {I@7}
(W)     send.ugm (1|M0)          r7       r2      null:0  a0.0        0x2210B500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r15      r5      null:0  a0.0        0x2210B500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r8      null:0  a0.0        0x2210B500           {ExBSO,A@7,$5} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r17      r9      null:0  a0.0        0x2210B500           {ExBSO,A@6,$6} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r10     null:0  a0.0        0x2210B500           {ExBSO,A@5,$7} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r19      r12     null:0  a0.0        0x2210B500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r20      r13     null:0  a0.0        0x2210B500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.ugm (1|M0)          r2       r11     null:0  a0.0        0x2210B500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
        shl (8|M0)               r14.0<1>:d    acc0.0<1;1,0>:d   2:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               r21.0<1>:d    r14.0<1;1,0>:d    192:w               {Compacted,I@2}
        add (8|M0)               r3.0<1>:d     r14.0<1;1,0>:d    1920:w               {Compacted}
        add (8|M0)               r23.0<1>:d    r14.0<1;1,0>:d    2112:w
        send.ugm (8|M0)          r22      r14     null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r4       r21     null:0  a0.0        0x22100500           {ExBSO,A@3,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r24      r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.src}
        send.ugm (8|M0)          r8       r23     null:0  a0.0        0x22100500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r9.0<1>:d     r14.0<1;1,0>:d    3840:w               {$6.src}
        add (8|M0)               r10.0<1>:d    r14.0<1;1,0>:d    4032:w               {$7.src}
        sync.nop                             null                             {Compacted,$10.src}
        send.ugm (8|M0)          r11      r9      null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.src}
        send.ugm (8|M0)          r12      r10     null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r13.0<1>:d    r14.0<1;1,0>:d    5760:w               {$9.src}
        add (8|M0)               r25.0<1>:d    r14.0<1;1,0>:d    5952:w
        send.ugm (8|M0)          r26      r13     null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r25     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r48.0<0;1,0>:ud   0xEC:uw
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mov (4|M0)               r2.4<1>:d     r7.0<1;1,0>:d                    {$3.dst}
(W)     mov (4|M0)               r6.4<1>:d     r15.0<1;1,0>:d                   {$4.dst}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mov (4|M0)               r17.4<1>:d    r16.0<1;1,0>:d                   {$5.dst}
(W&~f0.0) sel (1|M0)             r5.0<1>:d     r2.4<0;1,0>:d     0:w               {I@3}
(W)     mov (4|M0)               r3.0<1>:f     r17.0<1;1,0>:f                   {$13.src}
(W)     mov (4|M0)               r3.4<1>:d     r18.0<1;1,0>:d                   {$7.dst}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mov (4|M0)               r20.4<1>:d    r19.0<1;1,0>:d                   {$8.dst}
(W)     mov (4|M0)               r9.0<1>:d     r20.0<1;1,0>:d                   {$15.src}
(W)     mov (4|M0)               r19.4<1>:d    r2.0<1;1,0>:d
(W)     shl (1|M0)               r9.4<1>:d     r6.4<0;1,0>:d     16:w               {I@7}
(W)     shl (1|M0)               r9.5<1>:d     r17.4<0;1,0>:d    16:w               {I@7}
(W)     shl (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     16:w               {Compacted,I@7}
(W)     shl (1|M0)               r9.6<1>:d     r3.0<0;1,0>:d     16:w               {Compacted,F@1}
(W)     shl (1|M0)               r9.7<1>:d     r3.4<0;1,0>:d     16:w               {I@7}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r13.1<1>:d    r20.4<0;1,0>:d    16:w               {I@7}
(W)     shl (1|M0)               r13.2<1>:d    r9.0<0;1,0>:d     16:w               {Compacted,I@7}
(W)     shl (1|M0)               r13.0<1>:d    r19.4<0;1,0>:d    16:w               {Compacted,I@7}
        sync.nop                             null                             {Compacted,$0.src}
        shl (8|M0)               r10.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,$11.dst}
        shl (8|M0)               r14.0<1>:d    r4.0<1;1,0>:d     16:w               {Compacted,$12.dst}
(W)     and (1|M0)               r13.4<1>:d    r6.4<0;1,0>:d     -65536:d
(W)     and (1|M0)               r13.5<1>:d    r17.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r13.3<1>:d    r5.0<0;1,0>:d     -65536:d
(W)     and (1|M0)               r13.6<1>:d    r3.0<0;1,0>:d     -65536:d
(W)     and (1|M0)               r13.7<1>:d    r3.4<0;1,0>:d     -65536:d
(W&~f0.0) sel (1|M0)             r2.0<1>:d     r2.5<0;1,0>:d     0:w
(W)     and (1|M0)               r17.0<1>:d    r9.0<0;1,0>:d     -65536:d
        and (8|M0)               r7.0<1>:d     r22.0<1;1,0>:d    -65536:d
        and (8|M0)               r15.0<1>:d    r4.0<1;1,0>:d     -65536:d
        mad (8|M0)               r16.0<1>:f    r61.0<1;0>:f      r10.0<1;0>:f      r5.1<0>:f        {Compacted,I@7}
        mad (8|M0)               r18.0<1>:f    r63.0<1;0>:f      r10.0<1;0>:f      r9.4<0>:f        {Compacted}
        mad (8|M0)               r25.0<1>:f    r65.0<1;0>:f      r10.0<1;0>:f      r9.5<0>:f        {Compacted,$2.src}
        mad (8|M0)               r29.0<1>:f    r69.0<1;0>:f      r10.0<1;0>:f      r9.7<0>:f        {Compacted}
        mad (8|M0)               r31.0<1>:f    r76.0<1;0>:f      r10.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r59.0<1;0>:f      r10.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r57.0<1;0>:f      r10.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r62.0<1;0>:f      r14.0<1;0>:f      r5.1<0>:f        {Compacted,I@7}
        mad (8|M0)               r23.0<1>:f    r64.0<1;0>:f      r14.0<1;0>:f      r9.4<0>:f        {Compacted,$14.src}
        mad (8|M0)               r28.0<1>:f    r66.0<1;0>:f      r14.0<1;0>:f      r9.5<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   r70.0<1;0>:f      r14.0<1;0>:f      r9.7<0>:f        {Compacted}
        mad (8|M0)               r32.0<1>:f    r60.0<1;0>:f      r14.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r58.0<1;0>:f      r14.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r56.0<1;0>:f      r14.0<1;0>:f      r13.2<0>:f       {Compacted}
(W)     and (1|M0)               r5.0<1>:d     r19.4<0;1,0>:d    -65536:d
        mad (8|M0)               acc1.0<1>:f   r67.0<1;0>:f      r10.0<1;0>:f      r9.6<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r68.0<1;0>:f      r14.0<1;0>:f      r9.6<0>:f        {Compacted}
(W)     and (1|M0)               r5.1<1>:d     r20.4<0;1,0>:d    -65536:d               {F@7}
        shl (8|M0)               r54.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted,$13.dst}
        shl (8|M0)               r50.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted,$14.dst}
        mad (8|M0)               r36.0<1>:f    r16.0<1;0>:f      r7.0<1;0>:f       r13.3<0>:f       {Compacted,I@6}
        mad (8|M0)               r38.0<1>:f    r18.0<1;0>:f      r7.0<1;0>:f       r13.4<0>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r25.0<1;0>:f      r7.0<1;0>:f       r13.5<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r29.0<1;0>:f      r7.0<1;0>:f       r13.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r13.3<0>:f       {Compacted,I@5}
(W)     shl (1|M0)               r9.4<1>:d     r2.0<0;1,0>:d     16:w               {Compacted}
        mad (8|M0)               r39.0<1>:f    r23.0<1;0>:f      r15.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r28.0<1;0>:f      r15.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    acc3.0<1;0>:f     r15.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r31.0<1;0>:f      r7.0<1;0>:f       r5.0<0>:f        {Compacted,I@5}
        mad (8|M0)               r42.0<1>:f    acc1.0<1;0>:f     r7.0<1;0>:f       r13.6<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r32.0<1;0>:f      r15.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r43.0<1>:f    acc2.0<1;0>:f     r15.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r33.0<1;0>:f      r7.0<1;0>:f       r5.1<0>:f        {Compacted,I@4}
        mad (8|M0)               r18.0<1>:f    r44.0<1;0>:f      r7.0<1;0>:f       r17.0<0>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r34.0<1;0>:f      r15.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               r23.0<1>:f    r35.0<1;0>:f      r15.0<1;0>:f      r17.0<0>:f       {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r6.5<0;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r4.1<1>:d     r17.5<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.2<1>:d     r3.1<0;1,0>:d     16:w
(W)     shl (1|M0)               r4.3<1>:d     r3.5<0;1,0>:d     16:w
(W)     shl (1|M0)               r4.4<1>:d     r19.5<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.5<1>:d     r20.5<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.6<1>:d     r9.1<0;1,0>:d     16:w
(W)     and (1|M0)               r17.1<1>:d    r3.5<0;1,0>:d     -65536:d
(W&~f0.0) sel (1|M0)             r2.1<1>:d     r2.6<0;1,0>:d     0:w
(W)     and (1|M0)               r9.5<1>:d     r20.5<0;1,0>:d    -65536:d
(W)     and (1|M0)               r9.6<1>:d     r9.1<0;1,0>:d     -65536:d
        mad (8|M0)               r22.0<1>:f    acc0.0<1;0>:f     r50.0<1;0>:f      r9.4<0>:f        {Compacted}
(W)     and (1|M0)               r5.0<1>:d     r6.5<0;1,0>:d     -65536:d               {F@7}
(W)     and (1|M0)               r4.7<1>:d     r2.0<0;1,0>:d     -65536:d
        mad (8|M0)               r13.0<1>:f    r36.0<1;0>:f      r54.0<1;0>:f      r9.4<0>:f        {Compacted}
        and (8|M0)               r7.0<1>:d     r24.0<1;1,0>:d    -65536:d               {F@5}
(W)     and (1|M0)               r5.1<1>:d     r17.5<0;1,0>:d    -65536:d               {F@4}
        and (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     -65536:d               {F@3}
(W)     and (1|M0)               r17.0<1>:d    r3.1<0;1,0>:d     -65536:d
        mad (8|M0)               r25.0<1>:f    r38.0<1;0>:f      r54.0<1;0>:f      r4.0<0>:f        {Compacted}
        mad (8|M0)               r28.0<1>:f    r39.0<1;0>:f      r50.0<1;0>:f      r4.0<0>:f        {Compacted}
        mad (8|M0)               r29.0<1>:f    r40.0<1;0>:f      r54.0<1;0>:f      r4.1<0>:f        {Compacted}
        mad (8|M0)               r30.0<1>:f    r41.0<1;0>:f      r50.0<1;0>:f      r4.1<0>:f        {Compacted}
        mad (8|M0)               r31.0<1>:f    r45.0<1;0>:f      r54.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               r32.0<1>:f    r46.0<1;0>:f      r50.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r54.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r14.0<1;0>:f      r50.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r44.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r35.0<1>:f    r21.0<1;0>:f      r50.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r47.0<1>:f    r18.0<1;0>:f      r54.0<1;0>:f      r4.6<0>:f        {Compacted,I@7}
(W)     and (1|M0)               r9.4<1>:d     r19.5<0;1,0>:d    -65536:d
        mad (8|M0)               r36.0<1>:f    r23.0<1;0>:f      r50.0<1;0>:f      r4.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      r54.0<1;0>:f      r4.2<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   r43.0<1;0>:f      r50.0<1;0>:f      r4.2<0>:f        {Compacted}
        shl (8|M0)               r58.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted,$15.dst}
        mad (8|M0)               r37.0<1>:f    r13.0<1;0>:f      r7.0<1;0>:f       r4.7<0>:f        {Compacted,I@6}
        mad (8|M0)               r38.0<1>:f    r22.0<1;0>:f      r15.0<1;0>:f      r4.7<0>:f        {Compacted,I@4}
        mad (8|M0)               r39.0<1>:f    r25.0<1;0>:f      r7.0<1;0>:f       r5.0<0>:f        {Compacted}
        mad (8|M0)               r40.0<1>:f    r28.0<1;0>:f      r15.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r10.0<1>:f    r29.0<1;0>:f      r7.0<1;0>:f       r5.1<0>:f        {Compacted}
        mad (8|M0)               r14.0<1>:f    r30.0<1;0>:f      r15.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               r21.0<1>:f    r31.0<1;0>:f      r7.0<1;0>:f       r17.1<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    acc2.0<1;0>:f     r7.0<1;0>:f       r9.4<0>:f        {Compacted,I@2}
        mad (8|M0)               r23.0<1>:f    acc1.0<1;0>:f     r15.0<1;0>:f      r9.4<0>:f        {Compacted}
        mad (8|M0)               r42.0<1>:f    r32.0<1;0>:f      r15.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    acc0.0<1;0>:f     r7.0<1;0>:f       r17.0<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    acc3.0<1;0>:f     r15.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r44.0<1;0>:f      r7.0<1;0>:f       r9.5<0>:f        {Compacted}
        mad (8|M0)               r4.0<1>:f     r35.0<1;0>:f      r15.0<1;0>:f      r9.5<0>:f        {Compacted}
        mad (8|M0)               r22.0<1>:f    r47.0<1;0>:f      r7.0<1;0>:f       r9.6<0>:f        {Compacted}
        mad (8|M0)               r25.0<1>:f    r36.0<1;0>:f      r15.0<1;0>:f      r9.6<0>:f        {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r2.1<0;1,0>:d     16:w               {Compacted}
        sync.nop                             null                             {Compacted,$0.dst}
        shl (8|M0)               r30.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r5.1<1>:d     r6.6<0;1,0>:d     16:w
(W)     shl (1|M0)               r8.0<1>:d     r17.6<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r8.1<1>:d     r3.2<0;1,0>:d     16:w
(W)     shl (1|M0)               r8.2<1>:d     r3.6<0;1,0>:d     16:w
(W)     shl (1|M0)               r8.3<1>:d     r19.6<0;1,0>:d    16:w
(W)     shl (1|M0)               r8.4<1>:d     r20.6<0;1,0>:d    16:w
(W)     shl (1|M0)               r8.5<1>:d     r9.2<0;1,0>:d     16:w
(W)     and (1|M0)               r9.7<1>:d     r19.6<0;1,0>:d    -65536:d
        and (8|M0)               r31.0<1>:d    r12.0<1;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r9.4<1>:d     r17.6<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r8.6<1>:d     r2.1<0;1,0>:d     -65536:d
(W)     and (1|M0)               r8.7<1>:d     r6.6<0;1,0>:d     -65536:d
(W)     and (1|M0)               r9.5<1>:d     r3.2<0;1,0>:d     -65536:d               {F@3}
(W&~f0.0) sel (1|M0)             r7.0<1>:d     r2.7<0;1,0>:d     0:w               {F@2}
        and (8|M0)               r15.0<1>:d    r11.0<1;1,0>:d    -65536:d               {F@1}
(W)     and (1|M0)               r9.6<1>:d     r3.6<0;1,0>:d     -65536:d
        mad (8|M0)               r24.0<1>:f    r37.0<1;0>:f      r58.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r36.0<1>:f    r38.0<1;0>:f      r30.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r28.0<1>:f    r39.0<1;0>:f      r58.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               r43.0<1>:f    r40.0<1;0>:f      r30.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               r29.0<1>:f    r10.0<1;0>:f      r58.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               r44.0<1>:f    r14.0<1;0>:f      r30.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               r32.0<1>:f    r41.0<1;0>:f      r58.0<1;0>:f      r8.1<0>:f        {Compacted}
        mad (8|M0)               r33.0<1>:f    r18.0<1;0>:f      r58.0<1;0>:f      r8.3<0>:f        {Compacted}
        mad (8|M0)               r34.0<1>:f    r22.0<1;0>:f      r58.0<1;0>:f      r8.5<0>:f        {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   r42.0<1;0>:f      r30.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               r2.0<1>:f     r21.0<1;0>:f      r58.0<1;0>:f      r8.2<0>:f        {Compacted,A@3}
        mad (8|M0)               acc3.0<1>:f   r16.0<1;0>:f      r30.0<1;0>:f      r8.1<0>:f        {Compacted}
        mad (8|M0)               r37.0<1>:f    r23.0<1;0>:f      r30.0<1;0>:f      r8.3<0>:f        {Compacted}
(W)     and (1|M0)               r5.0<1>:d     r20.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.1<1>:d     r9.2<0;1,0>:d     -65536:d               {F@7}
        mad (8|M0)               r10.0<1>:f    r13.0<1;0>:f      r58.0<1;0>:f      r8.4<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r4.0<1;0>:f       r30.0<1;0>:f      r8.4<0>:f        {Compacted}
        mad (8|M0)               r16.0<1>:f    r25.0<1;0>:f      r30.0<1;0>:f      r8.5<0>:f        {Compacted}
(W)     shl (1|M0)               r17.2<1>:d    r17.7<0;1,0>:d    16:w
        shl (8|M0)               r46.0<1>:d    r26.0<1;1,0>:d    16:w               {Compacted,$1.dst}
        shl (8|M0)               r50.0<1>:d    r27.0<1;1,0>:d    16:w               {Compacted,$2.dst}
(W)     shl (1|M0)               r17.1<1>:d    r6.7<0;1,0>:d     16:w
(W)     shl (1|M0)               r17.0<1>:d    r7.0<0;1,0>:d     16:w               {Compacted}
        mad (8|M0)               r35.0<1>:f    r24.0<1;0>:f      r15.0<1;0>:f      r8.6<0>:f        {Compacted,I@7}
        mad (8|M0)               r38.0<1>:f    r28.0<1;0>:f      r15.0<1;0>:f      r8.7<0>:f        {Compacted}
        mad (8|M0)               r39.0<1>:f    r43.0<1;0>:f      r31.0<1;0>:f      r8.7<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r29.0<1;0>:f      r15.0<1;0>:f      r9.4<0>:f        {Compacted}
        mad (8|M0)               r40.0<1>:f    r32.0<1;0>:f      r15.0<1;0>:f      r9.5<0>:f        {Compacted}
        mad (8|M0)               r22.0<1>:f    r33.0<1;0>:f      r15.0<1;0>:f      r9.7<0>:f        {Compacted}
        mad (8|M0)               r21.0<1>:f    r36.0<1;0>:f      r31.0<1;0>:f      r8.6<0>:f        {Compacted}
        mad (8|M0)               r41.0<1>:f    acc2.0<1;0>:f     r31.0<1;0>:f      r9.6<0>:f        {Compacted,I@7}
        mad (8|M0)               r23.0<1>:f    r44.0<1;0>:f      r31.0<1;0>:f      r9.4<0>:f        {Compacted}
        mad (8|M0)               r13.0<1>:f    acc3.0<1;0>:f     r31.0<1;0>:f      r9.5<0>:f        {Compacted}
        mad (8|M0)               r4.0<1>:f     r2.0<1;0>:f       r15.0<1;0>:f      r9.6<0>:f        {Compacted}
        mad (8|M0)               r25.0<1>:f    r37.0<1;0>:f      r31.0<1;0>:f      r9.7<0>:f        {Compacted}
        mad (8|M0)               r30.0<1>:f    acc1.0<1;0>:f     r31.0<1;0>:f      r5.0<0>:f        {Compacted,I@7}
        mad (8|M0)               r24.0<1>:f    r10.0<1;0>:f      r15.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r28.0<1>:f    r34.0<1;0>:f      r15.0<1;0>:f      r5.1<0>:f        {Compacted,I@6}
        mad (8|M0)               r8.0<1>:f     r16.0<1;0>:f      r31.0<1;0>:f      r5.1<0>:f        {Compacted}
(W)     shl (1|M0)               r12.0<1>:d    r3.3<0;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r12.1<1>:d    r3.7<0;1,0>:d     16:w
(W)     shl (1|M0)               r9.4<1>:d     r19.7<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r9.5<1>:d     r20.7<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r9.6<1>:d     r9.3<0;1,0>:d     16:w               {F@6}
(W)     and (1|M0)               r20.0<1>:d    r3.7<0;1,0>:d     -65536:d
(W)     and (1|M0)               r20.1<1>:d    r19.7<0;1,0>:d    -65536:d
        mad (8|M0)               r29.0<1>:f    acc0.0<1;0>:f     r46.0<1;0>:f      r17.2<0>:f       {Compacted,I@7}
(W)     and (1|M0)               r33.0<1>:d    r20.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r33.1<1>:d    r9.3<0;1,0>:d     -65536:d
(W)     and (1|M0)               r12.2<1>:d    r3.3<0;1,0>:d     -65536:d
        mad (8|M0)               r11.0<1>:f    r35.0<1;0>:f      r46.0<1;0>:f      r17.0<0>:f       {Compacted,I@7}
        and (8|M0)               r2.0<1>:d     r26.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r9.7<1>:d     r17.7<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r14.0<1>:f    r21.0<1;0>:f      r50.0<1;0>:f      r17.0<0>:f       {Compacted}
        and (8|M0)               r10.0<1>:d    r27.0<1;1,0>:d    -65536:d               {F@6}
(W)     and (1|M0)               r5.0<1>:d     r7.0<0;1,0>:d     -65536:d
        mad (8|M0)               r15.0<1>:f    r38.0<1;0>:f      r46.0<1;0>:f      r17.1<0>:f       {Compacted}
(W)     and (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     -65536:d               {F@5}
        mad (8|M0)               acc0.0<1>:f   r39.0<1;0>:f      r50.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r23.0<1;0>:f      r50.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r22.0<1;0>:f      r46.0<1;0>:f      r9.4<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r25.0<1;0>:f      r50.0<1;0>:f      r9.4<0>:f        {Compacted}
        mad (8|M0)               r18.0<1>:f    r24.0<1;0>:f      r46.0<1;0>:f      r9.5<0>:f        {Compacted}
        mad (8|M0)               r26.0<1>:f    r40.0<1;0>:f      r46.0<1;0>:f      r12.0<0>:f       {Compacted,I@5}
        mad (8|M0)               r21.0<1>:f    r41.0<1;0>:f      r50.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r13.0<1;0>:f      r50.0<1;0>:f      r12.0<0>:f       {Compacted,I@3}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r46.0<1;0>:f      r12.1<0>:f       {Compacted,I@2}
        mad (8|M0)               r17.0<1>:f    r30.0<1;0>:f      r50.0<1;0>:f      r9.5<0>:f        {Compacted}
        mad (8|M0)               r23.0<1>:f    r28.0<1;0>:f      r46.0<1;0>:f      r9.6<0>:f        {Compacted}
        mad (8|M0)               r13.0<1>:f    r8.0<1;0>:f       r50.0<1;0>:f      r9.6<0>:f        {Compacted}
        mad (8|M0)               r65.0<1>:f    r29.0<1;0>:f      r2.0<1;0>:f       r9.7<0>:f        {Compacted}
        mad (8|M0)               r61.0<1>:f    r11.0<1;0>:f      r2.0<1;0>:f       r5.0<0>:f        {Compacted}
        mad (8|M0)               r62.0<1>:f    r14.0<1;0>:f      r10.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r63.0<1>:f    r15.0<1;0>:f      r2.0<1;0>:f       r5.1<0>:f        {Compacted,I@1}
        mad (8|M0)               r64.0<1>:f    acc0.0<1;0>:f     r10.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               r66.0<1>:f    acc2.0<1;0>:f     r10.0<1;0>:f      r9.7<0>:f        {Compacted}
        mad (8|M0)               r76.0<1>:f    acc3.0<1;0>:f     r2.0<1;0>:f       r20.1<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    acc1.0<1;0>:f     r10.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r18.0<1;0>:f      r2.0<1;0>:f       r33.0<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r26.0<1;0>:f      r2.0<1;0>:f       r12.2<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r21.0<1;0>:f      r10.0<1;0>:f      r20.0<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r27.0<1;0>:f      r10.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r7.0<1;0>:f       r2.0<1;0>:f       r20.0<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r17.0<1;0>:f      r10.0<1;0>:f      r33.0<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r23.0<1;0>:f      r2.0<1;0>:f       r33.1<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r13.0<1;0>:f      r10.0<1;0>:f      r33.1<0>:f       {Compacted}
(~f0.1) goto (8|M0)                          L4088                  L4088
L4064:
(W)     add (1|M0)               r48.0<1>:d    r48.0<0;1,0>:d    4:w               {Compacted}
(W)     jmpi                                 L1032
L4088:
        join (8|M0)                          L4160
L4104:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r48.1<0;1,0>:ud   0x8:uw
(~f1.0) goto (8|M0)                          L4160                  L4160
L4136:
(W)     add (1|M0)               r48.1<1>:d    r48.1<0;1,0>:d    1:w               {Compacted}
(W)     jmpi                                 L552
L4160:
        join (8|M0)                          L4176
L4176:
        shl (8|M0)               r8.0<1>:d     r55.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        add (8|M0)               r2.0<1>:d     r5.4<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,A@2}
        add3 (8|M0)              r4.0<1>:d     r5.4<0;0>:d       r8.0<1;0>:d       96:w
(W)     shl (1|M0)               r5.0<1>:d     r51.6<0;1,0>:d    3:w               {Compacted}
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100B00           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r7       r4      null:0  a0.0        0x22100B00           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     shl (1|M0)               r5.1<1>:d     r51.7<0;1,0>:d    5:w
        shl (8|M0)               r10.0<1>:d    r55.0<1;1,0>:d    4:w               {Compacted,F@1}
(W)     add (1|M0)               r6.4<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.2<0;1,0>:d     64:w
(W)     mul (1|M0)               r2.0<1>:d     r51.7<0;1,0>:d    7680:w               {$3.src}
(W)     mul (1|M0)               r6.0<1>:d     r6.4<0;1,0>:d     480:w               {Compacted,I@3}
        add3 (8|M0)              r79.0<1>:d    r2.0<0;0>:d       r10.0<1;0>:d      r5.0<0>:d        {I@2}
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r4.0<1>:d     r6.0<0;1,0>:d     r55.0<1;1,0>:d   {Compacted,I@2}
(f0.0)  sel (8|M0)               r17.0<1>:d    r4.0<1;1,0>:d     r79.0<1;1,0>:d   {I@1}
        mov (8|M0)               r78.0<1>:d    r3.0<2;1,0>:uw                   {$3.dst}
        mov (8|M0)               r77.0<1>:d    r7.0<2;1,0>:uw                   {$4.dst}
        shl (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r3.0<1>:hf    2.861023e-06:hf
        add (8|M0)               r9.0<1>:f     r61.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,I@1}
        shl (8|M0)               r77.0<1>:d    r77.0<1;1,0>:d    16:w               {Compacted}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    16:w               {F@1}
(W&f0.0) sel (1|M0)              r5.4<1>:d     r3.0<0;1,0>:w     768:w
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@2}
        add3 (8|M0)              r127.0<1>:d   acc0.0<1;0>:d     r9.0<1;0>:d       32767:w
        shr (8|M0)               r126.0<1>:ud  r127.0<1;1,0>:ud  16:w               {I@1}
        and (8|M0)               r99.0<1>:d    r126.0<1;1,0>:d   32767:w               {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r99.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f1.1)  goto (8|M0)                          L4840                  L4840
L4584:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r99.0<1;1,0>:ud   0x40FF:uw
(f0.1)  goto (8|M0)                          L4776                  L4776
L4616:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r127.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r99.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$5.dst}
        goto (8|M0)                          L4776                  L4904
L4776:
        join (8|M0)                          L4840
L4792:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r127.0<1;1,0>:d   0:w
(~f1.1) sel (8|M0)               r5.0<1>:w     r126.0<2;1,0>:w   0:w
        goto (8|M0)                          L4840                  L4904
L4840:
        join (8|M0)                          L4904
L4856:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r99.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r126.0<2;1,0>:w   -128:w
(~f1.0) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L4904:
        join (8|M0)                          L4920
L4920:
        add (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r2.0<1>:d     r17.0<1;1,0>:d    1:w               {Compacted}
        shr (8|M0)               r10.0<1>:ud   r4.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@2}
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        add3 (8|M0)              r125.0<1>:d   acc0.0<1;0>:d     r4.0<1;0>:d       32767:w
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        shr (8|M0)               r124.0<1>:ud  r125.0<1;1,0>:ud  16:w               {I@2}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        and (8|M0)               r96.0<1>:d    r124.0<1;1,0>:d   32767:w               {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r96.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f0.1)  goto (8|M0)                          L5352                  L5352
L5096:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r96.0<1;1,0>:ud   0x40FF:uw
(f1.1)  goto (8|M0)                          L5288                  L5288
L5128:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r125.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r96.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$7.dst}
        goto (8|M0)                          L5288                  L5416
L5288:
        join (8|M0)                          L5352
L5304:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r125.0<1;1,0>:d   0:w
(~f1.0) sel (8|M0)               r5.0<1>:w     r124.0<2;1,0>:w   0:w
        goto (8|M0)                          L5352                  L5416
L5352:
        join (8|M0)                          L5416
L5368:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r96.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r124.0<2;1,0>:w   -128:w               {$6.src}
(~f0.1) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L5416:
        join (8|M0)                          L5432
L5432:
        add (8|M0)               r8.0<1>:f     r63.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:d   r17.0<1;1,0>:d    r5.4<0;1,0>:d
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@2}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w               {$6.src}
        add3 (8|M0)              r123.0<1>:d   acc2.0<1;0>:d     r8.0<1;0>:d       32767:w
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        shr (8|M0)               r122.0<1>:ud  r123.0<1;1,0>:ud  16:w               {I@2}
        add3 (8|M0)              r4.0<1>:d     r6.0<0;0>:d       r55.0<1;0>:d      480:w
        and (8|M0)               r95.0<1>:d    r122.0<1;1,0>:d   32767:w               {I@2}
        or (8|M0)                r7.0<1>:d     r79.0<1;1,0>:d    1:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r95.0<1;1,0>:ud   0x3B00:uw              {I@2}
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
(f0.0)  sel (8|M0)               r18.0<1>:d    r4.0<1;1,0>:d     r7.0<1;1,0>:d    {I@3}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L5928                  L5928
L5672:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r95.0<1;1,0>:ud   0x40FF:uw
(f1.0)  goto (8|M0)                          L5864                  L5864
L5704:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r123.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r95.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$9.dst}
        goto (8|M0)                          L5864                  L5992
L5864:
        join (8|M0)                          L5928
L5880:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r123.0<1;1,0>:d   0:w
(~f0.1) sel (8|M0)               r5.0<1>:w     r122.0<2;1,0>:w   0:w
        goto (8|M0)                          L5928                  L5992
L5928:
        join (8|M0)                          L5992
L5944:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r95.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r122.0<2;1,0>:w   -128:w               {$8.src}
(~f1.1) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L5992:
        join (8|M0)                          L6008
L6008:
        add (8|M0)               r4.0<1>:f     r64.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r2.0<1>:d     r18.0<1;1,0>:d    1:w               {Compacted,$8.src}
        shr (8|M0)               r10.0<1>:ud   r4.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@2}
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        add3 (8|M0)              r121.0<1>:d   acc0.0<1;0>:d     r4.0<1;0>:d       32767:w
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        shr (8|M0)               r120.0<1>:ud  r121.0<1;1,0>:ud  16:w               {I@2}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$10} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        and (8|M0)               r92.0<1>:d    r120.0<1;1,0>:d   32767:w               {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r92.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f1.0)  goto (8|M0)                          L6440                  L6440
L6184:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r92.0<1;1,0>:ud   0x40FF:uw
(f0.1)  goto (8|M0)                          L6376                  L6376
L6216:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r121.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$10.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r92.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$11.dst}
        goto (8|M0)                          L6376                  L6504
L6376:
        join (8|M0)                          L6440
L6392:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r121.0<1;1,0>:d   0:w
(~f1.1) sel (8|M0)               r5.0<1>:w     r120.0<2;1,0>:w   0:w
        goto (8|M0)                          L6440                  L6504
L6440:
        join (8|M0)                          L6504
L6456:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r92.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r120.0<2;1,0>:w   -128:w               {$10.src}
(~f1.0) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L6504:
        join (8|M0)                          L6520
L6520:
        add (8|M0)               r8.0<1>:f     r65.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    r5.4<0;1,0>:d
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@2}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w               {$10.src}
        add3 (8|M0)              r119.0<1>:d   acc2.0<1;0>:d     r8.0<1;0>:d       32767:w
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        shr (8|M0)               r118.0<1>:ud  r119.0<1;1,0>:ud  16:w               {I@2}
        add3 (8|M0)              r4.0<1>:d     r6.0<0;0>:d       r55.0<1;0>:d      960:w
        and (8|M0)               r91.0<1>:d    r118.0<1;1,0>:d   32767:w               {I@2}
        or (8|M0)                r7.0<1>:d     r79.0<1;1,0>:d    2:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r91.0<1;1,0>:ud   0x3B00:uw              {I@2}
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
(f0.0)  sel (8|M0)               r16.0<1>:d    r4.0<1;1,0>:d     r7.0<1;1,0>:d    {I@3}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L7016                  L7016
L6760:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r91.0<1;1,0>:ud   0x40FF:uw
(f1.1)  goto (8|M0)                          L6952                  L6952
L6792:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r119.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$12.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r91.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$13.dst}
        goto (8|M0)                          L6952                  L7080
L6952:
        join (8|M0)                          L7016
L6968:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r119.0<1;1,0>:d   0:w
(~f1.0) sel (8|M0)               r5.0<1>:w     r118.0<2;1,0>:w   0:w
        goto (8|M0)                          L7016                  L7080
L7016:
        join (8|M0)                          L7080
L7032:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r91.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r118.0<2;1,0>:w   -128:w               {$12.src}
(~f0.1) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L7080:
        join (8|M0)                          L7096
L7096:
        add (8|M0)               r4.0<1>:f     r66.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r2.0<1>:d     r16.0<1;1,0>:d    1:w               {Compacted,$12.src}
        shr (8|M0)               r10.0<1>:ud   r4.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@2}
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        add3 (8|M0)              r117.0<1>:d   acc0.0<1;0>:d     r4.0<1;0>:d       32767:w
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        shr (8|M0)               r116.0<1>:ud  r117.0<1;1,0>:ud  16:w               {I@2}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$14} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        and (8|M0)               r90.0<1>:d    r116.0<1;1,0>:d   32767:w               {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r90.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f1.1)  goto (8|M0)                          L7528                  L7528
L7272:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r90.0<1;1,0>:ud   0x40FF:uw
(f1.0)  goto (8|M0)                          L7464                  L7464
L7304:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r117.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r90.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$15.dst}
        goto (8|M0)                          L7464                  L7592
L7464:
        join (8|M0)                          L7528
L7480:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r117.0<1;1,0>:d   0:w
(~f0.1) sel (8|M0)               r5.0<1>:w     r116.0<2;1,0>:w   0:w
        goto (8|M0)                          L7528                  L7592
L7528:
        join (8|M0)                          L7592
L7544:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r90.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r116.0<2;1,0>:w   -128:w               {$14.src}
(~f1.1) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L7592:
        join (8|M0)                          L7608
L7608:
        add (8|M0)               r8.0<1>:f     r67.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    r5.4<0;1,0>:d
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@2}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w               {$14.src}
        add3 (8|M0)              r115.0<1>:d   acc2.0<1;0>:d     r8.0<1;0>:d       32767:w
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        shr (8|M0)               r114.0<1>:ud  r115.0<1;1,0>:ud  16:w               {I@2}
        add3 (8|M0)              r4.0<1>:d     r6.0<0;0>:d       r55.0<1;0>:d      1440:w
        and (8|M0)               r89.0<1>:d    r114.0<1;1,0>:d   32767:w               {I@2}
        or (8|M0)                r7.0<1>:d     r79.0<1;1,0>:d    3:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r89.0<1;1,0>:ud   0x3B00:uw              {I@2}
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
(f0.0)  sel (8|M0)               r15.0<1>:d    r4.0<1;1,0>:d     r7.0<1;1,0>:d    {I@3}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L8104                  L8104
L7848:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r89.0<1;1,0>:ud   0x40FF:uw
(f0.1)  goto (8|M0)                          L8040                  L8040
L7880:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r115.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r89.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$1.dst}
        goto (8|M0)                          L8040                  L8168
L8040:
        join (8|M0)                          L8104
L8056:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r115.0<1;1,0>:d   0:w
(~f1.1) sel (8|M0)               r5.0<1>:w     r114.0<2;1,0>:w   0:w
        goto (8|M0)                          L8104                  L8168
L8104:
        join (8|M0)                          L8168
L8120:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r89.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r114.0<2;1,0>:w   -128:w               {$0.src}
(~f1.0) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L8168:
        join (8|M0)                          L8184
L8184:
        add (8|M0)               r4.0<1>:f     r68.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r2.0<1>:d     r15.0<1;1,0>:d    1:w               {Compacted,$0.src}
        shr (8|M0)               r10.0<1>:ud   r4.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@2}
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        add3 (8|M0)              r113.0<1>:d   acc0.0<1;0>:d     r4.0<1;0>:d       32767:w
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        shr (8|M0)               r112.0<1>:ud  r113.0<1;1,0>:ud  16:w               {I@2}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        and (8|M0)               r88.0<1>:d    r112.0<1;1,0>:d   32767:w               {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r88.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f0.1)  goto (8|M0)                          L8616                  L8616
L8360:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r88.0<1;1,0>:ud   0x40FF:uw
(f1.1)  goto (8|M0)                          L8552                  L8552
L8392:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r113.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$2.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r88.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$3.dst}
        goto (8|M0)                          L8552                  L8680
L8552:
        join (8|M0)                          L8616
L8568:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r113.0<1;1,0>:d   0:w
(~f1.0) sel (8|M0)               r5.0<1>:w     r112.0<2;1,0>:w   0:w
        goto (8|M0)                          L8616                  L8680
L8616:
        join (8|M0)                          L8680
L8632:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r88.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r112.0<2;1,0>:w   -128:w               {$2.src}
(~f0.1) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L8680:
        join (8|M0)                          L8696
L8696:
        add (8|M0)               r8.0<1>:f     r69.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:d   r15.0<1;1,0>:d    r5.4<0;1,0>:d
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@2}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w               {$2.src}
        add3 (8|M0)              r111.0<1>:d   acc2.0<1;0>:d     r8.0<1;0>:d       32767:w
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        shr (8|M0)               r110.0<1>:ud  r111.0<1;1,0>:ud  16:w               {I@2}
        add3 (8|M0)              r4.0<1>:d     r6.0<0;0>:d       r55.0<1;0>:d      1920:w
        and (8|M0)               r87.0<1>:d    r110.0<1;1,0>:d   32767:w               {I@2}
        or (8|M0)                r7.0<1>:d     r79.0<1;1,0>:d    4:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r87.0<1;1,0>:ud   0x3B00:uw              {I@2}
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
(f0.0)  sel (8|M0)               r13.0<1>:d    r4.0<1;1,0>:d     r7.0<1;1,0>:d    {I@3}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L9192                  L9192
L8936:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r87.0<1;1,0>:ud   0x40FF:uw
(f1.0)  goto (8|M0)                          L9128                  L9128
L8968:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r111.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$4.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r87.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$5.dst}
        goto (8|M0)                          L9128                  L9256
L9128:
        join (8|M0)                          L9192
L9144:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r111.0<1;1,0>:d   0:w
(~f0.1) sel (8|M0)               r5.0<1>:w     r110.0<2;1,0>:w   0:w
        goto (8|M0)                          L9192                  L9256
L9192:
        join (8|M0)                          L9256
L9208:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r87.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r110.0<2;1,0>:w   -128:w               {$4.src}
(~f1.1) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L9256:
        join (8|M0)                          L9272
L9272:
        add (8|M0)               r4.0<1>:f     r70.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r2.0<1>:d     r13.0<1;1,0>:d    1:w               {Compacted,$4.src}
        shr (8|M0)               r10.0<1>:ud   r4.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@2}
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        add3 (8|M0)              r109.0<1>:d   acc0.0<1;0>:d     r4.0<1;0>:d       32767:w
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        shr (8|M0)               r108.0<1>:ud  r109.0<1;1,0>:ud  16:w               {I@2}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        and (8|M0)               r86.0<1>:d    r108.0<1;1,0>:d   32767:w               {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r86.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f1.0)  goto (8|M0)                          L9704                  L9704
L9448:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r86.0<1;1,0>:ud   0x40FF:uw
(f0.1)  goto (8|M0)                          L9640                  L9640
L9480:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r109.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r86.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$7.dst}
        goto (8|M0)                          L9640                  L9768
L9640:
        join (8|M0)                          L9704
L9656:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r109.0<1;1,0>:d   0:w
(~f1.1) sel (8|M0)               r5.0<1>:w     r108.0<2;1,0>:w   0:w
        goto (8|M0)                          L9704                  L9768
L9704:
        join (8|M0)                          L9768
L9720:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r86.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r108.0<2;1,0>:w   -128:w               {$6.src}
(~f1.0) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L9768:
        join (8|M0)                          L9784
L9784:
        add (8|M0)               r8.0<1>:f     r76.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:d   r13.0<1;1,0>:d    r5.4<0;1,0>:d
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@2}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w               {$6.src}
        add3 (8|M0)              r107.0<1>:d   acc2.0<1;0>:d     r8.0<1;0>:d       32767:w
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        shr (8|M0)               r106.0<1>:ud  r107.0<1;1,0>:ud  16:w               {I@2}
        add3 (8|M0)              r4.0<1>:d     r6.0<0;0>:d       r55.0<1;0>:d      2400:w
        and (8|M0)               r85.0<1>:d    r106.0<1;1,0>:d   32767:w               {I@2}
        or (8|M0)                r7.0<1>:d     r79.0<1;1,0>:d    5:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r85.0<1;1,0>:ud   0x3B00:uw              {I@2}
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
(f0.0)  sel (8|M0)               r12.0<1>:d    r4.0<1;1,0>:d     r7.0<1;1,0>:d    {I@3}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L10280                  L10280
L10024:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r85.0<1;1,0>:ud   0x40FF:uw
(f1.1)  goto (8|M0)                          L10216                  L10216
L10056:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r107.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r85.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$9.dst}
        goto (8|M0)                          L10216                  L10344
L10216:
        join (8|M0)                          L10280
L10232:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r107.0<1;1,0>:d   0:w
(~f1.0) sel (8|M0)               r5.0<1>:w     r106.0<2;1,0>:w   0:w
        goto (8|M0)                          L10280                  L10344
L10280:
        join (8|M0)                          L10344
L10296:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r85.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r106.0<2;1,0>:w   -128:w               {$8.src}
(~f0.1) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L10344:
        join (8|M0)                          L10360
L10360:
        add (8|M0)               r4.0<1>:f     r60.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r2.0<1>:d     r12.0<1;1,0>:d    1:w               {Compacted,$8.src}
        shr (8|M0)               r10.0<1>:ud   r4.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@2}
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        add3 (8|M0)              r105.0<1>:d   acc0.0<1;0>:d     r4.0<1;0>:d       32767:w
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        shr (8|M0)               r104.0<1>:ud  r105.0<1;1,0>:ud  16:w               {I@2}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$10} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        and (8|M0)               r84.0<1>:d    r104.0<1;1,0>:d   32767:w               {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r84.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f1.1)  goto (8|M0)                          L10792                  L10792
L10536:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r84.0<1;1,0>:ud   0x40FF:uw
(f1.0)  goto (8|M0)                          L10728                  L10728
L10568:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r105.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$10.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r84.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$11.dst}
        goto (8|M0)                          L10728                  L10856
L10728:
        join (8|M0)                          L10792
L10744:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r105.0<1;1,0>:d   0:w
(~f0.1) sel (8|M0)               r5.0<1>:w     r104.0<2;1,0>:w   0:w
        goto (8|M0)                          L10792                  L10856
L10792:
        join (8|M0)                          L10856
L10808:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r84.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r104.0<2;1,0>:w   -128:w               {$10.src}
(~f1.1) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L10856:
        join (8|M0)                          L10872
L10872:
        add (8|M0)               r8.0<1>:f     r59.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    r5.4<0;1,0>:d
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@2}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w               {$10.src}
        add3 (8|M0)              r103.0<1>:d   acc2.0<1;0>:d     r8.0<1;0>:d       32767:w
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        shr (8|M0)               r102.0<1>:ud  r103.0<1;1,0>:ud  16:w               {I@2}
        add3 (8|M0)              r4.0<1>:d     r6.0<0;0>:d       r55.0<1;0>:d      2880:w
        and (8|M0)               r83.0<1>:d    r102.0<1;1,0>:d   32767:w               {I@2}
        or (8|M0)                r7.0<1>:d     r79.0<1;1,0>:d    6:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r83.0<1;1,0>:ud   0x3B00:uw              {I@2}
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
(f0.0)  sel (8|M0)               r11.0<1>:d    r4.0<1;1,0>:d     r7.0<1;1,0>:d    {I@3}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L11368                  L11368
L11112:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r83.0<1;1,0>:ud   0x40FF:uw
(f0.1)  goto (8|M0)                          L11304                  L11304
L11144:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r103.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$12.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r83.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$13.dst}
        goto (8|M0)                          L11304                  L11432
L11304:
        join (8|M0)                          L11368
L11320:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r103.0<1;1,0>:d   0:w
(~f1.1) sel (8|M0)               r5.0<1>:w     r102.0<2;1,0>:w   0:w
        goto (8|M0)                          L11368                  L11432
L11368:
        join (8|M0)                          L11432
L11384:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r83.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r102.0<2;1,0>:w   -128:w               {$12.src}
(~f1.0) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L11432:
        join (8|M0)                          L11448
L11448:
        add (8|M0)               r4.0<1>:f     r58.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r2.0<1>:d     r11.0<1;1,0>:d    1:w               {Compacted,$12.src}
        shr (8|M0)               r10.0<1>:ud   r4.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@2}
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        add3 (8|M0)              r101.0<1>:d   acc0.0<1;0>:d     r4.0<1;0>:d       32767:w
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        shr (8|M0)               r100.0<1>:ud  r101.0<1;1,0>:ud  16:w               {I@2}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$14} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        and (8|M0)               r82.0<1>:d    r100.0<1;1,0>:d   32767:w               {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r82.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f0.1)  goto (8|M0)                          L11880                  L11880
L11624:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   0x40FF:uw
(f1.1)  goto (8|M0)                          L11816                  L11816
L11656:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r101.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r82.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$15.dst}
        goto (8|M0)                          L11816                  L11944
L11816:
        join (8|M0)                          L11880
L11832:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r101.0<1;1,0>:d   0:w
(~f1.0) sel (8|M0)               r5.0<1>:w     r100.0<2;1,0>:w   0:w
        goto (8|M0)                          L11880                  L11944
L11880:
        join (8|M0)                          L11944
L11896:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r82.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r100.0<2;1,0>:w   -128:w               {$14.src}
(~f0.1) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L11944:
        join (8|M0)                          L11960
L11960:
        add (8|M0)               r8.0<1>:f     r57.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:d   r11.0<1;1,0>:d    r5.4<0;1,0>:d
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
        add3 (8|M0)              r4.0<1>:d     r6.0<0;0>:d       r55.0<1;0>:d      3360:w
        and (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@2}
        or (8|M0)                r7.0<1>:d     r79.0<1;1,0>:d    7:w               {Compacted}
        add3 (8|M0)              r98.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       32767:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        shr (8|M0)               r97.0<1>:ud   r98.0<1;1,0>:ud   16:w               {I@2}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w               {$14.src}
        and (8|M0)               r81.0<1>:d    r97.0<1;1,0>:d    32767:w               {I@2}
(f0.0)  sel (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     r7.0<1;1,0>:d
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r81.0<1;1,0>:ud   0x3B00:uw              {I@2}
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L12456                  L12456
L12200:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r81.0<1;1,0>:ud   0x40FF:uw
(f1.1)  goto (8|M0)                          L12392                  L12392
L12232:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r98.0<1;1,0>:d    0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r81.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$1.dst}
        goto (8|M0)                          L12392                  L12520
L12392:
        join (8|M0)                          L12456
L12408:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r98.0<1;1,0>:d    0:w
(~f1.0) sel (8|M0)               r5.0<1>:w     r97.0<2;1,0>:w    0:w
        goto (8|M0)                          L12456                  L12520
L12456:
        join (8|M0)                          L12520
L12472:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r81.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r97.0<2;1,0>:w    -128:w               {$0.src}
(~f0.1) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L12520:
        join (8|M0)                          L12536
L12536:
        add (8|M0)               r4.0<1>:f     r56.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r2.0<1>:d     r9.0<1;1,0>:d     1:w               {Compacted,$0.src}
        shr (8|M0)               r10.0<1>:ud   r4.0<1;1,0>:ud    16:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@2}
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw
        add3 (8|M0)              r94.0<1>:d    acc0.0<1;0>:d     r4.0<1;0>:d       32767:w
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        shr (8|M0)               r93.0<1>:ud   r94.0<1;1,0>:ud   16:w               {I@2}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@2,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        and (8|M0)               r80.0<1>:d    r93.0<1;1,0>:d    32767:w               {I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r80.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f0.0)  goto (8|M0)                          L12968                  L12968
L12712:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r80.0<1;1,0>:ud   0x40FF:uw
(f1.1)  goto (8|M0)                          L12904                  L12904
L12744:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r94.0<1;1,0>:d    0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf                              {$2.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r80.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r4.0<2;1,0>:w                    {$3.dst}
        goto (8|M0)                          L12904                  L13032
L12904:
        join (8|M0)                          L12968
L12920:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r94.0<1;1,0>:d    0:w
(~f1.0) sel (8|M0)               r5.0<1>:w     r93.0<2;1,0>:w    0:w
        goto (8|M0)                          L12968                  L13032
L12968:
        join (8|M0)                          L13032
L12984:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r80.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r93.0<2;1,0>:w    -128:w               {$2.src}
(~f0.1) sel (8|M0)               r5.0<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
L13032:
        join (8|M0)                          L13048
L13048:
        add (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     r5.4<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w               {$2.src}
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:uw                   {I@5}
(W)     mov (8|M0)               r127.0<1>:f   r51.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r2.0<1>:d     r5.6<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L13168:
(W)     mov (16|M0)              null<1>:ud    0x1451AFF3:ud
(W)     mov (16|M0)              null<1>:ud    0x8FE4FB80:ud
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
