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
(W)     mov (8|M0)               r73.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     0:w               {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.7<0;1,0>:d     1:w
(W)     mov (1|M0)               r3.0<1>:hf    0xE00:hf                              {$1.dst}
(W)     mov (1|M0)               r4.6<1>:hf    2.670288e-05:hf
        mov (8|M0)               r54.0<1>:d    r1.0<1;1,0>:uw                   {$0.dst}
(W)     mov (1|M0)               r75.0<1>:d    r2.0<0;1,0>:uw
(W&f0.0) sel (1|M0)              r75.1<1>:d    r3.0<0;1,0>:w     896:w               {F@2}
(W&f0.0) sel (1|M0)              r75.2<1>:d    r4.6<0;1,0>:w     1792:w               {F@1}
(f1.0)  goto (8|M0)                          L16232                  L16232
L480:
(W)     shl (1|M0)               r75.4<1>:d    r73.7<0;1,0>:d    3:w               {I@7}
(W)     add (1|M0)               r5.0<1>:d     r5.7<0;1,0>:d     -1:w               {Compacted}
(W)     add (1|M0)               r83.2<1>:d    r75.4<0;1,0>:d    1:w               {I@2}
(W)     add (1|M0)               r83.1<1>:d    r75.4<0;1,0>:d    2:w
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r75.4<0;1,0>:ud   r5.0<0;1,0>:ud   {I@3}
(W)     shl (1|M0)               r3.0<1>:d     r73.1<0;1,0>:d    6:w               {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r75.0<0;1,0>:d    3:w               {Compacted}
(W)     add (1|M0)               r83.0<1>:d    r75.4<0;1,0>:d    3:w               {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     sel (1|M0)    (lt)f0.0   r7.1<1>:ud    r83.2<0;1,0>:ud   r5.0<0;1,0>:ud   {I@6}
(W)     add (1|M0)               r75.7<1>:d    r75.4<0;1,0>:d    4:w
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r83.1<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r75.4<0;1,0>:uw  {I@7}
(W)     add (1|M0)               r75.6<1>:d    r75.4<0;1,0>:d    5:w
        add3 (8|M0)              r79.0<1>:d    r3.0<0;0>:d       r4.3<0;0>:d       r54.0<1>:d       {I@7}
(W)     mach (1|M0)              r103.0<1>:d   r5.1<0;1,0>:d     r75.2<0;1,0>:d
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r83.0<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r75.4<0;1,0>:uw  {I@7}
(W)     add (1|M0)               r75.5<1>:d    r75.4<0;1,0>:d    6:w
(W)     sel (1|M0)    (lt)f0.0   r4.3<1>:ud    r75.7<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     mach (1|M0)              r102.0<1>:d   r7.1<0;1,0>:d     r75.2<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r75.4<0;1,0>:uw  {Compacted,I@7}
(W)     add (1|M0)               r75.3<1>:d    r75.4<0;1,0>:d    7:w
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r75.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     mach (1|M0)              r101.0<1>:d   r8.0<0;1,0>:d     r75.2<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.4<0;1,0>:uw  {Compacted,I@7}
(W)     sel (1|M0)    (lt)f0.0   r7.1<1>:ud    r75.5<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     mach (1|M0)              r100.0<1>:d   r3.0<0;1,0>:d     r75.2<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r75.4<0;1,0>:uw  {I@7}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r75.3<0;1,0>:ud   r5.0<0;1,0>:ud   {I@7}
(W)     mach (1|M0)              r99.0<1>:d    r4.3<0;1,0>:d     r75.2<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r75.4<0;1,0>:uw  {I@7}
(W)     mach (1|M0)              r98.0<1>:d    r5.1<0;1,0>:d     r75.2<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r75.4<0;1,0>:uw  {I@7}
(W)     mach (1|M0)              r97.0<1>:d    r7.1<0;1,0>:d     r75.2<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.4<0;1,0>:uw  {Compacted,I@6}
(W)     mov (1|M0)               r83.3<1>:d    0:w
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
(W)     mach (1|M0)              r96.0<1>:d    r3.0<0;1,0>:d     r75.2<0;1,0>:d   {Compacted}
L1064:
(W)     add (1|M0)               r83.5<1>:d    r83.3<0;1,0>:d    512:w               {I@2}
        mov (8|M0)               r95.0<1>:ud   0x0:ud
        mov (8|M0)               r94.0<1>:ud   0x0:ud
        mov (8|M0)               r93.0<1>:ud   0x0:ud
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r83.4<1>:ud   r83.5<0;1,0>:ud   r75.2<0;1,0>:ud  {I@4}
L1184:
(W)     add (1|M0)               r3.1<1>:d     r83.3<0;1,0>:d    r103.0<0;1,0>:d
(W)     add (1|M0)               r3.2<1>:d     r83.3<0;1,0>:d    r102.0<0;1,0>:d
(W)     add (1|M0)               r3.3<1>:d     r83.3<0;1,0>:d    r101.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r3.4<1>:d     r83.3<0;1,0>:d    r100.0<0;1,0>:d
(W)     add (1|M0)               r3.5<1>:d     r83.3<0;1,0>:d    r99.0<0;1,0>:d
(W)     add (1|M0)               r3.6<1>:d     r83.3<0;1,0>:d    r98.0<0;1,0>:d
(W)     add (1|M0)               r3.7<1>:d     r83.3<0;1,0>:d    r97.0<0;1,0>:d
(W)     add (1|M0)               r4.3<1>:d     r83.3<0;1,0>:d    r96.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r83.3<0;1,0>:d    r75.2<0;1,0>:uw
(W)     shl (1|M0)               r5.0<1>:ud    r3.1<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r9.0<1>:ud    r3.2<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r10.0<1>:ud   r3.3<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r11.0<1>:ud   r3.4<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r12.0<1>:ud   r3.5<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r13.0<1>:ud   r3.6<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r14.0<1>:ud   r3.7<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r15.0<1>:ud   r4.3<0;1,0>:d     2:w               {I@7}
(W)     mach (1|M0)              r3.0<1>:d     r83.3<0;1,0>:d    r75.1<0;1,0>:d
(W)     or (1|M0)                r4.4<1>:d     r83.3<0;1,0>:d    1:w
(W)     send.ugm (1|M0)          r17      r5      null:0  a0.0        0x2220D500           {ExBSO,A@7,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r19      r9      null:0  a0.0        0x2220D500           {ExBSO,A@7,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r21      r10     null:0  a0.0        0x2220D500           {ExBSO,A@7,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r23      r11     null:0  a0.0        0x2220D500           {ExBSO,A@7,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r25      r12     null:0  a0.0        0x2220D500           {ExBSO,A@6,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r27      r13     null:0  a0.0        0x2220D500           {ExBSO,A@5,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r29      r14     null:0  a0.0        0x2220D500           {ExBSO,A@4,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r31      r15     null:0  a0.0        0x2220D500           {ExBSO,A@3,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.4<0;1,0>:d     r75.2<0;1,0>:uw  {I@3}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@3}
(W)     mach (1|M0)              r16.0<1>:d    r4.4<0;1,0>:d     r75.1<0;1,0>:d
(W)     or (1|M0)                r3.0<1>:d     r83.3<0;1,0>:d    2:w               {Compacted}
        send.ugm (8|M0)          r33      r8      null:0  a0.0        0x22100500           {ExBSO,A@3,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r34.0<1>:d    r16.0<0;1,0>:d    r79.0<1;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.2<0;1,0>:uw  {Compacted,I@2}
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {Compacted,$4.src}
(W)     or (1|M0)                r4.3<1>:d     r83.3<0;1,0>:d    3:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        send.ugm (8|M0)          r9       r34     null:0  a0.0        0x22100500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.src}
        add (8|M0)               r10.0<1>:d    r5.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r75.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mach (1|M0)              r11.0<1>:d    r4.3<0;1,0>:d     r75.1<0;1,0>:d   {$7.src}
(W)     or (1|M0)                r7.1<1>:d     r83.3<0;1,0>:d    4:w
        sync.nop                             null                             {Compacted,$8.src}
        send.ugm (8|M0)          r12      r10     null:0  a0.0        0x22100500           {ExBSO,A@3,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r8.0<1>:d     r11.0<0;1,0>:d    r79.0<1;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r75.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r7.1<0;1,0>:d     r75.1<0;1,0>:d
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r13      r8      null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r79.0<1;1,0>:d   {I@1}
(W)     or (1|M0)                r3.1<1>:d     r83.3<0;1,0>:d    5:w
        shl (8|M0)               r14.0<1>:d    acc0.0<1;1,0>:d   2:w               {$10.src}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r75.2<0;1,0>:uw  {I@2}
        sync.nop                             null                             {Compacted,$11.src}
        send.ugm (8|M0)          r15      r14     null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mach (1|M0)              r5.0<1>:d     r3.1<0;1,0>:d     r75.1<0;1,0>:d
(W)     or (1|M0)                r4.3<1>:d     r83.3<0;1,0>:d    6:w               {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add (8|M0)               r10.0<1>:d    r5.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r75.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mach (1|M0)              r11.0<1>:d    r4.3<0;1,0>:d     r75.1<0;1,0>:d
(W)     or (1|M0)                r7.1<1>:d     r83.3<0;1,0>:d    7:w
        send.ugm (8|M0)          r16      r10     null:0  a0.0        0x22100500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r8.0<1>:d     r11.0<0;1,0>:d    r79.0<1;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r75.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r7.1<0;1,0>:d     r75.1<0;1,0>:d
(W)     or (1|M0)                r3.1<1>:d     r83.3<0;1,0>:d    8:w
        send.ugm (8|M0)          r34      r8      null:0  a0.0        0x22100500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.src}
        add (8|M0)               r14.0<1>:d    r3.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r75.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.1<0;1,0>:d     r75.1<0;1,0>:d
(W)     or (1|M0)                r4.3<1>:d     r83.3<0;1,0>:d    9:w               {Compacted}
        send.ugm (8|M0)          r35      r14     null:0  a0.0        0x22100500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r10.0<1>:d    r5.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r75.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mach (1|M0)              r11.0<1>:d    r4.3<0;1,0>:d     r75.1<0;1,0>:d
(W)     or (1|M0)                r7.1<1>:d     r83.3<0;1,0>:d    10:w
        send.ugm (8|M0)          r36      r10     null:0  a0.0        0x22100500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M0)               r8.0<1>:d     r11.0<0;1,0>:d    r79.0<1;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r75.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r7.1<0;1,0>:d     r75.1<0;1,0>:d
(W)     or (1|M0)                r3.1<1>:d     r83.3<0;1,0>:d    11:w
        send.ugm (8|M0)          r37      r8      null:0  a0.0        0x22100500           {ExBSO,A@3,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r14.0<1>:d    r3.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r75.2<0;1,0>:uw  {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.1<0;1,0>:d     r75.1<0;1,0>:d
(W)     or (1|M0)                r4.3<1>:d     r83.3<0;1,0>:d    12:w               {Compacted}
        send.ugm (8|M0)          r8       r14     null:0  a0.0        0x22100500           {ExBSO,A@3,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (8|M0)               r40.0<1>:f    r19.0<1;1,0>:f                   {Compacted,$5.dst}
(W)     mov (8|M0)               r42.0<1>:f    r23.0<1;1,0>:f                   {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (8|M0)               r10.0<1>:f    r21.0<1;1,0>:f                   {Compacted,$6.dst}
        add (8|M0)               r52.0<1>:d    r5.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r75.2<0;1,0>:uw  {I@2}
(W)     mov (8|M0)               r38.0<1>:f    r17.0<1;1,0>:f                   {Compacted,$4.dst}
(W)     mov (8|M0)               r44.0<1>:f    r25.0<1;1,0>:f                   {Compacted,$8.dst}
(W)     mov (8|M0)               r46.0<1>:f    r27.0<1;1,0>:f                   {Compacted,$9.dst}
(W)     mov (8|M0)               r48.0<1>:f    r29.0<1;1,0>:f                   {Compacted,$10.dst}
(W)     mov (8|M0)               r50.0<1>:f    r31.0<1;1,0>:f                   {Compacted,$11.dst}
        shl (8|M0)               r54.0<1>:d    r33.0<1;1,0>:d    16:w               {Compacted,$12.dst}
(W)     shl (1|M0)               r4.5<1>:d     r40.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r4.7<1>:d     r42.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r4.6<1>:d     r10.0<0;1,0>:d    16:w               {Compacted,F@6}
        shl (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted,I@6}
(W)     mach (1|M0)              r3.0<1>:d     r4.3<0;1,0>:d     r75.1<0;1,0>:d
(W)     or (1|M0)                r3.1<1>:d     r83.3<0;1,0>:d    13:w
        send.ugm (8|M0)          r56      r52     null:0  a0.0        0x22100500           {ExBSO,A@3,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        and (8|M0)               r55.0<1>:d    r33.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r5.1<1>:d     r40.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.3<1>:d     r42.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.2<1>:d     r10.0<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r4.4<1>:d     r38.0<0;1,0>:d    16:w               {Compacted,F@5}
(W)     shl (1|M0)               r53.0<1>:d    r44.0<0;1,0>:d    16:w               {Compacted,F@4}
(W)     shl (1|M0)               r53.1<1>:d    r46.0<0;1,0>:d    16:w               {Compacted,F@3}
(W)     shl (1|M0)               r53.2<1>:d    r48.0<0;1,0>:d    16:w               {Compacted,F@2}
(W)     shl (1|M0)               r53.3<1>:d    r50.0<0;1,0>:d    16:w               {Compacted,F@1}
        mad (8|M0)               r60.0<1>:f    r89.0<1;0>:f      r54.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r62.0<1>:f    r91.0<1;0>:f      r54.0<1;0>:f      r4.7<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r90.0<1;0>:f      r54.0<1;0>:f      r4.6<0>:f        {Compacted}
        add (8|M0)               r57.0<1>:d    r3.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@7}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r75.2<0;1,0>:uw  {I@7}
        shl (8|M0)               r74.0<1>:d    r9.0<1;1,0>:d     16:w               {Compacted,$13.dst}
(W)     and (1|M0)               r5.0<1>:d     r38.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.4<1>:d     r44.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.5<1>:d     r46.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r33.0<1>:d    r48.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r33.1<1>:d    r50.0<0;1,0>:d    -65536:d
        mad (8|M0)               r14.0<1>:f    r88.0<1;0>:f      r54.0<1;0>:f      r4.4<0>:f        {Compacted,$6.src}
        mad (8|M0)               r63.0<1>:f    r92.0<1;0>:f      r54.0<1;0>:f      r53.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r93.0<1;0>:f      r54.0<1;0>:f      r53.1<0>:f       {Compacted,I@7}
        mad (8|M0)               r65.0<1>:f    r94.0<1;0>:f      r54.0<1;0>:f      r53.2<0>:f       {Compacted,I@7}
        mad (8|M0)               r66.0<1>:f    r95.0<1;0>:f      r54.0<1;0>:f      r53.3<0>:f       {Compacted,I@7}
(W)     shl (1|M0)               r4.5<1>:d     r10.1<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r59.0<1>:f    r60.0<1;0>:f      r55.0<1;0>:f      r5.1<0>:f        {Compacted}
(W)     shl (1|M0)               r4.6<1>:d     r42.1<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r67.0<1>:f    acc2.0<1;0>:f     r55.0<1;0>:f      r5.2<0>:f        {Compacted}
        shl (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    2:w               {Compacted,I@7}
(W)     shl (1|M0)               r4.4<1>:d     r40.1<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r53.0<1>:f    r62.0<1;0>:f      r55.0<1;0>:f      r5.3<0>:f        {Compacted}
(W)     mach (1|M0)              r61.0<1>:d    r3.1<0;1,0>:d     r75.1<0;1,0>:d
(W)     or (1|M0)                r3.0<1>:d     r83.3<0;1,0>:d    14:w               {Compacted}
        and (8|M0)               r70.0<1>:d    r9.0<1;1,0>:d     -65536:d
(W)     shl (1|M0)               r68.0<1>:d    r48.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r68.1<1>:d    r50.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r38.1<0;1,0>:d    16:w
(W)     shl (1|M0)               r33.2<1>:d    r46.1<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.7<1>:d     r44.1<0;1,0>:d    16:w
        mad (8|M0)               r58.0<1>:f    r14.0<1;0>:f      r55.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r52.0<1>:f    acc3.0<1;0>:f     r55.0<1;0>:f      r5.5<0>:f        {Compacted,$7.src}
        mad (8|M0)               r54.0<1>:f    r63.0<1;0>:f      r55.0<1;0>:f      r5.4<0>:f        {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r66.0<1;0>:f      r55.0<1;0>:f      r33.1<0>:f       {Compacted,F@7}
(W)     and (1|M0)               r5.1<1>:d     r10.1<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.2<1>:d     r42.1<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               r14.0<1>:f    r65.0<1;0>:f      r55.0<1;0>:f      r33.0<0>:f       {Compacted}
(W)     and (1|M0)               r5.0<1>:d     r40.1<0;1,0>:d    -65536:d               {F@5}
        mad (8|M0)               r64.0<1>:f    r67.0<1;0>:f      r74.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   r59.0<1;0>:f      r74.0<1;0>:f      r4.4<0>:f        {Compacted}
        send.ugm (8|M0)          r59      r57     null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               r55.0<1>:f    r53.0<1;0>:f      r74.0<1;0>:f      r4.6<0>:f        {Compacted}
        add (8|M0)               r53.0<1>:d    r61.0<0;1,0>:d    r79.0<1;1,0>:d   {Compacted,A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.2<0;1,0>:uw  {Compacted,I@7}
(W)     and (1|M0)               r61.1<1>:d    r38.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r61.2<1>:d    r50.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.3<1>:d     r44.1<0;1,0>:d    -65536:d
        mad (8|M0)               r62.0<1>:f    r58.0<1;0>:f      r74.0<1;0>:f      r4.3<0>:f        {Compacted,I@7}
(W)     and (1|M0)               r5.5<1>:d     r48.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.4<1>:d     r46.1<0;1,0>:d    -65536:d
        mad (8|M0)               r66.0<1>:f    r52.0<1;0>:f      r74.0<1;0>:f      r33.2<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     r74.0<1;0>:f      r68.1<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r54.0<1;0>:f      r74.0<1;0>:f      r4.7<0>:f        {Compacted,I@7}
(W)     shl (1|M0)               r4.5<1>:d     r10.2<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.4<1>:d     r40.2<0;1,0>:d    16:w
        shl (8|M0)               r53.0<1>:d    r53.0<1;1,0>:d    2:w               {Compacted,I@7}
        mad (8|M0)               r58.0<1>:f    r14.0<1;0>:f      r74.0<1;0>:f      r68.0<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    acc3.0<1;0>:f     r70.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r60.0<1>:f    r55.0<1;0>:f      r70.0<1;0>:f      r5.2<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
        shl (8|M0)               r54.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   r64.0<1;0>:f      r70.0<1;0>:f      r5.1<0>:f        {Compacted}
(W)     mach (1|M0)              r55.0<1>:d    r3.0<0;1,0>:d     r75.1<0;1,0>:d   {Compacted,F@2}
(W)     or (1|M0)                r3.0<1>:d     r83.3<0;1,0>:d    15:w               {Compacted}
        and (8|M0)               r71.0<1>:d    r12.0<1;1,0>:d    -65536:d
(W)     shl (1|M0)               r4.6<1>:d     r42.2<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.3<1>:d     r38.2<0;1,0>:d    16:w
        mad (8|M0)               r67.0<1>:f    r62.0<1;0>:f      r70.0<1;0>:f      r61.1<0>:f       {Compacted}
(W)     shl (1|M0)               r52.0<1>:d    r46.2<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r52.4<1>:d    r40.2<0;1,0>:d    -65536:d
        mad (8|M0)               r57.0<1>:f    r66.0<1;0>:f      r70.0<1;0>:f      r5.4<0>:f        {Compacted,$8.src}
(W)     shl (1|M0)               r4.7<1>:d     r44.2<0;1,0>:d    16:w
        mad (8|M0)               acc3.0<1>:f   r65.0<1;0>:f      r70.0<1;0>:f      r5.3<0>:f        {Compacted}
        mad (8|M0)               r63.0<1>:f    r9.0<1;0>:f       r70.0<1;0>:f      r61.2<0>:f       {Compacted}
        send.ugm (8|M0)          r9       r53     null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     and (1|M0)               r5.0<1>:d     r10.2<0;1,0>:d    -65536:d
        mad (8|M0)               r62.0<1>:f    r58.0<1;0>:f      r70.0<1;0>:f      r5.5<0>:f        {Compacted}
        mad (8|M0)               r65.0<1>:f    r33.0<1;0>:f      r54.0<1;0>:f      r4.4<0>:f        {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r54.0<1;0>:f      r4.5<0>:f        {Compacted}
        add (8|M0)               r14.0<1>:d    r55.0<0;1,0>:d    r79.0<1;1,0>:d   {Compacted,I@7}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.2<0;1,0>:uw  {Compacted,I@7}
(W)     shl (1|M0)               r52.1<1>:d    r48.2<0;1,0>:d    16:w
(W)     shl (1|M0)               r52.2<1>:d    r50.2<0;1,0>:d    16:w
(W)     and (1|M0)               r52.3<1>:d    r38.2<0;1,0>:d    -65536:d
        shl (8|M0)               r74.0<1>:d    r13.0<1;1,0>:d    16:w               {Compacted,$15.dst}
(W)     and (1|M0)               r5.2<1>:d     r44.2<0;1,0>:d    -65536:d
        mad (8|M0)               r64.0<1>:f    r67.0<1;0>:f      r54.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               r76.0<1>:f    r57.0<1;0>:f      r54.0<1;0>:f      r52.0<0>:f       {Compacted,I@7}
(W)     and (1|M0)               r5.3<1>:d     r46.2<0;1,0>:d    -65536:d
        mad (8|M0)               r61.0<1>:f    r60.0<1;0>:f      r54.0<1;0>:f      r4.6<0>:f        {Compacted}
        mad (8|M0)               r66.0<1>:f    acc3.0<1;0>:f     r54.0<1;0>:f      r4.7<0>:f        {Compacted,I@7}
(W)     shl (1|M0)               r4.4<1>:d     r40.3<0;1,0>:d    16:w               {F@6}
(W)     shl (1|M0)               r4.5<1>:d     r10.3<0;1,0>:d    16:w               {F@5}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@7}
        mad (8|M0)               acc3.0<1>:f   r65.0<1;0>:f      r71.0<1;0>:f      r52.4<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r71.0<1;0>:f      r5.0<0>:f        {Compacted}
(W)     mach (1|M0)              r58.0<1>:d    r3.0<0;1,0>:d     r75.1<0;1,0>:d   {Compacted}
        send.ugm (8|M0)          r3       r14     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     and (1|M0)               r5.1<1>:d     r42.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.4<1>:d     r48.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.5<1>:d     r50.2<0;1,0>:d    -65536:d
        and (8|M0)               r70.0<1>:d    r13.0<1;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   r62.0<1;0>:f      r54.0<1;0>:f      r52.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r63.0<1;0>:f      r54.0<1;0>:f      r52.2<0>:f       {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r38.3<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               r33.0<1>:f    r64.0<1;0>:f      r71.0<1;0>:f      r52.3<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        mad (8|M0)               r53.0<1>:f    r76.0<1;0>:f      r71.0<1;0>:f      r5.3<0>:f        {Compacted,F@7}
(W)     shl (1|M0)               r4.7<1>:d     r44.3<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r65.0<1>:f    acc2.0<1;0>:f     r74.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r66.0<1;0>:f      r71.0<1;0>:f      r5.2<0>:f        {Compacted}
        mad (8|M0)               r63.0<1>:f    acc3.0<1;0>:f     r74.0<1;0>:f      r4.4<0>:f        {Compacted}
(W)     shl (1|M0)               r64.0<1>:d    r46.3<0;1,0>:d    16:w               {Compacted,F@5}
(W)     and (1|M0)               r64.5<1>:d    r10.3<0;1,0>:d    -65536:d
        add (8|M0)               r57.0<1>:d    r58.0<0;1,0>:d    r79.0<1;1,0>:d   {Compacted}
(W)     shl (1|M0)               r4.6<1>:d     r42.3<0;1,0>:d    16:w
        mad (8|M0)               acc3.0<1>:f   r61.0<1;0>:f      r71.0<1;0>:f      r5.1<0>:f        {Compacted,I@7}
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     r71.0<1;0>:f      r5.4<0>:f        {Compacted,I@7}
(W)     shl (1|M0)               r64.1<1>:d    r48.3<0;1,0>:d    16:w
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r71.0<1;0>:f      r5.5<0>:f        {Compacted,I@7}
(W)     shl (1|M0)               r64.2<1>:d    r50.3<0;1,0>:d    16:w
(W)     and (1|M0)               r64.3<1>:d    r38.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r64.4<1>:d    r40.3<0;1,0>:d    -65536:d
        mad (8|M0)               r66.0<1>:f    acc2.0<1;0>:f     r74.0<1;0>:f      r4.7<0>:f        {Compacted,I@7}
(W)     shl (1|M0)               r4.4<1>:d     r10.4<0;1,0>:d    16:w               {F@5}
        mad (8|M0)               r72.0<1>:f    r53.0<1;0>:f      r74.0<1;0>:f      r64.0<0>:f       {Compacted,I@7}
        shl (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    2:w               {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   r33.0<1;0>:f      r74.0<1;0>:f      r4.3<0>:f        {Compacted}
        shl (8|M0)               r62.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   r65.0<1;0>:f      r70.0<1;0>:f      r64.5<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r74.0<1;0>:f      r4.6<0>:f        {Compacted,I@7}
        mad (8|M0)               r13.0<1>:f    acc1.0<1;0>:f     r74.0<1;0>:f      r64.2<0>:f       {Compacted,I@6}
        mad (8|M0)               r67.0<1>:f    r63.0<1;0>:f      r70.0<1;0>:f      r64.4<0>:f       {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   r55.0<1;0>:f      r74.0<1;0>:f      r64.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    acc2.0<1;0>:f     r70.0<1;0>:f      r64.3<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    acc0.0<1;0>:f     r62.0<1;0>:f      r4.4<0>:f        {Compacted,I@1}
        send.ugm (8|M0)          r53      r57     null:0  a0.0        0x22100500           {ExBSO,A@7,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     and (1|M0)               r5.0<1>:d     r42.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.3<1>:d     r48.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.2<1>:d     r46.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.1<1>:d     r44.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.4<1>:d     r50.3<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r4.5<1>:d     r42.4<0;1,0>:d    16:w
(W)     shl (1|M0)               r60.0<1>:d    r48.4<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r60.1<1>:d    r50.4<0;1,0>:d    16:w
(W)     shl (1|M0)               r5.5<1>:d     r38.4<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.7<1>:d     r46.4<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.3<1>:d     r40.4<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r4.6<1>:d     r44.4<0;1,0>:d    16:w               {F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r70.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r58.0<1>:f    acc1.0<1;0>:f     r70.0<1;0>:f      r5.3<0>:f        {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   r72.0<1;0>:f      r70.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   r66.0<1;0>:f      r70.0<1;0>:f      r5.1<0>:f        {Compacted,I@7}
        mad (8|M0)               acc1.0<1>:f   r13.0<1;0>:f      r70.0<1;0>:f      r5.4<0>:f        {Compacted,A@7}
        and (8|M0)               r71.0<1>:d    r15.0<1;1,0>:d    -65536:d
        mad (8|M0)               r61.0<1>:f    r54.0<1;0>:f      r62.0<1;0>:f      r5.5<0>:f        {Compacted,A@5}
        mad (8|M0)               r63.0<1>:f    r67.0<1;0>:f      r62.0<1;0>:f      r4.3<0>:f        {Compacted,I@3}
(W)     and (1|M0)               r12.0<1>:d    r38.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.1<1>:d    r40.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.2<1>:d    r10.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.3<1>:d    r42.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.4<1>:d    r44.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.0<1>:d     r46.4<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r4.5<0>:f        {Compacted}
(W)     and (1|M0)               r5.2<1>:d     r50.4<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               r65.0<1>:f    acc0.0<1;0>:f     r62.0<1;0>:f      r4.7<0>:f        {Compacted}
(W)     and (1|M0)               r5.1<1>:d     r48.4<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r4.6<0>:f        {Compacted,I@7}
        mad (8|M0)               r15.0<1>:f    acc1.0<1;0>:f     r62.0<1;0>:f      r60.1<0>:f       {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   r58.0<1;0>:f      r62.0<1;0>:f      r60.0<0>:f       {Compacted}
(W)     shl (1|M0)               r4.4<1>:d     r42.5<0;1,0>:d    16:w
(W)     shl (1|M0)               r5.3<1>:d     r38.5<0;1,0>:d    16:w
(W)     shl (1|M0)               r5.4<1>:d     r40.5<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r4.3<1>:d     r10.5<0;1,0>:d    16:w               {F@6}
        mad (8|M0)               r66.0<1>:f    r61.0<1;0>:f      r71.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r63.0<1;0>:f      r71.0<1;0>:f      r12.1<0>:f       {Compacted,I@7}
        shl (8|M0)               r55.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted,$1.dst}
(W)     shl (1|M0)               r4.5<1>:d     r44.5<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r69.0<1>:f    acc3.0<1;0>:f     r71.0<1;0>:f      r12.3<0>:f       {Compacted,I@7}
        mad (8|M0)               r14.0<1>:f    r64.0<1;0>:f      r71.0<1;0>:f      r12.2<0>:f       {Compacted,$10.src}
(W)     shl (1|M0)               r4.7<1>:d     r48.5<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r4.6<1>:d     r46.5<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r52.0<1>:d    r50.5<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r60.0<1>:f    acc2.0<1;0>:f     r71.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r65.0<1;0>:f      r71.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r5.1<0>:f        {Compacted,I@7}
        mad (8|M0)               r63.0<1>:f    r15.0<1;0>:f      r71.0<1;0>:f      r5.2<0>:f        {Compacted,F@7}
(W)     and (1|M0)               r12.5<1>:d    r48.5<0;1,0>:d    -65536:d
        and (8|M0)               r70.0<1>:d    r16.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r52.1<1>:d    r38.5<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.0<1>:d    r40.5<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r12.1<1>:d    r10.5<0;1,0>:d    -65536:d               {F@7}
        sync.nop                             null                             {Compacted,$11.src}
        mad (8|M0)               r57.0<1>:f    r66.0<1;0>:f      r55.0<1;0>:f      r5.3<0>:f        {Compacted,I@7}
        mad (8|M0)               acc3.0<1>:f   r67.0<1;0>:f      r55.0<1;0>:f      r5.4<0>:f        {Compacted}
(W)     and (1|M0)               r12.3<1>:d    r44.5<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r58.0<1>:f    r69.0<1;0>:f      r55.0<1;0>:f      r4.4<0>:f        {Compacted}
(W)     and (1|M0)               r12.2<1>:d    r42.5<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc2.0<1>:f   r14.0<1;0>:f      r55.0<1;0>:f      r4.3<0>:f        {Compacted}
(W)     and (1|M0)               r12.4<1>:d    r46.5<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.0<1>:d     r50.5<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc1.0<1>:f   r60.0<1;0>:f      r55.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r15.0<1>:f    r62.0<1;0>:f      r55.0<1;0>:f      r4.6<0>:f        {Compacted,I@7}
        mad (8|M0)               r64.0<1>:f    acc0.0<1;0>:f     r55.0<1;0>:f      r4.7<0>:f        {Compacted}
        mad (8|M0)               r16.0<1>:f    r63.0<1;0>:f      r55.0<1;0>:f      r52.0<0>:f       {Compacted,A@7}
(W)     shl (1|M0)               r5.1<1>:d     r38.6<0;1,0>:d    16:w
(W)     shl (1|M0)               r5.2<1>:d     r40.6<0;1,0>:d    16:w
        sync.nop                             null                             {Compacted,$2.dst}
        shl (8|M0)               r66.0<1>:d    r34.0<1;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r5.3<1>:d     r10.6<0;1,0>:d    16:w
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r70.0<1;0>:f      r12.0<0>:f       {Compacted,I@7}
(W)     shl (1|M0)               r4.4<1>:d     r44.6<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               acc0.0<1>:f   r57.0<1;0>:f      r70.0<1;0>:f      r52.1<0>:f       {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r42.6<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r60.0<1>:f    acc2.0<1;0>:f     r70.0<1;0>:f      r12.1<0>:f       {Compacted,I@7}
(W)     shl (1|M0)               r4.5<1>:d     r46.6<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r62.0<1>:f    r58.0<1;0>:f      r70.0<1;0>:f      r12.2<0>:f       {Compacted,I@7}
(W)     shl (1|M0)               r4.6<1>:d     r48.6<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r61.0<1>:f    acc1.0<1;0>:f     r70.0<1;0>:f      r12.3<0>:f       {Compacted}
(W)     shl (1|M0)               r4.7<1>:d     r50.6<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r55.0<1>:f    r15.0<1;0>:f      r70.0<1;0>:f      r12.4<0>:f       {Compacted,I@7}
        mad (8|M0)               r52.0<1>:f    r64.0<1;0>:f      r70.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r16.0<1;0>:f      r70.0<1;0>:f      r5.0<0>:f        {Compacted,A@7}
(W)     and (1|M0)               r33.0<1>:d    r38.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r33.1<1>:d    r40.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r33.2<1>:d    r10.6<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.0<1>:d    r42.6<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r63.0<1>:f    acc3.0<1;0>:f     r66.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r5.1<0>:f        {Compacted}
(W)     and (1|M0)               r12.1<1>:d    r44.6<0;1,0>:d    -65536:d               {F@7}
        and (8|M0)               r58.0<1>:d    r34.0<1;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r12.2<1>:d    r46.6<0;1,0>:d    -65536:d
        mad (8|M0)               acc3.0<1>:f   r60.0<1;0>:f      r66.0<1;0>:f      r5.3<0>:f        {Compacted}
(W)     and (1|M0)               r12.3<1>:d    r48.6<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc2.0<1>:f   r62.0<1;0>:f      r66.0<1;0>:f      r4.3<0>:f        {Compacted}
(W)     and (1|M0)               r12.4<1>:d    r50.6<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc1.0<1>:f   r61.0<1;0>:f      r66.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r16.0<1>:f    r55.0<1;0>:f      r66.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r14.0<1>:f    r52.0<1;0>:f      r66.0<1;0>:f      r4.6<0>:f        {Compacted,A@7}
        mad (8|M0)               r34.0<1>:f    r57.0<1;0>:f      r66.0<1;0>:f      r4.7<0>:f        {Compacted,A@4}
        shl (8|M0)               r74.0<1>:d    r35.0<1;1,0>:d    16:w               {Compacted,$3.dst}
(W)     shl (1|M0)               r5.0<1>:d     r38.7<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r10.7<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r5.1<1>:d     r40.7<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r60.0<1>:f    acc0.0<1;0>:f     r58.0<1;0>:f      r33.0<0>:f       {Compacted}
(W)     shl (1|M0)               r5.3<1>:d     r42.7<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               acc0.0<1>:f   r63.0<1;0>:f      r58.0<1;0>:f      r33.1<0>:f       {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r44.7<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r58.0<1;0>:f      r33.2<0>:f       {Compacted}
(W)     shl (1|M0)               r4.4<1>:d     r46.7<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r55.0<1>:f    acc2.0<1;0>:f     r58.0<1;0>:f      r12.0<0>:f       {Compacted}
(W)     shl (1|M0)               r4.5<1>:d     r48.7<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r52.0<1>:f    acc1.0<1;0>:f     r58.0<1;0>:f      r12.1<0>:f       {Compacted}
(W)     shl (1|M0)               r4.6<1>:d     r50.7<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r57.0<1>:f    r16.0<1;0>:f      r58.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r14.0<1;0>:f      r58.0<1;0>:f      r12.3<0>:f       {Compacted,I@7}
        mad (8|M0)               r63.0<1>:f    r34.0<1;0>:f      r58.0<1;0>:f      r12.4<0>:f       {Compacted,A@7}
(W)     mov (8|M0)               r39.0<1>:f    r18.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r41.0<1>:f    r20.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r43.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r45.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r47.0<1>:f    r28.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r49.0<1>:f    r30.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r51.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r11.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
(W)     and (1|M0)               r4.7<1>:d     r38.7<0;1,0>:d    -65536:d
        mad (8|M0)               r33.0<1>:f    r60.0<1;0>:f      r74.0<1;0>:f      r5.0<0>:f        {Compacted,A@7}
        mad (8|M0)               r54.0<1>:f    acc0.0<1;0>:f     r74.0<1;0>:f      r5.1<0>:f        {Compacted,I@7}
        and (8|M0)               r15.0<1>:d    r35.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r12.0<1>:d    r42.7<0;1,0>:d    -65536:d
        mad (8|M0)               r64.0<1>:f    acc3.0<1;0>:f     r74.0<1;0>:f      r5.2<0>:f        {Compacted}
(W)     and (1|M0)               r12.1<1>:d    r44.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.0<1>:d    r40.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r16.1<1>:d    r10.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.2<1>:d    r46.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r12.3<1>:d    r48.7<0;1,0>:d    -65536:d
        mad (8|M0)               acc1.0<1>:f   r55.0<1;0>:f      r74.0<1;0>:f      r5.3<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r52.0<1;0>:f      r74.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               r21.0<1>:f    r13.0<1;0>:f      r74.0<1;0>:f      r4.5<0>:f        {Compacted,I@7}
        mad (8|M0)               r20.0<1>:f    r57.0<1;0>:f      r74.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r22.0<1>:f    r63.0<1;0>:f      r74.0<1;0>:f      r4.6<0>:f        {Compacted,I@7}
(W)     and (1|M0)               r5.0<1>:d     r50.7<0;1,0>:d    -65536:d               {F@7}
        shl (8|M0)               r18.0<1>:d    r36.0<1;1,0>:d    16:w               {Compacted,$4.dst}
(W)     shl (1|M0)               r5.4<1>:d     r43.0<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r5.5<1>:d     r45.0<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r39.0<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               r14.0<1>:f    r33.0<1;0>:f      r15.0<1;0>:f      r4.7<0>:f        {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r41.0<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r54.0<1;0>:f      r15.0<1;0>:f      r16.0<0>:f       {Compacted,I@7}
        mad (8|M0)               acc3.0<1>:f   r64.0<1;0>:f      r15.0<1;0>:f      r16.1<0>:f       {Compacted,I@7}
(W)     shl (1|M0)               r5.3<1>:d     r11.0<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r4.3<1>:d     r47.0<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r12.1<0>:f       {Compacted}
(W)     shl (1|M0)               r4.5<1>:d     r51.0<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               r27.0<1>:f    r21.0<1;0>:f      r15.0<1;0>:f      r12.3<0>:f       {Compacted,I@7}
(W)     shl (1|M0)               r4.4<1>:d     r49.0<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    r20.0<1;0>:f      r15.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r22.0<1;0>:f      r15.0<1;0>:f      r5.0<0>:f        {Compacted,A@7}
        and (8|M0)               r30.0<1>:d    r36.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r12.4<1>:d    r51.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.6<1>:d     r39.0<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.7<1>:d     r41.0<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r16.0<1>:f    r14.0<1;0>:f      r18.0<1;0>:f      r5.1<0>:f        {Compacted,I@7}
        mad (8|M0)               r17.0<1>:f    acc2.0<1;0>:f     r18.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
        mad (8|M0)               r19.0<1>:f    acc3.0<1;0>:f     r18.0<1;0>:f      r5.3<0>:f        {Compacted,I@7}
(W)     and (1|M0)               r12.0<1>:d    r43.0<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r5.4<0>:f        {Compacted}
(W)     and (1|M0)               r12.1<1>:d    r45.0<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r21.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r5.5<0>:f        {Compacted}
(W)     and (1|M0)               r12.3<1>:d    r49.0<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r20.0<1>:d    r11.0<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r12.2<1>:d    r47.0<0;1,0>:d    -65536:d
        mad (8|M0)               acc3.0<1>:f   r26.0<1;0>:f      r18.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r28.0<1;0>:f      r18.0<1;0>:f      r4.5<0>:f        {Compacted,A@7}
        mad (8|M0)               acc0.0<1>:f   r27.0<1;0>:f      r18.0<1;0>:f      r4.4<0>:f        {Compacted,I@7}
        shl (8|M0)               r31.0<1>:d    r37.0<1;1,0>:d    16:w               {Compacted,$5.dst}
(W)     shl (1|M0)               r12.5<1>:d    r39.1<0;1,0>:d    16:w
(W)     shl (1|M0)               r5.0<1>:d     r41.1<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r11.1<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r16.0<1;0>:f      r30.0<1;0>:f      r4.6<0>:f        {Compacted,I@7}
(W)     shl (1|M0)               r5.2<1>:d     r43.1<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r5.3<1>:d     r45.1<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r13.0<1>:f    r17.0<1;0>:f      r30.0<1;0>:f      r4.7<0>:f        {Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r47.1<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r25.0<1>:f    acc1.0<1;0>:f     r30.0<1;0>:f      r12.0<0>:f       {Compacted}
(W)     shl (1|M0)               r5.5<1>:d     r49.1<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               acc1.0<1>:f   r19.0<1;0>:f      r30.0<1;0>:f      r20.0<0>:f       {Compacted,I@7}
        mad (8|M0)               r26.0<1>:f    r21.0<1;0>:f      r30.0<1;0>:f      r12.1<0>:f       {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r51.1<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r18.0<1>:f    acc3.0<1;0>:f     r30.0<1;0>:f      r12.2<0>:f       {Compacted,I@7}
        mad (8|M0)               r16.0<1>:f    acc0.0<1;0>:f     r30.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r12.4<0>:f       {Compacted}
(W)     and (1|M0)               r4.5<1>:d     r41.1<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r28.0<1>:d    r45.1<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.4<1>:d     r39.1<0;1,0>:d    -65536:d               {F@7}
        and (8|M0)               r27.0<1>:d    r37.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r4.6<1>:d     r11.1<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r4.7<1>:d     r43.1<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r12.0<1>:d    r47.1<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               acc3.0<1>:f   r23.0<1;0>:f      r31.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r13.0<1;0>:f      r31.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r5.1<0>:f        {Compacted}
(W)     and (1|M0)               r12.1<1>:d    r49.1<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r15.0<1>:f    r25.0<1;0>:f      r31.0<1;0>:f      r5.2<0>:f        {Compacted}
(W)     and (1|M0)               r12.2<1>:d    r51.1<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r14.0<1>:f    r26.0<1;0>:f      r31.0<1;0>:f      r5.3<0>:f        {Compacted}
        mad (8|M0)               r22.0<1>:f    r18.0<1;0>:f      r31.0<1;0>:f      r5.4<0>:f        {Compacted}
        mad (8|M0)               r32.0<1>:f    r16.0<1;0>:f      r31.0<1;0>:f      r5.5<0>:f        {Compacted,A@7}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r31.0<1;0>:f      r4.3<0>:f        {Compacted,I@7}
(W)     shl (1|M0)               r12.3<1>:d    r39.2<0;1,0>:d    16:w
        sync.nop                             null                             {Compacted,$6.dst}
        shl (8|M0)               r30.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted,F@7}
(W)     shl (1|M0)               r12.4<1>:d    r41.2<0;1,0>:d    16:w
(W)     shl (1|M0)               r12.5<1>:d    r11.2<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r23.0<1>:f    acc3.0<1;0>:f     r27.0<1;0>:f      r4.4<0>:f        {Compacted,I@7}
(W)     shl (1|M0)               r5.0<1>:d     r43.2<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r4.5<0>:f        {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r45.2<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r25.0<1>:f    acc1.0<1;0>:f     r27.0<1;0>:f      r4.6<0>:f        {Compacted,I@7}
(W)     shl (1|M0)               r5.2<1>:d     r47.2<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r5.3<1>:d     r49.2<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r18.0<1>:f    r15.0<1;0>:f      r27.0<1;0>:f      r4.7<0>:f        {Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r51.2<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               acc1.0<1>:f   r14.0<1;0>:f      r27.0<1;0>:f      r28.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r22.0<1;0>:f      r27.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r32.0<1;0>:f      r27.0<1;0>:f      r12.1<0>:f       {Compacted,A@7}
        mad (8|M0)               acc3.0<1>:f   r13.0<1;0>:f      r27.0<1;0>:f      r12.2<0>:f       {Compacted,A@7}
(W)     and (1|M0)               r5.5<1>:d     r39.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.3<1>:d     r41.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.4<1>:d     r11.2<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r4.5<1>:d     r43.2<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r26.0<1>:f    acc0.0<1;0>:f     r30.0<1;0>:f      r12.4<0>:f       {Compacted,I@7}
        mad (8|M0)               r21.0<1>:f    r23.0<1;0>:f      r30.0<1;0>:f      r12.3<0>:f       {Compacted}
(W)     and (1|M0)               r4.6<1>:d     r45.2<0;1,0>:d    -65536:d               {F@7}
        and (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     -65536:d               {F@7}
(W)     and (1|M0)               r4.7<1>:d     r47.2<0;1,0>:d    -65536:d
        mad (8|M0)               acc0.0<1>:f   r25.0<1;0>:f      r30.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r18.0<1;0>:f      r30.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r5.1<0>:f        {Compacted,I@7}
        mad (8|M0)               r27.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
        mad (8|M0)               r24.0<1>:f    acc3.0<1;0>:f     r30.0<1;0>:f      r5.4<0>:f        {Compacted,I@7}
        mad (8|M0)               r23.0<1>:f    r19.0<1;0>:f      r30.0<1;0>:f      r5.3<0>:f        {Compacted,F@7}
(W)     and (1|M0)               r8.0<1>:d     r49.2<0;1,0>:d    -65536:d
(W)     and (1|M0)               r8.1<1>:d     r51.2<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r8.2<1>:d     r39.3<0;1,0>:d    16:w
(W)     shl (1|M0)               r8.3<1>:d     r41.3<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r8.4<1>:d     r11.3<0;1,0>:d    16:w
(W)     shl (1|M0)               r8.5<1>:d     r43.3<0;1,0>:d    16:w
(W)     shl (1|M0)               r8.6<1>:d     r45.3<0;1,0>:d    16:w
        mad (8|M0)               acc2.0<1>:f   r26.0<1;0>:f      r15.0<1;0>:f      r4.3<0>:f        {Compacted,A@7}
        mad (8|M0)               acc3.0<1>:f   r21.0<1;0>:f      r15.0<1;0>:f      r5.5<0>:f        {Compacted,F@7}
        sync.nop                             null                             {Compacted,$7.dst}
        shl (8|M0)               r18.0<1>:d    r56.0<1;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r4.4<0>:f        {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r47.3<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r25.0<1>:f    r22.0<1;0>:f      r15.0<1;0>:f      r4.5<0>:f        {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r49.3<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r4.6<0>:f        {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r51.3<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r20.0<1>:f    r27.0<1;0>:f      r15.0<1;0>:f      r4.7<0>:f        {Compacted}
        mad (8|M0)               r26.0<1>:f    r24.0<1;0>:f      r15.0<1;0>:f      r8.1<0>:f        {Compacted,A@7}
        mad (8|M0)               r21.0<1>:f    r23.0<1;0>:f      r15.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
(W)     and (1|M0)               r5.4<1>:d     r41.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.3<1>:d     r39.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.3<1>:d     r11.3<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r16.0<1>:f    acc3.0<1;0>:f     r18.0<1;0>:f      r8.2<0>:f        {Compacted,I@7}
        mad (8|M0)               r17.0<1>:f    acc2.0<1;0>:f     r18.0<1;0>:f      r8.3<0>:f        {Compacted}
(W)     and (1|M0)               r4.4<1>:d     r43.3<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r28.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r8.4<0>:f        {Compacted}
        and (8|M0)               r22.0<1>:d    r56.0<1;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r4.5<1>:d     r45.3<0;1,0>:d    -65536:d
(W)     and (1|M0)               r4.6<1>:d     r47.3<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r29.0<1>:f    acc1.0<1;0>:f     r18.0<1;0>:f      r8.6<0>:f        {Compacted}
        mad (8|M0)               r27.0<1>:f    r25.0<1;0>:f      r18.0<1;0>:f      r8.5<0>:f        {Compacted}
(W)     and (1|M0)               r4.7<1>:d     r49.3<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r24.0<1>:d    r51.3<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r15.0<1>:f    r20.0<1;0>:f      r18.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r12.0<1>:f    r21.0<1;0>:f      r18.0<1;0>:f      r5.1<0>:f        {Compacted,A@7}
        mad (8|M0)               r13.0<1>:f    r26.0<1;0>:f      r18.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
        shl (8|M0)               r19.0<1>:d    r59.0<1;1,0>:d    16:w               {Compacted,$8.dst}
(W)     shl (1|M0)               r24.1<1>:d    r39.4<0;1,0>:d    16:w
(W)     shl (1|M0)               r8.1<1>:d     r11.4<0;1,0>:d    16:w
(W)     shl (1|M0)               r8.0<1>:d     r41.4<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r8.2<1>:d     r43.4<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r8.3<1>:d     r45.4<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r8.4<1>:d     r47.4<0;1,0>:d    16:w               {F@6}
        mad (8|M0)               acc1.0<1>:f   r16.0<1;0>:f      r22.0<1;0>:f      r5.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   r28.0<1;0>:f      r22.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      r5.4<0>:f        {Compacted}
        mad (8|M0)               r32.0<1>:f    r29.0<1;0>:f      r22.0<1;0>:f      r4.5<0>:f        {Compacted,A@7}
(W)     shl (1|M0)               r8.5<1>:d     r49.4<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               acc2.0<1>:f   r27.0<1;0>:f      r22.0<1;0>:f      r4.4<0>:f        {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r51.4<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    r15.0<1;0>:f      r22.0<1;0>:f      r4.6<0>:f        {Compacted}
        mad (8|M0)               r33.0<1>:f    r12.0<1;0>:f      r22.0<1;0>:f      r4.7<0>:f        {Compacted,A@7}
        mad (8|M0)               r34.0<1>:f    r13.0<1;0>:f      r22.0<1;0>:f      r24.0<0>:f       {Compacted,A@7}
        and (8|M0)               r23.0<1>:d    r59.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r5.1<1>:d     r39.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.2<1>:d     r41.4<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.3<1>:d     r11.4<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r16.0<1>:f    acc1.0<1;0>:f     r19.0<1;0>:f      r24.1<0>:f       {Compacted}
(W)     and (1|M0)               r4.3<1>:d     r43.4<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r18.0<1>:f    acc3.0<1;0>:f     r19.0<1;0>:f      r8.1<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r8.0<0>:f        {Compacted,I@7}
(W)     and (1|M0)               r4.5<1>:d     r47.4<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r4.4<1>:d     r45.4<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r8.2<0>:f        {Compacted}
(W)     and (1|M0)               r4.6<1>:d     r49.4<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r12.0<1>:f    r32.0<1;0>:f      r19.0<1;0>:f      r8.3<0>:f        {Compacted}
(W)     and (1|M0)               r4.7<1>:d     r51.4<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r13.0<1>:f    r26.0<1;0>:f      r19.0<1;0>:f      r8.4<0>:f        {Compacted}
        mad (8|M0)               r28.0<1>:f    r34.0<1;0>:f      r19.0<1;0>:f      r5.0<0>:f        {Compacted,A@7}
        mad (8|M0)               acc1.0<1>:f   r33.0<1;0>:f      r19.0<1;0>:f      r8.5<0>:f        {Compacted}
(W)     shl (1|M0)               r21.0<1>:d    r39.5<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r21.1<1>:d    r41.5<0;1,0>:d    16:w
(W)     shl (1|M0)               r21.2<1>:d    r11.5<0;1,0>:d    16:w
        shl (8|M0)               r27.0<1>:d    r9.0<1;1,0>:d     16:w               {Compacted,$9.dst}
        mad (8|M0)               r20.0<1>:f    r16.0<1;0>:f      r23.0<1;0>:f      r5.1<0>:f        {Compacted,F@7}
(W)     shl (1|M0)               r8.1<1>:d     r45.5<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r8.0<1>:d     r43.5<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r5.2<0>:f        {Compacted}
(W)     shl (1|M0)               r8.2<1>:d     r47.5<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r35.0<1>:f    acc2.0<1;0>:f     r23.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r18.0<1;0>:f      r23.0<1;0>:f      r5.3<0>:f        {Compacted}
(W)     shl (1|M0)               r8.3<1>:d     r49.5<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r8.4<1>:d     r51.5<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               acc3.0<1>:f   r12.0<1;0>:f      r23.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r19.0<1>:f    r13.0<1;0>:f      r23.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r16.0<1>:f    acc1.0<1;0>:f     r23.0<1;0>:f      r4.6<0>:f        {Compacted,I@7}
        mad (8|M0)               r17.0<1>:f    r28.0<1;0>:f      r23.0<1;0>:f      r4.7<0>:f        {Compacted,A@7}
        and (8|M0)               r26.0<1>:d    r9.0<1;1,0>:d     -65536:d
(W)     and (1|M0)               r5.0<1>:d     r39.5<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.1<1>:d     r41.5<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.2<1>:d     r11.5<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     r27.0<1;0>:f      r21.1<0>:f       {Compacted,I@7}
(W)     and (1|M0)               r4.3<1>:d     r45.5<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc0.0<1>:f   r20.0<1;0>:f      r27.0<1;0>:f      r21.0<0>:f       {Compacted}
(W)     and (1|M0)               r5.3<1>:d     r43.5<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r21.2<0>:f       {Compacted}
(W)     and (1|M0)               r4.4<1>:d     r47.5<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r13.0<1>:f    r35.0<1;0>:f      r27.0<1;0>:f      r8.0<0>:f        {Compacted,I@7}
(W)     and (1|M0)               r4.5<1>:d     r49.5<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r27.0<1;0>:f      r8.1<0>:f        {Compacted}
(W)     and (1|M0)               r4.6<1>:d     r51.5<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc1.0<1>:f   r19.0<1;0>:f      r27.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               r9.0<1>:f     r17.0<1;0>:f      r27.0<1;0>:f      r8.4<0>:f        {Compacted,A@7}
        mad (8|M0)               r20.0<1>:f    r16.0<1;0>:f      r27.0<1;0>:f      r8.3<0>:f        {Compacted}
(W)     shl (1|M0)               r24.0<1>:d    r41.6<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r24.1<1>:d    r11.6<0;1,0>:d    16:w
        shl (8|M0)               r30.0<1>:d    r3.0<1;1,0>:d     16:w               {Compacted,$10.dst}
(W)     shl (1|M0)               r4.7<1>:d     r39.6<0;1,0>:d    16:w
        mad (8|M0)               r22.0<1>:f    r15.0<1;0>:f      r26.0<1;0>:f      r5.1<0>:f        {Compacted,A@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r5.2<0>:f        {Compacted,I@7}
(W)     shl (1|M0)               r8.0<1>:d     r45.6<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r8.1<1>:d     r47.6<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r25.0<1>:f    acc3.0<1;0>:f     r26.0<1;0>:f      r4.3<0>:f        {Compacted,I@7}
        mad (8|M0)               r19.0<1>:f    r13.0<1;0>:f      r26.0<1;0>:f      r5.3<0>:f        {Compacted,I@7}
(W)     shl (1|M0)               r8.2<1>:d     r49.6<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r4.4<0>:f        {Compacted,I@7}
(W)     shl (1|M0)               r16.0<1>:d    r43.6<0;1,0>:d    16:w               {Compacted,F@7}
(W)     shl (1|M0)               r8.3<1>:d     r51.6<0;1,0>:d    16:w
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r26.0<1;0>:f      r4.6<0>:f        {Compacted,I@7}
        mad (8|M0)               r18.0<1>:f    r20.0<1;0>:f      r26.0<1;0>:f      r4.5<0>:f        {Compacted}
(W)     add (1|M0)               r83.3<1>:d    r83.3<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r8.4<1>:d     r39.6<0;1,0>:d    -65536:d
        and (8|M0)               r27.0<1>:d    r3.0<1;1,0>:d     -65536:d
(W)     and (1|M0)               r5.1<1>:d     r11.6<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.0<1>:d     r41.6<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r12.0<1>:f    acc0.0<1;0>:f     r30.0<1;0>:f      r4.7<0>:f        {Compacted,I@7}
(W)     and (1|M0)               r5.2<1>:d     r43.6<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r14.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r24.1<0>:f       {Compacted}
(W)     and (1|M0)               r4.3<1>:d     r47.6<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc2.0<1>:f   r22.0<1;0>:f      r30.0<1;0>:f      r24.0<0>:f       {Compacted}
(W)     and (1|M0)               r5.3<1>:d     r45.6<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r4.4<1>:d     r49.6<0;1,0>:d    -65536:d               {F@6}
        mad (8|M0)               r32.0<1>:f    r19.0<1;0>:f      r30.0<1;0>:f      r16.0<0>:f       {Compacted,I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r8.1<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r25.0<1;0>:f      r30.0<1;0>:f      r8.0<0>:f        {Compacted}
(W)     and (1|M0)               r4.5<1>:d     r51.6<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r3.0<1>:f     acc3.0<1;0>:f     r30.0<1;0>:f      r8.3<0>:f        {Compacted,A@7}
        mad (8|M0)               acc3.0<1>:f   r18.0<1;0>:f      r30.0<1;0>:f      r8.2<0>:f        {Compacted}
(W)     shl (1|M0)               r24.2<1>:d    r45.7<0;1,0>:d    16:w
(W)     shl (1|M0)               r4.6<1>:d     r39.7<0;1,0>:d    16:w
        shl (8|M0)               r26.0<1>:d    r53.0<1;1,0>:d    16:w               {Compacted,$11.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r83.3<0;1,0>:ud   r83.4<0;1,0>:ud
(W)     shl (1|M0)               r4.7<1>:d     r41.7<0;1,0>:d    16:w               {F@7}
(W)     shl (1|M0)               r24.1<1>:d    r43.7<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r22.0<1>:f    r12.0<1;0>:f      r27.0<1;0>:f      r8.4<0>:f        {Compacted}
(W)     shl (1|M0)               r24.0<1>:d    r11.7<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r17.0<1>:f    r14.0<1;0>:f      r27.0<1;0>:f      r5.1<0>:f        {Compacted}
(W)     shl (1|M0)               r8.1<1>:d     r49.7<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r19.0<1>:f    acc1.0<1;0>:f     r27.0<1;0>:f      r4.3<0>:f        {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r47.7<0;1,0>:d    16:w               {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     r27.0<1;0>:f      r5.3<0>:f        {Compacted}
        mad (8|M0)               r18.0<1>:f    r32.0<1;0>:f      r27.0<1;0>:f      r5.2<0>:f        {Compacted}
(W)     shl (1|M0)               r8.2<1>:d     r51.7<0;1,0>:d    16:w               {F@7}
        mad (8|M0)               r12.0<1>:f    acc3.0<1;0>:f     r27.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r13.0<1>:f    r3.0<1;0>:f       r27.0<1;0>:f      r4.5<0>:f        {Compacted,I@7}
(W)     and (1|M0)               r5.5<1>:d     r49.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.4<1>:d     r47.7<0;1,0>:d    -65536:d
        and (8|M0)               r23.0<1>:d    r53.0<1;1,0>:d    -65536:d
(W)     and (1|M0)               r8.3<1>:d     r39.7<0;1,0>:d    -65536:d
(W)     and (1|M0)               r5.0<1>:d     r41.7<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r14.0<1>:f    r22.0<1;0>:f      r26.0<1;0>:f      r4.6<0>:f        {Compacted}
        mad (8|M0)               r28.0<1>:f    acc2.0<1;0>:f     r26.0<1;0>:f      r4.7<0>:f        {Compacted,I@7}
(W)     and (1|M0)               r5.1<1>:d     r11.7<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r9.0<1>:f     r17.0<1;0>:f      r26.0<1;0>:f      r24.0<0>:f       {Compacted,I@7}
(W)     and (1|M0)               r4.3<1>:d     r51.7<0;1,0>:d    -65536:d               {F@7}
(W)     and (1|M0)               r5.3<1>:d     r45.7<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               r30.0<1>:f    r19.0<1;0>:f      r26.0<1;0>:f      r8.0<0>:f        {Compacted,I@7}
(W)     and (1|M0)               r5.2<1>:d     r43.7<0;1,0>:d    -65536:d               {F@7}
        mad (8|M0)               acc0.0<1>:f   r18.0<1;0>:f      r26.0<1;0>:f      r24.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r15.0<1;0>:f      r26.0<1;0>:f      r24.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r12.0<1;0>:f      r26.0<1;0>:f      r8.1<0>:f        {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r13.0<1;0>:f      r26.0<1;0>:f      r8.2<0>:f        {Compacted,A@7}
        mad (8|M0)               r88.0<1>:f    r14.0<1;0>:f      r23.0<1;0>:f      r8.3<0>:f        {Compacted,A@6}
        mad (8|M0)               r89.0<1>:f    r28.0<1;0>:f      r23.0<1;0>:f      r5.0<0>:f        {Compacted,A@5}
        mad (8|M0)               r90.0<1>:f    r9.0<1;0>:f       r23.0<1;0>:f      r5.1<0>:f        {Compacted,A@4}
        mad (8|M0)               r91.0<1>:f    acc0.0<1;0>:f     r23.0<1;0>:f      r5.2<0>:f        {Compacted,I@1}
        mad (8|M0)               r92.0<1>:f    acc2.0<1;0>:f     r23.0<1;0>:f      r5.3<0>:f        {Compacted}
        mad (8|M0)               r93.0<1>:f    r30.0<1;0>:f      r23.0<1;0>:f      r5.4<0>:f        {Compacted,F@7}
        mad (8|M0)               r94.0<1>:f    acc3.0<1;0>:f     r23.0<1;0>:f      r5.5<0>:f        {Compacted}
        mad (8|M0)               r95.0<1>:f    acc1.0<1;0>:f     r23.0<1;0>:f      r4.3<0>:f        {Compacted}
(f1.1)  goto.b (8|M0)                        L9304                  L1184
L9304:
        join (8|M0)                          L9448
L9320:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r83.5<0;1,0>:ud   r75.2<0;1,0>:ud
        add (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r92.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    r95.0<1;1,0>:f   {Compacted,F@7}
(~f0.1) goto (8|M0)                          L9448                  L9448
L9416:
(W)     mov (1|M0)               r83.3<1>:d    r83.5<0;1,0>:d
(W)     jmpi                                 L1064
L9448:
        join (8|M0)                          L16232
L9464:
        shl (8|M0)               r3.0<1>:d     r79.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r6.1<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r75.4<0;1,0>:ud   r5.7<0;1,0>:ud
(W)     add (1|M0)               r4.3<1>:d     r5.6<0;1,0>:d     r75.4<0;1,0>:d
        send.ugm (8|M0)          r8       r3      null:0  a0.0        0x22100B00           {ExBSO,A@3,$12} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r124.0<1>:d   r8.0<2;1,0>:uw                   {$12.dst}
        shl (8|M0)               r124.0<1>:d   r124.0<1;1,0>:d   16:w               {Compacted,I@1}
(~f1.1) goto (8|M0)                          L10360                  L10360
L9584:
        add (8|M0)               r8.0<1>:f     r87.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted,A@2}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r75.2<0;1,0>:uw
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mach (1|M0)              r3.0<1>:d     r4.3<0;1,0>:d     r75.1<0;1,0>:d
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@2}
        add (8|M0)               r60.0<1>:d    r3.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r24.0<1>:d    acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L9880                  L9880
L9688:
        shl (8|M0)               r8.0<1>:d     r60.0<1;1,0>:d    1:w               {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r24.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$13.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r11.0<1>:w    r11.0<2;1,0>:w                   {I@1}
        goto (8|M0)                          L9880                  L10280
L9880:
        join (8|M0)                          L10280
L9896:
        shr (8|M0)               r32.0<1>:ud   r24.0<1;1,0>:ud   16:w
        and (8|M0)               r23.0<1>:d    r32.0<1;1,0>:d    32767:w               {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r23.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f1.0)  goto (8|M0)                          L10216                  L10216
L9960:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r23.0<1;1,0>:ud   0x40FF:uw
(f0.1)  goto (8|M0)                          L10152                  L10152
L9992:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r24.0<1;1,0>:d    0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r23.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r11.0<1>:w    r10.0<2;1,0>:w                   {$14.dst}
        goto (8|M0)                          L10152                  L10280
L10152:
        join (8|M0)                          L10216
L10168:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r24.0<1;1,0>:d    0:w
(~f1.1) sel (8|M0)               r11.0<1>:w    r32.0<2;1,0>:w    0:w
        goto (8|M0)                          L10216                  L10280
L10216:
        join (8|M0)                          L10280
L10232:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r23.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r3.0<1>:w     r32.0<2;1,0>:w    -128:w
(~f1.0) sel (8|M0)               r11.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
L10280:
        join (8|M0)                          L10360
L10296:
        shl (8|M0)               r3.0<1>:d     r60.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r11.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L10360:
        join (8|M0)                          L16232
L10376:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r83.2<0;1,0>:ud   r5.7<0;1,0>:ud
(~f0.1) goto (8|M0)                          L11184                  L11184
L10408:
        add (8|M0)               r8.0<1>:f     r86.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted,$15.src}
(W)     add3 (1|M0)              r3.0<1>:d     r5.6<0;0>:d       r75.4<0;0>:d      1:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r59.0<1>:d    r5.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r22.0<1>:d    acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L10704                  L10704
L10512:
        shl (8|M0)               r8.0<1>:d     r59.0<1;1,0>:d    1:w               {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r22.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$0.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r11.0<1>:w    r11.0<2;1,0>:w                   {I@1}
        goto (8|M0)                          L10704                  L11104
L10704:
        join (8|M0)                          L11104
L10720:
        shr (8|M0)               r31.0<1>:ud   r22.0<1;1,0>:ud   16:w
        and (8|M0)               r21.0<1>:d    r31.0<1;1,0>:d    32767:w               {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r21.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f1.1)  goto (8|M0)                          L11040                  L11040
L10784:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r21.0<1;1,0>:ud   0x40FF:uw
(f1.0)  goto (8|M0)                          L10976                  L10976
L10816:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r22.0<1;1,0>:d    0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r21.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r11.0<1>:w    r10.0<2;1,0>:w                   {$1.dst}
        goto (8|M0)                          L10976                  L11104
L10976:
        join (8|M0)                          L11040
L10992:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r22.0<1;1,0>:d    0:w
(~f0.1) sel (8|M0)               r11.0<1>:w    r31.0<2;1,0>:w    0:w
        goto (8|M0)                          L11040                  L11104
L11040:
        join (8|M0)                          L11104
L11056:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r21.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r3.0<1>:w     r31.0<2;1,0>:w    -128:w
(~f1.1) sel (8|M0)               r11.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
L11104:
        join (8|M0)                          L11184
L11120:
        shl (8|M0)               r3.0<1>:d     r59.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r11.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L11184:
        join (8|M0)                          L16232
L11200:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r83.1<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.0) goto (8|M0)                          L12016                  L12016
L11232:
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M0)               r8.0<1>:f     r85.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted,$15.src}
(W)     add3 (1|M0)              r3.0<1>:d     r5.6<0;0>:d       r75.4<0;0>:d      2:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r58.0<1>:d    r5.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r20.0<1>:d    acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L11536                  L11536
L11344:
        shl (8|M0)               r8.0<1>:d     r58.0<1;1,0>:d    1:w               {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r20.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$4.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r11.0<1>:w    r11.0<2;1,0>:w                   {I@1}
        goto (8|M0)                          L11536                  L11936
L11536:
        join (8|M0)                          L11936
L11552:
        shr (8|M0)               r30.0<1>:ud   r20.0<1;1,0>:ud   16:w
        and (8|M0)               r19.0<1>:d    r30.0<1;1,0>:d    32767:w               {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r19.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f0.1)  goto (8|M0)                          L11872                  L11872
L11616:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r19.0<1;1,0>:ud   0x40FF:uw
(f1.1)  goto (8|M0)                          L11808                  L11808
L11648:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r20.0<1;1,0>:d    0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r11.0<1>:w    r10.0<2;1,0>:w                   {$5.dst}
        goto (8|M0)                          L11808                  L11936
L11808:
        join (8|M0)                          L11872
L11824:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r20.0<1;1,0>:d    0:w
(~f1.0) sel (8|M0)               r11.0<1>:w    r30.0<2;1,0>:w    0:w
        goto (8|M0)                          L11872                  L11936
L11872:
        join (8|M0)                          L11936
L11888:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r19.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r3.0<1>:w     r30.0<2;1,0>:w    -128:w
(~f0.1) sel (8|M0)               r11.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
L11936:
        join (8|M0)                          L12016
L11952:
        shl (8|M0)               r3.0<1>:d     r58.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r11.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L12016:
        join (8|M0)                          L16232
L12032:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r83.0<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.1) goto (8|M0)                          L12856                  L12856
L12064:
        sync.allrd                           ($2,$6)
        add (8|M0)               r8.0<1>:f     r84.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted,$15.src}
(W)     add3 (1|M0)              r3.0<1>:d     r5.6<0;0>:d       r75.4<0;0>:d      3:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r57.0<1>:d    r5.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r18.0<1>:d    acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L12376                  L12376
L12184:
        shl (8|M0)               r8.0<1>:d     r57.0<1;1,0>:d    1:w               {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r18.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$7.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r11.0<1>:w    r11.0<2;1,0>:w                   {I@1}
        goto (8|M0)                          L12376                  L12776
L12376:
        join (8|M0)                          L12776
L12392:
        shr (8|M0)               r29.0<1>:ud   r18.0<1;1,0>:ud   16:w
        and (8|M0)               r17.0<1>:d    r29.0<1;1,0>:d    32767:w               {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f1.0)  goto (8|M0)                          L12712                  L12712
L12456:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r17.0<1;1,0>:ud   0x40FF:uw
(f0.1)  goto (8|M0)                          L12648                  L12648
L12488:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r18.0<1;1,0>:d    0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r17.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r11.0<1>:w    r10.0<2;1,0>:w                   {$8.dst}
        goto (8|M0)                          L12648                  L12776
L12648:
        join (8|M0)                          L12712
L12664:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r18.0<1;1,0>:d    0:w
(~f1.1) sel (8|M0)               r11.0<1>:w    r29.0<2;1,0>:w    0:w
        goto (8|M0)                          L12712                  L12776
L12712:
        join (8|M0)                          L12776
L12728:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r3.0<1>:w     r29.0<2;1,0>:w    -128:w
(~f1.0) sel (8|M0)               r11.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
L12776:
        join (8|M0)                          L12856
L12792:
        shl (8|M0)               r3.0<1>:d     r57.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r11.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L12856:
        join (8|M0)                          L16232
L12872:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r75.7<0;1,0>:ud   r5.7<0;1,0>:ud
(~f0.1) goto (8|M0)                          L13696                  L13696
L12904:
        sync.allrd                           ($2,$6,$9)
        add (8|M0)               r8.0<1>:f     r82.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted,$15.src}
(W)     add3 (1|M0)              r3.0<1>:d     r5.6<0;0>:d       r75.4<0;0>:d      4:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r56.0<1>:d    r5.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r16.0<1>:d    acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L13216                  L13216
L13024:
        shl (8|M0)               r8.0<1>:d     r56.0<1;1,0>:d    1:w               {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r16.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$10.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r11.0<1>:w    r11.0<2;1,0>:w                   {I@1}
        goto (8|M0)                          L13216                  L13616
L13216:
        join (8|M0)                          L13616
L13232:
        shr (8|M0)               r28.0<1>:ud   r16.0<1;1,0>:ud   16:w
        and (8|M0)               r15.0<1>:d    r28.0<1;1,0>:d    32767:w               {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r15.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f1.1)  goto (8|M0)                          L13552                  L13552
L13296:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r15.0<1;1,0>:ud   0x40FF:uw
(f1.0)  goto (8|M0)                          L13488                  L13488
L13328:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r16.0<1;1,0>:d    0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r15.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r11.0<1>:w    r10.0<2;1,0>:w                   {$11.dst}
        goto (8|M0)                          L13488                  L13616
L13488:
        join (8|M0)                          L13552
L13504:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r16.0<1;1,0>:d    0:w
(~f0.1) sel (8|M0)               r11.0<1>:w    r28.0<2;1,0>:w    0:w
        goto (8|M0)                          L13552                  L13616
L13552:
        join (8|M0)                          L13616
L13568:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r15.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r3.0<1>:w     r28.0<2;1,0>:w    -128:w
(~f1.1) sel (8|M0)               r11.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
L13616:
        join (8|M0)                          L13696
L13632:
        shl (8|M0)               r3.0<1>:d     r56.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r11.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L13696:
        join (8|M0)                          L16232
L13712:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r75.6<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.0) goto (8|M0)                          L14536                  L14536
L13744:
        sync.allrd                           ($2,$6,$9,$12)
        add (8|M0)               r8.0<1>:f     r81.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted,$15.src}
(W)     add3 (1|M0)              r3.0<1>:d     r5.6<0;0>:d       r75.4<0;0>:d      5:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r55.0<1>:d    r5.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r14.0<1>:d    acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L14056                  L14056
L13864:
        shl (8|M0)               r8.0<1>:d     r55.0<1;1,0>:d    1:w               {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r14.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$13.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r11.0<1>:w    r11.0<2;1,0>:w                   {I@1}
        goto (8|M0)                          L14056                  L14456
L14056:
        join (8|M0)                          L14456
L14072:
        shr (8|M0)               r27.0<1>:ud   r14.0<1;1,0>:ud   16:w
        and (8|M0)               r13.0<1>:d    r27.0<1;1,0>:d    32767:w               {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r13.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f0.1)  goto (8|M0)                          L14392                  L14392
L14136:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0x40FF:uw
(f1.1)  goto (8|M0)                          L14328                  L14328
L14168:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r14.0<1;1,0>:d    0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r13.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r11.0<1>:w    r10.0<2;1,0>:w                   {$14.dst}
        goto (8|M0)                          L14328                  L14456
L14328:
        join (8|M0)                          L14392
L14344:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r14.0<1;1,0>:d    0:w
(~f1.0) sel (8|M0)               r11.0<1>:w    r27.0<2;1,0>:w    0:w
        goto (8|M0)                          L14392                  L14456
L14392:
        join (8|M0)                          L14456
L14408:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r13.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r3.0<1>:w     r27.0<2;1,0>:w    -128:w
(~f0.1) sel (8|M0)               r11.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
L14456:
        join (8|M0)                          L14536
L14472:
        shl (8|M0)               r3.0<1>:d     r55.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r11.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L14536:
        join (8|M0)                          L16232
L14552:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r75.5<0;1,0>:ud   r5.7<0;1,0>:ud
(~f1.1) goto (8|M0)                          L15376                  L15376
L14584:
        sync.allrd                           ($0,$2,$6,$9,$12)
        add (8|M0)               r8.0<1>:f     r80.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted,$15.src}
(W)     add3 (1|M0)              r3.0<1>:d     r5.6<0;0>:d       r75.4<0;0>:d      6:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r35.0<1>:d    r5.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L14896                  L14896
L14704:
        shl (8|M0)               r8.0<1>:d     r35.0<1;1,0>:d    1:w               {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r11.0<1;1,0>:d    -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$1.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r12.0<1>:w    r11.0<2;1,0>:w                   {I@1}
        goto (8|M0)                          L14896                  L15296
L14896:
        join (8|M0)                          L15296
L14912:
        shr (8|M0)               r26.0<1>:ud   r11.0<1;1,0>:ud   16:w
        and (8|M0)               r9.0<1>:d     r26.0<1;1,0>:d    32767:w               {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0x3B00:uw              {I@1}
(f1.0)  goto (8|M0)                          L15232                  L15232
L14976:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    0x40FF:uw
(f0.1)  goto (8|M0)                          L15168                  L15168
L15008:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r11.0<1;1,0>:d    0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r12.0<1>:w    r10.0<2;1,0>:w                   {$4.dst}
        goto (8|M0)                          L15168                  L15296
L15168:
        join (8|M0)                          L15232
L15184:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r11.0<1;1,0>:d    0:w
(~f1.1) sel (8|M0)               r12.0<1>:w    r26.0<2;1,0>:w    0:w
        goto (8|M0)                          L15232                  L15296
L15232:
        join (8|M0)                          L15296
L15248:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0x100:uw
        add (8|M0)               r3.0<1>:w     r26.0<2;1,0>:w    -128:w
(~f1.0) sel (8|M0)               r12.0<1>:w    r3.0<1;1,0>:w     0:w               {I@1}
L15296:
        join (8|M0)                          L15376
L15312:
        shl (8|M0)               r3.0<1>:d     r35.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r12.0<1;1,0>:uw                  {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L15376:
        join (8|M0)                          L16232
L15392:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r75.3<0;1,0>:ud   r5.7<0;1,0>:ud
(~f0.1) goto (8|M0)                          L16232                  L19432
L15424:
        sync.allrd                           ($0,$2,$5,$6,$9,$12)
        add (8|M0)               r8.0<1>:f     r78.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted,$15.src}
(W)     add3 (1|M0)              r3.0<1>:d     r5.6<0;0>:d       r75.4<0;0>:d      7:w
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {Compacted}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r34.0<1>:d    r5.0<0;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r8.0<1>:d     acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
(f0.0)  goto (8|M0)                          L15736                  L15736
L15544:
        and (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     -65536:d               {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r8.0<1>:d     r34.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$7.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r5.0<1>:w     r11.0<2;1,0>:w                   {I@1}
        goto (8|M0)                          L15736                  L16136
L15736:
        join (8|M0)                          L16136
L15752:
        shr (8|M0)               r25.0<1>:ud   r8.0<1;1,0>:ud    16:w
        and (8|M0)               r127.0<1>:d   r25.0<1;1,0>:d    32767:w               {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r127.0<1;1,0>:ud  0x3B00:uw              {I@1}
(f1.1)  goto (8|M0)                          L16072                  L16072
L15816:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.0<1;1,0>:ud  0x40FF:uw
(f1.0)  goto (8|M0)                          L16008                  L16008
L15848:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r8.0<1;1,0>:d     0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r127.0<1;1,0>:d   acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:w     r10.0<2;1,0>:w                   {$8.dst}
        goto (8|M0)                          L16008                  L16136
L16008:
        join (8|M0)                          L16072
L16024:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r8.0<1;1,0>:d     0:w
(~f0.1) sel (8|M0)               r5.0<1>:w     r25.0<2;1,0>:w    0:w
        goto (8|M0)                          L16072                  L16136
L16072:
        join (8|M0)                          L16136
L16088:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r127.0<1;1,0>:ud  0x100:uw
        add (8|M0)               r3.0<1>:w     r25.0<2;1,0>:w    -128:w
(~f1.1) sel (8|M0)               r5.0<1>:w     r3.0<1;1,0>:w     0:w               {I@1}
L16136:
        join (8|M0)                          L16232
L16152:
        shl (8|M0)               r3.0<1>:d     r34.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r5.0<1;1,0>:uw                   {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        goto (8|M0)                          L16232                  L19432
L16232:
        join (8|M0)                          L19432
L16248:
(W)     shl (1|M0)               r7.1<1>:d     r75.0<0;1,0>:d    2:w               {Compacted,$3.dst}
        sync.allrd                           ($0,$2,$5,$6,$9,$10,$12)
(W)     shl (1|M0)               r3.0<1>:d     r73.1<0;1,0>:d    3:w               {Compacted,$15.src}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r7.1<0;1,0>:ud    r75.2<0;1,0>:ud  {I@2}
        add3 (8|M0)              r99.0<1>:d    r3.0<0;0>:d       r54.0<1;0>:d      r4.0<0>:d        {I@2}
(f1.0)  goto (8|M0)                          L16440                  L16440
L16328:
        mov (8|M0)               r123.0<1>:ud  0x0:ud
        mov (8|M0)               r122.0<1>:ud  0x0:ud
        mov (8|M0)               r121.0<1>:ud  0x0:ud
        mov (8|M0)               r120.0<1>:ud  0x0:ud
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L16440                  L17264
L16440:
        join (8|M0)                          L17264
L16456:
        mov (8|M0)               r104.0<1>:ud  0x0:ud                              {F@1}
        mov (8|M0)               r105.0<1>:ud  0x0:ud
        mov (8|M0)               r106.0<1>:ud  0x0:ud
        mov (8|M0)               r112.0<1>:ud  0x0:ud
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted,I@7}
        mov (8|M0)               r121.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r122.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r123.0<1>:f   0.0:f                               {Compacted}
L16552:
(W)     or (1|M0)                r3.0<1>:d     r7.1<0;1,0>:d     1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r75.2<0;1,0>:uw
(W)     or (1|M0)                r3.1<1>:d     r7.1<0;1,0>:d     2:w               {Compacted}
(W)     or (1|M0)                r3.2<1>:d     r7.1<0;1,0>:d     3:w
(W)     mach (1|M0)              r5.0<1>:d     r7.1<0;1,0>:d     r75.1<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r75.2<0;1,0>:uw  {Compacted,I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mach (1|M0)              r8.0<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r75.2<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r9.0<1>:d     r3.1<0;1,0>:d     r75.1<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r3.2<0;1,0>:d     r75.2<0;1,0>:uw  {I@7}
(W)     shl (1|M0)               r11.0<1>:ud   r7.1<0;1,0>:d     2:w
(W)     mach (1|M0)              r10.0<1>:d    r3.2<0;1,0>:d     r75.1<0;1,0>:d
(W)     send.ugm (1|M0)          r16      r11     null:0  a0.0        0x2210B500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r99.0<1;1,0>:d
        add (8|M0)               acc2.0<1>:d   r8.0<0;1,0>:d     r99.0<1;1,0>:d
        add (8|M0)               r14.0<1>:d    r9.0<0;1,0>:d     r99.0<1;1,0>:d   {Compacted}
        add (8|M0)               r15.0<1>:d    r10.0<0;1,0>:d    r99.0<1;1,0>:d   {Compacted,I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   2:w
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   2:w
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r3       r12     null:0  a0.0        0x22100500           {ExBSO,A@4,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r17      r13     null:0  a0.0        0x22100500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r8       r14     null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r9       r15     null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     add (1|M0)               r7.1<1>:d     r7.1<0;1,0>:d     32:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.1<0;1,0>:ud    r75.2<0;1,0>:ud  {I@1}
(W)     mov (4|M0)               r4.3<1>:d     r16.0<1;1,0>:d                   {$11.dst}
(W)     shl (1|M0)               r4.7<1>:d     r4.3<0;1,0>:d     16:w               {I@1}
(W)     and (1|M0)               r5.0<1>:d     r4.3<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r5.1<1>:d     r4.4<0;1,0>:d     16:w
(W)     and (1|M0)               r5.2<1>:d     r4.4<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r5.3<1>:d     r4.5<0;1,0>:d     16:w
(W)     and (1|M0)               r5.4<1>:d     r4.5<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r5.5<1>:d     r4.6<0;1,0>:d     16:w
(W)     and (1|M0)               r12.0<1>:d    r4.6<0;1,0>:d     -65536:d               {$12.src}
        shl (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     16:w               {Compacted,$12.dst}
        and (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     -65536:d
        shl (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    16:w               {Compacted,$13.dst}
        and (8|M0)               r19.0<1>:d    r17.0<1;1,0>:d    -65536:d
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted,$14.dst}
        and (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     -65536:d               {$15.src}
        shl (8|M0)               r22.0<1>:d    r9.0<1;1,0>:d     16:w               {Compacted,$15.dst}
        and (8|M0)               r3.0<1>:d     r9.0<1;1,0>:d     -65536:d
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r10.0<1;0>:f      r4.7<0>:f        {Compacted,A@1}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     r11.0<1;0>:f      r5.0<0>:f        {Compacted,I@7}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     r18.0<1;0>:f      r5.1<0>:f        {Compacted,I@6}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r19.0<1;0>:f      r5.2<0>:f        {Compacted,I@5}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r14.0<1;0>:f      r5.3<0>:f        {Compacted,I@4}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r15.0<1;0>:f      r5.4<0>:f        {Compacted,I@3}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r22.0<1;0>:f      r5.5<0>:f        {Compacted,I@2}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r3.0<1;0>:f       r12.0<0>:f       {Compacted,I@1}
(f0.1)  goto.b (8|M0)                        L17264                  L16552
L17264:
        join (8|M0)                          L19432
L17280:
(W)     shl (1|M0)               r4.3<1>:d     r75.0<0;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r98.0<1>:d    r54.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r4.3<0;1,0>:d     r98.0<1;1,0>:d   {Compacted,A@1}
        add3 (8|M0)              r8.0<1>:d     r4.3<0;0>:d       r98.0<1;0>:d      32:w
        send.slm (8|M0)          null     r3      r123:1  0x0            0x02000504           {A@2,$0} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r9.0<1>:d     r4.3<0;0>:d       r98.0<1;0>:d      64:w
        add3 (8|M0)              r10.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      96:w
        add3 (8|M0)              r11.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      128:w
        add3 (8|M0)              r12.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      160:w
        add3 (8|M0)              r13.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      192:w
        add3 (8|M0)              r3.0<1>:d     r4.3<0;0>:d       r98.0<1;0>:d      224:w               {$0.src}
        send.slm (8|M0)          null     r8      r122:1  0x0            0x02000504           {A@7,$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r121:1  0x0            0x02000504           {A@6,$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r10     r120:1  0x0            0x02000504           {A@5,$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r112:1  0x0            0x02000504           {A@4,$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r12     r106:1  0x0            0x02000504           {A@3,$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r13     r105:1  0x0            0x02000504           {A@2,$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r104:1  0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r8       r73     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r14.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r14.10<1>:ub  r73.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     shl (1|M0)               r5.0<1>:d     r75.0<0;1,0>:d    5:w               {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M0)               r9.0<1>:d     r5.0<0;1,0>:d     r98.0<1;1,0>:d   {Compacted,I@1}
        add3 (8|M0)              r10.0<1>:d    r5.0<0;0>:d       r98.0<1;0>:d      256:w               {$4.src}
        add3 (8|M0)              r11.0<1>:d    r5.0<0;0>:d       r98.0<1;0>:d      512:w               {$5.src}
        add3 (8|M0)              r12.0<1>:d    r5.0<0;0>:d       r98.0<1;0>:d      768:w               {$6.src}
        add3 (8|M0)              r13.0<1>:d    r5.0<0;0>:d       r98.0<1;0>:d      1024:w               {$7.src}
        add3 (8|M0)              r15.0<1>:d    r5.0<0;0>:d       r98.0<1;0>:d      1280:w
        add3 (8|M0)              r3.0<1>:d     r5.0<0;0>:d       r98.0<1;0>:d      1536:w               {$8.src}
        add3 (8|M0)              r8.0<1>:d     r5.0<0;0>:d       r98.0<1;0>:d      1792:w
        send.slm (8|M0)          r16      r9      null:0  0x0            0x02100500           {A@7,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r10     null:0  0x0            0x02100500           {A@7,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.src}
        send.slm (8|M0)          r14      r11     null:0  0x0            0x02100500           {A@6,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r18      r12     null:0  0x0            0x02100500           {A@5,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r19      r13     null:0  0x0            0x02100500           {A@4,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r20      r15     null:0  0x0            0x02100500           {A@3,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r3      null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r8      null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
(W)     send.slm (1|M0)          r10      r73     null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r11.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r11.10<1>:ub  r73.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r10.0<1;1,0>:ud                  {$4.dst}
(W)     send.gtwy (1|M0)         null     r11     null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        add (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r9      r19:1   0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r3       r73     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r8.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r8.10<1>:ub   r73.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r8      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (eq)f0.1   null<1>:w     r2.0<1;1,0>:w     0:w
(~f0.1) goto (8|M0)                          L19432                  L19432
L18248:
        shl (8|M0)               r3.0<1>:d     r99.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r6.1<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        add (8|M0)               r9.0<1>:d     r98.0<1;1,0>:d    32:w               {Compacted,$6.src}
        add (8|M0)               r10.0<1>:d    r98.0<1;1,0>:d    64:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        send.ugm (8|M0)          r8       r3      null:0  a0.0        0x22100B00           {ExBSO,A@3,$9} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        add (8|M0)               r11.0<1>:d    r98.0<1;1,0>:d    96:w               {Compacted,$5.src}
        add (8|M0)               r12.0<1>:d    r98.0<1;1,0>:d    128:w               {Compacted}
        add (8|M0)               r13.0<1>:d    r98.0<1;1,0>:d    160:w               {Compacted}
        add (8|M0)               r14.0<1>:d    r98.0<1;1,0>:d    192:w               {Compacted}
        add (8|M0)               r15.0<1>:d    r98.0<1;1,0>:d    224:w               {Compacted}
        send.slm (8|M0)          r16      r98     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r9      null:0  0x0            0x02100500           {A@7,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r18      r10     null:0  0x0            0x02100500           {A@6,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r19      r11     null:0  0x0            0x02100500           {A@5,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r20      r12     null:0  0x0            0x02100500           {A@4,$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r3       r13     null:0  0x0            0x02100500           {A@3,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r14     null:0  0x0            0x02100500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r15     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:d     r75.2<0;1,0>:uw
(W)     mach (1|M0)              r5.0<1>:d     r5.6<0;1,0>:d     r75.1<0;1,0>:d
        sync.allwr                           ($10,$14)
        add (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,A@1}
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
        add (8|M0)               r33.0<1>:d    r5.0<0;1,0>:d     r99.0<1;1,0>:d   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               acc2.0<1>:d   r8.0<2;1,0>:uw                   {A@2}
        shl (8|M0)               r9.0<1>:d     acc2.0<1;1,0>:d   16:w
        add (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,I@1}
        shr (8|M0)               r10.0<1>:ud   r20.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r126.0<1>:d   acc0.0<1;0>:d     r20.0<1;0>:d      32767:w
(f0.0)  goto (8|M0)                          L18952                  L18952
L18760:
        shl (8|M0)               r8.0<1>:d     r33.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r126.0<1;1,0>:d   -65536:d
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$2.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r2.0<1>:w     r11.0<2;1,0>:w                   {I@1}
        goto (8|M0)                          L18952                  L19352
L18952:
        join (8|M0)                          L19352
L18968:
        shr (8|M0)               r12.0<1>:ud   r126.0<1;1,0>:ud  16:w
        and (8|M0)               r125.0<1>:d   r12.0<1;1,0>:d    32767:w               {I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r125.0<1;1,0>:ud  0x3B00:uw              {I@1}
(f0.0)  goto (8|M0)                          L19288                  L19288
L19032:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r125.0<1;1,0>:ud  0x40FF:uw
(f1.1)  goto (8|M0)                          L19224                  L19224
L19064:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r126.0<1;1,0>:d   0:w
(W)     mov (1|M0)               r3.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r125.0<1;1,0>:d   acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r2.0<1>:w     r10.0<2;1,0>:w                   {$4.dst}
        goto (8|M0)                          L19224                  L19352
L19224:
        join (8|M0)                          L19288
L19240:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r126.0<1;1,0>:d   0:w
(~f1.0) sel (8|M0)               r2.0<1>:w     r12.0<2;1,0>:w    0:w
        goto (8|M0)                          L19288                  L19352
L19288:
        join (8|M0)                          L19352
L19304:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r125.0<1;1,0>:ud  0x100:uw
        add (8|M0)               r3.0<1>:w     r12.0<2;1,0>:w    -128:w
(~f0.1) sel (8|M0)               r2.0<1>:w     r3.0<1;1,0>:w     0:w               {I@1}
L19352:
        join (8|M0)                          L19432
L19368:
        shl (8|M0)               r3.0<1>:d     r33.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:uw                   {I@4}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r8:1    a0.0        0x22000B04           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L19432:
        join (8|M0)                          L19448
L19448:
(W)     mov (8|M0)               r127.0<1>:f   r73.0<1;1,0>:f                   {Compacted,$3.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L19472:
(W)     mov (16|M0)              null<1>:ud    0x9E172226:ud
(W)     mov (16|M0)              null<1>:ud    0x4D0C38C2:ud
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
