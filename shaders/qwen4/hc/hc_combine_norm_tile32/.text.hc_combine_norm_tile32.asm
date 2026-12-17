// One group per 2048-channel row. Group x is 4 * token + stream.
// Native SIMD8 subgroup g owns channels 16*g + lane and 16*g + 8 + lane
// in each of 16 stripes spaced 128 channels apart. All offsets are bytes.
// r6.2..r7.0 hold buffer offsets and r7.1..7 hold the seven surface descriptors.
L0:
(W)     mov (8|M0) r127.0<1>:ud 0x0:ud
(W)     and (1|M0) r127.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r127.2<1>:ud r127.2<0;1,0>:ud 0x0:ud {I@1}
(W)     send.dc0 (8|M0) r5 r127 null:0 0x0 0x024844FD {A@1,$0}
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     shr (1|M0) r1.0<1>:ud r0.1<0;1,0>:ud 2:w
(W)     and (1|M0) r1.1<1>:ud r0.1<0;1,0>:ud 3:uw
(W)     shl (1|M0) r1.2<1>:ud r0.8<0;1,0>:ub 6:w
        sync.nop null {$0.dst}
(W)     mov (1|M0) a0.0<1>:ud r7.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.1<1>:ud r7.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.2<1>:ud r7.3<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.3<1>:ud r7.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.4<1>:ud r7.5<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.5<1>:ud r7.6<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.6<1>:ud r7.7<0;1,0>:ud {A@1}
(W)     mul (1|M0) r1.3<1>:ud r1.0<0;1,0>:ud r6.0<0;1,0>:uw
(W)     add (1|M0) r1.3<1>:ud r1.3<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     shl (1|M0) r1.3<1>:ud r1.3<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r1.3<1>:ud r1.3<0;1,0>:ud r6.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) r9.0<1>:ud r1.3<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r10 r9 null:0 a0.2 0x22108500 {ExBSO,A@1,$15}
(W)     shl (1|M0) r2.0<1>:ud r0.1<0;1,0>:ud 13:w
(W)     add3 (1|M0) r2.0<1>:d r2.0<0;0>:d r1.2<0;0>:d r6.2<0>:d {A@1}
(W)     shl (1|M0) r2.1<1>:ud r1.0<0;1,0>:ud 13:w
(W)     add3 (1|M0) r2.1<1>:d r2.1<0;0>:d r1.2<0;0>:d r6.3<0>:d {A@1}
(W)     shl (1|M0) r2.2<1>:ud r1.1<0;1,0>:ud 13:w
(W)     add3 (1|M0) r2.2<1>:d r2.2<0;0>:d r1.2<0;0>:d r6.5<0>:d {A@1}
// Each eight-token tile spans 128 KiB and each stream spans 32 KiB.
// Adjacent subgroups fill the two 32-byte halves of a token segment.
// Each 128-channel step advances the output by four 512-byte tiles.
(W)     shr (1|M0) r2.3<1>:ud r1.0<0;1,0>:ud 3:w
(W)     shl (1|M0) r2.3<1>:ud r2.3<0;1,0>:ud 17:w {A@1}
(W)     mad (1|M0) r2.3<1>:d r2.3<0;0>:d r1.1<0;0>:d 0x8000:uw {A@1}
(W)     and (1|M0) r2.4<1>:ud r1.0<0;1,0>:ud 7:uw
(W)     mad (1|M0) r2.3<1>:d r2.3<0;0>:d r2.4<0;0>:d 64:w {A@1}
(W)     shr (1|M0) r2.4<1>:ud r1.2<0;1,0>:ud 7:w
(W)     mad (1|M0) r2.3<1>:d r2.3<0;0>:d r2.4<0;0>:d 512:w {A@1}
(W)     and (1|M0) r2.4<1>:ud r1.2<0;1,0>:ud 64:uw
(W)     shr (1|M0) r2.4<1>:ud r2.4<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r2.3<1>:d r2.3<0;1,0>:d r2.4<0;1,0>:d {A@1}
(W)     add (1|M0) r2.4<1>:ud r2.3<0;1,0>:ud r6.6<0;1,0>:ud {A@1}
(W)     add (1|M0) r2.5<1>:ud r2.3<0;1,0>:ud r6.7<0;1,0>:ud {A@1}
(W)     shl (1|M0) r8.0<1>:ud r0.1<0;1,0>:ud 2:w
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud r7.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r16.0<1>:d r2.0<0;1,0>:d 0:w {A@1}
(W)     add (1|M0) r96.0<1>:d r2.1<0;1,0>:d 0:w {A@1}
(W)     add (1|M0) r17.0<1>:d r2.0<0;1,0>:d 512:w {A@1}
(W)     add (1|M0) r97.0<1>:d r2.1<0;1,0>:d 512:w {A@1}
(W)     add (1|M0) r18.0<1>:d r2.0<0;1,0>:d 1024:w {A@1}
(W)     add (1|M0) r98.0<1>:d r2.1<0;1,0>:d 1024:w {A@1}
(W)     add (1|M0) r19.0<1>:d r2.0<0;1,0>:d 1536:w {A@1}
(W)     add (1|M0) r99.0<1>:d r2.1<0;1,0>:d 1536:w {A@1}
(W)     add (1|M0) r20.0<1>:d r2.0<0;1,0>:d 2048:w {A@1}
(W)     add (1|M0) r100.0<1>:d r2.1<0;1,0>:d 2048:w {A@1}
(W)     add (1|M0) r21.0<1>:d r2.0<0;1,0>:d 2560:w {A@1}
(W)     add (1|M0) r101.0<1>:d r2.1<0;1,0>:d 2560:w {A@1}
(W)     add (1|M0) r22.0<1>:d r2.0<0;1,0>:d 3072:w {A@1}
(W)     add (1|M0) r102.0<1>:d r2.1<0;1,0>:d 3072:w {A@1}
(W)     add (1|M0) r23.0<1>:d r2.0<0;1,0>:d 3584:w {A@1}
(W)     add (1|M0) r103.0<1>:d r2.1<0;1,0>:d 3584:w {A@1}
(W)     add (1|M0) r24.0<1>:d r2.0<0;1,0>:d 4096:w {A@1}
(W)     add (1|M0) r104.0<1>:d r2.1<0;1,0>:d 4096:w {A@1}
(W)     add (1|M0) r25.0<1>:d r2.0<0;1,0>:d 4608:w {A@1}
(W)     add (1|M0) r105.0<1>:d r2.1<0;1,0>:d 4608:w {A@1}
(W)     add (1|M0) r26.0<1>:d r2.0<0;1,0>:d 5120:w {A@1}
(W)     add (1|M0) r106.0<1>:d r2.1<0;1,0>:d 5120:w {A@1}
(W)     add (1|M0) r27.0<1>:d r2.0<0;1,0>:d 5632:w {A@1}
(W)     add (1|M0) r107.0<1>:d r2.1<0;1,0>:d 5632:w {A@1}
(W)     add (1|M0) r28.0<1>:d r2.0<0;1,0>:d 6144:w {A@1}
(W)     add (1|M0) r108.0<1>:d r2.1<0;1,0>:d 6144:w {A@1}
(W)     add (1|M0) r29.0<1>:d r2.0<0;1,0>:d 6656:w {A@1}
(W)     add (1|M0) r109.0<1>:d r2.1<0;1,0>:d 6656:w {A@1}
(W)     add (1|M0) r30.0<1>:d r2.0<0;1,0>:d 7168:w {A@1}
(W)     add (1|M0) r110.0<1>:d r2.1<0;1,0>:d 7168:w {A@1}
(W)     add (1|M0) r31.0<1>:d r2.0<0;1,0>:d 7680:w {A@1}
(W)     add (1|M0) r111.0<1>:d r2.1<0;1,0>:d 7680:w {A@1}
        sync.nop null {$15.dst}
