// One-token Q8_0 projection. One output row per native SIMD8 subgroup, 16 subgroups in a group of 128.
// Weights: tiles of eight rows, 128-byte pieces taking turns by row. Scales: 16-byte pieces the same way.
// Lane l sums panels l and l+8 of every 16 in r20 and r21. That keeps the order of the former 16-lane sum.
// r2.0 k, r2.1 n; a0.0..3 are x, words, scales and y.
L0:
(W)     mov (8|M0) r126.0<1>:ud 0x0:ud
(W)     and (1|M0) r126.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r126.2<1>:ud r126.2<0;1,0>:ud 0x0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r126 null:0 0x0 0x021842FD {A@1,$0}
(W)     mov (8|M0) r1.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
        sync.nop null {A@1}
        sync.nop null {$0.dst}
(W)     mov (4|M0) a0.0<1>:ud r2.2<1;1,0>:ud
(W)     shl (1|M0) r3.0<1>:ud r1.1<0;1,0>:ud 4:w
(W)     add (1|M0) r3.0<1>:ud r1.8<0;1,0>:ub r3.0<0;1,0>:ud {I@1}
// Nothing to do past the last row, or when k is no multiple of 256 (a whole scale piece).
(W)     and (1|M0) r3.1<1>:ud r2.0<0;1,0>:ud 255:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.1<0;1,0>:ud 0:w {I@1}
(W&f0.0) cmp (1|M0) (lt)f0.0 null<1>:ud r3.0<0;1,0>:ud r2.1<0;1,0>:ud {A@1}
        sync.nop null {A@1}
(W&~f0.0) jmpi Lend
(W)     shr (1|M0) r3.2<1>:ud r2.0<0;1,0>:ud 8:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r3.2<0;1,0>:d 0:w {I@1}
        sync.nop null {A@1}
(W&f0.0) jmpi Lend
(W)     mov (8|M0) r16.0<1>:uw 0x76543210:v
(W)     and (1|M0) r17.1<1>:ud r3.0<0;1,0>:ud 7:w
(W)     and (1|M0) r17.2<1>:ud r3.0<0;1,0>:ud -8:w
(W)     shl (1|M0) r15.0<1>:ud r3.0<0;1,0>:ud 2:w
(W)     mul (1|M0) r17.5<1>:ud r17.2<0;1,0>:ud r2.0<0;1,0>:uw {I@2}
(W)     shl (1|M0) r17.3<1>:ud r17.1<0;1,0>:ud 7:w
(W)     shl (1|M0) r17.4<1>:ud r17.1<0;1,0>:ud 4:w
(W)     shr (1|M0) r17.6<1>:ud r17.5<0;1,0>:ud 4:w {I@3}
(W)     add (1|M0) r17.0<1>:ud r17.5<0;1,0>:ud r17.3<0;1,0>:ud {I@3}
(W)     add (1|M0) r14.0<1>:ud r17.6<0;1,0>:ud r17.4<0;1,0>:ud {I@2}
        shl (8|M0) r4.0<1>:ud r16.0<1;1,0>:uw 6:w {A@1}
        shl (8|M0) r12.0<1>:ud r16.0<1;1,0>:uw 4:w
        add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r17.0<0;1,0>:ud {A@1}
        add (8|M0) r13.0<1>:ud r12.0<1;1,0>:ud 1024:uw {A@1}
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 16:uw
        add (8|M0) r6.0<1>:ud r4.0<1;1,0>:ud 32:uw
        add (8|M0) r7.0<1>:ud r4.0<1;1,0>:ud 48:uw
        add (8|M0) r8.0<1>:ud r4.0<1;1,0>:ud 512:uw
        add (8|M0) r9.0<1>:ud r4.0<1;1,0>:ud 528:uw
        add (8|M0) r10.0<1>:ud r4.0<1;1,0>:ud 544:uw
        add (8|M0) r11.0<1>:ud r4.0<1;1,0>:ud 560:uw
        mov (8|M0) r20.0<1>:f 0.0:f
        mov (8|M0) r21.0<1>:f 0.0:f
        sync.nop null {A@1}
