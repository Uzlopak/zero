// SIMD8 lanes are adjacent output channels. Read the original FP32 mel pitch across chunk boundaries.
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
(W)     mov (8|M0)               r21.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r25.0<1>:d    r21.7<0;1,0>:d    1:w               {Compacted,A@1}
(W)     shl (1|M0)               r7.1<1>:d     r21.6<0;1,0>:d    1:w               {$3.dst}
(W)     add (1|M0)               r7.3<1>:d     r25.0<0;1,0>:d    -1:w               {Compacted,I@2}
(W)     add (1|M0)               r7.2<1>:d     r7.1<0;1,0>:d     -1:w               {I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r7.3<0;1,0>:ud    0x64:uw              {I@2}
(W)     add3 (1|M0)              r7.5<1>:d     r5.7<0;0>:d       r25.0<0;0>:d      -1:w               {$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r7.2<0;1,0>:d     r5.12<0;1,0>:uw  {I@3}
(W)     mul (1|M0)               r2.0<1>:d     r21.1<0;1,0>:d    96:w               {Compacted,$0.dst}
(W&f1.0) cmp (8|M0)   (lt)f1.0   null<1>:ud    r7.2<0;1,0>:ud    0x80:uw
(W)     mach (1|M0)              r3.0<1>:d     r7.2<0;1,0>:d     r5.6<0;1,0>:d    {$1.dst}
        add3 (8|M0)              r24.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@3}
(W)     add (1|M0)               r7.4<1>:d     r3.0<0;1,0>:d     r5.7<0;1,0>:d    {I@2}
(W&f1.0) cmp (8|M0)   (lt)f1.0   null<1>:ud    r7.5<0;1,0>:ud    r5.6<0;1,0>:ud
(~f1.0) goto (8|M0)                          L752                  L752
L520:
(W)     add (1|M0)               r2.0<1>:d     r7.4<0;1,0>:d     r7.3<0;1,0>:d    {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@2}
        mad (8|M0)               r11.0<1>:d    r6.0<0;0>:d       r24.0<1;0>:d      18:w
(W)     send.ugm (1|M0)          r10      r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r12      r11     null:0  a0.0        0x22100B00           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     shr (1|M0)               r13.0<1>:ud   r10.0<0;1,0>:ud   16:w               {$4.dst}
(W)     and (1|M0)               r16.0<1>:d    r13.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r17.0<1>:d    r10.0<0;0>:d      r16.0<0;0>:d      32767:w               {I@1}
        mov (8|M0)               acc0.0<1>:d   r12.0<2;1,0>:uw                  {$5.dst}
(W)     and (1|M0)               r19.0<1>:d    r17.0<0;1,0>:d    -65536:d               {I@2}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   16:w
        mul (8|M0)               acc0.0<1>:f   r19.0<0;1,0>:f    r18.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r22.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L752                  L776
L752:
        join (8|M0)                          L776
L768:
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
L776:
        join (8|M0)                          L792
L792:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r25.0<0;1,0>:ud   0x64:uw
(W)     add (1|M0)               r7.6<1>:d     r5.7<0;1,0>:d     r25.0<0;1,0>:d
(W&f0.1) cmp (8|M0)   (lt)f0.1   null<1>:ud    r7.2<0;1,0>:ud    0x80:uw
(W&f0.1) cmp (8|M0)   (lt)f0.1   null<1>:ud    r7.6<0;1,0>:ud    r5.6<0;1,0>:ud   {I@2}
(~f0.1) goto (8|M0)                          L1096                  L1096
L872:
(W)     add (1|M0)               r2.0<1>:d     r7.4<0;1,0>:d     r25.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@2}
        mul (8|M0)               acc0.0<1>:d   r24.0<1;1,0>:d    18:w               {Compacted,A@2}
(W)     send.ugm (1|M0)          r10      r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add3 (8|M0)              r13.0<1>:d    r6.0<0;0>:d       acc0.0<1;0>:d     2:w
        send.ugm (8|M0)          r14      r13     null:0  a0.0        0x22100B00           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     shr (1|M0)               r15.0<1>:ud   r10.0<0;1,0>:ud   16:w               {$6.dst}
(W)     and (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r17.0<1>:d    r10.0<0;0>:d      r16.0<0;0>:d      32767:w               {I@1}
        mov (8|M0)               acc0.0<1>:d   r14.0<2;1,0>:uw                  {$7.dst}
(W)     and (1|M0)               r19.0<1>:d    r17.0<0;1,0>:d    -65536:d               {I@2}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   16:w
        mul (8|M0)               acc0.0<1>:f   r19.0<0;1,0>:f    r18.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@2}
