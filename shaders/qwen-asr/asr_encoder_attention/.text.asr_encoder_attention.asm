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
(W)     mov (8|M0)               r48.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r46.0<1>:d    r1.0<1;1,0>:uw                   {A@1}
(W)     shl (1|M0)               r27.0<1>:d    r48.6<0;1,0>:d    6:w               {Compacted,I@3}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.4<0;1,0>:ud    r46.0<1;1,0>:ud  {I@2}
(~f0.0) goto (8|M0)                          L1304                  L1304
L360:
(W)     mad (1|M0)               r27.1<1>:d    r27.0<0;0>:d      r48.1<0;0>:d      896:w               {I@3}
        mov (8|M0)               r47.0<1>:f    r46.0<1;1,0>:f                   {Compacted}
L384:
        add (8|M0)               r8.0<1>:d     r4.4<0;1,0>:d     r47.0<1;1,0>:d   {Compacted,F@1}
(W)     mov (1|M0)               r27.2<1>:d    3:w
(W)     mov (1|M0)               r27.3<1>:d    2:w
(W)     mov (1|M0)               r27.4<1>:d    1:w
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r27.5<1>:d    0:w
        mad (8|M0)               r49.0<1>:d    r27.0<0;0>:d      r8.0<1;0>:d       896:w               {I@5}
L480:
(W)     or (1|M0)                r2.0<1>:d     r27.1<0;1,0>:d    r27.5<0;1,0>:d   {I@2}
        or (8|M0)                acc0.0<1>:d   r49.0<1;1,0>:d    r27.5<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r4.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@3}
        bfn.0xFE (8|M0)          r8.0<1>:ud    r27.5<0;0>:ud     r27.4<0;0>:ud     r49.0<1>:ud      // s0|s1|s2
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   1:w
(W)     add (1|M0)               r7.0<1>:ud    r4.5<0;1,0>:d     r4.0<0;1,0>:d    {I@3}
        bfn.0xFE (8|M0)          r10.0<1>:ud   r27.5<0;0>:ud     r27.3<0;0>:ud     r49.0<1>:ud      // s0|s1|s2
(W)     send.ugm (1|M0)          r9       r7      null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted}
        add (8|M0)               r6.0<1>:d     r4.5<0;1,0>:d     r6.0<1;1,0>:d    {Compacted}
        bfn.0xFE (8|M0)          r13.0<1>:ud   r27.5<0;0>:ud     r27.2<0;0>:ud     r49.0<1>:ud      // s0|s1|s2
        send.ugm (8|M0)          r11      r6      null:0  a0.0        0x22100B00           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     add3 (1|M0)              r12.0<1>:ud   r4.5<0;0>:d       r4.0<0;0>:d       4:w
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r4.5<0;1,0>:d     r8.0<1;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r14      r12     null:0  a0.0        0x22100500           {ExBSO,A@3,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.src}
        send.ugm (8|M0)          r15      r8      null:0  a0.0        0x22100B00           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r10.0<1>:d    r4.5<0;1,0>:d     r10.0<1;1,0>:d   {Compacted}
        add (8|M0)               r13.0<1>:d    r4.5<0;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@2}
        send.ugm (8|M0)          r16      r10     null:0  a0.0        0x22100B00           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r17      r13     null:0  a0.0        0x22100B00           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     or (1|M0)                r32.0<1>:d    r27.5<0;1,0>:d    3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r32.0<0;1,0>:ud   0x3F:uw              {I@1}
(W)     mov (1|M0)               r18.0<1>:f    r9.0<0;1,0>:f                    {Compacted,$4.dst}
(W)     mov (1|M0)               r19.0<1>:d    r18.0<0;1,0>:uw                  {F@1}
(W)     mov (1|M0)               r25.0<1>:d    r18.1<0;1,0>:uw
        mov (8|M0)               acc0.0<1>:d   r11.0<2;1,0>:uw                  {$5.dst}
(W)     shl (1|M0)               r24.0<1>:d    r19.0<0;1,0>:d    16:w               {Compacted,I@3}
        shl (8|M0)               r22.0<1>:d    acc0.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r29.0<1>:d    r25.0<0;1,0>:d    16:w               {Compacted,I@4}
(W)     mov (1|M0)               r23.0<1>:f    r14.0<0;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               acc0.0<1>:d   r15.0<2;1,0>:uw                  {$7.dst}
        mad (8|M0)               acc2.0<1>:f   r50.0<1;0>:f      r22.0<1;0>:f      r24.0<0>:f       {Compacted,I@3}
