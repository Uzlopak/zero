// dense_q6k_head(x, weights, y, k, n, best). Native SIMD8, one 2048-wide row per subgroup.
// The host supplies eight whole rows per group and buffers addressable with 32-bit offsets.
// Lane l keeps channels 4l..4l+3 of each 32-channel quarter in the original dot order.
// Each 212-byte block contains 128 low bytes, 64 high bytes, 16 signed scales and a padded FP16 multiplier.
L0:
(W)     mov (8|M0) r31.0<1>:ud 0x0:ud
(W)     and (1|M0) r31.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r31.2<1>:ud r31.2<0;1,0>:ud 0x0:ud {A@1}
(W)     send.dc0 (8|M0) r2 r31 null:0 0x0 0x021842FD {A@1,$0}
(W)     mov (8|M0) r255.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     shl (1|M0) r3.0<1>:ud r0.1<0;1,0>:ud 3:w
(W)     add (1|M0) r3.0<1>:ud r0.8<0;1,0>:ub r3.0<0;1,0>:ud {A@1}
(W)     mul (1|M0) r12.0<1>:ud r3.0<0;1,0>:ud 1696:uw {A@1}
(W)     shl (1|M0) r3.1<1>:ud r3.0<0;1,0>:ud 2:w {A@1}
(W)     mov (8|M0) r24.0<1>:uw 0x76543210:v
        shl (8|M0) r4.0<1>:ud r24.0<1;1,0>:uw 4:w {A@1}
        shl (8|M0) r24.0<1>:ud r24.0<1;1,0>:uw 1:w {A@1}
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 8:w {A@1}
        add (8|M0) r25.0<1>:ud r24.0<1;1,0>:ud 16:w {A@1}
(W)     mov (1|M0) r26.0<1>:ud 0x0F0F0F0F:ud
(W)     mov (1|M0) r3.2<1>:ud 4:ud
(W)     mov (4|M0) a0.0<1>:ud r2.0<1;1,0>:ud {$0.dst}
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 128:uw
        add (8|M0) r6.0<1>:ud r4.0<1;1,0>:ud 256:uw
        add (8|M0) r7.0<1>:ud r4.0<1;1,0>:ud 384:uw
        add (8|M0) r8.0<1>:ud r4.0<1;1,0>:ud 512:uw
        add (8|M0) r9.0<1>:ud r4.0<1;1,0>:ud 640:uw
        add (8|M0) r10.0<1>:ud r4.0<1;1,0>:ud 768:uw
        add (8|M0) r11.0<1>:ud r4.0<1;1,0>:ud 896:uw
        // The running sum is in the odd r29: with r108 and r104 an even register made three of one parity.
        mov (8|M0) r29.0<1>:f 0.0:f
(W)     add (1|M0) r13.0<1>:ud r12.0<0;1,0>:ud 128:ud
(W)     add (1|M0) r14.0<1>:ud r12.0<0;1,0>:ud 192:ud
(W)     add (1|M0) r15.0<1>:ud r12.0<0;1,0>:ud 208:ud
        sync.nop null {A@1}
(W)     add (1|M0) r16.0<1>:ud r12.0<0;1,0>:ud 212:uw
(W)     add (1|M0) r17.0<1>:ud r13.0<0;1,0>:ud 212:uw
(W)     add (1|M0) r18.0<1>:ud r14.0<0;1,0>:ud 212:uw
(W)     add (1|M0) r19.0<1>:ud r15.0<0;1,0>:ud 212:uw
        sync.nop null {A@1}
// Each iteration reads two blocks. Keep the second set of weights in flight on $12..$15.
Lblock:
        send.ugm (8|M0) r32 r4 null:0 a0.0 0x22403500 {ExBSO,$0}
        send.ugm (8|M0) r36 r5 null:0 a0.0 0x22403500 {ExBSO,$1}
        send.ugm (8|M0) r40 r6 null:0 a0.0 0x22403500 {ExBSO,$2}
        send.ugm (8|M0) r44 r7 null:0 a0.0 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r48 r8 null:0 a0.0 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r52 r9 null:0 a0.0 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r56 r10 null:0 a0.0 0x22403500 {ExBSO,$6}
        send.ugm (8|M0) r60 r11 null:0 a0.0 0x22403500 {ExBSO,$7}
