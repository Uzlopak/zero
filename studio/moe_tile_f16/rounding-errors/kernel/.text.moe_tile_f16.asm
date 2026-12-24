// FP16 activations of every expert's list, in tiles for the matrix engine, and in the same tiles what the rounding dropped (argument 10).
// Only for plain values (swiglu 0), a divisor that is a power of two and k a multiple of 256; tiles as in shaders/qwen4/moe/moe_tile_f16.cl.
// Grid: (experts, tiles of the longest list, 1), eight SIMD8 threads a group; thread s takes steps s, s + 8, ... of 32 channels.
// Arguments: k r2.4, list capacity r2.5, divisor r2.6, order's view offset r3.0; surfaces x r3.1, counts r3.3, order r3.4, starts r3.5,
// tiles r3.6, errors r3.7. No jump depends on the thread, so that threads can run in pairs.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0}
(W)     mov (8|M0)               r126.0<1>:ud  r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop null {$0.dst}
// r5.0 is the tile's first entry, r6.0 the list's length. A tile past its end has nothing to do.
(W)     mov (1|M0) a0.0<1>:ud r3.3<0;1,0>:ud {A@1}
(W)     shl (1|M0) r5.0<1>:ud r0.6<0;1,0>:ud 3:w
(W)     shl (1|M0) r4.0<1>:ud r0.1<0;1,0>:ud 2:w
(W)     send.ugm (1|M0) r6 r4 null:0 a0.0 0x22108500 {ExBSO,A@1,$1}
        sync.nop null {$1.dst}
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r5.0<0;1,0>:ud r6.0<0;1,0>:ud
(W&f1.0) jmpi LEnd
// r10: the tile's eight list entries; r8.0: where the list's tiles start, in entries.
(W)     mov (1|M0) a0.0<1>:ud r3.4<0;1,0>:ud
(W)     mul (1|M0) r7.0<1>:ud r0.1<0;1,0>:ud r2.10<0;1,0>:uw
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud r5.0<0;1,0>:ud {I@1}
(W)     shl (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 2:w {I@1}
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r10 r7 null:0 a0.0 0x2210C500 {ExBSO,A@1,$2}
(W)     mov (1|M0) a0.0<1>:ud r3.5<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r8 r4 null:0 a0.0 0x22108500 {ExBSO,A@1,$3}
// Entries past the end repeat the last live one: r9.0 live entries (1..8), the last at byte 320 + 4 * (live - 1).
(W)     add (1|M0) r9.0<1>:d r6.0<0;1,0>:d -r5.0<0;1,0>:d
(W)     sel (1|M0) (lt)f0.0 r9.0<1>:ud r9.0<0;1,0>:ud 8:ud {I@1}
(W)     shl (1|M0) r9.1<1>:ud r9.0<0;1,0>:ud 2:w {I@1}
(W)     add (1|M0) a0.8<1>:uw r9.2<0;1,0>:uw 316:uw {I@1}
(W)     mov (8|M0) r11.0<1>:uw 0x76543210:uv
        sync.nop null {$2.dst}
(W)     mov (1|M0) r9.3<1>:ud r[a0.8]<0;1,0>:ud {A@1}
(W)     cmp (8|M0) (ge)f0.0 null<1>:uw r11.0<1;1,0>:uw r9.0<0;1,0>:uw {I@2}
(W&f0.0) mov (8|M0) r10.0<1>:ud r9.3<0;1,0>:ud {I@1}
// Their rows of x, in bytes: entry / divisor * k * 4.
(W)     fbl (1|M0) r9.4<1>:ud r2.6<0;1,0>:ud
(W)     shr (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r9.4<0;1,0>:ud {I@1}
(W)     mul (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r2.8<0;1,0>:uw {I@1}
(W)     shl (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 2:w {I@1}
// Thread s starts at step s: 128 bytes a step in a row of x, 512 in a tile. r12.2 counts the thread's steps.
(W)     mov (1|M0) r12.0<1>:ud r0.8<0;1,0>:ub
(W)     shr (1|M0) r12.2<1>:ud r2.4<0;1,0>:ud 8:w
(W)     shl (1|M0) r12.1<1>:ud r12.0<0;1,0>:ud 7:w {I@2}
(W)     add (1|M0) r112.0<1>:ud r10.0<0;1,0>:ud r12.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r113.0<1>:ud r10.1<0;1,0>:ud r12.1<0;1,0>:ud
(W)     add (1|M0) r114.0<1>:ud r10.2<0;1,0>:ud r12.1<0;1,0>:ud
(W)     add (1|M0) r115.0<1>:ud r10.3<0;1,0>:ud r12.1<0;1,0>:ud
(W)     add (1|M0) r116.0<1>:ud r10.4<0;1,0>:ud r12.1<0;1,0>:ud
(W)     add (1|M0) r117.0<1>:ud r10.5<0;1,0>:ud r12.1<0;1,0>:ud
(W)     add (1|M0) r118.0<1>:ud r10.6<0;1,0>:ud r12.1<0;1,0>:ud
(W)     add (1|M0) r119.0<1>:ud r10.7<0;1,0>:ud r12.1<0;1,0>:ud
        sync.nop null {$3.dst}
(W)     add (1|M0) r120.0<1>:ud r8.0<0;1,0>:ud r5.0<0;1,0>:ud
(W)     mul (1|M0) r120.0<1>:ud r120.0<0;1,0>:ud r2.8<0;1,0>:uw {I@1}
(W)     shl (1|M0) r120.0<1>:ud r120.0<0;1,0>:ud 1:w {I@1}
(W)     shl (1|M0) r12.1<1>:ud r12.0<0;1,0>:ud 9:w
(W)     add (1|M0) r120.0<1>:ud r120.0<0;1,0>:ud r12.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r121.0<1>:ud r120.0<0;1,0>:ud 256:uw {I@1}
(W)     mov (1|M0) a0.0<1>:ud r3.1<0;1,0>:ud
(W)     mov (1|M0) a0.1<1>:ud r3.6<0;1,0>:ud
(W)     mov (1|M0) a0.2<1>:ud r3.7<0;1,0>:ud
// The first step's 32 channels of the eight entries, four registers each.
(W)     send.ugm (1|M0) r16 r112 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r20 r113 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r24 r114 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r28 r115 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r32 r116 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r36 r117 null:0 a0.0 0x2240E500 {ExBSO,$5}
(W)     send.ugm (1|M0) r40 r118 null:0 a0.0 0x2240E500 {ExBSO,$6}
(W)     send.ugm (1|M0) r44 r119 null:0 a0.0 0x2240E500 {ExBSO,$7}
LStep:
        sync.allrd ($8,$9,$10,$11)
// FP16 values, eight at a time (a 16-wide conversion to packed FP16 gives a wrong first half): an entry's channels 0..15 are one register of
// the low operand (r48..55), 16..31 one of the high (r56..63).
(W)     mov (8|M0) r48.0<1>:hf r16.0<1;1,0>:f {$0.dst}
(W)     mov (8|M0) r48.8<1>:hf r17.0<1;1,0>:f
(W)     mov (8|M0) r56.0<1>:hf r18.0<1;1,0>:f
(W)     mov (8|M0) r56.8<1>:hf r19.0<1;1,0>:f
(W)     mov (8|M0) r49.0<1>:hf r20.0<1;1,0>:f {$1.dst}
(W)     mov (8|M0) r49.8<1>:hf r21.0<1;1,0>:f
(W)     mov (8|M0) r57.0<1>:hf r22.0<1;1,0>:f
(W)     mov (8|M0) r57.8<1>:hf r23.0<1;1,0>:f
(W)     mov (8|M0) r50.0<1>:hf r24.0<1;1,0>:f {$2.dst}
(W)     mov (8|M0) r50.8<1>:hf r25.0<1;1,0>:f
(W)     mov (8|M0) r58.0<1>:hf r26.0<1;1,0>:f
(W)     mov (8|M0) r58.8<1>:hf r27.0<1;1,0>:f
(W)     mov (8|M0) r51.0<1>:hf r28.0<1;1,0>:f {$3.dst}
(W)     mov (8|M0) r51.8<1>:hf r29.0<1;1,0>:f
(W)     mov (8|M0) r59.0<1>:hf r30.0<1;1,0>:f
(W)     mov (8|M0) r59.8<1>:hf r31.0<1;1,0>:f
(W)     mov (8|M0) r52.0<1>:hf r32.0<1;1,0>:f {$4.dst}
(W)     mov (8|M0) r52.8<1>:hf r33.0<1;1,0>:f
(W)     mov (8|M0) r60.0<1>:hf r34.0<1;1,0>:f
(W)     mov (8|M0) r60.8<1>:hf r35.0<1;1,0>:f
(W)     mov (8|M0) r53.0<1>:hf r36.0<1;1,0>:f {$5.dst}
(W)     mov (8|M0) r53.8<1>:hf r37.0<1;1,0>:f
(W)     mov (8|M0) r61.0<1>:hf r38.0<1;1,0>:f
(W)     mov (8|M0) r61.8<1>:hf r39.0<1;1,0>:f
(W)     mov (8|M0) r54.0<1>:hf r40.0<1;1,0>:f {$6.dst}
(W)     mov (8|M0) r54.8<1>:hf r41.0<1;1,0>:f
(W)     mov (8|M0) r62.0<1>:hf r42.0<1;1,0>:f
(W)     mov (8|M0) r62.8<1>:hf r43.0<1;1,0>:f
(W)     mov (8|M0) r55.0<1>:hf r44.0<1;1,0>:f {$7.dst}
(W)     mov (8|M0) r55.8<1>:hf r45.0<1;1,0>:f
(W)     mov (8|M0) r63.0<1>:hf r46.0<1;1,0>:f
(W)     mov (8|M0) r63.8<1>:hf r47.0<1;1,0>:f
// What the rounding dropped, exact in FP32: r80..111.
(W)     mov (16|M0) r80.0<1>:f r48.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r82.0<1>:f r56.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r84.0<1>:f r49.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r86.0<1>:f r57.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r88.0<1>:f r50.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r90.0<1>:f r58.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r92.0<1>:f r51.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r94.0<1>:f r59.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r96.0<1>:f r52.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r98.0<1>:f r60.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r100.0<1>:f r53.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r102.0<1>:f r61.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r104.0<1>:f r54.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r106.0<1>:f r62.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r108.0<1>:f r55.0<1;1,0>:hf {F@7}
(W)     mov (16|M0) r110.0<1>:f r63.0<1;1,0>:hf {F@7}
(W)     add (16|M0) r80.0<1>:f r16.0<1;1,0>:f -r80.0<1;1,0>:f {F@7}
(W)     add (16|M0) r82.0<1>:f r18.0<1;1,0>:f -r82.0<1;1,0>:f {F@7}
(W)     add (16|M0) r84.0<1>:f r20.0<1;1,0>:f -r84.0<1;1,0>:f {F@7}
(W)     add (16|M0) r86.0<1>:f r22.0<1;1,0>:f -r86.0<1;1,0>:f {F@7}
(W)     add (16|M0) r88.0<1>:f r24.0<1;1,0>:f -r88.0<1;1,0>:f {F@7}
(W)     add (16|M0) r90.0<1>:f r26.0<1;1,0>:f -r90.0<1;1,0>:f {F@7}
(W)     add (16|M0) r92.0<1>:f r28.0<1;1,0>:f -r92.0<1;1,0>:f {F@7}
(W)     add (16|M0) r94.0<1>:f r30.0<1;1,0>:f -r94.0<1;1,0>:f {F@7}
(W)     add (16|M0) r96.0<1>:f r32.0<1;1,0>:f -r96.0<1;1,0>:f {F@7}
(W)     add (16|M0) r98.0<1>:f r34.0<1;1,0>:f -r98.0<1;1,0>:f {F@7}
(W)     add (16|M0) r100.0<1>:f r36.0<1;1,0>:f -r100.0<1;1,0>:f {F@7}
(W)     add (16|M0) r102.0<1>:f r38.0<1;1,0>:f -r102.0<1;1,0>:f {F@7}
(W)     add (16|M0) r104.0<1>:f r40.0<1;1,0>:f -r104.0<1;1,0>:f {F@7}
(W)     add (16|M0) r106.0<1>:f r42.0<1;1,0>:f -r106.0<1;1,0>:f {F@7}
(W)     add (16|M0) r108.0<1>:f r44.0<1;1,0>:f -r108.0<1;1,0>:f {F@7}
(W)     add (16|M0) r110.0<1>:f r46.0<1;1,0>:f -r110.0<1;1,0>:f {F@7}
// x is done with: load the thread's next step into the same registers. The last step loads nothing.
(W)     add (1|M0) (ne)f1.0 r12.2<1>:d r12.2<0;1,0>:d -1:w
(W&~f1.0) jmpi LRound
(W)     add (1|M0) r112.0<1>:ud r112.0<0;1,0>:ud 1024:uw
(W)     add (1|M0) r113.0<1>:ud r113.0<0;1,0>:ud 1024:uw
(W)     add (1|M0) r114.0<1>:ud r114.0<0;1,0>:ud 1024:uw
(W)     add (1|M0) r115.0<1>:ud r115.0<0;1,0>:ud 1024:uw
(W)     add (1|M0) r116.0<1>:ud r116.0<0;1,0>:ud 1024:uw
(W)     add (1|M0) r117.0<1>:ud r117.0<0;1,0>:ud 1024:uw
(W)     add (1|M0) r118.0<1>:ud r118.0<0;1,0>:ud 1024:uw
(W)     add (1|M0) r119.0<1>:ud r119.0<0;1,0>:ud 1024:uw
(W)     send.ugm (1|M0) r16 r112 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r20 r113 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r24 r114 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r28 r115 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r32 r116 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r36 r117 null:0 a0.0 0x2240E500 {ExBSO,$5}
(W)     send.ugm (1|M0) r40 r118 null:0 a0.0 0x2240E500 {ExBSO,$6}
(W)     send.ugm (1|M0) r44 r119 null:0 a0.0 0x2240E500 {ExBSO,$7}
LRound:
// The errors as FP16, in the values' order: r64..71 low, r72..79 high.
        sync.nop null {F@1}
(W)     mov (8|M0) r64.0<1>:hf r80.0<1;1,0>:f
(W)     mov (8|M0) r64.8<1>:hf r81.0<1;1,0>:f
(W)     mov (8|M0) r72.0<1>:hf r82.0<1;1,0>:f
(W)     mov (8|M0) r72.8<1>:hf r83.0<1;1,0>:f
(W)     mov (8|M0) r65.0<1>:hf r84.0<1;1,0>:f
(W)     mov (8|M0) r65.8<1>:hf r85.0<1;1,0>:f
(W)     mov (8|M0) r73.0<1>:hf r86.0<1;1,0>:f
(W)     mov (8|M0) r73.8<1>:hf r87.0<1;1,0>:f
(W)     mov (8|M0) r66.0<1>:hf r88.0<1;1,0>:f
(W)     mov (8|M0) r66.8<1>:hf r89.0<1;1,0>:f
(W)     mov (8|M0) r74.0<1>:hf r90.0<1;1,0>:f
(W)     mov (8|M0) r74.8<1>:hf r91.0<1;1,0>:f
(W)     mov (8|M0) r67.0<1>:hf r92.0<1;1,0>:f
(W)     mov (8|M0) r67.8<1>:hf r93.0<1;1,0>:f
(W)     mov (8|M0) r75.0<1>:hf r94.0<1;1,0>:f
(W)     mov (8|M0) r75.8<1>:hf r95.0<1;1,0>:f
(W)     mov (8|M0) r68.0<1>:hf r96.0<1;1,0>:f
(W)     mov (8|M0) r68.8<1>:hf r97.0<1;1,0>:f
(W)     mov (8|M0) r76.0<1>:hf r98.0<1;1,0>:f
(W)     mov (8|M0) r76.8<1>:hf r99.0<1;1,0>:f
(W)     mov (8|M0) r69.0<1>:hf r100.0<1;1,0>:f
(W)     mov (8|M0) r69.8<1>:hf r101.0<1;1,0>:f
(W)     mov (8|M0) r77.0<1>:hf r102.0<1;1,0>:f
(W)     mov (8|M0) r77.8<1>:hf r103.0<1;1,0>:f
(W)     mov (8|M0) r70.0<1>:hf r104.0<1;1,0>:f
(W)     mov (8|M0) r70.8<1>:hf r105.0<1;1,0>:f
(W)     mov (8|M0) r78.0<1>:hf r106.0<1;1,0>:f
(W)     mov (8|M0) r78.8<1>:hf r107.0<1;1,0>:f
(W)     mov (8|M0) r71.0<1>:hf r108.0<1;1,0>:f
(W)     mov (8|M0) r71.8<1>:hf r109.0<1;1,0>:f
(W)     mov (8|M0) r79.0<1>:hf r110.0<1;1,0>:f
(W)     mov (8|M0) r79.8<1>:hf r111.0<1;1,0>:f
(W)     send.ugm (1|M0) null r120 r48:8 a0.1 0x2200F504 {ExBSO,A@1,$8}
(W)     send.ugm (1|M0) null r121 r56:8 a0.1 0x2200F504 {ExBSO,$9}
(W)     send.ugm (1|M0) null r120 r64:8 a0.2 0x2200F504 {ExBSO,$10}
(W)     send.ugm (1|M0) null r121 r72:8 a0.2 0x2200F504 {ExBSO,$11}
        sync.allrd ($8,$9,$10,$11)
(W)     add (1|M0) r120.0<1>:ud r120.0<0;1,0>:ud 4096:uw
(W)     add (1|M0) r121.0<1>:ud r121.0<0;1,0>:ud 4096:uw
(W&f1.0) jmpi LStep
LEnd:
        sync.allrd null
        sync.allwr null
(W)     mov (8|M0)               r127.0<1>:f   r126.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1}
L10208:
(W)     mov (16|M0)              null<1>:ud    0x2B826FD4:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1873C9BB:ud                             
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
