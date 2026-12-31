// shared_down_verify: the shared expert's down projection (k = 512, n = 2048) when drafts are checked, with the bits of
// dense_proj_q8_m8 (studio/dense_proj_q8_m8/README.md). That kernel stays faster on wider inputs.
// Q8_0 projection of m = 1..8 tokens. Native SIMD8, four output rows per subgroup, eight subgroups in a group of 64: 32 rows.
// Weights: tiles of eight rows, 128-byte pieces taking turns by row. Scales: 16-byte pieces the same way.
// A step takes 256 inputs as two pieces of 8 panels of 16. Lane l sums panels l and l+8 separately, the bits of the 16-lane sum.
// The four rows share each load of x, and their dots run side by side in acc0..3, so no mad waits for the one before it.
// r2.0 k, r2.1 n, r2.2 m; a0.0..3 are x, words, scales and y.
// r4.0 steps left, r4.1 bytes from one token to the next, r4.2 the same in y, r5 y address, r24 scale address
// r8..11 weight addresses, r12..15 x addresses of token 0, r16..19 and r20..23 those of even and odd tokens
// r26..27 scales, r28..31 scales by panel, r32..47 and r48..63 x of even and odd tokens, r64..79 weights
// r80..143 weights as floats: element e of row i in r80 + 16i + (e ^ 8), which never collides with its x
// r228..235 scales as floats: row i, piece h in r228 + 2i + h. r160..223 sums: token t in r160 + 8t + 2i + h
// The scales start 4 past a multiple of 8: a sum of row i is in bank 4t + i and its scale in bank 4k + 2 + i.
L0:
(W)     mov (8|M0) r126.0<1>:ud 0x0:ud
(W)     and (1|M0) r126.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r126.2<1>:ud r126.2<0;1,0>:ud 0x0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r126 null:0 0x0 0x021842FD {A@1,$0}
(W)     mov (8|M0) r255.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
        sync.nop null {A@1}
        sync.nop null {$0.dst}
