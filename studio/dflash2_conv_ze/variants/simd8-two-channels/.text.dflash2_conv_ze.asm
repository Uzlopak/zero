// simd16-ahead declared SIMD8: group 64 = 8 threads, a lane takes two channels c, c + 1. r7 holds the lanes' even c and
// r8 the odd, so every vector instruction and message is the 16 wide one of simd16-ahead, (W) as only 8 lanes are on.
// Grid (hidden / 128, rows):  out[t][c] = sum over k < K, k <= t of
//   (base[side*K + k][c] + dynamic[t][(side*K + k) * groups + c / group]) * x[t - k][c]
// Kept from the header: r2.6 = t, r5.4 = hidden, r5.5 = K, r5.6 = group, r5.7 = side, r6.0-r6.2 = surface offsets of
// x, dynamic and base. r3.1 = groups = hidden / group, r10 = the running sum.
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
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r5.6<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
// c = group * 128 + 2 * lane id (+ the global offset), and one more for the second channel. No add3 of the id twice:
// this chip reads a packed word wrongly as a third source.
(W)     shl (8|M0)               r7.0<1>:d     r1.0<1;1,0>:uw    1:w               {I@1}
(W)     add3 (8|M0)              r7.0<1>:d     r3.0<0;0>:d       r7.0<1;0>:d       r4.0<0>:d        {I@1}
(W)     add (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     1:w               {I@1}
(~f1.0) goto (8|M0)                          L400                  L400
L368:
(W)     mov (1|M0)               r3.1<1>:d     -1:w
        goto (8|M0)                          L400                  L848
L400:
        join (8|M0)                          L848
L416:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r14.1<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.4<1>:f     r4.3<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r3.3<1>:f     r5.4<0;1,0>:ud
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r3.4<1>:f     r4.4<0;0>:f       r14.1<0;0>:f      r4.4<0>:f        {F@2}
(W)     mov (1|M0)               r3.2<1>:ud    r4.3<0;1,0>:f
(W)     mov (1|M0)               r3.6<1>:ud    r3.3<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r3.5<1>:f     r3.3<0;1,0>:f     r3.4<0;1,0>:f    {F@1}
(W)     add (1|M0)               r13.4<1>:d    r5.6<0;1,0>:d     -r3.2<0;1,0>:d   {I@2}
(W)     add (1|M0)               r13.5<1>:d    r5.4<0;1,0>:d     -r3.6<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r3.7<1>:ud    r3.5<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r12.4<1>:f    r13.4<0;1,0>:ud                  {I@3}
(W)     mov (1|M0)               r12.5<1>:f    r13.5<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r6.4<1>:f     r3.7<0;1,0>:ud                   {I@1}
(W)     mad (1|M0)               r4.5<1>:f     r3.3<0;0>:f       r6.4<0;0>:f       -r4.3<0>:f       {F@1}
(W)     mad (1|M0)               r4.6<1>:f     r12.5<0;0>:f      r6.4<0;0>:f       -r12.4<0>:f
(W)     add (1|M0)               r4.7<1>:f     r4.5<0;1,0>:f     r4.6<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r5.0<1>:f     r3.4<0;1,0>:f     r4.7<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.1<1>:ud    r5.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r5.2<1>:d     r5.1<0;1,0>:d     r3.7<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r9.0<1>:d     r5.2<0;1,0>:d     r5.6<0;1,0>:d
(W)     add (1|M0)               r5.3<1>:d     r5.4<0;1,0>:d     -r9.0<0;1,0>:d   {I@1}
(W)     cmp (1|M0)    (ge)f0.0   r9.1<1>:ud    r5.3<0;1,0>:ud    r5.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r3.1<1>:d     r5.1<0;0>:d       r3.7<0;0>:d       -r9.1<0>:d       {I@1}
L848:
        join (8|M0)                          L864
L864:
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.5<0;1,0>:d     0:w               {Compacted}
(~f0.0) goto (8|M0)                          L920                  L920
L888:
(W)     mov (16|M0)              r10.0<1>:ud   0x0:ud
        goto (8|M0)                          L920                  L1936
L920:
        join (8|M0)                          L1936
L936:
(W)     shl (1|M0)               r6.5<1>:d     r5.5<0;1,0>:d     1:w
(W)     mul (1|M0)               acc0.0<1>:d   r6.5<0;1,0>:d     r3.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r6.5<0;1,0>:d     r3.1<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw
(W)     mach (1|M0)              r13.0<1>:d    r5.7<0;1,0>:d     r5.5<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r12.0<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r14.0<1>:d    r2.6<0;1,0>:d     r12.0<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r13.0<0;1,0>:d    r3.2<0;1,0>:uw   {Compacted,I@3}
(W)     mach (1|M0)              r15.0<1>:d    r13.0<0;1,0>:d    r3.1<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r6.6<1>:d     r14.0<0;1,0>:d    r15.0<0;1,0>:d   {Compacted,I@1}
(~f1.0) goto (8|M0)                          L1104                  L1104
L1072:
(W)     mov (16|M0)              r18.0<1>:d    -1:w
        goto (8|M0)                          L1104                  L1488
L1104:
        join (8|M0)                          L1488
L1120:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r9.2<1>:f     r5.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r14.2<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.4<1>:f     r9.2<0;1,0>:f                    {@2,$4}
(W)     mov (16|M0)              r16.0<1>:f    r7.0<1;1,0>:ud
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r9.5<1>:f     r9.4<0;0>:f       r14.2<0;0>:f      r9.4<0>:f        {F@2}
(W)     mov (1|M0)               r6.7<1>:ud    r9.2<0;1,0>:f
(W)     mov (16|M0)              r22.0<1>:ud   r16.0<1;1,0>:f                   {F@2}
(W)     mul (16|M0)              r20.0<1>:f    r16.0<1;1,0>:f    r9.5<0;1,0>:f    {F@1}
(W)     add (1|M0)               r9.3<1>:d     r5.6<0;1,0>:d     -r6.7<0;1,0>:d   {I@2}
(W)     add (16|M0)              r22.0<1>:d    r7.0<1;1,0>:d     -r22.0<1;1,0>:d  {I@2}
(W)     mov (16|M0)              r26.0<1>:ud   r20.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r9.6<1>:f     r9.3<0;1,0>:ud                   {I@3}
(W)     mov (16|M0)              r24.0<1>:f    r22.0<1;1,0>:ud                  {I@2}
(W)     mov (16|M0)              r33.0<1>:f    r26.0<1;1,0>:ud                  {I@1}
(W)     mad (16|M0)              acc0.0<1>:f   r16.0<1;0>:f      r33.0<1;0>:f      -r9.2<0>:f       {F@1}
(W)     mad (16|M0)              acc2.0<1>:f   r24.0<1;0>:f      r33.0<1;0>:f      -r9.6<0>:f
(W)     add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
(W)     mul (16|M0)              r36.0<1>:f    r9.5<0;1,0>:f     acc0.0<1;1,0>:f
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (16|M0)              r38.0<1>:ud   r36.0<1;1,0>:f                   {A@1}
(W)     add (16|M0)              r40.0<1>:d    r38.0<1;1,0>:d    r26.0<1;1,0>:d   {I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r40.0<1;1,0>:d    r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (8|M0)              r40.0<1>:d    r40.0<1;1,0>:d    r5.6<0;1,0>:d
(W)     mul (8|M8)               acc0.0<1>:d   r41.0<1;1,0>:d    r5.12<0;1,0>:uw
(W)     mach (8|M8)              r41.0<1>:d    r41.0<1;1,0>:d    r5.6<0;1,0>:d
(W)     add (16|M0)              r40.0<1>:d    r7.0<1;1,0>:d     -r40.0<1;1,0>:d  {I@1}
(W)     cmp (16|M0)   (ge)f1.1   r44.0<1>:ud   r40.0<1;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(W)     add3 (16|M0)             r18.0<1>:d    r38.0<1;0>:d      r26.0<1;0>:d      -r44.0<1>:d      {I@1}
L1488:
        join (8|M0)                          L1936
L1504:
(W)     mov (16|M0)              r10.0<1>:f    0.0:f
(W)     mov (1|M0)               r9.7<1>:d     0:w
L1528:
(W)     add (1|M0)               r12.1<1>:d    r13.0<0;1,0>:d    r9.7<0;1,0>:d    {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r12.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r42.0<1>:d    r12.1<0;1,0>:d    r5.4<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r9.7<0;1,0>:d     r3.2<0;1,0>:uw
(W)     add (16|M0)              r46.0<1>:d    r42.0<0;1,0>:d    r7.0<1;1,0>:d    {I@2}
(W)     mach (1|M0)              r52.0<1>:d    r9.7<0;1,0>:d     r3.1<0;1,0>:d
(W)     shl (16|M0)              r46.0<1>:d    r46.0<1;1,0>:d    2:w               {I@2}
(W)     add (1|M0)               r12.2<1>:d    r2.6<0;1,0>:d     -r9.7<0;1,0>:d
(W)     send.ugm (16|M0)         r48      r46     null:0  a0.0        0x24200500           {ExBSO,A@2,$5} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     add3 (16|M0)             r50.0<1>:d    r52.0<0;0>:d      r6.6<0;0>:d       r18.0<1>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r12.2<0;1,0>:d    r5.8<0;1,0>:uw   {I@3}
(W)     shl (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    2:w               {I@3}
(W)     mach (1|M0)              r43.0<1>:d    r12.2<0;1,0>:d    r5.4<0;1,0>:d
(W)     send.ugm (16|M0)         r53      r50     null:0  a0.0        0x24200500           {ExBSO,A@2,$6} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     add (16|M0)              r58.0<1>:d    r43.0<0;1,0>:d    r7.0<1;1,0>:d    {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     shl (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    2:w               {I@2}
(W)     send.ugm (16|M0)         r62      r58     null:0  a0.0        0x24200500           {ExBSO,A@1,$7} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
// The loop over k, as in simd16-ahead: two sets of loads take turns (A: r48, r53, r62; B: r64, r66, r68).
(W)     shl (1|M0)               r80.0<1>:d    r5.4<0;1,0>:d     2:w               {A@1}
(W)     shl (1|M0)               r80.1<1>:d    r3.1<0;1,0>:d     2:w
L1680:
(W)     add (1|M0)               r12.3<1>:d    r9.7<0;1,0>:d     1:w               {A@1}
(W)     cmp (16|M0)   (le)f0.1   null<1>:ud    r12.3<0;1,0>:ud   r2.6<0;1,0>:ud   {I@1}
(W&f0.1) cmp (16|M0)  (lt)f0.1   null<1>:ud    r12.3<0;1,0>:ud   r5.5<0;1,0>:ud
(W&~f0.1) jmpi                               LLastA
(W)     add (16|M0)              r70.0<1>:d    r46.0<1;1,0>:d    r80.0<0;1,0>:d   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     send.ugm (16|M0)         r64      r70     null:0  a0.0        0x24200500           {ExBSO,A@1,$9} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     add (16|M0)              r72.0<1>:d    r50.0<1;1,0>:d    r80.1<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     send.ugm (16|M0)         r66      r72     null:0  a0.0        0x24200500           {ExBSO,A@1,$10} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     add (16|M0)              r74.0<1>:d    r58.0<1;1,0>:d    -r80.0<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     send.ugm (16|M0)         r68      r74     null:0  a0.0        0x24200500           {ExBSO,A@1,$11} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.dst}
(W)     add (16|M0)              acc0.0<1>:f   r48.0<1;1,0>:f    r53.0<1;1,0>:f   {$5.dst}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mad (16|M0)              r10.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r62.0<1>:f       {F@1}
(W)     add (1|M0)               r12.3<1>:d    r12.3<0;1,0>:d    1:w               {A@1}
(W)     cmp (16|M0)   (le)f0.1   null<1>:ud    r12.3<0;1,0>:ud   r2.6<0;1,0>:ud   {I@1}
(W&f0.1) cmp (16|M0)  (lt)f0.1   null<1>:ud    r12.3<0;1,0>:ud   r5.5<0;1,0>:ud
(W&~f0.1) jmpi                               LLastB
(W)     add (16|M0)              r46.0<1>:d    r70.0<1;1,0>:d    r80.0<0;1,0>:d   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     send.ugm (16|M0)         r48      r46     null:0  a0.0        0x24200500           {ExBSO,A@1,$5} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     add (16|M0)              r50.0<1>:d    r72.0<1;1,0>:d    r80.1<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     send.ugm (16|M0)         r53      r50     null:0  a0.0        0x24200500           {ExBSO,A@1,$6} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     add (16|M0)              r58.0<1>:d    r74.0<1;1,0>:d    -r80.0<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     send.ugm (16|M0)         r62      r58     null:0  a0.0        0x24200500           {ExBSO,A@1,$7} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.dst}
(W)     add (16|M0)              acc0.0<1>:f   r64.0<1;1,0>:f    r66.0<1;1,0>:f   {$9.dst}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (16|M0)              r10.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r68.0<1>:f       {F@1}
(W)     add (1|M0)               r9.7<1>:d     r12.3<0;1,0>:d    0:w               {A@1}
(W)     jmpi                                 L1680
LLastA:
        sync.nop                             null                             {Compacted,$6.dst}
(W)     add (16|M0)              acc0.0<1>:f   r48.0<1;1,0>:f    r53.0<1;1,0>:f   {$5.dst}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mad (16|M0)              r10.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r62.0<1>:f       {F@1}
(W)     jmpi                                 L1936
LLastB:
        sync.nop                             null                             {Compacted,$10.dst}
(W)     add (16|M0)              acc0.0<1>:f   r64.0<1;1,0>:f    r66.0<1;1,0>:f   {$9.dst}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (16|M0)              r10.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r68.0<1>:f       {F@1}
L1936:
        join (8|M0)                          L1952
L1952:
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r5.8<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r55.0<1>:d    r2.6<0;1,0>:d     r5.4<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     add (16|M0)              r60.0<1>:d    r55.0<0;1,0>:d    r7.0<1;1,0>:d    {I@2}
(W)     shl (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    2:w               {I@1}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (16|M0)         null     r60     r10:2   a0.0        0x24000504           {ExBSO,$8} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2064:
(W)     mov (16|M0)              null<1>:ud    0x3F8CA829:ud
(W)     mov (16|M0)              null<1>:ud    0xA2355F2B:ud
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