// Overlap the first six residual and block reads with the scalar gate.
// Reuse each pair of send IDs after its two SIMD8 updates.
(W)     send.ugm (1|M0) r32 r16 null:0 a0.0 0x2220D500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r64 r96 null:0 a0.1 0x2220D500 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) r34 r17 null:0 a0.0 0x2220D500 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) r66 r97 null:0 a0.1 0x2220D500 {ExBSO,A@1,$3}
(W)     send.ugm (1|M0) r36 r18 null:0 a0.0 0x2220D500 {ExBSO,A@1,$4}
(W)     send.ugm (1|M0) r68 r98 null:0 a0.1 0x2220D500 {ExBSO,A@1,$5}
(W)     send.ugm (1|M0) r38 r19 null:0 a0.0 0x2220D500 {ExBSO,A@1,$6}
(W)     send.ugm (1|M0) r70 r99 null:0 a0.1 0x2220D500 {ExBSO,A@1,$7}
(W)     send.ugm (1|M0) r40 r20 null:0 a0.0 0x2220D500 {ExBSO,A@1,$8}
(W)     send.ugm (1|M0) r72 r100 null:0 a0.1 0x2220D500 {ExBSO,A@1,$9}
(W)     send.ugm (1|M0) r42 r21 null:0 a0.0 0x2220D500 {ExBSO,A@1,$10}
(W)     send.ugm (1|M0) r74 r101 null:0 a0.1 0x2220D500 {ExBSO,A@1,$11}
// Preserve the split exp2 range reduction and large-divisor rescaling.
// The denominator is at least one, so it cannot be subnormal.
(W)     mul (1|M0) r11.0<1>:f r10.0<0;1,0>:f -1.442695e+00:f
(W)     rndz (1|M0) r11.0<1>:f r11.0<0;1,0>:f {F@1}
(W)     mov (1|M0) r11.1<1>:f 0xBF317200:f
(W)     mov (1|M0) r11.2<1>:f 0xB5BFBE8E:f
(W)     mad (1|M0) r11.3<1>:f -r10.0<0;0>:f r11.1<0;0>:f r11.0<0>:f {F@1}
(W)     mad (1|M0) r11.3<1>:f r11.3<0;0>:f r11.2<0;0>:f r11.0<0>:f {F@1}
(W)     mul (1|M0) r11.3<1>:f r11.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     math.exp (1|M0) r12.0<1>:f r11.0<0;1,0>:f {@1,$12}
(W)     math.exp (1|M0) r13.0<1>:f r11.3<0;1,0>:f {@1,$13}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r10.0<0;1,0>:f 105.0:f
(W)     cmp (1|M0) (lt)f0.1 null<1>:f r10.0<0;1,0>:f -105.0:f
        sync.nop null {$12.dst}
        sync.nop null {$13.dst}