(W)     mov (4|M0) a0.0<1>:ud r2.3<1;1,0>:ud
(W)     shl (1|M0) r3.0<1>:ud r255.1<0;1,0>:ud 3:w
(W)     add (1|M0) r3.0<1>:ud r255.8<0;1,0>:ub r3.0<0;1,0>:ud {I@1}
(W)     shl (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 2:w {I@1}
// Nothing to do without tokens, past the last row, or when k is no multiple of 256 (a whole scale piece).
(W)     and (1|M0) r3.1<1>:ud r2.0<0;1,0>:ud 255:w
(W)     shr (1|M0) r4.0<1>:ud r2.0<0;1,0>:ud 8:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.1<0;1,0>:ud 0:w {I@2}
(W&f0.0) cmp (1|M0) (gt)f0.0 null<1>:ud r4.0<0;1,0>:ud 0:w {A@1}
(W&f0.0) cmp (1|M0) (gt)f0.0 null<1>:ud r2.2<0;1,0>:ud 0:w {A@1}
(W&f0.0) cmp (1|M0) (lt)f0.0 null<1>:ud r3.0<0;1,0>:ud r2.1<0;1,0>:ud {A@1}
        sync.nop null {A@1}
(W&~f0.0) jmpi Lend
// r6.0 row within the tile (0 or 4), r6.2 byte where the tile starts.
(W)     and (1|M0) r6.0<1>:ud r3.0<0;1,0>:ud 7:w
(W)     and (1|M0) r6.1<1>:ud r3.0<0;1,0>:ud -8:w
(W)     shl (1|M0) r5.0<1>:ud r3.0<0;1,0>:ud 2:w
(W)     shl (1|M0) r4.1<1>:ud r2.0<0;1,0>:ud 2:w
(W)     shl (1|M0) r4.2<1>:ud r2.1<0;1,0>:ud 2:w
(W)     mul (1|M0) r6.2<1>:ud r6.1<0;1,0>:ud r2.0<0;1,0>:uw {I@4}
(W)     shl (1|M0) r6.3<1>:ud r6.0<0;1,0>:ud 7:w
(W)     shl (1|M0) r6.4<1>:ud r6.0<0;1,0>:ud 4:w
(W)     shr (1|M0) r6.5<1>:ud r6.2<0;1,0>:ud 4:w {A@1}
(W)     add (1|M0) r6.6<1>:ud r6.2<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W)     add (1|M0) r24.0<1>:ud r6.5<0;1,0>:ud r6.4<0;1,0>:ud {A@1}
// Panel l of a row is 16 bytes of weights and 64 of x. Lanes 8..15 of a weight message are the next row, of an x message elements 4..7.
(W)     mov (8|M0) r7.0<1>:uw 0x76543210:v
(W)     shl (8|M0) r8.0<1>:ud r7.0<1;1,0>:uw 4:w {I@1}
(W)     add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud r6.6<0;1,0>:ud {A@1}
(W)     add (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud 128:w {I@1}
(W)     add (16|M0) r10.0<1>:ud r8.0<1;1,0>:ud 256:w {I@1}
(W)     shl (8|M0) r12.0<1>:ud r7.0<1;1,0>:uw 6:w
(W)     add (8|M0) r13.0<1>:ud r12.0<1;1,0>:ud 16:w {I@1}
(W)     add (16|M0) r14.0<1>:ud r12.0<1;1,0>:ud 32:w {I@1}
(W)     mov (16|M0) r160.0<1>:ud 0:ud
(W)     mov (16|M0) r162.0<1>:ud 0:ud
(W)     mov (16|M0) r164.0<1>:ud 0:ud
(W)     mov (16|M0) r166.0<1>:ud 0:ud
(W)     mov (16|M0) r168.0<1>:ud 0:ud
(W)     mov (16|M0) r170.0<1>:ud 0:ud
(W)     mov (16|M0) r172.0<1>:ud 0:ud
(W)     mov (16|M0) r174.0<1>:ud 0:ud
(W)     mov (16|M0) r176.0<1>:ud 0:ud
(W)     mov (16|M0) r178.0<1>:ud 0:ud
(W)     mov (16|M0) r180.0<1>:ud 0:ud
(W)     mov (16|M0) r182.0<1>:ud 0:ud
(W)     mov (16|M0) r184.0<1>:ud 0:ud
(W)     mov (16|M0) r186.0<1>:ud 0:ud
(W)     mov (16|M0) r188.0<1>:ud 0:ud
(W)     mov (16|M0) r190.0<1>:ud 0:ud
(W)     mov (16|M0) r192.0<1>:ud 0:ud
(W)     mov (16|M0) r194.0<1>:ud 0:ud
(W)     mov (16|M0) r196.0<1>:ud 0:ud
(W)     mov (16|M0) r198.0<1>:ud 0:ud
(W)     mov (16|M0) r200.0<1>:ud 0:ud
(W)     mov (16|M0) r202.0<1>:ud 0:ud
(W)     mov (16|M0) r204.0<1>:ud 0:ud
(W)     mov (16|M0) r206.0<1>:ud 0:ud
(W)     mov (16|M0) r208.0<1>:ud 0:ud
(W)     mov (16|M0) r210.0<1>:ud 0:ud
(W)     mov (16|M0) r212.0<1>:ud 0:ud
(W)     mov (16|M0) r214.0<1>:ud 0:ud
(W)     mov (16|M0) r216.0<1>:ud 0:ud
(W)     mov (16|M0) r218.0<1>:ud 0:ud
(W)     mov (16|M0) r220.0<1>:ud 0:ud
(W)     mov (16|M0) r222.0<1>:ud 0:ud
        sync.nop null {A@1}
(W)     send.ugm (16|M0) r64 r8 null:0 a0.1 0x24803500 {ExBSO,$0}
(W)     send.ugm (16|M0) r72 r10 null:0 a0.1 0x24803500 {ExBSO,$1}
(W)     send.ugm (1|M0) r26 r24 null:0 a0.2 0x2224D500 {ExBSO,$4}
Lstep:
(W)     add (1|M0) r4.0<1>:d r4.0<0;1,0>:d -1:w
(W)     cmp (16|M0) (gt)f0.0 null<1>:d r4.0<0;1,0>:d 0:w {I@1}
        sync.allwr ($4)
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 128:w
// One scale covers two panels: spread the eight scales of a row over its 16 panels.
(W)     mov (16|M0) r28.0<1>:uw r26.0<1;2,0>:uw
(W)     mov (16|M0) r29.0<1>:uw r26.8<1;2,0>:uw
(W)     mov (16|M0) r30.0<1>:uw r27.0<1;2,0>:uw
(W)     mov (16|M0) r31.0<1>:uw r27.8<1;2,0>:uw
(W)     mov (8|M0) r228.0<1>:f r28.0<1;1,0>:hf {I@4}
(W)     mov (8|M0) r229.0<1>:f r28.8<1;1,0>:hf
(W)     mov (8|M0) r230.0<1>:f r29.0<1;1,0>:hf {I@3}
(W)     mov (8|M0) r231.0<1>:f r29.8<1;1,0>:hf
(W)     mov (8|M0) r232.0<1>:f r30.0<1;1,0>:hf {I@2}
(W)     mov (8|M0) r233.0<1>:f r30.8<1;1,0>:hf
(W)     mov (8|M0) r234.0<1>:f r31.0<1;1,0>:hf {I@1}
(W)     mov (8|M0) r235.0<1>:f r31.8<1;1,0>:hf
(W&f0.0) send.ugm (1|M0) r26 r24 null:0 a0.2 0x2224D500 {ExBSO,A@1,$4}
// Piece 0.
// Token 0 loads while the weights are unpacked.
        sync.allrd ($8,$9,$10,$11)
(W)     mov (16|M0) r16.0<1>:ud r12.0<1;1,0>:ud
(W)     mov (16|M0) r18.0<1>:ud r14.0<1;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (16|M0) r32 r16 null:0 a0.0 0x24803500 {ExBSO,$8}
(W)     send.ugm (16|M0) r40 r18 null:0 a0.0 0x24803500 {ExBSO,$9}
(W)     add (16|M0) r12.0<1>:ud r12.0<1;1,0>:ud 512:w
(W)     add (16|M0) r14.0<1>:ud r14.0<1;1,0>:ud 512:w
        sync.allwr ($0)
        mov (8|M0) r91.0<4>:ub r64.3<4;1,0>:ub
        mov (8|M0) r90.0<4>:ub r64.2<4;1,0>:ub
        mov (8|M0) r89.0<4>:ub r64.1<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r66.3<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r66.2<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r66.1<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r68.3<4;1,0>:ub
        mov (8|M0) r82.0<4>:ub r68.2<4;1,0>:ub
        mov (8|M0) r81.0<4>:ub r68.1<4;1,0>:ub
        mov (8|M0) r87.0<4>:ub r70.3<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r70.2<4;1,0>:ub
        mov (8|M0) r85.0<4>:ub r70.1<4;1,0>:ub
        mov (8|M0) r88.0<1>:f r64.0<4;1,0>:b
        mov (8|M0) r91.0<1>:f r91.0<4;1,0>:b {I@7}
        mov (8|M0) r90.0<1>:f r90.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r89.0<4;1,0>:b
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:b
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:b
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:b
        mov (8|M0) r92.0<1>:f r66.0<4;1,0>:b
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b {I@6}
        mov (8|M0) r82.0<1>:f r82.0<4;1,0>:b {I@5}
        mov (8|M0) r81.0<1>:f r81.0<4;1,0>:b {I@4}
        mov (8|M0) r80.0<1>:f r68.0<4;1,0>:b
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b {I@3}
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b {I@2}
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b {I@1}
        mov (8|M0) r84.0<1>:f r70.0<4;1,0>:b
        mov (8|M0) r107.0<4>:ub r65.3<4;1,0>:ub
        mov (8|M0) r106.0<4>:ub r65.2<4;1,0>:ub
        mov (8|M0) r105.0<4>:ub r65.1<4;1,0>:ub
        mov (8|M0) r111.0<4>:ub r67.3<4;1,0>:ub
        mov (8|M0) r110.0<4>:ub r67.2<4;1,0>:ub
        mov (8|M0) r109.0<4>:ub r67.1<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r69.3<4;1,0>:ub
        mov (8|M0) r98.0<4>:ub r69.2<4;1,0>:ub
        mov (8|M0) r97.0<4>:ub r69.1<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r71.3<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r71.2<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r71.1<4;1,0>:ub
        mov (8|M0) r104.0<1>:f r65.0<4;1,0>:b
        mov (8|M0) r107.0<1>:f r107.0<4;1,0>:b {I@7}
        mov (8|M0) r106.0<1>:f r106.0<4;1,0>:b
        mov (8|M0) r105.0<1>:f r105.0<4;1,0>:b
        mov (8|M0) r111.0<1>:f r111.0<4;1,0>:b
        mov (8|M0) r110.0<1>:f r110.0<4;1,0>:b
        mov (8|M0) r109.0<1>:f r109.0<4;1,0>:b
        mov (8|M0) r108.0<1>:f r67.0<4;1,0>:b
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:b {I@6}
        mov (8|M0) r98.0<1>:f r98.0<4;1,0>:b {I@5}
        mov (8|M0) r97.0<1>:f r97.0<4;1,0>:b {I@4}
        mov (8|M0) r96.0<1>:f r69.0<4;1,0>:b
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:b {I@3}
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:b {I@2}
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:b {I@1}
        mov (8|M0) r100.0<1>:f r71.0<4;1,0>:b
        sync.allwr ($1)
        mov (8|M0) r123.0<4>:ub r72.3<4;1,0>:ub
        mov (8|M0) r122.0<4>:ub r72.2<4;1,0>:ub
        mov (8|M0) r121.0<4>:ub r72.1<4;1,0>:ub
        mov (8|M0) r127.0<4>:ub r74.3<4;1,0>:ub
        mov (8|M0) r126.0<4>:ub r74.2<4;1,0>:ub
        mov (8|M0) r125.0<4>:ub r74.1<4;1,0>:ub
        mov (8|M0) r115.0<4>:ub r76.3<4;1,0>:ub
        mov (8|M0) r114.0<4>:ub r76.2<4;1,0>:ub
        mov (8|M0) r113.0<4>:ub r76.1<4;1,0>:ub
        mov (8|M0) r119.0<4>:ub r78.3<4;1,0>:ub
        mov (8|M0) r118.0<4>:ub r78.2<4;1,0>:ub
        mov (8|M0) r117.0<4>:ub r78.1<4;1,0>:ub
        mov (8|M0) r120.0<1>:f r72.0<4;1,0>:b
        mov (8|M0) r123.0<1>:f r123.0<4;1,0>:b {I@7}
        mov (8|M0) r122.0<1>:f r122.0<4;1,0>:b
        mov (8|M0) r121.0<1>:f r121.0<4;1,0>:b
        mov (8|M0) r127.0<1>:f r127.0<4;1,0>:b
        mov (8|M0) r126.0<1>:f r126.0<4;1,0>:b
        mov (8|M0) r125.0<1>:f r125.0<4;1,0>:b
        mov (8|M0) r124.0<1>:f r74.0<4;1,0>:b
        mov (8|M0) r115.0<1>:f r115.0<4;1,0>:b {I@6}
        mov (8|M0) r114.0<1>:f r114.0<4;1,0>:b {I@5}
        mov (8|M0) r113.0<1>:f r113.0<4;1,0>:b {I@4}
        mov (8|M0) r112.0<1>:f r76.0<4;1,0>:b
        mov (8|M0) r119.0<1>:f r119.0<4;1,0>:b {I@3}
        mov (8|M0) r118.0<1>:f r118.0<4;1,0>:b {I@2}
        mov (8|M0) r117.0<1>:f r117.0<4;1,0>:b {I@1}
        mov (8|M0) r116.0<1>:f r78.0<4;1,0>:b
        mov (8|M0) r139.0<4>:ub r73.3<4;1,0>:ub
        mov (8|M0) r138.0<4>:ub r73.2<4;1,0>:ub
        mov (8|M0) r137.0<4>:ub r73.1<4;1,0>:ub
        mov (8|M0) r143.0<4>:ub r75.3<4;1,0>:ub
        mov (8|M0) r142.0<4>:ub r75.2<4;1,0>:ub
        mov (8|M0) r141.0<4>:ub r75.1<4;1,0>:ub
        mov (8|M0) r131.0<4>:ub r77.3<4;1,0>:ub
        mov (8|M0) r130.0<4>:ub r77.2<4;1,0>:ub
        mov (8|M0) r129.0<4>:ub r77.1<4;1,0>:ub
        mov (8|M0) r135.0<4>:ub r79.3<4;1,0>:ub
        mov (8|M0) r134.0<4>:ub r79.2<4;1,0>:ub
        mov (8|M0) r133.0<4>:ub r79.1<4;1,0>:ub
        mov (8|M0) r136.0<1>:f r73.0<4;1,0>:b
        mov (8|M0) r139.0<1>:f r139.0<4;1,0>:b {I@7}
        mov (8|M0) r138.0<1>:f r138.0<4;1,0>:b
        mov (8|M0) r137.0<1>:f r137.0<4;1,0>:b
        mov (8|M0) r143.0<1>:f r143.0<4;1,0>:b
        mov (8|M0) r142.0<1>:f r142.0<4;1,0>:b
        mov (8|M0) r141.0<1>:f r141.0<4;1,0>:b
        mov (8|M0) r140.0<1>:f r75.0<4;1,0>:b
        mov (8|M0) r131.0<1>:f r131.0<4;1,0>:b {I@6}
        mov (8|M0) r130.0<1>:f r130.0<4;1,0>:b {I@5}
        mov (8|M0) r129.0<1>:f r129.0<4;1,0>:b {I@4}
        mov (8|M0) r128.0<1>:f r77.0<4;1,0>:b
        mov (8|M0) r135.0<1>:f r135.0<4;1,0>:b {I@3}
        mov (8|M0) r134.0<1>:f r134.0<4;1,0>:b {I@2}
        mov (8|M0) r133.0<1>:f r133.0<4;1,0>:b {I@1}
        mov (8|M0) r132.0<1>:f r79.0<4;1,0>:b
// The bytes are taken: fetch the next pieces while these are multiplied.
(W)     add (16|M0) r8.0<1>:ud r8.0<1;1,0>:ud 1024:w
(W)     add (16|M0) r10.0<1>:ud r10.0<1;1,0>:ud 1024:w
        sync.nop null {A@1}
(W)     send.ugm (16|M0) r64 r8 null:0 a0.1 0x24803500 {ExBSO,$0}
(W)     send.ugm (16|M0) r72 r10 null:0 a0.1 0x24803500 {ExBSO,$1}
// Token 0.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 1:w
        sync.allrd ($10,$11)
(W)     add (16|M0) r20.0<1>:ud r16.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r22.0<1>:ud r18.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r48 r20 null:0 a0.0 0x24803500 {ExBSO,$10}
(W&f1.0) send.ugm (16|M0) r56 r22 null:0 a0.0 0x24803500 {ExBSO,$11}
        sync.allwr ($8,$9)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r39.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r37.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r37.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r37.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r35.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r35.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r35.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r35.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r33.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r33.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r33.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r38.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r38.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r36.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r36.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r34.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r34.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r34.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r32.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r32.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r32.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r46.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r46.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r46.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r44.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r44.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r44.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r42.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r42.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r42.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r40.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r40.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r40.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r47.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r47.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r47.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r47.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r45.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r45.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r43.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r43.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r43.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r43.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r41.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r41.0<1;0>:f r132.0<1>:f
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f acc0.0<1;0>:f r228.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f acc1.0<1;0>:f r230.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f acc2.0<1;0>:f r232.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f acc3.0<1;0>:f r234.0<1>:f
(W&~f1.0) jmpi Lpiece0
// Token 1.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 2:w
        sync.allrd ($8,$9)
(W)     add (16|M0) r16.0<1>:ud r20.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r18.0<1>:ud r22.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r32 r16 null:0 a0.0 0x24803500 {ExBSO,$8}
(W&f1.0) send.ugm (16|M0) r40 r18 null:0 a0.0 0x24803500 {ExBSO,$9}
        sync.allwr ($10,$11)
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r53.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r53.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r53.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r53.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r51.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r51.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r51.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r51.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r49.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r49.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r49.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r49.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r54.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r54.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r54.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r52.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r52.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r52.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r50.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r50.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r50.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r48.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r48.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r48.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r62.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r62.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r62.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r60.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r60.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r58.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r58.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r56.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r56.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r63.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r63.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r63.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r63.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r61.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r61.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r61.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r59.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r59.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r59.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r59.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r57.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r57.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r57.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.0<1;0>:f r132.0<1>:f
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f acc0.0<1;0>:f r228.0<1>:f
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f acc1.0<1;0>:f r230.0<1>:f
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f acc2.0<1;0>:f r232.0<1>:f
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f acc3.0<1;0>:f r234.0<1>:f
(W&~f1.0) jmpi Lpiece0
// Token 2.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 3:w
        sync.allrd ($10,$11)
(W)     add (16|M0) r20.0<1>:ud r16.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r22.0<1>:ud r18.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r48 r20 null:0 a0.0 0x24803500 {ExBSO,$10}
(W&f1.0) send.ugm (16|M0) r56 r22 null:0 a0.0 0x24803500 {ExBSO,$11}
        sync.allwr ($8,$9)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r39.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r37.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r37.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r37.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r35.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r35.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r35.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r35.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r33.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r33.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r33.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r38.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r38.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r36.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r36.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r34.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r34.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r34.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r32.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r32.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r32.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r46.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r46.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r46.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r44.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r44.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r44.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r42.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r42.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r42.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r40.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r40.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r40.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r47.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r47.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r47.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r47.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r45.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r45.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r43.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r43.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r43.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r43.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r41.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r41.0<1;0>:f r132.0<1>:f
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f acc0.0<1;0>:f r228.0<1>:f
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f acc1.0<1;0>:f r230.0<1>:f
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f acc2.0<1;0>:f r232.0<1>:f
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f acc3.0<1;0>:f r234.0<1>:f
(W&~f1.0) jmpi Lpiece0
// Token 3.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 4:w
        sync.allrd ($8,$9)
(W)     add (16|M0) r16.0<1>:ud r20.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r18.0<1>:ud r22.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r32 r16 null:0 a0.0 0x24803500 {ExBSO,$8}
(W&f1.0) send.ugm (16|M0) r40 r18 null:0 a0.0 0x24803500 {ExBSO,$9}
        sync.allwr ($10,$11)
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r53.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r53.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r53.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r53.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r51.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r51.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r51.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r51.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r49.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r49.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r49.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r49.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r54.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r54.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r54.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r52.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r52.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r52.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r50.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r50.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r50.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r48.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r48.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r48.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r62.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r62.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r62.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r60.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r60.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r58.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r58.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r56.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r56.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r63.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r63.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r63.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r63.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r61.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r61.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r61.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r59.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r59.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r59.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r59.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r57.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r57.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r57.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.0<1;0>:f r132.0<1>:f
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f acc0.0<1;0>:f r228.0<1>:f
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f acc1.0<1;0>:f r230.0<1>:f
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f acc2.0<1;0>:f r232.0<1>:f
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f acc3.0<1;0>:f r234.0<1>:f
(W&~f1.0) jmpi Lpiece0
// Token 4.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 5:w
        sync.allrd ($10,$11)
(W)     add (16|M0) r20.0<1>:ud r16.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r22.0<1>:ud r18.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r48 r20 null:0 a0.0 0x24803500 {ExBSO,$10}
(W&f1.0) send.ugm (16|M0) r56 r22 null:0 a0.0 0x24803500 {ExBSO,$11}
        sync.allwr ($8,$9)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r39.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r37.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r37.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r37.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r35.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r35.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r35.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r35.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r33.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r33.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r33.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r38.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r38.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r36.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r36.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r34.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r34.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r34.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r32.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r32.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r32.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r46.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r46.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r46.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r44.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r44.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r44.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r42.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r42.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r42.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r40.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r40.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r40.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r47.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r47.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r47.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r47.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r45.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r45.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r43.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r43.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r43.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r43.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r41.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r41.0<1;0>:f r132.0<1>:f
        mad (8|M0) r192.0<1>:f r192.0<1;0>:f acc0.0<1;0>:f r228.0<1>:f
        mad (8|M0) r194.0<1>:f r194.0<1;0>:f acc1.0<1;0>:f r230.0<1>:f
        mad (8|M0) r196.0<1>:f r196.0<1;0>:f acc2.0<1;0>:f r232.0<1>:f
        mad (8|M0) r198.0<1>:f r198.0<1;0>:f acc3.0<1;0>:f r234.0<1>:f
(W&~f1.0) jmpi Lpiece0
// Token 5.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 6:w
        sync.allrd ($8,$9)
(W)     add (16|M0) r16.0<1>:ud r20.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r18.0<1>:ud r22.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r32 r16 null:0 a0.0 0x24803500 {ExBSO,$8}
(W&f1.0) send.ugm (16|M0) r40 r18 null:0 a0.0 0x24803500 {ExBSO,$9}
        sync.allwr ($10,$11)
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r53.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r53.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r53.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r53.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r51.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r51.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r51.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r51.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r49.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r49.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r49.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r49.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r54.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r54.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r54.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r52.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r52.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r52.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r50.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r50.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r50.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r48.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r48.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r48.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r62.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r62.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r62.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r60.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r60.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r58.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r58.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r56.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r56.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r63.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r63.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r63.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r63.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r61.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r61.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r61.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r59.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r59.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r59.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r59.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r57.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r57.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r57.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.0<1;0>:f r132.0<1>:f
        mad (8|M0) r200.0<1>:f r200.0<1;0>:f acc0.0<1;0>:f r228.0<1>:f
        mad (8|M0) r202.0<1>:f r202.0<1;0>:f acc1.0<1;0>:f r230.0<1>:f
        mad (8|M0) r204.0<1>:f r204.0<1;0>:f acc2.0<1;0>:f r232.0<1>:f
        mad (8|M0) r206.0<1>:f r206.0<1;0>:f acc3.0<1;0>:f r234.0<1>:f
(W&~f1.0) jmpi Lpiece0
// Token 6.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 7:w
        sync.allrd ($10,$11)
(W)     add (16|M0) r20.0<1>:ud r16.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r22.0<1>:ud r18.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r48 r20 null:0 a0.0 0x24803500 {ExBSO,$10}
(W&f1.0) send.ugm (16|M0) r56 r22 null:0 a0.0 0x24803500 {ExBSO,$11}
        sync.allwr ($8,$9)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r39.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r37.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r37.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r37.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r35.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r35.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r35.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r35.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r33.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r33.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r33.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r38.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r38.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r36.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r36.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r34.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r34.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r34.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r32.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r32.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r32.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r46.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r46.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r46.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r44.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r44.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r44.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r42.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r42.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r42.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r40.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r40.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r40.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r47.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r47.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r47.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r47.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r45.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r45.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r43.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r43.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r43.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r43.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r41.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r41.0<1;0>:f r132.0<1>:f
        mad (8|M0) r208.0<1>:f r208.0<1;0>:f acc0.0<1;0>:f r228.0<1>:f
        mad (8|M0) r210.0<1>:f r210.0<1;0>:f acc1.0<1;0>:f r230.0<1>:f
        mad (8|M0) r212.0<1>:f r212.0<1;0>:f acc2.0<1;0>:f r232.0<1>:f
        mad (8|M0) r214.0<1>:f r214.0<1;0>:f acc3.0<1;0>:f r234.0<1>:f
(W&~f1.0) jmpi Lpiece0
// Token 7.
        sync.allwr ($10,$11)
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r53.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r53.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r53.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r53.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r51.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r51.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r51.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r51.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r49.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r49.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r49.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r49.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r54.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r54.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r54.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r52.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r52.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r52.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r50.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r50.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r50.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r48.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r48.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r48.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r62.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r62.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r62.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r60.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r60.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r58.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r58.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r56.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r56.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r63.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r63.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r63.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r63.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r61.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r61.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r61.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r59.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r59.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r59.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r59.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r57.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r57.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r57.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.0<1;0>:f r132.0<1>:f
        mad (8|M0) r216.0<1>:f r216.0<1;0>:f acc0.0<1;0>:f r228.0<1>:f
        mad (8|M0) r218.0<1>:f r218.0<1;0>:f acc1.0<1;0>:f r230.0<1>:f
        mad (8|M0) r220.0<1>:f r220.0<1;0>:f acc2.0<1;0>:f r232.0<1>:f
        mad (8|M0) r222.0<1>:f r222.0<1;0>:f acc3.0<1;0>:f r234.0<1>:f
Lpiece0:
        sync.nop null {A@1}
// Piece 1.
// Token 0 loads while the weights are unpacked.
        sync.allrd ($8,$9,$10,$11)
(W)     mov (16|M0) r16.0<1>:ud r12.0<1;1,0>:ud
(W)     mov (16|M0) r18.0<1>:ud r14.0<1;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (16|M0) r32 r16 null:0 a0.0 0x24803500 {ExBSO,$8}
(W)     send.ugm (16|M0) r40 r18 null:0 a0.0 0x24803500 {ExBSO,$9}
(W)     add (16|M0) r12.0<1>:ud r12.0<1;1,0>:ud 512:w
(W)     add (16|M0) r14.0<1>:ud r14.0<1;1,0>:ud 512:w
        sync.allwr ($0)
        mov (8|M0) r91.0<4>:ub r64.3<4;1,0>:ub
        mov (8|M0) r90.0<4>:ub r64.2<4;1,0>:ub
        mov (8|M0) r89.0<4>:ub r64.1<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r66.3<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r66.2<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r66.1<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r68.3<4;1,0>:ub
        mov (8|M0) r82.0<4>:ub r68.2<4;1,0>:ub
        mov (8|M0) r81.0<4>:ub r68.1<4;1,0>:ub
        mov (8|M0) r87.0<4>:ub r70.3<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r70.2<4;1,0>:ub
        mov (8|M0) r85.0<4>:ub r70.1<4;1,0>:ub
        mov (8|M0) r88.0<1>:f r64.0<4;1,0>:b
        mov (8|M0) r91.0<1>:f r91.0<4;1,0>:b {I@7}
        mov (8|M0) r90.0<1>:f r90.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r89.0<4;1,0>:b
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:b
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:b
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:b
        mov (8|M0) r92.0<1>:f r66.0<4;1,0>:b
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b {I@6}
        mov (8|M0) r82.0<1>:f r82.0<4;1,0>:b {I@5}
        mov (8|M0) r81.0<1>:f r81.0<4;1,0>:b {I@4}
        mov (8|M0) r80.0<1>:f r68.0<4;1,0>:b
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b {I@3}
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b {I@2}
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b {I@1}
        mov (8|M0) r84.0<1>:f r70.0<4;1,0>:b
        mov (8|M0) r107.0<4>:ub r65.3<4;1,0>:ub
        mov (8|M0) r106.0<4>:ub r65.2<4;1,0>:ub
        mov (8|M0) r105.0<4>:ub r65.1<4;1,0>:ub
        mov (8|M0) r111.0<4>:ub r67.3<4;1,0>:ub
        mov (8|M0) r110.0<4>:ub r67.2<4;1,0>:ub
        mov (8|M0) r109.0<4>:ub r67.1<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r69.3<4;1,0>:ub
        mov (8|M0) r98.0<4>:ub r69.2<4;1,0>:ub
        mov (8|M0) r97.0<4>:ub r69.1<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r71.3<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r71.2<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r71.1<4;1,0>:ub
        mov (8|M0) r104.0<1>:f r65.0<4;1,0>:b
        mov (8|M0) r107.0<1>:f r107.0<4;1,0>:b {I@7}
        mov (8|M0) r106.0<1>:f r106.0<4;1,0>:b
        mov (8|M0) r105.0<1>:f r105.0<4;1,0>:b
        mov (8|M0) r111.0<1>:f r111.0<4;1,0>:b
        mov (8|M0) r110.0<1>:f r110.0<4;1,0>:b
        mov (8|M0) r109.0<1>:f r109.0<4;1,0>:b
        mov (8|M0) r108.0<1>:f r67.0<4;1,0>:b
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:b {I@6}
        mov (8|M0) r98.0<1>:f r98.0<4;1,0>:b {I@5}
        mov (8|M0) r97.0<1>:f r97.0<4;1,0>:b {I@4}
        mov (8|M0) r96.0<1>:f r69.0<4;1,0>:b
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:b {I@3}
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:b {I@2}
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:b {I@1}
        mov (8|M0) r100.0<1>:f r71.0<4;1,0>:b
        sync.allwr ($1)
        mov (8|M0) r123.0<4>:ub r72.3<4;1,0>:ub
        mov (8|M0) r122.0<4>:ub r72.2<4;1,0>:ub
        mov (8|M0) r121.0<4>:ub r72.1<4;1,0>:ub
        mov (8|M0) r127.0<4>:ub r74.3<4;1,0>:ub
        mov (8|M0) r126.0<4>:ub r74.2<4;1,0>:ub
        mov (8|M0) r125.0<4>:ub r74.1<4;1,0>:ub
        mov (8|M0) r115.0<4>:ub r76.3<4;1,0>:ub
        mov (8|M0) r114.0<4>:ub r76.2<4;1,0>:ub
        mov (8|M0) r113.0<4>:ub r76.1<4;1,0>:ub
        mov (8|M0) r119.0<4>:ub r78.3<4;1,0>:ub
        mov (8|M0) r118.0<4>:ub r78.2<4;1,0>:ub
        mov (8|M0) r117.0<4>:ub r78.1<4;1,0>:ub
        mov (8|M0) r120.0<1>:f r72.0<4;1,0>:b
        mov (8|M0) r123.0<1>:f r123.0<4;1,0>:b {I@7}
        mov (8|M0) r122.0<1>:f r122.0<4;1,0>:b
        mov (8|M0) r121.0<1>:f r121.0<4;1,0>:b
        mov (8|M0) r127.0<1>:f r127.0<4;1,0>:b
        mov (8|M0) r126.0<1>:f r126.0<4;1,0>:b
        mov (8|M0) r125.0<1>:f r125.0<4;1,0>:b
        mov (8|M0) r124.0<1>:f r74.0<4;1,0>:b
        mov (8|M0) r115.0<1>:f r115.0<4;1,0>:b {I@6}
        mov (8|M0) r114.0<1>:f r114.0<4;1,0>:b {I@5}
        mov (8|M0) r113.0<1>:f r113.0<4;1,0>:b {I@4}
        mov (8|M0) r112.0<1>:f r76.0<4;1,0>:b
        mov (8|M0) r119.0<1>:f r119.0<4;1,0>:b {I@3}
        mov (8|M0) r118.0<1>:f r118.0<4;1,0>:b {I@2}
        mov (8|M0) r117.0<1>:f r117.0<4;1,0>:b {I@1}
        mov (8|M0) r116.0<1>:f r78.0<4;1,0>:b
        mov (8|M0) r139.0<4>:ub r73.3<4;1,0>:ub
        mov (8|M0) r138.0<4>:ub r73.2<4;1,0>:ub
        mov (8|M0) r137.0<4>:ub r73.1<4;1,0>:ub
        mov (8|M0) r143.0<4>:ub r75.3<4;1,0>:ub
        mov (8|M0) r142.0<4>:ub r75.2<4;1,0>:ub
        mov (8|M0) r141.0<4>:ub r75.1<4;1,0>:ub
        mov (8|M0) r131.0<4>:ub r77.3<4;1,0>:ub
        mov (8|M0) r130.0<4>:ub r77.2<4;1,0>:ub
        mov (8|M0) r129.0<4>:ub r77.1<4;1,0>:ub
        mov (8|M0) r135.0<4>:ub r79.3<4;1,0>:ub
        mov (8|M0) r134.0<4>:ub r79.2<4;1,0>:ub
        mov (8|M0) r133.0<4>:ub r79.1<4;1,0>:ub
        mov (8|M0) r136.0<1>:f r73.0<4;1,0>:b
        mov (8|M0) r139.0<1>:f r139.0<4;1,0>:b {I@7}
        mov (8|M0) r138.0<1>:f r138.0<4;1,0>:b
        mov (8|M0) r137.0<1>:f r137.0<4;1,0>:b
        mov (8|M0) r143.0<1>:f r143.0<4;1,0>:b
        mov (8|M0) r142.0<1>:f r142.0<4;1,0>:b
        mov (8|M0) r141.0<1>:f r141.0<4;1,0>:b
        mov (8|M0) r140.0<1>:f r75.0<4;1,0>:b
        mov (8|M0) r131.0<1>:f r131.0<4;1,0>:b {I@6}
        mov (8|M0) r130.0<1>:f r130.0<4;1,0>:b {I@5}
        mov (8|M0) r129.0<1>:f r129.0<4;1,0>:b {I@4}
        mov (8|M0) r128.0<1>:f r77.0<4;1,0>:b
        mov (8|M0) r135.0<1>:f r135.0<4;1,0>:b {I@3}
        mov (8|M0) r134.0<1>:f r134.0<4;1,0>:b {I@2}
        mov (8|M0) r133.0<1>:f r133.0<4;1,0>:b {I@1}
        mov (8|M0) r132.0<1>:f r79.0<4;1,0>:b
// The bytes are taken: fetch the next pieces while these are multiplied.
(W)     add (16|M0) r8.0<1>:ud r8.0<1;1,0>:ud 1024:w
(W)     add (16|M0) r10.0<1>:ud r10.0<1;1,0>:ud 1024:w
        sync.nop null {A@1}
(W&f0.0) send.ugm (16|M0) r64 r8 null:0 a0.1 0x24803500 {ExBSO,$0}
(W&f0.0) send.ugm (16|M0) r72 r10 null:0 a0.1 0x24803500 {ExBSO,$1}
// Token 0.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 1:w
        sync.allrd ($10,$11)
(W)     add (16|M0) r20.0<1>:ud r16.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r22.0<1>:ud r18.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r48 r20 null:0 a0.0 0x24803500 {ExBSO,$10}
(W&f1.0) send.ugm (16|M0) r56 r22 null:0 a0.0 0x24803500 {ExBSO,$11}
        sync.allwr ($8,$9)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r39.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r37.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r37.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r37.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r35.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r35.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r35.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r35.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r33.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r33.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r33.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r38.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r38.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r36.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r36.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r34.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r34.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r34.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r32.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r32.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r32.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r46.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r46.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r46.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r44.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r44.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r44.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r42.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r42.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r42.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r40.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r40.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r40.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r47.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r47.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r47.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r47.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r45.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r45.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r43.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r43.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r43.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r43.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r41.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r41.0<1;0>:f r132.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f acc0.0<1;0>:f r229.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f acc1.0<1;0>:f r231.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f acc2.0<1;0>:f r233.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f acc3.0<1;0>:f r235.0<1>:f
(W&~f1.0) jmpi Lpiece1
// Token 1.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 2:w
        sync.allrd ($8,$9)
(W)     add (16|M0) r16.0<1>:ud r20.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r18.0<1>:ud r22.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r32 r16 null:0 a0.0 0x24803500 {ExBSO,$8}
(W&f1.0) send.ugm (16|M0) r40 r18 null:0 a0.0 0x24803500 {ExBSO,$9}
        sync.allwr ($10,$11)
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r53.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r53.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r53.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r53.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r51.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r51.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r51.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r51.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r49.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r49.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r49.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r49.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r54.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r54.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r54.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r52.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r52.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r52.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r50.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r50.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r50.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r48.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r48.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r48.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r62.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r62.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r62.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r60.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r60.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r58.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r58.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r56.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r56.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r63.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r63.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r63.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r63.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r61.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r61.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r61.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r59.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r59.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r59.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r59.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r57.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r57.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r57.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.0<1;0>:f r132.0<1>:f
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f acc0.0<1;0>:f r229.0<1>:f
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f acc1.0<1;0>:f r231.0<1>:f
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f acc2.0<1;0>:f r233.0<1>:f
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f acc3.0<1;0>:f r235.0<1>:f
(W&~f1.0) jmpi Lpiece1
// Token 2.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 3:w
        sync.allrd ($10,$11)
(W)     add (16|M0) r20.0<1>:ud r16.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r22.0<1>:ud r18.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r48 r20 null:0 a0.0 0x24803500 {ExBSO,$10}
(W&f1.0) send.ugm (16|M0) r56 r22 null:0 a0.0 0x24803500 {ExBSO,$11}
        sync.allwr ($8,$9)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r39.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r37.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r37.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r37.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r35.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r35.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r35.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r35.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r33.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r33.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r33.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r38.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r38.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r36.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r36.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r34.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r34.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r34.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r32.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r32.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r32.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r46.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r46.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r46.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r44.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r44.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r44.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r42.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r42.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r42.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r40.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r40.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r40.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r47.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r47.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r47.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r47.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r45.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r45.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r43.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r43.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r43.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r43.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r41.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r41.0<1;0>:f r132.0<1>:f
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f acc0.0<1;0>:f r229.0<1>:f
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f acc1.0<1;0>:f r231.0<1>:f
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f acc2.0<1;0>:f r233.0<1>:f
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f acc3.0<1;0>:f r235.0<1>:f
(W&~f1.0) jmpi Lpiece1
// Token 3.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 4:w
        sync.allrd ($8,$9)
(W)     add (16|M0) r16.0<1>:ud r20.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r18.0<1>:ud r22.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r32 r16 null:0 a0.0 0x24803500 {ExBSO,$8}
(W&f1.0) send.ugm (16|M0) r40 r18 null:0 a0.0 0x24803500 {ExBSO,$9}
        sync.allwr ($10,$11)
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r53.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r53.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r53.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r53.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r51.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r51.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r51.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r51.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r49.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r49.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r49.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r49.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r54.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r54.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r54.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r52.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r52.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r52.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r50.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r50.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r50.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r48.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r48.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r48.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r62.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r62.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r62.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r60.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r60.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r58.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r58.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r56.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r56.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r63.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r63.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r63.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r63.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r61.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r61.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r61.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r59.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r59.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r59.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r59.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r57.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r57.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r57.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.0<1;0>:f r132.0<1>:f
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f acc0.0<1;0>:f r229.0<1>:f
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f acc1.0<1;0>:f r231.0<1>:f
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f acc2.0<1;0>:f r233.0<1>:f
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f acc3.0<1;0>:f r235.0<1>:f
(W&~f1.0) jmpi Lpiece1
// Token 4.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 5:w
        sync.allrd ($10,$11)
(W)     add (16|M0) r20.0<1>:ud r16.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r22.0<1>:ud r18.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r48 r20 null:0 a0.0 0x24803500 {ExBSO,$10}
(W&f1.0) send.ugm (16|M0) r56 r22 null:0 a0.0 0x24803500 {ExBSO,$11}
        sync.allwr ($8,$9)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r39.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r37.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r37.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r37.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r35.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r35.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r35.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r35.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r33.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r33.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r33.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r38.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r38.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r36.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r36.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r34.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r34.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r34.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r32.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r32.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r32.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r46.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r46.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r46.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r44.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r44.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r44.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r42.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r42.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r42.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r40.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r40.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r40.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r47.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r47.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r47.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r47.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r45.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r45.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r43.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r43.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r43.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r43.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r41.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r41.0<1;0>:f r132.0<1>:f
        mad (8|M0) r193.0<1>:f r193.0<1;0>:f acc0.0<1;0>:f r229.0<1>:f
        mad (8|M0) r195.0<1>:f r195.0<1;0>:f acc1.0<1;0>:f r231.0<1>:f
        mad (8|M0) r197.0<1>:f r197.0<1;0>:f acc2.0<1;0>:f r233.0<1>:f
        mad (8|M0) r199.0<1>:f r199.0<1;0>:f acc3.0<1;0>:f r235.0<1>:f
(W&~f1.0) jmpi Lpiece1
// Token 5.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 6:w
        sync.allrd ($8,$9)
(W)     add (16|M0) r16.0<1>:ud r20.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r18.0<1>:ud r22.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r32 r16 null:0 a0.0 0x24803500 {ExBSO,$8}
(W&f1.0) send.ugm (16|M0) r40 r18 null:0 a0.0 0x24803500 {ExBSO,$9}
        sync.allwr ($10,$11)
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r53.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r53.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r53.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r53.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r51.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r51.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r51.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r51.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r49.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r49.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r49.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r49.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r54.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r54.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r54.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r52.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r52.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r52.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r50.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r50.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r50.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r48.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r48.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r48.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r62.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r62.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r62.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r60.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r60.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r58.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r58.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r56.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r56.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r63.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r63.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r63.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r63.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r61.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r61.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r61.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r59.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r59.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r59.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r59.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r57.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r57.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r57.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.0<1;0>:f r132.0<1>:f
        mad (8|M0) r201.0<1>:f r201.0<1;0>:f acc0.0<1;0>:f r229.0<1>:f
        mad (8|M0) r203.0<1>:f r203.0<1;0>:f acc1.0<1;0>:f r231.0<1>:f
        mad (8|M0) r205.0<1>:f r205.0<1;0>:f acc2.0<1;0>:f r233.0<1>:f
        mad (8|M0) r207.0<1>:f r207.0<1;0>:f acc3.0<1;0>:f r235.0<1>:f
(W&~f1.0) jmpi Lpiece1
// Token 6.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 7:w
        sync.allrd ($10,$11)
(W)     add (16|M0) r20.0<1>:ud r16.0<1;1,0>:ud r4.1<0;1,0>:ud
(W)     add (16|M0) r22.0<1>:ud r18.0<1;1,0>:ud r4.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r48 r20 null:0 a0.0 0x24803500 {ExBSO,$10}
(W&f1.0) send.ugm (16|M0) r56 r22 null:0 a0.0 0x24803500 {ExBSO,$11}
        sync.allwr ($8,$9)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r39.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r37.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r37.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r37.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r35.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r35.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r35.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r35.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r33.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r33.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r33.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r38.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r38.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r36.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r36.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r34.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r34.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r34.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r32.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r32.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r32.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r46.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r46.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r46.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r44.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r44.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r44.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r42.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r42.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r42.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r40.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r40.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r40.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r47.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r47.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r47.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r47.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r45.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r45.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r43.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r43.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r43.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r43.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r41.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r41.0<1;0>:f r132.0<1>:f
        mad (8|M0) r209.0<1>:f r209.0<1;0>:f acc0.0<1;0>:f r229.0<1>:f
        mad (8|M0) r211.0<1>:f r211.0<1;0>:f acc1.0<1;0>:f r231.0<1>:f
        mad (8|M0) r213.0<1>:f r213.0<1;0>:f acc2.0<1;0>:f r233.0<1>:f
        mad (8|M0) r215.0<1>:f r215.0<1;0>:f acc3.0<1;0>:f r235.0<1>:f
(W&~f1.0) jmpi Lpiece1
// Token 7.
        sync.allwr ($10,$11)
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r95.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r111.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r127.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r53.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r53.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r53.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r53.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r51.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r51.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r51.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r51.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r49.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r49.0<1;0>:f r108.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r49.0<1;0>:f r124.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r49.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r54.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r54.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r54.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r52.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r52.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r52.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r50.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r50.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r50.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r48.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r48.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r48.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r62.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r62.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r62.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r60.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r60.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r58.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r58.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r56.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r56.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r63.0<1;0>:f r87.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r63.0<1;0>:f r103.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r63.0<1;0>:f r119.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r63.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r61.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r61.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r61.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r59.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r59.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r59.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r59.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r57.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r57.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r57.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.0<1;0>:f r132.0<1>:f
        mad (8|M0) r217.0<1>:f r217.0<1;0>:f acc0.0<1;0>:f r229.0<1>:f
        mad (8|M0) r219.0<1>:f r219.0<1;0>:f acc1.0<1;0>:f r231.0<1>:f
        mad (8|M0) r221.0<1>:f r221.0<1;0>:f acc2.0<1;0>:f r233.0<1>:f
        mad (8|M0) r223.0<1>:f r223.0<1;0>:f acc3.0<1;0>:f r235.0<1>:f
Lpiece1:
        sync.nop null {A@1}
(W&f0.0) jmpi Lstep
// Add the lanes in pairs: ((0+1)+(2+3))+((4+5)+(6+7)) of each piece, then the two. Moves part even and odd lanes, as a float add
// needs packed sources. Each round halves the lanes of all four rows at once. One store of four rows a token.
(W)     mov (8|M0) r32.0<1>:ud r160.0<2;1,0>:ud
(W)     mov (8|M0) r36.0<1>:ud r160.1<2;1,0>:ud
(W)     mov (8|M0) r33.0<1>:ud r162.0<2;1,0>:ud
(W)     mov (8|M0) r37.0<1>:ud r162.1<2;1,0>:ud
(W)     mov (8|M0) r34.0<1>:ud r164.0<2;1,0>:ud
(W)     mov (8|M0) r38.0<1>:ud r164.1<2;1,0>:ud
(W)     mov (8|M0) r35.0<1>:ud r166.0<2;1,0>:ud
(W)     mov (8|M0) r39.0<1>:ud r166.1<2;1,0>:ud
(W)     add (8|M0) r40.0<1>:f r32.0<1;1,0>:f r36.0<1;1,0>:f {I@7}
(W)     add (8|M0) r41.0<1>:f r33.0<1;1,0>:f r37.0<1;1,0>:f {I@5}
(W)     add (8|M0) r42.0<1>:f r34.0<1;1,0>:f r38.0<1;1,0>:f {I@3}
(W)     add (8|M0) r43.0<1>:f r35.0<1;1,0>:f r39.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r44.0<1>:ud r40.0<2;1,0>:ud {F@3}
(W)     mov (8|M0) r46.0<1>:ud r40.1<2;1,0>:ud
(W)     mov (8|M0) r45.0<1>:ud r42.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r47.0<1>:ud r42.1<2;1,0>:ud
(W)     add (8|M0) r48.0<1>:f r44.0<1;1,0>:f r46.0<1;1,0>:f {I@3}
(W)     add (8|M0) r49.0<1>:f r45.0<1;1,0>:f r47.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r50.0<1>:ud r48.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r25.0<1>:ud r48.1<2;1,0>:ud
(W)     add (8|M0) r52.0<1>:f r50.0<1;1,0>:f r25.0<1;1,0>:f {I@1}
(W)     mov (4|M0) r53.0<1>:ud r52.0<2;1,0>:ud {F@1}
(W)     mov (4|M0) r54.0<1>:ud r52.1<2;1,0>:ud
(W)     add (4|M0) r55.0<1>:f r53.0<1;1,0>:f r54.0<1;1,0>:f {I@1}
(W)     send.ugm (1|M0) null r5 r55:1 a0.3 0x2200B504 {ExBSO,A@1,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 1:w
        sync.nop null {A@1}
        sync.allrd ($6)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r4.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     mov (8|M0) r32.0<1>:ud r168.0<2;1,0>:ud
(W)     mov (8|M0) r36.0<1>:ud r168.1<2;1,0>:ud
(W)     mov (8|M0) r33.0<1>:ud r170.0<2;1,0>:ud
(W)     mov (8|M0) r37.0<1>:ud r170.1<2;1,0>:ud
(W)     mov (8|M0) r34.0<1>:ud r172.0<2;1,0>:ud
(W)     mov (8|M0) r38.0<1>:ud r172.1<2;1,0>:ud
(W)     mov (8|M0) r35.0<1>:ud r174.0<2;1,0>:ud
(W)     mov (8|M0) r39.0<1>:ud r174.1<2;1,0>:ud
(W)     add (8|M0) r40.0<1>:f r32.0<1;1,0>:f r36.0<1;1,0>:f {I@7}
(W)     add (8|M0) r41.0<1>:f r33.0<1;1,0>:f r37.0<1;1,0>:f {I@5}
(W)     add (8|M0) r42.0<1>:f r34.0<1;1,0>:f r38.0<1;1,0>:f {I@3}
(W)     add (8|M0) r43.0<1>:f r35.0<1;1,0>:f r39.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r44.0<1>:ud r40.0<2;1,0>:ud {F@3}
(W)     mov (8|M0) r46.0<1>:ud r40.1<2;1,0>:ud
(W)     mov (8|M0) r45.0<1>:ud r42.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r47.0<1>:ud r42.1<2;1,0>:ud
(W)     add (8|M0) r48.0<1>:f r44.0<1;1,0>:f r46.0<1;1,0>:f {I@3}
(W)     add (8|M0) r49.0<1>:f r45.0<1;1,0>:f r47.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r50.0<1>:ud r48.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r25.0<1>:ud r48.1<2;1,0>:ud
(W)     add (8|M0) r52.0<1>:f r50.0<1;1,0>:f r25.0<1;1,0>:f {I@1}
(W)     mov (4|M0) r53.0<1>:ud r52.0<2;1,0>:ud {F@1}
(W)     mov (4|M0) r54.0<1>:ud r52.1<2;1,0>:ud
(W)     add (4|M0) r55.0<1>:f r53.0<1;1,0>:f r54.0<1;1,0>:f {I@1}
(W)     send.ugm (1|M0) null r5 r55:1 a0.3 0x2200B504 {ExBSO,A@1,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 2:w
        sync.nop null {A@1}
        sync.allrd ($6)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r4.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     mov (8|M0) r32.0<1>:ud r176.0<2;1,0>:ud
(W)     mov (8|M0) r36.0<1>:ud r176.1<2;1,0>:ud
(W)     mov (8|M0) r33.0<1>:ud r178.0<2;1,0>:ud
(W)     mov (8|M0) r37.0<1>:ud r178.1<2;1,0>:ud
(W)     mov (8|M0) r34.0<1>:ud r180.0<2;1,0>:ud
(W)     mov (8|M0) r38.0<1>:ud r180.1<2;1,0>:ud
(W)     mov (8|M0) r35.0<1>:ud r182.0<2;1,0>:ud
(W)     mov (8|M0) r39.0<1>:ud r182.1<2;1,0>:ud
(W)     add (8|M0) r40.0<1>:f r32.0<1;1,0>:f r36.0<1;1,0>:f {I@7}
(W)     add (8|M0) r41.0<1>:f r33.0<1;1,0>:f r37.0<1;1,0>:f {I@5}
(W)     add (8|M0) r42.0<1>:f r34.0<1;1,0>:f r38.0<1;1,0>:f {I@3}
(W)     add (8|M0) r43.0<1>:f r35.0<1;1,0>:f r39.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r44.0<1>:ud r40.0<2;1,0>:ud {F@3}
(W)     mov (8|M0) r46.0<1>:ud r40.1<2;1,0>:ud
(W)     mov (8|M0) r45.0<1>:ud r42.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r47.0<1>:ud r42.1<2;1,0>:ud
(W)     add (8|M0) r48.0<1>:f r44.0<1;1,0>:f r46.0<1;1,0>:f {I@3}
(W)     add (8|M0) r49.0<1>:f r45.0<1;1,0>:f r47.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r50.0<1>:ud r48.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r25.0<1>:ud r48.1<2;1,0>:ud
(W)     add (8|M0) r52.0<1>:f r50.0<1;1,0>:f r25.0<1;1,0>:f {I@1}
(W)     mov (4|M0) r53.0<1>:ud r52.0<2;1,0>:ud {F@1}
(W)     mov (4|M0) r54.0<1>:ud r52.1<2;1,0>:ud
(W)     add (4|M0) r55.0<1>:f r53.0<1;1,0>:f r54.0<1;1,0>:f {I@1}
(W)     send.ugm (1|M0) null r5 r55:1 a0.3 0x2200B504 {ExBSO,A@1,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 3:w
        sync.nop null {A@1}
        sync.allrd ($6)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r4.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     mov (8|M0) r32.0<1>:ud r184.0<2;1,0>:ud
(W)     mov (8|M0) r36.0<1>:ud r184.1<2;1,0>:ud
(W)     mov (8|M0) r33.0<1>:ud r186.0<2;1,0>:ud
(W)     mov (8|M0) r37.0<1>:ud r186.1<2;1,0>:ud
(W)     mov (8|M0) r34.0<1>:ud r188.0<2;1,0>:ud
(W)     mov (8|M0) r38.0<1>:ud r188.1<2;1,0>:ud
(W)     mov (8|M0) r35.0<1>:ud r190.0<2;1,0>:ud
(W)     mov (8|M0) r39.0<1>:ud r190.1<2;1,0>:ud
(W)     add (8|M0) r40.0<1>:f r32.0<1;1,0>:f r36.0<1;1,0>:f {I@7}
(W)     add (8|M0) r41.0<1>:f r33.0<1;1,0>:f r37.0<1;1,0>:f {I@5}
(W)     add (8|M0) r42.0<1>:f r34.0<1;1,0>:f r38.0<1;1,0>:f {I@3}
(W)     add (8|M0) r43.0<1>:f r35.0<1;1,0>:f r39.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r44.0<1>:ud r40.0<2;1,0>:ud {F@3}
(W)     mov (8|M0) r46.0<1>:ud r40.1<2;1,0>:ud
(W)     mov (8|M0) r45.0<1>:ud r42.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r47.0<1>:ud r42.1<2;1,0>:ud
(W)     add (8|M0) r48.0<1>:f r44.0<1;1,0>:f r46.0<1;1,0>:f {I@3}
(W)     add (8|M0) r49.0<1>:f r45.0<1;1,0>:f r47.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r50.0<1>:ud r48.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r25.0<1>:ud r48.1<2;1,0>:ud
(W)     add (8|M0) r52.0<1>:f r50.0<1;1,0>:f r25.0<1;1,0>:f {I@1}
(W)     mov (4|M0) r53.0<1>:ud r52.0<2;1,0>:ud {F@1}
(W)     mov (4|M0) r54.0<1>:ud r52.1<2;1,0>:ud
(W)     add (4|M0) r55.0<1>:f r53.0<1;1,0>:f r54.0<1;1,0>:f {I@1}
(W)     send.ugm (1|M0) null r5 r55:1 a0.3 0x2200B504 {ExBSO,A@1,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 4:w
        sync.nop null {A@1}
        sync.allrd ($6)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r4.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     mov (8|M0) r32.0<1>:ud r192.0<2;1,0>:ud
(W)     mov (8|M0) r36.0<1>:ud r192.1<2;1,0>:ud
(W)     mov (8|M0) r33.0<1>:ud r194.0<2;1,0>:ud
(W)     mov (8|M0) r37.0<1>:ud r194.1<2;1,0>:ud
(W)     mov (8|M0) r34.0<1>:ud r196.0<2;1,0>:ud
(W)     mov (8|M0) r38.0<1>:ud r196.1<2;1,0>:ud
(W)     mov (8|M0) r35.0<1>:ud r198.0<2;1,0>:ud
(W)     mov (8|M0) r39.0<1>:ud r198.1<2;1,0>:ud
(W)     add (8|M0) r40.0<1>:f r32.0<1;1,0>:f r36.0<1;1,0>:f {I@7}
(W)     add (8|M0) r41.0<1>:f r33.0<1;1,0>:f r37.0<1;1,0>:f {I@5}
(W)     add (8|M0) r42.0<1>:f r34.0<1;1,0>:f r38.0<1;1,0>:f {I@3}
(W)     add (8|M0) r43.0<1>:f r35.0<1;1,0>:f r39.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r44.0<1>:ud r40.0<2;1,0>:ud {F@3}
(W)     mov (8|M0) r46.0<1>:ud r40.1<2;1,0>:ud
(W)     mov (8|M0) r45.0<1>:ud r42.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r47.0<1>:ud r42.1<2;1,0>:ud
(W)     add (8|M0) r48.0<1>:f r44.0<1;1,0>:f r46.0<1;1,0>:f {I@3}
(W)     add (8|M0) r49.0<1>:f r45.0<1;1,0>:f r47.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r50.0<1>:ud r48.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r25.0<1>:ud r48.1<2;1,0>:ud
(W)     add (8|M0) r52.0<1>:f r50.0<1;1,0>:f r25.0<1;1,0>:f {I@1}
(W)     mov (4|M0) r53.0<1>:ud r52.0<2;1,0>:ud {F@1}
(W)     mov (4|M0) r54.0<1>:ud r52.1<2;1,0>:ud
(W)     add (4|M0) r55.0<1>:f r53.0<1;1,0>:f r54.0<1;1,0>:f {I@1}
(W)     send.ugm (1|M0) null r5 r55:1 a0.3 0x2200B504 {ExBSO,A@1,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 5:w
        sync.nop null {A@1}
        sync.allrd ($6)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r4.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     mov (8|M0) r32.0<1>:ud r200.0<2;1,0>:ud
(W)     mov (8|M0) r36.0<1>:ud r200.1<2;1,0>:ud
(W)     mov (8|M0) r33.0<1>:ud r202.0<2;1,0>:ud
(W)     mov (8|M0) r37.0<1>:ud r202.1<2;1,0>:ud
(W)     mov (8|M0) r34.0<1>:ud r204.0<2;1,0>:ud
(W)     mov (8|M0) r38.0<1>:ud r204.1<2;1,0>:ud
(W)     mov (8|M0) r35.0<1>:ud r206.0<2;1,0>:ud
(W)     mov (8|M0) r39.0<1>:ud r206.1<2;1,0>:ud
(W)     add (8|M0) r40.0<1>:f r32.0<1;1,0>:f r36.0<1;1,0>:f {I@7}
(W)     add (8|M0) r41.0<1>:f r33.0<1;1,0>:f r37.0<1;1,0>:f {I@5}
(W)     add (8|M0) r42.0<1>:f r34.0<1;1,0>:f r38.0<1;1,0>:f {I@3}
(W)     add (8|M0) r43.0<1>:f r35.0<1;1,0>:f r39.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r44.0<1>:ud r40.0<2;1,0>:ud {F@3}
(W)     mov (8|M0) r46.0<1>:ud r40.1<2;1,0>:ud
(W)     mov (8|M0) r45.0<1>:ud r42.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r47.0<1>:ud r42.1<2;1,0>:ud
(W)     add (8|M0) r48.0<1>:f r44.0<1;1,0>:f r46.0<1;1,0>:f {I@3}
(W)     add (8|M0) r49.0<1>:f r45.0<1;1,0>:f r47.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r50.0<1>:ud r48.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r25.0<1>:ud r48.1<2;1,0>:ud
(W)     add (8|M0) r52.0<1>:f r50.0<1;1,0>:f r25.0<1;1,0>:f {I@1}
(W)     mov (4|M0) r53.0<1>:ud r52.0<2;1,0>:ud {F@1}
(W)     mov (4|M0) r54.0<1>:ud r52.1<2;1,0>:ud
(W)     add (4|M0) r55.0<1>:f r53.0<1;1,0>:f r54.0<1;1,0>:f {I@1}
(W)     send.ugm (1|M0) null r5 r55:1 a0.3 0x2200B504 {ExBSO,A@1,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 6:w
        sync.nop null {A@1}
        sync.allrd ($6)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r4.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     mov (8|M0) r32.0<1>:ud r208.0<2;1,0>:ud
(W)     mov (8|M0) r36.0<1>:ud r208.1<2;1,0>:ud
(W)     mov (8|M0) r33.0<1>:ud r210.0<2;1,0>:ud
(W)     mov (8|M0) r37.0<1>:ud r210.1<2;1,0>:ud
(W)     mov (8|M0) r34.0<1>:ud r212.0<2;1,0>:ud
(W)     mov (8|M0) r38.0<1>:ud r212.1<2;1,0>:ud
(W)     mov (8|M0) r35.0<1>:ud r214.0<2;1,0>:ud
(W)     mov (8|M0) r39.0<1>:ud r214.1<2;1,0>:ud
(W)     add (8|M0) r40.0<1>:f r32.0<1;1,0>:f r36.0<1;1,0>:f {I@7}
(W)     add (8|M0) r41.0<1>:f r33.0<1;1,0>:f r37.0<1;1,0>:f {I@5}
(W)     add (8|M0) r42.0<1>:f r34.0<1;1,0>:f r38.0<1;1,0>:f {I@3}
(W)     add (8|M0) r43.0<1>:f r35.0<1;1,0>:f r39.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r44.0<1>:ud r40.0<2;1,0>:ud {F@3}
(W)     mov (8|M0) r46.0<1>:ud r40.1<2;1,0>:ud
(W)     mov (8|M0) r45.0<1>:ud r42.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r47.0<1>:ud r42.1<2;1,0>:ud
(W)     add (8|M0) r48.0<1>:f r44.0<1;1,0>:f r46.0<1;1,0>:f {I@3}
(W)     add (8|M0) r49.0<1>:f r45.0<1;1,0>:f r47.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r50.0<1>:ud r48.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r25.0<1>:ud r48.1<2;1,0>:ud
(W)     add (8|M0) r52.0<1>:f r50.0<1;1,0>:f r25.0<1;1,0>:f {I@1}
(W)     mov (4|M0) r53.0<1>:ud r52.0<2;1,0>:ud {F@1}
(W)     mov (4|M0) r54.0<1>:ud r52.1<2;1,0>:ud
(W)     add (4|M0) r55.0<1>:f r53.0<1;1,0>:f r54.0<1;1,0>:f {I@1}
(W)     send.ugm (1|M0) null r5 r55:1 a0.3 0x2200B504 {ExBSO,A@1,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 7:w
        sync.nop null {A@1}
        sync.allrd ($6)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r4.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     mov (8|M0) r32.0<1>:ud r216.0<2;1,0>:ud
(W)     mov (8|M0) r36.0<1>:ud r216.1<2;1,0>:ud
(W)     mov (8|M0) r33.0<1>:ud r218.0<2;1,0>:ud
(W)     mov (8|M0) r37.0<1>:ud r218.1<2;1,0>:ud
(W)     mov (8|M0) r34.0<1>:ud r220.0<2;1,0>:ud
(W)     mov (8|M0) r38.0<1>:ud r220.1<2;1,0>:ud
(W)     mov (8|M0) r35.0<1>:ud r222.0<2;1,0>:ud
(W)     mov (8|M0) r39.0<1>:ud r222.1<2;1,0>:ud
(W)     add (8|M0) r40.0<1>:f r32.0<1;1,0>:f r36.0<1;1,0>:f {I@7}
(W)     add (8|M0) r41.0<1>:f r33.0<1;1,0>:f r37.0<1;1,0>:f {I@5}
(W)     add (8|M0) r42.0<1>:f r34.0<1;1,0>:f r38.0<1;1,0>:f {I@3}
(W)     add (8|M0) r43.0<1>:f r35.0<1;1,0>:f r39.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r44.0<1>:ud r40.0<2;1,0>:ud {F@3}
(W)     mov (8|M0) r46.0<1>:ud r40.1<2;1,0>:ud
(W)     mov (8|M0) r45.0<1>:ud r42.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r47.0<1>:ud r42.1<2;1,0>:ud
(W)     add (8|M0) r48.0<1>:f r44.0<1;1,0>:f r46.0<1;1,0>:f {I@3}
(W)     add (8|M0) r49.0<1>:f r45.0<1;1,0>:f r47.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r50.0<1>:ud r48.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r25.0<1>:ud r48.1<2;1,0>:ud
(W)     add (8|M0) r52.0<1>:f r50.0<1;1,0>:f r25.0<1;1,0>:f {I@1}
(W)     mov (4|M0) r53.0<1>:ud r52.0<2;1,0>:ud {F@1}
(W)     mov (4|M0) r54.0<1>:ud r52.1<2;1,0>:ud
(W)     add (4|M0) r55.0<1>:f r53.0<1;1,0>:f r54.0<1;1,0>:f {I@1}
(W)     send.ugm (1|M0) null r5 r55:1 a0.3 0x2200B504 {ExBSO,A@1,$6}
Lend:
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
