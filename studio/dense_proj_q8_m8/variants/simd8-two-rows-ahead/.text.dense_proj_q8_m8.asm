// Q8_0 projection of m = 1..8 tokens. Native SIMD8, two output rows per subgroup, eight subgroups in a group of 64.
// Weights: tiles of eight rows, 128-byte pieces taking turns by row. Scales: 16-byte pieces the same way.
// Every step takes 16 panels of 16 inputs. Lane l sums panels l and l+8 separately, which keeps the bits of the former 16-lane sum.
// r2.0 k, r2.1 n, r2.2 m; a0.0..3 are x, words, scales and y.
// r4..11 x addresses of the token being loaded, r12..19 those of token 0, r20..23 weight addresses, r28.0 scale address, r29.0 steps left
// r32..63 and r128..159 x of even and odd tokens, r64..79 weights, r80 scales, r96..127 and r160..191 bytes as floats
// r24..27 scales as floats, r200..231 sums: token t, row i, half h in r200 + 4t + 2i + h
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
(W)     shl (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 1:w {I@1}
// Nothing to do without tokens, past the last row, or when k is no multiple of 256 (a whole scale piece).
(W)     and (1|M0) r3.1<1>:ud r2.0<0;1,0>:ud 255:w
(W)     shr (1|M0) r29.0<1>:ud r2.0<0;1,0>:ud 8:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.1<0;1,0>:ud 0:w {I@2}
(W&f0.0) cmp (1|M0) (gt)f0.0 null<1>:ud r29.0<0;1,0>:ud 0:w {A@1}
(W&f0.0) cmp (1|M0) (gt)f0.0 null<1>:ud r2.2<0;1,0>:ud 0:w {A@1}
(W&f0.0) cmp (1|M0) (lt)f0.0 null<1>:ud r3.0<0;1,0>:ud r2.1<0;1,0>:ud {A@1}
        sync.nop null {A@1}
(W&~f0.0) jmpi Lend
// r30.0: row within the tile (0, 2, 4 or 6). r30.1: first row of the tile. r29.4: bytes from one token to the next.
(W)     and (1|M0) r30.0<1>:ud r3.0<0;1,0>:ud 7:w
(W)     and (1|M0) r30.1<1>:ud r3.0<0;1,0>:ud -8:w
(W)     shl (1|M0) r31.0<1>:ud r3.0<0;1,0>:ud 2:w
(W)     mul (1|M0) r30.2<1>:ud r30.1<0;1,0>:ud r2.0<0;1,0>:uw {I@2}
(W)     shl (1|M0) r30.3<1>:ud r30.0<0;1,0>:ud 7:w
(W)     shl (1|M0) r30.4<1>:ud r30.0<0;1,0>:ud 4:w
(W)     shr (1|M0) r30.5<1>:ud r30.2<0;1,0>:ud 4:w {I@3}
(W)     add (1|M0) r30.6<1>:ud r30.2<0;1,0>:ud r30.3<0;1,0>:ud {I@3}
(W)     add (1|M0) r28.0<1>:ud r30.5<0;1,0>:ud r30.4<0;1,0>:ud {I@2}
(W)     shl (1|M0) r29.4<1>:ud r2.0<0;1,0>:ud 2:w
(W)     shl (1|M0) r29.5<1>:ud r2.1<0;1,0>:ud 2:w
(W)     mov (8|M0) r3.0<1>:uw 0x76543210:v
(W)     shl (8|M0) r12.0<1>:ud r3.0<1;1,0>:uw 6:w {I@1}
(W)     add (8|M0) r13.0<1>:ud r12.0<1;1,0>:ud 512:w {I@1}
(W)     add (16|M0) r14.0<1>:ud r12.0<1;1,0>:ud 16:w {I@1}
(W)     add (16|M0) r16.0<1>:ud r12.0<1;1,0>:ud 32:w
(W)     add (16|M0) r18.0<1>:ud r12.0<1;1,0>:ud 48:w
(W)     shl (8|M0) r20.0<1>:ud r3.0<1;1,0>:uw 4:w
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r30.6<0;1,0>:ud {I@1}
(W)     add (8|M0) r21.0<1>:ud r20.0<1;1,0>:ud 1024:w {I@1}
(W)     add (16|M0) r22.0<1>:ud r20.0<1;1,0>:ud 128:w {I@1}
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
(W)     mov (16|M0) r224.0<1>:ud 0:ud
(W)     mov (16|M0) r226.0<1>:ud 0:ud
(W)     mov (16|M0) r228.0<1>:ud 0:ud
(W)     mov (16|M0) r230.0<1>:ud 0:ud
        sync.nop null {A@1}
(W)     send.ugm (16|M0) r64 r20 null:0 a0.1 0x24803500 {ExBSO,$0}
(W)     send.ugm (16|M0) r72 r22 null:0 a0.1 0x24803500 {ExBSO,$1}
(W)     send.ugm (1|M0) r80 r28 null:0 a0.2 0x2214C500 {ExBSO,$4}
Lstep:
// Token 0 loads while the weights are unpacked.
        sync.allrd ($8,$9,$10,$11,$12,$13,$14,$15)
(W)     mov (16|M0) r4.0<1>:ud r12.0<1;1,0>:ud
(W)     mov (16|M0) r6.0<1>:ud r14.0<1;1,0>:ud
(W)     mov (16|M0) r8.0<1>:ud r16.0<1;1,0>:ud
(W)     mov (16|M0) r10.0<1>:ud r18.0<1;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (16|M0) r32 r4 null:0 a0.0 0x24803500 {ExBSO,$8}
(W)     send.ugm (16|M0) r40 r6 null:0 a0.0 0x24803500 {ExBSO,$9}
(W)     send.ugm (16|M0) r48 r8 null:0 a0.0 0x24803500 {ExBSO,$10}
(W)     send.ugm (16|M0) r56 r10 null:0 a0.0 0x24803500 {ExBSO,$11}
(W)     add (16|M0) r12.0<1>:ud r12.0<1;1,0>:ud 1024:w
(W)     add (16|M0) r14.0<1>:ud r14.0<1;1,0>:ud 1024:w
(W)     add (16|M0) r16.0<1>:ud r16.0<1;1,0>:ud 1024:w
(W)     add (16|M0) r18.0<1>:ud r18.0<1;1,0>:ud 1024:w
(W)     add (1|M0) r29.0<1>:d r29.0<0;1,0>:d -1:w
(W)     cmp (16|M0) (gt)f0.0 null<1>:d r29.0<0;1,0>:d 0:w {I@1}
        sync.allwr ($4)
(W)     add (1|M0) r28.0<1>:ud r28.0<0;1,0>:ud 128:w
// One scale covers two panels: spread the eight scales of a row over its 16 panels.
(W)     mov (16|M0) r82.0<1>:uw r80.0<1;2,0>:uw
(W)     mov (16|M0) r83.0<1>:uw r80.8<1;2,0>:uw
        sync.nop null {A@1}
(W)     mov (8|M0) r24.0<1>:f r82.0<1;1,0>:hf
(W)     mov (8|M0) r25.0<1>:f r82.8<1;1,0>:hf
(W)     mov (8|M0) r26.0<1>:f r83.0<1;1,0>:hf
(W)     mov (8|M0) r27.0<1>:f r83.8<1;1,0>:hf
(W&f0.0) send.ugm (1|M0) r80 r28 null:0 a0.2 0x2214C500 {ExBSO,A@1,$4}
// Row 0: bytes 3, 2 and 1 of each word need a move to byte 0 before the conversion.
        sync.allwr ($0)
        mov (8|M0) r102.0<4>:ub r64.3<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r65.3<4;1,0>:ub
        mov (8|M0) r100.0<4>:ub r64.2<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r65.2<4;1,0>:ub
        mov (8|M0) r98.0<4>:ub r64.1<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r65.1<4;1,0>:ub
        mov (8|M0) r110.0<4>:ub r66.3<4;1,0>:ub
        mov (8|M0) r111.0<4>:ub r67.3<4;1,0>:ub
        mov (8|M0) r108.0<4>:ub r66.2<4;1,0>:ub
        mov (8|M0) r109.0<4>:ub r67.2<4;1,0>:ub
        mov (8|M0) r106.0<4>:ub r66.1<4;1,0>:ub
        mov (8|M0) r107.0<4>:ub r67.1<4;1,0>:ub
        mov (8|M0) r118.0<4>:ub r68.3<4;1,0>:ub
        mov (8|M0) r119.0<4>:ub r69.3<4;1,0>:ub
        mov (8|M0) r116.0<4>:ub r68.2<4;1,0>:ub
        mov (8|M0) r117.0<4>:ub r69.2<4;1,0>:ub
        mov (8|M0) r114.0<4>:ub r68.1<4;1,0>:ub
        mov (8|M0) r115.0<4>:ub r69.1<4;1,0>:ub
        mov (8|M0) r126.0<4>:ub r70.3<4;1,0>:ub
        mov (8|M0) r127.0<4>:ub r71.3<4;1,0>:ub
        mov (8|M0) r124.0<4>:ub r70.2<4;1,0>:ub
        mov (8|M0) r125.0<4>:ub r71.2<4;1,0>:ub
        mov (8|M0) r122.0<4>:ub r70.1<4;1,0>:ub
        mov (8|M0) r123.0<4>:ub r71.1<4;1,0>:ub
(W)     add (16|M0) r20.0<1>:ud r20.0<1;1,0>:ud 2048:w
        sync.nop null {A@1}
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:b
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:b
        mov (8|M0) r100.0<1>:f r100.0<4;1,0>:b
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:b
        mov (8|M0) r98.0<1>:f r98.0<4;1,0>:b
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:b
        mov (8|M0) r96.0<1>:f r64.0<4;1,0>:b
        mov (8|M0) r97.0<1>:f r65.0<4;1,0>:b
        mov (8|M0) r110.0<1>:f r110.0<4;1,0>:b
        mov (8|M0) r111.0<1>:f r111.0<4;1,0>:b
        mov (8|M0) r108.0<1>:f r108.0<4;1,0>:b
        mov (8|M0) r109.0<1>:f r109.0<4;1,0>:b
        mov (8|M0) r106.0<1>:f r106.0<4;1,0>:b
        mov (8|M0) r107.0<1>:f r107.0<4;1,0>:b
        mov (8|M0) r104.0<1>:f r66.0<4;1,0>:b
        mov (8|M0) r105.0<1>:f r67.0<4;1,0>:b
        mov (8|M0) r118.0<1>:f r118.0<4;1,0>:b
        mov (8|M0) r119.0<1>:f r119.0<4;1,0>:b
        mov (8|M0) r116.0<1>:f r116.0<4;1,0>:b
        mov (8|M0) r117.0<1>:f r117.0<4;1,0>:b
        mov (8|M0) r114.0<1>:f r114.0<4;1,0>:b
        mov (8|M0) r115.0<1>:f r115.0<4;1,0>:b
        mov (8|M0) r112.0<1>:f r68.0<4;1,0>:b
        mov (8|M0) r113.0<1>:f r69.0<4;1,0>:b
        mov (8|M0) r126.0<1>:f r126.0<4;1,0>:b
        mov (8|M0) r127.0<1>:f r127.0<4;1,0>:b
        mov (8|M0) r124.0<1>:f r124.0<4;1,0>:b
        mov (8|M0) r125.0<1>:f r125.0<4;1,0>:b
        mov (8|M0) r122.0<1>:f r122.0<4;1,0>:b
        mov (8|M0) r123.0<1>:f r123.0<4;1,0>:b
        mov (8|M0) r120.0<1>:f r70.0<4;1,0>:b
        mov (8|M0) r121.0<1>:f r71.0<4;1,0>:b
// The bytes are taken: fetch the row's next panels while these are multiplied.
(W&f0.0) send.ugm (16|M0) r64 r20 null:0 a0.1 0x24803500 {ExBSO,A@1,$0}
// Row 1: bytes 3, 2 and 1 of each word need a move to byte 0 before the conversion.
        sync.allwr ($1)
        mov (8|M0) r166.0<4>:ub r72.3<4;1,0>:ub
        mov (8|M0) r167.0<4>:ub r73.3<4;1,0>:ub
        mov (8|M0) r164.0<4>:ub r72.2<4;1,0>:ub
        mov (8|M0) r165.0<4>:ub r73.2<4;1,0>:ub
        mov (8|M0) r162.0<4>:ub r72.1<4;1,0>:ub
        mov (8|M0) r163.0<4>:ub r73.1<4;1,0>:ub
        mov (8|M0) r174.0<4>:ub r74.3<4;1,0>:ub
        mov (8|M0) r175.0<4>:ub r75.3<4;1,0>:ub
        mov (8|M0) r172.0<4>:ub r74.2<4;1,0>:ub
        mov (8|M0) r173.0<4>:ub r75.2<4;1,0>:ub
        mov (8|M0) r170.0<4>:ub r74.1<4;1,0>:ub
        mov (8|M0) r171.0<4>:ub r75.1<4;1,0>:ub
        mov (8|M0) r182.0<4>:ub r76.3<4;1,0>:ub
        mov (8|M0) r183.0<4>:ub r77.3<4;1,0>:ub
        mov (8|M0) r180.0<4>:ub r76.2<4;1,0>:ub
        mov (8|M0) r181.0<4>:ub r77.2<4;1,0>:ub
        mov (8|M0) r178.0<4>:ub r76.1<4;1,0>:ub
        mov (8|M0) r179.0<4>:ub r77.1<4;1,0>:ub
        mov (8|M0) r190.0<4>:ub r78.3<4;1,0>:ub
        mov (8|M0) r191.0<4>:ub r79.3<4;1,0>:ub
        mov (8|M0) r188.0<4>:ub r78.2<4;1,0>:ub
        mov (8|M0) r189.0<4>:ub r79.2<4;1,0>:ub
        mov (8|M0) r186.0<4>:ub r78.1<4;1,0>:ub
        mov (8|M0) r187.0<4>:ub r79.1<4;1,0>:ub
(W)     add (16|M0) r22.0<1>:ud r22.0<1;1,0>:ud 2048:w
        sync.nop null {A@1}
        mov (8|M0) r166.0<1>:f r166.0<4;1,0>:b
        mov (8|M0) r167.0<1>:f r167.0<4;1,0>:b
        mov (8|M0) r164.0<1>:f r164.0<4;1,0>:b
        mov (8|M0) r165.0<1>:f r165.0<4;1,0>:b
        mov (8|M0) r162.0<1>:f r162.0<4;1,0>:b
        mov (8|M0) r163.0<1>:f r163.0<4;1,0>:b
        mov (8|M0) r160.0<1>:f r72.0<4;1,0>:b
        mov (8|M0) r161.0<1>:f r73.0<4;1,0>:b
        mov (8|M0) r174.0<1>:f r174.0<4;1,0>:b
        mov (8|M0) r175.0<1>:f r175.0<4;1,0>:b
        mov (8|M0) r172.0<1>:f r172.0<4;1,0>:b
        mov (8|M0) r173.0<1>:f r173.0<4;1,0>:b
        mov (8|M0) r170.0<1>:f r170.0<4;1,0>:b
        mov (8|M0) r171.0<1>:f r171.0<4;1,0>:b
        mov (8|M0) r168.0<1>:f r74.0<4;1,0>:b
        mov (8|M0) r169.0<1>:f r75.0<4;1,0>:b
        mov (8|M0) r182.0<1>:f r182.0<4;1,0>:b
        mov (8|M0) r183.0<1>:f r183.0<4;1,0>:b
        mov (8|M0) r180.0<1>:f r180.0<4;1,0>:b
        mov (8|M0) r181.0<1>:f r181.0<4;1,0>:b
        mov (8|M0) r178.0<1>:f r178.0<4;1,0>:b
        mov (8|M0) r179.0<1>:f r179.0<4;1,0>:b
        mov (8|M0) r176.0<1>:f r76.0<4;1,0>:b
        mov (8|M0) r177.0<1>:f r77.0<4;1,0>:b
        mov (8|M0) r190.0<1>:f r190.0<4;1,0>:b
        mov (8|M0) r191.0<1>:f r191.0<4;1,0>:b
        mov (8|M0) r188.0<1>:f r188.0<4;1,0>:b
        mov (8|M0) r189.0<1>:f r189.0<4;1,0>:b
        mov (8|M0) r186.0<1>:f r186.0<4;1,0>:b
        mov (8|M0) r187.0<1>:f r187.0<4;1,0>:b
        mov (8|M0) r184.0<1>:f r78.0<4;1,0>:b
        mov (8|M0) r185.0<1>:f r79.0<4;1,0>:b
// The bytes are taken: fetch the row's next panels while these are multiplied.
(W&f0.0) send.ugm (16|M0) r72 r22 null:0 a0.1 0x24803500 {ExBSO,A@1,$1}
// Token 0: start loading the next one, then multiply. Words 1, 0, 2, 3 in that order, high byte first.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 1:w
        sync.nop null {A@1}
        sync.allrd ($8,$9,$10,$11)
(W)     add (16|M0) r4.0<1>:ud r4.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r6.0<1>:ud r6.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r8.0<1>:ud r8.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r10.0<1>:ud r10.0<1;1,0>:ud r29.4<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r128 r4 null:0 a0.0 0x24803500 {ExBSO,$12}
(W&f1.0) send.ugm (16|M0) r136 r6 null:0 a0.0 0x24803500 {ExBSO,$13}
(W&f1.0) send.ugm (16|M0) r144 r8 null:0 a0.0 0x24803500 {ExBSO,$14}
(W&f1.0) send.ugm (16|M0) r152 r10 null:0 a0.0 0x24803500 {ExBSO,$15}
        sync.allwr ($8,$9,$10,$11)
        mul (8|M0) acc0.0<1>:f r110.0<1;1,0>:f r46.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r111.0<1;1,0>:f r47.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r44.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r106.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r118.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r55.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r114.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r126.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r60.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r122.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r57.0<1>:f
        mad (8|M0) r200.0<1>:f r200.0<1;0>:f acc0.0<1;0>:f r24.0<1>:f
        mad (8|M0) r201.0<1>:f r201.0<1;0>:f acc1.0<1;0>:f r25.0<1>:f
        mul (8|M0) acc0.0<1>:f r174.0<1;1,0>:f r46.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r175.0<1;1,0>:f r47.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r44.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r173.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r166.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r167.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r165.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r182.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r183.0<1;0>:f r55.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r181.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r178.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r179.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r190.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r191.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r60.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r189.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r186.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r187.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r57.0<1>:f
        mad (8|M0) r202.0<1>:f r202.0<1;0>:f acc0.0<1;0>:f r26.0<1>:f
        mad (8|M0) r203.0<1>:f r203.0<1;0>:f acc1.0<1;0>:f r27.0<1>:f
        sync.nop null {A@1}
(W&~f1.0) jmpi Lnext
// Token 1: start loading the next one, then multiply. Words 1, 0, 2, 3 in that order, high byte first.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 2:w
        sync.nop null {A@1}
        sync.allrd ($12,$13,$14,$15)
(W)     add (16|M0) r4.0<1>:ud r4.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r6.0<1>:ud r6.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r8.0<1>:ud r8.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r10.0<1>:ud r10.0<1;1,0>:ud r29.4<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r32 r4 null:0 a0.0 0x24803500 {ExBSO,$8}
(W&f1.0) send.ugm (16|M0) r40 r6 null:0 a0.0 0x24803500 {ExBSO,$9}
(W&f1.0) send.ugm (16|M0) r48 r8 null:0 a0.0 0x24803500 {ExBSO,$10}
(W&f1.0) send.ugm (16|M0) r56 r10 null:0 a0.0 0x24803500 {ExBSO,$11}
        sync.allwr ($12,$13,$14,$15)
        mul (8|M0) acc0.0<1>:f r110.0<1;1,0>:f r142.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r111.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r106.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r118.0<1;0>:f r150.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r151.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r148.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r149.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r114.0<1;0>:f r146.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r147.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r144.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r145.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r126.0<1;0>:f r158.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r159.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r156.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r157.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r122.0<1;0>:f r154.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r155.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r152.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r153.0<1>:f
        mad (8|M0) r204.0<1>:f r204.0<1;0>:f acc0.0<1;0>:f r24.0<1>:f
        mad (8|M0) r205.0<1>:f r205.0<1;0>:f acc1.0<1;0>:f r25.0<1>:f
        mul (8|M0) acc0.0<1>:f r174.0<1;1,0>:f r142.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r175.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r173.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r166.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r167.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r165.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r182.0<1;0>:f r150.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r183.0<1;0>:f r151.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r148.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r181.0<1;0>:f r149.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r178.0<1;0>:f r146.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r179.0<1;0>:f r147.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r144.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r145.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r190.0<1;0>:f r158.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r191.0<1;0>:f r159.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r156.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r189.0<1;0>:f r157.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r186.0<1;0>:f r154.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r187.0<1;0>:f r155.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r152.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r153.0<1>:f
        mad (8|M0) r206.0<1>:f r206.0<1;0>:f acc0.0<1;0>:f r26.0<1>:f
        mad (8|M0) r207.0<1>:f r207.0<1;0>:f acc1.0<1;0>:f r27.0<1>:f
        sync.nop null {A@1}
(W&~f1.0) jmpi Lnext
// Token 2: start loading the next one, then multiply. Words 1, 0, 2, 3 in that order, high byte first.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 3:w
        sync.nop null {A@1}
        sync.allrd ($8,$9,$10,$11)
(W)     add (16|M0) r4.0<1>:ud r4.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r6.0<1>:ud r6.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r8.0<1>:ud r8.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r10.0<1>:ud r10.0<1;1,0>:ud r29.4<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r128 r4 null:0 a0.0 0x24803500 {ExBSO,$12}
(W&f1.0) send.ugm (16|M0) r136 r6 null:0 a0.0 0x24803500 {ExBSO,$13}
(W&f1.0) send.ugm (16|M0) r144 r8 null:0 a0.0 0x24803500 {ExBSO,$14}
(W&f1.0) send.ugm (16|M0) r152 r10 null:0 a0.0 0x24803500 {ExBSO,$15}
        sync.allwr ($8,$9,$10,$11)
        mul (8|M0) acc0.0<1>:f r110.0<1;1,0>:f r46.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r111.0<1;1,0>:f r47.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r44.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r106.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r118.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r55.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r114.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r126.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r60.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r122.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r57.0<1>:f
        mad (8|M0) r208.0<1>:f r208.0<1;0>:f acc0.0<1;0>:f r24.0<1>:f
        mad (8|M0) r209.0<1>:f r209.0<1;0>:f acc1.0<1;0>:f r25.0<1>:f
        mul (8|M0) acc0.0<1>:f r174.0<1;1,0>:f r46.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r175.0<1;1,0>:f r47.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r44.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r173.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r166.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r167.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r165.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r182.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r183.0<1;0>:f r55.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r181.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r178.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r179.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r190.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r191.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r60.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r189.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r186.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r187.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r57.0<1>:f
        mad (8|M0) r210.0<1>:f r210.0<1;0>:f acc0.0<1;0>:f r26.0<1>:f
        mad (8|M0) r211.0<1>:f r211.0<1;0>:f acc1.0<1;0>:f r27.0<1>:f
        sync.nop null {A@1}
(W&~f1.0) jmpi Lnext
// Token 3: start loading the next one, then multiply. Words 1, 0, 2, 3 in that order, high byte first.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 4:w
        sync.nop null {A@1}
        sync.allrd ($12,$13,$14,$15)
(W)     add (16|M0) r4.0<1>:ud r4.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r6.0<1>:ud r6.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r8.0<1>:ud r8.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r10.0<1>:ud r10.0<1;1,0>:ud r29.4<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r32 r4 null:0 a0.0 0x24803500 {ExBSO,$8}
(W&f1.0) send.ugm (16|M0) r40 r6 null:0 a0.0 0x24803500 {ExBSO,$9}
(W&f1.0) send.ugm (16|M0) r48 r8 null:0 a0.0 0x24803500 {ExBSO,$10}
(W&f1.0) send.ugm (16|M0) r56 r10 null:0 a0.0 0x24803500 {ExBSO,$11}
        sync.allwr ($12,$13,$14,$15)
        mul (8|M0) acc0.0<1>:f r110.0<1;1,0>:f r142.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r111.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r106.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r118.0<1;0>:f r150.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r151.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r148.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r149.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r114.0<1;0>:f r146.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r147.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r144.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r145.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r126.0<1;0>:f r158.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r159.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r156.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r157.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r122.0<1;0>:f r154.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r155.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r152.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r153.0<1>:f
        mad (8|M0) r212.0<1>:f r212.0<1;0>:f acc0.0<1;0>:f r24.0<1>:f
        mad (8|M0) r213.0<1>:f r213.0<1;0>:f acc1.0<1;0>:f r25.0<1>:f
        mul (8|M0) acc0.0<1>:f r174.0<1;1,0>:f r142.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r175.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r173.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r166.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r167.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r165.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r182.0<1;0>:f r150.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r183.0<1;0>:f r151.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r148.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r181.0<1;0>:f r149.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r178.0<1;0>:f r146.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r179.0<1;0>:f r147.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r144.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r145.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r190.0<1;0>:f r158.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r191.0<1;0>:f r159.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r156.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r189.0<1;0>:f r157.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r186.0<1;0>:f r154.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r187.0<1;0>:f r155.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r152.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r153.0<1>:f
        mad (8|M0) r214.0<1>:f r214.0<1;0>:f acc0.0<1;0>:f r26.0<1>:f
        mad (8|M0) r215.0<1>:f r215.0<1;0>:f acc1.0<1;0>:f r27.0<1>:f
        sync.nop null {A@1}
(W&~f1.0) jmpi Lnext
// Token 4: start loading the next one, then multiply. Words 1, 0, 2, 3 in that order, high byte first.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 5:w
        sync.nop null {A@1}
        sync.allrd ($8,$9,$10,$11)
(W)     add (16|M0) r4.0<1>:ud r4.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r6.0<1>:ud r6.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r8.0<1>:ud r8.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r10.0<1>:ud r10.0<1;1,0>:ud r29.4<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r128 r4 null:0 a0.0 0x24803500 {ExBSO,$12}
(W&f1.0) send.ugm (16|M0) r136 r6 null:0 a0.0 0x24803500 {ExBSO,$13}
(W&f1.0) send.ugm (16|M0) r144 r8 null:0 a0.0 0x24803500 {ExBSO,$14}
(W&f1.0) send.ugm (16|M0) r152 r10 null:0 a0.0 0x24803500 {ExBSO,$15}
        sync.allwr ($8,$9,$10,$11)
        mul (8|M0) acc0.0<1>:f r110.0<1;1,0>:f r46.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r111.0<1;1,0>:f r47.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r44.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r106.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r118.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r55.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r114.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r126.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r60.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r122.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r57.0<1>:f
        mad (8|M0) r216.0<1>:f r216.0<1;0>:f acc0.0<1;0>:f r24.0<1>:f
        mad (8|M0) r217.0<1>:f r217.0<1;0>:f acc1.0<1;0>:f r25.0<1>:f
        mul (8|M0) acc0.0<1>:f r174.0<1;1,0>:f r46.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r175.0<1;1,0>:f r47.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r44.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r173.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r166.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r167.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r165.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r182.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r183.0<1;0>:f r55.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r181.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r178.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r179.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r190.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r191.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r60.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r189.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r186.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r187.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r57.0<1>:f
        mad (8|M0) r218.0<1>:f r218.0<1;0>:f acc0.0<1;0>:f r26.0<1>:f
        mad (8|M0) r219.0<1>:f r219.0<1;0>:f acc1.0<1;0>:f r27.0<1>:f
        sync.nop null {A@1}
(W&~f1.0) jmpi Lnext
// Token 5: start loading the next one, then multiply. Words 1, 0, 2, 3 in that order, high byte first.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 6:w
        sync.nop null {A@1}
        sync.allrd ($12,$13,$14,$15)
(W)     add (16|M0) r4.0<1>:ud r4.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r6.0<1>:ud r6.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r8.0<1>:ud r8.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r10.0<1>:ud r10.0<1;1,0>:ud r29.4<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r32 r4 null:0 a0.0 0x24803500 {ExBSO,$8}
(W&f1.0) send.ugm (16|M0) r40 r6 null:0 a0.0 0x24803500 {ExBSO,$9}
(W&f1.0) send.ugm (16|M0) r48 r8 null:0 a0.0 0x24803500 {ExBSO,$10}
(W&f1.0) send.ugm (16|M0) r56 r10 null:0 a0.0 0x24803500 {ExBSO,$11}
        sync.allwr ($12,$13,$14,$15)
        mul (8|M0) acc0.0<1>:f r110.0<1;1,0>:f r142.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r111.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r106.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r118.0<1;0>:f r150.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r151.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r148.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r149.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r114.0<1;0>:f r146.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r147.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r144.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r145.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r126.0<1;0>:f r158.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r159.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r156.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r157.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r122.0<1;0>:f r154.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r155.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r152.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r153.0<1>:f
        mad (8|M0) r220.0<1>:f r220.0<1;0>:f acc0.0<1;0>:f r24.0<1>:f
        mad (8|M0) r221.0<1>:f r221.0<1;0>:f acc1.0<1;0>:f r25.0<1>:f
        mul (8|M0) acc0.0<1>:f r174.0<1;1,0>:f r142.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r175.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r173.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r166.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r167.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r165.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r182.0<1;0>:f r150.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r183.0<1;0>:f r151.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r148.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r181.0<1;0>:f r149.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r178.0<1;0>:f r146.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r179.0<1;0>:f r147.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r144.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r145.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r190.0<1;0>:f r158.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r191.0<1;0>:f r159.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r156.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r189.0<1;0>:f r157.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r186.0<1;0>:f r154.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r187.0<1;0>:f r155.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r152.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r153.0<1>:f
        mad (8|M0) r222.0<1>:f r222.0<1;0>:f acc0.0<1;0>:f r26.0<1>:f
        mad (8|M0) r223.0<1>:f r223.0<1;0>:f acc1.0<1;0>:f r27.0<1>:f
        sync.nop null {A@1}
(W&~f1.0) jmpi Lnext
// Token 6: start loading the next one, then multiply. Words 1, 0, 2, 3 in that order, high byte first.
(W)     cmp (16|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 7:w
        sync.nop null {A@1}
        sync.allrd ($8,$9,$10,$11)
(W)     add (16|M0) r4.0<1>:ud r4.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r6.0<1>:ud r6.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r8.0<1>:ud r8.0<1;1,0>:ud r29.4<0;1,0>:ud
(W)     add (16|M0) r10.0<1>:ud r10.0<1;1,0>:ud r29.4<0;1,0>:ud
        sync.nop null {A@1}
(W&f1.0) send.ugm (16|M0) r128 r4 null:0 a0.0 0x24803500 {ExBSO,$12}
(W&f1.0) send.ugm (16|M0) r136 r6 null:0 a0.0 0x24803500 {ExBSO,$13}
(W&f1.0) send.ugm (16|M0) r144 r8 null:0 a0.0 0x24803500 {ExBSO,$14}
(W&f1.0) send.ugm (16|M0) r152 r10 null:0 a0.0 0x24803500 {ExBSO,$15}
        sync.allwr ($8,$9,$10,$11)
        mul (8|M0) acc0.0<1>:f r110.0<1;1,0>:f r46.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r111.0<1;1,0>:f r47.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r44.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r106.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r118.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r55.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r114.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r126.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r60.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r122.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r57.0<1>:f
        mad (8|M0) r224.0<1>:f r224.0<1;0>:f acc0.0<1;0>:f r24.0<1>:f
        mad (8|M0) r225.0<1>:f r225.0<1;0>:f acc1.0<1;0>:f r25.0<1>:f
        mul (8|M0) acc0.0<1>:f r174.0<1;1,0>:f r46.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r175.0<1;1,0>:f r47.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r44.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r173.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r166.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r167.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r165.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r182.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r183.0<1;0>:f r55.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r181.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r178.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r179.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r190.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r191.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r60.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r189.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r186.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r187.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r57.0<1>:f
        mad (8|M0) r226.0<1>:f r226.0<1;0>:f acc0.0<1;0>:f r26.0<1>:f
        mad (8|M0) r227.0<1>:f r227.0<1;0>:f acc1.0<1;0>:f r27.0<1>:f
        sync.nop null {A@1}
(W&~f1.0) jmpi Lnext
// Token 7: start loading the next one, then multiply. Words 1, 0, 2, 3 in that order, high byte first.
        sync.allwr ($12,$13,$14,$15)
        mul (8|M0) acc0.0<1>:f r110.0<1;1,0>:f r142.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r111.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r106.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r118.0<1;0>:f r150.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r151.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r148.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r149.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r114.0<1;0>:f r146.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r147.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r144.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r145.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r126.0<1;0>:f r158.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r159.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r156.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r157.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r122.0<1;0>:f r154.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r155.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r152.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r153.0<1>:f
        mad (8|M0) r228.0<1>:f r228.0<1;0>:f acc0.0<1;0>:f r24.0<1>:f
        mad (8|M0) r229.0<1>:f r229.0<1;0>:f acc1.0<1;0>:f r25.0<1>:f
        mul (8|M0) acc0.0<1>:f r174.0<1;1,0>:f r142.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r175.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r173.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r166.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r167.0<1;0>:f r135.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r165.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r182.0<1;0>:f r150.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r183.0<1;0>:f r151.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r148.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r181.0<1;0>:f r149.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r178.0<1;0>:f r146.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r179.0<1;0>:f r147.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r144.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r145.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r190.0<1;0>:f r158.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r191.0<1;0>:f r159.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r156.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r189.0<1;0>:f r157.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r186.0<1;0>:f r154.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r187.0<1;0>:f r155.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r152.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r153.0<1>:f
        mad (8|M0) r230.0<1>:f r230.0<1;0>:f acc0.0<1;0>:f r26.0<1>:f
        mad (8|M0) r231.0<1>:f r231.0<1;0>:f acc1.0<1;0>:f r27.0<1>:f
        sync.nop null {A@1}
Lnext:
        sync.nop null {A@1}
(W&f0.0) jmpi Lstep
// Add the lanes in pairs: ((0+1)+(2+3))+((4+5)+(6+7)) of each half, then the two halves. One store of two rows a token.
(W)     add (1|M0) r32.0<1>:f r200.0<0;1,0>:f r200.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r200.2<0;1,0>:f r200.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r200.4<0;1,0>:f r200.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r200.6<0;1,0>:f r200.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r201.0<0;1,0>:f r201.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r201.2<0;1,0>:f r201.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r201.4<0;1,0>:f r201.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r201.6<0;1,0>:f r201.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.0<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     add (1|M0) r32.0<1>:f r202.0<0;1,0>:f r202.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r202.2<0;1,0>:f r202.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r202.4<0;1,0>:f r202.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r202.6<0;1,0>:f r202.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r203.0<0;1,0>:f r203.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r203.2<0;1,0>:f r203.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r203.4<0;1,0>:f r203.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r203.6<0;1,0>:f r203.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.1<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r31 r34:1 a0.3 0x22009504 {ExBSO,A@1,$0}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 1:w
        sync.nop null {A@1}
        sync.allrd ($0)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud r29.5<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r32.0<1>:f r204.0<0;1,0>:f r204.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r204.2<0;1,0>:f r204.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r204.4<0;1,0>:f r204.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r204.6<0;1,0>:f r204.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r205.0<0;1,0>:f r205.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r205.2<0;1,0>:f r205.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r205.4<0;1,0>:f r205.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r205.6<0;1,0>:f r205.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.0<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     add (1|M0) r32.0<1>:f r206.0<0;1,0>:f r206.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r206.2<0;1,0>:f r206.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r206.4<0;1,0>:f r206.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r206.6<0;1,0>:f r206.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r207.0<0;1,0>:f r207.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r207.2<0;1,0>:f r207.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r207.4<0;1,0>:f r207.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r207.6<0;1,0>:f r207.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.1<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r31 r34:1 a0.3 0x22009504 {ExBSO,A@1,$1}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 2:w
        sync.nop null {A@1}
        sync.allrd ($1)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud r29.5<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r32.0<1>:f r208.0<0;1,0>:f r208.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r208.2<0;1,0>:f r208.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r208.4<0;1,0>:f r208.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r208.6<0;1,0>:f r208.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r209.0<0;1,0>:f r209.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r209.2<0;1,0>:f r209.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r209.4<0;1,0>:f r209.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r209.6<0;1,0>:f r209.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.0<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     add (1|M0) r32.0<1>:f r210.0<0;1,0>:f r210.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r210.2<0;1,0>:f r210.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r210.4<0;1,0>:f r210.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r210.6<0;1,0>:f r210.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r211.0<0;1,0>:f r211.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r211.2<0;1,0>:f r211.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r211.4<0;1,0>:f r211.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r211.6<0;1,0>:f r211.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.1<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r31 r34:1 a0.3 0x22009504 {ExBSO,A@1,$2}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 3:w
        sync.nop null {A@1}
        sync.allrd ($2)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud r29.5<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r32.0<1>:f r212.0<0;1,0>:f r212.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r212.2<0;1,0>:f r212.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r212.4<0;1,0>:f r212.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r212.6<0;1,0>:f r212.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r213.0<0;1,0>:f r213.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r213.2<0;1,0>:f r213.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r213.4<0;1,0>:f r213.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r213.6<0;1,0>:f r213.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.0<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     add (1|M0) r32.0<1>:f r214.0<0;1,0>:f r214.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r214.2<0;1,0>:f r214.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r214.4<0;1,0>:f r214.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r214.6<0;1,0>:f r214.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r215.0<0;1,0>:f r215.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r215.2<0;1,0>:f r215.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r215.4<0;1,0>:f r215.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r215.6<0;1,0>:f r215.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.1<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r31 r34:1 a0.3 0x22009504 {ExBSO,A@1,$3}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 4:w
        sync.nop null {A@1}
        sync.allrd ($3)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud r29.5<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r32.0<1>:f r216.0<0;1,0>:f r216.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r216.2<0;1,0>:f r216.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r216.4<0;1,0>:f r216.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r216.6<0;1,0>:f r216.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r217.0<0;1,0>:f r217.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r217.2<0;1,0>:f r217.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r217.4<0;1,0>:f r217.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r217.6<0;1,0>:f r217.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.0<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     add (1|M0) r32.0<1>:f r218.0<0;1,0>:f r218.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r218.2<0;1,0>:f r218.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r218.4<0;1,0>:f r218.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r218.6<0;1,0>:f r218.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r219.0<0;1,0>:f r219.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r219.2<0;1,0>:f r219.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r219.4<0;1,0>:f r219.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r219.6<0;1,0>:f r219.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.1<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r31 r34:1 a0.3 0x22009504 {ExBSO,A@1,$4}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 5:w
        sync.nop null {A@1}
        sync.allrd ($4)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud r29.5<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r32.0<1>:f r220.0<0;1,0>:f r220.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r220.2<0;1,0>:f r220.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r220.4<0;1,0>:f r220.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r220.6<0;1,0>:f r220.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r221.0<0;1,0>:f r221.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r221.2<0;1,0>:f r221.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r221.4<0;1,0>:f r221.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r221.6<0;1,0>:f r221.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.0<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     add (1|M0) r32.0<1>:f r222.0<0;1,0>:f r222.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r222.2<0;1,0>:f r222.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r222.4<0;1,0>:f r222.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r222.6<0;1,0>:f r222.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r223.0<0;1,0>:f r223.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r223.2<0;1,0>:f r223.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r223.4<0;1,0>:f r223.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r223.6<0;1,0>:f r223.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.1<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r31 r34:1 a0.3 0x22009504 {ExBSO,A@1,$5}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 6:w
        sync.nop null {A@1}
        sync.allrd ($5)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud r29.5<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r32.0<1>:f r224.0<0;1,0>:f r224.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r224.2<0;1,0>:f r224.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r224.4<0;1,0>:f r224.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r224.6<0;1,0>:f r224.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r225.0<0;1,0>:f r225.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r225.2<0;1,0>:f r225.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r225.4<0;1,0>:f r225.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r225.6<0;1,0>:f r225.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.0<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     add (1|M0) r32.0<1>:f r226.0<0;1,0>:f r226.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r226.2<0;1,0>:f r226.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r226.4<0;1,0>:f r226.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r226.6<0;1,0>:f r226.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r227.0<0;1,0>:f r227.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r227.2<0;1,0>:f r227.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r227.4<0;1,0>:f r227.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r227.6<0;1,0>:f r227.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.1<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r31 r34:1 a0.3 0x22009504 {ExBSO,A@1,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 7:w
        sync.nop null {A@1}
        sync.allrd ($6)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud r29.5<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r32.0<1>:f r228.0<0;1,0>:f r228.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r228.2<0;1,0>:f r228.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r228.4<0;1,0>:f r228.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r228.6<0;1,0>:f r228.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r229.0<0;1,0>:f r229.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r229.2<0;1,0>:f r229.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r229.4<0;1,0>:f r229.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r229.6<0;1,0>:f r229.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.0<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     add (1|M0) r32.0<1>:f r230.0<0;1,0>:f r230.1<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r230.2<0;1,0>:f r230.3<0;1,0>:f
(W)     add (1|M0) r32.2<1>:f r230.4<0;1,0>:f r230.5<0;1,0>:f
(W)     add (1|M0) r32.3<1>:f r230.6<0;1,0>:f r230.7<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r231.0<0;1,0>:f r231.1<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r231.2<0;1,0>:f r231.3<0;1,0>:f
(W)     add (1|M0) r33.2<1>:f r231.4<0;1,0>:f r231.5<0;1,0>:f
(W)     add (1|M0) r33.3<1>:f r231.6<0;1,0>:f r231.7<0;1,0>:f
(W)     add (1|M0) r32.4<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {F@7}
(W)     add (1|M0) r32.5<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {F@6}
(W)     add (1|M0) r33.4<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {F@5}
(W)     add (1|M0) r33.5<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {F@4}
(W)     add (1|M0) r32.6<1>:f r32.4<0;1,0>:f r32.5<0;1,0>:f {F@3}
(W)     add (1|M0) r33.6<1>:f r33.4<0;1,0>:f r33.5<0;1,0>:f {F@2}
(W)     add (1|M0) r34.1<1>:f r32.6<0;1,0>:f r33.6<0;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r31 r34:1 a0.3 0x22009504 {ExBSO,A@1,$7}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.2<0;1,0>:ud 8:w
        sync.nop null {A@1}
        sync.allrd ($7)
(W&~f1.0) jmpi Lend
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud r29.5<0;1,0>:ud
        sync.nop null {A@1}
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