(W)     mul (1|M0) r11.3<1>:f r12.0<0;1,0>:f r13.0<0;1,0>:f
(W)     add (1|M0) r11.3<1>:f r11.3<0;1,0>:f 1.0:f {F@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r11.3<0;1,0>:ud 0x64000000:ud {A@1}
(W)     mov (1|M0) r11.4<1>:f 1.0:f
(W&f1.0) mov (1|M0) r11.4<1>:f 0x2F800000:f {A@1}
(W)     mul (1|M0) r11.3<1>:f r11.3<0;1,0>:f r11.4<0;1,0>:f {F@1}
(W)     math.inv (1|M0) r12.0<1>:f r11.3<0;1,0>:f {@1,$14}
(W)     mul (1|M0) r11.0<1>:f r12.0<0;1,0>:f 2.0:f {$14.dst}
(W)     mul (1|M0) r11.0<1>:f r11.0<0;1,0>:f r11.4<0;1,0>:f {F@1}
(W&f0.0) mov (1|M0) r11.0<1>:f 2.0:f {F@1}
(W&f0.1) mov (1|M0) r11.0<1>:f 0.0:f {F@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r44 r22 null:0 a0.0 0x2220D500 {ExBSO,A@1,$12}
(W)     send.ugm (1|M0) r76 r102 null:0 a0.1 0x2220D500 {ExBSO,A@1,$13}
(W)     send.ugm (1|M0) r46 r23 null:0 a0.0 0x2220D500 {ExBSO,A@1,$14}
(W)     send.ugm (1|M0) r78 r103 null:0 a0.1 0x2220D500 {ExBSO,A@1,$15}
        sync.nop null {$0.dst}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r64.0<1;0>:f r11.0<0>:f {Compacted,$1.dst}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r65.0<1;0>:f r11.0<0>:f {Compacted}
(W)     send.ugm (1|M0) r48 r24 null:0 a0.0 0x2220D500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r80 r104 null:0 a0.1 0x2220D500 {ExBSO,A@1,$1}
        sync.nop null {$2.dst}
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r66.0<1;0>:f r11.0<0>:f {Compacted,$3.dst}
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r67.0<1;0>:f r11.0<0>:f {Compacted}
(W)     send.ugm (1|M0) r50 r25 null:0 a0.0 0x2220D500 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) r82 r105 null:0 a0.1 0x2220D500 {ExBSO,A@1,$3}
        sync.nop null {$4.dst}
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r68.0<1;0>:f r11.0<0>:f {Compacted,$5.dst}
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r69.0<1;0>:f r11.0<0>:f {Compacted}
(W)     send.ugm (1|M0) r52 r26 null:0 a0.0 0x2220D500 {ExBSO,A@1,$4}
(W)     send.ugm (1|M0) r84 r106 null:0 a0.1 0x2220D500 {ExBSO,A@1,$5}
        sync.nop null {$6.dst}
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r70.0<1;0>:f r11.0<0>:f {Compacted,$7.dst}
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r71.0<1;0>:f r11.0<0>:f {Compacted}
(W)     send.ugm (1|M0) r54 r27 null:0 a0.0 0x2220D500 {ExBSO,A@1,$6}
(W)     send.ugm (1|M0) r86 r107 null:0 a0.1 0x2220D500 {ExBSO,A@1,$7}
        sync.nop null {$8.dst}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r72.0<1;0>:f r11.0<0>:f {Compacted,$9.dst}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r73.0<1;0>:f r11.0<0>:f {Compacted}
(W)     send.ugm (1|M0) r56 r28 null:0 a0.0 0x2220D500 {ExBSO,A@1,$8}
(W)     send.ugm (1|M0) r88 r108 null:0 a0.1 0x2220D500 {ExBSO,A@1,$9}
        sync.nop null {$10.dst}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r74.0<1;0>:f r11.0<0>:f {Compacted,$11.dst}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r75.0<1;0>:f r11.0<0>:f {Compacted}
(W)     send.ugm (1|M0) r58 r29 null:0 a0.0 0x2220D500 {ExBSO,A@1,$10}
(W)     send.ugm (1|M0) r90 r109 null:0 a0.1 0x2220D500 {ExBSO,A@1,$11}
        sync.nop null {$12.dst}
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r76.0<1;0>:f r11.0<0>:f {Compacted,$13.dst}
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r77.0<1;0>:f r11.0<0>:f {Compacted}
(W)     send.ugm (1|M0) r60 r30 null:0 a0.0 0x2220D500 {ExBSO,A@1,$12}
(W)     send.ugm (1|M0) r92 r110 null:0 a0.1 0x2220D500 {ExBSO,A@1,$13}
        sync.nop null {$14.dst}
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r78.0<1;0>:f r11.0<0>:f {Compacted,$15.dst}
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r79.0<1;0>:f r11.0<0>:f {Compacted}
(W)     send.ugm (1|M0) r62 r31 null:0 a0.0 0x2220D500 {ExBSO,A@1,$14}
(W)     send.ugm (1|M0) r94 r111 null:0 a0.1 0x2220D500 {ExBSO,A@1,$15}
        sync.nop null {$0.dst}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r80.0<1;0>:f r11.0<0>:f {Compacted,$1.dst}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r81.0<1;0>:f r11.0<0>:f {Compacted}
        sync.nop null {$2.dst}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r82.0<1;0>:f r11.0<0>:f {Compacted,$3.dst}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r83.0<1;0>:f r11.0<0>:f {Compacted}
        sync.nop null {$4.dst}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r84.0<1;0>:f r11.0<0>:f {Compacted,$5.dst}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r85.0<1;0>:f r11.0<0>:f {Compacted}
        sync.nop null {$6.dst}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r86.0<1;0>:f r11.0<0>:f {Compacted,$7.dst}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r87.0<1;0>:f r11.0<0>:f {Compacted}
        sync.nop null {$8.dst}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r88.0<1;0>:f r11.0<0>:f {Compacted,$9.dst}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r89.0<1;0>:f r11.0<0>:f {Compacted}
        sync.nop null {$10.dst}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r90.0<1;0>:f r11.0<0>:f {Compacted,$11.dst}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r91.0<1;0>:f r11.0<0>:f {Compacted}
        sync.nop null {$12.dst}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r92.0<1;0>:f r11.0<0>:f {Compacted,$13.dst}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r93.0<1;0>:f r11.0<0>:f {Compacted}
        sync.nop null {$14.dst}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r94.0<1;0>:f r11.0<0>:f {Compacted,$15.dst}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r95.0<1;0>:f r11.0<0>:f {Compacted}
// r32..63 stay live through normalization. Once the block has been consumed,
// reuse r64..95 for norm weights and fetch them during the sum of squares.
(W)     send.ugm (1|M0) null r16 r32:2 a0.0 0x2200C704 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) null r17 r34:2 a0.0 0x2200C704 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) null r18 r36:2 a0.0 0x2200C704 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) null r19 r38:2 a0.0 0x2200C704 {ExBSO,A@1,$3}
(W)     send.ugm (1|M0) null r20 r40:2 a0.0 0x2200C704 {ExBSO,A@1,$4}
(W)     send.ugm (1|M0) null r21 r42:2 a0.0 0x2200C704 {ExBSO,A@1,$5}
(W)     send.ugm (1|M0) null r22 r44:2 a0.0 0x2200C704 {ExBSO,A@1,$6}
(W)     send.ugm (1|M0) null r23 r46:2 a0.0 0x2200C704 {ExBSO,A@1,$7}
(W)     send.ugm (1|M0) null r24 r48:2 a0.0 0x2200C704 {ExBSO,A@1,$8}
(W)     send.ugm (1|M0) null r25 r50:2 a0.0 0x2200C704 {ExBSO,A@1,$9}
(W)     send.ugm (1|M0) null r26 r52:2 a0.0 0x2200C704 {ExBSO,A@1,$10}
(W)     send.ugm (1|M0) null r27 r54:2 a0.0 0x2200C704 {ExBSO,A@1,$11}
(W)     send.ugm (1|M0) null r28 r56:2 a0.0 0x2200C704 {ExBSO,A@1,$12}
(W)     send.ugm (1|M0) null r29 r58:2 a0.0 0x2200C704 {ExBSO,A@1,$13}
(W)     send.ugm (1|M0) null r30 r60:2 a0.0 0x2200C704 {ExBSO,A@1,$14}
(W)     send.ugm (1|M0) null r31 r62:2 a0.0 0x2200C704 {ExBSO,A@1,$15}
(W)     add (1|M0) r96.0<1>:d r2.2<0;1,0>:d 0:w {A@1}
(W)     add (1|M0) r97.0<1>:d r2.2<0;1,0>:d 512:w {A@1}
(W)     add (1|M0) r98.0<1>:d r2.2<0;1,0>:d 1024:w {A@1}
(W)     add (1|M0) r99.0<1>:d r2.2<0;1,0>:d 1536:w {A@1}
(W)     add (1|M0) r100.0<1>:d r2.2<0;1,0>:d 2048:w {A@1}
(W)     add (1|M0) r101.0<1>:d r2.2<0;1,0>:d 2560:w {A@1}
(W)     add (1|M0) r102.0<1>:d r2.2<0;1,0>:d 3072:w {A@1}
(W)     add (1|M0) r103.0<1>:d r2.2<0;1,0>:d 3584:w {A@1}
(W)     add (1|M0) r104.0<1>:d r2.2<0;1,0>:d 4096:w {A@1}
(W)     add (1|M0) r105.0<1>:d r2.2<0;1,0>:d 4608:w {A@1}
(W)     add (1|M0) r106.0<1>:d r2.2<0;1,0>:d 5120:w {A@1}
(W)     add (1|M0) r107.0<1>:d r2.2<0;1,0>:d 5632:w {A@1}
(W)     add (1|M0) r108.0<1>:d r2.2<0;1,0>:d 6144:w {A@1}
(W)     add (1|M0) r109.0<1>:d r2.2<0;1,0>:d 6656:w {A@1}
(W)     add (1|M0) r110.0<1>:d r2.2<0;1,0>:d 7168:w {A@1}
(W)     add (1|M0) r111.0<1>:d r2.2<0;1,0>:d 7680:w {A@1}
        mov (8|M0) r9.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r10.0<1>:f 0.0:f {Compacted}
        sync.nop null {$0.src}
