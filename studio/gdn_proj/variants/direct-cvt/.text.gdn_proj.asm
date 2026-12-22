// Variant direct-cvt: hand-edited from the shipped asm. Each byte of the words is converted to float directly from its
// strided position (one mov), instead of gathered to a byte temporary and converted in a second mov. Same arithmetic.
// Single-token Q8_0 output projection and four-stream HC combine. Bindless surfaces
// a0.0..4 are x, words, scales, residual and inject. Sixteen SIMD8 subgroups per group.
// Each subgroup owns adjacent rows 2i and 2i+1, sharing all 4096 FP32 activations.
L0:
(W)     mov (8|M0) r31.0<1>:ud 0x0:ud
(W)     and (1|M0) r31.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r31.2<1>:ud r31.2<0;1,0>:ud 0x0:ud {A@1}
(W)     send.dc0 (8|M0) r2 r31 null:0 0x0 0x021842FD {A@1,$0}
(W)     mov (8|M0) r127.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (4|M0) a0.0<1>:ud r2.2<1;1,0>:ud {$0.dst}
(W)     mov (1|M0) a0.4<1>:ud r2.6<0;1,0>:ud
(W)     shl (1|M0) r3.0<1>:ud r0.1<0;1,0>:ud 4:w
(W)     add (1|M0) r3.0<1>:ud r0.8<0;1,0>:ub r3.0<0;1,0>:ud {A@1}
(W)     mov (8|M0) r30.0<1>:uw 0x76543210:v
(W)     shl (1|M0) r3.1<1>:ud r3.0<0;1,0>:ud 13:w {A@1}
(W)     shl (1|M0) r28.0<1>:ud r3.0<0;1,0>:ud 3:w
(W)     shl (1|M0) r24.0<1>:ud r3.0<0;1,0>:ud 9:w
(W)     mov (1|M0) r3.2<1>:d 16:w
        shl (8|M0) r4.0<1>:ud r30.0<1;1,0>:uw 6:w {A@1}
        shl (8|M0) r12.0<1>:ud r30.0<1;1,0>:uw 4:w
        add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r3.1<0;1,0>:ud {A@1}
        add (8|M0) r13.0<1>:ud r12.0<1;1,0>:ud 128:uw {A@1}
        add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud 4096:uw {A@1}
        add (8|M0) r15.0<1>:ud r12.0<1;1,0>:ud 4224:uw {A@1}
(W)     add (1|M0) r25.0<1>:ud r24.0<0;1,0>:ud 256:uw
        add (8|M0) r6.0<1>:ud r4.0<1;1,0>:ud 32:uw
        add (8|M0) r8.0<1>:ud r4.0<1;1,0>:ud 512:uw
        add (8|M0) r10.0<1>:ud r4.0<1;1,0>:ud 544:uw
        mov (8|M0) r20.0<1>:f 0.0:f
        mov (8|M0) r21.0<1>:f 0.0:f
        mov (8|M0) r22.0<1>:f 0.0:f
        mov (8|M0) r23.0<1>:f 0.0:f
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r12 null:0 a0.1 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r68 r13 null:0 a0.1 0x22403500 {ExBSO,$9}
        send.ugm (8|M0) r72 r14 null:0 a0.1 0x22403500 {ExBSO,$10}
        send.ugm (8|M0) r76 r15 null:0 a0.1 0x22403500 {ExBSO,$11}
(W)     send.ugm (1|M0) r80 r24 null:0 a0.2 0x2210B500 {ExBSO,$12}
(W)     send.ugm (1|M0) r81 r25 null:0 a0.2 0x2210B500 {ExBSO,$13}
// Lanes 2s and 2s+1 update one channel pair in stream s. Keep the old residual in r17.
(W)     mov (1|M0) r27.0<1>:ud 0:uw
        mov (8|M0) r19.0<1>:uw 0x33221100:v
