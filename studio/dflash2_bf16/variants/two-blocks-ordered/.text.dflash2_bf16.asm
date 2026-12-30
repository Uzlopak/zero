// prefetch-acts-d1-streaming-converted, and for n <= 512 the thread's own weights two rounds ahead into the L1 cache.
// x is mad's src1 and the converted weight its src2 as in shipped. Two output rows, eight tokens.
// Logical SIMD16 sums keep the reduction order of ple_bf16_batch.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.7<0;1,0>:d     0:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// Group x is the token tile and y the row block, so the groups that share weights run one after the other.
// Each step below waits for the one before it in its chain, so the chains run in turns:
// - the eight token indices, inactive rows clamped to the last input, then their byte offsets into r116..123 (widths fit
//   in 16 bits);
// - the group's ids and the weight rows' offsets r124 and r125;
// - the prefetch addresses r127. All threads of a group read the same activations. So that they do not all miss on a line
//   together, thread s asks for token s's 256 bytes of the next round's columns into the L1 cache: a gather whose result
//   nothing reads. r98 and r99 hold its terms until the sums are zeroed;
// - r103: narrow outputs (up to 512 rows) are bound by load latency, so the thread's own weights two rounds ahead into
//   the L1 cache, both 64-byte lines of each of its two rows in one gather (nothing reads r126). Wide outputs are bound by
//   traffic and skip it.
(W)     shl (1|M0)               r2.6<1>:d     r3.1<0;1,0>:d     3:w               {I@3}
(W)     shl (1|M0)               r102.3<1>:d   r3.6<0;1,0>:d     5:w
(W)     shl (1|M0)               r102.2<1>:d   r3.8<0;1,0>:ub    1:w
(W)     mov (8|M0) r100.0<1>:w 0x76543210:v
(W)     add (1|M0) r101.0<1>:d r1.6<0;1,0>:d -1:w
(W)     and (1|M0) r99.0<1>:d r3.8<0;1,0>:ub 7:w
(W)     add (1|M0)               r2.7<1>:d     r1.6<0;1,0>:d     -r2.6<0;1,0>:d   {I@6}
(W)     add (1|M0)               r102.1<1>:d   r102.3<0;1,0>:d   r102.2<0;1,0>:d  {I@5}
(W)     add (8|M0) r100.0<1>:uw r100.0<1;1,0>:uw r2.12<0;1,0>:uw {I@5}
(W)     mul (1|M0) r124.0<1>:ud r102.2<0;1,0>:uw r1.14<0;1,0>:uw {I@2}
(W)     add (1|M0) r99.1<1>:d r1.6<0;1,0>:d -1:w
(W)     add (1|M0) r99.0<1>:d r99.0<0;1,0>:d r2.6<0;1,0>:d {I@6}
(W)     shl (1|M0) r125.0<1>:ud r1.7<0;1,0>:ud 1:w
(W)     sel (8|M0) (lt)f0.0 r100.0<1>:uw r100.0<1;1,0>:uw r101.0<0;1,0>:uw {I@5}
(W)     shl (1|M0) r124.0<1>:ud r124.0<0;1,0>:ud 1:w {I@5}
(W)     sel (1|M0) (lt)f0.0 r99.0<1>:d r99.0<0;1,0>:d r99.1<0;1,0>:d {I@4}
(W)     mov (8|M0) r98.0<1>:w 0x76543210:v
(W)     mov (1|M0) r2.5<1>:d 0:w
(W)     mul (8|M0) r101.0<1>:ud r100.0<1;1,0>:uw r1.14<0;1,0>:uw {I@5}
(W)     add (1|M0) r124.0<1>:ud r124.0<0;1,0>:ud r2.1<0;1,0>:ud {I@5}
(W)     mul (1|M0) r99.0<1>:d r99.0<0;1,0>:d r1.14<0;1,0>:uw {I@5}
(W)     shl (8|M0) r127.0<1>:ud r98.0<1;1,0>:uw 5:w {I@5}
(W)     mov (1|M0) r100.5<1>:d 0:w
(W)     cmp (16|M0) (le)f1.1 null<1>:d r2.0<0;1,0>:d 512:w
(W)     shl (8|M0) r101.0<1>:ud r101.0<1;1,0>:ud 2:w {I@6}
(W)     add (1|M0) r125.0<1>:ud r124.0<0;1,0>:ud r125.0<0;1,0>:ud {I@6}
(W)     shl (1|M0) r99.0<1>:d r99.0<0;1,0>:d 2:w {I@6}
(W)     add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 256:w {I@6}
(W&f1.1) mov (1|M0) r100.5<1>:d r1.7<0;1,0>:d
(W)     mov (1|M0) a0.0<1>:ud r2.3<0;1,0>:ud
(W)     add (1|M0) r103.0<1>:ud r124.0<0;1,0>:ud 256:w {I@7}
(W)     add (1|M0) r103.1<1>:ud r124.0<0;1,0>:ud 320:w
(W)     add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud r99.0<0;1,0>:ud {I@5}
(W)     mov (1|M0) r116.0<1>:ud r101.0<0;1,0>:ud {I@7}
(W)     mov (1|M0) r117.0<1>:ud r101.1<0;1,0>:ud
(W)     mov (1|M0) r118.0<1>:ud r101.2<0;1,0>:ud
(W)     mov (1|M0) r119.0<1>:ud r101.3<0;1,0>:ud
(W)     mov (1|M0) r120.0<1>:ud r101.4<0;1,0>:ud
(W)     mov (1|M0) r121.0<1>:ud r101.5<0;1,0>:ud
(W)     mov (1|M0) r122.0<1>:ud r101.6<0;1,0>:ud
(W)     mov (1|M0) r123.0<1>:ud r101.7<0;1,0>:ud
(W)     add (1|M0) r103.2<1>:ud r125.0<0;1,0>:ud 256:w {I@7}
(W)     add (1|M0) r103.3<1>:ud r125.0<0;1,0>:ud 320:w
(W)     mov (1|M0) a0.2<1>:ud r2.2<0;1,0>:ud
(W)     mov (4|M0) r103.4<1>:ud r103.0<1;1,0>:ud {I@2}
(W)     mov (16|M0) r68.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r70.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r72.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r74.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r76.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r78.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r80.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r82.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r84.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r86.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r88.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r90.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r92.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r94.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r96.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r98.0<1>:f 0.0:f {Compacted}
L1136:
// r104..111 hold both weight rows. One 256-byte load per token fills r4..67.
        sync.nop null {A@1}
