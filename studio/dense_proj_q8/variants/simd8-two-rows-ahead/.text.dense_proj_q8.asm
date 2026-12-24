// One-token Q8_0 projection. Native SIMD8, two output rows per subgroup, eight subgroups in a group of 64.
// Weights: tiles of eight rows, 128-byte pieces taking turns by row. Scales: 16-byte pieces the same way.
// Every step takes 16 panels of 16 inputs. Lane l sums panels l and l+8 separately, which keeps the bits of the former 16-lane sum.
// r2.0 k, r2.1 n; a0.0..3 are x, words, scales and y.
// r4..11 x addresses, r12..15 weight addresses, r20..23 sums (two a row), r28.0 scale address, r29.0 steps left
// r32..63 x, r64..79 weights (eight a row), r80 scales, r81..112 bytes as floats, r113..116 scales as floats
L0:
(W)     mov (8|M0) r126.0<1>:ud 0x0:ud
(W)     and (1|M0) r126.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r126.2<1>:ud r126.2<0;1,0>:ud 0x0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r126 null:0 0x0 0x021842FD {A@1,$0}
(W)     mov (8|M0) r127.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
        sync.nop null {A@1}
        sync.nop null {$0.dst}
(W)     mov (4|M0) a0.0<1>:ud r2.2<1;1,0>:ud
(W)     shl (1|M0) r3.0<1>:ud r127.1<0;1,0>:ud 3:w
(W)     add (1|M0) r3.0<1>:ud r127.8<0;1,0>:ub r3.0<0;1,0>:ud {I@1}
(W)     shl (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 1:w {I@1}
// Nothing to do past the last row, or when k is no multiple of 256 (a whole scale piece).
(W)     and (1|M0) r3.1<1>:ud r2.0<0;1,0>:ud 255:w
(W)     shr (1|M0) r29.0<1>:ud r2.0<0;1,0>:ud 8:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.1<0;1,0>:ud 0:w {I@2}
(W&f0.0) cmp (1|M0) (gt)f0.0 null<1>:ud r29.0<0;1,0>:ud 0:w {A@1}
(W&f0.0) cmp (1|M0) (lt)f0.0 null<1>:ud r3.0<0;1,0>:ud r2.1<0;1,0>:ud {A@1}
        sync.nop null {A@1}
(W&~f0.0) jmpi Lend
// r30.0: row within the tile (0, 2, 4 or 6). r30.1: first row of the tile.
(W)     and (1|M0) r30.0<1>:ud r3.0<0;1,0>:ud 7:w
(W)     and (1|M0) r30.1<1>:ud r3.0<0;1,0>:ud -8:w
(W)     shl (1|M0) r31.0<1>:ud r3.0<0;1,0>:ud 2:w
(W)     mul (1|M0) r30.2<1>:ud r30.1<0;1,0>:ud r2.0<0;1,0>:uw {I@2}
(W)     shl (1|M0) r30.3<1>:ud r30.0<0;1,0>:ud 7:w
(W)     shl (1|M0) r30.4<1>:ud r30.0<0;1,0>:ud 4:w
(W)     shr (1|M0) r30.5<1>:ud r30.2<0;1,0>:ud 4:w {I@3}
(W)     add (1|M0) r30.6<1>:ud r30.2<0;1,0>:ud r30.3<0;1,0>:ud {I@3}
(W)     add (1|M0) r28.0<1>:ud r30.5<0;1,0>:ud r30.4<0;1,0>:ud {I@2}
(W)     mov (8|M0) r16.0<1>:uw 0x76543210:v
(W)     shl (8|M0) r4.0<1>:ud r16.0<1;1,0>:uw 6:w {I@1}
(W)     add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 512:w {I@1}
(W)     add (16|M0) r6.0<1>:ud r4.0<1;1,0>:ud 16:w {I@1}
(W)     add (16|M0) r8.0<1>:ud r4.0<1;1,0>:ud 32:w
(W)     add (16|M0) r10.0<1>:ud r4.0<1;1,0>:ud 48:w
(W)     shl (8|M0) r12.0<1>:ud r16.0<1;1,0>:uw 4:w
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r30.6<0;1,0>:ud {I@1}
(W)     add (8|M0) r13.0<1>:ud r12.0<1;1,0>:ud 1024:w {I@1}
(W)     add (16|M0) r14.0<1>:ud r12.0<1;1,0>:ud 128:w {I@1}
(W)     mov (8|M0) r20.0<1>:ud 0:ud
(W)     mov (8|M0) r21.0<1>:ud 0:ud
(W)     mov (8|M0) r22.0<1>:ud 0:ud
(W)     mov (8|M0) r23.0<1>:ud 0:ud
        sync.nop null {A@1}
(W)     send.ugm (16|M0) r64 r12 null:0 a0.1 0x24803500 {ExBSO,$0}
(W)     send.ugm (16|M0) r72 r14 null:0 a0.1 0x24803500 {ExBSO,$1}
(W)     send.ugm (1|M0) r80 r28 null:0 a0.2 0x2214C500 {ExBSO,$4}
(W)     send.ugm (16|M0) r32 r4 null:0 a0.0 0x24803500 {ExBSO,$10}
(W)     send.ugm (16|M0) r40 r6 null:0 a0.0 0x24803500 {ExBSO,$11}
(W)     send.ugm (16|M0) r48 r8 null:0 a0.0 0x24803500 {ExBSO,$12}
(W)     send.ugm (16|M0) r56 r10 null:0 a0.0 0x24803500 {ExBSO,$13}
Lstep:
(W)     add (1|M0) r29.0<1>:d r29.0<0;1,0>:d -1:w
(W)     cmp (16|M0) (gt)f0.0 null<1>:d r29.0<0;1,0>:d 0:w {I@1}
        sync.allrd ($4)
(W)     add (1|M0) r28.0<1>:ud r28.0<0;1,0>:ud 128:w
        sync.allwr ($4)
// One scale covers two panels: spread the eight scales of a row over its 16 panels.
(W)     mov (16|M0) r117.0<1>:uw r80.0<1;2,0>:uw
(W)     mov (16|M0) r118.0<1>:uw r80.8<1;2,0>:uw
        sync.nop null {A@1}
(W)     mov (8|M0) r113.0<1>:f r117.0<1;1,0>:hf
(W)     mov (8|M0) r114.0<1>:f r117.8<1;1,0>:hf
(W)     mov (8|M0) r115.0<1>:f r118.0<1;1,0>:hf
(W)     mov (8|M0) r116.0<1>:f r118.8<1;1,0>:hf
(W&f0.0) send.ugm (1|M0) r80 r28 null:0 a0.2 0x2214C500 {ExBSO,A@1,$4}
// Row 0: bytes 3, 2 and 1 of each word need a move to byte 0 before the conversion.
        sync.allwr ($0)
        mov (8|M0) r87.0<4>:ub r64.3<4;1,0>:ub
        mov (8|M0) r88.0<4>:ub r65.3<4;1,0>:ub
        mov (8|M0) r85.0<4>:ub r64.2<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r65.2<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r64.1<4;1,0>:ub
        mov (8|M0) r84.0<4>:ub r65.1<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r66.3<4;1,0>:ub
        mov (8|M0) r96.0<4>:ub r67.3<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r66.2<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r67.2<4;1,0>:ub
        mov (8|M0) r91.0<4>:ub r66.1<4;1,0>:ub
        mov (8|M0) r92.0<4>:ub r67.1<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r68.3<4;1,0>:ub
        mov (8|M0) r104.0<4>:ub r69.3<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r68.2<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r69.2<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r68.1<4;1,0>:ub
        mov (8|M0) r100.0<4>:ub r69.1<4;1,0>:ub
        mov (8|M0) r111.0<4>:ub r70.3<4;1,0>:ub
        mov (8|M0) r112.0<4>:ub r71.3<4;1,0>:ub
        mov (8|M0) r109.0<4>:ub r70.2<4;1,0>:ub
        mov (8|M0) r110.0<4>:ub r71.2<4;1,0>:ub
        mov (8|M0) r107.0<4>:ub r70.1<4;1,0>:ub
        mov (8|M0) r108.0<4>:ub r71.1<4;1,0>:ub
(W)     add (16|M0) r12.0<1>:ud r12.0<1;1,0>:ud 2048:w
        sync.nop null {A@1}
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b
        mov (8|M0) r88.0<1>:f r88.0<4;1,0>:b
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b
        mov (8|M0) r84.0<1>:f r84.0<4;1,0>:b
        mov (8|M0) r81.0<1>:f r64.0<4;1,0>:b
        mov (8|M0) r82.0<1>:f r65.0<4;1,0>:b
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:b
        mov (8|M0) r96.0<1>:f r96.0<4;1,0>:b
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:b
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:b
        mov (8|M0) r91.0<1>:f r91.0<4;1,0>:b
        mov (8|M0) r92.0<1>:f r92.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r66.0<4;1,0>:b
        mov (8|M0) r90.0<1>:f r67.0<4;1,0>:b
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:b
        mov (8|M0) r104.0<1>:f r104.0<4;1,0>:b
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:b
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:b
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:b
        mov (8|M0) r100.0<1>:f r100.0<4;1,0>:b
        mov (8|M0) r97.0<1>:f r68.0<4;1,0>:b
        mov (8|M0) r98.0<1>:f r69.0<4;1,0>:b
        mov (8|M0) r111.0<1>:f r111.0<4;1,0>:b
        mov (8|M0) r112.0<1>:f r112.0<4;1,0>:b
        mov (8|M0) r109.0<1>:f r109.0<4;1,0>:b
        mov (8|M0) r110.0<1>:f r110.0<4;1,0>:b
        mov (8|M0) r107.0<1>:f r107.0<4;1,0>:b
        mov (8|M0) r108.0<1>:f r108.0<4;1,0>:b
        mov (8|M0) r105.0<1>:f r70.0<4;1,0>:b
        mov (8|M0) r106.0<1>:f r71.0<4;1,0>:b
// The bytes are taken: fetch the row's next panels while these are multiplied.
(W&f0.0) send.ugm (16|M0) r64 r12 null:0 a0.1 0x24803500 {ExBSO,A@1,$0}
        sync.allwr ($10,$11,$12,$13)
// Words 1, 0, 2, 3 in that order, high byte first.
        mul (8|M0) acc0.0<1>:f r95.0<1;1,0>:f r46.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r96.0<1;1,0>:f r47.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r44.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r94.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r90.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r88.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r103.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r55.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r101.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r99.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r97.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r111.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r109.0<1;0>:f r60.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r107.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r105.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r57.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f acc0.0<1;0>:f r113.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f acc1.0<1;0>:f r114.0<1>:f
        sync.nop null {A@1}
// Row 1: bytes 3, 2 and 1 of each word need a move to byte 0 before the conversion.
        sync.allwr ($1)
        mov (8|M0) r87.0<4>:ub r72.3<4;1,0>:ub
        mov (8|M0) r88.0<4>:ub r73.3<4;1,0>:ub
        mov (8|M0) r85.0<4>:ub r72.2<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r73.2<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r72.1<4;1,0>:ub
        mov (8|M0) r84.0<4>:ub r73.1<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r74.3<4;1,0>:ub
        mov (8|M0) r96.0<4>:ub r75.3<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r74.2<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r75.2<4;1,0>:ub
        mov (8|M0) r91.0<4>:ub r74.1<4;1,0>:ub
        mov (8|M0) r92.0<4>:ub r75.1<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r76.3<4;1,0>:ub
        mov (8|M0) r104.0<4>:ub r77.3<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r76.2<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r77.2<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r76.1<4;1,0>:ub
        mov (8|M0) r100.0<4>:ub r77.1<4;1,0>:ub
        mov (8|M0) r111.0<4>:ub r78.3<4;1,0>:ub
        mov (8|M0) r112.0<4>:ub r79.3<4;1,0>:ub
        mov (8|M0) r109.0<4>:ub r78.2<4;1,0>:ub
        mov (8|M0) r110.0<4>:ub r79.2<4;1,0>:ub
        mov (8|M0) r107.0<4>:ub r78.1<4;1,0>:ub
        mov (8|M0) r108.0<4>:ub r79.1<4;1,0>:ub
(W)     add (16|M0) r14.0<1>:ud r14.0<1;1,0>:ud 2048:w
        sync.nop null {A@1}
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b
        mov (8|M0) r88.0<1>:f r88.0<4;1,0>:b
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b
        mov (8|M0) r84.0<1>:f r84.0<4;1,0>:b
        mov (8|M0) r81.0<1>:f r72.0<4;1,0>:b
        mov (8|M0) r82.0<1>:f r73.0<4;1,0>:b
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:b
        mov (8|M0) r96.0<1>:f r96.0<4;1,0>:b
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:b
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:b
        mov (8|M0) r91.0<1>:f r91.0<4;1,0>:b
        mov (8|M0) r92.0<1>:f r92.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r74.0<4;1,0>:b
        mov (8|M0) r90.0<1>:f r75.0<4;1,0>:b
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:b
        mov (8|M0) r104.0<1>:f r104.0<4;1,0>:b
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:b
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:b
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:b
        mov (8|M0) r100.0<1>:f r100.0<4;1,0>:b
        mov (8|M0) r97.0<1>:f r76.0<4;1,0>:b
        mov (8|M0) r98.0<1>:f r77.0<4;1,0>:b
        mov (8|M0) r111.0<1>:f r111.0<4;1,0>:b
        mov (8|M0) r112.0<1>:f r112.0<4;1,0>:b
        mov (8|M0) r109.0<1>:f r109.0<4;1,0>:b
        mov (8|M0) r110.0<1>:f r110.0<4;1,0>:b
        mov (8|M0) r107.0<1>:f r107.0<4;1,0>:b
        mov (8|M0) r108.0<1>:f r108.0<4;1,0>:b
        mov (8|M0) r105.0<1>:f r78.0<4;1,0>:b
        mov (8|M0) r106.0<1>:f r79.0<4;1,0>:b
// The bytes are taken: fetch the row's next panels while these are multiplied.
(W&f0.0) send.ugm (16|M0) r72 r14 null:0 a0.1 0x24803500 {ExBSO,A@1,$1}
        sync.allwr ($10,$11,$12,$13)
// Words 1, 0, 2, 3 in that order, high byte first.
        mul (8|M0) acc0.0<1>:f r95.0<1;1,0>:f r46.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r96.0<1;1,0>:f r47.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r44.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r94.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r90.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r88.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r103.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r55.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r101.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r99.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r97.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r111.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r109.0<1;0>:f r60.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r107.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r105.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r57.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f acc0.0<1;0>:f r115.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f acc1.0<1;0>:f r116.0<1>:f
        sync.nop null {A@1}
(W)     add (16|M0) r4.0<1>:ud r4.0<1;1,0>:ud 1024:w
(W)     add (16|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1024:w
(W)     add (16|M0) r8.0<1>:ud r8.0<1;1,0>:ud 1024:w
(W)     add (16|M0) r10.0<1>:ud r10.0<1;1,0>:ud 1024:w
        sync.nop null {A@1}
(W&~f0.0) jmpi Lsum
(W)     send.ugm (16|M0) r32 r4 null:0 a0.0 0x24803500 {ExBSO,$10}
(W)     send.ugm (16|M0) r40 r6 null:0 a0.0 0x24803500 {ExBSO,$11}
(W)     send.ugm (16|M0) r48 r8 null:0 a0.0 0x24803500 {ExBSO,$12}
(W)     send.ugm (16|M0) r56 r10 null:0 a0.0 0x24803500 {ExBSO,$13}
        sync.allrd ($0,$1,$4,$10,$11,$12,$13)
(W)     jmpi Lstep
// Add the lanes in pairs: ((0+1)+(2+3))+((4+5)+(6+7)) of each half, then the two halves.
Lsum:
(W)     add (1|M0) r81.0<1>:f r20.0<0;1,0>:f r20.1<0;1,0>:f
(W)     add (1|M0) r81.1<1>:f r20.2<0;1,0>:f r20.3<0;1,0>:f
(W)     add (1|M0) r81.2<1>:f r20.4<0;1,0>:f r20.5<0;1,0>:f
(W)     add (1|M0) r81.3<1>:f r20.6<0;1,0>:f r20.7<0;1,0>:f
(W)     add (1|M0) r82.0<1>:f r21.0<0;1,0>:f r21.1<0;1,0>:f
(W)     add (1|M0) r82.1<1>:f r21.2<0;1,0>:f r21.3<0;1,0>:f
(W)     add (1|M0) r82.2<1>:f r21.4<0;1,0>:f r21.5<0;1,0>:f
(W)     add (1|M0) r82.3<1>:f r21.6<0;1,0>:f r21.7<0;1,0>:f
(W)     add (1|M0) r81.4<1>:f r81.0<0;1,0>:f r81.1<0;1,0>:f {F@7}
(W)     add (1|M0) r81.5<1>:f r81.2<0;1,0>:f r81.3<0;1,0>:f {F@6}
(W)     add (1|M0) r82.4<1>:f r82.0<0;1,0>:f r82.1<0;1,0>:f {F@5}
(W)     add (1|M0) r82.5<1>:f r82.2<0;1,0>:f r82.3<0;1,0>:f {F@4}
(W)     add (1|M0) r81.6<1>:f r81.4<0;1,0>:f r81.5<0;1,0>:f {F@3}
(W)     add (1|M0) r82.6<1>:f r82.4<0;1,0>:f r82.5<0;1,0>:f {F@2}
(W)     add (1|M0) r30.0<1>:f r81.6<0;1,0>:f r82.6<0;1,0>:f {F@1}
(W)     add (1|M0) r81.0<1>:f r22.0<0;1,0>:f r22.1<0;1,0>:f
(W)     add (1|M0) r81.1<1>:f r22.2<0;1,0>:f r22.3<0;1,0>:f
(W)     add (1|M0) r81.2<1>:f r22.4<0;1,0>:f r22.5<0;1,0>:f
(W)     add (1|M0) r81.3<1>:f r22.6<0;1,0>:f r22.7<0;1,0>:f
(W)     add (1|M0) r82.0<1>:f r23.0<0;1,0>:f r23.1<0;1,0>:f
(W)     add (1|M0) r82.1<1>:f r23.2<0;1,0>:f r23.3<0;1,0>:f
(W)     add (1|M0) r82.2<1>:f r23.4<0;1,0>:f r23.5<0;1,0>:f
(W)     add (1|M0) r82.3<1>:f r23.6<0;1,0>:f r23.7<0;1,0>:f
(W)     add (1|M0) r81.4<1>:f r81.0<0;1,0>:f r81.1<0;1,0>:f {F@7}
(W)     add (1|M0) r81.5<1>:f r81.2<0;1,0>:f r81.3<0;1,0>:f {F@6}
(W)     add (1|M0) r82.4<1>:f r82.0<0;1,0>:f r82.1<0;1,0>:f {F@5}
(W)     add (1|M0) r82.5<1>:f r82.2<0;1,0>:f r82.3<0;1,0>:f {F@4}
(W)     add (1|M0) r81.6<1>:f r81.4<0;1,0>:f r81.5<0;1,0>:f {F@3}
(W)     add (1|M0) r82.6<1>:f r82.4<0;1,0>:f r82.5<0;1,0>:f {F@2}
(W)     add (1|M0) r30.1<1>:f r81.6<0;1,0>:f r82.6<0;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r31 r30:1 a0.3 0x22009504 {ExBSO,A@1,$0}
Lend:
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
