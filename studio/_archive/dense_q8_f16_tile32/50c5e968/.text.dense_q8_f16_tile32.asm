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
(W)     mov (8|M0)               r91.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r92.6<1>:f    r91.6<0;1,0>:f                   {A@1}
(W)     shr (1|M0)               r92.1<1>:ud   r5.3<0;1,0>:ud    5:w               {$2.dst}
(W)     mov (1|M0)               r92.2<1>:d    r91.8<0;1,0>:ub
(W)     shl (1|M0)               r92.3<1>:d    r92.6<0;1,0>:d    3:w               {F@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r92.1<0;1,0>:ud   r92.2<0;1,0>:ud  {I@2}
(W)     shl (1|M0)               r92.0<1>:d    r91.1<0;1,0>:d    4:w               {Compacted}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     add (1|M0)               r2.0<1>:d     r5.2<0;1,0>:d     -r92.3<0;1,0>:d  {I@3}
(W)     add (1|M0)               r92.4<1>:d    r92.0<0;1,0>:d    8:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r92.5<1>:ud   r2.0<0;1,0>:ud    0x8:uw              {I@2}
(f0.0)  goto (8|M0)                          L712                  L712
L440:
        mov (8|M0)               r67.0<1>:d    0:w
        mov (8|M0)               r68.0<1>:d    0:w
        mov (8|M0)               r69.0<1>:d    0:w
        mov (8|M0)               r70.0<1>:d    0:w
        mov (8|M0)               r71.0<1>:d    0:w
        mov (8|M0)               r72.0<1>:d    0:w
        mov (8|M0)               r73.0<1>:d    0:w
        mov (8|M0)               r74.0<1>:d    0:w
        mov (8|M0)               r59.0<1>:d    0:w
        mov (8|M0)               r60.0<1>:d    0:w
        mov (8|M0)               r61.0<1>:d    0:w
        mov (8|M0)               r62.0<1>:d    0:w
        mov (8|M0)               r63.0<1>:d    0:w
        mov (8|M0)               r64.0<1>:d    0:w
        mov (8|M0)               r65.0<1>:d    0:w
        mov (8|M0)               r66.0<1>:d    0:w
        goto (8|M0)                          L712                  L5008
L712:
        join (8|M0)                          L5008
L728:
        mov (8|M0)               r3.0<1>:w     0x76543210:v                               {$1.dst}
(W)     add (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d     -1:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:w                    {I@2}
(W)     and (1|M0)               r5.0<1>:d     r92.6<0;1,0>:d    536870911:d
        add (8|M0)               r7.0<1>:d     r92.0<0;1,0>:d    acc0.0<1;1,0>:d
(W)     shl (1|M0)               r5.1<1>:d     r5.3<0;1,0>:d     2:w
(W)     shr (1|M0)               r11.0<1>:ud   r5.3<0;1,0>:ud    2:w
        add3 (8|M0)              r4.0<1>:d     r92.0<0;0>:d      acc0.0<1;0>:d     8:w
        sel (8|M0)    (lt)f0.0   r8.0<1>:ud    r7.0<1;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@4}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r5.2<0;1,0>:uw   {Compacted,I@4}
        sel (8|M0)    (lt)f0.0   r9.0<1>:ud    r4.0<1;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@3}