Lpanels:
        send.ugm (8|M0) r32 r4 null:0 a0.0 0x22403500 {ExBSO,$0}
        send.ugm (8|M0) r36 r5 null:0 a0.0 0x22403500 {ExBSO,$1}
        send.ugm (8|M0) r40 r6 null:0 a0.0 0x22403500 {ExBSO,$2}
        send.ugm (8|M0) r44 r7 null:0 a0.0 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r48 r8 null:0 a0.0 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r52 r9 null:0 a0.0 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r56 r10 null:0 a0.0 0x22403500 {ExBSO,$6}
        send.ugm (8|M0) r60 r11 null:0 a0.0 0x22403500 {ExBSO,$7}
        send.ugm (8|M0) r64 r12 null:0 a0.1 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r68 r13 null:0 a0.1 0x22403500 {ExBSO,$9}
(W)     send.ugm (1|M0) r72 r14 null:0 a0.2 0x2210B500 {ExBSO,$10}
(W)     add (1|M0) r3.2<1>:d r3.2<0;1,0>:d -1:w
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r3.2<0;1,0>:d 0:w {A@1}
        sync.allwr ($8,$9,$10,$4,$5)
(W)     mov (1|M0) r74.0<1>:f r72.0<0;1,0>:hf
(W)     mov (1|M0) r74.1<1>:f r72.0<0;1,0>:hf
(W)     mov (1|M0) r74.2<1>:f r72.1<0;1,0>:hf
(W)     mov (1|M0) r74.3<1>:f r72.1<0;1,0>:hf
(W)     mov (1|M0) r74.4<1>:f r72.2<0;1,0>:hf
(W)     mov (1|M0) r74.5<1>:f r72.2<0;1,0>:hf
(W)     mov (1|M0) r74.6<1>:f r72.3<0;1,0>:hf
(W)     mov (1|M0) r74.7<1>:f r72.3<0;1,0>:hf
(W)     mov (1|M0) r75.0<1>:f r72.4<0;1,0>:hf
(W)     mov (1|M0) r75.1<1>:f r72.4<0;1,0>:hf
(W)     mov (1|M0) r75.2<1>:f r72.5<0;1,0>:hf
(W)     mov (1|M0) r75.3<1>:f r72.5<0;1,0>:hf
(W)     mov (1|M0) r75.4<1>:f r72.6<0;1,0>:hf
(W)     mov (1|M0) r75.5<1>:f r72.6<0;1,0>:hf
(W)     mov (1|M0) r75.6<1>:f r72.7<0;1,0>:hf
(W)     mov (1|M0) r75.7<1>:f r72.7<0;1,0>:hf
        mov (8|M0) r104.0<4>:ub r64.3<4;1,0>:ub
        mov (8|M0) r105.0<4>:ub r65.3<4;1,0>:ub
        mov (8|M0) r106.0<4>:ub r66.3<4;1,0>:ub
        mov (8|M0) r107.0<4>:ub r67.3<4;1,0>:ub
        mov (8|M0) r108.0<4>:ub r68.3<4;1,0>:ub
        mov (8|M0) r109.0<4>:ub r69.3<4;1,0>:ub
        mov (8|M0) r110.0<4>:ub r70.3<4;1,0>:ub
        mov (8|M0) r111.0<4>:ub r71.3<4;1,0>:ub
        mov (8|M0) r96.0<4>:ub r64.2<4;1,0>:ub
        mov (8|M0) r97.0<4>:ub r65.2<4;1,0>:ub
        mov (8|M0) r98.0<4>:ub r66.2<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r67.2<4;1,0>:ub
        mov (8|M0) r100.0<4>:ub r68.2<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r69.2<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r70.2<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r71.2<4;1,0>:ub
        mov (8|M0) r88.0<4>:ub r64.1<4;1,0>:ub
        mov (8|M0) r89.0<4>:ub r65.1<4;1,0>:ub
        mov (8|M0) r90.0<4>:ub r66.1<4;1,0>:ub
        mov (8|M0) r91.0<4>:ub r67.1<4;1,0>:ub
        mov (8|M0) r92.0<4>:ub r68.1<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r69.1<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r70.1<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r71.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r104.0<1>:f r104.0<4;1,0>:b
        mov (8|M0) r105.0<1>:f r105.0<4;1,0>:b
        mov (8|M0) r106.0<1>:f r106.0<4;1,0>:b
        mov (8|M0) r107.0<1>:f r107.0<4;1,0>:b
        mov (8|M0) r108.0<1>:f r108.0<4;1,0>:b
        mov (8|M0) r109.0<1>:f r109.0<4;1,0>:b
        mov (8|M0) r110.0<1>:f r110.0<4;1,0>:b
        mov (8|M0) r111.0<1>:f r111.0<4;1,0>:b
        mov (8|M0) r96.0<1>:f r96.0<4;1,0>:b
        mov (8|M0) r97.0<1>:f r97.0<4;1,0>:b
        mov (8|M0) r98.0<1>:f r98.0<4;1,0>:b
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:b
        mov (8|M0) r100.0<1>:f r100.0<4;1,0>:b
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:b
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:b
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:b
        mov (8|M0) r88.0<1>:f r88.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r89.0<4;1,0>:b
        mov (8|M0) r90.0<1>:f r90.0<4;1,0>:b
        mov (8|M0) r91.0<1>:f r91.0<4;1,0>:b
        mov (8|M0) r92.0<1>:f r92.0<4;1,0>:b
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:b
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:b
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:b
        mov (8|M0) r80.0<1>:f r64.0<4;1,0>:b
        mov (8|M0) r81.0<1>:f r65.0<4;1,0>:b
        mov (8|M0) r82.0<1>:f r66.0<4;1,0>:b
        mov (8|M0) r83.0<1>:f r67.0<4;1,0>:b
        mov (8|M0) r84.0<1>:f r68.0<4;1,0>:b
        mov (8|M0) r85.0<1>:f r69.0<4;1,0>:b
        mov (8|M0) r86.0<1>:f r70.0<4;1,0>:b
        mov (8|M0) r87.0<1>:f r71.0<4;1,0>:b
        sync.nop null {A@1}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