L1096:
        join (8|M0)                          L1112
L1112:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r25.0<0;1,0>:ud   0x64:uw
(W)     add3 (1|M0)              r23.0<1>:d    r5.7<0;0>:d       r25.0<0;0>:d      1:w
(W)     add (1|M0)               r7.7<1>:d     r25.0<0;1,0>:d    1:w               {Compacted}
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r7.2<0;1,0>:ud    0x80:uw
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r23.0<0;1,0>:ud   r5.6<0;1,0>:ud   {I@3}
(~f0.0) goto (8|M0)                          L1432                  L1432
L1200:
(W)     add (1|M0)               r2.0<1>:d     r7.4<0;1,0>:d     r7.7<0;1,0>:d    {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@2}
        mul (8|M0)               acc0.0<1>:d   r24.0<1;1,0>:d    18:w               {Compacted,A@1}
(W)     send.ugm (1|M0)          r10      r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add3 (8|M0)              r13.0<1>:d    r6.0<0;0>:d       acc0.0<1;0>:d     4:w
        send.ugm (8|M0)          r14      r13     null:0  a0.0        0x22100B00           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     shr (1|M0)               r15.0<1>:ud   r10.0<0;1,0>:ud   16:w               {$8.dst}
(W)     and (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r17.0<1>:d    r10.0<0;0>:d      r16.0<0;0>:d      32767:w               {I@1}
        mov (8|M0)               acc0.0<1>:d   r14.0<2;1,0>:uw                  {$9.dst}
(W)     and (1|M0)               r19.0<1>:d    r17.0<0;1,0>:d    -65536:d               {I@2}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   16:w
        mul (8|M0)               acc0.0<1>:f   r19.0<0;1,0>:f    r18.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    acc0.0<1;1,0>:f
L1432:
        join (8|M0)                          L1448
L1448:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.3<0;1,0>:ud    0x64:uw
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r5.12<0;1,0>:uw  {A@1}
(W)     mach (1|M0)              r2.0<1>:d     r7.1<0;1,0>:d     r5.6<0;1,0>:d
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r7.1<0;1,0>:ud    0x80:uw
(W)     add (1|M0)               r23.1<1>:d    r2.0<0;1,0>:d     r5.7<0;1,0>:d    {I@2}
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r7.5<0;1,0>:ud    r5.6<0;1,0>:ud
(~f0.0) goto (8|M0)                          L1792                  L1792
L1560:
(W)     add (1|M0)               r2.0<1>:d     r23.1<0;1,0>:d    r7.3<0;1,0>:d    {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@2}
        mul (8|M0)               acc0.0<1>:d   r24.0<1;1,0>:d    18:w               {Compacted}
(W)     send.ugm (1|M0)          r10      r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add3 (8|M0)              r13.0<1>:d    r6.0<0;0>:d       acc0.0<1;0>:d     6:w
        send.ugm (8|M0)          r14      r13     null:0  a0.0        0x22100B00           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     shr (1|M0)               r15.0<1>:ud   r10.0<0;1,0>:ud   16:w               {$10.dst}
(W)     and (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r17.0<1>:d    r10.0<0;0>:d      r16.0<0;0>:d      32767:w               {I@1}
        mov (8|M0)               acc0.0<1>:d   r14.0<2;1,0>:uw                  {$11.dst}
(W)     and (1|M0)               r19.0<1>:d    r17.0<0;1,0>:d    -65536:d               {I@2}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   16:w
        mul (8|M0)               acc0.0<1>:f   r19.0<0;1,0>:f    r18.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    acc0.0<1;1,0>:f
L1792:
        join (8|M0)                          L1808
L1808:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r25.0<0;1,0>:ud   0x64:uw
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r25.0<0;1,0>:ud   0x64:uw
(W&f1.1) cmp (8|M0)   (lt)f1.1   null<1>:ud    r7.1<0;1,0>:ud    0x80:uw
(W&f1.0) cmp (8|M0)   (lt)f1.0   null<1>:ud    r7.1<0;1,0>:ud    0x80:uw
(W&f1.1) cmp (8|M0)   (lt)f1.1   null<1>:ud    r7.6<0;1,0>:ud    r5.6<0;1,0>:ud
(~f1.1) goto (8|M0)                          L2128                  L2128
L1904:
(W)     add (1|M0)               r2.0<1>:d     r23.1<0;1,0>:d    r25.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@2}
        mul (8|M0)               acc0.0<1>:d   r24.0<1;1,0>:d    18:w               {Compacted,A@1}
(W)     send.ugm (1|M0)          r10      r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add3 (8|M0)              r13.0<1>:d    r6.0<0;0>:d       acc0.0<1;0>:d     8:w
        send.ugm (8|M0)          r14      r13     null:0  a0.0        0x22100B00           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     shr (1|M0)               r15.0<1>:ud   r10.0<0;1,0>:ud   16:w               {$12.dst}
(W)     and (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r17.0<1>:d    r10.0<0;0>:d      r16.0<0;0>:d      32767:w               {I@1}
        mov (8|M0)               acc0.0<1>:d   r14.0<2;1,0>:uw                  {$13.dst}
(W)     and (1|M0)               r19.0<1>:d    r17.0<0;1,0>:d    -65536:d               {I@2}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   16:w
        mul (8|M0)               acc0.0<1>:f   r19.0<0;1,0>:f    r18.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    acc0.0<1;1,0>:f
L2128:
        join (8|M0)                          L2144
L2144:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r23.0<0;1,0>:ud   r5.6<0;1,0>:ud
(W)     mov (1|M0)               r2.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     and (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw    r2.0<0;1,0>:uw   {I@1}
(~f0.1) goto (8|M0)                          L2432                  L2432
L2200:
(W)     add (1|M0)               r2.0<1>:d     r23.1<0;1,0>:d    r7.7<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@2}
        mul (8|M0)               acc0.0<1>:d   r24.0<1;1,0>:d    18:w               {Compacted,A@1}
(W)     send.ugm (1|M0)          r10      r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add3 (8|M0)              r13.0<1>:d    r6.0<0;0>:d       acc0.0<1;0>:d     10:w
        send.ugm (8|M0)          r14      r13     null:0  a0.0        0x22100B00           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     shr (1|M0)               r15.0<1>:ud   r10.0<0;1,0>:ud   16:w               {$14.dst}
(W)     and (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r17.0<1>:d    r10.0<0;0>:d      r16.0<0;0>:d      32767:w               {I@1}
        mov (8|M0)               acc0.0<1>:d   r14.0<2;1,0>:uw                  {$15.dst}
(W)     and (1|M0)               r19.0<1>:d    r17.0<0;1,0>:d    -65536:d               {I@2}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   16:w
        mul (8|M0)               acc0.0<1>:f   r19.0<0;1,0>:f    r18.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    acc0.0<1;1,0>:f
L2432:
        join (8|M0)                          L2448
L2448:
(W)     add (1|M0)               r2.0<1>:d     r7.1<0;1,0>:d     1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,A@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r23.2<1>:d    r3.0<0;1,0>:d     r5.7<0;1,0>:d    {I@1}
(~f0.0) goto (8|M0)                          L2736                  L2736
L2504:
(W)     add (1|M0)               r2.0<1>:d     r23.2<0;1,0>:d    r7.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@2}
        mul (8|M0)               acc0.0<1>:d   r24.0<1;1,0>:d    18:w               {Compacted}
(W)     send.ugm (1|M0)          r10      r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add3 (8|M0)              r13.0<1>:d    r6.0<0;0>:d       acc0.0<1;0>:d     12:w
        send.ugm (8|M0)          r14      r13     null:0  a0.0        0x22100B00           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     shr (1|M0)               r15.0<1>:ud   r10.0<0;1,0>:ud   16:w               {$0.dst}
(W)     and (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r17.0<1>:d    r10.0<0;0>:d      r16.0<0;0>:d      32767:w               {I@1}
        mov (8|M0)               acc0.0<1>:d   r14.0<2;1,0>:uw                  {$1.dst}
(W)     and (1|M0)               r19.0<1>:d    r17.0<0;1,0>:d    -65536:d               {I@2}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   16:w
        mul (8|M0)               acc0.0<1>:f   r19.0<0;1,0>:f    r18.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    acc0.0<1;1,0>:f
L2736:
        join (8|M0)                          L2752
L2752:
(~f1.1) goto (8|M0)                          L2992                  L2992
L2768:
(W)     add (1|M0)               r2.0<1>:d     r23.2<0;1,0>:d    r25.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@2}
        mul (8|M0)               acc0.0<1>:d   r24.0<1;1,0>:d    18:w               {Compacted,A@1}
(W)     send.ugm (1|M0)          r10      r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add3 (8|M0)              r13.0<1>:d    r6.0<0;0>:d       acc0.0<1;0>:d     14:w
        send.ugm (8|M0)          r14      r13     null:0  a0.0        0x22100B00           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     shr (1|M0)               r15.0<1>:ud   r10.0<0;1,0>:ud   16:w               {$2.dst}
(W)     and (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r17.0<1>:d    r10.0<0;0>:d      r16.0<0;0>:d      32767:w               {I@1}
        mov (8|M0)               acc0.0<1>:d   r14.0<2;1,0>:uw                  {$3.dst}
(W)     and (1|M0)               r19.0<1>:d    r17.0<0;1,0>:d    -65536:d               {I@2}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   16:w
        mul (8|M0)               acc0.0<1>:f   r19.0<0;1,0>:f    r18.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    acc0.0<1;1,0>:f
L2992:
        join (8|M0)                          L3008
L3008:
(~f0.1) goto (8|M0)                          L3256                  L3256
L3024:
(W)     add (1|M0)               r2.0<1>:d     r23.2<0;1,0>:d    r7.7<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@2}
        mul (8|M0)               acc0.0<1>:d   r24.0<1;1,0>:d    18:w               {Compacted,A@1}
(W)     send.ugm (1|M0)          r10      r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add3 (8|M0)              r13.0<1>:d    r6.0<0;0>:d       acc0.0<1;0>:d     16:w
        send.ugm (8|M0)          r14      r13     null:0  a0.0        0x22100B00           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     shr (1|M0)               r15.0<1>:ud   r10.0<0;1,0>:ud   16:w               {$4.dst}
(W)     and (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r17.0<1>:d    r10.0<0;0>:d      r16.0<0;0>:d      32767:w               {I@1}
        mov (8|M0)               acc0.0<1>:d   r14.0<2;1,0>:uw                  {$5.dst}
(W)     and (1|M0)               r19.0<1>:d    r17.0<0;1,0>:d    -65536:d               {I@2}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   16:w
        mul (8|M0)               acc0.0<1>:f   r19.0<0;1,0>:f    r18.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    acc0.0<1;1,0>:f
L3256:
        join (8|M0)                          L3272
L3272:
        shl (8|M0)               r2.0<1>:d     r24.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        add (8|M0)               r2.0<1>:d     r6.1<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100B00           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               acc0.0<1>:d   r3.0<2;1,0>:uw                   {A@1}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   16:w
        add (8|M0)               r5.0<1>:f     r22.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,I@1}
        shr (8|M0)               r10.0<1>:ud   r5.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r26.0<1>:d    acc0.0<1;0>:d     r5.0<1;0>:d       32767:w
        shr (8|M0)               r27.0<1>:ud   r26.0<1;1,0>:ud   16:w               {I@1}
        and (8|M0)               r28.0<1>:d    r27.0<1;1,0>:d    32767:w               {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r28.0<1;1,0>:ud   0x3B00:uw              {I@1}
(f1.1)  goto (8|M0)                          L3728                  L3728
L3472:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r28.0<1;1,0>:ud   0x40FF:uw
(f1.0)  goto (8|M0)                          L3664                  L3664
L3504:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r26.0<1;1,0>:d    0:w
(W)     mov (1|M0)               r2.0<1>:hf    0x600:hf
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               acc0.0<1>:d   r28.0<1;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              r9.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       -30208:w               {I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r29.0<1>:w    r10.0<2;1,0>:w                   {$7.dst}
        goto (8|M0)                          L3664                  L3792
L3664:
        join (8|M0)                          L3728
L3680:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r26.0<1;1,0>:d    0:w
(~f0.1) sel (8|M0)               r29.0<1>:w    r27.0<2;1,0>:w    0:w
        goto (8|M0)                          L3728                  L3792
L3728:
        join (8|M0)                          L3792
L3744:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r28.0<1;1,0>:ud   0x100:uw
        add (8|M0)               r2.0<1>:w     r27.0<2;1,0>:w    -128:w
(~f0.0) sel (8|M0)               r29.0<1>:w    r2.0<1;1,0>:w     0:w               {I@1}
L3792:
        join (8|M0)                          L3808
L3808:
(W)     shl (1|M0)               r2.0<1>:d     r21.7<0;1,0>:d    6:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r21.6<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r5.0<1>:ud    r29.0<1;1,0>:uw
        mad (8|M0)               acc0.0<1>:d   r24.0<1;0>:d      r3.0<0;0>:d       480:w               {I@2}
(W)     mov (8|M0)               r127.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   1:w
        add (8|M0)               r4.0<1>:d     r6.3<0;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r5:1    a0.0        0x22000B04           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L3944:
(W)     mov (16|M0)              null<1>:ud    0x5F5E057B:ud
(W)     mov (16|M0)              null<1>:ud    0xB36EFA53:ud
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