(W)     send.ugm (1|M0) r64 r96 null:0 a0.3 0x2220D500 {ExBSO,A@1,$0}
        sync.nop null {$1.src}
(W)     send.ugm (1|M0) r66 r97 null:0 a0.3 0x2220D500 {ExBSO,A@1,$1}
        sync.nop null {$2.src}
(W)     send.ugm (1|M0) r68 r98 null:0 a0.3 0x2220D500 {ExBSO,A@1,$2}
        sync.nop null {$3.src}
(W)     send.ugm (1|M0) r70 r99 null:0 a0.3 0x2220D500 {ExBSO,A@1,$3}
        sync.nop null {$4.src}
(W)     send.ugm (1|M0) r72 r100 null:0 a0.3 0x2220D500 {ExBSO,A@1,$4}
        sync.nop null {$5.src}
(W)     send.ugm (1|M0) r74 r101 null:0 a0.3 0x2220D500 {ExBSO,A@1,$5}
        sync.nop null {$6.src}
(W)     send.ugm (1|M0) r76 r102 null:0 a0.3 0x2220D500 {ExBSO,A@1,$6}
        sync.nop null {$7.src}
(W)     send.ugm (1|M0) r78 r103 null:0 a0.3 0x2220D500 {ExBSO,A@1,$7}
        sync.nop null {$8.src}
(W)     send.ugm (1|M0) r80 r104 null:0 a0.3 0x2220D500 {ExBSO,A@1,$8}
        sync.nop null {$9.src}
(W)     send.ugm (1|M0) r82 r105 null:0 a0.3 0x2220D500 {ExBSO,A@1,$9}
        sync.nop null {$10.src}
(W)     send.ugm (1|M0) r84 r106 null:0 a0.3 0x2220D500 {ExBSO,A@1,$10}
        sync.nop null {$11.src}
(W)     send.ugm (1|M0) r86 r107 null:0 a0.3 0x2220D500 {ExBSO,A@1,$11}
        sync.nop null {$12.src}
(W)     send.ugm (1|M0) r88 r108 null:0 a0.3 0x2220D500 {ExBSO,A@1,$12}
        sync.nop null {$13.src}
(W)     send.ugm (1|M0) r90 r109 null:0 a0.3 0x2220D500 {ExBSO,A@1,$13}
        sync.nop null {$14.src}
(W)     send.ugm (1|M0) r92 r110 null:0 a0.3 0x2220D500 {ExBSO,A@1,$14}
        sync.nop null {$15.src}
(W)     send.ugm (1|M0) r94 r111 null:0 a0.3 0x2220D500 {ExBSO,A@1,$15}
// The two accumulators reproduce the original 16 logical lanes in order.
// Fold offsets 8, 4, 2 and 1, then add all eight subgroup sums serially.
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r32.0<1;0>:f r32.0<1>:f {Compacted,F@1}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r33.0<1;0>:f r33.0<1>:f {Compacted,F@1}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r34.0<1;0>:f r34.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r35.0<1;0>:f r35.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r36.0<1;0>:f r36.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r37.0<1;0>:f r37.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r38.0<1;0>:f r38.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r39.0<1;0>:f r39.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r40.0<1;0>:f r40.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r41.0<1;0>:f r41.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r42.0<1;0>:f r42.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r43.0<1;0>:f r43.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r44.0<1;0>:f r44.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r45.0<1;0>:f r45.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r46.0<1;0>:f r46.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r47.0<1;0>:f r47.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r48.0<1;0>:f r48.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r49.0<1;0>:f r49.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r50.0<1;0>:f r50.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r51.0<1;0>:f r51.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r52.0<1;0>:f r52.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r53.0<1;0>:f r53.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r54.0<1;0>:f r54.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r55.0<1;0>:f r55.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r56.0<1;0>:f r56.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r57.0<1;0>:f r57.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r58.0<1;0>:f r58.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r59.0<1;0>:f r59.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r60.0<1;0>:f r60.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r61.0<1;0>:f r61.0<1>:f {Compacted,F@2}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r62.0<1;0>:f r62.0<1>:f {Compacted,F@2}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r63.0<1;0>:f r63.0<1>:f {Compacted,F@2}
        add (8|M0) r9.0<1>:f r9.0<1;1,0>:f r10.0<1;1,0>:f {Compacted,F@1}
