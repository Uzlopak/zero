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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,A@1}
        mov (8|M0)               r7.0<1>:d     r1.0<1;1,0>:uw
(W)     shr (1|M0)               r3.1<1>:ud    r2.1<0;1,0>:ud    29:w
        addc (8|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (8|M0)     (eq)f1.1   null<1>:d     r8.0<1;1,0>:d     r4.0<0;1,0>:d    {I@1}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r3.1<0;1,0>:ud
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r9.0<1;1,0>:d     0:w               {I@1}
(~f1.1) goto (8|M0)                          L3008                  L3008
L416:
(W)     mov (2|M0)               r11.0<1>:ud   r5.4<1;1,0>:ud                   {$2.dst}
(W)     mov (1|M0)               r3.9<1>:hf    0x4:hf
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r10      r11     null:0  0x0            0x02108580           {$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r6.1<0;1,0>:ud    0x1:uw
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r10.0<0;1,0>:d    0:w               {$3.dst}
(W&f1.0) sel (1|M0)              r3.16<2>:b    r3.9<0;1,0>:w     2:w               {F@1}
(W&f1.0) sel (1|M0)              r3.2<1>:d     r5.0<0;1,0>:d     r5.2<0;1,0>:d
(W&f1.0) sel (1|M0)              r3.3<1>:d     r5.1<0;1,0>:d     r5.3<0;1,0>:d
(W)     mov (1|M0)               r3.5<1>:d     r3.16<0;1,0>:ub                  {I@3}
(f0.0)  goto (8|M0)                          L616                  L616
L584:
(W)     mov (1|M0)               r3.6<1>:d     0:w
        goto (8|M0)                          L616                  L1192
L616:
        join (8|M0)                          L1192
L632:
(W)     mov (1|M0)               r3.7<1>:d     r5.6<0;1,0>:d
(W)     mov (1|M0)               r4.3<1>:d     r5.7<0;1,0>:d
(W)     mov (1|M0)               r6.2<1>:d     1:w
(W)     mov (1|M0)               r6.3<1>:d     0:w
L696:
(W)     shl (1|M0)               r6.4<1>:d     r6.3<0;1,0>:d     r3.5<0;1,0>:d    {I@1}
(W)     mov (1|M0)               r6.6<1>:d     r6.3<0;1,0>:d
(W)     shl (1|M0)               r6.5<1>:d     r6.4<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r12.0<1>:ud   r6.4<0;1,0>:ud    30:w
(W)     addc (1|M0)              r13.0<1>:ud   r6.5<0;1,0>:ud    r3.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r13.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r16.1<2>:ud   r14.0<0;0>:ud     r12.0<0;0>:ud     r3.3<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r15      r16     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (gt)f1.1   null<1>:d     r15.0<0;1,0>:d    -1:w               {$4.dst}
(f1.1)  goto (8|M0)                          L888                  L888
L856:
(W)     mov (1|M0)               r3.6<1>:d     r6.6<0;1,0>:d
        goto (8|M0)                          L888                  L1224
L888:
        join (8|M0)                          L1192
L904:
(W)     shl (1|M0)               r6.7<1>:d     r6.2<0;1,0>:d     2:w
(W)     shr (1|M0)               r12.1<1>:ud   r6.2<0;1,0>:ud    30:w
(W)     addc (1|M0)              r17.0<1>:ud   r6.7<0;1,0>:ud    r3.7<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r3.6<1>:d     r6.3<0;1,0>:d
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r20.0<2>:f    r17.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r20.1<2>:ud   r18.0<0;0>:ud     r12.1<0;0>:ud     r4.3<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r19      r20     null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r15.0<0;1,0>:d    r19.0<0;1,0>:d   {$5.dst}
(~f1.0) goto (8|M0)                          L1192                  L1224
L1048:
(W)     add (1|M0)               r3.6<1>:d     r6.2<0;1,0>:d     1:w
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.6<0;1,0>:ud    r6.1<0;1,0>:ud   {I@1}
(f1.1)  goto (8|M0)                          L1128                  L1128
L1096:
(W)     add (1|M0)               r3.6<1>:d     r6.1<0;1,0>:d     -1:w
        goto (8|M0)                          L1128                  L1192
L1128:
        join (8|M0)                          L1192
L1144:
(W)     mov (1|M0)               r6.3<1>:d     r6.2<0;1,0>:d
(W)     mov (1|M0)               r6.2<1>:d     r3.6<0;1,0>:d                    {I@4}
(W)     jmpi                                 L696
L1192:
        join (8|M0)                          L1224
L1208:
(W)     shl (1|M0)               r6.4<1>:d     r3.6<0;1,0>:d     r3.5<0;1,0>:d
L1224:
        join (8|M0)                          L3008
L1240:
// Word 9 of the first greedy state is the GPU-computed accepted draft count.
// r5.0:r5.1 is the greedy pointer; r3.6 is the first mismatching row.
(W)     sync.allrd                           null
(W)     sync.allwr                           null
(W)     addc (1|M0)             r62.0<1>:ud   r5.0<0;1,0>:ud    36:ud             {AccWrEn}
(W)     mov (1|M0)              r63.0<1>:ud   acc0.0<0;1,0>:ud                 {I@1}
(W)     mov (1|M0)              r64.0<2>:ud   r62.0<0;1,0>:ud                  {I@1}
(W)     add (1|M0)              r64.1<2>:ud   r63.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@1}
(W)     mov (1|M0)              r65.0<1>:ud   r3.6<0;1,0>:ud
(W)     send.ugm (1|M0)         null     r64     r65:1   0x0            0x02008584 {A@1,$0}
(W)     sync.allwr                           null
(W)     shl (1|M0)               r10.1<1>:d    r6.4<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r12.2<1>:ud   r6.4<0;1,0>:ud    30:w
(W)     addc (1|M0)              r21.0<1>:ud   r10.1<0;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r24.0<2>:f    r21.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r24.1<2>:ud   r22.0<0;0>:ud     r12.2<0;0>:ud     r3.3<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r23      r24     null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r23.0<0;1,0>:d    0:w               {$6.dst}
(~f1.0) goto (8|M0)                          L1400                  L1400
L1368:
(W)     mov (1|M0)               r26.0<1>:d    0:w
        goto (8|M0)                          L1400                  L2896
L1400:
        join (8|M0)                          L2896
L1416:
(W)     shl (1|M0)               r10.2<1>:d    r3.6<0;1,0>:d     2:w
(W)     shr (1|M0)               r10.3<1>:ud   r3.6<0;1,0>:ud    30:w
(W)     addc (1|M0)              r25.0<1>:ud   r10.2<0;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r23.0<0;1,0>:ud   r6.0<0;1,0>:ud
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r28.0<2>:f    r25.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r28.1<2>:ud   r27.0<0;0>:ud     r10.3<0;0>:ud     r4.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r29      r28     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W&f0.1) cmp (8|M0)   (ne)f0.1   null<1>:d     r29.0<0;1,0>:d    0:w               {$7.dst}
(f0.1)  goto (8|M0)                          L1592                  L1592
L1560:
(W)     mov (1|M0)               r26.0<1>:d    0:w
        goto (8|M0)                          L1592                  L2896
