L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x80:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x024844FD           {A@1,$2} // wr:1h+0, rd:4; oword aligned block read x8
(W)     mov (8|M0)               r37.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r8.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w                               {$0.dst}
(W)     mov (1|M0)               r38.0<1>:d    r37.6<0;1,0>:d                   {I@4}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.dst}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r38.0<0;1,0>:ud   r3.0<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L6200                  L6200
L408:
(W)     mov (2|M0)               r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r38.1<1>:f    r37.1<0;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r39      r2      null:0  0x0            0x0210B580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r38.1<0;1,0>:ud   r6.4<0;1,0>:ud   {F@1}
(f0.1)  goto (16|M0)                         L520                  L520
L472:
(W)     mul (1|M0)               acc0.0<1>:d   r38.0<0;1,0>:d    r6.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r9.0<1>:d     r38.0<0;1,0>:d    r6.5<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r38.2<1>:d    r9.0<0;0>:d       r38.1<0;0>:d      -r6.4<0>:d       {I@1}
        goto (16|M0)                         L520                  L568
L520:
        join (16|M0)                         L568
L536:
(W)     mul (1|M0)               acc0.0<1>:d   r38.0<0;1,0>:d    r6.8<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r38.0<0;1,0>:d    r6.4<0;1,0>:d    {Compacted,$3.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r38.1<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r38.2<1>:d    r3.0<0;1,0>:d     1:w               {Compacted,I@1}
L568:
        join (16|M0)                         L6200
L584:
(W)     mov (8|M0)               r41.0<1>:w    0x76543210:v
(W)     mul (1|M0)               acc0.0<1>:d   r38.2<0;1,0>:d    r6.12<0;1,0>:uw  {I@3}
        mov (16|M0)              r44.0<1>:d    r1.0<1;1,0>:uw
(W)     mach (1|M0)              r40.0<1>:d    r38.2<0;1,0>:d    r6.6<0;1,0>:d
(W)     mov (1|M0)               r40.1<1>:d    r41.0<0;1,0>:uw                  {I@4}
(W)     add (8|M0)               r41.8<1>:w    r41.0<1;1,0>:w    8:w
(W)     add3 (1|M0)              r38.3<1>:d    r40.0<0;0>:d      r44.0<0;0>:d      -r40.1<0>:d      {I@2}
(f0.1)  goto (16|M0)                         L816                  L816
L712:
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r2.0<1>:d     r38.3<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r7.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     512:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r42      r3      null:0  a0.0        0x2220D500           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r46      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L816                  L920
L816:
        join (16|M0)                         L920
L832:
(W)     shl (1|M0)               r2.0<1>:d     r38.3<0;1,0>:d    2:w               {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     512:w               {Compacted,$5.src}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r42      r3      null:0  a0.0        0x2220D500           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r46      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L920:
        join (16|M0)                         L6200
L936:
        mul (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,$5.dst}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r41.0<1;1,0>:w    0:w
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r42.0<1;0>:f      r42.0<1>:f       {$4.dst}
(W)     mov (4|M0)               r80.0<1>:ud   r10.0<1;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r80.4<1>:ud   r10.4<1;1,0>:ud
(W)     mov (4|M0)               r81.0<1>:f    r11.0<1;1,0>:f
(W)     mov (4|M0)               r81.4<1>:ud   r11.4<1;1,0>:ud
(~f0.0) goto (16|M0)                         L1304                  L1304
L1056:
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r2.0<1>:f     r80.0<0;1,0>:f    r80.1<0;1,0>:f   {Compacted,I@4}
(W)     add (1|M0)               r2.1<1>:f     r80.2<0;1,0>:f    r80.3<0;1,0>:f
(W)     add (1|M0)               r3.1<1>:f     r80.4<0;1,0>:f    r80.5<0;1,0>:f   {I@3}
(W)     add (1|M0)               r3.2<1>:f     r80.6<0;1,0>:f    r80.7<0;1,0>:f
(W)     add (1|M0)               r5.3<1>:f     r81.0<0;1,0>:f    r81.1<0;1,0>:f   {F@5}
(W)     add (1|M0)               r5.4<1>:f     r81.2<0;1,0>:f    r81.3<0;1,0>:f
(W)     add (1|M0)               r6.3<1>:f     r81.4<0;1,0>:f    r81.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r8.5<1>:f     r81.6<0;1,0>:f    r81.7<0;1,0>:f
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r4.6<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@6}
(W)     add (1|M0)               r6.2<1>:f     r5.3<0;1,0>:f     r5.4<0;1,0>:f    {F@5}
(W)     add (1|M0)               r9.0<1>:f     r6.3<0;1,0>:f     r8.5<0;1,0>:f    {F@4}
(W)     add (1|M0)               r5.2<1>:f     r3.0<0;1,0>:f     r4.6<0;1,0>:f    {F@3}
(W)     add (1|M0)               r10.0<1>:f    r6.2<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@2}
(W)     shl (1|M0)               r11.0<1>:d    r37.8<0;1,0>:ub   2:w
(W)     add (1|M0)               r2.0<1>:f     r5.2<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     send.slm (1|M0)          null     r11     r2:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1304:
        join (16|M0)                         L6200
