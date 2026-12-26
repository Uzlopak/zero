// Argument 3 holds the up weights. Its arena view offset occupies r5.6.
// The gate offset stays in r5.7. Unused capacity is carried at payload offset 88.
// r5.0 keeps the padded entry origin for the packed output after starts is read.
// r1 holds the loop count, input and scale offsets, tile stride and weight offsets.
// r8..23 contain all 256 signed byte pairs. Read them with 8 lane-specific addresses.
// r87..102 are the two activation planes. r103..118 hold gate and up DPAS operands.
// r119..126 hold the current integer dot product. The output pack retains the original layout.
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
        sync.nop                             null                             {Compacted,$2.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:d     r2.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (8|M0)               r3.0<1>:f     r4.0<1;1,0>:f                    {Compacted,I@2}
(W)     shl (1|M0)               r127.2<1>:d   r2.1<0;1,0>:d     5:w
(W)     shl (1|M0)               r6.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,F@1}
(W)     mov (1|M0)               r6.6<1>:ud    r4.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r6.7<0;1,0>:d                    {I@1}
(W)     send.ugm (1|M0)          r127     r7      null:0  a0.0        0x22108500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r127.4<1>:d   r127.0<0;1,0>:d                  {$4.dst}
// With a pool's slots the upper half of a length is the slot's distance from its expert's number (expert_lists).
(W)     asr (1|M0)               r127.5<1>:d   r127.4<0;1,0>:d   16:w              {I@1}
(W)     and (1|M0)               r127.4<1>:ud  r127.4<0;1,0>:ud  0xFFFF:ud         {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r127.2<0;1,0>:ud  r127.4<0;1,0>:ud {I@1}
(~f0.0) goto (8|M0)                          L17032                  L17032
L480:

(W)     shr (1|M0)               r9.0<1>:ud    r5.4<0;1,0>:ud    5:w
(W)     add3 (1|M0)              r8.0<1>:d     r127.4<0;0>:d     -r127.2<0;0>:d    7:w               {$6.src}
(W)     mov (8|M0)               r124.0<1>:f   r9.0<1;1,0>:f                    {Compacted,I@2}
(W)     shl (1|M0)               r127.0<1>:d   r2.6<0;1,0>:d     6:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r124.0<0;1,0>:d   0:w               {F@1}
(W)     shl (1|M0)               r6.2<1>:d     r2.8<0;1,0>:ub    3:w
(W)     mov (1|M0)               r1.0<1>:ud    r8.0<0;1,0>:ud                   {A@4}
(W)     mov (1|M0)               r1.1<1>:ud    r9.0<0;1,0>:ud
(W)     add (1|M0)               r127.3<1>:d   r127.4<0;1,0>:d   -r127.2<0;1,0>:d
(W)     add (1|M0)               r6.7<1>:d     r127.0<0;1,0>:d   r6.2<0;1,0>:d    {I@2}
(~f0.0) goto (8|M0)                          L2824                  L2824
L1784:
        mov (8|M0)               r31.0<1>:d    0:w
        mov (8|M0)               r32.0<1>:d    0:w
        mov (8|M0)               r33.0<1>:d    0:w
        mov (8|M0)               r34.0<1>:d    0:w
        mov (8|M0)               r35.0<1>:d    0:w
        mov (8|M0)               r36.0<1>:d    0:w
        mov (8|M0)               r37.0<1>:d    0:w
        mov (8|M0)               r38.0<1>:d    0:w
        mov (8|M0)               r23.0<1>:d    0:w
        mov (8|M0)               r24.0<1>:d    0:w
        mov (8|M0)               r25.0<1>:d    0:w
        mov (8|M0)               r26.0<1>:d    0:w
        mov (8|M0)               r27.0<1>:d    0:w
        mov (8|M0)               r28.0<1>:d    0:w
        mov (8|M0)               r29.0<1>:d    0:w
        mov (8|M0)               r30.0<1>:d    0:w
        mov (8|M0)               r15.0<1>:d    0:w
        mov (8|M0)               r16.0<1>:d    0:w
        mov (8|M0)               r17.0<1>:d    0:w
        mov (8|M0)               r18.0<1>:d    0:w
        mov (8|M0)               r19.0<1>:d    0:w
        mov (8|M0)               r20.0<1>:d    0:w
        mov (8|M0)               r21.0<1>:d    0:w
        mov (8|M0)               r22.0<1>:d    0:w
        mov (8|M0)               r7.0<1>:d     0:w                               {$7.src}
        mov (8|M0)               r8.0<1>:d     0:w                               {$11.src}
        mov (8|M0)               r9.0<1>:d     0:w
        mov (8|M0)               r10.0<1>:d    0:w                               {$5.src}
        mov (8|M0)               r11.0<1>:d    0:w
        mov (8|M0)               r12.0<1>:d    0:w
        mov (8|M0)               r13.0<1>:d    0:w
        mov (8|M0)               r14.0<1>:d    0:w
        mov (8|M0)               r39.0<1>:d    0:w
        mov (8|M0)               r40.0<1>:d    0:w
        mov (8|M0)               r41.0<1>:d    0:w
        mov (8|M0)               r42.0<1>:d    0:w
        mov (8|M0)               r43.0<1>:d    0:w
        mov (8|M0)               r44.0<1>:d    0:w
        mov (8|M0)               r45.0<1>:d    0:w
        mov (8|M0)               r46.0<1>:d    0:w
        mov (8|M0)               r47.0<1>:d    0:w
        mov (8|M0)               r48.0<1>:d    0:w
        mov (8|M0)               r49.0<1>:d    0:w
        mov (8|M0)               r50.0<1>:d    0:w
        mov (8|M0)               r51.0<1>:d    0:w
        mov (8|M0)               r52.0<1>:d    0:w
        mov (8|M0)               r53.0<1>:d    0:w
        mov (8|M0)               r54.0<1>:d    0:w
        mov (8|M0)               r55.0<1>:d    0:w
        mov (8|M0)               r56.0<1>:d    0:w
        mov (8|M0)               r57.0<1>:d    0:w
        mov (8|M0)               r58.0<1>:d    0:w
        mov (8|M0)               r59.0<1>:d    0:w
        mov (8|M0)               r60.0<1>:d    0:w
        mov (8|M0)               r61.0<1>:d    0:w
        mov (8|M0)               r62.0<1>:d    0:w
        mov (8|M0)               r63.0<1>:d    0:w
        mov (8|M0)               r64.0<1>:d    0:w
        mov (8|M0)               r65.0<1>:d    0:w
        mov (8|M0)               r66.0<1>:d    0:w
        mov (8|M0)               r67.0<1>:d    0:w
        mov (8|M0)               r68.0<1>:d    0:w
        mov (8|M0)               r69.0<1>:d    0:w
        mov (8|M0)               r70.0<1>:d    0:w
        goto (8|M0)                          L2824                  L8600
L2824:
        join (8|M0)                          L8600
L2840:
        sync.nop                             null                             {Compacted,$3.src}
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r6.6<0;1,0>:ud
(W)     mov (1|M0)               r4.0<1>:ud    r1.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r74.0<1>:d    r5.4<0;1,0>:d     4:w               {Compacted}
(W)     mov (1|M0)               r6.2<1>:d     252645135:d
(W)     mov (1|M0)               r127.7<1>:d   15:w
        mov (8|M0)               r63.0<1>:ud   0x0:ud
        mov (8|M0)               r64.0<1>:ud   0x0:ud
        mov (8|M0)               r65.0<1>:ud   0x0:ud
        mov (8|M0)               r66.0<1>:ud   0x0:ud
        mov (8|M0)               r67.0<1>:ud   0x0:ud
        mov (8|M0)               r68.0<1>:ud   0x0:ud
        mov (8|M0)               r69.0<1>:ud   0x0:ud
        mov (8|M0)               r70.0<1>:ud   0x0:ud
        mov (8|M0)               r55.0<1>:ud   0x0:ud
        mov (8|M0)               r56.0<1>:ud   0x0:ud
        mov (8|M0)               r57.0<1>:ud   0x0:ud
        mov (8|M0)               r58.0<1>:ud   0x0:ud
        mov (8|M0)               r59.0<1>:ud   0x0:ud
        mov (8|M0)               r60.0<1>:ud   0x0:ud
        mov (8|M0)               r61.0<1>:ud   0x0:ud
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,$12.dst}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r71.0<1>:ud   r127.0<0;1,0>:d                  {I@1}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
// The list and its tiles are found by the expert's number, the weights further down by its slot.
(W)     add (1|M0)               r3.0<1>:d     r3.0<0;1,0>:d     r127.5<0;1,0>:d
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r127     r71     null:0  a0.0        0x22108500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted,$7.src}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted,$11.src}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted,$5.src}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
(W)     add (1|M0)               r127.1<1>:d   r127.0<0;1,0>:d   r127.2<0;1,0>:d  {$13.dst}
// Keep the padded entry origin after the input address replaces the starts binding.
(W)     mov (1|M0)               r5.0<1>:ud    r127.1<0;1,0>:ud                 {I@1}
(W)     shr (1|M0)               r127.0<1>:ud  r5.4<0;1,0>:ud    1:w
(W)     mul (1|M0)               acc0.0<1>:d   r127.1<0;1,0>:d   r127.0<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r127.0<1>:d   r127.1<0;1,0>:d   r127.0<0;1,0>:d  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r71.0<1>:d    r127.0<0;1,0>:d                  {I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r5.4<0;1,0>:ud    8:w
(W)     mul (1|M0)               r127.1<1>:d   r127.0<0;1,0>:d   1088:w               {Compacted,I@1}
(W)     mach (1|M0)              r127.0<1>:d   r3.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     5:w               {Compacted}
(W)     add (1|M0)               r127.0<1>:d   r127.0<0;1,0>:d   r6.7<0;1,0>:d    {Compacted,I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r127.0<0;1,0>:ud  3:w               {I@1}
// Four SIMD8 groups share a K block. r72 points at this group's first header.
(W)     and (1|M0) r72.0<1>:ud r127.0<0;1,0>:ud 3:uw {I@1}
(W)     and (1|M0) r127.0<1>:ud r127.0<0;1,0>:ud 0xfffffffc:ud
(W)     mul (1|M0) r72.0<1>:ud r72.0<0;1,0>:ud 64:uw {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r127.0<0;1,0>:d   r127.2<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r127.0<1>:d    r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted}
(W)     add (1|M0) r72.0<1>:ud r127.0<0;1,0>:ud r72.0<0;1,0>:ud {I@1}
(W)     shr (1|M0)               r127.0<1>:ud  r4.0<0;1,0>:ud    3:w
(W)     mul (1|M0)               r4.0<1>:d     r5.4<0;1,0>:d     48:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r127.0<0;1,0>:d   0:w               {I@2}
(W)     add3 (1|M0)              r127.0<1>:d   r127.4<0;0>:d     -r127.2<0;0>:d    7:w
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r1.6<1>:ud    r3.0<0;1,0>:ud                   {A@3}
(W)     mov (1|M0)               r1.7<1>:ud    r4.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r73.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.0<0;1,0>:ud  0xF:uw              {I@2}
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r1.2<1>:ud    r71.0<0;1,0>:ud                  {A@2}
(W)     mov (1|M0)               r1.3<1>:ud    r72.0<0;1,0>:ud
(W)     mov (1|M0)               r1.4<1>:ud    r73.0<0;1,0>:ud
(W)     mov (1|M0)               r1.5<1>:ud    r74.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.0<0;1,0>:ud  0x17:uw
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.0<0;1,0>:ud  0x1F:uw
(W)     mov (1|M0)               r127.0<1>:d   0:w
        sync.nop null {A@1}
(W)     sync.allwr null
(W)     sync.allrd null
(W)     mov (8|M0) r71.0<1>:ud 0:ud
(W)     mov (8|M0) r72.0<1>:ud 0:ud
(W)     mov (8|M0) r73.0<1>:ud 0:ud
(W)     mov (8|M0) r74.0<1>:ud 0:ud
(W)     mov (8|M0) r75.0<1>:ud 0:ud
(W)     mov (8|M0) r76.0<1>:ud 0:ud
(W)     mov (8|M0) r77.0<1>:ud 0:ud
(W)     mov (8|M0) r78.0<1>:ud 0:ud
(W)     mov (8|M0) r79.0<1>:ud 0:ud
(W)     mov (8|M0) r80.0<1>:ud 0:ud
(W)     mov (8|M0) r81.0<1>:ud 0:ud
(W)     mov (8|M0) r82.0<1>:ud 0:ud
(W)     mov (8|M0) r83.0<1>:ud 0:ud
(W)     mov (8|M0) r84.0<1>:ud 0:ud
(W)     mov (8|M0) r85.0<1>:ud 0:ud
(W)     mov (8|M0) r86.0<1>:ud 0:ud
// After restoring alternating indices, byte i selects channels i and i+16.
// Each GRF holds sixteen pairs with a common high nibble.
(W)     mov (1|M0) r120.0<1>:ud 0xbfad9881:ud
(W)     mov (1|M0) r120.1<1>:ud 0xf6eaddcf:ud
(W)     mov (1|M0) r120.2<1>:ud 0x26190d01:ud
(W)     mov (1|M0) r120.3<1>:ud 0x71594535:ud
(W)     mov (8|M0) r121.0<1>:uw r120.0<1;1,0>:ub {I@1}
(W)     mov (8|M0) r121.8<1>:uw r120.8<1;1,0>:ub {I@1}
(W)     or (8|M0) r8.0<1>:uw r121.0<1;1,0>:uw 33024:uw {I@1}
(W)     or (8|M0) r8.8<1>:uw r121.8<1;1,0>:uw 33024:uw {I@1}
(W)     or (8|M0) r9.0<1>:uw r121.0<1;1,0>:uw 38912:uw
(W)     or (8|M0) r9.8<1>:uw r121.8<1;1,0>:uw 38912:uw
(W)     or (8|M0) r10.0<1>:uw r121.0<1;1,0>:uw 44288:uw
(W)     or (8|M0) r10.8<1>:uw r121.8<1;1,0>:uw 44288:uw
(W)     or (8|M0) r11.0<1>:uw r121.0<1;1,0>:uw 48896:uw
(W)     or (8|M0) r11.8<1>:uw r121.8<1;1,0>:uw 48896:uw
(W)     or (8|M0) r12.0<1>:uw r121.0<1;1,0>:uw 52992:uw
(W)     or (8|M0) r12.8<1>:uw r121.8<1;1,0>:uw 52992:uw
(W)     or (8|M0) r13.0<1>:uw r121.0<1;1,0>:uw 56576:uw
(W)     or (8|M0) r13.8<1>:uw r121.8<1;1,0>:uw 56576:uw
(W)     or (8|M0) r14.0<1>:uw r121.0<1;1,0>:uw 59904:uw
(W)     or (8|M0) r14.8<1>:uw r121.8<1;1,0>:uw 59904:uw
(W)     or (8|M0) r15.0<1>:uw r121.0<1;1,0>:uw 62976:uw
(W)     or (8|M0) r15.8<1>:uw r121.8<1;1,0>:uw 62976:uw
(W)     or (8|M0) r16.0<1>:uw r121.0<1;1,0>:uw 256:uw
(W)     or (8|M0) r16.8<1>:uw r121.8<1;1,0>:uw 256:uw
(W)     or (8|M0) r17.0<1>:uw r121.0<1;1,0>:uw 3328:uw
(W)     or (8|M0) r17.8<1>:uw r121.8<1;1,0>:uw 3328:uw
(W)     or (8|M0) r18.0<1>:uw r121.0<1;1,0>:uw 6400:uw
(W)     or (8|M0) r18.8<1>:uw r121.8<1;1,0>:uw 6400:uw
(W)     or (8|M0) r19.0<1>:uw r121.0<1;1,0>:uw 9728:uw
(W)     or (8|M0) r19.8<1>:uw r121.8<1;1,0>:uw 9728:uw
(W)     or (8|M0) r20.0<1>:uw r121.0<1;1,0>:uw 13568:uw
(W)     or (8|M0) r20.8<1>:uw r121.8<1;1,0>:uw 13568:uw
(W)     or (8|M0) r21.0<1>:uw r121.0<1;1,0>:uw 17664:uw
(W)     or (8|M0) r21.8<1>:uw r121.8<1;1,0>:uw 17664:uw
(W)     or (8|M0) r22.0<1>:uw r121.0<1;1,0>:uw 22784:uw
(W)     or (8|M0) r22.8<1>:uw r121.8<1;1,0>:uw 22784:uw
(W)     or (8|M0) r23.0<1>:uw r121.0<1;1,0>:uw 28928:uw
(W)     or (8|M0) r23.8<1>:uw r121.8<1;1,0>:uw 28928:uw
(W)     shl (1|M0) r88.0<1>:ud r1.2<0;1,0>:ud 2:uw
(W)     shr (1|M0) r89.0<1>:ud r1.2<0;1,0>:ud 2:uw
(W)     mul (1|M0) r1.5<1>:ud r5.4<0;1,0>:ud 17:uw
(W)     add (1|M0) r1.2<1>:ud r88.0<0;1,0>:ud r89.0<0;1,0>:ud {I@2}
(W)     shl (1|M0) r91.0<1>:ud r5.4<0;1,0>:ud 4:uw
(W)     add (1|M0) r1.4<1>:ud r1.2<0;1,0>:ud r91.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r1.6<1>:ud r1.3<0;1,0>:ud r5.7<0;1,0>:ud
(W)     add (1|M0) r1.7<1>:ud r1.3<0;1,0>:ud r5.6<0;1,0>:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r6.2<1>:ud r5.0<0;1,0>:ud
(W)     mov (1|M0) r6.4<1>:ud r5.5<0;1,0>:ud
(W)     mov (1|M0) r6.6<1>:ud 0x600000:ud
(W)     mov (1|M0) r1.0<1>:ud 0x1E0000:ud
(W)     mov (1|M0) r127.7<1>:ud 0x42800000:ud
// The six scale bits s go to mantissa bits 17..22 of 64.0: the float is exactly 64 + s. Panel h has its low
// bits at 4h, rotated left by 17 - 4h, and its high bits at 2h, shifted left by 21 - 2h.
        sync.nop null {A@1}
L3912:
        sync.nop null {A@1}
(W)     mov (1|M0) a0.0<1>:ud r6.1<0;1,0>:ud
(W)     mov (1|M0) a0.1<1>:ud r6.3<0;1,0>:ud
(W)     and (1|M0) r94.0<1>:ud r127.0<0;1,0>:ud 7:uw
(W)     and (1|M0) r95.0<1>:ud r94.0<0;1,0>:ud 6:uw {I@1}
(W)     and (1|M0) r95.1<1>:ud r94.0<0;1,0>:ud 1:uw
(W)     and (1|M0) r95.2<1>:ud r1.3<0;1,0>:ud 192:uw
(W)     shl (1|M0) r95.0<1>:ud r95.0<0;1,0>:ud 9:w {I@3}
(W)     shl (1|M0) r95.1<1>:ud r95.1<0;1,0>:ud 7:w {I@3}
(W)     mul (1|M0) r95.2<1>:ud r95.2<0;1,0>:ud 3:uw {I@3}
(W)     add3 (1|M0) r95.0<1>:d r95.0<0;0>:d r95.1<0;0>:d r95.2<0>:d {I@1}
(W)     mad (1|M0) r127.5<1>:d 17:w r94.0<0;0>:d -4:w
(W)     mad (1|M0) r127.6<1>:d 21:w r94.0<0;0>:d -2:w
(W)     add (1|M0) r95.0<1>:ud r95.0<0;1,0>:ud 256:uw {I@3}
(W)     add (1|M0) r99.0<1>:ud r1.6<0;1,0>:ud r95.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r100.0<1>:ud r1.7<0;1,0>:ud r95.0<0;1,0>:ud {I@2}
(W)     mov (1|M0) r101.0<1>:ud r1.6<0;1,0>:ud
(W)     mov (1|M0) r102.0<1>:ud r1.7<0;1,0>:ud
(W)     send.ugm (1|M0) r87 r99 null:0 a0.0 0x2240E500 {ExBSO,A@4,$0}
(W)     send.ugm (1|M0) r91 r100 null:0 a0.1 0x2240E500 {ExBSO,A@3,$1}
(W)     send.ugm (1|M0) r95 r101 null:0 a0.0 0x2220D500 {ExBSO,A@2,$2}
(W)     send.ugm (1|M0) r97 r102 null:0 a0.1 0x2220D500 {ExBSO,A@1,$3}
(W)     mov (1|M0) r127.1<1>:ud r1.2<0;1,0>:ud
(W)     mov (1|M0) r127.3<1>:ud r1.4<0;1,0>:ud
(W)     add (1|M0) r1.2<1>:ud r1.2<0;1,0>:ud 512:uw
(W)     add (1|M0) r1.4<1>:ud r1.4<0;1,0>:ud 32:uw
(W)     add (1|M0) r127.0<1>:ud r127.0<0;1,0>:ud 1:uw
(W)     and (1|M0) r119.0<1>:ud r127.0<0;1,0>:ud 7:uw {I@1}
(W)     cmp (1|M0) (eq)f1.1 null<1>:ud r119.0<0;1,0>:ud 0:uw {I@1}
(f1.1) add (1|M0) r1.6<1>:ud r1.6<0;1,0>:ud 4352:uw {I@1}
(f1.1) add (1|M0) r1.7<1>:ud r1.7<0;1,0>:ud 4352:uw
        sync.nop null {$2.dst}
        sync.nop null {A@1}
        rol (8|M0) r119.0<1>:ud r96.0<1;1,0>:ud r127.5<0;1,0>:ud
        shl (8|M0) r120.0<1>:ud r95.8<1;1,0>:uw r127.6<0;1,0>:ud
        mov (8|M0) r3.0<1>:f r95.0<1;1,0>:hf
        bfn.0xF8 (8|M0) r120.0<1>:ud r120.0<1;0>:ud r6.6<0;0>:ud r127.7<0>:ud {I@1}
        bfn.0xF8 (8|M0) r119.0<1>:ud r119.0<1;0>:ud r1.0<0;0>:ud r120.0<1>:ud {I@1}
        add (8|M0) r120.0<1>:f r119.0<1;1,0>:f -96.0:f {I@1}
        mul (8|M0) r3.0<1>:f r3.0<1;1,0>:f r120.0<1;1,0>:f {F@1}
        sync.nop null {$3.dst}
        sync.nop null {A@1}
        rol (8|M0) r119.0<1>:ud r98.0<1;1,0>:ud r127.5<0;1,0>:ud
        shl (8|M0) r120.0<1>:ud r97.8<1;1,0>:uw r127.6<0;1,0>:ud
        mov (8|M0) r4.0<1>:f r97.0<1;1,0>:hf
        bfn.0xF8 (8|M0) r120.0<1>:ud r120.0<1;0>:ud r6.6<0;0>:ud r127.7<0>:ud {I@1}
        bfn.0xF8 (8|M0) r119.0<1>:ud r119.0<1;0>:ud r1.0<0;0>:ud r120.0<1>:ud {I@1}
        add (8|M0) r120.0<1>:f r119.0<1;1,0>:f -96.0:f {I@1}
        mul (8|M0) r4.0<1>:f r4.0<1;1,0>:f r120.0<1;1,0>:f {F@1}
(W)     sync.allrd null
        sync.nop null {A@1}
        sync.nop null {$0.dst}
// INT8 DPAS uses the original alternating low/high order within each dword.
        shr (8|M0) r119.0<1>:ud r87.0<1;1,0>:ud 4:w {A@1}
        xor (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud r87.0<1;1,0>:ud {I@1}
        and (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 0x00f000f0:ud {I@1}
        shl (8|M0) r120.0<1>:ud r119.0<1;1,0>:ud 4:w {I@1}
        xor (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud r119.0<1;1,0>:ud
        xor (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud r120.0<1;1,0>:ud {I@1}
        shr (8|M0) r119.0<1>:ud r88.0<1;1,0>:ud 4:w {A@1}
        xor (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud r88.0<1;1,0>:ud {I@1}
        and (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 0x00f000f0:ud {I@1}
        shl (8|M0) r120.0<1>:ud r119.0<1;1,0>:ud 4:w {I@1}
        xor (8|M0) r88.0<1>:ud r88.0<1;1,0>:ud r119.0<1;1,0>:ud
        xor (8|M0) r88.0<1>:ud r88.0<1;1,0>:ud r120.0<1;1,0>:ud {I@1}
        shr (8|M0) r119.0<1>:ud r89.0<1;1,0>:ud 4:w {A@1}
        xor (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud r89.0<1;1,0>:ud {I@1}
        and (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 0x00f000f0:ud {I@1}
        shl (8|M0) r120.0<1>:ud r119.0<1;1,0>:ud 4:w {I@1}
        xor (8|M0) r89.0<1>:ud r89.0<1;1,0>:ud r119.0<1;1,0>:ud
        xor (8|M0) r89.0<1>:ud r89.0<1;1,0>:ud r120.0<1;1,0>:ud {I@1}
        shr (8|M0) r119.0<1>:ud r90.0<1;1,0>:ud 4:w {A@1}
        xor (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud r90.0<1;1,0>:ud {I@1}
        and (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 0x00f000f0:ud {I@1}
        shl (8|M0) r120.0<1>:ud r119.0<1;1,0>:ud 4:w {I@1}
        xor (8|M0) r90.0<1>:ud r90.0<1;1,0>:ud r119.0<1;1,0>:ud
        xor (8|M0) r90.0<1>:ud r90.0<1;1,0>:ud r120.0<1;1,0>:ud {I@1}
        shl (8|M0) a0.0<1>:uw r87.0<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r103.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r87.1<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r103.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r87.2<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r104.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r87.3<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r104.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r88.0<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r105.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r88.1<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r105.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r88.2<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r106.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r88.3<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r106.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r89.0<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r107.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r89.1<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r107.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r89.2<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r108.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r89.3<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r108.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r90.0<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r109.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r90.1<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r109.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r90.2<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r110.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r90.3<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r110.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        sync.nop null {$1.dst}
// INT8 DPAS uses the original alternating low/high order within each dword.
        shr (8|M0) r119.0<1>:ud r91.0<1;1,0>:ud 4:w {A@1}
        xor (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud r91.0<1;1,0>:ud {I@1}
        and (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 0x00f000f0:ud {I@1}
        shl (8|M0) r120.0<1>:ud r119.0<1;1,0>:ud 4:w {I@1}
        xor (8|M0) r91.0<1>:ud r91.0<1;1,0>:ud r119.0<1;1,0>:ud
        xor (8|M0) r91.0<1>:ud r91.0<1;1,0>:ud r120.0<1;1,0>:ud {I@1}
        shr (8|M0) r119.0<1>:ud r92.0<1;1,0>:ud 4:w {A@1}
        xor (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud r92.0<1;1,0>:ud {I@1}
        and (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 0x00f000f0:ud {I@1}
        shl (8|M0) r120.0<1>:ud r119.0<1;1,0>:ud 4:w {I@1}
        xor (8|M0) r92.0<1>:ud r92.0<1;1,0>:ud r119.0<1;1,0>:ud
        xor (8|M0) r92.0<1>:ud r92.0<1;1,0>:ud r120.0<1;1,0>:ud {I@1}
        shr (8|M0) r119.0<1>:ud r93.0<1;1,0>:ud 4:w {A@1}
        xor (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud r93.0<1;1,0>:ud {I@1}
        and (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 0x00f000f0:ud {I@1}
        shl (8|M0) r120.0<1>:ud r119.0<1;1,0>:ud 4:w {I@1}
        xor (8|M0) r93.0<1>:ud r93.0<1;1,0>:ud r119.0<1;1,0>:ud
        xor (8|M0) r93.0<1>:ud r93.0<1;1,0>:ud r120.0<1;1,0>:ud {I@1}
        shr (8|M0) r119.0<1>:ud r94.0<1;1,0>:ud 4:w {A@1}
        xor (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud r94.0<1;1,0>:ud {I@1}
        and (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 0x00f000f0:ud {I@1}
        shl (8|M0) r120.0<1>:ud r119.0<1;1,0>:ud 4:w {I@1}
        xor (8|M0) r94.0<1>:ud r94.0<1;1,0>:ud r119.0<1;1,0>:ud
        xor (8|M0) r94.0<1>:ud r94.0<1;1,0>:ud r120.0<1;1,0>:ud {I@1}
        shl (8|M0) a0.0<1>:uw r91.0<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r111.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r91.1<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r111.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r91.2<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r112.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r91.3<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r112.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r92.0<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r113.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r92.1<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r113.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r92.2<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r114.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r92.3<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r114.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r93.0<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r115.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r93.1<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r115.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r93.2<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r116.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r93.3<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r116.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r94.0<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r117.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r94.1<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r117.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r94.2<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r118.0<2>:uw r[a0.0,256]<1,0>:uw {A@1}
        shl (8|M0) a0.0<1>:uw r94.3<4;1,0>:ub 1:uw {A@1}
        mov (8|M0) r118.1<2>:uw r[a0.0,256]<1,0>:uw {A@1}
(W)     mov (1|M0) a0.0<1>:ud r6.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r119.0<1>:ud r127.1<0;1,0>:ud {I@2}
(W)     add (1|M0) r120.0<1>:ud r127.1<0;1,0>:ud 256:uw
(W)     mov (1|M0) r121.0<1>:ud r127.3<0;1,0>:ud
(W)     send.ugm (1|M0) r87 r119 null:0 a0.0 0x2280F500 {ExBSO,A@3,$4}
(W)     send.ugm (1|M0) r95 r120 null:0 a0.0 0x2280F500 {ExBSO,A@2,$5}
(W)     send.ugm (1|M0) r5 r121 null:0 a0.0 0x2210C500 {ExBSO,A@1,$6}
(W)     sync.allwr null
        sync.nop null {$4.dst}
        sync.nop null {$5.dst}
        sync.nop null {$6.dst}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d null:d r103:b r87.0:b {$7}
        sync.nop null {$7.dst}
        sync.nop null {A@1}
        shl (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 8:uw
        shl (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 8:uw
        shl (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 8:uw
        shl (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 8:uw
        shl (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 8:uw
        shl (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 8:uw
        shl (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 8:uw
        shl (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 8:uw
        sync.nop null {$5.dst}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d r119:d r103:b r95.0:ub {$8}
        sync.nop null {$6.dst}
        sync.nop null {$8.dst}
        sync.nop null {A@1}
        mov (8|M0) r119.0<1>:f r119.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.0<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r2.0<1;0>:f r119.0<1>:f {F@1}
        mov (8|M0) r120.0<1>:f r120.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.1<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r2.0<1;0>:f r120.0<1>:f {F@1}
        mov (8|M0) r121.0<1>:f r121.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.2<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r2.0<1;0>:f r121.0<1>:f {F@1}
        mov (8|M0) r122.0<1>:f r122.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.3<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r2.0<1;0>:f r122.0<1>:f {F@1}
        mov (8|M0) r123.0<1>:f r123.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.4<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r2.0<1;0>:f r123.0<1>:f {F@1}
        mov (8|M0) r124.0<1>:f r124.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.5<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r2.0<1;0>:f r124.0<1>:f {F@1}
        mov (8|M0) r125.0<1>:f r125.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.6<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r2.0<1;0>:f r125.0<1>:f {F@1}
        mov (8|M0) r126.0<1>:f r126.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.7<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r2.0<1;0>:f r126.0<1>:f {F@1}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d null:d r111:b r87.0:b {$7}
        sync.nop null {$7.dst}
        sync.nop null {A@1}
        shl (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 8:uw
        shl (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 8:uw
        shl (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 8:uw
        shl (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 8:uw
        shl (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 8:uw
        shl (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 8:uw
        shl (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 8:uw
        shl (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 8:uw
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d r119:d r111:b r95.0:ub {$8}
        sync.nop null {$8.dst}
        sync.nop null {A@1}
        mov (8|M0) r119.0<1>:f r119.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.0<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r2.0<1;0>:f r119.0<1>:f {F@1}
        mov (8|M0) r120.0<1>:f r120.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.1<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r2.0<1;0>:f r120.0<1>:f {F@1}
        mov (8|M0) r121.0<1>:f r121.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.2<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r2.0<1;0>:f r121.0<1>:f {F@1}
        mov (8|M0) r122.0<1>:f r122.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.3<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r2.0<1;0>:f r122.0<1>:f {F@1}
        mov (8|M0) r123.0<1>:f r123.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.4<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r2.0<1;0>:f r123.0<1>:f {F@1}
        mov (8|M0) r124.0<1>:f r124.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.5<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r2.0<1;0>:f r124.0<1>:f {F@1}
        mov (8|M0) r125.0<1>:f r125.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.6<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r2.0<1;0>:f r125.0<1>:f {F@1}
        mov (8|M0) r126.0<1>:f r126.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.7<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r2.0<1;0>:f r126.0<1>:f {F@1}
        sync.nop null {A@1}
(~f1.0) goto (8|M0) L8504 L8504
LNext1:
        sync.nop null {A@1}
(W)     add (1|M0) r127.1<1>:ud r127.1<0;1,0>:ud r1.5<0;1,0>:ud
(W)     add (1|M0) r127.3<1>:ud r127.3<0;1,0>:ud r1.5<0;1,0>:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r119.0<1>:ud r127.1<0;1,0>:ud {I@2}
(W)     add (1|M0) r120.0<1>:ud r127.1<0;1,0>:ud 256:uw
(W)     mov (1|M0) r121.0<1>:ud r127.3<0;1,0>:ud
(W)     send.ugm (1|M0) r87 r119 null:0 a0.0 0x2280F500 {ExBSO,A@3,$4}
(W)     send.ugm (1|M0) r95 r120 null:0 a0.0 0x2280F500 {ExBSO,A@2,$5}
(W)     send.ugm (1|M0) r5 r121 null:0 a0.0 0x2210C500 {ExBSO,A@1,$6}
(W)     sync.allwr null
        sync.nop null {$4.dst}
        sync.nop null {$5.dst}
        sync.nop null {$6.dst}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d null:d r103:b r87.0:b {$7}
        sync.nop null {$7.dst}
        sync.nop null {A@1}
        shl (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 8:uw
        shl (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 8:uw
        shl (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 8:uw
        shl (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 8:uw
        shl (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 8:uw
        shl (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 8:uw
        shl (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 8:uw
        shl (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 8:uw
        sync.nop null {$5.dst}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d r119:d r103:b r95.0:ub {$8}
        sync.nop null {$6.dst}
        sync.nop null {$8.dst}
        sync.nop null {A@1}
        mov (8|M0) r119.0<1>:f r119.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.0<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r2.0<1;0>:f r119.0<1>:f {F@1}
        mov (8|M0) r120.0<1>:f r120.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.1<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r2.0<1;0>:f r120.0<1>:f {F@1}
        mov (8|M0) r121.0<1>:f r121.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.2<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r2.0<1;0>:f r121.0<1>:f {F@1}
        mov (8|M0) r122.0<1>:f r122.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.3<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r2.0<1;0>:f r122.0<1>:f {F@1}
        mov (8|M0) r123.0<1>:f r123.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.4<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r2.0<1;0>:f r123.0<1>:f {F@1}
        mov (8|M0) r124.0<1>:f r124.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.5<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r2.0<1;0>:f r124.0<1>:f {F@1}
        mov (8|M0) r125.0<1>:f r125.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.6<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r2.0<1;0>:f r125.0<1>:f {F@1}
        mov (8|M0) r126.0<1>:f r126.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.7<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r2.0<1;0>:f r126.0<1>:f {F@1}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d null:d r111:b r87.0:b {$7}
        sync.nop null {$7.dst}
        sync.nop null {A@1}
        shl (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 8:uw
        shl (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 8:uw
        shl (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 8:uw
        shl (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 8:uw
        shl (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 8:uw
        shl (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 8:uw
        shl (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 8:uw
        shl (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 8:uw
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d r119:d r111:b r95.0:ub {$8}
        sync.nop null {$8.dst}
        sync.nop null {A@1}
        mov (8|M0) r119.0<1>:f r119.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.0<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r7.0<1>:f r7.0<1;0>:f r2.0<1;0>:f r119.0<1>:f {F@1}
        mov (8|M0) r120.0<1>:f r120.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.1<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r2.0<1;0>:f r120.0<1>:f {F@1}
        mov (8|M0) r121.0<1>:f r121.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.2<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r2.0<1;0>:f r121.0<1>:f {F@1}
        mov (8|M0) r122.0<1>:f r122.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.3<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r2.0<1;0>:f r122.0<1>:f {F@1}
        mov (8|M0) r123.0<1>:f r123.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.4<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r2.0<1;0>:f r123.0<1>:f {F@1}
        mov (8|M0) r124.0<1>:f r124.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.5<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r2.0<1;0>:f r124.0<1>:f {F@1}
        mov (8|M0) r125.0<1>:f r125.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.6<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r2.0<1;0>:f r125.0<1>:f {F@1}
        mov (8|M0) r126.0<1>:f r126.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.7<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r2.0<1;0>:f r126.0<1>:f {F@1}
        sync.nop null {A@1}
(~f0.1) goto (8|M0) L8504 L8504
LNext2:
        sync.nop null {A@1}
(W)     add (1|M0) r127.1<1>:ud r127.1<0;1,0>:ud r1.5<0;1,0>:ud
(W)     add (1|M0) r127.3<1>:ud r127.3<0;1,0>:ud r1.5<0;1,0>:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r119.0<1>:ud r127.1<0;1,0>:ud {I@2}
(W)     add (1|M0) r120.0<1>:ud r127.1<0;1,0>:ud 256:uw
(W)     mov (1|M0) r121.0<1>:ud r127.3<0;1,0>:ud
(W)     send.ugm (1|M0) r87 r119 null:0 a0.0 0x2280F500 {ExBSO,A@3,$4}
(W)     send.ugm (1|M0) r95 r120 null:0 a0.0 0x2280F500 {ExBSO,A@2,$5}
(W)     send.ugm (1|M0) r5 r121 null:0 a0.0 0x2210C500 {ExBSO,A@1,$6}
(W)     sync.allwr null
        sync.nop null {$4.dst}
        sync.nop null {$5.dst}
        sync.nop null {$6.dst}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d null:d r103:b r87.0:b {$7}
        sync.nop null {$7.dst}
        sync.nop null {A@1}
        shl (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 8:uw
        shl (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 8:uw
        shl (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 8:uw
        shl (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 8:uw
        shl (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 8:uw
        shl (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 8:uw
        shl (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 8:uw
        shl (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 8:uw
        sync.nop null {$5.dst}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d r119:d r103:b r95.0:ub {$8}
        sync.nop null {$6.dst}
        sync.nop null {$8.dst}
        sync.nop null {A@1}
        mov (8|M0) r119.0<1>:f r119.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.0<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r2.0<1;0>:f r119.0<1>:f {F@1}
        mov (8|M0) r120.0<1>:f r120.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.1<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r2.0<1;0>:f r120.0<1>:f {F@1}
        mov (8|M0) r121.0<1>:f r121.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.2<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r2.0<1;0>:f r121.0<1>:f {F@1}
        mov (8|M0) r122.0<1>:f r122.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.3<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r2.0<1;0>:f r122.0<1>:f {F@1}
        mov (8|M0) r123.0<1>:f r123.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.4<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r2.0<1;0>:f r123.0<1>:f {F@1}
        mov (8|M0) r124.0<1>:f r124.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.5<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r2.0<1;0>:f r124.0<1>:f {F@1}
        mov (8|M0) r125.0<1>:f r125.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.6<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r2.0<1;0>:f r125.0<1>:f {F@1}
        mov (8|M0) r126.0<1>:f r126.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.7<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r2.0<1;0>:f r126.0<1>:f {F@1}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d null:d r111:b r87.0:b {$7}
        sync.nop null {$7.dst}
        sync.nop null {A@1}
        shl (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 8:uw
        shl (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 8:uw
        shl (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 8:uw
        shl (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 8:uw
        shl (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 8:uw
        shl (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 8:uw
        shl (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 8:uw
        shl (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 8:uw
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d r119:d r111:b r95.0:ub {$8}
        sync.nop null {$8.dst}
        sync.nop null {A@1}
        mov (8|M0) r119.0<1>:f r119.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.0<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r2.0<1;0>:f r119.0<1>:f {F@1}
        mov (8|M0) r120.0<1>:f r120.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.1<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r2.0<1;0>:f r120.0<1>:f {F@1}
        mov (8|M0) r121.0<1>:f r121.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.2<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r2.0<1;0>:f r121.0<1>:f {F@1}
        mov (8|M0) r122.0<1>:f r122.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.3<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r2.0<1;0>:f r122.0<1>:f {F@1}
        mov (8|M0) r123.0<1>:f r123.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.4<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r2.0<1;0>:f r123.0<1>:f {F@1}
        mov (8|M0) r124.0<1>:f r124.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.5<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r2.0<1;0>:f r124.0<1>:f {F@1}
        mov (8|M0) r125.0<1>:f r125.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.6<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r2.0<1;0>:f r125.0<1>:f {F@1}
        mov (8|M0) r126.0<1>:f r126.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.7<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r2.0<1;0>:f r126.0<1>:f {F@1}
        sync.nop null {A@1}
(~f0.0) goto (8|M0) L8504 L8504
LNext3:
        sync.nop null {A@1}
(W)     add (1|M0) r127.1<1>:ud r127.1<0;1,0>:ud r1.5<0;1,0>:ud
(W)     add (1|M0) r127.3<1>:ud r127.3<0;1,0>:ud r1.5<0;1,0>:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r119.0<1>:ud r127.1<0;1,0>:ud {I@2}
(W)     add (1|M0) r120.0<1>:ud r127.1<0;1,0>:ud 256:uw
(W)     mov (1|M0) r121.0<1>:ud r127.3<0;1,0>:ud
(W)     send.ugm (1|M0) r87 r119 null:0 a0.0 0x2280F500 {ExBSO,A@3,$4}
(W)     send.ugm (1|M0) r95 r120 null:0 a0.0 0x2280F500 {ExBSO,A@2,$5}
(W)     send.ugm (1|M0) r5 r121 null:0 a0.0 0x2210C500 {ExBSO,A@1,$6}
(W)     sync.allwr null
        sync.nop null {$4.dst}
        sync.nop null {$5.dst}
        sync.nop null {$6.dst}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d null:d r103:b r87.0:b {$7}
        sync.nop null {$7.dst}
        sync.nop null {A@1}
        shl (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 8:uw
        shl (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 8:uw
        shl (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 8:uw
        shl (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 8:uw
        shl (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 8:uw
        shl (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 8:uw
        shl (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 8:uw
        shl (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 8:uw
        sync.nop null {$5.dst}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d r119:d r103:b r95.0:ub {$8}
        sync.nop null {$6.dst}
        sync.nop null {$8.dst}
        sync.nop null {A@1}
        mov (8|M0) r119.0<1>:f r119.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.0<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r2.0<1;0>:f r119.0<1>:f {F@1}
        mov (8|M0) r120.0<1>:f r120.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.1<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r2.0<1;0>:f r120.0<1>:f {F@1}
        mov (8|M0) r121.0<1>:f r121.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.2<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r2.0<1;0>:f r121.0<1>:f {F@1}
        mov (8|M0) r122.0<1>:f r122.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.3<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r2.0<1;0>:f r122.0<1>:f {F@1}
        mov (8|M0) r123.0<1>:f r123.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.4<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r2.0<1;0>:f r123.0<1>:f {F@1}
        mov (8|M0) r124.0<1>:f r124.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.5<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r2.0<1;0>:f r124.0<1>:f {F@1}
        mov (8|M0) r125.0<1>:f r125.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.6<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r2.0<1;0>:f r125.0<1>:f {F@1}
        mov (8|M0) r126.0<1>:f r126.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.7<0;1,0>:f r3.0<1;1,0>:f
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r2.0<1;0>:f r126.0<1>:f {F@1}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d null:d r111:b r87.0:b {$7}
        sync.nop null {$7.dst}
        sync.nop null {A@1}
        shl (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 8:uw
        shl (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 8:uw
        shl (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 8:uw
        shl (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 8:uw
        shl (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 8:uw
        shl (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 8:uw
        shl (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 8:uw
        shl (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 8:uw
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r119:d r119:d r111:b r95.0:ub {$8}
        sync.nop null {$8.dst}
        sync.nop null {A@1}
        mov (8|M0) r119.0<1>:f r119.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.0<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r2.0<1;0>:f r119.0<1>:f {F@1}
        mov (8|M0) r120.0<1>:f r120.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.1<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r2.0<1;0>:f r120.0<1>:f {F@1}
        mov (8|M0) r121.0<1>:f r121.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.2<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r2.0<1;0>:f r121.0<1>:f {F@1}
        mov (8|M0) r122.0<1>:f r122.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.3<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r2.0<1;0>:f r122.0<1>:f {F@1}
        mov (8|M0) r123.0<1>:f r123.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.4<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r2.0<1;0>:f r123.0<1>:f {F@1}
        mov (8|M0) r124.0<1>:f r124.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.5<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r2.0<1;0>:f r124.0<1>:f {F@1}
        mov (8|M0) r125.0<1>:f r125.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.6<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r2.0<1;0>:f r125.0<1>:f {F@1}
        mov (8|M0) r126.0<1>:f r126.0<1;1,0>:d
        mul (8|M0) r2.0<1>:f r5.7<0;1,0>:f r4.0<1;1,0>:f
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r2.0<1;0>:f r126.0<1>:f {F@1}
        sync.nop null {A@1}
L8504:
        join (8|M0) L8600
(W)     cmp (8|M0) (lt)f1.1 null<1>:ud r127.0<0;1,0>:ud r1.1<0;1,0>:ud {A@1}
        sync.nop null {A@1}
(f1.1) goto.b (8|M0) L8600 L3912
L8600:
        join (8|M0) L17032
        mov (8|M0) r8.0<1>:ud r71.0<1;1,0>:ud
        mov (8|M0) r9.0<1>:ud r72.0<1;1,0>:ud
        mov (8|M0) r10.0<1>:ud r73.0<1;1,0>:ud
        mov (8|M0) r11.0<1>:ud r74.0<1;1,0>:ud
        mov (8|M0) r12.0<1>:ud r75.0<1;1,0>:ud
        mov (8|M0) r13.0<1>:ud r76.0<1;1,0>:ud
        mov (8|M0) r14.0<1>:ud r77.0<1;1,0>:ud
        mov (8|M0) r15.0<1>:ud r78.0<1;1,0>:ud
        mov (8|M0) r16.0<1>:ud r79.0<1;1,0>:ud
        mov (8|M0) r17.0<1>:ud r80.0<1;1,0>:ud
        mov (8|M0) r18.0<1>:ud r81.0<1;1,0>:ud
        mov (8|M0) r19.0<1>:ud r82.0<1;1,0>:ud
        mov (8|M0) r20.0<1>:ud r83.0<1;1,0>:ud
        mov (8|M0) r21.0<1>:ud r84.0<1;1,0>:ud
        mov (8|M0) r22.0<1>:ud r85.0<1;1,0>:ud
        mov (8|M0) r23.0<1>:ud r86.0<1;1,0>:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r5.0<1>:ud r6.2<0;1,0>:ud
(W)     mov (1|M0) r5.5<1>:ud r6.4<0;1,0>:ud
        sync.nop null {A@1}
L8616:
// The two retained CT accumulators now hold gate and up of the same eight channels.
// Retire the matrix loop sends
// before reusing temporary registers for the exact SiLU and FP16 packing epilogue.
(W)     sync.allrd                           null
(W)     sync.allwr                           null
(W)     mov (1|M0)               r80.0<1>:ud   r5.0<0;1,0>:ud
(W)     shr (1|M0)               r81.0<1>:ud   r5.5<0;1,0>:ud    1:w
        sync.nop                             null                             {A@1}
(W)     mul (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:uw
(W)     shr (1|M0)               r82.0<1>:ud   r6.7<0;1,0>:ud    5:w
(W)     shr (1|M0)               r83.0<1>:ud   r6.7<0;1,0>:ud    4:w
(W)     and (1|M0)               r84.0<1>:ud   r6.7<0;1,0>:ud    15:ud
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r82.0<1>:ud   r82.0<0;1,0>:ud   7:w
(W)     and (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   1:ud
(W)     shr (1|M0)               r84.0<1>:ud   r84.0<0;1,0>:ud   1:w
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   6:w
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r82.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     add3 (1|M0)              r80.0<1>:ud   r80.0<0;0>:ud     r83.0<0;0>:ud     r84.0<0>:ud
(W)     add (1|M0)               r85.0<1>:ud   r127.4<0;1,0>:ud  -r127.2<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   2:w
(W)     shl (1|M0)               r81.0<1>:ud   r5.5<0;1,0>:ud    4:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:ud
        sync.nop                             null                             {A@1}
// FP16 channel/2 is a dword index; channel&1 selects its half. A native SIMD8
// conversion packs eight adjacent channels into four dwords. Each entry advances
// eight dwords, and each 16-channel half advances 64: identical to the existing
// down operands. All eight entries are written, including the repeated input tail.
LJointTile0:
        mul (8|M0)               r71.0<1>:f    r23.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r23.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r31.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   0:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r24.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r24.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r32.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   32:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r25.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r25.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r33.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   64:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r26.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r26.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r34.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   96:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r27.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r27.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r35.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   128:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r28.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r28.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r36.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   160:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r29.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r29.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r37.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   192:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r30.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r30.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r38.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   224:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
LJointTile1:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   8:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0)               r71.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r15.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r7.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   0:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r16.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r16.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r8.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   32:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r17.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r17.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r9.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   64:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r18.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r18.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r10.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   96:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r19.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r19.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r11.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   128:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r20.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r20.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r12.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   160:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r21.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r21.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r13.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   192:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r22.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r22.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r14.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   224:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
LJointTile2:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   16:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0)               r71.0<1>:f    r39.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r39.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r47.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   0:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r40.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r40.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r48.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   32:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r41.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r41.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r49.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   64:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r42.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r42.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r50.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   96:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r43.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r43.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r51.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   128:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r44.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r44.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r52.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   160:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r45.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r45.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r53.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   192:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r46.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r46.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r54.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   224:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
LJointTile3:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   24:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0)               r71.0<1>:f    r55.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r55.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r63.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   0:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r56.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r56.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r64.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   32:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r57.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r57.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r65.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   64:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r58.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r58.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r66.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   96:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r59.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r59.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r67.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   128:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r60.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r60.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r68.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   160:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r61.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r61.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r69.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   192:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r62.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r62.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r70.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   224:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
L17032:
        join (8|M0)                          L17048
L17048:
(W)     mov (8|M0)               r112.0<1>:f   r0.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17072:
(W)     mov (16|M0)              null<1>:ud    0xBA77EF6A:ud
(W)     mov (16|M0)              null<1>:ud    0x636F38F6:ud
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