(W)     mov (4|M0) r3.0<1>:ud r9.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r3.0<1>:f r9.0<1;1,0>:f r3.0<1;1,0>:f {A@1}
(W)     add (1|M0) r3.4<1>:f r3.0<0;1,0>:f r3.2<0;1,0>:f {F@1}
(W)     add (1|M0) r3.5<1>:f r3.1<0;1,0>:f r3.3<0;1,0>:f {F@1}
(W)     add (1|M0) r13.0<1>:f r3.4<0;1,0>:f r3.5<0;1,0>:f {F@1}
        sync.nop null {$0.dst}
        sync.nop null {$1.dst}
        sync.nop null {$2.dst}
        sync.nop null {$3.dst}
        sync.nop null {$4.dst}
        sync.nop null {$5.dst}
(W)     shl (1|M0) r14.0<1>:d r0.8<0;1,0>:ub 2:w
// Each subgroup writes one FP32 partial. After the barrier, a single block
// read per subgroup fetches the eight consecutive words from SLM.
(W)     send.slm (1|M0) null r14 r13:1 0x0 0x02008504 {A@1,$0}
(W)     send.slm (1|M0) r15 r0 null:0 0x0 0x0210001F {$1}
        sync.nop null {$1.dst}
(W)     mov (1|M0) r15.2<1>:ud 0x0:ud
(W)     mov (2|M0) r15.10<1>:ub r0.11<0;1,0>:ub
(W)     send.gtwy (1|M0) null r15 null:0 0x0 0x02000004 {A@1,$2}
(W)     sync.bar null
        sync.nop null {$0.src}
(W)     mov (1|M0) r14.0<1>:ud 0x0:uw
(W)     send.slm (1|M0) r13 r14 null:0 0x0 0x0210C500 {A@1,$3}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ub r0.8<0;1,0>:ub 0:uw
        sync.nop null {$3.dst}
(W)     add (1|M0) r12.0<1>:f r13.0<0;1,0>:f 0.0:f
(W)     add (1|M0) r12.0<1>:f r12.0<0;1,0>:f r13.1<0;1,0>:f {F@1}
(W)     add (1|M0) r12.0<1>:f r12.0<0;1,0>:f r13.2<0;1,0>:f {F@1}
(W)     add (1|M0) r12.0<1>:f r12.0<0;1,0>:f r13.3<0;1,0>:f {F@1}
(W)     add (1|M0) r12.0<1>:f r12.0<0;1,0>:f r13.4<0;1,0>:f {F@1}
(W)     add (1|M0) r12.0<1>:f r12.0<0;1,0>:f r13.5<0;1,0>:f {F@1}
(W)     add (1|M0) r12.0<1>:f r12.0<0;1,0>:f r13.6<0;1,0>:f {F@1}
(W)     add (1|M0) r12.0<1>:f r12.0<0;1,0>:f r13.7<0;1,0>:f {F@1}
(W)     mul (1|M0) r12.0<1>:f r12.0<0;1,0>:f 0x3A000000:f {F@1}
(W)     add (1|M0) r12.0<1>:f r12.0<0;1,0>:f r6.1<0;1,0>:f {F@1}
(W)     math.rsqt (1|M0) r11.0<1>:f r12.0<0;1,0>:f {@1,$4}
        sync.nop null {$4.dst}
(W&f0.0) send.ugm (1|M0) null r8 r11:1 a0.6 0x22008504 {ExBSO,A@1,$5}
        sync.nop null {$6.dst}
        sync.nop null {$7.dst}
        sync.nop null {$8.dst}
        sync.nop null {$9.dst}
        sync.nop null {$10.dst}
        sync.nop null {$11.dst}
        sync.nop null {$12.dst}
        sync.nop null {$13.dst}
        sync.nop null {$14.dst}
        sync.nop null {$15.dst}