L1592:
        join (8|M0)                          L2896
L1608:
(W)     mov (2|M0)               r31.0<1>:ud   r4.4<1;1,0>:ud
(W)     mul (1|M0)               r10.6<1>:d    r23.0<0;1,0>:d    3:w               {Compacted}
(W)     send.ugm (1|M0)          r30      r31     null:0  0x0            0x0210A780           {A@2,$8} // wr:1+0, rd:1; load.ugm.d64x3t.a64
(W)     add (1|M0)               r10.7<1>:d    r10.6<0;1,0>:d    2:w               {I@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r29.0<0;1,0>:d    -1:w
(W)     shl (1|M0)               r11.2<1>:d    r10.7<0;1,0>:d    2:w               {I@2}
(W)     shr (1|M0)               r12.3<1>:ud   r10.7<0;1,0>:ud   30:w
(W)     mov (1|M0)               r10.4<1>:d    r30.2<0;1,0>:d                   {$8.dst}
(W)     mov (1|M0)               r10.5<1>:d    r30.3<0;1,0>:d
(W)     addc (1|M0)              r32.0<1>:ud   r10.4<0;1,0>:ud   r11.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r34.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r36.0<2>:f    r32.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r36.1<2>:ud   r34.0<0;0>:ud     r10.5<0;0>:ud     r12.3<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r33      r36     null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(f0.0)  goto (8|M0)                          L2848                  L2848
L1824:
(W)     mov (1|M0)               r11.3<1>:d    r30.0<0;1,0>:d
(W)     mov (1|M0)               r11.4<1>:d    r30.1<0;1,0>:d
(W)     mov (1|M0)               r38.0<2>:d    r11.3<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r38.1<2>:d    r11.4<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          r35      r38     null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r29.0<0;1,0>:ud   r35.0<0;1,0>:ud  {$10.dst}
(f0.1)  goto (8|M0)                          L1968                  L1968
L1936:
(W)     mov (1|M0)               r26.0<1>:d    0:w
        goto (8|M0)                          L1968                  L2896
L1968:
        join (8|M0)                          L2848
L1984:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r33.0<0;1,0>:d    1:w               {$9.dst}
(f0.0)  goto (8|M0)                          L2688                  L2688
L2016:
(W)     add (1|M0)               r11.5<1>:d    r10.6<0;1,0>:d    1:w
(W)     mov (1|M0)               r61.0<1>:f    -qnan(0x3FFFFF):f
(W)     shl (1|M0)               r11.6<1>:d    r11.5<0;1,0>:d    2:w               {I@1}
(W)     shr (1|M0)               r12.4<1>:ud   r11.5<0;1,0>:ud   30:w
(W)     addc (1|M0)              r37.0<1>:ud   r10.4<0;1,0>:ud   r11.6<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r40.0<1>:ud   r37.0<0;1,0>:ud   0xFFFFFFFC:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r11.7<1>:ud   r39.0<0;0>:ud     r10.5<0;0>:ud     r12.4<0>:ud      {I@2}
(W)     mov (1|M0)               r41.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r42.0<2>:f    r40.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r59.0<1>:ud   r41.0<0;0>:ud     r11.7<0;0>:ud     r61.0<0>:ud      {A@1}
(W)     mov (1|M0)               r42.1<2>:ud   r59.0<0;1,0>:ud                  {I@1}
(W)     send.ugm (1|M0)          r43      r42     null:0  0x0            0x02109580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r43.1<0;1,0>:d    0:w               {$11.dst}
(W&~f0.0) cmp (8|M0)  (ne)f0.0   null<1>:d     r33.0<0;1,0>:d    0:w
(~f0.0) goto (8|M0)                          L2280                  L2280
L2248:
(W)     mov (1|M0)               r26.0<1>:d    0:w
        goto (8|M0)                          L2280                  L2896
L2280:
        join (8|M0)                          L2688
L2296:
(W)     mov (1|M0)               r12.5<1>:d    r30.4<0;1,0>:d
(W)     mov (1|M0)               r12.6<1>:d    r30.5<0;1,0>:d
(W)     mov (1|M0)               r12.7<1>:d    0:w
L2344:
(W)     add (1|M0)               r13.2<1>:d    r43.0<0;1,0>:d    r12.7<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r13.1<1>:d    r29.0<0;1,0>:d    8:w               {Compacted}
(W)     addc (1|M0)              r44.0<1>:ud   r12.5<0;1,0>:ud   r13.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r14.1<1>:d    r35.0<0;1,0>:d    r13.1<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r45.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r46.0<2>:f    r44.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r46.1<2>:ud   r45.0<0;1,0>:ud   r12.6<0;1,0>:ud  {I@1}
(W)     add (1|M0)               r12.7<1>:d    r12.7<0;1,0>:d    1:w
(W)     send.ugm (1|M0)          r48      r46     null:0  0x0            0x04100980           {A@1,$12} // wr:2+0, rd:1; load.ugm.d8u32.a64
(W)     mov (1|M0)               r13.3<1>:d    r48.0<0;1,0>:ub                  {$12.dst}
(W)     add3 (1|M0)              r13.4<1>:d    r14.1<0;0>:d      r13.3<0;0>:d      4:w               {I@1}
(W)     shl (1|M0)               r13.5<1>:d    r13.4<0;1,0>:d    2:w               {I@1}
(W)     shr (1|M0)               r13.6<1>:ud   r13.4<0;1,0>:ud   30:w
(W)     addc (1|M0)              r47.0<1>:ud   r11.3<0;1,0>:ud   r13.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r50.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r52.0<2>:f    r47.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r52.1<2>:ud   r50.0<0;0>:ud     r11.4<0;0>:ud     r13.6<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r29      r52     null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (ne)f0.1   null<1>:d     r29.0<0;1,0>:d    0:w               {$13.dst}
(W&f0.1) cmp (8|M0)   (lt)f0.1   null<1>:ud    r12.7<0;1,0>:ud   r43.1<0;1,0>:ud
(f0.1)  goto.b (8|M0)                        L2640                  L2344
L2640:
        join (8|M0)                          L2688
L2656:
(W)     mov (1|M0)               r26.0<1>:d    r29.0<0;1,0>:d
        goto (8|M0)                          L2688                  L2896
L2688:
        join (8|M0)                          L2848
L2704:
(W)     add (1|M0)               r13.7<1>:d    r29.0<0;1,0>:d    4:w               {Compacted}
(W)     shl (1|M0)               r14.2<1>:d    r13.7<0;1,0>:d    2:w               {I@1}
(W)     shr (1|M0)               r16.2<1>:ud   r13.7<0;1,0>:ud   30:w
(W)     addc (1|M0)              r49.0<1>:ud   r11.3<0;1,0>:ud   r14.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r51.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r54.0<2>:f    r49.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r54.1<2>:ud   r51.0<0;0>:ud     r11.4<0;0>:ud     r16.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r53      r54     null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (1|M0)    (ne)f1.0   r29.0<1>:d    r53.0<0;1,0>:d    0:w               {$14.dst}
(W)     mov (1|M0)               r26.0<1>:f    r29.0<0;1,0>:f                   {Compacted,I@1}
        goto (8|M0)                          L2848                  L2896
L2848:
        join (8|M0)                          L2896
L2864:
        sync.nop                             null                             {Compacted,$9.dst}
(W)     cmp (1|M0)    (eq)f0.1   r29.0<1>:d    r33.0<0;1,0>:d    1:w               {F@1}
(W)     mov (1|M0)               r26.0<1>:f    r29.0<0;1,0>:f                   {Compacted,I@1}
L2896:
        join (8|M0)                          L3008
L2912:
(W)     addc (1|M0)              r55.0<1>:ud   r4.4<0;1,0>:ud    0x18:ud              {AccWrEn}
(W)     mov (1|M0)               r56.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r58.0<2>:f    r55.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r58.1<2>:ud   r56.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r57      r58     null:0  0x0            0x02109580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r60.0<2>:f    r57.0<0;1,0>:f                   {Compacted,$15.dst}
(W)     mov (1|M0)               r60.1<2>:f    r57.1<0;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          null     r60     r26:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3008:
        join (8|M0)                          L3024
L3024:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted,$2.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3048:
(W)     mov (16|M0)              null<1>:ud    0xD316CC97:ud
(W)     mov (16|M0)              null<1>:ud    0x730F505E:ud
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