(W)     send.ugm (1|M0) r64 r12 null:0 a0.1 0x2240E500 {ExBSO,$8}
(W)     send.ugm (1|M0) r68 r13 null:0 a0.1 0x2220D500 {ExBSO,$9}
(W)     send.ugm (1|M0) r70 r14 null:0 a0.1 0x2210B500 {ExBSO,$10}
(W)     send.ugm (1|M0) r71 r15 null:0 a0.1 0x22108500 {ExBSO,$11}
(W)     send.ugm (1|M0) r72 r16 null:0 a0.1 0x2240E500 {ExBSO,$12}
(W)     send.ugm (1|M0) r76 r17 null:0 a0.1 0x2220D500 {ExBSO,$13}
(W)     send.ugm (1|M0) r78 r18 null:0 a0.1 0x2210B500 {ExBSO,$14}
(W)     send.ugm (1|M0) r79 r19 null:0 a0.1 0x22108500 {ExBSO,$15}
(W)     add (1|M0) r3.2<1>:d r3.2<0;1,0>:d -1:w
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r3.2<0;1,0>:d 0:w {A@1}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)
// Reuse $0..$7 for the next 256 activations in r128..r159 while consuming r32..r63.
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 1024:uw
        add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1024:uw
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1024:uw
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 1024:uw
        add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 1024:uw
        add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 1024:uw
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 1024:uw
        add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud 1024:uw
        sync.nop null {A@1}
        send.ugm (8|M0) r128 r4 null:0 a0.0 0x22403500 {ExBSO,$0}
        send.ugm (8|M0) r132 r5 null:0 a0.0 0x22403500 {ExBSO,$1}
        send.ugm (8|M0) r136 r6 null:0 a0.0 0x22403500 {ExBSO,$2}
        send.ugm (8|M0) r140 r7 null:0 a0.0 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r144 r8 null:0 a0.0 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r148 r9 null:0 a0.0 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r152 r10 null:0 a0.0 0x22403500 {ExBSO,$6}
        send.ugm (8|M0) r156 r11 null:0 a0.0 0x22403500 {ExBSO,$7}