L1320:
        sync.allrd                           ($3,$6)
(W)     send.slm (1|M0)          r2       r37     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r37.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (16|M0)   (gt)f1.1   null<1>:d     r6.6<0;1,0>:ud    r44.0<1;1,0>:ud
(~f1.1) goto (16|M0)                         L6200                  L6200
L1456:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw
(W)     mov (1|M0)               r12.1<1>:f    r6.6<0;1,0>:ud
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r2.0<1>:d     r39.0<0;1,0>:d    r38.0<0;1,0>:d   {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r14.0<1>:f    r12.1<0;1,0>:f                   {$10}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.10<0;1,0>:uw  {Compacted,I@1}
(W)     add (1|M0)               r4.6<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$9.dst}
(W)     shl (1|M0)               r38.7<1>:d    r2.0<0;1,0>:d     4:w               {Compacted}
(W)     add (1|M0)               r5.2<1>:f     r4.6<0;1,0>:f     r3.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r2.1<1>:f     r6.7<0;1,0>:ud
(W)     add (1|M0)               r6.2<1>:f     r5.2<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     math.log (1|M0)          r39.4<1>:f    r39.3<0;1,0>:f                   {$11}
(W)     add (1|M0)               r8.5<1>:f     r6.2<0;1,0>:f     r3.3<0;1,0>:f    {F@1}
(W)     math.inv (1|M0)          r38.6<1>:f    r2.1<0;1,0>:f                    {$12}
(W)     add (1|M0)               r9.0<1>:f     r8.5<0;1,0>:f     r3.4<0;1,0>:f    {F@1}
(W)     shr (1|M0)               r38.4<1>:ud   r6.7<0;1,0>:ud    1:w
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r3.5<0;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r9.0<1>:d     r2.0<0;1,0>:d     r6.5<0;1,0>:d    {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r38.0<0;1,0>:d    r6.8<0;1,0>:uw   {Compacted,$12.dst}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r3.6<0;1,0>:f    {Compacted}
(W)     mach (1|M0)              r10.0<1>:d    r38.0<0;1,0>:d    r6.4<0;1,0>:d    {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r4.6<1>:d     r10.0<0;1,0>:d    r38.1<0;1,0>:d   {I@1}
(W)     and (1|M0)               r2.0<1>:d     r6.7<0;1,0>:d     30:w               {Compacted}
        sync.allwr                           ($10,$11)
(W)     mad (1|M0)               r13.0<1>:f    r39.2<0;0>:f      r14.0<0;0>:f      r12.0<0>:f       {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.6<0;1,0>:d     r6.12<0;1,0>:uw  {Compacted,I@2}
(W)     add3 (1|M0)              r3.0<1>:d     r9.0<0;0>:d       r38.1<0;0>:d      -r6.4<0>:d
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@3}
(W)     mach (1|M0)              r11.0<1>:d    r4.6<0;1,0>:d     r6.6<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r38.5<1>:f    r13.0<0;1,0>:f                   {$13}
(W)     mul (1|M0)               r40.3<1>:d    r3.0<0;1,0>:d     144:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.2<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W&f0.1) sel (1|M0)              r39.5<1>:d    r4.0<0;1,0>:d     r5.0<0;1,0>:d
(W&f0.1) sel (1|M0)              r39.6<1>:d    r4.1<0;1,0>:d     r5.1<0;1,0>:d
(W&f0.1) sel (1|M0)              r39.7<1>:d    r4.2<0;1,0>:d     r4.4<0;1,0>:d
(W&f0.1) sel (1|M0)              r40.2<1>:d    r4.3<0;1,0>:d     r4.5<0;1,0>:d
(W)     shl (1|M0)               r50.0<1>:d    r40.1<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r50.1<1>:d    8:w
(W)     mov (1|M0)               r53.10<1>:uw  f1.1<0;1,0>:uw
(W)     add (1|M0)               r40.5<1>:d    r40.3<0;1,0>:d    128:w               {I@7}
(W)     add (1|M0)               r40.4<1>:d    r7.0<0;1,0>:d     r5.2<0;1,0>:d    {I@7}
L2032:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r44.0<1;1,0>:ud   0x80:uw
(W)     mov (1|M0)               r50.2<1>:d    r44.0<0;1,0>:d
(f1.0)  sel (16|M0)              acc0.0<1>:f   r42.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r40.6<1>:d    r50.2<0;1,0>:d    -r40.1<0;1,0>:d  {I@1}
        mul (16|M0)              r48.0<1>:f    acc0.0<1;1,0>:f   r38.5<0;1,0>:f   {Compacted,$13.dst}
(f0.1)  goto (16|M0)                         L2176                  L2176
L2112:
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r2.0<1>:d     r40.6<0;1,0>:d    2:w               {Compacted,I@3}
(W)     send.ugm (1|M0)          r51      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L2176                  L2240
L2176:
        join (16|M0)                         L2240
L2192:
(W)     mov (1|M0)               a0.0<1>:ud    r7.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r2.0<1>:d     r40.6<0;1,0>:d    2:w               {Compacted,$6.src}
(W)     send.ugm (1|M0)          r51      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L2240:
        join (16|M0)                         L6200
L2256:
        cmp (16|M0)   (lt)f1.1   null<1>:d     r44.0<1;1,0>:ud   r6.7<0;1,0>:ud
        sync.nop                             null                             {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$0.src}
        mul (16|M0)              r54.0<1>:f    r48.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,F@1}