(W)     send.ugm (1|M0) r18 r27 null:0 a0.4 0x2210B500 {ExBSO,A@1,$14}
        shl (8|M0) r16.0<1>:ud r19.0<1;1,0>:uw 13:w {A@1}
        mov (8|M0) r19.0<1>:uw 0x40404040:v {A@1}
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r19.0<1;1,0>:uw {A@1}
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r28.0<0;1,0>:ud {A@1}
        send.ugm (8|M0) r17 r16 null:0 a0.3 0x22100500 {ExBSO,A@1,$15}
// One pass consumes two 256-column tiles. For each row, lane l works on panels
// l and l+8, maintaining the original sixteen partial sums across r20..23.
// Read the next tile into r108..125 while consuming r64..81, then swap banks.
Lpanels:
        send.ugm (8|M0) r32 r4 null:0 a0.0 0x22804500 {ExBSO,$0}
        send.ugm (8|M0) r40 r6 null:0 a0.0 0x22804500 {ExBSO,$2}
        send.ugm (8|M0) r48 r8 null:0 a0.0 0x22804500 {ExBSO,$4}
        send.ugm (8|M0) r56 r10 null:0 a0.0 0x22804500 {ExBSO,$6}
        sync.allwr null
        add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud 256:uw
        add (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud 256:uw
        add (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 256:uw
        add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 256:uw
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 16:uw
(W)     add (1|M0) r25.0<1>:ud r25.0<0;1,0>:ud 16:uw
        sync.nop null {A@1}
        send.ugm (8|M0) r108 r12 null:0 a0.1 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r112 r13 null:0 a0.1 0x22403500 {ExBSO,$9}
        send.ugm (8|M0) r116 r14 null:0 a0.1 0x22403500 {ExBSO,$10}
        send.ugm (8|M0) r120 r15 null:0 a0.1 0x22403500 {ExBSO,$11}
(W)     send.ugm (1|M0) r124 r24 null:0 a0.2 0x2210B500 {ExBSO,$12}
(W)     send.ugm (1|M0) r125 r25 null:0 a0.2 0x2210B500 {ExBSO,$13}
// Each FP16 scale covers two 16-byte panels. Consume words 1, 0, 2, 3 high byte first.
        mov (8|M0) r83.0<2>:uw r80.0<1;2,0>:uw
        mov (8|M0) r84.0<2>:uw r80.4<1;2,0>:uw
        mov (8|M0) r85.0<2>:uw r81.0<1;2,0>:uw
        mov (8|M0) r86.0<2>:uw r81.4<1;2,0>:uw
        sync.nop null {A@1}
        mov (8|M0) r83.0<1>:f r83.0<2;1,0>:hf
        mov (8|M0) r84.0<1>:f r84.0<2;1,0>:hf
        mov (8|M0) r85.0<1>:f r85.0<2;1,0>:hf
        mov (8|M0) r86.0<1>:f r86.0<2;1,0>:hf
        mov (8|M0) r99.0<1>:f r65.3<4;1,0>:b
        mov (8|M0) r100.0<1>:f r69.3<4;1,0>:b
        mov (8|M0) r101.0<1>:f r73.3<4;1,0>:b
        mov (8|M0) r102.0<1>:f r77.3<4;1,0>:b
        mov (8|M0) r95.0<1>:f r65.2<4;1,0>:b
        mov (8|M0) r96.0<1>:f r69.2<4;1,0>:b
        mov (8|M0) r97.0<1>:f r73.2<4;1,0>:b
        mov (8|M0) r98.0<1>:f r77.2<4;1,0>:b
        mov (8|M0) r91.0<1>:f r65.1<4;1,0>:b
        mov (8|M0) r92.0<1>:f r69.1<4;1,0>:b
        mov (8|M0) r93.0<1>:f r73.1<4;1,0>:b
        mov (8|M0) r94.0<1>:f r77.1<4;1,0>:b
        sync.nop null {A@1}
        mov (8|M0) r87.0<1>:f r65.0<4;1,0>:b
        mov (8|M0) r88.0<1>:f r69.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r73.0<4;1,0>:b
        mov (8|M0) r90.0<1>:f r77.0<4;1,0>:b
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r99.0<1;1,0>:f r39.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r100.0<1;1,0>:f r55.0<1;1,0>:f
        mul (8|M0) r105.0<1>:f r101.0<1;1,0>:f r39.0<1;1,0>:f
        mul (8|M0) r106.0<1>:f r102.0<1;1,0>:f r55.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r54.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r97.0<1;0>:f r38.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r98.0<1;0>:f r54.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r53.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r93.0<1;0>:f r37.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r94.0<1;0>:f r53.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r88.0<1;0>:f r52.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r89.0<1;0>:f r36.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r90.0<1;0>:f r52.0<1>:f {F@4}
        mov (8|M0) r99.0<1>:f r64.3<4;1,0>:b
        mov (8|M0) r100.0<1>:f r68.3<4;1,0>:b
        mov (8|M0) r101.0<1>:f r72.3<4;1,0>:b
        mov (8|M0) r102.0<1>:f r76.3<4;1,0>:b
        mov (8|M0) r95.0<1>:f r64.2<4;1,0>:b
        mov (8|M0) r96.0<1>:f r68.2<4;1,0>:b
        mov (8|M0) r97.0<1>:f r72.2<4;1,0>:b
        mov (8|M0) r98.0<1>:f r76.2<4;1,0>:b
        mov (8|M0) r91.0<1>:f r64.1<4;1,0>:b
        mov (8|M0) r92.0<1>:f r68.1<4;1,0>:b
        mov (8|M0) r93.0<1>:f r72.1<4;1,0>:b
        mov (8|M0) r94.0<1>:f r76.1<4;1,0>:b
        sync.nop null {A@1}
        mov (8|M0) r87.0<1>:f r64.0<4;1,0>:b
        mov (8|M0) r88.0<1>:f r68.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r72.0<4;1,0>:b
        mov (8|M0) r90.0<1>:f r76.0<4;1,0>:b
        sync.nop null {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r99.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r51.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r101.0<1;0>:f r35.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r102.0<1;0>:f r51.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r50.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r97.0<1;0>:f r34.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r98.0<1;0>:f r50.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r49.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r93.0<1;0>:f r33.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r94.0<1;0>:f r49.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r88.0<1;0>:f r48.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r89.0<1;0>:f r32.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r90.0<1;0>:f r48.0<1>:f {F@4}
        mov (8|M0) r99.0<1>:f r66.3<4;1,0>:b
        mov (8|M0) r100.0<1>:f r70.3<4;1,0>:b
        mov (8|M0) r101.0<1>:f r74.3<4;1,0>:b
        mov (8|M0) r102.0<1>:f r78.3<4;1,0>:b
        mov (8|M0) r95.0<1>:f r66.2<4;1,0>:b
        mov (8|M0) r96.0<1>:f r70.2<4;1,0>:b
        mov (8|M0) r97.0<1>:f r74.2<4;1,0>:b
        mov (8|M0) r98.0<1>:f r78.2<4;1,0>:b
        mov (8|M0) r91.0<1>:f r66.1<4;1,0>:b
        mov (8|M0) r92.0<1>:f r70.1<4;1,0>:b
        mov (8|M0) r93.0<1>:f r74.1<4;1,0>:b
        mov (8|M0) r94.0<1>:f r78.1<4;1,0>:b
        sync.nop null {A@1}
        mov (8|M0) r87.0<1>:f r66.0<4;1,0>:b
        mov (8|M0) r88.0<1>:f r70.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r74.0<4;1,0>:b
        mov (8|M0) r90.0<1>:f r78.0<4;1,0>:b
        sync.nop null {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r99.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r59.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r101.0<1;0>:f r43.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r102.0<1;0>:f r59.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r58.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r97.0<1;0>:f r42.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r98.0<1;0>:f r58.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r57.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r93.0<1;0>:f r41.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r94.0<1;0>:f r57.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r88.0<1;0>:f r56.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r89.0<1;0>:f r40.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r90.0<1;0>:f r56.0<1>:f {F@4}
        mov (8|M0) r99.0<1>:f r67.3<4;1,0>:b
        mov (8|M0) r100.0<1>:f r71.3<4;1,0>:b
        mov (8|M0) r101.0<1>:f r75.3<4;1,0>:b
        mov (8|M0) r102.0<1>:f r79.3<4;1,0>:b
        mov (8|M0) r95.0<1>:f r67.2<4;1,0>:b
        mov (8|M0) r96.0<1>:f r71.2<4;1,0>:b
        mov (8|M0) r97.0<1>:f r75.2<4;1,0>:b
        mov (8|M0) r98.0<1>:f r79.2<4;1,0>:b
        mov (8|M0) r91.0<1>:f r67.1<4;1,0>:b
        mov (8|M0) r92.0<1>:f r71.1<4;1,0>:b
        mov (8|M0) r93.0<1>:f r75.1<4;1,0>:b
        mov (8|M0) r94.0<1>:f r79.1<4;1,0>:b
        sync.nop null {A@1}
        mov (8|M0) r87.0<1>:f r67.0<4;1,0>:b
        mov (8|M0) r88.0<1>:f r71.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r75.0<4;1,0>:b
        mov (8|M0) r90.0<1>:f r79.0<4;1,0>:b
        sync.nop null {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r99.0<1;0>:f r47.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r63.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r101.0<1;0>:f r47.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r102.0<1;0>:f r63.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r46.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r62.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r97.0<1;0>:f r46.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r98.0<1;0>:f r62.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r61.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r93.0<1;0>:f r45.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r94.0<1;0>:f r61.0<1>:f {F@4}
        mad (8|M0) r103.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r44.0<1>:f
        mad (8|M0) r104.0<1>:f acc1.0<1;0>:f r88.0<1;0>:f r60.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r89.0<1;0>:f r44.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r90.0<1;0>:f r60.0<1>:f {F@4}
        sync.nop null {A@1}
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r103.0<1;0>:f r83.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r104.0<1;0>:f r84.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r105.0<1;0>:f r85.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r106.0<1;0>:f r86.0<1>:f
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 1024:uw
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1024:uw
        add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 1024:uw
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 1024:uw
        sync.nop null {A@1}
        send.ugm (8|M0) r32 r4 null:0 a0.0 0x22804500 {ExBSO,$0}
        send.ugm (8|M0) r40 r6 null:0 a0.0 0x22804500 {ExBSO,$2}
        send.ugm (8|M0) r48 r8 null:0 a0.0 0x22804500 {ExBSO,$4}
        send.ugm (8|M0) r56 r10 null:0 a0.0 0x22804500 {ExBSO,$6}
(W)     add (1|M0) r3.2<1>:d r3.2<0;1,0>:d -2:w
(W)     cmp (8|M0) (gt)f0.0 null<1>:d r3.2<0;1,0>:d 0:w {A@1}
        sync.allwr null
        add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud 256:uw
        add (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud 256:uw
        add (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 256:uw
        add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 256:uw
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 16:uw
(W)     add (1|M0) r25.0<1>:ud r25.0<0;1,0>:ud 16:uw
        sync.nop null {A@1}
// Suppress the final lookahead for all lanes, including on the last row pair.
(W&f0.0) send.ugm (8|M0) r64 r12 null:0 a0.1 0x22403500 {ExBSO,$8}
(W&f0.0) send.ugm (8|M0) r68 r13 null:0 a0.1 0x22403500 {ExBSO,$9}
(W&f0.0) send.ugm (8|M0) r72 r14 null:0 a0.1 0x22403500 {ExBSO,$10}
(W&f0.0) send.ugm (8|M0) r76 r15 null:0 a0.1 0x22403500 {ExBSO,$11}
(W&f0.0) send.ugm (1|M0) r80 r24 null:0 a0.2 0x2210B500 {ExBSO,$12}
(W&f0.0) send.ugm (1|M0) r81 r25 null:0 a0.2 0x2210B500 {ExBSO,$13}
        mov (8|M0) r83.0<2>:uw r124.0<1;2,0>:uw
        mov (8|M0) r84.0<2>:uw r124.4<1;2,0>:uw
        mov (8|M0) r85.0<2>:uw r125.0<1;2,0>:uw
        mov (8|M0) r86.0<2>:uw r125.4<1;2,0>:uw
        sync.nop null {A@1}
        mov (8|M0) r83.0<1>:f r83.0<2;1,0>:hf
        mov (8|M0) r84.0<1>:f r84.0<2;1,0>:hf
        mov (8|M0) r85.0<1>:f r85.0<2;1,0>:hf
        mov (8|M0) r86.0<1>:f r86.0<2;1,0>:hf
        mov (8|M0) r99.0<1>:f r109.3<4;1,0>:b
        mov (8|M0) r100.0<1>:f r113.3<4;1,0>:b
        mov (8|M0) r101.0<1>:f r117.3<4;1,0>:b
        mov (8|M0) r102.0<1>:f r121.3<4;1,0>:b
        mov (8|M0) r95.0<1>:f r109.2<4;1,0>:b
        mov (8|M0) r96.0<1>:f r113.2<4;1,0>:b
        mov (8|M0) r97.0<1>:f r117.2<4;1,0>:b
        mov (8|M0) r98.0<1>:f r121.2<4;1,0>:b
        mov (8|M0) r91.0<1>:f r109.1<4;1,0>:b
        mov (8|M0) r92.0<1>:f r113.1<4;1,0>:b
        mov (8|M0) r93.0<1>:f r117.1<4;1,0>:b
        mov (8|M0) r94.0<1>:f r121.1<4;1,0>:b
        sync.nop null {A@1}
        mov (8|M0) r87.0<1>:f r109.0<4;1,0>:b
        mov (8|M0) r88.0<1>:f r113.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r117.0<4;1,0>:b
        mov (8|M0) r90.0<1>:f r121.0<4;1,0>:b
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r99.0<1;1,0>:f r39.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r100.0<1;1,0>:f r55.0<1;1,0>:f
        mul (8|M0) r105.0<1>:f r101.0<1;1,0>:f r39.0<1;1,0>:f
        mul (8|M0) r106.0<1>:f r102.0<1;1,0>:f r55.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r54.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r97.0<1;0>:f r38.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r98.0<1;0>:f r54.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r53.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r93.0<1;0>:f r37.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r94.0<1;0>:f r53.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r88.0<1;0>:f r52.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r89.0<1;0>:f r36.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r90.0<1;0>:f r52.0<1>:f {F@4}
        mov (8|M0) r99.0<1>:f r108.3<4;1,0>:b
        mov (8|M0) r100.0<1>:f r112.3<4;1,0>:b
        mov (8|M0) r101.0<1>:f r116.3<4;1,0>:b
        mov (8|M0) r102.0<1>:f r120.3<4;1,0>:b
        mov (8|M0) r95.0<1>:f r108.2<4;1,0>:b
        mov (8|M0) r96.0<1>:f r112.2<4;1,0>:b
        mov (8|M0) r97.0<1>:f r116.2<4;1,0>:b
        mov (8|M0) r98.0<1>:f r120.2<4;1,0>:b
        mov (8|M0) r91.0<1>:f r108.1<4;1,0>:b
        mov (8|M0) r92.0<1>:f r112.1<4;1,0>:b
        mov (8|M0) r93.0<1>:f r116.1<4;1,0>:b
        mov (8|M0) r94.0<1>:f r120.1<4;1,0>:b
        sync.nop null {A@1}
        mov (8|M0) r87.0<1>:f r108.0<4;1,0>:b
        mov (8|M0) r88.0<1>:f r112.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r116.0<4;1,0>:b
        mov (8|M0) r90.0<1>:f r120.0<4;1,0>:b
        sync.nop null {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r99.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r51.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r101.0<1;0>:f r35.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r102.0<1;0>:f r51.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r50.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r97.0<1;0>:f r34.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r98.0<1;0>:f r50.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r49.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r93.0<1;0>:f r33.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r94.0<1;0>:f r49.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r88.0<1;0>:f r48.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r89.0<1;0>:f r32.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r90.0<1;0>:f r48.0<1>:f {F@4}
        mov (8|M0) r99.0<1>:f r110.3<4;1,0>:b
        mov (8|M0) r100.0<1>:f r114.3<4;1,0>:b
        mov (8|M0) r101.0<1>:f r118.3<4;1,0>:b
        mov (8|M0) r102.0<1>:f r122.3<4;1,0>:b
        mov (8|M0) r95.0<1>:f r110.2<4;1,0>:b
        mov (8|M0) r96.0<1>:f r114.2<4;1,0>:b
        mov (8|M0) r97.0<1>:f r118.2<4;1,0>:b
        mov (8|M0) r98.0<1>:f r122.2<4;1,0>:b
        mov (8|M0) r91.0<1>:f r110.1<4;1,0>:b
        mov (8|M0) r92.0<1>:f r114.1<4;1,0>:b
        mov (8|M0) r93.0<1>:f r118.1<4;1,0>:b
        mov (8|M0) r94.0<1>:f r122.1<4;1,0>:b
        sync.nop null {A@1}
        mov (8|M0) r87.0<1>:f r110.0<4;1,0>:b
        mov (8|M0) r88.0<1>:f r114.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r118.0<4;1,0>:b
        mov (8|M0) r90.0<1>:f r122.0<4;1,0>:b
        sync.nop null {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r99.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r59.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r101.0<1;0>:f r43.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r102.0<1;0>:f r59.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r58.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r97.0<1;0>:f r42.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r98.0<1;0>:f r58.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r57.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r93.0<1;0>:f r41.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r94.0<1;0>:f r57.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r88.0<1;0>:f r56.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r89.0<1;0>:f r40.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r90.0<1;0>:f r56.0<1>:f {F@4}
        mov (8|M0) r99.0<1>:f r111.3<4;1,0>:b
        mov (8|M0) r100.0<1>:f r115.3<4;1,0>:b
        mov (8|M0) r101.0<1>:f r119.3<4;1,0>:b
        mov (8|M0) r102.0<1>:f r123.3<4;1,0>:b
        mov (8|M0) r95.0<1>:f r111.2<4;1,0>:b
        mov (8|M0) r96.0<1>:f r115.2<4;1,0>:b
        mov (8|M0) r97.0<1>:f r119.2<4;1,0>:b
        mov (8|M0) r98.0<1>:f r123.2<4;1,0>:b
        mov (8|M0) r91.0<1>:f r111.1<4;1,0>:b
        mov (8|M0) r92.0<1>:f r115.1<4;1,0>:b
        mov (8|M0) r93.0<1>:f r119.1<4;1,0>:b
        mov (8|M0) r94.0<1>:f r123.1<4;1,0>:b
        sync.nop null {A@1}
        mov (8|M0) r87.0<1>:f r111.0<4;1,0>:b
        mov (8|M0) r88.0<1>:f r115.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r119.0<4;1,0>:b
        mov (8|M0) r90.0<1>:f r123.0<4;1,0>:b
        sync.nop null {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r99.0<1;0>:f r47.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r63.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r101.0<1;0>:f r47.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r102.0<1;0>:f r63.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r46.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r62.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r97.0<1;0>:f r46.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r98.0<1;0>:f r62.0<1>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r61.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r93.0<1;0>:f r45.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r94.0<1;0>:f r61.0<1>:f {F@4}
        mad (8|M0) r103.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r44.0<1>:f
        mad (8|M0) r104.0<1>:f acc1.0<1;0>:f r88.0<1;0>:f r60.0<1>:f
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r89.0<1;0>:f r44.0<1>:f {F@4}
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r90.0<1;0>:f r60.0<1>:f {F@4}
        sync.nop null {A@1}
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r103.0<1;0>:f r83.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r104.0<1;0>:f r84.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r105.0<1;0>:f r85.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r106.0<1;0>:f r86.0<1>:f
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 1024:uw
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1024:uw
        add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 1024:uw
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 1024:uw
        sync.nop null {A@1}
(W&f0.0) jmpi Lpanels
// Match hc_combine's split exp2 and large-divisor rescaling. Each gate serves two lanes.
        mov (8|M0) r4.0<1>:ud r18.0<1;2,0>:ud
(W)     mov (1|M0) r5.0<1>:f 0xBF317200:f
(W)     mov (1|M0) r5.1<1>:f 0xB5BFBE8E:f
        mul (8|M0) r6.0<1>:f r4.0<1;1,0>:f -1.442695e+00:f {A@1}
        rndz (8|M0) r6.0<1>:f r6.0<1;1,0>:f {F@1}
        mad (8|M0) r7.0<1>:f -r4.0<1;0>:f r5.0<0;0>:f r6.0<1>:f {F@1}
        mad (8|M0) r7.0<1>:f r7.0<1;0>:f r5.1<0;0>:f r6.0<1>:f {F@1}
        math.exp (8|M0) r8.0<1>:f r6.0<1;1,0>:f {@1,$12}
        mul (8|M0) r7.0<1>:f r7.0<1;1,0>:f 1.442695e+00:f {F@1}
        math.exp (8|M0) r9.0<1>:f r7.0<1;1,0>:f {@1,$13}
        cmp (8|M0) (gt)f0.0 null<1>:f r4.0<1;1,0>:f 105.0:f
        cmp (8|M0) (lt)f0.1 null<1>:f r4.0<1;1,0>:f -105.0:f
        sync.nop null {$12.dst}
        mul (8|M0) r10.0<1>:f r8.0<1;1,0>:f r9.0<1;1,0>:f {$13.dst}
        add (8|M0) r10.0<1>:f r10.0<1;1,0>:f 1.0:f {F@1}
        cmp (8|M0) (ge)f1.0 null<1>:ud r10.0<1;1,0>:ud 0x64000000:ud {A@1}
        mov (8|M0) r11.0<1>:f 1.0:f
(W&f1.0) mov (8|M0) r11.0<1>:f 0x2F800000:f {A@1}
        mul (8|M0) r10.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f {F@1}
        math.inv (8|M0) r12.0<1>:f r10.0<1;1,0>:f {@1,$14}
        mul (8|M0) r13.0<1>:f r12.0<1;1,0>:f 2.0:f {$14.dst}
        mul (8|M0) r13.0<1>:f r13.0<1;1,0>:f r11.0<1;1,0>:f {F@1}
(W&f0.0) mov (8|M0) r13.0<1>:f 2.0:f {F@1}
(W&f0.1) mov (8|M0) r13.0<1>:f 0.0:f {F@1}
// Fold adjacent lanes in the dense_proj_q8 sum16 tree before the residual FMA.
(W)     add (1|M0) r32.0<1>:f r20.0<0;1,0>:f r20.1<0;1,0>:f {A@1}
(W)     add (1|M0) r32.1<1>:f r20.2<0;1,0>:f r20.3<0;1,0>:f {A@1}
(W)     add (1|M0) r32.2<1>:f r20.4<0;1,0>:f r20.5<0;1,0>:f {A@1}
(W)     add (1|M0) r32.3<1>:f r20.6<0;1,0>:f r20.7<0;1,0>:f {A@1}
(W)     add (1|M0) r33.0<1>:f r21.0<0;1,0>:f r21.1<0;1,0>:f {A@1}
(W)     add (1|M0) r33.1<1>:f r21.2<0;1,0>:f r21.3<0;1,0>:f {A@1}
(W)     add (1|M0) r33.2<1>:f r21.4<0;1,0>:f r21.5<0;1,0>:f {A@1}
(W)     add (1|M0) r33.3<1>:f r21.6<0;1,0>:f r21.7<0;1,0>:f {A@1}
(W)     add (1|M0) r34.0<1>:f r22.0<0;1,0>:f r22.1<0;1,0>:f {A@1}
(W)     add (1|M0) r34.1<1>:f r22.2<0;1,0>:f r22.3<0;1,0>:f {A@1}
(W)     add (1|M0) r34.2<1>:f r22.4<0;1,0>:f r22.5<0;1,0>:f {A@1}
(W)     add (1|M0) r34.3<1>:f r22.6<0;1,0>:f r22.7<0;1,0>:f {A@1}
(W)     add (1|M0) r35.0<1>:f r23.0<0;1,0>:f r23.1<0;1,0>:f {A@1}
(W)     add (1|M0) r35.1<1>:f r23.2<0;1,0>:f r23.3<0;1,0>:f {A@1}
(W)     add (1|M0) r35.2<1>:f r23.4<0;1,0>:f r23.5<0;1,0>:f {A@1}
(W)     add (1|M0) r35.3<1>:f r23.6<0;1,0>:f r23.7<0;1,0>:f {A@1}
(W)     add (1|M0) r36.0<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f {A@1}
(W)     add (1|M0) r36.1<1>:f r32.2<0;1,0>:f r32.3<0;1,0>:f {A@1}
(W)     add (1|M0) r37.0<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f {A@1}
(W)     add (1|M0) r37.1<1>:f r33.2<0;1,0>:f r33.3<0;1,0>:f {A@1}
(W)     add (1|M0) r38.0<1>:f r34.0<0;1,0>:f r34.1<0;1,0>:f {A@1}
(W)     add (1|M0) r38.1<1>:f r34.2<0;1,0>:f r34.3<0;1,0>:f {A@1}
(W)     add (1|M0) r39.0<1>:f r35.0<0;1,0>:f r35.1<0;1,0>:f {A@1}
(W)     add (1|M0) r39.1<1>:f r35.2<0;1,0>:f r35.3<0;1,0>:f {A@1}
(W)     add (1|M0) r40.0<1>:f r36.0<0;1,0>:f r36.1<0;1,0>:f {A@1}
(W)     add (1|M0) r41.0<1>:f r37.0<0;1,0>:f r37.1<0;1,0>:f {A@1}
(W)     add (1|M0) r42.0<1>:f r38.0<0;1,0>:f r38.1<0;1,0>:f {A@1}
(W)     add (1|M0) r43.0<1>:f r39.0<0;1,0>:f r39.1<0;1,0>:f {A@1}
(W)     add (1|M0) r29.0<1>:f r40.0<0;1,0>:f r41.0<0;1,0>:f {A@1}
(W)     add (1|M0) r29.1<1>:f r42.0<0;1,0>:f r43.0<0;1,0>:f {A@1}
        mov (8|M0) r14.0<1>:ud r29.0<0;2,1>:ud {A@1}
        mad (8|M0) r15.0<1>:f r17.0<1;0>:f r14.0<1;0>:f r13.0<1>:f {A@1}
        send.ugm (8|M0) null r16 r15:1 a0.3 0x220E0504 {ExBSO,A@1,$0} // Write back the residual for hc_down.
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