// Shift each pair of high bits into place. Adding 0x60 and flipping the sign bit
// turns each six-bit code into a signed byte without carries across byte boundaries.
(W)     mov (1|M0) r27.0<1>:f r71.0<0;1,0>:hf
        shl (8|M0) r84.0<1>:ud r68.0<1;1,0>:ud 4:w
        shl (8|M0) r85.0<1>:ud r68.0<1;1,0>:ud 2:w
        and (8|M0) r86.0<1>:ud r68.0<1;1,0>:ud 0x30303030:ud
        shr (8|M0) r87.0<1>:ud r68.0<1;1,0>:ud 2:w
        shr (8|M0) r82.0<1>:ud r64.0<1;1,0>:ud 4:w
        shr (8|M0) r83.0<1>:ud r65.0<1;1,0>:ud 4:w
        and (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud 0x30303030:ud {A@1}
        and (8|M0) r85.0<1>:ud r85.0<1;1,0>:ud 0x30303030:ud {A@1}
        and (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud 0x30303030:ud {A@1}
        bfn.0xF8 (8|M0) r80.0<1>:ud r64.0<1;0>:ud r26.0<0;0>:ud r84.0<1>:ud {A@1}
        bfn.0xF8 (8|M0) r81.0<1>:ud r65.0<1;0>:ud r26.0<0;0>:ud r85.0<1>:ud {A@1}
        bfn.0xF8 (8|M0) r82.0<1>:ud r82.0<1;0>:ud r26.0<0;0>:ud r86.0<1>:ud {A@1}
        bfn.0xF8 (8|M0) r83.0<1>:ud r83.0<1;0>:ud r26.0<0;0>:ud r87.0<1>:ud {A@1}
        add (8|M0) r80.0<1>:ud r80.0<1;1,0>:ud 0x60606060:ud {A@1}
        add (8|M0) r81.0<1>:ud r81.0<1;1,0>:ud 0x60606060:ud {A@1}
        add (8|M0) r82.0<1>:ud r82.0<1;1,0>:ud 0x60606060:ud {A@1}
        add (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 0x60606060:ud {A@1}
        xor (8|M0) r80.0<1>:ud r80.0<1;1,0>:ud 0x80808080:ud {A@1}
        xor (8|M0) r81.0<1>:ud r81.0<1;1,0>:ud 0x80808080:ud {A@1}
        xor (8|M0) r82.0<1>:ud r82.0<1;1,0>:ud 0x80808080:ud {A@1}
        xor (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 0x80808080:ud {A@1}
        shr (8|M0) r84.0<1>:ud r70.0<0;1,0>:ud r24.0<1;1,0>:ud {A@1}
        shr (8|M0) r85.0<1>:ud r70.0<0;1,0>:ud r25.0<1;1,0>:ud {A@1}
        shr (8|M0) r86.0<1>:ud r70.1<0;1,0>:ud r24.0<1;1,0>:ud {A@1}
        shr (8|M0) r87.0<1>:ud r70.1<0;1,0>:ud r25.0<1;1,0>:ud {A@1}
        mov (8|M0) r104.0<1>:f r84.0<4;1,0>:b {A@1}
        mov (8|M0) r105.0<1>:f r85.0<4;1,0>:b {A@1}
        mov (8|M0) r106.0<1>:f r86.0<4;1,0>:b {A@1}
        mov (8|M0) r107.0<1>:f r87.0<4;1,0>:b {A@1}
        mov (8|M0) r100.0<4>:ub r80.3<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r81.3<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r82.3<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r83.3<4;1,0>:ub
        mov (8|M0) r96.0<4>:ub r80.2<4;1,0>:ub
        mov (8|M0) r97.0<4>:ub r81.2<4;1,0>:ub
        mov (8|M0) r98.0<4>:ub r82.2<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r83.2<4;1,0>:ub
        mov (8|M0) r92.0<4>:ub r80.1<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r81.1<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r82.1<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r83.1<4;1,0>:ub
        mov (8|M0) r88.0<1>:f r80.0<4;1,0>:b {A@1}
        mov (8|M0) r89.0<1>:f r81.0<4;1,0>:b {A@1}
        mov (8|M0) r90.0<1>:f r82.0<4;1,0>:b {A@1}
        mov (8|M0) r91.0<1>:f r83.0<4;1,0>:b {A@1}
        mul (8|M0) r104.0<1>:f r27.0<0;1,0>:f r104.0<1;1,0>:f {A@1}
        mul (8|M0) r105.0<1>:f r27.0<0;1,0>:f r105.0<1;1,0>:f {A@1}
        mul (8|M0) r106.0<1>:f r27.0<0;1,0>:f r106.0<1;1,0>:f {A@1}
        mul (8|M0) r107.0<1>:f r27.0<0;1,0>:f r107.0<1;1,0>:f {A@1}
        mov (8|M0) r100.0<1>:f r100.0<4;1,0>:b {A@1}
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:b {A@1}
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:b {A@1}
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:b {A@1}
        mov (8|M0) r96.0<1>:f r96.0<4;1,0>:b {A@1}
        mov (8|M0) r97.0<1>:f r97.0<4;1,0>:b {A@1}
        mov (8|M0) r98.0<1>:f r98.0<4;1,0>:b {A@1}
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:b {A@1}
        mov (8|M0) r92.0<1>:f r92.0<4;1,0>:b {A@1}
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:b {A@1}
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:b {A@1}
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:b {A@1}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r100.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r101.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r102.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r103.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r95.0<1>:f
        mad (8|M0) r108.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r88.0<1>:f
        mad (8|M0) r109.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r89.0<1>:f
        mad (8|M0) r110.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r90.0<1>:f
        mad (8|M0) r111.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc0.0<1>:f r29.0<1;0>:f r108.0<1;0>:f r104.0<1>:f {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r109.0<1;0>:f r105.0<1>:f {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r110.0<1;0>:f r106.0<1>:f {A@1}
        mad (8|M0) r29.0<1>:f acc0.0<1;0>:f r111.0<1;0>:f r107.0<1>:f {A@1}
        shl (8|M0) r84.0<1>:ud r69.0<1;1,0>:ud 4:w
        shl (8|M0) r85.0<1>:ud r69.0<1;1,0>:ud 2:w
        and (8|M0) r86.0<1>:ud r69.0<1;1,0>:ud 0x30303030:ud
        shr (8|M0) r87.0<1>:ud r69.0<1;1,0>:ud 2:w
        shr (8|M0) r82.0<1>:ud r66.0<1;1,0>:ud 4:w
        shr (8|M0) r83.0<1>:ud r67.0<1;1,0>:ud 4:w
        and (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud 0x30303030:ud {A@1}
        and (8|M0) r85.0<1>:ud r85.0<1;1,0>:ud 0x30303030:ud {A@1}
        and (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud 0x30303030:ud {A@1}
        bfn.0xF8 (8|M0) r80.0<1>:ud r66.0<1;0>:ud r26.0<0;0>:ud r84.0<1>:ud {A@1}
        bfn.0xF8 (8|M0) r81.0<1>:ud r67.0<1;0>:ud r26.0<0;0>:ud r85.0<1>:ud {A@1}
        bfn.0xF8 (8|M0) r82.0<1>:ud r82.0<1;0>:ud r26.0<0;0>:ud r86.0<1>:ud {A@1}
        bfn.0xF8 (8|M0) r83.0<1>:ud r83.0<1;0>:ud r26.0<0;0>:ud r87.0<1>:ud {A@1}
        add (8|M0) r80.0<1>:ud r80.0<1;1,0>:ud 0x60606060:ud {A@1}
        add (8|M0) r81.0<1>:ud r81.0<1;1,0>:ud 0x60606060:ud {A@1}
        add (8|M0) r82.0<1>:ud r82.0<1;1,0>:ud 0x60606060:ud {A@1}
        add (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 0x60606060:ud {A@1}
        xor (8|M0) r80.0<1>:ud r80.0<1;1,0>:ud 0x80808080:ud {A@1}
        xor (8|M0) r81.0<1>:ud r81.0<1;1,0>:ud 0x80808080:ud {A@1}
        xor (8|M0) r82.0<1>:ud r82.0<1;1,0>:ud 0x80808080:ud {A@1}
        xor (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 0x80808080:ud {A@1}
        shr (8|M0) r84.0<1>:ud r70.2<0;1,0>:ud r24.0<1;1,0>:ud {A@1}
        shr (8|M0) r85.0<1>:ud r70.2<0;1,0>:ud r25.0<1;1,0>:ud {A@1}
        shr (8|M0) r86.0<1>:ud r70.3<0;1,0>:ud r24.0<1;1,0>:ud {A@1}
        shr (8|M0) r87.0<1>:ud r70.3<0;1,0>:ud r25.0<1;1,0>:ud {A@1}
        mov (8|M0) r104.0<1>:f r84.0<4;1,0>:b {A@1}
        mov (8|M0) r105.0<1>:f r85.0<4;1,0>:b {A@1}
        mov (8|M0) r106.0<1>:f r86.0<4;1,0>:b {A@1}
        mov (8|M0) r107.0<1>:f r87.0<4;1,0>:b {A@1}
        mov (8|M0) r100.0<4>:ub r80.3<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r81.3<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r82.3<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r83.3<4;1,0>:ub
        mov (8|M0) r96.0<4>:ub r80.2<4;1,0>:ub
        mov (8|M0) r97.0<4>:ub r81.2<4;1,0>:ub
        mov (8|M0) r98.0<4>:ub r82.2<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r83.2<4;1,0>:ub
        mov (8|M0) r92.0<4>:ub r80.1<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r81.1<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r82.1<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r83.1<4;1,0>:ub
        mov (8|M0) r88.0<1>:f r80.0<4;1,0>:b {A@1}
        mov (8|M0) r89.0<1>:f r81.0<4;1,0>:b {A@1}
        mov (8|M0) r90.0<1>:f r82.0<4;1,0>:b {A@1}
        mov (8|M0) r91.0<1>:f r83.0<4;1,0>:b {A@1}
        mul (8|M0) r104.0<1>:f r27.0<0;1,0>:f r104.0<1;1,0>:f {A@1}
        mul (8|M0) r105.0<1>:f r27.0<0;1,0>:f r105.0<1;1,0>:f {A@1}
        mul (8|M0) r106.0<1>:f r27.0<0;1,0>:f r106.0<1;1,0>:f {A@1}
        mul (8|M0) r107.0<1>:f r27.0<0;1,0>:f r107.0<1;1,0>:f {A@1}
        mov (8|M0) r100.0<1>:f r100.0<4;1,0>:b {A@1}
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:b {A@1}
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:b {A@1}
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:b {A@1}
        mov (8|M0) r96.0<1>:f r96.0<4;1,0>:b {A@1}
        mov (8|M0) r97.0<1>:f r97.0<4;1,0>:b {A@1}
        mov (8|M0) r98.0<1>:f r98.0<4;1,0>:b {A@1}
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:b {A@1}
        mov (8|M0) r92.0<1>:f r92.0<4;1,0>:b {A@1}
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:b {A@1}
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:b {A@1}
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:b {A@1}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r51.0<1;1,0>:f r100.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r101.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r59.0<1;1,0>:f r102.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r103.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r54.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r49.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r53.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r57.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r95.0<1>:f
        mad (8|M0) r108.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r88.0<1>:f
        mad (8|M0) r109.0<1>:f acc1.0<1;0>:f r52.0<1;0>:f r89.0<1>:f
        mad (8|M0) r110.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r90.0<1>:f
        mad (8|M0) r111.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc0.0<1>:f r29.0<1;0>:f r108.0<1;0>:f r104.0<1>:f {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r109.0<1;0>:f r105.0<1>:f {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r110.0<1;0>:f r106.0<1>:f {A@1}
        mad (8|M0) r29.0<1>:f acc0.0<1;0>:f r111.0<1;0>:f r107.0<1>:f {A@1}
// Continue the same FP32 accumulator with the second block, waiting for each half of x as needed.
        sync.allwr ($0,$1,$2,$3,$12,$13,$14,$15)
(W)     mov (1|M0) r27.0<1>:f r79.0<0;1,0>:hf
        shl (8|M0) r84.0<1>:ud r76.0<1;1,0>:ud 4:w
        shl (8|M0) r85.0<1>:ud r76.0<1;1,0>:ud 2:w
        and (8|M0) r86.0<1>:ud r76.0<1;1,0>:ud 0x30303030:ud
        shr (8|M0) r87.0<1>:ud r76.0<1;1,0>:ud 2:w
        shr (8|M0) r82.0<1>:ud r72.0<1;1,0>:ud 4:w
        shr (8|M0) r83.0<1>:ud r73.0<1;1,0>:ud 4:w
        and (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud 0x30303030:ud {A@1}
        and (8|M0) r85.0<1>:ud r85.0<1;1,0>:ud 0x30303030:ud {A@1}
        and (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud 0x30303030:ud {A@1}
        bfn.0xF8 (8|M0) r80.0<1>:ud r72.0<1;0>:ud r26.0<0;0>:ud r84.0<1>:ud {A@1}
        bfn.0xF8 (8|M0) r81.0<1>:ud r73.0<1;0>:ud r26.0<0;0>:ud r85.0<1>:ud {A@1}
        bfn.0xF8 (8|M0) r82.0<1>:ud r82.0<1;0>:ud r26.0<0;0>:ud r86.0<1>:ud {A@1}
        bfn.0xF8 (8|M0) r83.0<1>:ud r83.0<1;0>:ud r26.0<0;0>:ud r87.0<1>:ud {A@1}
        add (8|M0) r80.0<1>:ud r80.0<1;1,0>:ud 0x60606060:ud {A@1}
        add (8|M0) r81.0<1>:ud r81.0<1;1,0>:ud 0x60606060:ud {A@1}
        add (8|M0) r82.0<1>:ud r82.0<1;1,0>:ud 0x60606060:ud {A@1}
        add (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 0x60606060:ud {A@1}
        xor (8|M0) r80.0<1>:ud r80.0<1;1,0>:ud 0x80808080:ud {A@1}
        xor (8|M0) r81.0<1>:ud r81.0<1;1,0>:ud 0x80808080:ud {A@1}
        xor (8|M0) r82.0<1>:ud r82.0<1;1,0>:ud 0x80808080:ud {A@1}
        xor (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 0x80808080:ud {A@1}
        shr (8|M0) r84.0<1>:ud r78.0<0;1,0>:ud r24.0<1;1,0>:ud {A@1}
        shr (8|M0) r85.0<1>:ud r78.0<0;1,0>:ud r25.0<1;1,0>:ud {A@1}
        shr (8|M0) r86.0<1>:ud r78.1<0;1,0>:ud r24.0<1;1,0>:ud {A@1}
        shr (8|M0) r87.0<1>:ud r78.1<0;1,0>:ud r25.0<1;1,0>:ud {A@1}
        mov (8|M0) r104.0<1>:f r84.0<4;1,0>:b {A@1}
        mov (8|M0) r105.0<1>:f r85.0<4;1,0>:b {A@1}
        mov (8|M0) r106.0<1>:f r86.0<4;1,0>:b {A@1}
        mov (8|M0) r107.0<1>:f r87.0<4;1,0>:b {A@1}
        mov (8|M0) r100.0<4>:ub r80.3<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r81.3<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r82.3<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r83.3<4;1,0>:ub
        mov (8|M0) r96.0<4>:ub r80.2<4;1,0>:ub
        mov (8|M0) r97.0<4>:ub r81.2<4;1,0>:ub
        mov (8|M0) r98.0<4>:ub r82.2<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r83.2<4;1,0>:ub
        mov (8|M0) r92.0<4>:ub r80.1<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r81.1<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r82.1<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r83.1<4;1,0>:ub
        mov (8|M0) r88.0<1>:f r80.0<4;1,0>:b {A@1}
        mov (8|M0) r89.0<1>:f r81.0<4;1,0>:b {A@1}
        mov (8|M0) r90.0<1>:f r82.0<4;1,0>:b {A@1}
        mov (8|M0) r91.0<1>:f r83.0<4;1,0>:b {A@1}
        mul (8|M0) r104.0<1>:f r27.0<0;1,0>:f r104.0<1;1,0>:f {A@1}
        mul (8|M0) r105.0<1>:f r27.0<0;1,0>:f r105.0<1;1,0>:f {A@1}
        mul (8|M0) r106.0<1>:f r27.0<0;1,0>:f r106.0<1;1,0>:f {A@1}
        mul (8|M0) r107.0<1>:f r27.0<0;1,0>:f r107.0<1;1,0>:f {A@1}
        mov (8|M0) r100.0<1>:f r100.0<4;1,0>:b {A@1}
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:b {A@1}
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:b {A@1}
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:b {A@1}
        mov (8|M0) r96.0<1>:f r96.0<4;1,0>:b {A@1}
        mov (8|M0) r97.0<1>:f r97.0<4;1,0>:b {A@1}
        mov (8|M0) r98.0<1>:f r98.0<4;1,0>:b {A@1}
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:b {A@1}
        mov (8|M0) r92.0<1>:f r92.0<4;1,0>:b {A@1}
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:b {A@1}
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:b {A@1}
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:b {A@1}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r131.0<1;1,0>:f r100.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r135.0<1;1,0>:f r101.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r139.0<1;1,0>:f r102.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r143.0<1;1,0>:f r103.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r130.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r134.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r138.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r142.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r129.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r133.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r137.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r141.0<1;0>:f r95.0<1>:f
        mad (8|M0) r108.0<1>:f acc0.0<1;0>:f r128.0<1;0>:f r88.0<1>:f
        mad (8|M0) r109.0<1>:f acc1.0<1;0>:f r132.0<1;0>:f r89.0<1>:f
        mad (8|M0) r110.0<1>:f acc2.0<1;0>:f r136.0<1;0>:f r90.0<1>:f
        mad (8|M0) r111.0<1>:f acc3.0<1;0>:f r140.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc0.0<1>:f r29.0<1;0>:f r108.0<1;0>:f r104.0<1>:f {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r109.0<1;0>:f r105.0<1>:f {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r110.0<1;0>:f r106.0<1>:f {A@1}
        mad (8|M0) r29.0<1>:f acc0.0<1;0>:f r111.0<1;0>:f r107.0<1>:f {A@1}
        sync.allwr ($4,$5,$6,$7)
        shl (8|M0) r84.0<1>:ud r77.0<1;1,0>:ud 4:w
        shl (8|M0) r85.0<1>:ud r77.0<1;1,0>:ud 2:w
        and (8|M0) r86.0<1>:ud r77.0<1;1,0>:ud 0x30303030:ud
        shr (8|M0) r87.0<1>:ud r77.0<1;1,0>:ud 2:w
        shr (8|M0) r82.0<1>:ud r74.0<1;1,0>:ud 4:w
        shr (8|M0) r83.0<1>:ud r75.0<1;1,0>:ud 4:w
        and (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud 0x30303030:ud {A@1}
        and (8|M0) r85.0<1>:ud r85.0<1;1,0>:ud 0x30303030:ud {A@1}
        and (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud 0x30303030:ud {A@1}
        bfn.0xF8 (8|M0) r80.0<1>:ud r74.0<1;0>:ud r26.0<0;0>:ud r84.0<1>:ud {A@1}
        bfn.0xF8 (8|M0) r81.0<1>:ud r75.0<1;0>:ud r26.0<0;0>:ud r85.0<1>:ud {A@1}
        bfn.0xF8 (8|M0) r82.0<1>:ud r82.0<1;0>:ud r26.0<0;0>:ud r86.0<1>:ud {A@1}
        bfn.0xF8 (8|M0) r83.0<1>:ud r83.0<1;0>:ud r26.0<0;0>:ud r87.0<1>:ud {A@1}
        add (8|M0) r80.0<1>:ud r80.0<1;1,0>:ud 0x60606060:ud {A@1}
        add (8|M0) r81.0<1>:ud r81.0<1;1,0>:ud 0x60606060:ud {A@1}
        add (8|M0) r82.0<1>:ud r82.0<1;1,0>:ud 0x60606060:ud {A@1}
        add (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 0x60606060:ud {A@1}
        xor (8|M0) r80.0<1>:ud r80.0<1;1,0>:ud 0x80808080:ud {A@1}
        xor (8|M0) r81.0<1>:ud r81.0<1;1,0>:ud 0x80808080:ud {A@1}
        xor (8|M0) r82.0<1>:ud r82.0<1;1,0>:ud 0x80808080:ud {A@1}
        xor (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 0x80808080:ud {A@1}
        shr (8|M0) r84.0<1>:ud r78.2<0;1,0>:ud r24.0<1;1,0>:ud {A@1}
        shr (8|M0) r85.0<1>:ud r78.2<0;1,0>:ud r25.0<1;1,0>:ud {A@1}
        shr (8|M0) r86.0<1>:ud r78.3<0;1,0>:ud r24.0<1;1,0>:ud {A@1}
        shr (8|M0) r87.0<1>:ud r78.3<0;1,0>:ud r25.0<1;1,0>:ud {A@1}
        mov (8|M0) r104.0<1>:f r84.0<4;1,0>:b {A@1}
        mov (8|M0) r105.0<1>:f r85.0<4;1,0>:b {A@1}
        mov (8|M0) r106.0<1>:f r86.0<4;1,0>:b {A@1}
        mov (8|M0) r107.0<1>:f r87.0<4;1,0>:b {A@1}
        mov (8|M0) r100.0<4>:ub r80.3<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r81.3<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r82.3<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r83.3<4;1,0>:ub
        mov (8|M0) r96.0<4>:ub r80.2<4;1,0>:ub
        mov (8|M0) r97.0<4>:ub r81.2<4;1,0>:ub
        mov (8|M0) r98.0<4>:ub r82.2<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r83.2<4;1,0>:ub
        mov (8|M0) r92.0<4>:ub r80.1<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r81.1<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r82.1<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r83.1<4;1,0>:ub
        mov (8|M0) r88.0<1>:f r80.0<4;1,0>:b {A@1}
        mov (8|M0) r89.0<1>:f r81.0<4;1,0>:b {A@1}
        mov (8|M0) r90.0<1>:f r82.0<4;1,0>:b {A@1}
        mov (8|M0) r91.0<1>:f r83.0<4;1,0>:b {A@1}
        mul (8|M0) r104.0<1>:f r27.0<0;1,0>:f r104.0<1;1,0>:f {A@1}
        mul (8|M0) r105.0<1>:f r27.0<0;1,0>:f r105.0<1;1,0>:f {A@1}
        mul (8|M0) r106.0<1>:f r27.0<0;1,0>:f r106.0<1;1,0>:f {A@1}
        mul (8|M0) r107.0<1>:f r27.0<0;1,0>:f r107.0<1;1,0>:f {A@1}
        mov (8|M0) r100.0<1>:f r100.0<4;1,0>:b {A@1}
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:b {A@1}
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:b {A@1}
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:b {A@1}
        mov (8|M0) r96.0<1>:f r96.0<4;1,0>:b {A@1}
        mov (8|M0) r97.0<1>:f r97.0<4;1,0>:b {A@1}
        mov (8|M0) r98.0<1>:f r98.0<4;1,0>:b {A@1}
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:b {A@1}
        mov (8|M0) r92.0<1>:f r92.0<4;1,0>:b {A@1}
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:b {A@1}
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:b {A@1}
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:b {A@1}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r147.0<1;1,0>:f r100.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r151.0<1;1,0>:f r101.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r155.0<1;1,0>:f r102.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r159.0<1;1,0>:f r103.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r146.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r150.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r154.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r158.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r145.0<1;0>:f r92.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r149.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r153.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r157.0<1;0>:f r95.0<1>:f
        mad (8|M0) r108.0<1>:f acc0.0<1;0>:f r144.0<1;0>:f r88.0<1>:f
        mad (8|M0) r109.0<1>:f acc1.0<1;0>:f r148.0<1;0>:f r89.0<1>:f
        mad (8|M0) r110.0<1>:f acc2.0<1;0>:f r152.0<1;0>:f r90.0<1>:f
        mad (8|M0) r111.0<1>:f acc3.0<1;0>:f r156.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc0.0<1>:f r29.0<1;0>:f r108.0<1;0>:f r104.0<1>:f {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r109.0<1;0>:f r105.0<1>:f {A@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r110.0<1;0>:f r106.0<1>:f {A@1}
        mad (8|M0) r29.0<1>:f acc0.0<1;0>:f r111.0<1;0>:f r107.0<1>:f {A@1}
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 1024:uw
        add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1024:uw
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1024:uw
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 1024:uw
        add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 1024:uw
        add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 1024:uw
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 1024:uw
        add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud 1024:uw
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 424:uw
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 424:uw
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 424:uw
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 424:uw
(W)     add (1|M0) r16.0<1>:ud r16.0<0;1,0>:ud 424:uw
(W)     add (1|M0) r17.0<1>:ud r17.0<0;1,0>:ud 424:uw
(W)     add (1|M0) r18.0<1>:ud r18.0<0;1,0>:ud 424:uw
(W)     add (1|M0) r19.0<1>:ud r19.0<0;1,0>:ud 424:uw
        sync.nop null {A@1}
(W&f0.0) jmpi Lblock
// Match dense_q6k reduction distances 4, 2, 1.
(W)     mov (4|M0) r4.0<1>:ud r29.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r5.0<1>:f r29.0<1;1,0>:f r4.0<1;1,0>:f {A@1}
(W)     add (1|M0) r6.0<1>:f r5.0<0;1,0>:f r5.2<0;1,0>:f {A@1}
(W)     add (1|M0) r6.1<1>:f r5.1<0;1,0>:f r5.3<0;1,0>:f
(W)     add (1|M0) r28.0<1>:f r6.0<0;1,0>:f r6.1<0;1,0>:f {A@1}
(W)     mov (1|M0) r4.0<1>:ud r3.1<0;1,0>:ud
(W)     send.ugm (1|M0) null r4 r28:1 a0.2 0x22008504 {ExBSO,A@1,$0}
// best = max(best, key << 32 | ~row). The key orders the scores: both zeros equal, -inf 0x00800000, a NaN or +inf above all.
// Among equal scores ~row keeps the lowest row. head_choice clears best before the head and turns it into the token after.
(W)     cmp (1|M0) (lt)f0.0 null<1>:d r28.0<0;1,0>:d 0:w {A@1}
(W)     not (1|M0) r34.0<1>:ud r3.0<0;1,0>:ud
(W)     or (1|M0) r34.1<1>:ud r28.0<0;1,0>:ud 0x80000000:ud
(W&f0.0) mov (1|M0) r34.1<1>:d -r28.0<0;1,0>:d {A@1}
(W)     cmp (1|M0) (le)f0.0 null<1>:f r28.0<0;1,0>:f 0x7F7FFFFF:f {A@1}
(W&~f0.0) mov (1|M0) r34.1<1>:ud 0xFFFFFFFF:ud {A@1}
// One lane, but the message has the size of eight: two registers of address and two of data. With one of each it hung the GPU.
(W)     mov (2|M0) r32.0<1>:ud r2.4<1;1,0>:ud
(W)     send.ugm (1|M0) null r32 r34:2 0x0 0x04000791 {A@1,$1} // atomic_umax.ugm.d64.a64
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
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