(~f1.1) goto (16|M0)                         L3496                  L3496
L2312:
(W)     mov (1|M0)               a0.0<1>:ud    r8.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r9.0<1>:ud    r38.7<0;1,0>:d                   {$2.src}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r44.0<1;1,0>:ud   r38.4<0;1,0>:ud
(W)     send.ugm (1|M0)          r14      r9      null:0  a0.0        0x2210B500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
        add (16|M0)              r2.0<1>:d     r44.0<1;1,0>:d    -r38.4<0;1,0>:d  {Compacted,$1.src}
        sync.allrd                           ($4,$5,$14,$15)
(f1.1)  sel (16|M0)              r10.0<1>:d    r44.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   0xAAAB:uw              {I@1}
        mach (8|M0)              r16.0<1>:ud   r10.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   0xAAAB:uw
        mach (8|M8)              r17.0<1>:ud   r11.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn}
        add (16|M0)              r12.0<1>:d    r44.0<1;1,0>:d    r38.4<0;1,0>:d   {Compacted}
        shr (16|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   1:w               {I@2}
        mad (16|M0)              r20.0<1>:d    r10.0<1;0>:d      r18.0<1;0>:d      -3:w               {I@1}
        cmp (16|M0)   (eq)f1.0   null<1>:d     r20.0<1;1,0>:d    0:w               {I@1}
        mov (16|M0)              r28.0<1>:f    r10.0<1;1,0>:ud                  {Compacted}
(f1.1)  sel (16|M0)              r56.0<1>:d    r12.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        mul (16|M0)              acc2.0<1>:f   r28.0<1;1,0>:f    -2.0:f               {Compacted,F@1}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r38.6<0;1,0>:f   {Compacted}
        mul (16|M0)              r28.0<1>:f    acc2.0<1;1,0>:f   r39.4<0;1,0>:f   {Compacted}
        math.exp (16|M0)         r16.0<1>:f    r28.0<1;1,0>:f                   {@1,$8}
        add (16|M0)              r60.0<1>:d    r40.0<0;1,0>:d    r56.0<1;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               r40.7<1>:d    r56.0<0;1,0>:d
(W)     mov (1|M0)               r50.3<1>:d    r60.0<0;1,0>:d                   {I@2}
(W)     mov (4|M0)               r15.0<1>:f    r14.0<1;1,0>:f                   {$7.dst}
(f1.0)  sel (16|M0)              r2.0<1>:d     r15.0<0;1,0>:d    0:w               {Compacted,F@1}
        cmp (16|M0)   (eq)f1.0   r22.0<1>:d    r20.0<1;1,0>:d    1:w
        cmp (16|M0)   (eq)f1.0   r24.0<1>:d    r20.0<1;1,0>:d    2:w
        bfn.0xD8 (16|M0)         r2.0<1>:ud    r22.0<1;0>:ud     r15.1<0;0>:ud     r2.0<1>:ud       {I@2} // s0&s1|~s0&s2
        cmp (16|M0)   (eq)f1.0   r26.0<1>:d    r20.0<1;1,0>:d    3:w
        bfn.0xD8 (16|M0)         r2.0<1>:ud    r24.0<1;0>:ud     r15.2<0;0>:ud     r2.0<1>:ud       {I@2} // s0&s1|~s0&s2
(W)     mov (1|M0)               f1.0<1>:uw    r53.10<0;1,0>:uw
        bfn.0xD8 (16|M0)         r2.0<1>:ud    r26.0<1;0>:ud     r15.3<0;0>:ud     r2.0<1>:ud       {I@2} // s0&s1|~s0&s2
        mov (16|M0)              r12.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              r58.0<1>:f    r16.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@1}