(W)     add (1|M0) r16.0<1>:d r2.4<0;1,0>:d 0:w {A@1}
(W)     add (1|M0) r96.0<1>:d r2.5<0;1,0>:d 0:w {A@1}
(W)     add (1|M0) r17.0<1>:d r2.4<0;1,0>:d 2048:w {A@1}
(W)     add (1|M0) r97.0<1>:d r2.5<0;1,0>:d 2048:w {A@1}
(W)     add (1|M0) r18.0<1>:d r2.4<0;1,0>:d 4096:w {A@1}
(W)     add (1|M0) r98.0<1>:d r2.5<0;1,0>:d 4096:w {A@1}
(W)     add (1|M0) r19.0<1>:d r2.4<0;1,0>:d 6144:w {A@1}
(W)     add (1|M0) r99.0<1>:d r2.5<0;1,0>:d 6144:w {A@1}
(W)     add (1|M0) r20.0<1>:d r2.4<0;1,0>:d 8192:w {A@1}
(W)     add (1|M0) r100.0<1>:d r2.5<0;1,0>:d 8192:w {A@1}
(W)     add (1|M0) r21.0<1>:d r2.4<0;1,0>:d 10240:w {A@1}
(W)     add (1|M0) r101.0<1>:d r2.5<0;1,0>:d 10240:w {A@1}
(W)     add (1|M0) r22.0<1>:d r2.4<0;1,0>:d 12288:w {A@1}
(W)     add (1|M0) r102.0<1>:d r2.5<0;1,0>:d 12288:w {A@1}
(W)     add (1|M0) r23.0<1>:d r2.4<0;1,0>:d 14336:w {A@1}
(W)     add (1|M0) r103.0<1>:d r2.5<0;1,0>:d 14336:w {A@1}
(W)     add (1|M0) r24.0<1>:d r2.4<0;1,0>:d 16384:w {A@1}
(W)     add (1|M0) r104.0<1>:d r2.5<0;1,0>:d 16384:w {A@1}
(W)     add (1|M0) r25.0<1>:d r2.4<0;1,0>:d 18432:w {A@1}
(W)     add (1|M0) r105.0<1>:d r2.5<0;1,0>:d 18432:w {A@1}
(W)     add (1|M0) r26.0<1>:d r2.4<0;1,0>:d 20480:w {A@1}
(W)     add (1|M0) r106.0<1>:d r2.5<0;1,0>:d 20480:w {A@1}
(W)     add (1|M0) r27.0<1>:d r2.4<0;1,0>:d 22528:w {A@1}
(W)     add (1|M0) r107.0<1>:d r2.5<0;1,0>:d 22528:w {A@1}
(W)     add (1|M0) r28.0<1>:d r2.4<0;1,0>:d 24576:w {A@1}
(W)     add (1|M0) r108.0<1>:d r2.5<0;1,0>:d 24576:w {A@1}
(W)     add (1|M0) r29.0<1>:d r2.4<0;1,0>:d 26624:w {A@1}
(W)     add (1|M0) r109.0<1>:d r2.5<0;1,0>:d 26624:w {A@1}
(W)     add (1|M0) r30.0<1>:d r2.4<0;1,0>:d 28672:w {A@1}
(W)     add (1|M0) r110.0<1>:d r2.5<0;1,0>:d 28672:w {A@1}
(W)     add (1|M0) r31.0<1>:d r2.4<0;1,0>:d 30720:w {A@1}
(W)     add (1|M0) r111.0<1>:d r2.5<0;1,0>:d 30720:w {A@1}
// Round only after both FP32 multiplies, (residual * scale) * weight.
        mul (8|M0) r32.0<1>:f r32.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r33.0<1>:f r33.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r36.0<1>:f r36.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r37.0<1>:f r37.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r11.0<0;1,0>:f {Compacted}
        mul (8|M0) r32.0<1>:f r32.0<1;1,0>:f r64.0<1;1,0>:f {Compacted}
        mul (8|M0) r33.0<1>:f r33.0<1;1,0>:f r65.0<1;1,0>:f {Compacted}
        mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r66.0<1;1,0>:f {Compacted}
        mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r67.0<1;1,0>:f {Compacted}
        mul (8|M0) r36.0<1>:f r36.0<1;1,0>:f r68.0<1;1,0>:f {Compacted}
        mul (8|M0) r37.0<1>:f r37.0<1;1,0>:f r69.0<1;1,0>:f {Compacted}
        mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r70.0<1;1,0>:f {Compacted}
        mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r71.0<1;1,0>:f {Compacted}
        mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r72.0<1;1,0>:f {Compacted}
        mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r73.0<1;1,0>:f {Compacted}
        mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r74.0<1;1,0>:f {Compacted}
        mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r75.0<1;1,0>:f {Compacted}
        mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r76.0<1;1,0>:f {Compacted}
        mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r77.0<1;1,0>:f {Compacted}
        mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r78.0<1;1,0>:f {Compacted}
        mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r79.0<1;1,0>:f {Compacted}
        mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r80.0<1;1,0>:f {Compacted}
        mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r81.0<1;1,0>:f {Compacted}
        mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r82.0<1;1,0>:f {Compacted}
        mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r83.0<1;1,0>:f {Compacted}
        mul (8|M0) r52.0<1>:f r52.0<1;1,0>:f r84.0<1;1,0>:f {Compacted}
        mul (8|M0) r53.0<1>:f r53.0<1;1,0>:f r85.0<1;1,0>:f {Compacted}
        mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f r86.0<1;1,0>:f {Compacted}
        mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f r87.0<1;1,0>:f {Compacted}
        mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f r88.0<1;1,0>:f {Compacted}
        mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f r89.0<1;1,0>:f {Compacted}
        mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r90.0<1;1,0>:f {Compacted}
        mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r91.0<1;1,0>:f {Compacted}
        mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r92.0<1;1,0>:f {Compacted}
        mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) r62.0<1>:f r62.0<1;1,0>:f r94.0<1;1,0>:f {Compacted}
        mul (8|M0) r63.0<1>:f r63.0<1;1,0>:f r95.0<1;1,0>:f {Compacted}