(W)     add (1|M0) r100.2<1>:d r2.5<0;1,0>:d 64:w
(W)     add (1|M0) r100.3<1>:d r2.5<0;1,0>:d 128:w
(W)     cmp (16|M0) (lt)f1.0 null<1>:d r100.2<0;1,0>:d r1.7<0;1,0>:d {I@2}
(W)     cmp (16|M0) (lt)f1.1 null<1>:d r100.3<0;1,0>:d r100.5<0;1,0>:d {I@2}
(W&f1.0) send.ugm (8|M0) r101 r127 null:0 a0.2 0x22180500 {ExBSO,A@1,$11}
(W&f1.1) send.ugm (8|M0) r126 r103 null:0 a0.0 0x22180500 {ExBSO,$12}
// Weights are read once: streaming in L1 (cache setting 6), so that the activations stay.
(W)     send.ugm (1|M0) r104 r124 null:0 a0.0 0x224CE500 {ExBSO,$1}
(W)     send.ugm (1|M0) r108 r125 null:0 a0.0 0x224CE500 {ExBSO,$2}
(W)     send.ugm (1|M0) r4 r116 null:0 a0.2 0x2288F500 {ExBSO,$3}
(W)     send.ugm (1|M0) r12 r117 null:0 a0.2 0x2288F500 {ExBSO,$4}
(W)     send.ugm (1|M0) r20 r118 null:0 a0.2 0x2288F500 {ExBSO,$5}
(W)     send.ugm (1|M0) r28 r119 null:0 a0.2 0x2288F500 {ExBSO,$6}
(W)     send.ugm (1|M0) r36 r120 null:0 a0.2 0x2288F500 {ExBSO,$7}
(W)     send.ugm (1|M0) r44 r121 null:0 a0.2 0x2288F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r52 r122 null:0 a0.2 0x2288F500 {ExBSO,$9}
(W)     send.ugm (1|M0) r60 r123 null:0 a0.2 0x2288F500 {ExBSO,$10}
(W)     add (1|M0) r2.5<1>:d r2.5<0;1,0>:d 64:w
(W)     cmp (16|M0) (lt)f0.1 null<1>:d r2.5<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
// Each native SIMD8 half advances by 16 columns per FMA. Keep the 16 sums in r68..99. Their places, and the registers of
// the converted weights, are chosen so that no mad and no add of the fold reads two registers of one bank group.
// Half A's sum is odd (x and weight even; half B the other way round). Token 0..7 has rows 0/1 of half A at r93/95, 69/71,
// 79/77, 85/87, 97/99, 73/75, 83/81, 89/91, and of half B at r94/92, 70/68, 82/80, 72/84, 98/96, 74/86, 78/76, 90/88.
// Quarters 0 and 1 of a round convert the weights into r112..115, quarter 2 into r108,109,114,115 and quarter 3 into
// r112,113,104,105: the raw weights there have been converted by then.
// The F@1 fences stop the next integer shift overwriting a weight register while the last MADs still read it.
(W)     shl (8|M0) r112.0<1>:ud r104.0<1;1,0>:uw 16:ud {$1.dst}
(W)     shl (8|M0) r113.0<1>:ud r104.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r114.0<1>:ud r108.0<1;1,0>:uw 16:ud {$2.dst}
(W)     shl (8|M0) r115.0<1>:ud r108.8<1;1,0>:uw 16:ud
(W)     add (1|M0) r124.0<1>:d r124.0<0;1,0>:d 128:w
(W)     add (1|M0) r125.0<1>:d r125.0<0;1,0>:d 128:w
        sync.nop null {A@1}
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r4.0<1;0>:f r112.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r4.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r5.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r5.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r12.0<1;0>:f r112.0<1>:f {Compacted,$4.dst}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r12.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r13.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r13.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r20.0<1;0>:f r112.0<1>:f {Compacted,$5.dst}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r20.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r21.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r21.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r28.0<1;0>:f r112.0<1>:f {Compacted,$6.dst}
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r28.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r29.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r29.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r36.0<1;0>:f r112.0<1>:f {Compacted,$7.dst}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r36.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r37.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r37.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r44.0<1;0>:f r112.0<1>:f {Compacted,$8.dst}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r44.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r45.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r45.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r52.0<1;0>:f r112.0<1>:f {Compacted,$9.dst}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r52.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r53.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r53.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r60.0<1;0>:f r112.0<1>:f {Compacted,$10.dst}
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r60.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r61.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r61.0<1;0>:f r115.0<1>:f {Compacted}
        sync.nop null {F@1}