(W)     mov (1|M0)               r30.0<1>:d    r23.0<0;1,0>:uw                  {F@2}
        shl (8|M0)               r26.0<1>:d    acc0.0<1;1,0>:d   16:w
        mov (8|M0)               r31.0<1>:d    r16.0<2;1,0>:uw                  {$8.dst}
(W)     mov (1|M0)               r38.0<1>:d    r23.1<0;1,0>:uw
(W)     shl (1|M0)               r37.0<1>:d    r30.0<0;1,0>:d    16:w               {Compacted,I@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r29.0<0>:f       {Compacted,I@4}
        mov (8|M0)               acc0.0<1>:d   r17.0<2;1,0>:uw                  {$9.dst}
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    16:w               {Compacted,I@4}
(W)     shl (1|M0)               r45.0<1>:d    r38.0<0;1,0>:d    16:w               {Compacted,I@4}
        shl (8|M0)               r39.0<1>:d    acc0.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r37.0<0>:f       {Compacted,A@1}
        mad (8|M0)               r50.0<1>:f    acc0.0<1;0>:f     r39.0<1;0>:f      r45.0<0>:f       {Compacted}
(~f1.0) goto (8|M0)                          L1128                  L1128
L1096:
(W)     add (1|M0)               r27.5<1>:d    r27.5<0;1,0>:d    4:w
(W)     jmpi                                 L480
L1128:
        join (8|M0)                          L1304
L1144:
        mul (8|M0)               r8.0<1>:f     r50.0<1;1,0>:f    0.125:f               {Compacted,F@1}
        add (8|M0)               r51.0<1>:d    r47.0<1;1,0>:d    64:w               {Compacted}
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r51.0<1;1,0>:ud   r4.4<0;1,0>:ud   {I@2}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@2}
        shl (8|M0)               r16.0<1>:d    r47.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
        and (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   -65536:d
        send.slm (8|M0)          null     r16     r15:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.1) goto (8|M0)                          L1304                  L1304
L1272:
        mov (8|M0)               r47.0<1>:d    r51.0<1;1,0>:d
(W)     jmpi                                 L384
L1304:
        join (8|M0)                          L1320
L1320:
(W)     send.slm (1|M0)          r2       r48     null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r48.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w
(~f0.1) goto (8|M0)                          L1680                  L1680
L1440:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.4<0;1,0>:ud    0x1:uw
(W)     send.slm (1|M0)          r52      r2      null:0  0x0            0x02108500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(~f1.1) goto (8|M0)                          L1632                  L1632
L1504:
(W)     mov (1|M0)               r27.6<1>:d    1:w
L1520:
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r2.0<1>:d     r27.6<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r27.6<1>:d    r27.6<0;1,0>:d    1:w
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r27.6<0;1,0>:ud   r4.4<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     sel (1|M0)    (ge)f0.0   r52.0<1>:f    r52.0<0;1,0>:f    r3.0<0;1,0>:f    {$12.dst}
(f1.0)  goto.b (8|M0)                        L1632                  L1520
L1632:
        join (8|M0)                          L1680
L1648:
(W)     mov (1|M0)               r2.0<1>:ud    0x340:uw                              {$12.src}
(W)     send.slm (1|M0)          null     r2      r52:1   0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1680:
        join (8|M0)                          L1696
L1696:
(W)     send.slm (1|M0)          r2       r48     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$11.src}
(W)     mov (2|M0)               r3.10<1>:ub   r48.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(~f0.0) goto (8|M0)                          L2704                  L2704
L1800:
(W)     mov (1|M0)               r2.0<1>:ud    0x340:uw
(W)     mov (1|M0)               r27.7<1>:ud   0x3F000000:ud
(W)     send.slm (1|M0)          r53      r2      null:0  0x0            0x02108500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r52.1<1>:ud   0x3E2AAAAB:ud                              {$12.dst}
(W)     mov (1|M0)               r52.2<1>:f    0x3D2AAA7A:f
(W)     mov (1|M0)               r52.3<1>:f    8.333361e-03:f
(W)     mov (1|M0)               r52.4<1>:f    0x39502BDA:f
(W)     mov (1|M0)               r52.5<1>:f    0x3AB696C9:f
(W)     mov (1|M0)               r52.6<1>:f    0xB5BFBE8E:f
(W)     mov (1|M0)               r54.0<1>:f    0xBF317200:f
        mov (8|M0)               r55.0<1>:d    r46.0<1;1,0>:d