// Channel / 2 is the word index and channel & 1 selects the FP16 half.
// Two adjacent SIMD8 conversions fill one GRF. Widen these rounded halves
// before subtracting to form the second plane in exactly the same layout.
        mov (8|M0) r64.0<1>:hf r32.0<1;1,0>:f
        mov (8|M0) r64.8<1>:hf r33.0<1;1,0>:f
        mov (8|M0) r65.0<1>:hf r34.0<1;1,0>:f
        mov (8|M0) r65.8<1>:hf r35.0<1;1,0>:f
        mov (8|M0) r66.0<1>:hf r36.0<1;1,0>:f
        mov (8|M0) r66.8<1>:hf r37.0<1;1,0>:f
        mov (8|M0) r67.0<1>:hf r38.0<1;1,0>:f
        mov (8|M0) r67.8<1>:hf r39.0<1;1,0>:f
        mov (8|M0) r68.0<1>:hf r40.0<1;1,0>:f
        mov (8|M0) r68.8<1>:hf r41.0<1;1,0>:f
        mov (8|M0) r69.0<1>:hf r42.0<1;1,0>:f
        mov (8|M0) r69.8<1>:hf r43.0<1;1,0>:f
        mov (8|M0) r70.0<1>:hf r44.0<1;1,0>:f
        mov (8|M0) r70.8<1>:hf r45.0<1;1,0>:f
        mov (8|M0) r71.0<1>:hf r46.0<1;1,0>:f
        mov (8|M0) r71.8<1>:hf r47.0<1;1,0>:f
        mov (8|M0) r72.0<1>:hf r48.0<1;1,0>:f
        mov (8|M0) r72.8<1>:hf r49.0<1;1,0>:f
        mov (8|M0) r73.0<1>:hf r50.0<1;1,0>:f
        mov (8|M0) r73.8<1>:hf r51.0<1;1,0>:f
        mov (8|M0) r74.0<1>:hf r52.0<1;1,0>:f
        mov (8|M0) r74.8<1>:hf r53.0<1;1,0>:f
        mov (8|M0) r75.0<1>:hf r54.0<1;1,0>:f
        mov (8|M0) r75.8<1>:hf r55.0<1;1,0>:f
        mov (8|M0) r76.0<1>:hf r56.0<1;1,0>:f
        mov (8|M0) r76.8<1>:hf r57.0<1;1,0>:f
        mov (8|M0) r77.0<1>:hf r58.0<1;1,0>:f
        mov (8|M0) r77.8<1>:hf r59.0<1;1,0>:f
        mov (8|M0) r78.0<1>:hf r60.0<1;1,0>:f
        mov (8|M0) r78.8<1>:hf r61.0<1;1,0>:f
        mov (8|M0) r79.0<1>:hf r62.0<1;1,0>:f
        mov (8|M0) r79.8<1>:hf r63.0<1;1,0>:f
        mov (8|M0) r112.0<1>:f r64.0<1;1,0>:hf
        mov (8|M0) r113.0<1>:f r64.8<1;1,0>:hf
        mov (8|M0) r114.0<1>:f r65.0<1;1,0>:hf
        mov (8|M0) r115.0<1>:f r65.8<1;1,0>:hf
        mov (8|M0) r116.0<1>:f r66.0<1;1,0>:hf
        mov (8|M0) r117.0<1>:f r66.8<1;1,0>:hf
        mov (8|M0) r118.0<1>:f r67.0<1;1,0>:hf
        mov (8|M0) r119.0<1>:f r67.8<1;1,0>:hf
        add (8|M0) r32.0<1>:f r32.0<1;1,0>:f -r112.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r33.0<1>:f r33.0<1;1,0>:f -r113.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r34.0<1>:f r34.0<1;1,0>:f -r114.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r35.0<1>:f r35.0<1;1,0>:f -r115.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r36.0<1>:f r36.0<1;1,0>:f -r116.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r37.0<1>:f r37.0<1;1,0>:f -r117.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r38.0<1>:f r38.0<1;1,0>:f -r118.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r39.0<1>:f r39.0<1;1,0>:f -r119.0<1;1,0>:f {Compacted,F@7}
        mov (8|M0) r80.0<1>:hf r32.0<1;1,0>:f {F@7}
        mov (8|M0) r80.8<1>:hf r33.0<1;1,0>:f {F@7}
        mov (8|M0) r81.0<1>:hf r34.0<1;1,0>:f {F@7}
        mov (8|M0) r81.8<1>:hf r35.0<1;1,0>:f {F@7}
        mov (8|M0) r82.0<1>:hf r36.0<1;1,0>:f {F@7}
        mov (8|M0) r82.8<1>:hf r37.0<1;1,0>:f {F@7}
        mov (8|M0) r83.0<1>:hf r38.0<1;1,0>:f {F@7}
        mov (8|M0) r83.8<1>:hf r39.0<1;1,0>:f {F@7}
        mov (8|M0) r112.0<1>:f r68.0<1;1,0>:hf
        mov (8|M0) r113.0<1>:f r68.8<1;1,0>:hf
        mov (8|M0) r114.0<1>:f r69.0<1;1,0>:hf
        mov (8|M0) r115.0<1>:f r69.8<1;1,0>:hf
        mov (8|M0) r116.0<1>:f r70.0<1;1,0>:hf
        mov (8|M0) r117.0<1>:f r70.8<1;1,0>:hf
        mov (8|M0) r118.0<1>:f r71.0<1;1,0>:hf
        mov (8|M0) r119.0<1>:f r71.8<1;1,0>:hf
        add (8|M0) r40.0<1>:f r40.0<1;1,0>:f -r112.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r41.0<1>:f r41.0<1;1,0>:f -r113.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r42.0<1>:f r42.0<1;1,0>:f -r114.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r43.0<1>:f r43.0<1;1,0>:f -r115.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r44.0<1>:f r44.0<1;1,0>:f -r116.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r45.0<1>:f r45.0<1;1,0>:f -r117.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r46.0<1>:f r46.0<1;1,0>:f -r118.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r47.0<1>:f r47.0<1;1,0>:f -r119.0<1;1,0>:f {Compacted,F@7}
        mov (8|M0) r84.0<1>:hf r40.0<1;1,0>:f {F@7}
        mov (8|M0) r84.8<1>:hf r41.0<1;1,0>:f {F@7}
        mov (8|M0) r85.0<1>:hf r42.0<1;1,0>:f {F@7}
        mov (8|M0) r85.8<1>:hf r43.0<1;1,0>:f {F@7}
        mov (8|M0) r86.0<1>:hf r44.0<1;1,0>:f {F@7}
        mov (8|M0) r86.8<1>:hf r45.0<1;1,0>:f {F@7}
        mov (8|M0) r87.0<1>:hf r46.0<1;1,0>:f {F@7}
        mov (8|M0) r87.8<1>:hf r47.0<1;1,0>:f {F@7}
        mov (8|M0) r112.0<1>:f r72.0<1;1,0>:hf
        mov (8|M0) r113.0<1>:f r72.8<1;1,0>:hf
        mov (8|M0) r114.0<1>:f r73.0<1;1,0>:hf
        mov (8|M0) r115.0<1>:f r73.8<1;1,0>:hf
        mov (8|M0) r116.0<1>:f r74.0<1;1,0>:hf
        mov (8|M0) r117.0<1>:f r74.8<1;1,0>:hf
        mov (8|M0) r118.0<1>:f r75.0<1;1,0>:hf
        mov (8|M0) r119.0<1>:f r75.8<1;1,0>:hf
        add (8|M0) r48.0<1>:f r48.0<1;1,0>:f -r112.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r49.0<1>:f r49.0<1;1,0>:f -r113.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r50.0<1>:f r50.0<1;1,0>:f -r114.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r51.0<1>:f r51.0<1;1,0>:f -r115.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r52.0<1>:f r52.0<1;1,0>:f -r116.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r53.0<1>:f r53.0<1;1,0>:f -r117.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r54.0<1>:f r54.0<1;1,0>:f -r118.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r55.0<1>:f r55.0<1;1,0>:f -r119.0<1;1,0>:f {Compacted,F@7}
        mov (8|M0) r88.0<1>:hf r48.0<1;1,0>:f {F@7}
        mov (8|M0) r88.8<1>:hf r49.0<1;1,0>:f {F@7}
        mov (8|M0) r89.0<1>:hf r50.0<1;1,0>:f {F@7}
        mov (8|M0) r89.8<1>:hf r51.0<1;1,0>:f {F@7}
        mov (8|M0) r90.0<1>:hf r52.0<1;1,0>:f {F@7}
        mov (8|M0) r90.8<1>:hf r53.0<1;1,0>:f {F@7}
        mov (8|M0) r91.0<1>:hf r54.0<1;1,0>:f {F@7}
        mov (8|M0) r91.8<1>:hf r55.0<1;1,0>:f {F@7}
        mov (8|M0) r112.0<1>:f r76.0<1;1,0>:hf
        mov (8|M0) r113.0<1>:f r76.8<1;1,0>:hf
        mov (8|M0) r114.0<1>:f r77.0<1;1,0>:hf
        mov (8|M0) r115.0<1>:f r77.8<1;1,0>:hf
        mov (8|M0) r116.0<1>:f r78.0<1;1,0>:hf
        mov (8|M0) r117.0<1>:f r78.8<1;1,0>:hf
        mov (8|M0) r118.0<1>:f r79.0<1;1,0>:hf
        mov (8|M0) r119.0<1>:f r79.8<1;1,0>:hf
        add (8|M0) r56.0<1>:f r56.0<1;1,0>:f -r112.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r57.0<1>:f r57.0<1;1,0>:f -r113.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r58.0<1>:f r58.0<1;1,0>:f -r114.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r59.0<1>:f r59.0<1;1,0>:f -r115.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r60.0<1>:f r60.0<1;1,0>:f -r116.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r61.0<1>:f r61.0<1;1,0>:f -r117.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r62.0<1>:f r62.0<1;1,0>:f -r118.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r63.0<1>:f r63.0<1;1,0>:f -r119.0<1;1,0>:f {Compacted,F@7}
        mov (8|M0) r92.0<1>:hf r56.0<1;1,0>:f {F@7}
        mov (8|M0) r92.8<1>:hf r57.0<1;1,0>:f {F@7}
        mov (8|M0) r93.0<1>:hf r58.0<1;1,0>:f {F@7}
        mov (8|M0) r93.8<1>:hf r59.0<1;1,0>:f {F@7}
        mov (8|M0) r94.0<1>:hf r60.0<1;1,0>:f {F@7}
        mov (8|M0) r94.8<1>:hf r61.0<1;1,0>:f {F@7}
        mov (8|M0) r95.0<1>:hf r62.0<1;1,0>:f {F@7}
        mov (8|M0) r95.8<1>:hf r63.0<1;1,0>:f {F@7}
        sync.nop null {$5.src}