(W)     mach (1|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r11.0<0;1,0>:uw  {Compacted,I@4}
        mach (8|M0)              r3.0<1>:d     r8.0<1;1,0>:d     r11.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r92.2<0;1,0>:uw  {Compacted}
        mach (8|M0)              r112.0<1>:d   r8.0<1;1,0>:d     r92.1<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     r11.0<0;1,0>:uw  {Compacted,I@6}
(W)     shl (1|M0)               r6.5<1>:d     r92.2<0;1,0>:d    7:w
        mach (8|M0)              r2.0<1>:d     r9.0<1;1,0>:d     r11.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     r92.2<0;1,0>:uw  {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r6.6<1>:d     r92.2<0;1,0>:d
        shl (8|M0)               r110.0<1>:d   r3.0<1;1,0>:d     2:w               {Compacted,I@7}
(W)     add (1|M0)               r6.5<1>:d     r10.0<0;1,0>:d    r6.5<0;1,0>:d    {I@5}
        mach (8|M0)              r111.0<1>:d   r9.0<1;1,0>:d     r92.1<0;1,0>:d   {Compacted}
        shl (8|M0)               r109.0<1>:d   r2.0<1;1,0>:d     2:w               {Compacted,I@6}
L1136:
(W)     shl (1|M0)               r2.0<1>:d     r6.5<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.1<1>:d     r2.0<0;1,0>:d     256:w               {Compacted,I@2}
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    r3.1<0;1,0>:ud                   {I@1}
(W)     mov (1|M0)               a0.2<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r6.6<0;1,0>:d     5:w               {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw
(W)     add (1|M0)               r23.0<1>:ud   r5.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     send.ugm (1|M0)          r7       r3      null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r15      r5      null:0  a0.0        0x2240E500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r11      r4      null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r19      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add (8|M0)               r4.0<1>:d     r2.0<0;1,0>:d     r110.0<1;1,0>:d  {Compacted,$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r42      r4      null:0  a0.2        0x22804500           {ExBSO,A@2,$7} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
(W)     add (1|M0)               r32.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw
(W)     add (1|M0)               r41.0<1>:ud   r5.0<0;1,0>:ud    0x80:uw
(W)     send.ugm (1|M0)          r24      r3      null:0  a0.0        0x2240E500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r28      r32     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r33      r5      null:0  a0.0        0x2240E500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r37      r41     null:0  a0.0        0x2240E500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:d   r112.0<1;1,0>:d   r6.6<0;1,0>:d
        add (8|M0)               r23.0<1>:d    r2.0<0;1,0>:d     r109.0<1;1,0>:d  {Compacted,$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r50.0<1>:d    acc0.0<1;1,0>:d   1:w
        send.ugm (8|M0)          r51      r23     null:0  a0.2        0x22804500           {ExBSO,A@3,$12} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        add (8|M0)               r50.0<1>:d    r5.7<0;1,0>:d     r50.0<1;1,0>:d   {Compacted,I@1}
        add (8|M0)               acc0.0<1>:d   r111.0<1;1,0>:d   r6.6<0;1,0>:d
        sync.allrd                           ($3,$8)
        send.ugm (8|M0)          r3       r50     null:0  a0.0        0x22100B00           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        shl (8|M0)               r32.0<1>:d    acc0.0<1;1,0>:d   1:w               {$9.src}
(W)     add (1|M0)               r6.7<1>:d     r6.6<0;1,0>:d     8:w
        add (8|M0)               r32.0<1>:d    r5.7<0;1,0>:d     r32.0<1;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r6.7<0;1,0>:ud    r92.1<0;1,0>:ud  {I@2}
        sync.nop                             null                             {Compacted,$11.src}
        send.ugm (8|M0)          r41      r32     null:0  a0.0        0x22100B00           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r59.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$3.dst}
        mov (8|M0)               r71.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r60.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r67.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r63.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r63.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r2.0<4>:ub    r42.1<4;1,0>:ub                  {$7.dst}
        mov (8|M0)               r23.0<4>:ub   r42.2<4;1,0>:ub                  {$12.src}
        mov (8|M0)               r32.0<4>:ub   r42.3<4;1,0>:ub                  {$14.src}
        mov (8|M0)               r4.0<2>:hf    r2.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r75.0<1>:f    r24.0<1;1,0>:f                   {Compacted,$8.dst}
        mov (8|M0)               r76.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r7.0<1>:f     r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<2>:hf   r23.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r2.0<4>:ub    r43.3<4;1,0>:ub                  {F@5}
        mov (8|M0)               r24.0<2>:hf   r32.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r25.0<4>:ub   r43.1<4;1,0>:ub                  {F@3}
        mov (8|M0)               r23.0<4>:ub   r44.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r15.0<2>:hf   r42.0<4;1,0>:b
        mov (8|M0)               r77.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r78.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r76.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.1<2>:uw   r24.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r15.1<2>:uw   r4.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r27.0<4>:ub   r43.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r26.0<2>:hf   r25.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r24.0<2>:hf   r23.0<4;1,0>:b                   {A@3}
        mov (8|M0)               r4.0<2>:hf    r2.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r25.0<4>:ub   r44.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r23.0<4>:ub   r45.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r2.0<4>:ub    r45.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r72.0<1>:f    r18.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r64.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r65.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r79.0<1>:f    r28.0<1;1,0>:f                   {Compacted,$9.dst}
        mov (8|M0)               r77.0<1>:f    r28.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r18.0<2>:hf   r27.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r64.0<1>:f    r17.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r65.0<1>:f    r19.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r28.0<4>:ub   r44.2<4;1,0>:ub                  {F@4}
        mov (8|M0)               r18.1<2>:uw   r4.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r27.0<4>:ub   r45.2<4;1,0>:ub
        mov (8|M0)               r17.0<2>:hf   r43.0<4;1,0>:b
        mov (8|M0)               r19.0<2>:hf   r44.0<4;1,0>:b
        mov (8|M0)               r4.0<2>:hf    r2.0<4;1,0>:b                    {A@2}
        mov (8|M0)               r17.1<2>:uw   r26.0<2;1,0>:uw                  {A@3}
        mov (8|M0)               r19.1<2>:uw   r24.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r26.0<2>:hf   r25.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r24.0<2>:hf   r23.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r61.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r62.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r66.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r60.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r73.0<1>:f    r20.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r74.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r61.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r62.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r66.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r20.0<2>:hf   r28.0<4;1,0>:b
        mov (8|M0)               r22.0<2>:hf   r27.0<4;1,0>:b
        mov (8|M0)               r21.0<2>:hf   r45.0<4;1,0>:b
        mov (8|M0)               r20.1<2>:uw   r26.0<2;1,0>:uw                  {A@3}
        mov (8|M0)               r22.1<2>:uw   r24.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r21.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r2.0<4>:ub    r46.3<4;1,0>:ub
        sync.nop                             null                             {Compacted,A@2}
        dpas.8x8 (8|M0)          r83:f         null:f            r15:hf            r59.0:hf         {$15}
        mov (8|M0)               r25.0<4>:ub   r46.1<4;1,0>:ub
        mov (8|M0)               r69.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r23.0<4>:ub   r47.1<4;1,0>:ub
        mov (8|M0)               r4.0<2>:hf    r2.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r12.0<1>:f    r36.0<1;1,0>:f                   {Compacted,$10.dst}
        mov (8|M0)               r26.0<2>:hf   r25.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r2.0<4>:ub    r48.1<4;1,0>:ub                  {F@3}
        mov (8|M0)               r36.0<4>:ub   r46.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r25.0<4>:ub   r47.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r80.0<1>:f    r29.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r29.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r28.0<2>:hf   r46.0<4;1,0>:b
        mov (8|M0)               r27.0<4>:ub   r47.2<4;1,0>:ub
        mov (8|M0)               r24.0<2>:hf   r23.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r29.0<2>:hf   r36.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r28.1<2>:uw   r26.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r23.0<4>:ub   r48.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r29.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r26.0<2>:hf   r25.0<4;1,0>:b                   {A@3}
        mov (8|M0)               r4.0<2>:hf    r2.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r25.0<4>:ub   r49.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r2.0<4>:ub    r49.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r68.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r81.0<1>:f    r30.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r82.0<1>:f    r31.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r32.0<2>:hf   r48.0<4;1,0>:b
        mov (8|M0)               r78.0<1>:f    r30.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r36.0<4>:ub   r48.2<4;1,0>:ub
        mov (8|M0)               r10.0<1>:f    r31.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r32.1<2>:uw   r4.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r30.0<2>:hf   r47.0<4;1,0>:b
        mov (8|M0)               r31.0<2>:hf   r27.0<4;1,0>:b
        mov (8|M0)               r4.0<2>:hf    r2.0<4;1,0>:b                    {A@1}
        mov (8|M0)               r30.1<2>:uw   r24.0<2;1,0>:uw                  {A@3}
        mov (8|M0)               r31.1<2>:uw   r26.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r27.0<4>:ub   r49.2<4;1,0>:ub
        mov (8|M0)               r24.0<2>:hf   r23.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r26.0<2>:hf   r25.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r70.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r79.0<1>:d    r33.0<1;1,0>:d
        mov (8|M0)               r11.0<1>:d    r34.0<1;1,0>:d
        mov (8|M0)               r80.0<1>:d    r35.0<1;1,0>:d
        mov (8|M0)               r33.0<2>:hf   r36.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r34.0<2>:hf   r49.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r35.0<2>:hf   r27.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r33.1<2>:uw   r24.0<2;1,0>:uw                  {A@3}
        mov (8|M0)               r34.1<2>:uw   r26.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r35.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r81.0<1>:d    r37.0<1;1,0>:d                   {$11.dst}
        sync.nop                             null                             {Compacted,A@2}
        dpas.8x8 (8|M0)          r83:f         r83:f             r28:hf            r67.0:hf         {$15}
        mov (8|M0)               r82.0<1>:d    r39.0<1;1,0>:d
        mov (8|M0)               r2.0<4>:ub    r51.1<4;1,0>:ub                  {$12.dst}
        mov (8|M0)               r4.0<4>:ub    r51.2<4;1,0>:ub
        mov (8|M0)               r23.0<1>:uw   r3.0<2;1,0>:uw                   {$13.dst}
        mov (8|M0)               r3.0<2>:hf    r2.0<4;1,0>:b                    {A@1}
        mov (8|M0)               r43.0<2>:hf   r4.0<4;1,0>:b
        mov (8|M0)               r2.0<4>:ub    r52.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r4.0<4>:ub    r53.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r42.0<2>:hf   r51.0<4;1,0>:b
        mov (8|M0)               r13.0<1>:d    r38.0<1;1,0>:d
        dpas.8x8 (8|M0)          r83:f         r83:f             r15:hf            r75.0:hf         {$15}
        mov (8|M0)               r15.0<4>:ub   r51.3<4;1,0>:ub                  {$15.src}
        mov (8|M0)               r17.0<4>:ub   r52.1<4;1,0>:ub
        mov (8|M0)               r14.0<1>:d    r40.0<1;1,0>:d
        mov (8|M0)               r42.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r19.0<4>:ub   r52.2<4;1,0>:ub
        mov (8|M0)               r16.0<2>:hf   r15.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r18.0<2>:hf   r17.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r3.0<2>:hf    r2.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r15.0<2>:hf   r4.0<4;1,0>:b
        mov (8|M0)               r17.0<4>:ub   r53.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r2.0<4>:ub    r54.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r4.0<4>:ub    r54.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r44.0<2>:hf   r52.0<4;1,0>:b
        mov (8|M0)               r46.0<2>:hf   r53.0<4;1,0>:b
        mov (8|M0)               r45.0<2>:hf   r19.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r43.1<2>:uw   r16.0<2;1,0>:uw
        dpas.8x8 (8|M0)          r83:f         r83:f             r28:hf            r7.0:hf          {$15}
        mov (8|M0)               r44.1<2>:uw   r18.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r46.1<2>:uw   r15.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r45.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r19.0<4>:ub   r54.2<4;1,0>:ub
        mov (8|M0)               r16.0<4>:ub   r53.2<4;1,0>:ub
        mov (8|M0)               r18.0<2>:hf   r17.0<4;1,0>:b                   {A@5}
        mov (8|M0)               r15.0<2>:hf   r4.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r3.0<2>:hf    r2.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r48.0<2>:hf   r54.0<4;1,0>:b
        mov (8|M0)               r49.0<2>:hf   r19.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r47.0<2>:hf   r16.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r48.1<2>:uw   r3.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r49.1<2>:uw   r15.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r47.1<2>:uw   r18.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r2.0<4>:ub    r55.3<4;1,0>:ub
        sync.nop                             null                             {Compacted,I@2}
        dpas.8x8 (8|M0)          r28:f         null:f            r42:hf            r59.0:hf         {$0}
        mov (8|M0)               r16.0<4>:ub   r55.1<4;1,0>:ub
        mov (8|M0)               r4.0<4>:ub    r56.1<4;1,0>:ub
        mov (8|M0)               r18.0<4>:ub   r55.2<4;1,0>:ub
        mov (8|M0)               r3.0<2>:hf    r2.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r17.0<2>:hf   r16.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r2.0<4>:ub    r57.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r16.0<4>:ub   r56.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:hf
        mov (8|M0)               r20.0<2>:hf   r55.0<4;1,0>:b
        mov (8|M0)               r19.0<4>:ub   r56.2<4;1,0>:ub
        mov (8|M0)               r15.0<2>:hf   r4.0<4;1,0>:b                    {I@5}
        mov (8|M0)               r21.0<2>:hf   r18.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r20.1<2>:uw   r17.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r4.0<4>:ub    r57.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r21.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r17.0<2>:hf   r16.0<4;1,0>:b                   {A@3}
        mov (8|M0)               r3.0<2>:hf    r2.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r16.0<4>:ub   r58.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r2.0<4>:ub    r58.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r22.0<2>:hf   r56.0<4;1,0>:b
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc0.0<1;0>:f     r83.0<1>:f       {Compacted,$15.dst}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc0.0<1;0>:f     r84.0<1>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc0.0<1;0>:f     r85.0<1>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     acc0.0<1;0>:f     r88.0<1>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     acc0.0<1;0>:f     r89.0<1>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r90.0<1>:f       {Compacted}
        mov (8|M0)               r23.0<2>:hf   r19.0<4;1,0>:b
        mov (8|M0)               r18.0<4>:ub   r57.2<4;1,0>:ub
        mov (8|M0)               r22.1<2>:uw   r15.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r24.0<2>:hf   r57.0<4;1,0>:b
        mov (8|M0)               r23.1<2>:uw   r17.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r19.0<4>:ub   r58.2<4;1,0>:ub
        mov (8|M0)               r15.0<2>:hf   r4.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r24.1<2>:uw   r3.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r17.0<2>:hf   r16.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r3.0<2>:hf    r2.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r26.0<2>:hf   r58.0<4;1,0>:b
        mov (8|M0)               r25.0<2>:hf   r18.0<4;1,0>:b
        mov (8|M0)               r27.0<2>:hf   r19.0<4;1,0>:b
        mov (8|M0)               r26.1<2>:uw   r17.0<2;1,0>:uw                  {A@3}
        mov (8|M0)               r25.1<2>:uw   r15.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r27.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r4.0<1>:uw    r41.0<2;1,0>:uw                  {$14.dst}
        sync.nop                             null                             {Compacted,A@2}
        dpas.8x8 (8|M0)          r28:f         r28:f             r20:hf            r67.0:hf         {$0}
        mov (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:hf                   {I@1}
        dpas.8x8 (8|M0)          r28:f         r28:f             r42:hf            r75.0:hf         {$0}
        dpas.8x8 (8|M0)          r28:f         r28:f             r20:hf            r7.0:hf          {$0}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r28.0<1>:f       {Compacted,$0.dst}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc0.0<1;0>:f     r29.0<1>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r30.0<1>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc0.0<1;0>:f     r31.0<1>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r32.0<1>:f       {Compacted}
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      acc0.0<1;0>:f     r33.0<1>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc0.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc0.0<1;0>:f     r35.0<1>:f       {Compacted}
(~f1.1) goto (8|M0)                          L4800                  L4800
L4752:
(W)     add (1|M0)               r6.5<1>:d     r6.5<0;1,0>:d     1024:w
(W)     mov (1|M0)               r6.6<1>:d     r6.7<0;1,0>:d
(W)     jmpi                                 L1136
L4800:
        join (8|M0)                          L5008
L4816:
        mov (8|M0)               r67.0<1>:ud   r108.0<1;1,0>:ud
        mov (8|M0)               r68.0<1>:ud   r106.0<1;1,0>:ud
        mov (8|M0)               r69.0<1>:ud   r105.0<1;1,0>:ud
        mov (8|M0)               r70.0<1>:ud   r104.0<1;1,0>:ud
        mov (8|M0)               r71.0<1>:ud   r103.0<1;1,0>:ud
        mov (8|M0)               r72.0<1>:ud   r102.0<1;1,0>:ud
        mov (8|M0)               r73.0<1>:ud   r101.0<1;1,0>:ud
        mov (8|M0)               r74.0<1>:ud   r100.0<1;1,0>:ud
        mov (8|M0)               r59.0<1>:f    r107.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r60.0<1>:f    r99.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r61.0<1>:f    r98.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r62.0<1>:f    r97.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r63.0<1>:f    r96.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r64.0<1>:f    r95.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r65.0<1>:f    r94.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r66.0<1>:f    r93.0<1;1,0>:f                   {Compacted,F@7}
L5008:
        join (8|M0)                          L5024
L5024:
(W)     shl (1|M0)               r2.0<1>:d     r92.2<0;1,0>:d    9:w               {Compacted}
        mov (8|M0)               r4.0<1>:f     r67.0<1;1,0>:f                   {Compacted,I@7}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     268435456:d               {I@1}
        mov (8|M0)               r7.0<1>:f     r68.0<1;1,0>:f                   {Compacted}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x0200B704           {A@1,$2} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r9.0<1>:f     r69.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<1>:f    r70.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r71.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r5.0<1>:d     r2.0<0;1,0>:d     268435488:d
(W)     or (1|M0)                r8.0<1>:d     r2.0<0;1,0>:d     268435520:d
(W)     or (1|M0)                r10.0<1>:d    r2.0<0;1,0>:d     268435552:d
(W)     or (1|M0)                r12.0<1>:d    r2.0<0;1,0>:d     268435584:d
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     268435616:d               {$2.src}
        mov (8|M0)               r4.0<1>:f     r72.0<1;1,0>:f                   {Compacted}
(W)     send.slm (1|M0)          null     r5      r7:1    0x0            0x0200B704           {A@5,$3} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r8      r9:1    0x0            0x0200B704           {A@4,$4} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x0200B704           {A@3,$5} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r12     r13:1   0x0            0x0200B704           {A@2,$6} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x0200B704           {A@1,$7} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     or (1|M0)                r5.0<1>:d     r2.0<0;1,0>:d     268435648:d               {$3.src}
        mov (8|M0)               r7.0<1>:f     r73.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r8.0<1>:d     r2.0<0;1,0>:d     268435680:d               {$4.src}
        mov (8|M0)               r9.0<1>:f     r74.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r10.0<1>:d    r2.0<0;1,0>:d     268435712:d               {$5.src}
        mov (8|M0)               r11.0<1>:f    r59.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r12.0<1>:d    r2.0<0;1,0>:d     268435744:d               {$6.src}
        mov (8|M0)               r13.0<1>:f    r60.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     268435776:d               {$7.src}
        mov (8|M0)               r4.0<1>:f     r61.0<1;1,0>:f                   {Compacted}
(W)     send.slm (1|M0)          null     r5      r7:1    0x0            0x0200B704           {A@5,$8} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r8      r9:1    0x0            0x0200B704           {A@4,$9} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x0200B704           {A@3,$10} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r12     r13:1   0x0            0x0200B704           {A@2,$11} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x0200B704           {A@1,$12} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     or (1|M0)                r5.0<1>:d     r2.0<0;1,0>:d     268435808:d               {$8.src}
        mov (8|M0)               r7.0<1>:f     r62.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r8.0<1>:d     r2.0<0;1,0>:d     268435840:d               {$9.src}
        mov (8|M0)               r9.0<1>:f     r63.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r10.0<1>:d    r2.0<0;1,0>:d     268435872:d               {$10.src}
        mov (8|M0)               r11.0<1>:f    r64.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r12.0<1>:d    r2.0<0;1,0>:d     268435904:d               {$11.src}
        mov (8|M0)               r13.0<1>:f    r65.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     268435936:d               {$12.src}
        mov (8|M0)               r4.0<1>:f     r66.0<1;1,0>:f                   {Compacted}
(W)     send.slm (1|M0)          null     r5      r7:1    0x0            0x0200B704           {A@5,$13} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r8      r9:1    0x0            0x0200B704           {A@4,$14} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x0200B704           {A@3,$15} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r12     r13:1   0x0            0x0200B704           {A@2,$0} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x0200B704           {A@1,$1} // wr:1+1, rd:0; store.slm.d64x4t.a32
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.slm (1|M0)          r7       r91     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r14.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r14.10<1>:ub  r91.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r7.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        shr (8|M0)               r8.0<1>:ud    r1.0<1;1,0>:uw    3:w               {$14.src}
        and (8|M0)               r117.0<1>:d   r1.0<1;1,0>:uw    7:w
        add (8|M0)               r116.0<1>:d   r92.3<0;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@2}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r8.0<1;1,0>:ud    r92.5<0;1,0>:ud
(W)     mul (8|M0)               acc0.0<1>:d   r116.0<1;1,0>:d   r5.8<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r116.0<1>:d   r116.0<1;1,0>:d   r5.4<0;1,0>:d    {Compacted}
        shl (8|M0)               r113.0<1>:d   r1.0<1;1,0>:uw    2:w
(W)     mov (1|M0)               r92.2<1>:f    0xB5BFBE8E:f
(W)     mov (1|M0)               r92.1<1>:f    0xBF317200:f
        add (8|M0)               r118.0<1>:d   r116.0<1;1,0>:d   r92.0<0;1,0>:d   {Compacted,I@2}
(~f0.0) goto (8|M0)                          L6976                  L6976
L5920:
        or (8|M0)                r2.0<1>:d     r113.0<1;1,0>:d   268435456:d               {I@3}
        add (8|M0)               r4.0<1>:d     r113.0<1;1,0>:d   268435968:d               {$1.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r7       r4      null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r8.0<1>:d     r113.0<1;1,0>:d   268436480:d
        add (8|M0)               r10.0<1>:d    r113.0<1;1,0>:d   268436992:d               {$15.src}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r13.0<1>:d    r113.0<1;1,0>:d   268437504:d               {$0.src}
        add (8|M0)               r15.0<1>:d    r113.0<1;1,0>:d   268438016:d
        sync.nop                             null                             {Compacted,$3.src}
        send.slm (8|M0)          r14      r13     null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r2       r15     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r16.0<1>:d    r113.0<1;1,0>:d   268438528:d
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r4       r16     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r17.0<1>:d    r113.0<1;1,0>:d   268439040:d
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r8       r17     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$8.dst}
        or (8|M0)                r120.0<1>:d   r92.0<0;1,0>:d    r117.0<1;1,0>:d  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$9.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r120.0<1;1,0>:ud  r5.5<0;1,0>:ud   {I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               r115.0<1>:f   acc0.0<1;1,0>:f   r5.6<0;1,0>:f    {Compacted}
(~f1.0) goto (8|M0)                          L6752                  L6752
L6320:
        mul (8|M0)               acc0.0<1>:f   r115.0<1;1,0>:f   -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r115.0<1;1,0>:f   105.0:f
        rndz (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r115.0<1;1,0>:f   -105.0:f
        mad (8|M0)               acc0.0<1>:f   -r115.0<1;0>:f    r3.0<1;0>:f       r92.1<0>:f       {Compacted,F@2}
        math.exp (8|M0)          r8.0<1>:f     r3.0<1;1,0>:f                    {$12}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r92.2<0>:f       {Compacted}
(W)     mov (1|M0)               r5.0<1>:f     0x4F800000:f                               {Compacted}
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
(W)     mov (1|M0)               r6.10<1>:hf   0x1:hf
        math.exp (8|M0)          r9.0<1>:f     r7.0<1;1,0>:f                    {@2,$13}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$12.dst}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (8|M0)               r8.0<1>:f     1.0:f
(~f1.1) sel (8|M0)               r10.0<1>:f    r8.0<1;1,0>:f     inf:f               {F@1}
        and (8|M0)    (eq)f0.1   r2.0<1>:d     r10.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r4.0<1>:f     r5.0<0;1,0>:f     1.0:f
        cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
(f1.0)  mov (8|M0)               r4.0<1>:f     0x2F800000:f
        and (8|M0)    (eq)f1.0   null<1>:d     r10.0<1;1,0>:d    8388607:d               {F@1}
(f0.1)  sel (8|M0)               r7.0<1>:uw    r6.10<0;1,0>:uw   0x0:uw
        mul (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r6.10<0;1,0>:uw   0x0:uw
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$14}
        or (8|M0)     (ne)f0.1   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r115.0<1;1,0>:f  {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r115.0<1;1,0>:f   r10.0<1;1,0>:f   {I@1}
(~f1.1) sel (8|M0)               r115.0<1>:f   acc0.0<1;1,0>:f   1.0:f
L6752:
        join (8|M0)                          L6976
L6768:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r92.4<0;1,0>:ud   r5.4<0;1,0>:ud
(W)     mov (1|M0)               r5.0<1>:f     r118.0<0;1,0>:f                  {Compacted}
(f0.1)  goto (8|M0)                          L6864                  L6864
L6808:
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r2      r115:1  a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        goto (8|M0)                          L6864                  L6976
L6864:
        join (8|M0)                          L6976
L6880:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r120.0<1;1,0>:ud  r5.4<0;1,0>:ud
(~f1.1) goto (8|M0)                          L6976                  L6976
L6912:
        add (8|M0)               acc0.0<1>:d   r118.0<1;1,0>:d   r117.0<1;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$2.src}
        send.ugm (8|M0)          null     r2      r115:1  a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6976:
        join (8|M0)                          L6992
L6992:
(~f0.0) goto (8|M0)                          L8096                  L8096
L7008:
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r2.0<1>:d     r113.0<1;1,0>:d   268435712:d               {$2.src}
        add (8|M0)               r4.0<1>:d     r113.0<1;1,0>:d   268436224:d               {$1.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r7       r4      null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r8.0<1>:d     r113.0<1;1,0>:d   268436736:d
        add (8|M0)               r10.0<1>:d    r113.0<1;1,0>:d   268437248:d               {$15.src}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r13.0<1>:d    r113.0<1;1,0>:d   268437760:d               {$0.src}
        add (8|M0)               r15.0<1>:d    r113.0<1;1,0>:d   268438272:d
        sync.nop                             null                             {Compacted,$3.src}
        send.slm (8|M0)          r14      r13     null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r2       r15     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r16.0<1>:d    r113.0<1;1,0>:d   268438784:d
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r4       r16     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r17.0<1>:d    r113.0<1;1,0>:d   268439296:d
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r8       r17     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$9.dst}
        or (8|M0)                r119.0<1>:d   r92.4<0;1,0>:d    r117.0<1;1,0>:d  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$10.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r119.0<1;1,0>:ud  r5.5<0;1,0>:ud   {I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               r114.0<1>:f   acc0.0<1;1,0>:f   r5.6<0;1,0>:f    {Compacted}
(~f1.0) goto (8|M0)                          L7848                  L7848
L7416:
        mul (8|M0)               acc0.0<1>:f   r114.0<1;1,0>:f   -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r114.0<1;1,0>:f   105.0:f
        rndz (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r114.0<1;1,0>:f   -105.0:f
        mad (8|M0)               acc0.0<1>:f   -r114.0<1;0>:f    r3.0<1;0>:f       r92.1<0>:f       {Compacted,F@2}
        math.exp (8|M0)          r8.0<1>:f     r3.0<1;1,0>:f                    {$13}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r92.2<0>:f       {Compacted}
(W)     mov (1|M0)               r5.0<1>:f     0x4F800000:f                               {Compacted}
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
(W)     mov (1|M0)               r6.10<1>:hf   0x1:hf
        math.exp (8|M0)          r9.0<1>:f     r7.0<1;1,0>:f                    {@2,$14}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$13.dst}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (8|M0)               r8.0<1>:f     1.0:f
(~f0.0) sel (8|M0)               r10.0<1>:f    r8.0<1;1,0>:f     inf:f               {F@1}
        and (8|M0)    (eq)f1.0   r2.0<1>:d     r10.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r4.0<1>:f     r5.0<0;1,0>:f     1.0:f
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
(f1.1)  mov (8|M0)               r4.0<1>:f     0x2F800000:f
        and (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    8388607:d               {F@1}
(f1.0)  sel (8|M0)               r7.0<1>:uw    r6.10<0;1,0>:uw   0x0:uw
        mul (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r6.10<0;1,0>:uw   0x0:uw
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$2}
        or (8|M0)     (ne)f1.0   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r114.0<1;1,0>:f  {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r114.0<1;1,0>:f   r10.0<1;1,0>:f   {I@1}
(~f0.1) sel (8|M0)               r114.0<1>:f   acc0.0<1;1,0>:f   1.0:f
L7848:
        join (8|M0)                          L8096
L7864:
(W)     add (1|M0)               r3.0<1>:d     r92.0<0;1,0>:d    16:w               {Compacted,F@4}
        add3 (8|M0)              r2.0<1>:d     r116.0<1;0>:d     r92.0<0;0>:d      8:w
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    r5.4<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r5.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(f1.0)  goto (8|M0)                          L7984                  L7984
L7928:
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r2      r114:1  a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        goto (8|M0)                          L7984                  L8096
L7984:
        join (8|M0)                          L8096
L8000:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r119.0<1;1,0>:ud  r5.4<0;1,0>:ud
(~f0.1) goto (8|M0)                          L8096                  L8096
L8032:
        add3 (8|M0)              acc0.0<1>:d   r118.0<1;0>:d     r117.0<1;0>:d     8:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          null     r2      r114:1  a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8096:
        join (8|M0)                          L8112
L8112:
(W)     mov (8|M0)               r127.0<1>:f   r91.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8136:
(W)     mov (16|M0)              null<1>:ud    0x2803EFDB:ud
(W)     mov (16|M0)              null<1>:ud    0xE6521B1F:ud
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
