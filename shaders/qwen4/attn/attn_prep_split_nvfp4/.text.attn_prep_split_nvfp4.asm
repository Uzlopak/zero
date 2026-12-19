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
(W)     mov (1|M0)               r38.1<1>:d    r3.0<0;1,0>:d                    {$1.dst}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r38.0<0;1,0>:ud   r38.1<0;1,0>:ud  {I@1}
(~f0.1) goto (16|M0)                         L6128                  L6128
L416:
(W)     mov (2|M0)               r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r38.1<0;1,0>:ud   r6.7<0;1,0>:ud
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r39      r2      null:0  0x0            0x02108580           {$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W&~f0.0) cmp (16|M0) (lt)f0.0   null<1>:d     r39.0<0;1,0>:ud   r6.6<0;1,0>:ud   {$3.dst}
(f0.0)  goto (16|M0)                         L6128                  L6128
L496:
(W)     add (1|M0)               r2.0<1>:d     r39.0<0;1,0>:d    -r6.6<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r6.7<0;1,0>:d     -r38.1<0;1,0>:d
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@1}
(f0.0)  goto (16|M0)                         L6128                  L6128
L552:
(W)     mov (1|M0)               a0.0<1>:ud    r8.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    8:w
(W)     mov (1|M0)               r38.2<1>:d    r37.1<0;1,0>:d
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22109500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r38.2<0;1,0>:ud   r6.2<0;1,0>:ud   {I@1}
(W)     mov (2|M0)               r40.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$4.dst}
(f0.1)  goto (16|M0)                         L704                  L704
L656:
(W)     mul (1|M0)               acc0.0<1>:d   r38.0<0;1,0>:d    r6.6<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r9.0<1>:d     r38.0<0;1,0>:d    r6.3<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r38.3<1>:d    r9.0<0;0>:d       r38.2<0;0>:d      -r6.2<0>:d       {I@1}
        goto (16|M0)                         L704                  L752
L704:
        join (16|M0)                         L752
L720:
(W)     mul (1|M0)               acc0.0<1>:d   r38.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r38.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r38.2<0;1,0>:d   {Compacted,A@1}
(W)     shl (1|M0)               r38.3<1>:d    r3.0<0;1,0>:d     1:w               {Compacted,I@1}
L752:
        join (16|M0)                         L6128
L768:
(W)     mov (8|M0)               r42.0<1>:w    0x76543210:v
(W)     mul (1|M0)               acc0.0<1>:d   r38.3<0;1,0>:d    r6.8<0;1,0>:uw   {I@3}
        mov (16|M0)              r44.0<1>:d    r1.0<1;1,0>:uw