// Contract panel words 1, 0, 2, 3 in that order, high byte first.
        mul (8|M0) acc0.0<1>:f r105.0<1;1,0>:f r39.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r109.0<1;1,0>:f r55.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r97.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r93.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r106.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r94.0<1;0>:f r57.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r107.0<1;0>:f r47.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r99.0<1;0>:f r46.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r95.0<1;0>:f r61.0<1>:f
        mad (8|M0) r76.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r44.0<1>:f
        mad (8|M0) r77.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r60.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r76.0<1;0>:f r74.0<1>:f {A@1}
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r77.0<1;0>:f r75.0<1>:f {A@1}
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 1024:uw
        add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1024:uw
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1024:uw
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 1024:uw
        add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 1024:uw
        add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 1024:uw
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 1024:uw
        add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud 1024:uw
        add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud 2048:uw
        add (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud 2048:uw
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 128:uw
        sync.nop null {A@1}
(W&f0.0) jmpi Lpanels
// Reduce adjacent pairs within each group of eight and combine the two halves last.
(W)     add (1|M0) r22.0<1>:f r20.0<0;1,0>:f r20.1<0;1,0>:f {A@1}
(W)     add (1|M0) r22.1<1>:f r20.2<0;1,0>:f r20.3<0;1,0>:f {A@1}
(W)     add (1|M0) r22.2<1>:f r20.4<0;1,0>:f r20.5<0;1,0>:f {A@1}
(W)     add (1|M0) r22.3<1>:f r20.6<0;1,0>:f r20.7<0;1,0>:f {A@1}
(W)     add (1|M0) r23.0<1>:f r21.0<0;1,0>:f r21.1<0;1,0>:f {A@1}
(W)     add (1|M0) r23.1<1>:f r21.2<0;1,0>:f r21.3<0;1,0>:f {A@1}
(W)     add (1|M0) r23.2<1>:f r21.4<0;1,0>:f r21.5<0;1,0>:f {A@1}
(W)     add (1|M0) r23.3<1>:f r21.6<0;1,0>:f r21.7<0;1,0>:f {A@1}
(W)     add (1|M0) r24.0<1>:f r22.0<0;1,0>:f r22.1<0;1,0>:f {A@1}
(W)     add (1|M0) r24.1<1>:f r22.2<0;1,0>:f r22.3<0;1,0>:f {A@1}
(W)     add (1|M0) r25.0<1>:f r23.0<0;1,0>:f r23.1<0;1,0>:f {A@1}
(W)     add (1|M0) r25.1<1>:f r23.2<0;1,0>:f r23.3<0;1,0>:f {A@1}
(W)     add (1|M0) r26.0<1>:f r24.0<0;1,0>:f r24.1<0;1,0>:f {A@1}
(W)     add (1|M0) r27.0<1>:f r25.0<0;1,0>:f r25.1<0;1,0>:f {A@1}
(W)     add (1|M0) r28.0<1>:f r26.0<0;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     send.ugm (1|M0) null r15 r28:1 a0.3 0x22008504 {ExBSO,A@1,$0}
Lend:
(W)     mov (8|M0) r127.0<1>:f r1.0<1;1,0>:f
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