(W)     shl (8|M0) r112.0<1>:ud r105.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r113.0<1>:ud r105.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r114.0<1>:ud r109.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r115.0<1>:ud r109.8<1;1,0>:uw 16:ud
        sync.nop null {A@1}
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r6.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r6.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r7.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r7.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r116.0<1>:d r116.0<0;1,0>:d 256:w
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r14.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r14.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r15.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r15.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r117.0<1>:d r117.0<0;1,0>:d 256:w
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r22.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r22.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r23.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r23.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r118.0<1>:d r118.0<0;1,0>:d 256:w
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r30.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r30.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r31.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r31.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r119.0<1>:d r119.0<0;1,0>:d 256:w
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r38.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r38.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r39.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r39.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r120.0<1>:d r120.0<0;1,0>:d 256:w
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r46.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r46.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r47.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r47.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r121.0<1>:d r121.0<0;1,0>:d 256:w
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r54.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r54.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r55.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r55.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r122.0<1>:d r122.0<0;1,0>:d 256:w
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r62.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r62.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r63.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r63.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r123.0<1>:d r123.0<0;1,0>:d 256:w
        sync.nop null {F@1}
(W)     shl (8|M0) r108.0<1>:ud r106.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r109.0<1>:ud r106.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r114.0<1>:ud r110.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r115.0<1>:ud r110.8<1;1,0>:uw 16:ud
        sync.nop null {A@1}
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r8.0<1;0>:f r108.0<1>:f {Compacted}
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r8.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r9.0<1;0>:f r109.0<1>:f {Compacted}
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r9.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r16.0<1;0>:f r108.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r16.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r17.0<1;0>:f r109.0<1>:f {Compacted}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r17.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r24.0<1;0>:f r108.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r24.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r25.0<1;0>:f r109.0<1>:f {Compacted}
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r25.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r32.0<1;0>:f r108.0<1>:f {Compacted}
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r32.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r33.0<1;0>:f r109.0<1>:f {Compacted}
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r33.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r40.0<1;0>:f r108.0<1>:f {Compacted}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r40.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r41.0<1;0>:f r109.0<1>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r41.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r48.0<1;0>:f r108.0<1>:f {Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r48.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r49.0<1;0>:f r109.0<1>:f {Compacted}
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r49.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r56.0<1;0>:f r108.0<1>:f {Compacted}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r56.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r57.0<1;0>:f r109.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r57.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r64.0<1;0>:f r108.0<1>:f {Compacted}
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r64.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r65.0<1;0>:f r109.0<1>:f {Compacted}
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r65.0<1;0>:f r115.0<1>:f {Compacted}
        sync.nop null {F@1}
(W)     shl (8|M0) r112.0<1>:ud r107.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r113.0<1>:ud r107.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r104.0<1>:ud r111.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r105.0<1>:ud r111.8<1;1,0>:uw 16:ud
        sync.nop null {A@1}
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r10.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r10.0<1;0>:f r104.0<1>:f {Compacted}
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r11.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r11.0<1;0>:f r105.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r18.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r18.0<1;0>:f r104.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r19.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r19.0<1;0>:f r105.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r26.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r26.0<1;0>:f r104.0<1>:f {Compacted}
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r27.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r27.0<1;0>:f r105.0<1>:f {Compacted}
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r34.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r34.0<1;0>:f r104.0<1>:f {Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r35.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r35.0<1;0>:f r105.0<1>:f {Compacted}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r42.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r42.0<1;0>:f r104.0<1>:f {Compacted}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r43.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r43.0<1;0>:f r105.0<1>:f {Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r50.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r50.0<1;0>:f r104.0<1>:f {Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r51.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r51.0<1;0>:f r105.0<1>:f {Compacted}
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r58.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r58.0<1;0>:f r104.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r59.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r59.0<1;0>:f r105.0<1>:f {Compacted}
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r66.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r66.0<1;0>:f r104.0<1>:f {Compacted}
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r67.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r67.0<1;0>:f r105.0<1>:f {Compacted}
        sync.nop null {$11.src}
(W)     add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 256:w
        sync.nop null {$12.src}
(W)     add (8|M0) r103.0<1>:ud r103.0<1;1,0>:ud 128:w
        sync.nop null {A@1}
(f0.1)  goto.b (16|M0)                       L2872                  L1136
L2872:
        join (16|M0)                         L2888
L2888:
// Fold the two SIMD8 halves, then distances 4, 2 and 1. Independent sums hide add latency, and each of the output
// addresses, one after the other in r40..47, is made between two of them.
(W)     mov (1|M0) a0.0<1>:ud r2.4<0;1,0>:ud {A@1}
(W)     mul (1|M0) r100.0<1>:ud r2.12<0;1,0>:uw r2.0<0;1,0>:uw
(W)     shl (1|M0) r100.1<1>:ud r2.0<0;1,0>:ud 2:w
(W)     add (8|M0) r4.0<1>:f r93.0<1;1,0>:f r94.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r5.0<1>:f r95.0<1;1,0>:f r92.0<1;1,0>:f {Compacted}
(W)     add (1|M0) r100.0<1>:ud r100.0<0;1,0>:ud r102.1<0;1,0>:ud {I@2}
(W)     add (8|M0) r6.0<1>:f r69.0<1;1,0>:f r70.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r7.0<1>:f r71.0<1;1,0>:f r68.0<1;1,0>:f {Compacted}
(W)     shl (1|M0) r40.0<1>:ud r100.0<0;1,0>:ud 2:w {I@1}
(W)     add (8|M0) r8.0<1>:f r79.0<1;1,0>:f r82.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r9.0<1>:f r77.0<1;1,0>:f r80.0<1;1,0>:f {Compacted}
(W)     add (1|M0) r41.0<1>:ud r40.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r10.0<1>:f r85.0<1;1,0>:f r72.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r11.0<1>:f r87.0<1;1,0>:f r84.0<1;1,0>:f {Compacted}
(W)     add (1|M0) r42.0<1>:ud r41.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r12.0<1>:f r97.0<1;1,0>:f r98.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r13.0<1>:f r99.0<1;1,0>:f r96.0<1;1,0>:f {Compacted}
(W)     add (1|M0) r43.0<1>:ud r42.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r14.0<1>:f r73.0<1;1,0>:f r74.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r15.0<1>:f r75.0<1;1,0>:f r86.0<1;1,0>:f {Compacted}
(W)     add (1|M0) r44.0<1>:ud r43.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r16.0<1>:f r83.0<1;1,0>:f r78.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r17.0<1>:f r81.0<1;1,0>:f r76.0<1;1,0>:f {Compacted}
(W)     add (1|M0) r45.0<1>:ud r44.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r18.0<1>:f r89.0<1;1,0>:f r90.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r19.0<1>:f r91.0<1;1,0>:f r88.0<1;1,0>:f {Compacted}
(W)     add (1|M0) r46.0<1>:ud r45.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r47.0<1>:ud r46.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
// The output stage's indices (r64..67, r22, r32..39, f0.0) are made between the folds; see the store below.
(W)     mov (4|M0) r48.0<1>:ud r4.4<1;1,0>:ud
(W)     and (1|M0) r64.0<1>:uw r3.8<0;1,0>:ub 7:uw
(W)     mov (4|M0) r49.0<1>:ud r5.4<1;1,0>:ud
(W)     shr (1|M0) r65.0<1>:ud r3.8<0;1,0>:ub 3:w
(W)     mov (4|M0) r50.0<1>:ud r6.4<1;1,0>:ud
(W)     mov (4|M0) r51.0<1>:ud r7.4<1;1,0>:ud
(W)     mov (4|M0) r52.0<1>:ud r8.4<1;1,0>:ud
(W)     mov (4|M0) r53.0<1>:ud r9.4<1;1,0>:ud
(W)     mov (4|M0) r54.0<1>:ud r10.4<1;1,0>:ud
(W)     shl (1|M0) r65.0<1>:ud r65.0<0;1,0>:ud 9:w {I@6}
(W)     mov (4|M0) r55.0<1>:ud r11.4<1;1,0>:ud
(W)     shl (1|M0) r66.0<1>:ud r64.0<0;1,0>:uw 3:w {I@7}
(W)     mov (4|M0) r56.0<1>:ud r12.4<1;1,0>:ud
(W)     shl (1|M0) r67.0<1>:ud r64.0<0;1,0>:uw 6:w
(W)     mov (4|M0) r57.0<1>:ud r13.4<1;1,0>:ud {F@7}
(W)     mul (1|M0) r22.0<1>:ud r100.1<0;1,0>:ud r64.0<0;1,0>:uw
(W)     mov (4|M0) r58.0<1>:ud r14.4<1;1,0>:ud {F@6}
(W)     mov (4|M0) r59.0<1>:ud r15.4<1;1,0>:ud {F@5}
(W)     mov (4|M0) r60.0<1>:ud r16.4<1;1,0>:ud {F@4}
(W)     mov (4|M0) r61.0<1>:ud r17.4<1;1,0>:ud {F@3}
(W)     mov (4|M0) r62.0<1>:ud r18.4<1;1,0>:ud {F@2}
(W)     mov (4|M0) r63.0<1>:ud r19.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r4.0<1>:f r4.0<1;1,0>:f r48.0<1;1,0>:f
(W)     add (4|M0) r5.0<1>:f r5.0<1;1,0>:f r49.0<1;1,0>:f
(W)     add (1|M0) r32.0<1>:ud r65.0<0;1,0>:ud r66.0<0;1,0>:ud {I@5}
(W)     add (4|M0) r6.0<1>:f r6.0<1;1,0>:f r50.0<1;1,0>:f
(W)     add (4|M0) r7.0<1>:f r7.0<1;1,0>:f r51.0<1;1,0>:f
(W)     add (4|M0) r8.0<1>:f r8.0<1;1,0>:f r52.0<1;1,0>:f
(W)     add (4|M0) r9.0<1>:f r9.0<1;1,0>:f r53.0<1;1,0>:f
(W)     add (4|M0) r10.0<1>:f r10.0<1;1,0>:f r54.0<1;1,0>:f
(W)     add (4|M0) r11.0<1>:f r11.0<1;1,0>:f r55.0<1;1,0>:f
(W)     add (1|M0) r33.0<1>:ud r32.0<0;1,0>:ud 0x40:uw {I@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r2.7<0;1,0>:d r64.0<0;1,0>:uw
(W)     add (4|M0) r12.0<1>:f r12.0<1;1,0>:f r56.0<1;1,0>:f
(W)     add (4|M0) r13.0<1>:f r13.0<1;1,0>:f r57.0<1;1,0>:f {I@7}
(W)     add (4|M0) r14.0<1>:f r14.0<1;1,0>:f r58.0<1;1,0>:f {I@6}
(W)     add (4|M0) r15.0<1>:f r15.0<1;1,0>:f r59.0<1;1,0>:f {I@5}
(W)     add (4|M0) r16.0<1>:f r16.0<1;1,0>:f r60.0<1;1,0>:f {I@4}
(W)     add (4|M0) r17.0<1>:f r17.0<1;1,0>:f r61.0<1;1,0>:f {I@3}
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r62.0<1;1,0>:f {I@2}
(W)     add (4|M0) r19.0<1>:f r19.0<1;1,0>:f r63.0<1;1,0>:f {I@1}
(W)     add (1|M0) r4.0<1>:f r4.0<0;1,0>:f r4.2<0;1,0>:f
(W)     add (1|M0) r4.1<1>:f r4.1<0;1,0>:f r4.3<0;1,0>:f
(W)     add (1|M0) r22.0<1>:ud r22.0<0;1,0>:ud r40.0<0;1,0>:ud {I@3}
(W)     add (1|M0) r5.0<1>:f r5.0<0;1,0>:f r5.2<0;1,0>:f
(W)     add (1|M0) r65.0<1>:ud r65.0<0;1,0>:ud r67.0<0;1,0>:ud
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r5.3<0;1,0>:f
(W)     add (1|M0) r6.0<1>:f r6.0<0;1,0>:f r6.2<0;1,0>:f
(W)     add (1|M0) r6.1<1>:f r6.1<0;1,0>:f r6.3<0;1,0>:f
(W)     add (1|M0) r34.0<1>:ud r32.0<0;1,0>:ud 0x80:uw {I@5}
(W)     add (1|M0) r7.0<1>:f r7.0<0;1,0>:f r7.2<0;1,0>:f
(W)     add (1|M0) r7.1<1>:f r7.1<0;1,0>:f r7.3<0;1,0>:f
(W)     add (1|M0) r8.0<1>:f r8.0<0;1,0>:f r8.2<0;1,0>:f
(W)     add (1|M0) r8.1<1>:f r8.1<0;1,0>:f r8.3<0;1,0>:f
(W)     add (1|M0) r22.0<1>:ud r22.0<0;1,0>:ud -r66.0<0;1,0>:d {I@3}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r9.2<0;1,0>:f
(W)     add (1|M0) r35.0<1>:ud r32.0<0;1,0>:ud 0xC0:uw
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r9.3<0;1,0>:f
(W)     add (1|M0) r10.0<1>:f r10.0<0;1,0>:f r10.2<0;1,0>:f
(W)     add (1|M0) r36.0<1>:ud r32.0<0;1,0>:ud 0x100:uw
(W)     add (1|M0) r10.1<1>:f r10.1<0;1,0>:f r10.3<0;1,0>:f
(W)     add (1|M0) r11.0<1>:f r11.0<0;1,0>:f r11.2<0;1,0>:f
(W)     add (1|M0) r11.1<1>:f r11.1<0;1,0>:f r11.3<0;1,0>:f
(W)     add (1|M0) r37.0<1>:ud r32.0<0;1,0>:ud 0x140:uw
(W)     add (1|M0) r12.0<1>:f r12.0<0;1,0>:f r12.2<0;1,0>:f
(W)     add (1|M0) r12.1<1>:f r12.1<0;1,0>:f r12.3<0;1,0>:f
(W)     add (1|M0) r13.0<1>:f r13.0<0;1,0>:f r13.2<0;1,0>:f
(W)     add (1|M0) r38.0<1>:ud r32.0<0;1,0>:ud 0x180:uw
(W)     add (1|M0) r13.1<1>:f r13.1<0;1,0>:f r13.3<0;1,0>:f
(W)     add (1|M0) r14.0<1>:f r14.0<0;1,0>:f r14.2<0;1,0>:f
(W)     add (1|M0) r39.0<1>:ud r32.0<0;1,0>:ud 0x1C0:uw
(W)     add (1|M0) r14.1<1>:f r14.1<0;1,0>:f r14.3<0;1,0>:f
(W)     add (1|M0) r15.0<1>:f r15.0<0;1,0>:f r15.2<0;1,0>:f
(W)     add (1|M0) r15.1<1>:f r15.1<0;1,0>:f r15.3<0;1,0>:f
(W)     add (1|M0) r16.0<1>:f r16.0<0;1,0>:f r16.2<0;1,0>:f
(W)     add (1|M0) r16.1<1>:f r16.1<0;1,0>:f r16.3<0;1,0>:f
(W)     add (1|M0) r17.0<1>:f r17.0<0;1,0>:f r17.2<0;1,0>:f
(W)     add (1|M0) r17.1<1>:f r17.1<0;1,0>:f r17.3<0;1,0>:f
(W)     add (1|M0) r18.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f
(W)     add (1|M0) r18.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f
(W)     add (1|M0) r19.0<1>:f r19.0<0;1,0>:f r19.2<0;1,0>:f
(W)     add (1|M0) r19.1<1>:f r19.1<0;1,0>:f r19.3<0;1,0>:f
(W)     add (1|M0) r24.0<1>:f r4.0<0;1,0>:f r4.1<0;1,0>:f
(W)     add (1|M0) r24.1<1>:f r5.0<0;1,0>:f r5.1<0;1,0>:f
(W)     add (1|M0) r25.0<1>:f r6.0<0;1,0>:f r6.1<0;1,0>:f
(W)     add (1|M0) r25.1<1>:f r7.0<0;1,0>:f r7.1<0;1,0>:f
(W)     add (1|M0) r26.0<1>:f r8.0<0;1,0>:f r8.1<0;1,0>:f
(W)     add (1|M0) r26.1<1>:f r9.0<0;1,0>:f r9.1<0;1,0>:f
(W)     add (1|M0) r27.0<1>:f r10.0<0;1,0>:f r10.1<0;1,0>:f
(W)     add (1|M0) r27.1<1>:f r11.0<0;1,0>:f r11.1<0;1,0>:f
(W)     add (1|M0) r28.0<1>:f r12.0<0;1,0>:f r12.1<0;1,0>:f
(W)     add (1|M0) r28.1<1>:f r13.0<0;1,0>:f r13.1<0;1,0>:f
(W)     add (1|M0) r29.0<1>:f r14.0<0;1,0>:f r14.1<0;1,0>:f
(W)     add (1|M0) r29.1<1>:f r15.0<0;1,0>:f r15.1<0;1,0>:f
(W)     add (1|M0) r30.0<1>:f r16.0<0;1,0>:f r16.1<0;1,0>:f
(W)     add (1|M0) r30.1<1>:f r17.0<0;1,0>:f r17.1<0;1,0>:f
(W)     add (1|M0) r31.0<1>:f r18.0<0;1,0>:f r18.1<0;1,0>:f
(W)     add (1|M0) r31.1<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f
// Each thread writes whole 64-byte lines. The group has two blocks of 16 columns, b = thread / 8, each held by eight
// threads with two columns each, m = thread & 7 (r64): thread (b, m) writes block b of token m. It puts its pair of
// token t at 512b + 64t + 8m of local memory (r32..39), and after the barrier reads the 64 bytes at 512b + 64m (r65).
// Their output offset (r22) is its own token 0's (r40, less 8m) plus m rows. A thread whose m is past the tile's tokens
// (f0.0 off) stores nothing.
(W)     send.slm (1|M0) null r32 r24:1 0x0 0x02009504 {A@1,$1}
(W)     send.slm (1|M0) null r33 r25:1 0x0 0x02009504 {A@1,$2}
(W)     send.slm (1|M0) null r34 r26:1 0x0 0x02009504 {A@1,$3}
(W)     send.slm (1|M0) null r35 r27:1 0x0 0x02009504 {A@1,$4}
(W)     send.slm (1|M0) null r36 r28:1 0x0 0x02009504 {A@1,$5}
(W)     send.slm (1|M0) null r37 r29:1 0x0 0x02009504 {A@1,$6}
(W)     send.slm (1|M0) null r38 r30:1 0x0 0x02009504 {A@1,$7}
(W)     send.slm (1|M0) null r39 r31:1 0x0 0x02009504 {A@1,$8}
(W)     send.slm (1|M0) r20 r3 null:0 0x0 0x0210001F {$14}
(W)     mov (1|M0) r21.2<1>:f 0.0:f
(W)     mov (2|M0) r21.10<1>:ub r3.11<0;1,0>:ub {F@1}
(W)     mov (8|M0) null<1>:ud r20.0<1;1,0>:ud {$14.dst}
(W)     send.gtwy (1|M0) null r21 null:0 0x0 0x02000004 {A@2,$15}
(W)     sync.bar null
(W)     send.slm (1|M0) r18 r65 null:0 0x0 0x0220D500 {A@1,$13}
        sync.nop null {$13.dst}
(W&f0.0) send.ugm (1|M0) null r22 r18:2 a0.0 0x2200D504 {ExBSO,A@1,$1}
(W)     mov (8|M0)               r112.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
        sync.nop null {$11.dst}
        sync.nop null {$12.dst}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7392:
(W)     mov (16|M0)              null<1>:ud    0x72CA09DE:ud
(W)     mov (16|M0)              null<1>:ud    0x50105C72:ud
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