L1976:
        shl (8|M0)               r56.0<1>:d    r55.0<1;1,0>:d    2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$15.src}
        send.slm (8|M0)          r2       r56     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r57.0<1>:f    r2.0<1;1,0>:f     -r53.0<0;1,0>:f  {Compacted,$15.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r57.0<1;1,0>:f    -104.0:f               {F@1}
(~f1.1) goto (8|M0)                          L2080                  L2080
L2056:
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted,$0.src}
        goto (8|M0)                          L2080                  L2592
L2080:
        join (8|M0)                          L2592
L2096:
        mul (8|M0)               acc0.0<1>:f   r57.0<1;1,0>:f    1.442695e+00:f
(W)     mov (1|M0)               r35.0<1>:w    124:w
        rnde (8|M0)              r8.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r32.0<1>:ud   0x1800000:ud
        mov (8|M0)               r31.0<1>:d    r8.0<1;1,0>:f                    {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   r57.0<1;0>:f      r8.0<1;0>:f       r54.0<0>:f       {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r31.0<1;1,0>:d    -124:w               {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:d     r31.0<1;1,0>:d    127:w
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     r8.0<1;0>:f       r52.6<0>:f       {Compacted,$3.src}
(f1.0)  sel (8|M0)               r36.0<2>:b    r35.0<0;1,0>:w    0:w
(f1.0)  sel (8|M0)               acc0.0<1>:f   r32.0<0;1,0>:f    1.0:f
(~f1.1) sel (8|M0)               acc2.0<1>:d   r36.0<2;1,0>:ub   -127:w               {I@1}
        mad (8|M0)               acc1.0<1>:f   r52.5<0;0>:f      r15.0<1;0>:f      r52.4<0>:f       {Compacted,F@2}
        add (8|M0)               r37.0<1>:d    acc2.0<1;1,0>:d   r31.0<1;1,0>:d
(~f1.1) sel (8|M0)               r34.0<1>:f    acc0.0<1;1,0>:f   0x7F000000:f
        cmp (8|M0)    (lt)f1.0   null<1>:d     r37.0<1;1,0>:d    -124:w               {A@1}
        cmp (8|M0)    (gt)f1.1   null<1>:d     r37.0<1;1,0>:d    127:w               {F@1}
        mad (8|M0)               acc1.0<1>:f   r52.3<0;0>:f      acc1.0<1;0>:f     r15.0<1>:f       {Compacted}
        mul (8|M0)               r28.0<1>:f    r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
(f1.0)  sel (8|M0)               r40.0<2>:b    r35.0<0;1,0>:w    0:w
        mad (8|M0)               acc1.0<1>:f   r52.2<0;0>:f      acc1.0<1;0>:f     r15.0<1>:f       {Compacted}
(~f1.1) sel (8|M0)               acc2.0<1>:d   r40.0<2;1,0>:ub   -127:w               {I@1}
(f1.0)  sel (8|M0)               acc0.0<1>:f   r32.0<0;1,0>:f    1.0:f
        mad (8|M0)               acc1.0<1>:f   r52.1<0;0>:f      acc1.0<1;0>:f     r15.0<1>:f       {Compacted}
        add (8|M0)               r41.0<1>:d    acc2.0<1;1,0>:d   r37.0<1;1,0>:d
(~f1.1) sel (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x7F000000:f
        mad (8|M0)               acc1.0<1>:f   r27.7<0;0>:f      acc1.0<1;0>:f     r15.0<1>:f       {Compacted}
        shl (8|M0)               r42.0<1>:d    r41.0<1;1,0>:d    23:w               {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r41.0<1;1,0>:d    -124:w               {F@4}
        cmp (8|M0)    (gt)f1.1   null<1>:d     r41.0<1;1,0>:d    127:w               {F@2}
        mad (8|M0)               acc1.0<1>:f   r15.0<1;0>:f      acc1.0<1;0>:f     r28.0<1>:f       {Compacted}
        add (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    1065353216:d               {I@3}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   1.0:f               {Compacted}
(~f1.0) sel (8|M0)               r43.0<1>:f    r42.0<1;1,0>:f    0x1800000:f               {I@1}
(f1.1)  mov (8|M0)               r43.0<1>:ud   0x7F000000:ud                              {F@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r43.0<1>:f    r34.0<1;1,0>:f    acc1.0<1;1,0>:f
        sync.nop                             null                             {Compacted,$0.src}
        mul (8|M0)               r58.0<1>:f    acc0.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted,F@1}
L2592:
        join (8|M0)                          L2704
L2608:
        add (8|M0)               r59.0<1>:d    r55.0<1;1,0>:d    64:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r56.0<1;1,0>:d    416:w               {Compacted,$0.src}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r59.0<1;1,0>:ud   r4.4<0;1,0>:ud   {I@2}
        send.slm (8|M0)          null     r2      r58:1   0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L2704                  L2704
L2672:
        mov (8|M0)               r55.0<1>:d    r59.0<1;1,0>:d
(W)     jmpi                                 L1976
L2704:
        join (8|M0)                          L2720
L2720:
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.slm (1|M0)          r2       r48     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r48.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(~f0.1) goto (8|M0)                          L3400                  L3400
L2832:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.4<0;1,0>:d     0:w
(~f0.1) goto (8|M0)                          L2920                  L2920
L2864:
(W)     mov (4|M0)               r60.0<1>:ud   0x0:ud
(W)     mov (4|M0)               r60.4<1>:f    0.0:f
(W)     mov (1|M0)               r52.7<1>:f    0.0:f                               {Compacted,$12.dst}
        goto (8|M0)                          L2920                  L3240
L2920:
        join (8|M0)                          L3240
L2936:
(W)     mov (4|M0)               r61.0<1>:f    0.0:f
(W)     mov (4|M0)               r61.4<1>:f    0.0:f
(W)     mov (1|M0)               r53.1<1>:d    0:w
L2984:
(W)     shl (1|M0)               r2.0<1>:d     r53.1<0;1,0>:d    2:w               {Compacted,I@1}
(W)     and (1|M0)               r5.1<1>:d     r53.1<0;1,0>:d    7:w               {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     416:w               {Compacted,I@2}
(W)     mul (1|M0)               r6.0<1>:uw    r5.2<0;1,0>:uw    0x4:uw              {Compacted,I@2}
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               a0.0<1>:uw    r6.0<0;1,0>:uw    0x7A0:uw              {A@1}
(W)     add (1|M0)               r53.1<1>:d    r53.1<0;1,0>:d    1:w               {Compacted}
(W)     mul (1|M0)               r8.0<1>:uw    r5.2<0;1,0>:uw    0x4:uw              {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r53.1<0;1,0>:ud   r4.4<0;1,0>:ud   {I@2}
(W)     add (1|M0)               r7.0<1>:f     r[a0.0]<0;1,0>:f  r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               a0.0<1>:uw    r8.0<0;1,0>:uw    0x7A0:uw              {A@1}
(W)     mov (1|M0)               r[a0.0]<1>:f  r7.0<0;1,0>:f                    {F@1}
(W)     mov (8|M0)               r62.0<1>:f    r61.0<1;1,0>:f                   {Compacted,F@1}
(~f0.1) goto (8|M0)                          L3184                  L3184
L3168:
(W)     jmpi                                 L2984
L3184:
        join (8|M0)                          L3240
L3200:
        sync.nop                             null                             {Compacted,$12.dst}
(W)     add (1|M0)               r52.7<1>:f    r62.0<0;1,0>:f    r62.4<0;1,0>:f   {F@1}
(W)     mov (8|M0)               r60.0<1>:ud   r62.0<1;1,0>:ud
L3240:
        join (8|M0)                          L3400
L3256:
(W)     add (1|M0)               r2.0<1>:f     r60.1<0;1,0>:f    r60.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r2.1<1>:f     r60.2<0;1,0>:f    r60.6<0;1,0>:f
(W)     add (1|M0)               r3.0<1>:f     r60.3<0;1,0>:f    r60.7<0;1,0>:f   {$4.src}
(W)     add (1|M0)               r4.0<1>:f     r52.7<0;1,0>:f    r2.1<0;1,0>:f    {F@2}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r5.1<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@2}
(W)     mov (1|M0)               r8.0<1>:ud    0x344:uw
(W)     add (1|M0)               r6.0<1>:f     r4.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
// The shifted softmax sum is in [1,104]. Refine the hardware estimate y
// with y + y*(1-sum*y) before rounding probabilities to BF16.
(W)     math.inv (1|M0)          r7.0<1>:f     r6.0<0;1,0>:f                    {@1,$6}
(W)     mov (1|M0)               r6.1<1>:f     1.0:f
        sync.nop                             null                             {$6.dst}
(W)     mad (1|M0)               r6.2<1>:f     r6.1<0;0>:f       r7.0<0;0>:f       -r6.0<0>:f        {A@1}
(W)     mad (1|M0)               r7.0<1>:f     r7.0<0;0>:f       r6.2<0;0>:f       r7.0<0>:f         {F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L3400:
        join (8|M0)                          L3416
L3416:
(W)     send.slm (1|M0)          r2       r48     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$4.src}
(W)     mov (2|M0)               r3.10<1>:ub   r48.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(~f0.0) goto (8|M0)                          L3784                  L3784
L3520:
(W)     mov (1|M0)               r2.0<1>:ud    0x344:uw
        mov (8|M0)               r64.0<1>:f    r46.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r63      r2      null:0  0x0            0x02108500           {$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
L3568:
        sync.allrd                           ($8,$9)
        shl (8|M0)               r2.0<1>:d     r64.0<1;1,0>:d    2:w               {Compacted,F@1}
        add (8|M0)               r65.0<1>:d    r64.0<1;1,0>:d    64:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     416:w               {Compacted,I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r65.0<1;1,0>:ud   r4.4<0;1,0>:ud   {I@2}
        sync.nop                             null                             {Compacted,$6.src}
        send.slm (8|M0)          r8       r2      null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     r63.0<0;1,0>:f   {Compacted,$8.dst}
        shr (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
        and (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   -65536:d               {$3.src}
        send.slm (8|M0)          null     r2      r15:1   0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L3784                  L3784
L3752:
        mov (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d
(W)     jmpi                                 L3568
L3784:
        join (8|M0)                          L3800
L3800:
        sync.nop                             null                             {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r2       r48     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$7.src}
(W)     mov (2|M0)               r3.10<1>:ub   r48.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.4<0;1,0>:d     0:w
(~f1.0) goto (8|M0)                          L3968                  L3968
L3936:
        mov (8|M0)               r66.0<1>:d    0:w
        goto (8|M0)                          L3968                  L4248
L3968:
        join (8|M0)                          L4248
L3984:
(W)     mul (1|M0)               r4.0<1>:d     r4.4<0;1,0>:d     1792:w               {Compacted}
(W)     mov (1|M0)               r53.2<1>:d    0:w
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted,I@5}
        add3 (8|M0)              r67.0<1>:d    r4.0<0;0>:d       r27.0<0;0>:d      r46.0<1>:d       {I@2}
L4032:
        mad (8|M0)               acc0.0<1>:d   r67.0<1;0>:d      r53.2<0;0>:d      896:w               {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r4.7<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w
(W)     shl (1|M0)               r4.0<1>:d     r53.2<0;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r4.5<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r6.0<1>:d     r4.0<0;1,0>:d     416:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$12.src}
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100B00           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r8       r6      null:0  0x0            0x02108500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r53.2<1>:d    r53.2<0;1,0>:d    1:w
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r53.2<0;1,0>:ud   r4.4<0;1,0>:ud   {I@1}
        mov (8|M0)               acc0.0<1>:d   r3.0<2;1,0>:uw                   {$13.dst}
        shl (8|M0)               r14.0<1>:d    acc0.0<1;1,0>:d   16:w
        sync.nop                             null                             {Compacted,$14.dst}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r14.0<1;0>:f      r8.0<0>:f        {Compacted,A@1}
(f1.1)  goto.b (8|M0)                        L4248                  L4032
L4248:
        join (8|M0)                          L4264
L4264:
        sync.nop                             null                             {Compacted,$6.src}
        shr (8|M0)               r8.0<1>:ud    r66.0<1;1,0>:ud   16:w               {F@1}
(W)     mul (1|M0)               r12.0<1>:d    r48.1<0;1,0>:d    896:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     1:w               {Compacted,I@2}
        add3 (8|M0)              acc2.0<1>:d   r12.0<0;0>:d      r27.0<0;0>:d      r46.0<1>:d       {I@2}
        add3 (8|M0)              r9.0<1>:d     acc0.0<1;0>:d     r66.0<1;0>:d      32767:w
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   1:w
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    16:w               {I@3}
(W)     mov (8|M0)               r127.0<1>:f   r48.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r13.0<1>:d    r4.6<0;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   r9.0<2;1,0>:uw                   {I@2}
        send.ugm (8|M0)          null     r13     r14:1   a0.0        0x22000B04           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L4464:
(W)     mov (16|M0)              null<1>:ud    0x4775548E:ud
(W)     mov (16|M0)              null<1>:ud    0x9F7D0C17:ud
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
