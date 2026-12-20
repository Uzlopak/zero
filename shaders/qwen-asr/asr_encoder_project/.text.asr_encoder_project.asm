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
(W)     mov (8|M0)               r57.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (1|M0)    (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     3:w               {A@1}
(W)     mov (1|M0)               r3.0<1>:hf    0x400:hf                              {$1.dst}
(W)     mul (1|M0)               r4.3<1>:d     r57.6<0;1,0>:d    448:w               {I@3}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.7<0;1,0>:d     1:w
(W&f1.0) sel (1|M0)              r60.1<1>:d    r3.0<0;1,0>:w     896:w               {F@1}
        mov (8|M0)               r125.0<1>:d   r1.0<1;1,0>:uw                   {$0.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r60.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r64.0<1>:d    r4.3<0;1,0>:d     r60.1<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r57.6<0;1,0>:d    r60.2<0;1,0>:uw
(W)     mach (1|M0)              r61.0<1>:d    r57.6<0;1,0>:d    r60.1<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r57.6<0;1,0>:d    r5.14<0;1,0>:uw
(W)     mach (1|M0)              r67.0<1>:d    r57.6<0;1,0>:d    r5.7<0;1,0>:d
(W)     mov (1|M0)               r60.2<1>:d    r2.0<0;1,0>:uw
(W)     add (1|M0)               r60.0<1>:d    r5.6<0;1,0>:d     r67.0<0;1,0>:d   {Compacted,I@2}
(f0.0)  goto (8|M0)                          L16008                  L16008
L568:
(W)     shl (1|M0)               r60.4<1>:d    r57.7<0;1,0>:d    3:w
(W)     shl (1|M0)               r3.0<1>:d     r57.1<0;1,0>:d    6:w               {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r60.2<0;1,0>:d    3:w               {I@5}
(W)     add (1|M0)               r5.0<1>:d     r5.7<0;1,0>:d     -1:w               {Compacted}
(W)     add (1|M0)               r64.4<1>:d    r60.4<0;1,0>:d    1:w               {I@4}
(W)     add (1|M0)               r64.5<1>:d    r60.4<0;1,0>:d    2:w
(W)     add (1|M0)               r61.1<1>:d    r60.4<0;1,0>:d    3:w
(W)     add (1|M0)               r60.7<1>:d    r60.4<0;1,0>:d    4:w
(W)     add (1|M0)               r60.6<1>:d    r60.4<0;1,0>:d    5:w
(W)     add (1|M0)               r60.5<1>:d    r60.4<0;1,0>:d    6:w
(W)     add (1|M0)               r60.3<1>:d    r60.4<0;1,0>:d    7:w
(W)     mov (1|M0)               r61.2<1>:d    0:w
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        add3 (8|M0)              r80.0<1>:d    r3.0<0;0>:d       r4.3<0;0>:d       r125.0<1>:d      {I@7}
(W)     sel (1|M0)    (lt)f0.0   r64.3<1>:ud   r60.4<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r64.2<1>:ud   r64.4<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r64.1<1>:ud   r64.5<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r61.7<1>:ud   r61.1<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r61.6<1>:ud   r60.7<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r61.5<1>:ud   r60.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r61.4<1>:ud   r60.5<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     sel (1|M0)    (lt)f0.0   r61.3<1>:ud   r60.3<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
L952:
(W)     mul (1|M0)               acc0.0<1>:d   r61.2<0;1,0>:d    r60.2<0;1,0>:uw  {I@7}
(W)     shl (1|M0)               r4.3<1>:d     r61.2<0;1,0>:d    2:w
(W)     mov (1|M0)               a0.2<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mach (1|M0)              r5.0<1>:d     r61.2<0;1,0>:d    r60.1<0;1,0>:d
(W)     or (1|M0)                r3.0<1>:d     r61.2<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r9.0<1>:ud    r4.3<0;0>:d       r64.3<0;0>:d      1792:w               {I@5}
(W)     mad (1|M0)               r10.0<1>:ud   r4.3<0;0>:d       r64.2<0;0>:d      1792:w
(W)     mad (1|M0)               r11.0<1>:ud   r4.3<0;0>:d       r64.1<0;0>:d      1792:w
        add3 (8|M0)              r8.0<1>:d     r5.0<0;0>:d       r80.0<1;0>:d      r64.0<0>:d       {I@6}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@6}
(W)     send.ugm (1|M0)          r13      r9      null:0  a0.2        0x2220D500           {ExBSO,A@5,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r15      r10     null:0  a0.2        0x2220D500           {ExBSO,A@4,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r17      r11     null:0  a0.2        0x2220D500           {ExBSO,A@3,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mach (1|M0)              r12.0<1>:d    r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted}
        send.ugm (8|M0)          r19      r8      null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              acc0.0<1>:d   r12.0<0;0>:d      r80.0<1;0>:d      r64.0<0>:d       {I@1}
(W)     or (1|M0)                r4.4<1>:d     r61.2<0;1,0>:d    2:w
        shl (8|M0)               r20.0<1>:d    acc0.0<1;1,0>:d   2:w
(W)     mul (1|M0)               acc0.0<1>:d   r4.4<0;1,0>:d     r60.2<0;1,0>:uw  {I@2}
        send.ugm (8|M0)          r21      r20     null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mach (1|M0)              r5.0<1>:d     r4.4<0;1,0>:d     r60.1<0;1,0>:d
(W)     or (1|M0)                r3.0<1>:d     r61.2<0;1,0>:d    3:w               {Compacted}
        add3 (8|M0)              r22.0<1>:d    r5.0<0;0>:d       r80.0<1;0>:d      r64.0<0>:d       {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@2}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mach (1|M0)              r9.0<1>:d     r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted,$4.src}
(W)     or (1|M0)                r7.1<1>:d     r61.2<0;1,0>:d    4:w               {$3.dst}
        sync.nop                             null                             {Compacted,$5.src}
        send.ugm (8|M0)          r10      r22     null:0  a0.0        0x22100500           {ExBSO,A@3,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r8.0<1>:d     r9.0<0;0>:d       r80.0<1;0>:d      r64.0<0>:d       {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r60.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mach (1|M0)              r12.0<1>:d    r7.1<0;1,0>:d     r60.1<0;1,0>:d
(W)     or (1|M0)                r4.4<1>:d     r61.2<0;1,0>:d    5:w
        sync.nop                             null                             {Compacted,$6.src}
        send.ugm (8|M0)          r11      r8      null:0  a0.0        0x22100500           {ExBSO,A@3,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r20.0<1>:d    r12.0<0;0>:d      r80.0<1;0>:d      r64.0<0>:d       {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r4.4<0;1,0>:d     r60.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r4.4<0;1,0>:d     r60.1<0;1,0>:d
(W)     or (1|M0)                r3.0<1>:d     r61.2<0;1,0>:d    6:w               {Compacted}
        send.ugm (8|M0)          r23      r20     null:0  a0.0        0x22100500           {ExBSO,A@3,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r9.0<1>:d     r5.0<0;0>:d       r80.0<1;0>:d      r64.0<0>:d       {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@2}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mach (1|M0)              r24.0<1>:d    r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r7.1<1>:d     r61.2<0;1,0>:d    7:w
        send.ugm (8|M0)          r22      r9      null:0  a0.0        0x22100500           {ExBSO,A@3,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r8.0<1>:d     r24.0<0;0>:d      r80.0<1;0>:d      r64.0<0>:d       {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r60.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mach (1|M0)              r12.0<1>:d    r7.1<0;1,0>:d     r60.1<0;1,0>:d
(W)     or (1|M0)                r4.4<1>:d     r61.2<0;1,0>:d    8:w
        send.ugm (8|M0)          r25      r8      null:0  a0.0        0x22100500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r20.0<1>:d    r12.0<0;0>:d      r80.0<1;0>:d      r64.0<0>:d       {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r4.4<0;1,0>:d     r60.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r4.4<0;1,0>:d     r60.1<0;1,0>:d
(W)     or (1|M0)                r3.0<1>:d     r61.2<0;1,0>:d    9:w               {Compacted}
        send.ugm (8|M0)          r26      r20     null:0  a0.0        0x22100500           {ExBSO,A@3,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r9.0<1>:d     r5.0<0;0>:d       r80.0<1;0>:d      r64.0<0>:d       {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@2}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mach (1|M0)              r24.0<1>:d    r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r7.1<1>:d     r61.2<0;1,0>:d    10:w
        send.ugm (8|M0)          r27      r9      null:0  a0.0        0x22100500           {ExBSO,A@3,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r8.0<1>:d     r24.0<0;0>:d      r80.0<1;0>:d      r64.0<0>:d       {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r60.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mach (1|M0)              r12.0<1>:d    r7.1<0;1,0>:d     r60.1<0;1,0>:d
(W)     or (1|M0)                r4.4<1>:d     r61.2<0;1,0>:d    11:w
        send.ugm (8|M0)          r28      r8      null:0  a0.0        0x22100500           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r20.0<1>:d    r12.0<0;0>:d      r80.0<1;0>:d      r64.0<0>:d       {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r4.4<0;1,0>:d     r60.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r4.4<0;1,0>:d     r60.1<0;1,0>:d
(W)     or (1|M0)                r3.0<1>:d     r61.2<0;1,0>:d    12:w               {Compacted}
        send.ugm (8|M0)          r9       r20     null:0  a0.0        0x22100500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r24.0<1>:d    r5.0<0;0>:d       r80.0<1;0>:d      r64.0<0>:d       {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@2}
(W)     mov (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f                   {Compacted,$4.dst}
(W)     mov (8|M0)               r31.0<1>:f    r15.0<1;1,0>:f                   {Compacted,$5.dst}
(W)     mov (8|M0)               r33.0<1>:f    r17.0<1;1,0>:f                   {Compacted,$6.dst}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mach (1|M0)              r12.0<1>:d    r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r4.7<1>:d     r61.2<0;1,0>:d    13:w
        send.ugm (8|M0)          r38      r24     null:0  a0.0        0x22100500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r42.0<1>:d    r19.0<1;1,0>:d    16:w               {Compacted,$7.dst}
(W)     shl (1|M0)               r36.0<1>:d    r29.0<0;1,0>:d    16:w               {Compacted,F@3}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r8.0<1>:d     r31.0<0;1,0>:d    16:w               {Compacted,F@2}
(W)     shl (1|M0)               r8.1<1>:d     r33.0<0;1,0>:d    16:w               {Compacted,F@1}
        add3 (8|M0)              r39.0<1>:d    r12.0<0;0>:d      r80.0<1;0>:d      r64.0<0>:d       {I@6}
(W)     mul (1|M0)               acc0.0<1>:d   r4.7<0;1,0>:d     r60.2<0;1,0>:uw  {I@6}
        and (8|M0)               r43.0<1>:d    r19.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r4.4<1>:d     r29.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.5<1>:d     r31.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.6<1>:d     r33.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc2.0<1>:f   r97.0<1;0>:f      r42.0<1;0>:f      r36.0<0>:f       {Compacted,A@7}
        mad (8|M0)               acc3.0<1>:f   r98.0<1;0>:f      r42.0<1;0>:f      r8.0<0>:f        {Compacted,I@7}
        sync.nop                             null                             {Compacted,$1.src}
        mad (8|M0)               r20.0<1>:f    r99.0<1;0>:f      r42.0<1;0>:f      r8.1<0>:f        {Compacted,I@7}
        shl (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    2:w               {Compacted,I@6}
(W)     mach (1|M0)              r8.0<1>:d     r4.7<0;1,0>:d     r60.1<0;1,0>:d   {F@2}
(W)     or (1|M0)                r7.1<1>:d     r61.2<0;1,0>:d    14:w
        send.ugm (8|M0)          r12      r39     null:0  a0.0        0x22100500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r46.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted,$8.dst}
(W)     shl (1|M0)               r5.0<1>:d     r29.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r31.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r33.1<0;1,0>:d    16:w
        mad (8|M0)               r40.0<1>:f    acc2.0<1;0>:f     r43.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r3.0<1>:f     acc3.0<1;0>:f     r43.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r19.0<1>:f    r20.0<1;0>:f      r43.0<1;0>:f      r4.6<0>:f        {Compacted,F@3}
        add3 (8|M0)              r20.0<1>:d    r8.0<0;0>:d       r80.0<1;0>:d      r64.0<0>:d       {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r60.2<0;1,0>:uw  {I@6}
        and (8|M0)               r47.0<1>:d    r21.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r8.2<1>:d     r31.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.3<1>:d     r33.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.1<1>:d     r29.1<0;1,0>:d    -65536:d
        mad (8|M0)               acc3.0<1>:f   r40.0<1;0>:f      r46.0<1;0>:f      r5.0<0>:f        {Compacted,A@7}
        mad (8|M0)               acc2.0<1>:f   r3.0<1;0>:f       r46.0<1;0>:f      r5.1<0>:f        {Compacted,I@7}
        mad (8|M0)               r35.0<1>:f    r19.0<1;0>:f      r46.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@6}
(W)     mach (1|M0)              r5.0<1>:d     r7.1<0;1,0>:d     r60.1<0;1,0>:d   {F@3}
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     r47.0<1;0>:f      r8.1<0>:f        {Compacted,A@1}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               r3.0<1>:f     r35.0<1;0>:f      r47.0<1;0>:f      r8.3<0>:f        {Compacted,F@3}
        send.ugm (8|M0)          r8       r20     null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              acc2.0<1>:d   r5.0<0;0>:d       r80.0<1;0>:d      r64.0<0>:d
        shl (8|M0)               r50.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,$9.dst}
        shl (8|M0)               r24.0<1>:d    acc2.0<1;1,0>:d   2:w               {$2.src}
(W)     shl (1|M0)               r4.4<1>:d     r29.2<0;1,0>:d    16:w
        send.ugm (8|M0)          r20      r24     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        and (8|M0)               r58.0<1>:d    r10.0<1;1,0>:d    -65536:d
(W)     shl (1|M0)               r4.5<1>:d     r31.2<0;1,0>:d    16:w
(W)     and (1|M0)               r5.1<1>:d     r29.2<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r4.4<0>:f        {Compacted,I@4}
(W)     shl (1|M0)               r41.0<1>:d    r29.3<0;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r51.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted,$10.dst}
(W)     shl (1|M0)               r4.6<1>:d     r33.2<0;1,0>:d    16:w
(W)     and (1|M0)               r5.2<1>:d     r31.2<0;1,0>:d    -65536:d
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r4.5<0>:f        {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r5.1<0>:f        {Compacted,I@5}
(W)     shl (1|M0)               r41.1<1>:d    r31.3<0;1,0>:d    16:w
(W)     and (1|M0)               r5.3<1>:d     r33.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.4<1>:d     r29.3<0;1,0>:d    -65536:d               {F@3}
        mad (8|M0)               acc2.0<1>:f   r3.0<1;0>:f       r50.0<1;0>:f      r4.6<0>:f        {Compacted,I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r5.2<0>:f        {Compacted,I@4}
        and (8|M0)               r19.0<1>:d    r11.0<1;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r41.0<0>:f       {Compacted}
(W)     or (1|M0)                r5.4<1>:d     r61.2<0;1,0>:d    15:w
(W)     shl (1|M0)               r48.0<1>:d    r29.4<0;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r54.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted,$11.dst}
(W)     shl (1|M0)               r40.0<1>:d    r33.3<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r4.5<1>:d     r31.3<0;1,0>:d    -65536:d               {F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r5.3<0>:f        {Compacted,I@7}
        mad (8|M0)               r39.0<1>:f    acc1.0<1;0>:f     r51.0<1;0>:f      r41.1<0>:f       {Compacted,$4.src}
        mad (8|M0)               r36.0<1>:f    acc0.0<1;0>:f     r19.0<1;0>:f      r4.4<0>:f        {Compacted,I@6}
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r60.2<0;1,0>:uw  {A@1}
        and (8|M0)               r55.0<1>:d    r23.0<1;1,0>:d    -65536:d
(W)     shl (1|M0)               r5.0<1>:d     r31.4<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r4.6<1>:d     r33.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.2<1>:d     r29.4<0;1,0>:d    -65536:d
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r40.0<0>:f       {Compacted,I@7}
        mad (8|M0)               acc3.0<1>:f   r39.0<1;0>:f      r19.0<1;0>:f      r4.5<0>:f        {Compacted,I@6}
(W)     mach (1|M0)              r44.0<1>:d    r5.4<0;1,0>:d     r60.1<0;1,0>:d
        mad (8|M0)               acc0.0<1>:f   r36.0<1;0>:f      r54.0<1;0>:f      r48.0<0>:f       {Compacted,A@1}
        shl (8|M0)               r59.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,$12.dst}
(W)     and (1|M0)               r24.0<1>:d    r31.4<0;1,0>:d    -65536:d               {$6.src}
(W)     shl (1|M0)               r5.1<1>:d     r33.4<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.4<1>:d     r29.5<0;1,0>:d    16:w
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r4.6<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r54.0<1;0>:f      r5.0<0>:f        {Compacted}
        add3 (8|M0)              r21.0<1>:d    r44.0<0;0>:d      r80.0<1;0>:d      r64.0<0>:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r55.0<1;0>:f      r5.2<0>:f        {Compacted}
(W)     and (1|M0)               r24.1<1>:d    r33.4<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r4.5<1>:d     r31.5<0;1,0>:d    16:w               {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r5.1<0>:f        {Compacted,I@5}
        and (8|M0)               r35.0<1>:d    r22.0<1;1,0>:d    -65536:d
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r55.0<1;0>:f      r24.0<0>:f       {Compacted}
(W)     and (1|M0)               r44.0<1>:d    r29.5<0;1,0>:d    -65536:d
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r4.4<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r39      r21     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     and (1|M0)               r44.1<1>:d    r31.5<0;1,0>:d    -65536:d
        shl (8|M0)               r62.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted,$13.dst}
(W)     shl (1|M0)               r4.6<1>:d     r33.5<0;1,0>:d    16:w               {F@6}
(W)     shl (1|M0)               r5.1<1>:d     r29.6<0;1,0>:d    16:w               {F@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r24.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r44.0<0>:f       {Compacted}
        and (8|M0)               r63.0<1>:d    r25.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r5.0<1>:d     r33.5<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r5.2<1>:d     r31.6<0;1,0>:d    16:w
(W)     and (1|M0)               r37.1<1>:d    r29.6<0;1,0>:d    -65536:d
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r4.6<0>:f        {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r44.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r5.1<0>:f        {Compacted,I@5}
        shl (8|M0)               r66.0<1>:d    r26.0<1;1,0>:d    16:w               {Compacted,$14.dst}
(W)     shl (1|M0)               r37.0<1>:d    r33.6<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r4.4<1>:d     r31.6<0;1,0>:d    -65536:d               {F@7}
(W)     shl (1|M0)               r4.6<1>:d     r29.7<0;1,0>:d    16:w               {F@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r5.0<0>:f        {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r5.2<0>:f        {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r37.1<0>:f       {Compacted,I@5}
(W)     mov (8|M0)               r30.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
        and (8|M0)               r74.0<1>:d    r26.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r4.5<1>:d     r33.6<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r41.0<1>:d    r31.7<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r5.0<1>:d     r29.7<0;1,0>:d    -65536:d               {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r37.0<0>:f       {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r4.4<0>:f        {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r4.6<0>:f        {Compacted,I@5}
(W)     mov (8|M0)               r32.0<1>:f    r16.0<1;1,0>:f                   {Compacted}
(W)     and (1|M0)               r5.1<1>:d     r31.7<0;1,0>:d    -65536:d
        sync.nop                             null                             {Compacted,$15.dst}
        shl (8|M0)               r14.0<1>:d    r27.0<1;1,0>:d    16:w               {Compacted,F@5}
(W)     shl (1|M0)               r25.0<1>:d    r30.0<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r4.5<0>:f        {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r41.0<0>:f       {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r5.0<0>:f        {Compacted,I@4}
        and (8|M0)               r15.0<1>:d    r27.0<1;1,0>:d    -65536:d
(W)     shl (1|M0)               r21.0<1>:d    r33.7<0;1,0>:d    16:w               {Compacted,$7.src}
(W)     and (1|M0)               r4.6<1>:d     r30.0<0;1,0>:d    -65536:d               {F@5}
(W)     shl (1|M0)               r4.4<1>:d     r32.0<0;1,0>:d    16:w               {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r5.1<0>:f        {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r25.0<0>:f       {Compacted,A@5}
(W)     mov (8|M0)               r34.0<1>:f    r18.0<1;1,0>:f                   {Compacted}
(W)     and (1|M0)               r5.2<1>:d     r33.7<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r13.2<1>:d    r30.1<0;1,0>:d    16:w
(W)     and (1|M0)               r13.0<1>:d    r32.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r21.0<0>:f       {Compacted,I@6}
        sync.nop                             null                             {Compacted,$0.dst}
        shl (8|M0)               r18.0<1>:d    r28.0<1;1,0>:d    16:w               {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r4.4<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r4.6<0>:f        {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r32.1<0;1,0>:d    16:w               {Compacted}
        and (8|M0)               r27.0<1>:d    r28.0<1;1,0>:d    -65536:d
(W)     shl (1|M0)               r4.5<1>:d     r34.0<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r13.0<0>:f       {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r13.2<0>:f       {Compacted,I@4}
(W)     and (1|M0)               r5.2<1>:d     r30.1<0;1,0>:d    -65536:d               {F@3}
        shl (8|M0)               r75.0<1>:d    r9.0<1;1,0>:d     16:w               {Compacted,$1.dst}
(W)     and (1|M0)               r13.1<1>:d    r34.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r24.0<1>:d    r32.1<0;1,0>:d    -65536:d
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r4.5<0>:f        {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r5.2<0>:f        {Compacted,I@4}
(W)     shl (1|M0)               r4.5<1>:d     r30.2<0;1,0>:d    16:w               {F@3}
(W)     shl (1|M0)               r5.1<1>:d     r34.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r4.6<1>:d     r32.2<0;1,0>:d    16:w
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r13.1<0>:f       {Compacted,I@5}
        and (8|M0)               r22.0<1>:d    r9.0<1;1,0>:d     -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r4.5<0>:f        {Compacted,I@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r24.0<0>:f       {Compacted}
(W)     and (1|M0)               r13.1<1>:d    r30.2<0;1,0>:d    -65536:d               {F@3}
        shl (8|M0)               r78.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted,$2.dst}
(W)     and (1|M0)               r4.4<1>:d     r34.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r13.2<1>:d    r32.2<0;1,0>:d    -65536:d
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r5.1<0>:f        {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r75.0<1;0>:f      r4.6<0>:f        {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r13.1<0>:f       {Compacted,A@4}
(W)     shl (1|M0)               r5.1<1>:d     r30.3<0;1,0>:d    16:w               {F@3}
        and (8|M0)               r79.0<1>:d    r38.0<1;1,0>:d    -65536:d
(W)     shl (1|M0)               r13.0<1>:d    r34.2<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r32.3<0;1,0>:d    16:w
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r4.4<0>:f        {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r5.1<0>:f        {Compacted,I@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:f      r13.2<0>:f       {Compacted}
(W)     and (1|M0)               r4.4<1>:d     r30.3<0;1,0>:d    -65536:d               {F@3}
(W)     and (1|M0)               r5.0<1>:d     r34.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.5<1>:d     r32.3<0;1,0>:d    -65536:d
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r75.0<1;0>:f      r13.0<0>:f       {Compacted,I@5}
        shl (8|M0)               r26.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r5.2<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:f      r4.4<0>:f        {Compacted,I@4}
(W)     shl (1|M0)               r13.0<1>:d    r30.4<0;1,0>:d    16:w               {Compacted,F@3}
(W)     and (1|M0)               r25.0<1>:d    r30.4<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r24.0<1>:d    r34.3<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r13.1<1>:d    r32.4<0;1,0>:d    16:w
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r5.0<0>:f        {Compacted,I@7}
        and (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r13.0<0>:f       {Compacted,A@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r79.0<1;0>:f      r4.5<0>:f        {Compacted}
        shl (8|M0)               r86.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted,$5.dst}
(W)     shl (1|M0)               r5.1<1>:d     r30.5<0;1,0>:d    16:w
(W)     and (1|M0)               r5.0<1>:d     r32.4<0;1,0>:d    -65536:d               {F@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r24.0<0>:f       {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r13.1<0>:f       {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r25.0<0>:f       {Compacted,I@4}
(W)     and (1|M0)               r4.6<1>:d     r34.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.4<1>:d     r30.5<0;1,0>:d    -65536:d
        and (8|M0)               r11.0<1>:d    r8.0<1;1,0>:d     -65536:d
(W)     shl (1|M0)               r24.0<1>:d    r32.5<0;1,0>:d    16:w               {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r5.0<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r5.1<0>:f        {Compacted}
(W)     shl (1|M0)               r13.0<1>:d    r30.6<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r4.5<1>:d     r32.5<0;1,0>:d    -65536:d
        shl (8|M0)               r23.0<1>:d    r20.0<1;1,0>:d    16:w               {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r79.0<1;0>:f      r4.6<0>:f        {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r4.4<0>:f        {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r24.0<0>:f       {Compacted,I@4}
        and (8|M0)               r82.0<1>:d    r20.0<1;1,0>:d    -65536:d
(W)     shl (1|M0)               r13.1<1>:d    r32.6<0;1,0>:d    16:w               {F@7}
(W)     and (1|M0)               r36.0<1>:d    r30.6<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r13.0<0>:f       {Compacted,I@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r4.5<0>:f        {Compacted}
(W)     mad (1|M0)               r13.0<1>:ud   r4.3<0;0>:d       r61.7<0;0>:d      1792:w               {F@2}
(W)     and (1|M0)               r5.0<1>:d     r32.6<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r36.0<0>:f       {Compacted,A@3}
(W)     send.ugm (1|M0)          r24      r13     null:0  a0.2        0x2220D500           {ExBSO,A@2,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:f      r13.1<0>:f       {Compacted}
(W)     mad (1|M0)               r16.0<1>:ud   r4.3<0;0>:d       r61.6<0;0>:d      1792:w
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r5.0<0>:f        {Compacted,I@2}
(W)     send.ugm (1|M0)          r36      r16     null:0  a0.2        0x2220D500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
(W)     mad (1|M0)               r20.0<1>:ud   r4.3<0;0>:d       r61.5<0;0>:d      1792:w
        shl (8|M0)               r83.0<1>:d    r39.0<1;1,0>:d    16:w               {Compacted,$7.dst}
(W)     send.ugm (1|M0)          r40      r20     null:0  a0.2        0x2220D500           {ExBSO,A@2,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
(W)     shl (1|M0)               r5.1<1>:d     r30.7<0;1,0>:d    16:w
(W)     shl (1|M0)               r9.0<1>:d     r32.7<0;1,0>:d    16:w               {Compacted}
        and (8|M0)               r87.0<1>:d    r39.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r4.4<1>:d     r30.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.5<1>:d     r32.7<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r5.1<0>:f        {Compacted,A@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:f      r9.0<0>:f        {Compacted,I@4}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r61.2<0;1,0>:ud   0x1B0:uw
        mad (8|M0)               r97.0<1>:f    acc0.0<1;0>:f     r87.0<1;0>:f      r4.4<0>:f        {Compacted,A@3}
        mad (8|M0)               r98.0<1>:f    acc2.0<1;0>:f     r87.0<1;0>:f      r4.5<0>:f        {Compacted,I@2}
(W)     mov (8|M0)               r29.0<1>:f    r24.0<1;1,0>:f                   {Compacted,$8.dst}
(W)     mov (8|M0)               r30.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r29.0<0;1,0>:d    16:w               {Compacted,F@2}
(W)     and (1|M0)               r4.5<1>:d     r29.0<0;1,0>:d    -65536:d
(W)     mov (8|M0)               r38.0<1>:f    r36.0<1;1,0>:f                   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   r100.0<1;0>:f     r42.0<1;0>:f      r5.0<0>:f        {Compacted,I@2}
(W)     shl (1|M0)               r5.1<1>:d     r38.0<0;1,0>:d    16:w               {Compacted,F@2}
(W)     shl (1|M0)               r12.1<1>:d    r29.1<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r4.6<1>:d     r38.0<0;1,0>:d    -65536:d
(W)     mov (8|M0)               r8.0<1>:f     r40.0<1;1,0>:f                   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r4.5<0>:f        {Compacted,I@4}
        mad (8|M0)               acc2.0<1>:f   r85.0<1;0>:f      r42.0<1;0>:f      r5.1<0>:f        {Compacted,I@3}
(W)     and (1|M0)               r13.1<1>:d    r29.1<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r12.2<1>:d    r38.1<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.4<1>:d     r8.0<0;1,0>:d     16:w               {Compacted,F@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r12.1<0>:f       {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r4.6<0>:f        {Compacted,I@4}
(W)     shl (1|M0)               r5.2<1>:d     r29.2<0;1,0>:d    16:w
(W)     and (1|M0)               r5.0<1>:d     r38.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.0<1>:d    r8.0<0;1,0>:d     -65536:d
        mad (8|M0)               acc3.0<1>:f   r84.0<1;0>:f      r42.0<1;0>:f      r4.4<0>:f        {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r12.2<0>:f       {Compacted}
(W)     shl (1|M0)               r13.0<1>:d    r8.1<0;1,0>:d     16:w               {Compacted}
(W)     and (1|M0)               r4.6<1>:d     r29.2<0;1,0>:d    -65536:d               {F@4}
(W)     shl (1|M0)               r4.4<1>:d     r38.2<0;1,0>:d    16:w               {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r43.0<1;0>:f      r12.0<0>:f       {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r5.2<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r5.0<0>:f        {Compacted}
(W)     and (1|M0)               r5.1<1>:d     r8.1<0;1,0>:d     -65536:d
(W)     and (1|M0)               r17.0<1>:d    r38.2<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r17.2<1>:d    r29.3<0;1,0>:d    16:w
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r13.0<0>:f       {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r4.4<0>:f        {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r4.6<0>:f        {Compacted}
(W)     shl (1|M0)               r4.5<1>:d     r8.2<0;1,0>:d     16:w
(W)     shl (1|M0)               r32.0<1>:d    r38.3<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r5.0<1>:d     r29.3<0;1,0>:d    -65536:d               {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r47.0<1;0>:f      r5.1<0>:f        {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r17.0<0>:f       {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r17.2<0>:f       {Compacted,I@4}
(W)     and (1|M0)               r17.1<1>:d    r8.2<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r4.4<1>:d     r29.4<0;1,0>:d    16:w               {F@5}
(W)     and (1|M0)               r5.1<1>:d     r38.3<0;1,0>:d    -65536:d               {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r50.0<1;0>:f      r4.5<0>:f        {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r32.0<0>:f       {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r5.0<0>:f        {Compacted,I@4}
(W)     shl (1|M0)               r32.1<1>:d    r8.3<0;1,0>:d     16:w
(W)     and (1|M0)               r17.0<1>:d    r29.4<0;1,0>:d    -65536:d               {F@5}
(W)     shl (1|M0)               r4.5<1>:d     r38.4<0;1,0>:d    16:w               {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r58.0<1;0>:f      r17.1<0>:f       {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r5.1<0>:f        {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r4.4<0>:f        {Compacted}
(W)     and (1|M0)               r5.2<1>:d     r8.3<0;1,0>:d     -65536:d
(W)     and (1|M0)               r17.1<1>:d    r38.4<0;1,0>:d    -65536:d               {F@3}
(W)     shl (1|M0)               r20.0<1>:d    r29.5<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r32.1<0>:f       {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r54.0<1;0>:f      r4.5<0>:f        {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r55.0<1;0>:f      r17.0<0>:f       {Compacted}
(W)     shl (1|M0)               r4.6<1>:d     r8.4<0;1,0>:d     16:w
(W)     shl (1|M0)               r20.1<1>:d    r38.5<0;1,0>:d    16:w
(W)     and (1|M0)               r5.1<1>:d     r29.5<0;1,0>:d    -65536:d               {F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r19.0<1;0>:f      r5.2<0>:f        {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r55.0<1;0>:f      r17.1<0>:f       {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r20.0<0>:f       {Compacted,I@4}
(W)     and (1|M0)               r17.2<1>:d    r8.4<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r4.5<1>:d     r29.6<0;1,0>:d    16:w               {F@5}
(W)     and (1|M0)               r5.2<1>:d     r38.5<0;1,0>:d    -65536:d               {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r54.0<1;0>:f      r4.6<0>:f        {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r20.1<0>:f       {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r5.1<0>:f        {Compacted,I@4}
(W)     shl (1|M0)               r5.0<1>:d     r8.5<0;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r4.6<1>:d     r38.6<0;1,0>:d    16:w               {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r55.0<1;0>:f      r17.2<0>:f       {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r5.2<0>:f        {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r4.5<0>:f        {Compacted}
(W)     and (1|M0)               r32.1<1>:d    r29.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.4<1>:d     r8.5<0;1,0>:d     -65536:d
(W)     and (1|M0)               r21.0<1>:d    r38.6<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r21.2<1>:d    r29.7<0;1,0>:d    16:w
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r5.0<0>:f        {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r4.6<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r32.1<0>:f       {Compacted,I@4}
(W)     shl (1|M0)               r32.0<1>:d    r8.6<0;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r38.7<0;1,0>:d    16:w               {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r35.0<1;0>:f      r4.4<0>:f        {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r21.0<0>:f       {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r21.2<0>:f       {Compacted,I@3}
(W)     and (1|M0)               r4.4<1>:d     r29.7<0;1,0>:d    -65536:d               {F@3}
(W)     mov (8|M0)               r39.0<1>:f    r37.0<1;1,0>:f                   {Compacted}
(W)     and (1|M0)               r4.5<1>:d     r38.7<0;1,0>:d    -65536:d
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r32.0<0>:f       {Compacted,I@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r5.0<0>:f        {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r4.4<0>:f        {Compacted,I@2}
(W)     shl (1|M0)               r32.0<1>:d    r30.0<0;1,0>:d    16:w               {Compacted,F@3}
(W)     and (1|M0)               r21.1<1>:d    r8.6<0;1,0>:d     -65536:d
(W)     and (1|M0)               r16.0<1>:d    r30.0<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r32.1<1>:d    r39.0<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r4.5<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r32.0<0>:f       {Compacted,I@4}
(W)     shl (1|M0)               r25.0<1>:d    r30.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r8.7<0;1,0>:d     16:w
(W)     and (1|M0)               r16.1<1>:d    r39.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r63.0<1;0>:f      r21.1<0>:f       {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r16.0<0>:f       {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r32.1<0>:f       {Compacted,I@4}
(W)     shl (1|M0)               r5.0<1>:d     r39.1<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r5.1<0>:f        {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r25.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r16.1<0>:f       {Compacted,I@2}
(W)     and (1|M0)               r5.1<1>:d     r30.1<0;1,0>:d    -65536:d               {F@3}
(W)     and (1|M0)               r4.4<1>:d     r39.1<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r4.5<1>:d     r30.2<0;1,0>:d    16:w
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r5.0<0>:f        {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r5.1<0>:f        {Compacted,I@3}
(W)     shl (1|M0)               r32.0<1>:d    r39.2<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r32.1<1>:d    r30.2<0;1,0>:d    -65536:d
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r4.4<0>:f        {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r4.5<0>:f        {Compacted,I@3}
(W)     shl (1|M0)               r12.0<1>:d    r30.3<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r21.0<1>:d    r39.2<0;1,0>:d    -65536:d
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r75.0<1;0>:f      r32.0<0>:f       {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r32.1<0>:f       {Compacted,I@3}
(W)     shl (1|M0)               r12.1<1>:d    r39.3<0;1,0>:d    16:w
(W)     and (1|M0)               r5.0<1>:d     r30.3<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:f      r21.0<0>:f       {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r12.0<0>:f       {Compacted}
(W)     and (1|M0)               r5.1<1>:d     r39.3<0;1,0>:d    -65536:d               {F@7}
(W)     shl (1|M0)               r4.5<1>:d     r30.4<0;1,0>:d    16:w               {F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r12.1<0>:f       {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:f      r5.0<0>:f        {Compacted,I@3}
(W)     shl (1|M0)               r4.6<1>:d     r39.4<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.4<1>:d     r34.4<0;1,0>:d    16:w
(W)     and (1|M0)               r16.1<1>:d    r30.4<0;1,0>:d    -65536:d
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r79.0<1;0>:f      r5.1<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r4.5<0>:f        {Compacted,I@4}
(W)     shl (1|M0)               r12.2<1>:d    r30.5<0;1,0>:d    16:w
(W)     and (1|M0)               r16.0<1>:d    r34.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.0<1>:d    r39.4<0;1,0>:d    -65536:d               {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r4.4<0>:f        {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r4.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r16.1<0>:f       {Compacted,I@4}
(W)     and (1|M0)               r5.2<1>:d     r30.5<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r12.1<1>:d    r34.5<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r5.0<1>:d     r39.5<0;1,0>:d    16:w               {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r16.0<0>:f       {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r12.0<0>:f       {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r12.2<0>:f       {Compacted}
(W)     and (1|M0)               r5.1<1>:d     r34.5<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r4.4<1>:d     r39.5<0;1,0>:d    -65536:d               {F@6}
(W)     shl (1|M0)               r4.6<1>:d     r30.6<0;1,0>:d    16:w               {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r12.1<0>:f       {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r5.0<0>:f        {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r5.2<0>:f        {Compacted}
(W)     shl (1|M0)               r4.5<1>:d     r34.6<0;1,0>:d    16:w
(W)     shl (1|M0)               r21.0<1>:d    r39.6<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r12.0<1>:d    r30.6<0;1,0>:d    -65536:d               {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r5.1<0>:f        {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r4.4<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r4.6<0>:f        {Compacted,I@4}
(W)     and (1|M0)               r21.1<1>:d    r34.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.1<1>:d    r39.6<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r23.0<1;0>:f      r4.5<0>:f        {Compacted,I@5}
(W)     mad (1|M0)               r20.0<1>:ud   r4.3<0;0>:d       r61.3<0;0>:d      1792:w
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:f      r21.0<0>:f       {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r12.0<0>:f       {Compacted,I@4}
(W)     mad (1|M0)               r3.0<1>:ud    r4.3<0;0>:d       r61.4<0;0>:d      1792:w
(W)     mov (8|M0)               r9.0<1>:f     r41.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r40      r20     null:0  a0.2        0x2220D500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r82.0<1;0>:f      r21.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r12.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r24      r3      null:0  a0.2        0x2220D500           {ExBSO,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
(W)     shl (1|M0)               r12.2<1>:d    r34.7<0;1,0>:d    16:w
(W)     shl (1|M0)               r5.0<1>:d     r30.7<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r39.7<0;1,0>:d    16:w
(W)     and (1|M0)               r5.2<1>:d     r34.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.4<1>:d     r30.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.5<1>:d     r39.7<0;1,0>:d    -65536:d
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r83.0<1;0>:f      r12.2<0>:f       {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r5.0<0>:f        {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:f      r5.1<0>:f        {Compacted,I@4}
        mad (8|M0)               r99.0<1>:f    acc1.0<1;0>:f     r87.0<1;0>:f      r5.2<0>:f        {Compacted,I@3}
        mad (8|M0)               r100.0<1>:f   acc0.0<1;0>:f     r87.0<1;0>:f      r4.4<0>:f        {Compacted,I@2}
        mad (8|M0)               r85.0<1>:f    acc2.0<1;0>:f     r87.0<1;0>:f      r4.5<0>:f        {Compacted,I@1}
(W)     shl (1|M0)               r4.5<1>:d     r9.0<0;1,0>:d     16:w               {Compacted,F@1}
(W)     mov (8|M0)               r44.0<1>:f    r40.0<1;1,0>:f                   {Compacted,$11.dst}
(W)     mov (8|M0)               r45.0<1>:f    r41.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r12.1<1>:d    r44.0<0;1,0>:d    16:w               {Compacted,F@2}
(W)     mov (8|M0)               r33.0<1>:f    r24.0<1;1,0>:f                   {Compacted,$12.dst}
(W)     and (1|M0)               r5.1<1>:d     r44.0<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r12.0<1>:d    r33.0<0;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   r65.0<1;0>:f      r42.0<1;0>:f      r12.1<0>:f       {Compacted,I@3}
(W)     and (1|M0)               r5.0<1>:d     r33.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc1.0<1>:f   r81.0<1;0>:f      r42.0<1;0>:f      r12.0<0>:f       {Compacted,I@2}
(W)     shl (1|M0)               r4.4<1>:d     r44.1<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.3<1>:d     r33.1<0;1,0>:d    16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r5.0<0>:f        {Compacted,I@3}
(W)     and (1|M0)               r13.1<1>:d    r44.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r13.0<1>:d    r33.1<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r4.4<0>:f        {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r4.3<0>:f        {Compacted,I@3}
(W)     shl (1|M0)               r32.1<1>:d    r44.2<0;1,0>:d    16:w
(W)     shl (1|M0)               r32.0<1>:d    r33.2<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r13.1<0>:f       {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r13.0<0>:f       {Compacted,I@3}
(W)     and (1|M0)               r36.0<1>:d    r33.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.0<1>:d     r44.2<0;1,0>:d    -65536:d               {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r32.1<0>:f       {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r32.0<0>:f       {Compacted,I@3}
(W)     shl (1|M0)               r5.1<1>:d     r33.3<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.3<1>:d     r44.3<0;1,0>:d    16:w               {Compacted,F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r5.0<0>:f        {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r36.0<0>:f       {Compacted}
(W)     and (1|M0)               r4.4<1>:d     r33.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r20.0<1>:d    r44.3<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r4.3<0>:f        {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r5.1<0>:f        {Compacted}
(W)     shl (1|M0)               r20.1<1>:d    r33.4<0;1,0>:d    16:w
(W)     shl (1|M0)               r32.0<1>:d    r44.4<0;1,0>:d    16:w               {Compacted,F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r20.0<0>:f       {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r4.4<0>:f        {Compacted}
(W)     and (1|M0)               r21.0<1>:d    r33.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r21.1<1>:d    r44.4<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r32.0<0>:f       {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r20.1<0>:f       {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r33.5<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r5.1<1>:d     r44.5<0;1,0>:d    16:w               {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r55.0<1;0>:f      r21.1<0>:f       {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r21.0<0>:f       {Compacted}
(W)     and (1|M0)               r4.3<1>:d     r33.5<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.4<1>:d     r44.5<0;1,0>:d    -65536:d               {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r5.1<0>:f        {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r5.0<0>:f        {Compacted}
(W)     shl (1|M0)               r20.0<1>:d    r33.6<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r20.1<1>:d    r44.6<0;1,0>:d    16:w               {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r4.4<0>:f        {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r4.3<0>:f        {Compacted}
(W)     and (1|M0)               r29.0<1>:d    r33.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r21.0<1>:d    r44.6<0;1,0>:d    -65536:d               {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r20.1<0>:f       {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r20.0<0>:f       {Compacted}
(W)     shl (1|M0)               r21.1<1>:d    r33.7<0;1,0>:d    16:w
(W)     shl (1|M0)               r5.0<1>:d     r44.7<0;1,0>:d    16:w               {Compacted,F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r21.0<0>:f       {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r29.0<0>:f       {Compacted}
(W)     mov (8|M0)               r34.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
(W)     and (1|M0)               r5.1<1>:d     r8.7<0;1,0>:d     -65536:d
(W)     and (1|M0)               r4.4<1>:d     r44.7<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r4.3<1>:d     r33.7<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r5.0<0>:f        {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r21.1<0>:f       {Compacted}
(W)     shl (1|M0)               r12.1<1>:d    r45.0<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r12.0<1>:d    r34.0<0;1,0>:d    16:w               {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r74.0<1;0>:f      r5.1<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r4.4<0>:f        {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r4.3<0>:f        {Compacted,I@3}
(W)     and (1|M0)               r12.2<1>:d    r9.0<0;1,0>:d     -65536:d
(W)     and (1|M0)               r25.1<1>:d    r45.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r25.0<1>:d    r34.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r12.1<0>:f       {Compacted,I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r12.0<0>:f       {Compacted,I@4}
(W)     shl (1|M0)               r5.2<1>:d     r45.1<0;1,0>:d    16:w
(W)     shl (1|M0)               r5.0<1>:d     r9.1<0;1,0>:d     16:w               {Compacted,F@7}
(W)     shl (1|M0)               r5.1<1>:d     r34.1<0;1,0>:d    16:w               {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r12.2<0>:f       {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r25.1<0>:f       {Compacted,I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r25.0<0>:f       {Compacted,I@4}
(W)     and (1|M0)               r4.4<1>:d     r34.1<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r4.3<1>:d     r9.1<0;1,0>:d     -65536:d               {F@7}
(W)     and (1|M0)               r4.5<1>:d     r45.1<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r5.0<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r5.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r5.1<0>:f        {Compacted,I@4}
(W)     shl (1|M0)               r12.1<1>:d    r34.2<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r12.0<1>:d    r9.2<0;1,0>:d     16:w               {Compacted,F@7}
(W)     shl (1|M0)               r12.2<1>:d    r45.2<0;1,0>:d    16:w               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r4.3<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r4.5<0>:f        {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r4.4<0>:f        {Compacted}
(W)     and (1|M0)               r24.0<1>:d    r9.2<0;1,0>:d     -65536:d
(W)     and (1|M0)               r24.1<1>:d    r34.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.0<1>:d     r45.2<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r75.0<1;0>:f      r12.0<0>:f       {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r12.2<0>:f       {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r75.0<1;0>:f      r12.1<0>:f       {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r34.3<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r5.1<1>:d     r9.3<0;1,0>:d     16:w               {F@7}
(W)     shl (1|M0)               r4.3<1>:d     r45.3<0;1,0>:d    16:w               {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:f      r24.0<0>:f       {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r5.0<0>:f        {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r24.1<0>:f       {Compacted}
(W)     and (1|M0)               r4.5<1>:d     r34.3<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r4.4<1>:d     r9.3<0;1,0>:d     -65536:d               {F@7}
(W)     and (1|M0)               r12.0<1>:d    r45.3<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r5.1<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r4.3<0>:f        {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r5.2<0>:f        {Compacted}
(W)     shl (1|M0)               r16.0<1>:d    r45.4<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r12.2<1>:d    r34.4<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r12.1<1>:d    r9.4<0;1,0>:d     16:w               {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r79.0<1;0>:f      r4.4<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:f      r12.0<0>:f       {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r79.0<1;0>:f      r4.5<0>:f        {Compacted}
(W)     and (1|M0)               r16.1<1>:d    r9.4<0;1,0>:d     -65536:d
(W)     and (1|M0)               r5.0<1>:d     r34.4<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.1<1>:d     r45.4<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r12.1<0>:f       {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r16.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r12.2<0>:f       {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r34.5<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r5.2<1>:d     r9.5<0;1,0>:d     16:w               {F@7}
(W)     shl (1|M0)               r4.4<1>:d     r45.5<0;1,0>:d    16:w               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r16.1<0>:f       {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r5.1<0>:f        {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r5.0<0>:f        {Compacted}
(W)     and (1|M0)               r12.0<1>:d    r34.5<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r4.5<1>:d     r9.5<0;1,0>:d     -65536:d               {F@7}
(W)     and (1|M0)               r12.1<1>:d    r45.5<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r5.2<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r4.4<0>:f        {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r4.3<0>:f        {Compacted}
(W)     shl (1|M0)               r16.0<1>:d    r34.6<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r12.2<1>:d    r9.6<0;1,0>:d     16:w               {F@7}
(W)     shl (1|M0)               r16.1<1>:d    r45.6<0;1,0>:d    16:w               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r4.5<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r12.1<0>:f       {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r12.0<0>:f       {Compacted}
(W)     and (1|M0)               r5.1<1>:d     r34.6<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.0<1>:d     r9.6<0;1,0>:d     -65536:d               {F@7}
(W)     and (1|M0)               r5.2<1>:d     r45.6<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:f      r12.2<0>:f       {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r16.1<0>:f       {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r23.0<1;0>:f      r16.0<0>:f       {Compacted}
(W)     shl (1|M0)               r4.4<1>:d     r34.7<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r4.3<1>:d     r9.7<0;1,0>:d     16:w               {F@7}
(W)     shl (1|M0)               r4.5<1>:d     r45.7<0;1,0>:d    16:w               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r5.0<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r5.2<0>:f        {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r82.0<1;0>:f      r5.1<0>:f        {Compacted}
(W)     and (1|M0)               r12.1<1>:d    r34.7<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r12.0<1>:d    r9.7<0;1,0>:d     -65536:d               {F@7}
(W)     and (1|M0)               r12.2<1>:d    r45.7<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:f      r4.3<0>:f        {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r4.5<0>:f        {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r83.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r84.0<1>:f    acc2.0<1;0>:f     r87.0<1;0>:f      r12.0<0>:f       {Compacted,I@2}
        mad (8|M0)               r81.0<1>:f    acc1.0<1;0>:f     r87.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    acc0.0<1;0>:f     r87.0<1;0>:f      r12.2<0>:f       {Compacted,I@1}
(~f1.0) goto (8|M0)                          L8912                  L8912
L8880:
(W)     add (1|M0)               r61.2<1>:d    r61.2<0;1,0>:d    16:w
(W)     jmpi                                 L952
L8912:
        join (8|M0)                          L16008
L8928:
        add (8|M0)               acc0.0<1>:d   r61.0<0;1,0>:d    r80.0<1;1,0>:d   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   1:w
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r60.4<0;1,0>:ud   r5.7<0;1,0>:ud
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r6.1<0;1,0>:d    {Compacted,I@2}
(W)     add3 (1|M0)              r4.3<1>:d     r5.6<0;0>:d       r67.0<0;0>:d      r60.4<0>:d
        send.ugm (8|M0)          r8       r3      null:0  a0.0        0x22100B00           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r6.0<0;1,0>:d     1:w
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     2:w
        mov (8|M0)               r96.0<1>:d    r8.0<2;1,0>:uw                   {$13.dst}
        shl (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted,I@1}
(~f1.1) goto (8|M0)                          L9912                  L9912
L9104:
        add (8|M0)               r8.0<1>:f     r97.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r60.2<0;1,0>:uw
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mach (1|M0)              r3.0<1>:d     r4.3<0;1,0>:d     r60.1<0;1,0>:d
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@2}
        add (8|M0)               r23.0<1>:d    r3.0<0;1,0>:d     r80.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r118.0<1>:d   acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.1)  goto (8|M0)                          L9640                  L9640
L9208:
        shr (8|M0)               r18.0<1>:ud   r118.0<1;1,0>:ud  16:w               {I@2}
        mov (8|M0)               r13.0<1>:w    r18.0<2;1,0>:w                   {I@1}
(~f0.0) goto (8|M0)                          L9640                  L9832
L9256:
        and (8|M0)               r117.0<1>:d   r18.0<1;1,0>:d    32767:w
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r117.0<1;1,0>:ud  0x3B00:uw              {I@1}
(f1.0)  goto (8|M0)                          L9560                  L9560
L9304:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r117.0<1;1,0>:ud  0x40FF:uw
(f1.1)  goto (8|M0)                          L9496                  L9496
L9336:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r118.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r117.0<1;1,0>:d   acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r13.0<1>:w    r10.0<2;1,0>:w                   {$14.dst}
        goto (8|M0)                          L9496                  L9832
L9496:
        join (8|M0)                          L9560
L9512:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r118.0<1;1,0>:d   0:w
(f1.0)  mov (8|M0)               r13.0<1>:hf   0.0:hf                              {I@4}
        goto (8|M0)                          L9560                  L9832
L9560:
        join (8|M0)                          L9640
L9576:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r117.0<1;1,0>:ud  0x100:uw
        add (8|M0)               r3.0<1>:w     r13.0<1;1,0>:w    -128:w               {F@1}
(~f1.1) sel (8|M0)               r13.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
        goto (8|M0)                          L9640                  L9832
L9640:
        join (8|M0)                          L9832
L9656:
        shl (8|M0)               r8.0<1>:d     r23.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r118.0<1;1,0>:d   -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$15.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r13.0<1>:w    r11.0<2;1,0>:w                   {I@1}
L9832:
        join (8|M0)                          L9912
L9848:
        shl (8|M0)               r3.0<1>:d     r23.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r13.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L9912:
        join (8|M0)                          L16008
L9928:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r64.4<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.0) goto (8|M0)                          L10768                  L10768
L9960:
        add (8|M0)               r8.0<1>:f     r98.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,$0.src}
(W)     add3 (1|M0)              r3.0<1>:d     r60.0<0;0>:d      r60.4<0;0>:d      1:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r22.0<1>:d    r5.0<0;1,0>:d     r80.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r116.0<1>:d   acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.1)  goto (8|M0)                          L10496                  L10496
L10064:
        shr (8|M0)               r16.0<1>:ud   r116.0<1;1,0>:ud  16:w               {I@2}
        mov (8|M0)               r13.0<1>:w    r16.0<2;1,0>:w                   {I@1}
(~f0.0) goto (8|M0)                          L10496                  L10688
L10112:
        and (8|M0)               r115.0<1>:d   r16.0<1;1,0>:d    32767:w
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r115.0<1;1,0>:ud  0x3B00:uw              {I@1}
(f1.1)  goto (8|M0)                          L10416                  L10416
L10160:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r115.0<1;1,0>:ud  0x40FF:uw
(f1.0)  goto (8|M0)                          L10352                  L10352
L10192:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r116.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r115.0<1;1,0>:d   acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r13.0<1>:w    r10.0<2;1,0>:w                   {$1.dst}
        goto (8|M0)                          L10352                  L10688
L10352:
        join (8|M0)                          L10416
L10368:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r116.0<1;1,0>:d   0:w
(f1.1)  mov (8|M0)               r13.0<1>:hf   0.0:hf                              {I@4}
        goto (8|M0)                          L10416                  L10688
L10416:
        join (8|M0)                          L10496
L10432:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r115.0<1;1,0>:ud  0x100:uw
        add (8|M0)               r3.0<1>:w     r13.0<1;1,0>:w    -128:w               {F@1}
(~f1.0) sel (8|M0)               r13.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
        goto (8|M0)                          L10496                  L10688
L10496:
        join (8|M0)                          L10688
L10512:
        shl (8|M0)               r8.0<1>:d     r22.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r116.0<1;1,0>:d   -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$2.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r13.0<1>:w    r11.0<2;1,0>:w                   {I@1}
L10688:
        join (8|M0)                          L10768
L10704:
        shl (8|M0)               r3.0<1>:d     r22.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r13.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L10768:
        join (8|M0)                          L16008
L10784:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r64.5<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.1) goto (8|M0)                          L11632                  L11632
L10816:
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r8.0<1>:f     r99.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,$0.src}
(W)     add3 (1|M0)              r3.0<1>:d     r60.0<0;0>:d      r60.4<0;0>:d      2:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r21.0<1>:d    r5.0<0;1,0>:d     r80.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r114.0<1>:d   acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.1)  goto (8|M0)                          L11360                  L11360
L10928:
        shr (8|M0)               r3.0<1>:ud    r114.0<1;1,0>:ud  16:w               {I@2}
        mov (8|M0)               r13.0<1>:w    r3.0<2;1,0>:w                    {I@1}
(~f0.0) goto (8|M0)                          L11360                  L11552
L10976:
        and (8|M0)               r113.0<1>:d   r3.0<1;1,0>:d     32767:w
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r113.0<1;1,0>:ud  0x3B00:uw              {I@1}
(f1.0)  goto (8|M0)                          L11280                  L11280
L11024:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r113.0<1;1,0>:ud  0x40FF:uw
(f1.1)  goto (8|M0)                          L11216                  L11216
L11056:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r114.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r113.0<1;1,0>:d   acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r13.0<1>:w    r10.0<2;1,0>:w                   {$5.dst}
        goto (8|M0)                          L11216                  L11552
L11216:
        join (8|M0)                          L11280
L11232:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r114.0<1;1,0>:d   0:w
(f1.0)  mov (8|M0)               r13.0<1>:hf   0.0:hf                              {I@4}
        goto (8|M0)                          L11280                  L11552
L11280:
        join (8|M0)                          L11360
L11296:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r113.0<1;1,0>:ud  0x100:uw
        add (8|M0)               r3.0<1>:w     r13.0<1;1,0>:w    -128:w               {F@1}
(~f1.1) sel (8|M0)               r13.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
        goto (8|M0)                          L11360                  L11552
L11360:
        join (8|M0)                          L11552
L11376:
        shl (8|M0)               r8.0<1>:d     r21.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r114.0<1;1,0>:d   -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$6.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r13.0<1>:w    r11.0<2;1,0>:w                   {I@1}
L11552:
        join (8|M0)                          L11632
L11568:
        shl (8|M0)               r3.0<1>:d     r21.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r13.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L11632:
        join (8|M0)                          L16008
L11648:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r61.1<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.0) goto (8|M0)                          L12504                  L12504
L11680:
        sync.allrd                           ($4,$7)
        add (8|M0)               r8.0<1>:f     r100.0<1;1,0>:f   r96.0<1;1,0>:f   {Compacted,$0.src}
(W)     add3 (1|M0)              r3.0<1>:d     r60.0<0;0>:d      r60.4<0;0>:d      3:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r20.0<1>:d    r5.0<0;1,0>:d     r80.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r112.0<1>:d   acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.1)  goto (8|M0)                          L12232                  L12232
L11800:
        shr (8|M0)               r127.0<1>:ud  r112.0<1;1,0>:ud  16:w               {I@2}
        mov (8|M0)               r13.0<1>:w    r127.0<2;1,0>:w                  {I@1}
(~f0.0) goto (8|M0)                          L12232                  L12424
L11848:
        and (8|M0)               r111.0<1>:d   r127.0<1;1,0>:d   32767:w
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r111.0<1;1,0>:ud  0x3B00:uw              {I@1}
(f1.1)  goto (8|M0)                          L12152                  L12152
L11896:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r111.0<1;1,0>:ud  0x40FF:uw
(f1.0)  goto (8|M0)                          L12088                  L12088
L11928:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r112.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r111.0<1;1,0>:d   acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r13.0<1>:w    r10.0<2;1,0>:w                   {$8.dst}
        goto (8|M0)                          L12088                  L12424
L12088:
        join (8|M0)                          L12152
L12104:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r112.0<1;1,0>:d   0:w
(f1.1)  mov (8|M0)               r13.0<1>:hf   0.0:hf                              {I@4}
        goto (8|M0)                          L12152                  L12424
L12152:
        join (8|M0)                          L12232
L12168:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r111.0<1;1,0>:ud  0x100:uw
        add (8|M0)               r3.0<1>:w     r13.0<1;1,0>:w    -128:w               {F@1}
(~f1.0) sel (8|M0)               r13.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
        goto (8|M0)                          L12232                  L12424
L12232:
        join (8|M0)                          L12424
L12248:
        shl (8|M0)               r8.0<1>:d     r20.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r112.0<1;1,0>:d   -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$9.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r13.0<1>:w    r11.0<2;1,0>:w                   {I@1}
L12424:
        join (8|M0)                          L12504
L12440:
        shl (8|M0)               r3.0<1>:d     r20.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r13.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L12504:
        join (8|M0)                          L16008
L12520:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r60.7<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.1) goto (8|M0)                          L13376                  L13376
L12552:
        sync.allrd                           ($4,$7,$10)
        add (8|M0)               r8.0<1>:f     r85.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,$0.src}
(W)     add3 (1|M0)              r3.0<1>:d     r60.0<0;0>:d      r60.4<0;0>:d      4:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r19.0<1>:d    r5.0<0;1,0>:d     r80.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r110.0<1>:d   acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.1)  goto (8|M0)                          L13104                  L13104
L12672:
        shr (8|M0)               r126.0<1>:ud  r110.0<1;1,0>:ud  16:w               {I@2}
        mov (8|M0)               r13.0<1>:w    r126.0<2;1,0>:w                  {I@1}
(~f0.0) goto (8|M0)                          L13104                  L13296
L12720:
        and (8|M0)               r109.0<1>:d   r126.0<1;1,0>:d   32767:w
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r109.0<1;1,0>:ud  0x3B00:uw              {I@1}
(f1.0)  goto (8|M0)                          L13024                  L13024
L12768:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r109.0<1;1,0>:ud  0x40FF:uw
(f1.1)  goto (8|M0)                          L12960                  L12960
L12800:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r110.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r109.0<1;1,0>:d   acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r13.0<1>:w    r10.0<2;1,0>:w                   {$11.dst}
        goto (8|M0)                          L12960                  L13296
L12960:
        join (8|M0)                          L13024
L12976:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r110.0<1;1,0>:d   0:w
(f1.0)  mov (8|M0)               r13.0<1>:hf   0.0:hf                              {I@4}
        goto (8|M0)                          L13024                  L13296
L13024:
        join (8|M0)                          L13104
L13040:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r109.0<1;1,0>:ud  0x100:uw
        add (8|M0)               r3.0<1>:w     r13.0<1;1,0>:w    -128:w               {F@1}
(~f1.1) sel (8|M0)               r13.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
        goto (8|M0)                          L13104                  L13296
L13104:
        join (8|M0)                          L13296
L13120:
        shl (8|M0)               r8.0<1>:d     r19.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r110.0<1;1,0>:d   -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$12.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r13.0<1>:w    r11.0<2;1,0>:w                   {I@1}
L13296:
        join (8|M0)                          L13376
L13312:
        shl (8|M0)               r3.0<1>:d     r19.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r13.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L13376:
        join (8|M0)                          L16008
L13392:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r60.6<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.0) goto (8|M0)                          L14248                  L14248
L13424:
        sync.allrd                           ($4,$7,$10,$13)
        add (8|M0)               r8.0<1>:f     r84.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,$0.src}
(W)     add3 (1|M0)              r3.0<1>:d     r60.0<0;0>:d      r60.4<0;0>:d      5:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r17.0<1>:d    r5.0<0;1,0>:d     r80.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r108.0<1>:d   acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.1)  goto (8|M0)                          L13976                  L13976
L13544:
        shr (8|M0)               r123.0<1>:ud  r108.0<1;1,0>:ud  16:w               {I@2}
        mov (8|M0)               r13.0<1>:w    r123.0<2;1,0>:w                  {I@1}
(~f0.0) goto (8|M0)                          L13976                  L14168
L13592:
        and (8|M0)               r107.0<1>:d   r123.0<1;1,0>:d   32767:w
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x3B00:uw              {I@1}
(f1.1)  goto (8|M0)                          L13896                  L13896
L13640:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x40FF:uw
(f1.0)  goto (8|M0)                          L13832                  L13832
L13672:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r108.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r107.0<1;1,0>:d   acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r13.0<1>:w    r10.0<2;1,0>:w                   {$14.dst}
        goto (8|M0)                          L13832                  L14168
L13832:
        join (8|M0)                          L13896
L13848:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r108.0<1;1,0>:d   0:w
(f1.1)  mov (8|M0)               r13.0<1>:hf   0.0:hf                              {I@4}
        goto (8|M0)                          L13896                  L14168
L13896:
        join (8|M0)                          L13976
L13912:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x100:uw
        add (8|M0)               r3.0<1>:w     r13.0<1;1,0>:w    -128:w               {F@1}
(~f1.0) sel (8|M0)               r13.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
        goto (8|M0)                          L13976                  L14168
L13976:
        join (8|M0)                          L14168
L13992:
        shl (8|M0)               r8.0<1>:d     r17.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r108.0<1;1,0>:d   -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$15.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r13.0<1>:w    r11.0<2;1,0>:w                   {I@1}
L14168:
        join (8|M0)                          L14248
L14184:
        shl (8|M0)               r3.0<1>:d     r17.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r13.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L14248:
        join (8|M0)                          L16008
L14264:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r60.5<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.1) goto (8|M0)                          L15120                  L15120
L14296:
        sync.allrd                           ($1,$4,$7,$10,$13)
        add (8|M0)               r8.0<1>:f     r81.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,$0.src}
(W)     add3 (1|M0)              r3.0<1>:d     r60.0<0;0>:d      r60.4<0;0>:d      6:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r15.0<1>:d    r5.0<0;1,0>:d     r80.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r106.0<1>:d   acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.1)  goto (8|M0)                          L14848                  L14848
L14416:
        shr (8|M0)               r122.0<1>:ud  r106.0<1;1,0>:ud  16:w               {I@2}
        mov (8|M0)               r13.0<1>:w    r122.0<2;1,0>:w                  {I@1}
(~f0.0) goto (8|M0)                          L14848                  L15040
L14464:
        and (8|M0)               r105.0<1>:d   r122.0<1;1,0>:d   32767:w
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r105.0<1;1,0>:ud  0x3B00:uw              {I@1}
(f1.0)  goto (8|M0)                          L14768                  L14768
L14512:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r105.0<1;1,0>:ud  0x40FF:uw
(f1.1)  goto (8|M0)                          L14704                  L14704
L14544:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r106.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r105.0<1;1,0>:d   acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r13.0<1>:w    r10.0<2;1,0>:w                   {$2.dst}
        goto (8|M0)                          L14704                  L15040
L14704:
        join (8|M0)                          L14768
L14720:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r106.0<1;1,0>:d   0:w
(f1.0)  mov (8|M0)               r13.0<1>:hf   0.0:hf                              {I@4}
        goto (8|M0)                          L14768                  L15040
L14768:
        join (8|M0)                          L14848
L14784:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r105.0<1;1,0>:ud  0x100:uw
        add (8|M0)               r3.0<1>:w     r13.0<1;1,0>:w    -128:w               {F@1}
(~f1.1) sel (8|M0)               r13.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
        goto (8|M0)                          L14848                  L15040
L14848:
        join (8|M0)                          L15040
L14864:
        shl (8|M0)               r8.0<1>:d     r15.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r106.0<1;1,0>:d   -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$5.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r13.0<1>:w    r11.0<2;1,0>:w                   {I@1}
L15040:
        join (8|M0)                          L15120
L15056:
        shl (8|M0)               r3.0<1>:d     r15.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r13.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L15120:
        join (8|M0)                          L16008
L15136:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r60.3<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.0) goto (8|M0)                          L16008                  L19328
L15168:
        sync.allrd                           ($1,$4,$6,$7,$10,$13)
        add (8|M0)               r8.0<1>:f     r65.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,$0.src}
(W)     add3 (1|M0)              r3.0<1>:d     r60.0<0;0>:d      r60.4<0;0>:d      7:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r124.0<1>:d   r5.0<0;1,0>:d     r80.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r104.0<1>:d   acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.1)  goto (8|M0)                          L15720                  L15720
L15288:
        shr (8|M0)               r121.0<1>:ud  r104.0<1;1,0>:ud  16:w               {I@2}
        mov (8|M0)               r5.0<1>:w     r121.0<2;1,0>:w                  {I@1}
(~f0.0) goto (8|M0)                          L15720                  L15912
L15336:
        and (8|M0)               r103.0<1>:d   r121.0<1;1,0>:d   32767:w
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r103.0<1;1,0>:ud  0x3B00:uw              {I@1}
(f0.0)  goto (8|M0)                          L15640                  L15640
L15384:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r103.0<1;1,0>:ud  0x40FF:uw
(f1.1)  goto (8|M0)                          L15576                  L15576
L15416:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r104.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r103.0<1;1,0>:d   acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r10.0<2;1,0>:w                   {$8.dst}
        goto (8|M0)                          L15576                  L15912
L15576:
        join (8|M0)                          L15640
L15592:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r104.0<1;1,0>:d   0:w
(f1.0)  mov (8|M0)               r5.0<1>:hf    0.0:hf                              {I@4}
        goto (8|M0)                          L15640                  L15912
L15640:
        join (8|M0)                          L15720
L15656:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r103.0<1;1,0>:ud  0x100:uw
        add (8|M0)               r3.0<1>:w     r5.0<1;1,0>:w     -128:w               {F@1}
(~f0.1) sel (8|M0)               r5.0<1>:w     r3.0<1;1,0>:w     0:w               {I@1}
        goto (8|M0)                          L15720                  L15912
L15720:
        join (8|M0)                          L15912
L15736:
        shl (8|M0)               r8.0<1>:d     r124.0<1;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r104.0<1;1,0>:d   -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$9.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r5.0<1>:w     r11.0<2;1,0>:w                   {I@1}
L15912:
        join (8|M0)                          L16008
L15928:
        shl (8|M0)               r3.0<1>:d     r124.0<1;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r5.0<1;1,0>:uw                   {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        goto (8|M0)                          L16008                  L19328
L16008:
        join (8|M0)                          L19328
L16024:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r2.0<1;1,0>:uw    0x70:uw
        sync.allrd                           ($1,$4,$6,$7,$10,$11,$13)
(W)     shl (1|M0)               r3.0<1>:d     r57.1<0;1,0>:d    3:w               {Compacted,$0.src}
        add3 (8|M0)              r87.0<1>:d    r3.0<0;0>:d       r125.0<1;0>:d     r4.0<0>:d        {I@1}
(f0.0)  goto (8|M0)                          L16208                  L16208
L16096:
        mov (8|M0)               r95.0<1>:ud   0x0:ud
        mov (8|M0)               r94.0<1>:ud   0x0:ud
        mov (8|M0)               r93.0<1>:ud   0x0:ud
        mov (8|M0)               r92.0<1>:ud   0x0:ud
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L16208                  L17072
L16208:
        join (8|M0)                          L17072
L16224:
(W)     shl (1|M0)               r7.1<1>:d     r60.2<0;1,0>:d    2:w               {$3.dst}
        mov (8|M0)               r88.0<1>:ud   0x0:ud                              {F@1}
        mov (8|M0)               r89.0<1>:ud   0x0:ud
        mov (8|M0)               r90.0<1>:ud   0x0:ud
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
L16328:
(W)     or (1|M0)                r3.0<1>:d     r7.1<0;1,0>:d     1:w               {Compacted,I@4}
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r60.2<0;1,0>:uw
(W)     or (1|M0)                r3.1<1>:d     r7.1<0;1,0>:d     2:w               {Compacted}
(W)     or (1|M0)                r3.2<1>:d     r7.1<0;1,0>:d     3:w
(W)     mach (1|M0)              r5.0<1>:d     r7.1<0;1,0>:d     r60.1<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r60.2<0;1,0>:uw  {Compacted,I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mach (1|M0)              r8.0<1>:d     r3.0<0;1,0>:d     r60.1<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r60.2<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r9.0<1>:d     r3.1<0;1,0>:d     r60.1<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r3.2<0;1,0>:d     r60.2<0;1,0>:uw  {I@7}
(W)     shl (1|M0)               r10.0<1>:ud   r7.1<0;1,0>:d     2:w
(W)     mach (1|M0)              r12.0<1>:d    r3.2<0;1,0>:d     r60.1<0;1,0>:d
(W)     send.ugm (1|M0)          r16      r10     null:0  a0.0        0x2210B500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
        add3 (8|M0)              acc0.0<1>:d   r5.0<0;0>:d       r87.0<1;0>:d      r64.0<0>:d
        add3 (8|M0)              acc2.0<1>:d   r8.0<0;0>:d       r87.0<1;0>:d      r64.0<0>:d
        add3 (8|M0)              r14.0<1>:d    r9.0<0;0>:d       r87.0<1;0>:d      r64.0<0>:d
        add3 (8|M0)              r15.0<1>:d    r12.0<0;0>:d      r87.0<1;0>:d      r64.0<0>:d       {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   2:w
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   2:w
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r3       r11     null:0  a0.0        0x22100500           {ExBSO,A@4,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r17      r13     null:0  a0.0        0x22100500           {ExBSO,A@3,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r8       r14     null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r9       r15     null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.1<0;1,0>:ud    0x1A0:uw
(W)     mov (4|M0)               r4.3<1>:d     r16.0<1;1,0>:d                   {$12.dst}
(W)     shl (1|M0)               r4.7<1>:d     r4.3<0;1,0>:d     16:w               {I@1}
(W)     and (1|M0)               r5.0<1>:d     r4.3<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r5.1<1>:d     r4.4<0;1,0>:d     16:w
(W)     and (1|M0)               r5.2<1>:d     r4.4<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r5.3<1>:d     r4.5<0;1,0>:d     16:w
(W)     and (1|M0)               r5.4<1>:d     r4.5<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r5.5<1>:d     r4.6<0;1,0>:d     16:w
(W)     and (1|M0)               r12.0<1>:d    r4.6<0;1,0>:d     -65536:d
        shl (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     16:w               {Compacted,$13.dst}
        and (8|M0)               r18.0<1>:d    r3.0<1;1,0>:d     -65536:d
        shl (8|M0)               r19.0<1>:d    r17.0<1;1,0>:d    16:w               {Compacted,$14.dst}
        and (8|M0)               r11.0<1>:d    r17.0<1;1,0>:d    -65536:d
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted,$15.dst}
        and (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     -65536:d               {$0.src}
        shl (8|M0)               r22.0<1>:d    r9.0<1;1,0>:d     16:w               {Compacted,$0.dst}
        and (8|M0)               r3.0<1>:d     r9.0<1;1,0>:d     -65536:d
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      r10.0<1;0>:f      r4.7<0>:f        {Compacted,A@1}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      r18.0<1;0>:f      r5.0<0>:f        {Compacted,I@7}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r19.0<1;0>:f      r5.1<0>:f        {Compacted,I@6}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r11.0<1;0>:f      r5.2<0>:f        {Compacted,I@5}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r14.0<1;0>:f      r5.3<0>:f        {Compacted,I@4}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r15.0<1;0>:f      r5.4<0>:f        {Compacted,I@3}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r22.0<1;0>:f      r5.5<0>:f        {Compacted,I@2}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r3.0<1;0>:f       r12.0<0>:f       {Compacted,I@1}
(~f0.1) goto (8|M0)                          L17072                  L17072
L17048:
(W)     add (1|M0)               r7.1<1>:d     r7.1<0;1,0>:d     32:w               {Compacted}
(W)     jmpi                                 L16328
L17072:
        join (8|M0)                          L19328
L17088:
(W)     shl (1|M0)               r4.3<1>:d     r60.2<0;1,0>:d    8:w
        shl (8|M0)               r86.0<1>:d    r125.0<1;1,0>:d   2:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r4.3<0;1,0>:d     r86.0<1;1,0>:d   {Compacted,A@1}
        add3 (8|M0)              r8.0<1>:d     r4.3<0;0>:d       r86.0<1;0>:d      32:w
        send.slm (8|M0)          null     r3      r95:1   0x0            0x02000504           {A@2,$1} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r9.0<1>:d     r4.3<0;0>:d       r86.0<1;0>:d      64:w
        add3 (8|M0)              r10.0<1>:d    r4.3<0;0>:d       r86.0<1;0>:d      96:w
        add3 (8|M0)              r11.0<1>:d    r4.3<0;0>:d       r86.0<1;0>:d      128:w
        add3 (8|M0)              r12.0<1>:d    r4.3<0;0>:d       r86.0<1;0>:d      160:w
        add3 (8|M0)              r13.0<1>:d    r4.3<0;0>:d       r86.0<1;0>:d      192:w
        add3 (8|M0)              r3.0<1>:d     r4.3<0;0>:d       r86.0<1;0>:d      224:w               {$1.src}
        send.slm (8|M0)          null     r8      r94:1   0x0            0x02000504           {A@7,$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r93:1   0x0            0x02000504           {A@6,$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r10     r92:1   0x0            0x02000504           {A@5,$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r91:1   0x0            0x02000504           {A@4,$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r12     r90:1   0x0            0x02000504           {A@3,$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r13     r89:1   0x0            0x02000504           {A@2,$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r88:1   0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.slm (1|M0)          r8       r57     null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r14.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r14.10<1>:ub  r57.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     shl (1|M0)               r5.0<1>:d     r60.2<0;1,0>:d    5:w               {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r9.0<1>:d     r5.0<0;1,0>:d     r86.0<1;1,0>:d   {Compacted,I@1}
        add3 (8|M0)              r10.0<1>:d    r5.0<0;0>:d       r86.0<1;0>:d      256:w               {$5.src}
        add3 (8|M0)              r11.0<1>:d    r5.0<0;0>:d       r86.0<1;0>:d      512:w               {$6.src}
        add3 (8|M0)              r12.0<1>:d    r5.0<0;0>:d       r86.0<1;0>:d      768:w               {$7.src}
        add3 (8|M0)              r13.0<1>:d    r5.0<0;0>:d       r86.0<1;0>:d      1024:w               {$8.src}
        add3 (8|M0)              r15.0<1>:d    r5.0<0;0>:d       r86.0<1;0>:d      1280:w
        add3 (8|M0)              r3.0<1>:d     r5.0<0;0>:d       r86.0<1;0>:d      1536:w               {$9.src}
        add3 (8|M0)              r8.0<1>:d     r5.0<0;0>:d       r86.0<1;0>:d      1792:w
        send.slm (8|M0)          r16      r9      null:0  0x0            0x02100500           {A@7,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r10     null:0  0x0            0x02100500           {A@7,$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$11.src}
        send.slm (8|M0)          r14      r11     null:0  0x0            0x02100500           {A@6,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r18      r12     null:0  0x0            0x02100500           {A@5,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r19      r13     null:0  0x0            0x02100500           {A@4,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r20      r15     null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r3      null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r8      null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
(W)     send.slm (1|M0)          r10      r57     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r11.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r11.10<1>:ub  r57.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r10.0<1;1,0>:ud                  {$5.dst}
(W)     send.gtwy (1|M0)         null     r11     null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        add (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r9      r19:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r3       r57     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r8.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r8.10<1>:ub   r57.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r8      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (eq)f1.1   null<1>:w     r2.0<1;1,0>:w     0:w
(~f1.1) goto (8|M0)                          L19328                  L19328
L18064:
        add (8|M0)               acc0.0<1>:d   r61.0<0;1,0>:d    r87.0<1;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r9.0<1>:d     r86.0<1;1,0>:d    32:w               {Compacted,$7.src}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r6.1<0;1,0>:d    {Compacted,I@2}
        add (8|M0)               r10.0<1>:d    r86.0<1;1,0>:d    64:w               {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r8       r3      null:0  a0.0        0x22100B00           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        add (8|M0)               r11.0<1>:d    r86.0<1;1,0>:d    96:w               {Compacted,$6.src}
        add (8|M0)               r12.0<1>:d    r86.0<1;1,0>:d    128:w               {Compacted}
        add (8|M0)               r13.0<1>:d    r86.0<1;1,0>:d    160:w               {Compacted}
        add (8|M0)               r14.0<1>:d    r86.0<1;1,0>:d    192:w               {Compacted}
        add (8|M0)               r15.0<1>:d    r86.0<1;1,0>:d    224:w               {Compacted}
        send.slm (8|M0)          r16      r86     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r9      null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r18      r10     null:0  0x0            0x02100500           {A@6,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r19      r11     null:0  0x0            0x02100500           {A@5,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r20      r12     null:0  0x0            0x02100500           {A@4,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.src}
        send.slm (8|M0)          r3       r13     null:0  0x0            0x02100500           {A@3,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r14     null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r15     null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     1:w
(W)     mul (1|M0)               acc0.0<1>:d   r60.0<0;1,0>:d    r60.2<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r60.0<0;1,0>:d    r60.1<0;1,0>:d   {Compacted}
        sync.allwr                           ($11,$15)
        add (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
        add (8|M0)               r120.0<1>:d   r5.0<0;1,0>:d     r87.0<1;1,0>:d   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        sync.nop                             null                             {Compacted,$10.dst}
        mov (8|M0)               acc2.0<1>:d   r8.0<2;1,0>:uw                   {A@2}
        shl (8|M0)               r9.0<1>:d     acc2.0<1;1,0>:d   16:w
        add (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,I@1}
        shr (8|M0)               r10.0<1>:ud   r20.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r102.0<1>:d   acc0.0<1;0>:d     r20.0<1;0>:d      32767:w
(f0.0)  goto (8|M0)                          L19048                  L19048
L18600:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     2:w
        shr (8|M0)               r119.0<1>:ud  r102.0<1;1,0>:ud  16:w               {I@3}
        mov (8|M0)               r2.0<1>:w     r119.0<2;1,0>:w                  {I@1}
(~f1.0) goto (8|M0)                          L19048                  L19240
L18664:
        and (8|M0)               r101.0<1>:d   r119.0<1;1,0>:d   32767:w
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r101.0<1;1,0>:ud  0x3B00:uw              {I@1}
(f0.1)  goto (8|M0)                          L18968                  L18968
L18712:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r101.0<1;1,0>:ud  0x40FF:uw
(f0.0)  goto (8|M0)                          L18904                  L18904
L18744:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r102.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r101.0<1;1,0>:d   acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r2.0<1>:w     r10.0<2;1,0>:w                   {$4.dst}
        goto (8|M0)                          L18904                  L19240
L18904:
        join (8|M0)                          L18968
L18920:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r102.0<1;1,0>:d   0:w
(f1.1)  mov (8|M0)               r2.0<1>:hf    0.0:hf                              {I@4}
        goto (8|M0)                          L18968                  L19240
L18968:
        join (8|M0)                          L19048
L18984:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r101.0<1;1,0>:ud  0x100:uw
        add (8|M0)               r3.0<1>:w     r2.0<1;1,0>:w     -128:w               {F@1}
(~f1.0) sel (8|M0)               r2.0<1>:w     r3.0<1;1,0>:w     0:w               {I@1}
        goto (8|M0)                          L19048                  L19240
L19048:
        join (8|M0)                          L19240
L19064:
        shl (8|M0)               r8.0<1>:d     r120.0<1;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$5.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r2.0<1>:w     r11.0<2;1,0>:w                   {I@1}
L19240:
        join (8|M0)                          L19328
L19256:
        shl (8|M0)               r3.0<1>:d     r120.0<1;1,0>:d   1:w               {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:uw                   {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L19328:
        join (8|M0)                          L19344
L19344:
(W)     mov (8|M0)               r127.0<1>:f   r57.0<1;1,0>:f                   {Compacted,$3.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L19368:
(W)     mov (16|M0)              null<1>:ud    0xF9E6964A:ud
(W)     mov (16|M0)              null<1>:ud    0x23B57B1:ud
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