(f1.0)  goto (16|M0)                         L3112                  L3112
L2800:
        shl (16|M0)              r2.0<1>:d     r60.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r39.5<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shl (16|M0)              r12.0<1>:d    r56.0<1;1,0>:d    2:w               {Compacted,F@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r39.5<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r22.0<1>:ud   r60.0<1;1,0>:ud   30:w
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r12.0<1;1,0>:ud   r39.7<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (16|M0)              r24.0<1>:ud   r56.0<1;1,0>:ud   30:w
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r13.0<1;1,0>:ud   r39.7<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r29.1<2>:ud   r14.0<1;0>:ud     r22.0<1;0>:ud     r39.6<0>:ud      {I@6}
        mov (8|M8)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r31.1<2>:ud   r16.0<1;0>:ud     r23.0<1;0>:ud     r39.6<0>:ud      {I@7}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r33.1<2>:ud   r20.0<1;0>:ud     r24.0<1;0>:ud     r40.2<0>:ud      {I@5}
        mov (8|M0)               r29.0<2>:d    r10.0<1;1,0>:d
        mov (8|M8)               r31.0<2>:d    r11.0<1;1,0>:d
        add3 (8|M8)              r35.1<2>:ud   r28.0<1;0>:ud     r25.0<1;0>:ud     r40.2<0>:ud      {I@5}
        mov (8|M0)               r33.0<2>:d    r18.0<1;1,0>:d
        mov (8|M8)               r35.0<2>:d    r19.0<1;1,0>:d
        send.ugm (16|M0)         r62      r29     null:0  0x0            0x08200580           {A@4,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r64      r33     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L3112                  L3392
L3112:
        join (16|M0)                         L3392
L3128:
(W)     add (1|M0)               r50.4<1>:d    r50.3<0;1,0>:d    -r40.1<0;1,0>:d
(f0.1)  goto (16|M0)                         L3272                  L3272
L3160:
(W)     mov (1|M0)               a0.0<1>:ud    r7.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r50.4<0;1,0>:d    2:w               {Compacted,I@3}
(W)     add (1|M0)               r2.0<1>:d     r40.7<0;1,0>:d    -r40.1<0;1,0>:d
(W)     send.ugm (1|M0)          r62      r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r64      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L3272                  L3392
L3272:
        join (16|M0)                         L3392
L3288:
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r50.4<0;1,0>:d    2:w               {Compacted,$1.src}
(W)     add (1|M0)               r2.0<1>:d     r40.7<0;1,0>:d    -r40.1<0;1,0>:d
(W)     send.ugm (1|M0)          r62      r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r7.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r64      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L3392:
        join (16|M0)                         L3496
L3408:
        mul (16|M0)              acc0.0<1>:f   r62.0<1;1,0>:f    r38.5<0;1,0>:f   {Compacted,$1.dst}
        math.sin (16|M0)         r12.0<1>:f    r58.0<1;1,0>:f                   {$9}
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted,$2.dst}
        math.cos (16|M0)         r10.0<1>:f    r58.0<1;1,0>:f                   {$10}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r54.0<1>:f    acc0.0<1;0>:f     r10.0<1;0>:f      r54.0<1>:f       {$10.dst}
L3496:
        join (16|M0)                         L6200
L3512:
(f0.1)  goto (16|M0)                         L6064                  L6064
L3528:
        cmp (16|M0)   (ne)f1.0   null<1>:f     r54.0<1;1,0>:f    r54.0<1;1,0>:f   {F@1}
(~f1.0) shr (16|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   16:w               {$1.src}
(~f1.0) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
        sync.allrd                           ($4,$5,$14,$15)
(~f1.0) add3 (16|M0)             r10.0<1>:d    r2.0<1;0>:d       r54.0<1;0>:d      32767:w               {I@1}
(~f1.0) and (16|M0)              r54.0<1>:d    r10.0<1;1,0>:d    -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.0   null<1>:f     r54.0<1;1,0>:f    r54.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r2.0<1>:ud    0xFF800000:ud
(~f1.0) sel (16|M0)              r2.0<1>:f     (abs)r54.0<1;1,0>:f  inf:f            {I@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     sel (8|M0)    (ge)f0.0   r9.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r10.0<1>:ud   r9.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r12.0<1>:ud   r11.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r13.0<1>:f    r11.0<1;1,0>:f    r12.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r50.5<1>:f    r13.0<0;1,0>:f    r13.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r4.6<1>:f     r50.5<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.2<1>:f     r4.6<0;1,0>:f     1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r50.6<1>:f    r5.2<0;1,0>:f     448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r50.6<0;1,0>:f    0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L3960                  L3960
L3856:
(W)     shr (1|M0)               r2.0<1>:ud    r50.6<0;1,0>:ud   20:w
(W)     mov (1|M0)               r9.0<1>:f     7.34683e-40:f
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r4.6<1>:d     r3.0<0;0>:d       r50.6<0;0>:d      r9.0<0>:d        {A@1}
(W)     shr (1|M0)               r5.2<1>:ud    r4.6<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r50.7<1>:d    r5.2<0;1,0>:d     -960:w               {I@1}
        goto (16|M0)                         L3960                  L4008
L3960:
        join (16|M0)                         L4008
L3976:
(W)     mul (1|M0)               r2.0<1>:f     r50.6<0;1,0>:f    512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r50.7<1>:ud   r3.0<0;1,0>:f                    {F@1}
L4008:
        join (16|M0)                         L6064
L4024:
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r50.7<0;1,0>:ud   0x8:uw              {I@2}
(f1.0)  goto (16|M0)                         L4096                  L4096
L4056:
(W)     shl (1|M0)               r2.0<1>:d     r50.7<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r53.0<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L4096                  L4128
L4096:
        join (16|M0)                         L4128
L4112:
(W)     mov (1|M0)               r2.0<1>:f     r50.7<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r53.0<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L4128:
        join (16|M0)                         L6064
L4144:
(W)     mul (1|M0)               r2.0<1>:f     r53.0<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r53.0<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r4.6<1>:f     r53.0<0;1,0>:f    1.25:f               {Compacted}
(W)     mul (1|M0)               r5.2<1>:f     r53.0<0;1,0>:f    1.75:f               {Compacted}
(W)     mul (1|M0)               r6.2<1>:f     r53.0<0;1,0>:f    2.5:f               {Compacted}
        cmp (16|M0)   (gt)f1.0   r10.0<1>:f    (abs)r54.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r12.0<1>:f    (abs)r54.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.0   r16.0<1>:f    (abs)r54.0<1;1,0>:f  r4.6<0;1,0>:f {F@5}
(W)     mul (1|M0)               r8.5<1>:f     r53.0<0;1,0>:f    3.5:f               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r53.0<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r18.0<1>:f    (abs)r54.0<1;1,0>:f  r5.2<0;1,0>:f {F@7}
        cmp (16|M0)   (gt)f1.0   r20.0<1>:f    (abs)r54.0<1;1,0>:f  r6.2<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r10.0<1;0>:d     -r12.0<1;0>:d     -r16.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r24.0<1>:f    (abs)r54.0<1;1,0>:f  r8.5<0;1,0>:f {F@4}
        sync.nop                             null                             {Compacted,$1.src}
        cmp (16|M0)   (gt)f1.0   r28.0<1>:f    (abs)r54.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r22.0<1>:d    r14.0<1;0>:d      -r18.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r26.0<1>:ud   r54.0<1;1,0>:ud   28:w
        add3 (16|M0)             r68.0<1>:d    r22.0<1;0>:d      -r24.0<1;0>:d     -r28.0<1>:d      {A@1}
        and (16|M0)   (eq)f1.0   null<1>:d     r44.0<1;1,0>:d    1:w
        bfn.0xEA (16|M0)         r10.0<1>:ud   r68.0<1;0>:ud     r26.0<1;0>:ud     r50.1<0>:ud      {I@2} // s0|s1&s2
(W)     mov (8|M0)               r12.0<2>:d    r10.1<2;1,0>:d                   {I@1}
(W)     mov (8|M0)               r12.1<2>:d    r10.0<2;1,0>:d
        and (16|M0)              r66.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r70.0<1>:d    r12.0<1;1,0>:d                   {I@2}
(~f1.0) goto (16|M0)                         L4592                  L4592
L4488:
        shl (16|M0)              r2.0<1>:d     r70.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   1:w
(W)     mov (1|M0)               a0.0<1>:ud    r8.1<0;1,0>:d                    {A@1}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r68.0<1;0>:ud     r66.0<1>:ud      {I@3} // s0|s1|s2
        add3 (16|M0)             r10.0<1>:d    r10.0<1;0>:d      r40.3<0;0>:d      r7.1<0>:d        {I@3}
        mov (16|M0)              r12.0<1>:ud   r2.0<4;1,0>:ub                   {I@2}
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$4} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L4592:
        join (16|M0)                         L6064
L4608:
(~f0.0) goto (16|M0)                         L4752                  L4752
L4624:
(W)     cmp (1|M0)    (eq)f1.1   null<1>:f     r50.5<0;1,0>:f    inf:f
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   4:w               {$4.src}
(W)     mov (1|M0)               a0.0<1>:ud    r8.1<0;1,0>:d                    {A@1}
(W&~f1.1) cmp (1|M0)  (ne)f1.1   null<1>:f     r50.5<0;1,0>:f    r50.5<0;1,0>:f
        add3 (16|M0)             r10.0<1>:d    r10.0<1;0>:d      r40.5<0;0>:d      r7.1<0>:d        {I@2}
(W&~f1.1) sel (1|M0)             r2.0<2>:b     r50.28<0;1,0>:b   127:w
        mov (16|M0)              r12.0<1>:ud   r2.0<0;1,0>:ub                   {I@1}
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$5} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L4752:
        join (16|M0)                         L6064
L4768:
(W)     add3 (1|M0)              r2.0<1>:d     r40.0<0;0>:d      r50.2<0;0>:d      -r40.1<0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r8.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r74      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        cmp (16|M0)   (ne)f1.1   null<1>:f     r74.0<1;1,0>:f    r74.0<1;1,0>:f   {$11.dst}
(~f1.1) shr (16|M0)              r2.0<1>:ud    r74.0<1;1,0>:ud   16:w
(~f1.1) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
        sync.allrd                           ($4,$5)
(~f1.1) add3 (16|M0)             r10.0<1>:d    r2.0<1;0>:d       r74.0<1;0>:d      32767:w               {I@1}
(~f1.1) and (16|M0)              r74.0<1>:d    r10.0<1;1,0>:d    -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r74.0<1;1,0>:f    r74.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r2.0<1>:ud    0xFF800000:ud
(~f1.1) sel (16|M0)              r2.0<1>:f     (abs)r74.0<1;1,0>:f  inf:f            {I@1}
(W)     sel (8|M0)    (ge)f0.0   r9.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r10.0<1>:ud   r9.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r12.0<1>:ud   r11.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r13.0<1>:f    r11.0<1;1,0>:f    r12.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r53.1<1>:f    r13.0<0;1,0>:f    r13.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r4.6<1>:f     r53.1<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.2<1>:f     r4.6<0;1,0>:f     1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r53.2<1>:f    r5.2<0;1,0>:f     448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r53.2<0;1,0>:f    0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L5248                  L5248
L5144:
(W)     shr (1|M0)               r2.0<1>:ud    r53.2<0;1,0>:ud   20:w
(W)     mov (1|M0)               r9.0<1>:f     7.34683e-40:f
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r4.6<1>:d     r3.0<0;0>:d       r53.2<0;0>:d      r9.0<0>:d        {A@1}
(W)     shr (1|M0)               r5.2<1>:ud    r4.6<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r53.3<1>:d    r5.2<0;1,0>:d     -960:w               {I@1}
        goto (16|M0)                         L5248                  L5296
L5248:
        join (16|M0)                         L5296
L5264:
(W)     mul (1|M0)               r2.0<1>:f     r53.2<0;1,0>:f    512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r53.3<1>:ud   r3.0<0;1,0>:f                    {F@1}
L5296:
        join (16|M0)                         L6064
L5312:
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r53.3<0;1,0>:ud   0x8:uw              {I@2}
(f1.1)  goto (16|M0)                         L5384                  L5384
L5344:
(W)     shl (1|M0)               r2.0<1>:d     r53.3<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r53.4<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L5384                  L5416
L5384:
        join (16|M0)                         L5416
L5400:
(W)     mov (1|M0)               r2.0<1>:f     r53.3<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r53.4<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L5416:
        join (16|M0)                         L6064
L5432:
(W)     mul (1|M0)               r2.0<1>:f     r53.4<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r53.4<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r4.6<1>:f     r53.4<0;1,0>:f    1.25:f
(W)     mul (1|M0)               r5.2<1>:f     r53.4<0;1,0>:f    1.75:f
(W)     mul (1|M0)               r6.2<1>:f     r53.4<0;1,0>:f    2.5:f
        cmp (16|M0)   (gt)f1.1   r10.0<1>:f    (abs)r74.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r12.0<1>:f    (abs)r74.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.1   r16.0<1>:f    (abs)r74.0<1;1,0>:f  r4.6<0;1,0>:f {F@5}
(W)     mul (1|M0)               r8.5<1>:f     r53.4<0;1,0>:f    3.5:f
(W)     mul (1|M0)               r2.0<1>:f     r53.4<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r18.0<1>:f    (abs)r74.0<1;1,0>:f  r5.2<0;1,0>:f {F@7}
        cmp (16|M0)   (gt)f1.1   r20.0<1>:f    (abs)r74.0<1;1,0>:f  r6.2<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r10.0<1;0>:d     -r12.0<1;0>:d     -r16.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r24.0<1>:f    (abs)r74.0<1;1,0>:f  r8.5<0;1,0>:f {F@4}
        cmp (16|M0)   (gt)f1.1   r28.0<1>:f    (abs)r74.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r22.0<1>:d    r14.0<1;0>:d      -r18.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r26.0<1>:ud   r74.0<1;1,0>:ud   28:w
        add3 (16|M0)             r72.0<1>:d    r22.0<1;0>:d      -r24.0<1;0>:d     -r28.0<1>:d      {A@1}
        bfn.0xEA (16|M0)         r10.0<1>:ud   r72.0<1;0>:ud     r26.0<1;0>:ud     r50.1<0>:ud      {I@1} // s0|s1&s2
(W)     mov (8|M0)               r12.0<2>:d    r10.1<2;1,0>:d                   {I@1}
(W)     mov (8|M0)               r12.1<2>:d    r10.0<2;1,0>:d
        and (16|M0)              r76.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r78.0<1>:d    r12.0<1;1,0>:d                   {I@2}
(~f1.0) goto (16|M0)                         L5888                  L5888
L5784:
        shl (16|M0)              r2.0<1>:d     r78.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   1:w
(W)     mov (1|M0)               a0.0<1>:ud    r8.2<0;1,0>:d                    {A@1}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r72.0<1;0>:ud     r76.0<1>:ud      {I@3} // s0|s1|s2
        add3 (16|M0)             r10.0<1>:d    r10.0<1;0>:d      r40.3<0;0>:d      r7.2<0>:d        {I@3}
        mov (16|M0)              r12.0<1>:ud   r2.0<4;1,0>:ub                   {I@2}
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$14} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L5888:
        join (16|M0)                         L6064