(W)     send.ugm (1|M0) null r16 r64:1 a0.4 0x2200B704 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) null r17 r65:1 a0.4 0x2200B704 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) null r18 r66:1 a0.4 0x2200B704 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) null r19 r67:1 a0.4 0x2200B704 {ExBSO,A@1,$3}
(W)     send.ugm (1|M0) null r20 r68:1 a0.4 0x2200B704 {ExBSO,A@1,$4}
(W)     send.ugm (1|M0) null r21 r69:1 a0.4 0x2200B704 {ExBSO,A@1,$5}
(W)     send.ugm (1|M0) null r22 r70:1 a0.4 0x2200B704 {ExBSO,A@1,$6}
(W)     send.ugm (1|M0) null r23 r71:1 a0.4 0x2200B704 {ExBSO,A@1,$7}
(W)     send.ugm (1|M0) null r24 r72:1 a0.4 0x2200B704 {ExBSO,A@1,$8}
(W)     send.ugm (1|M0) null r25 r73:1 a0.4 0x2200B704 {ExBSO,A@1,$9}
(W)     send.ugm (1|M0) null r26 r74:1 a0.4 0x2200B704 {ExBSO,A@1,$10}
(W)     send.ugm (1|M0) null r27 r75:1 a0.4 0x2200B704 {ExBSO,A@1,$11}
(W)     send.ugm (1|M0) null r28 r76:1 a0.4 0x2200B704 {ExBSO,A@1,$12}
(W)     send.ugm (1|M0) null r29 r77:1 a0.4 0x2200B704 {ExBSO,A@1,$13}
(W)     send.ugm (1|M0) null r30 r78:1 a0.4 0x2200B704 {ExBSO,A@1,$14}
(W)     send.ugm (1|M0) null r31 r79:1 a0.4 0x2200B704 {ExBSO,A@1,$15}
        sync.nop null {$0.src}
        sync.nop null {$1.src}
        sync.nop null {$2.src}
        sync.nop null {$3.src}
        sync.nop null {$4.src}
        sync.nop null {$5.src}
        sync.nop null {$6.src}
        sync.nop null {$7.src}
        sync.nop null {$8.src}
        sync.nop null {$9.src}
        sync.nop null {$10.src}
        sync.nop null {$11.src}
        sync.nop null {$12.src}
        sync.nop null {$13.src}
        sync.nop null {$14.src}
        sync.nop null {$15.src}
(W)     send.ugm (1|M0) null r96 r80:1 a0.5 0x2200B704 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) null r97 r81:1 a0.5 0x2200B704 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) null r98 r82:1 a0.5 0x2200B704 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) null r99 r83:1 a0.5 0x2200B704 {ExBSO,A@1,$3}
(W)     send.ugm (1|M0) null r100 r84:1 a0.5 0x2200B704 {ExBSO,A@1,$4}
(W)     send.ugm (1|M0) null r101 r85:1 a0.5 0x2200B704 {ExBSO,A@1,$5}
(W)     send.ugm (1|M0) null r102 r86:1 a0.5 0x2200B704 {ExBSO,A@1,$6}
(W)     send.ugm (1|M0) null r103 r87:1 a0.5 0x2200B704 {ExBSO,A@1,$7}
(W)     send.ugm (1|M0) null r104 r88:1 a0.5 0x2200B704 {ExBSO,A@1,$8}
(W)     send.ugm (1|M0) null r105 r89:1 a0.5 0x2200B704 {ExBSO,A@1,$9}
(W)     send.ugm (1|M0) null r106 r90:1 a0.5 0x2200B704 {ExBSO,A@1,$10}
(W)     send.ugm (1|M0) null r107 r91:1 a0.5 0x2200B704 {ExBSO,A@1,$11}
(W)     send.ugm (1|M0) null r108 r92:1 a0.5 0x2200B704 {ExBSO,A@1,$12}
(W)     send.ugm (1|M0) null r109 r93:1 a0.5 0x2200B704 {ExBSO,A@1,$13}
(W)     send.ugm (1|M0) null r110 r94:1 a0.5 0x2200B704 {ExBSO,A@1,$14}
(W)     send.ugm (1|M0) null r111 r95:1 a0.5 0x2200B704 {ExBSO,A@1,$15}
(W)     mov (8|M0) r112.0<1>:ud r0.0<1;1,0>:ud {A@1}
(W)     send.gtwy (1|M0) null r112 null:0 0x0 0x02000010 {EOT,A@1}