(W)     mach (1|M0)              r41.0<1>:d    r38.3<0;1,0>:d    r6.4<0;1,0>:d
(W)     mov (1|M0)               r40.2<1>:d    r42.0<0;1,0>:uw                  {I@4}
(W)     add (8|M0)               r42.8<1>:w    r42.0<1;1,0>:w    8:w
(W)     add3 (1|M0)              r38.4<1>:d    r41.0<0;0>:d      r44.0<0;0>:d      -r40.2<0>:d      {I@2}
// The head selects one surface for both loads. Its predicate is
// uniform across the work-group and remains live through rotation.
(W&f0.1) sel (1|M0)             r85.0<1>:d    r7.3<0;1,0>:d     r7.7<0;1,0>:d
(W)     shl (1|M0)               r2.0<1>:d     r38.4<0;1,0>:d    2:w               {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r85.0<0;1,0>:d                    {A@2}
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     512:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r46      r3      null:0  a0.0        0x2220D500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L1112:
// A logical subgroup owns lanes i and i+128. Fetch both 16-float
// weight blocks while the sum16 tree and SLM barrier are in flight.
(W&f0.1) sel (1|M0)             r86.0<1>:d    r7.4<0;1,0>:d     r7.5<0;1,0>:d
(W)     add (1|M0)               r86.1<1>:d    r44.0<0;1,0>:d    -r40.2<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r86.0<0;1,0>:d                    {A@2}
(W)     shl (1|M0)               r87.0<1>:d    r86.1<0;1,0>:d    2:w               {I@2}
(W)     add (1|M0)               r88.0<1>:d    r87.0<0;1,0>:d    512:w             {I@1}
(W)     send.ugm (1|M0)          r90      r87     null:0  a0.0        0x2220D500           {ExBSO,A@2,$15}
(W)     send.ugm (1|M0)          r92      r88     null:0  a0.0        0x2220D500           {ExBSO,A@1,$0}
        mul (16|M0)              acc0.0<1>:f   r48.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,$6.dst}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r42.0<1;1,0>:w    0:w
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r46.0<1;0>:f      r46.0<1>:f       {$5.dst}
// Gather alternate words as integers. FP additions use aligned regions,
// keeping the same odd/even pairs at every level of the sum16 tree.
(W)     mov (8|M0)               r80.0<1>:ud   r10.0<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r81.0<1>:ud   r10.1<2;1,0>:ud
(W)     add (8|M0)               r82.0<1>:f    r80.0<1;1,0>:f    r81.0<1;1,0>:f   {I@1}
(~f0.0) goto (16|M0)                         L1472                  L1472
L1232:
(W)     mov (4|M0)               r80.0<1>:ud   r82.0<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r81.0<1>:ud   r82.1<2;1,0>:ud
(W)     add (4|M0)               r82.0<1>:f    r80.0<1;1,0>:f    r81.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r5.2<1>:f     r82.0<0;1,0>:f    r82.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.0<1>:f    r82.2<0;1,0>:f    r82.3<0;1,0>:f
(W)     shl (1|M0)               r11.0<1>:d    r37.8<0;1,0>:ub   2:w
(W)     add (1|M0)               r2.0<1>:f     r5.2<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     send.slm (1|M0)          null     r11     r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1472:
        join (16|M0)                         L6128