L5904:
(~f0.0) goto (16|M0)                         L6064                  L6144
L5920:
(W)     cmp (1|M0)    (eq)f1.0   null<1>:f     r53.1<0;1,0>:f    inf:f
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   4:w               {$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r8.2<0;1,0>:d                    {A@1}
(W&~f1.0) cmp (1|M0)  (ne)f1.0   null<1>:f     r53.1<0;1,0>:f    r53.1<0;1,0>:f
        add3 (16|M0)             r10.0<1>:d    r10.0<1;0>:d      r40.5<0;0>:d      r7.2<0>:d        {I@2}
(W&~f1.0) sel (1|M0)             r2.0<2>:b     r53.12<0;1,0>:b   127:w
        mov (16|M0)              r12.0<1>:ud   r2.0<0;1,0>:ub                   {I@1}
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$15} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
        goto (16|M0)                         L6064                  L6144
L6064:
        join (16|M0)                         L6144
L6080:
(W)     shl (1|M0)               r4.6<1>:d     r50.2<0;1,0>:d    2:w
(W)     mov (1|M0)               a0.0<1>:ud    r7.6<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r2.0<1>:d     r40.4<0;0>:d      -r50.0<0;0>:d     r4.6<0>:d        {I@2}
(W)     send.ugm (1|M0)          null     r2      r54:2   a0.0        0x2200C704           {ExBSO,A@1,$0} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L6144:
        join (16|M0)                         L6200
L6160:
        add (16|M0)              r44.0<1>:d    r44.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r44.0<1;1,0>:ud   r6.6<0;1,0>:ud   {A@1}
(f1.0)  goto.b (16|M0)                       L6200                  L2032
L6200:
        join (16|M0)                         L6216
L6216:
(W)     mov (8|M0)               r127.0<1>:f   r37.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6240:
(W)     mov (16|M0)              null<1>:ud    0x30E5739E:ud
(W)     mov (16|M0)              null<1>:ud    0x2BFF2008:ud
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