L1488:
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.slm (1|M0)          r2       r37     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r37.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (16|M0)   (gt)f1.1   null<1>:d     r6.4<0;1,0>:ud    r44.0<1;1,0>:ud
(~f1.1) goto (16|M0)                         L6128                  L6128
L1616:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw
(W)     mov (1|M0)               r13.1<1>:f    r6.4<0;1,0>:ud
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r2.0<1>:d     r39.0<0;1,0>:d    r38.0<0;1,0>:d   {Compacted,$10.src}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r14.0<1>:f    r13.1<0;1,0>:f                   {$11}
(W)     mov (1|M0)               r39.1<1>:f    r2.0<0;1,0>:ud                   {Compacted,I@1}
(W)     add (1|M0)               r4.6<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$10.dst}
(W)     add3 (1|M0)              r3.0<1>:d     r39.0<0;0>:d      r38.0<0;0>:d      -r6.6<0>:d       {F@1}
(W)     add (1|M0)               r5.2<1>:f     r4.6<0;1,0>:f     r3.1<0;1,0>:f
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r6.6<0;1,0>:uw   {Compacted,I@1}
(W)     add (1|M0)               r8.4<1>:f     r5.2<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r2.1<1>:f     r6.5<0;1,0>:ud
(W)     add (1|M0)               r9.0<1>:f     r8.4<0;1,0>:f     r3.3<0;1,0>:f    {F@2}
(W)     math.log (1|M0)          r39.2<1>:f    r40.1<0;1,0>:f                   {$12}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r3.4<0;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r9.0<1>:d     r3.0<0;1,0>:d     r6.3<0;1,0>:d    {Compacted,F@1}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r3.5<0;1,0>:f    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r38.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r2.0<1>:d     r38.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r5.2<1>:d     r2.0<0;1,0>:d     r38.2<0;1,0>:d   {I@1}
(W)     and (1|M0)               r3.0<1>:d     r6.5<0;1,0>:d     30:w               {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (1|M0)               r15.0<1>:f    r40.0<0;0>:f      r14.0<0;0>:f      r13.0<0>:f       {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r6.8<0;1,0>:uw   {I@2}
(W)     add3 (1|M0)              r4.6<1>:d     r9.0<0;0>:d       r38.2<0;0>:d      -r6.2<0>:d
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     0:w               {I@3}
(W)     mach (1|M0)              r10.0<1>:d    r5.2<0;1,0>:d     r6.4<0;1,0>:d
(W)     math.inv (1|M0)          r38.7<1>:f    r2.1<0;1,0>:f                    {$13}
(W)     mul (1|M0)               r39.7<1>:d    r4.6<0;1,0>:d     144:w               {I@3}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r38.6<1>:f    r15.0<0;1,0>:f                   {$14}
(W)     shl (1|M0)               r8.4<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r38.5<1>:ud   r6.5<0;1,0>:ud    1:w
(W&f0.1) sel (1|M0)              r39.3<1>:d    r4.0<0;1,0>:d     r5.0<0;1,0>:d
(W&f0.1) sel (1|M0)              r39.4<1>:d    r4.1<0;1,0>:d     r5.1<0;1,0>:d
(W&f0.1) sel (1|M0)              r39.5<1>:d    r4.2<0;1,0>:d     r4.4<0;1,0>:d
(W&f0.1) sel (1|M0)              r39.6<1>:d    r4.3<0;1,0>:d     r4.5<0;1,0>:d
(W)     shl (1|M0)               r43.0<1>:d    r40.2<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r43.1<1>:d    8:w
(W)     mov (1|M0)               r43.10<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     add (1|M0)               r40.4<1>:d    r39.7<0;1,0>:d    128:w               {I@7}
(W)     add (1|M0)               r40.3<1>:d    r7.0<0;1,0>:d     r8.4<0;1,0>:d    {I@7}
        sync.nop                             null                             {$15.dst}
        sync.nop                             null                             {$0.dst}
L2208:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r44.0<1;1,0>:ud   0x80:uw
(W)     mov (1|M0)               r43.2<1>:d    r44.0<0;1,0>:d
(f1.0)  sel (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r40.5<1>:d    r43.2<0;1,0>:d    -r40.2<0;1,0>:d  {I@1}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (16|M0)              r50.0<1>:f    acc0.0<1;1,0>:f   r38.6<0;1,0>:f   {Compacted,$13.dst}
(f1.0)  sel (16|M0)              r52.0<1>:f    r90.0<1;1,0>:f    r92.0<1;1,0>:f
L2440:
        cmp (16|M0)   (lt)f1.1   null<1>:d     r44.0<1;1,0>:ud   r6.5<0;1,0>:ud

        sync.nop                             null                             {Compacted,$1.src}
        mul (16|M0)              r54.0<1>:f    r50.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@1}
(~f1.1) goto (16|M0)                         L3408                  L3408
L2496:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r44.0<1;1,0>:ud   r38.5<0;1,0>:ud
        add (16|M0)              r2.0<1>:d     r44.0<1;1,0>:d    -r38.5<0;1,0>:d  {Compacted,$2.src}
        sync.allrd                           ($0,$4,$5,$15)
(f1.0)  sel (16|M0)              r10.0<1>:d    r44.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        mov (16|M0)              r14.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              acc0.0<1>:f   r14.0<1;1,0>:f    -2.0:f               {Compacted,F@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r38.7<0;1,0>:f   {Compacted}
        mul (16|M0)              r14.0<1>:f    acc0.0<1;1,0>:f   r39.2<0;1,0>:f   {Compacted}
        add (16|M0)              r12.0<1>:d    r44.0<1;1,0>:d    r38.5<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (16|M0)         r16.0<1>:f    r14.0<1;1,0>:f                   {$7}
(W)     mov (1|M0)               f1.1<1>:uw    r43.10<0;1,0>:uw
(f1.0)  sel (16|M0)              r56.0<1>:d    r12.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@2}
        add (16|M0)              r60.0<1>:d    r41.0<0;1,0>:d    r56.0<1;1,0>:d   {Compacted,I@1}
        mul (16|M0)              r58.0<1>:f    r16.0<1;1,0>:f    r39.1<0;1,0>:f   {Compacted,$7.dst}
(W)     mov (1|M0)               r40.6<1>:d    r56.0<0;1,0>:d
(W)     mov (1|M0)               r40.7<1>:d    r60.0<0;1,0>:d                   {I@2}
(f1.1)  goto (16|M0)                         L3016                  L3016
L2696:
        shl (16|M0)              r2.0<1>:d     r60.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r39.3<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shl (16|M0)              r12.0<1>:d    r56.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r39.3<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r22.0<1>:ud   r60.0<1;1,0>:ud   30:w
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r18.0<1>:ud   r12.0<1;1,0>:ud   r39.5<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (16|M0)              r24.0<1>:ud   r56.0<1;1,0>:ud   30:w
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r13.0<1;1,0>:ud   r39.5<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r29.1<2>:ud   r14.0<1;0>:ud     r22.0<1;0>:ud     r39.4<0>:ud      {I@6}
        mov (8|M8)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r31.1<2>:ud   r16.0<1;0>:ud     r23.0<1;0>:ud     r39.4<0>:ud      {I@7}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r33.1<2>:ud   r20.0<1;0>:ud     r24.0<1;0>:ud     r39.6<0>:ud      {I@5}
        mov (8|M0)               r29.0<2>:d    r10.0<1;1,0>:d
        mov (8|M8)               r31.0<2>:d    r11.0<1;1,0>:d
        add3 (8|M8)              r35.1<2>:ud   r28.0<1;0>:ud     r25.0<1;0>:ud     r39.6<0>:ud      {I@5}
        mov (8|M0)               r33.0<2>:d    r18.0<1;1,0>:d
        mov (8|M8)               r35.0<2>:d    r19.0<1;1,0>:d
        send.ugm (16|M0)         r62      r29     null:0  0x0            0x08200580           {A@4,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r64      r33     null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L3016                  L3304
L3016:
        join (16|M0)                         L3304
L3032:
(W)     add (1|M0)               r41.1<1>:d    r40.7<0;1,0>:d    -r40.2<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r85.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     shl (1|M0)               r3.0<1>:d     r41.1<0;1,0>:d    2:w               {Compacted,I@3}
(W)     add (1|M0)               r2.0<1>:d     r40.6<0;1,0>:d    -r40.2<0;1,0>:d
(W)     send.ugm (1|M0)          r62      r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r86.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r64      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L3304:
        join (16|M0)                         L3408
L3320:
        mul (16|M0)              acc0.0<1>:f   r62.0<1;1,0>:f    r38.6<0;1,0>:f   {Compacted,$2.dst}
        math.sin (16|M0)         r12.0<1>:f    r58.0<1;1,0>:f                   {$8}
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted,$3.dst}
        math.cos (16|M0)         r10.0<1>:f    r58.0<1;1,0>:f                   {$9}
(f1.0)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r54.0<1>:f    acc0.0<1;0>:f     r10.0<1;0>:f      r54.0<1>:f       {$9.dst}
L3408:
        join (16|M0)                         L6128
L3424:
(f0.1)  goto (16|M0)                         L5992                  L5992
L3440:
        cmp (16|M0)   (ne)f1.0   null<1>:f     r54.0<1;1,0>:f    r54.0<1;1,0>:f   {F@1}
(~f1.0) shr (16|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   16:w               {$2.src}
(~f1.0) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
        sync.allrd                           ($0,$4,$5,$15)
(~f1.0) add3 (16|M0)             r10.0<1>:d    r2.0<1;0>:d       r54.0<1;0>:d      32767:w               {I@1}
(~f1.0) and (16|M0)              r54.0<1>:d    r10.0<1;1,0>:d    -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r54.0<1;1,0>:f    r54.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r2.0<1>:ud    0xFF800000:ud
(~f1.1) sel (16|M0)              r2.0<1>:f     (abs)r54.0<1;1,0>:f  inf:f            {I@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     sel (8|M0)    (ge)f0.0   r9.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r10.0<1>:ud   r9.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r12.0<1>:ud   r11.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r13.0<1>:f    r11.0<1;1,0>:f    r12.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r41.2<1>:f    r13.0<0;1,0>:f    r13.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r4.6<1>:f     r41.2<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.2<1>:f     r4.6<0;1,0>:f     1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r41.3<1>:f    r5.2<0;1,0>:f     448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r41.3<0;1,0>:f    0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L3872                  L3872
L3768:
(W)     shr (1|M0)               r2.0<1>:ud    r41.3<0;1,0>:ud   20:w
(W)     mov (1|M0)               r9.0<1>:f     7.34683e-40:f
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r4.6<1>:d     r3.0<0;0>:d       r41.3<0;0>:d      r9.0<0>:d        {A@1}
(W)     shr (1|M0)               r5.2<1>:ud    r4.6<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r41.4<1>:d    r5.2<0;1,0>:d     -960:w               {I@1}
        goto (16|M0)                         L3872                  L3920
L3872:
        join (16|M0)                         L3920
L3888:
(W)     mul (1|M0)               r2.0<1>:f     r41.3<0;1,0>:f    512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r41.4<1>:ud   r3.0<0;1,0>:f                    {F@1}
L3920:
        join (16|M0)                         L5992
L3936:
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r41.4<0;1,0>:ud   0x8:uw              {I@2}
(f1.0)  goto (16|M0)                         L4008                  L4008
L3968:
(W)     shl (1|M0)               r2.0<1>:d     r41.4<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r41.5<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L4008                  L4040
L4008:
        join (16|M0)                         L4040
L4024:
(W)     mov (1|M0)               r2.0<1>:f     r41.4<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r41.5<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L4040:
        join (16|M0)                         L5992
L4056:
(W)     mul (1|M0)               r2.0<1>:f     r41.5<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r41.5<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r4.6<1>:f     r41.5<0;1,0>:f    1.25:f
(W)     mul (1|M0)               r5.2<1>:f     r41.5<0;1,0>:f    1.75:f
(W)     mul (1|M0)               r8.4<1>:f     r41.5<0;1,0>:f    2.5:f
        cmp (16|M0)   (gt)f1.0   r10.0<1>:f    (abs)r54.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r12.0<1>:f    (abs)r54.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.0   r16.0<1>:f    (abs)r54.0<1;1,0>:f  r4.6<0;1,0>:f {F@5}
(W)     mul (1|M0)               r9.0<1>:f     r41.5<0;1,0>:f    3.5:f               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r41.5<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r18.0<1>:f    (abs)r54.0<1;1,0>:f  r5.2<0;1,0>:f {F@7}
        cmp (16|M0)   (gt)f1.0   r20.0<1>:f    (abs)r54.0<1;1,0>:f  r8.4<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r10.0<1;0>:d     -r12.0<1;0>:d     -r16.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r24.0<1>:f    (abs)r54.0<1;1,0>:f  r9.0<0;1,0>:f {F@4}
        sync.nop                             null                             {Compacted,$2.src}
        cmp (16|M0)   (gt)f1.0   r28.0<1>:f    (abs)r54.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r22.0<1>:d    r14.0<1;0>:d      -r18.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r26.0<1>:ud   r54.0<1;1,0>:ud   28:w
        add3 (16|M0)             r68.0<1>:d    r22.0<1;0>:d      -r24.0<1;0>:d     -r28.0<1>:d      {A@1}
        and (16|M0)   (eq)f1.0   null<1>:d     r44.0<1;1,0>:d    1:w
        bfn.0xEA (16|M0)         r10.0<1>:ud   r68.0<1;0>:ud     r26.0<1;0>:ud     r43.1<0>:ud      {I@2} // s0|s1&s2
(W)     mov (8|M0)               r12.0<2>:d    r10.1<2;1,0>:d                   {I@1}
(W)     mov (8|M0)               r12.1<2>:d    r10.0<2;1,0>:d
        and (16|M0)              r66.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r70.0<1>:d    r12.0<1;1,0>:d                   {I@2}
(~f1.0) goto (16|M0)                         L4528                  L4528
L4424:
        shl (16|M0)              r2.0<1>:d     r70.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   1:w
(W)     mov (1|M0)               a0.0<1>:ud    r8.1<0;1,0>:d                    {A@1}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r68.0<1;0>:ud     r66.0<1>:ud      {I@3} // s0|s1|s2
        add3 (16|M0)             r10.0<1>:d    r10.0<1;0>:d      r39.7<0;0>:d      r7.1<0>:d        {I@3}
        mov (16|M0)              r12.0<1>:ud   r2.0<4;1,0>:ub                   {I@2}
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$4} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L4528:
        join (16|M0)                         L5992
L4544:
(~f0.0) goto (16|M0)                         L4688                  L4688
L4560:
(W)     cmp (1|M0)    (eq)f1.1   null<1>:f     r41.2<0;1,0>:f    inf:f
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   4:w               {$4.src}
(W)     mov (1|M0)               a0.0<1>:ud    r8.1<0;1,0>:d                    {A@1}
(W&~f1.1) cmp (1|M0)  (ne)f1.1   null<1>:f     r41.2<0;1,0>:f    r41.2<0;1,0>:f
        add3 (16|M0)             r10.0<1>:d    r10.0<1;0>:d      r40.4<0;0>:d      r7.1<0>:d        {I@2}
(W&~f1.1) sel (1|M0)             r2.0<2>:b     r41.16<0;1,0>:b   127:w
        mov (16|M0)              r12.0<1>:ud   r2.0<0;1,0>:ub                   {I@1}
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$5} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L4688:
        join (16|M0)                         L5992
L4704:
(W)     add3 (1|M0)              r2.0<1>:d     r41.0<0;0>:d      r43.2<0;0>:d      -r40.2<0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r8.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r74      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        cmp (16|M0)   (ne)f1.1   null<1>:f     r74.0<1;1,0>:f    r74.0<1;1,0>:f   {$10.dst}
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
(W)     sel (1|M0)    (ge)f0.0   r41.6<1>:f    r13.0<0;1,0>:f    r13.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r4.6<1>:f     r41.6<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.2<1>:f     r4.6<0;1,0>:f     1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r41.7<1>:f    r5.2<0;1,0>:f     448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r41.7<0;1,0>:f    0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L5184                  L5184
L5080:
(W)     shr (1|M0)               r2.0<1>:ud    r41.7<0;1,0>:ud   20:w
(W)     mov (1|M0)               r9.0<1>:f     7.34683e-40:f
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r4.6<1>:d     r3.0<0;0>:d       r41.7<0;0>:d      r9.0<0>:d        {A@1}
(W)     shr (1|M0)               r5.2<1>:ud    r4.6<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r43.3<1>:d    r5.2<0;1,0>:d     -960:w               {I@1}
        goto (16|M0)                         L5184                  L5232
L5184:
        join (16|M0)                         L5232
L5200:
(W)     mul (1|M0)               r2.0<1>:f     r41.7<0;1,0>:f    512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r43.3<1>:ud   r3.0<0;1,0>:f                    {F@1}
L5232:
        join (16|M0)                         L5992
L5248:
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r43.3<0;1,0>:ud   0x8:uw              {I@2}
(f1.1)  goto (16|M0)                         L5320                  L5320
L5280:
(W)     shl (1|M0)               r2.0<1>:d     r43.3<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r43.4<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L5320                  L5352
L5320:
        join (16|M0)                         L5352
L5336:
(W)     mov (1|M0)               r2.0<1>:f     r43.3<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r43.4<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L5352:
        join (16|M0)                         L5992
L5368:
(W)     mul (1|M0)               r2.0<1>:f     r43.4<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r43.4<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r4.6<1>:f     r43.4<0;1,0>:f    1.25:f
(W)     mul (1|M0)               r5.2<1>:f     r43.4<0;1,0>:f    1.75:f
(W)     mul (1|M0)               r8.4<1>:f     r43.4<0;1,0>:f    2.5:f
        cmp (16|M0)   (gt)f1.1   r10.0<1>:f    (abs)r74.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r12.0<1>:f    (abs)r74.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.1   r16.0<1>:f    (abs)r74.0<1;1,0>:f  r4.6<0;1,0>:f {F@5}
(W)     mul (1|M0)               r9.0<1>:f     r43.4<0;1,0>:f    3.5:f               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r43.4<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r18.0<1>:f    (abs)r74.0<1;1,0>:f  r5.2<0;1,0>:f {F@7}
        cmp (16|M0)   (gt)f1.1   r20.0<1>:f    (abs)r74.0<1;1,0>:f  r8.4<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r10.0<1;0>:d     -r12.0<1;0>:d     -r16.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r24.0<1>:f    (abs)r74.0<1;1,0>:f  r9.0<0;1,0>:f {F@4}
        cmp (16|M0)   (gt)f1.1   r28.0<1>:f    (abs)r74.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r22.0<1>:d    r14.0<1;0>:d      -r18.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r26.0<1>:ud   r74.0<1;1,0>:ud   28:w
        add3 (16|M0)             r72.0<1>:d    r22.0<1;0>:d      -r24.0<1;0>:d     -r28.0<1>:d      {A@1}
        bfn.0xEA (16|M0)         r10.0<1>:ud   r72.0<1;0>:ud     r26.0<1;0>:ud     r43.1<0>:ud      {I@1} // s0|s1&s2
(W)     mov (8|M0)               r12.0<2>:d    r10.1<2;1,0>:d                   {I@1}
(W)     mov (8|M0)               r12.1<2>:d    r10.0<2;1,0>:d
        and (16|M0)              r76.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r78.0<1>:d    r12.0<1;1,0>:d                   {I@2}
(~f1.0) goto (16|M0)                         L5816                  L5816
L5712:
        shl (16|M0)              r2.0<1>:d     r78.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   1:w
(W)     mov (1|M0)               a0.0<1>:ud    r8.2<0;1,0>:d                    {A@1}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r72.0<1;0>:ud     r76.0<1>:ud      {I@3} // s0|s1|s2
        add3 (16|M0)             r10.0<1>:d    r10.0<1;0>:d      r39.7<0;0>:d      r7.2<0>:d        {I@3}
        mov (16|M0)              r12.0<1>:ud   r2.0<4;1,0>:ub                   {I@2}
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$15} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L5816:
        join (16|M0)                         L5992
L5832:
(~f0.0) goto (16|M0)                         L5992                  L6072
L5848:
(W)     cmp (1|M0)    (eq)f1.0   null<1>:f     r41.6<0;1,0>:f    inf:f
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   4:w               {$15.src}
(W)     mov (1|M0)               a0.0<1>:ud    r8.2<0;1,0>:d                    {A@1}
(W&~f1.0) cmp (1|M0)  (ne)f1.0   null<1>:f     r41.6<0;1,0>:f    r41.6<0;1,0>:f
        add3 (16|M0)             r10.0<1>:d    r10.0<1;0>:d      r40.4<0;0>:d      r7.2<0>:d        {I@2}
(W&~f1.0) sel (1|M0)             r2.0<2>:b     r43.12<0;1,0>:b   127:w
        mov (16|M0)              r12.0<1>:ud   r2.0<0;1,0>:ub                   {I@1}
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$0} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
        goto (16|M0)                         L5992                  L6072
L5992:
        join (16|M0)                         L6072
L6008:
(W)     shl (1|M0)               r4.6<1>:d     r43.2<0;1,0>:d    2:w
(W)     mov (1|M0)               a0.0<1>:ud    r7.6<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r2.0<1>:d     r40.3<0;0>:d      -r43.0<0;0>:d     r4.6<0>:d        {I@2}
(W)     send.ugm (1|M0)          null     r2      r54:2   a0.0        0x2200C704           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L6072:
        join (16|M0)                         L6128
L6088:
        add (16|M0)              r44.0<1>:d    r44.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r44.0<1;1,0>:ud   r6.4<0;1,0>:ud   {I@1}
(f1.1)  goto.b (16|M0)                       L6128                  L2208
L6128:
        join (16|M0)                         L6144
L6144:
(W)     mov (8|M0)               r127.0<1>:f   r37.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6168:
(W)     mov (16|M0)              null<1>:ud    0x65324A15:ud
(W)     mov (16|M0)              null<1>:ud    0xBD71FD68:ud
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
