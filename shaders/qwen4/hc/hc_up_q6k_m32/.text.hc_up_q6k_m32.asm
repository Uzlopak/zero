// Four native SIMD8 subgroups per stream, each projecting two adjacent Q6_K rows.
// Keep both decoded rows in r32..95 and their scales in r96..111 across all 32 tokens.
L0:
(W)     mov (8|M0) r31.0<1>:ud 0x0:ud
(W)     and (1|M0) r31.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r31.2<1>:ud r31.2<0;1,0>:ud 0x0:ud {A@1}
(W)     send.dc0 (8|M0) r5 r31 null:0 0x0 0x022843FD {A@1,$0}
(W)     mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (8|M0) r1.0<1>:uw 0x76543210:v
(W)     shl (1|M0) r2.0<1>:ud r0.1<0;1,0>:ud 3:w
(W)     shr (1|M0) r2.1<1>:ud r0.8<0;1,0>:ub 2:w
(W)     and (1|M0) r2.2<1>:ud r0.8<0;1,0>:ub 3:w
(W)     shl (1|M0) r2.1<1>:ud r2.1<0;1,0>:ud 11:w {A@1}
(W)     shl (1|M0) r2.2<1>:ud r2.2<0;1,0>:ud 1:w {A@1}
(W)     add3 (1|M0) r2.3<1>:ud r2.0<0;0>:ud r2.1<0;0>:ud r2.2<0>:ud {A@1}
(W)     mul (1|M0) r2.3<1>:ud r2.3<0;1,0>:ud 212:uw {A@1}
(W)     mov (2|M0) a0.0<1>:ud r6.0<1;1,0>:ud {$0.dst}
(W)     add (1|M0) r16.0<1>:ud r2.3<0;1,0>:ud r5.7<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r112 r16 null:0 a0.1 0x2240E500 {ExBSO,A@1,$0}
(W)     add (1|M0) r17.0<1>:ud r16.0<0;1,0>:ud 128:ud {A@1}
(W)     send.ugm (1|M0) r116 r17 null:0 a0.1 0x2220D500 {ExBSO,A@1,$1}
(W)     add (1|M0) r18.0<1>:ud r16.0<0;1,0>:ud 192:ud {A@1}
(W)     send.ugm (1|M0) r118 r18 null:0 a0.1 0x2210B500 {ExBSO,A@1,$2}
(W)     add (1|M0) r19.0<1>:ud r16.0<0;1,0>:ud 208:ud {A@1}
(W)     send.ugm (1|M0) r119 r19 null:0 a0.1 0x22100B00 {ExBSO,A@1,$3}
(W)     add (1|M0) r20.0<1>:ud r16.0<0;1,0>:ud 212:ud {A@1}
(W)     send.ugm (1|M0) r120 r20 null:0 a0.1 0x2240E500 {ExBSO,A@1,$4}
(W)     add (1|M0) r21.0<1>:ud r16.0<0;1,0>:ud 340:ud {A@1}
(W)     send.ugm (1|M0) r124 r21 null:0 a0.1 0x2220D500 {ExBSO,A@1,$5}
(W)     add (1|M0) r22.0<1>:ud r16.0<0;1,0>:ud 404:ud {A@1}
(W)     send.ugm (1|M0) r126 r22 null:0 a0.1 0x2210B500 {ExBSO,A@1,$6}
(W)     add (1|M0) r23.0<1>:ud r16.0<0;1,0>:ud 420:ud {A@1}
(W)     send.ugm (1|M0) r127 r23 null:0 a0.1 0x22100B00 {ExBSO,A@1,$7}
(W)     shl (8|M0) r8.0<1>:ud r1.0<1;1,0>:uw 4:w
(W)     add (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud 128:ud {A@1}
(W)     add (8|M0) r10.0<1>:ud r8.0<1;1,0>:ud 256:ud {A@1}
(W)     add (8|M0) r11.0<1>:ud r8.0<1;1,0>:ud 384:ud {A@1}
(W)     add (8|M0) r12.0<1>:ud r8.0<1;1,0>:ud 512:ud {A@1}
(W)     add (8|M0) r13.0<1>:ud r8.0<1;1,0>:ud 640:ud {A@1}
(W)     add (8|M0) r14.0<1>:ud r8.0<1;1,0>:ud 768:ud {A@1}
(W)     add (8|M0) r15.0<1>:ud r8.0<1;1,0>:ud 896:ud {A@1}
(W)     send.ugm (8|M0) r128 r8 null:0 a0.0 0x22403500 {ExBSO,A@1,$8}
(W)     send.ugm (8|M0) r132 r9 null:0 a0.0 0x22403500 {ExBSO,A@1,$9}
(W)     send.ugm (8|M0) r136 r10 null:0 a0.0 0x22403500 {ExBSO,A@1,$10}
(W)     send.ugm (8|M0) r140 r11 null:0 a0.0 0x22403500 {ExBSO,A@1,$11}
(W)     send.ugm (8|M0) r144 r12 null:0 a0.0 0x22403500 {ExBSO,A@1,$12}
(W)     send.ugm (8|M0) r148 r13 null:0 a0.0 0x22403500 {ExBSO,A@1,$13}
(W)     send.ugm (8|M0) r152 r14 null:0 a0.0 0x22403500 {ExBSO,A@1,$14}
(W)     send.ugm (8|M0) r156 r15 null:0 a0.0 0x22403500 {ExBSO,A@1,$15}
(W)     shl (8|M0) r24.0<1>:ud r1.0<1;1,0>:uw 1:w
(W)     and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 8:uw {A@1}
(W)     add (8|M0) r25.0<1>:ud r24.0<1;1,0>:ud 16:uw {A@1}
(W)     mov (1|M0) r26.0<1>:ud 0x0F0F0F0F:ud
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
(W)     mov (1|M0) r27.0<1>:f r119.0<0;1,0>:hf
(W)     shr (8|M0) r28.0<1>:ud r118.0<0;1,0>:ud r24.0<1;1,0>:ud
(W)     shl (8|M0) r29.0<1>:ud r116.0<1;1,0>:ud 4:w
(W)     shr (8|M0) r30.0<1>:ud r112.0<1;1,0>:ud 0:w
(W)     mov (8|M0) r96.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r32.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r33.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r34.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r35.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r32.0<1>:f r32.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r33.0<1>:f r33.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r34.0<1>:f r34.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r35.0<1>:f r35.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r118.0<0;1,0>:ud r25.0<1;1,0>:ud
(W)     shl (8|M0) r29.0<1>:ud r116.0<1;1,0>:ud 2:w
(W)     shr (8|M0) r30.0<1>:ud r113.0<1;1,0>:ud 0:w
(W)     mov (8|M0) r97.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r36.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r37.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r38.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r39.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r36.0<1>:f r36.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r37.0<1>:f r37.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r38.0<1>:f r38.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r39.0<1>:f r39.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r118.1<0;1,0>:ud r24.0<1;1,0>:ud
(W)     shl (8|M0) r29.0<1>:ud r116.0<1;1,0>:ud 0:w
(W)     shr (8|M0) r30.0<1>:ud r112.0<1;1,0>:ud 4:w
(W)     mov (8|M0) r98.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r98.0<1>:f r98.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r40.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r41.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r42.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r43.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r40.0<1>:f r40.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r41.0<1>:f r41.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r42.0<1>:f r42.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r43.0<1>:f r43.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r118.1<0;1,0>:ud r25.0<1;1,0>:ud
(W)     shr (8|M0) r29.0<1>:ud r116.0<1;1,0>:ud 2:w
(W)     shr (8|M0) r30.0<1>:ud r113.0<1;1,0>:ud 4:w
(W)     mov (8|M0) r99.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r44.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r45.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r46.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r47.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r44.0<1>:f r44.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r45.0<1>:f r45.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r46.0<1>:f r46.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r47.0<1>:f r47.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r118.2<0;1,0>:ud r24.0<1;1,0>:ud
(W)     shl (8|M0) r29.0<1>:ud r117.0<1;1,0>:ud 4:w
(W)     shr (8|M0) r30.0<1>:ud r114.0<1;1,0>:ud 0:w
(W)     mov (8|M0) r100.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r100.0<1>:f r100.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r48.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r49.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r50.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r51.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r48.0<1>:f r48.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r49.0<1>:f r49.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r50.0<1>:f r50.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r51.0<1>:f r51.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r118.2<0;1,0>:ud r25.0<1;1,0>:ud
(W)     shl (8|M0) r29.0<1>:ud r117.0<1;1,0>:ud 2:w
(W)     shr (8|M0) r30.0<1>:ud r115.0<1;1,0>:ud 0:w
(W)     mov (8|M0) r101.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r101.0<1>:f r101.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r52.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r53.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r54.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r55.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r52.0<1>:f r52.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r53.0<1>:f r53.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r54.0<1>:f r54.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r55.0<1>:f r55.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r118.3<0;1,0>:ud r24.0<1;1,0>:ud
(W)     shl (8|M0) r29.0<1>:ud r117.0<1;1,0>:ud 0:w
(W)     shr (8|M0) r30.0<1>:ud r114.0<1;1,0>:ud 4:w
(W)     mov (8|M0) r102.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r56.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r57.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r58.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r59.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r56.0<1>:f r56.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r57.0<1>:f r57.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r58.0<1>:f r58.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r59.0<1>:f r59.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r118.3<0;1,0>:ud r25.0<1;1,0>:ud
(W)     shr (8|M0) r29.0<1>:ud r117.0<1;1,0>:ud 2:w
(W)     shr (8|M0) r30.0<1>:ud r115.0<1;1,0>:ud 4:w
(W)     mov (8|M0) r103.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r103.0<1>:f r103.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r60.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r61.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r62.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r63.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r60.0<1>:f r60.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r61.0<1>:f r61.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r62.0<1>:f r62.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r63.0<1>:f r63.0<4;1,0>:b {A@1}
(W)     mov (1|M0) r27.0<1>:f r127.0<0;1,0>:hf
(W)     shr (8|M0) r28.0<1>:ud r126.0<0;1,0>:ud r24.0<1;1,0>:ud
(W)     shl (8|M0) r29.0<1>:ud r124.0<1;1,0>:ud 4:w
(W)     shr (8|M0) r30.0<1>:ud r120.0<1;1,0>:ud 0:w
(W)     mov (8|M0) r104.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r104.0<1>:f r104.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r64.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r65.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r66.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r67.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r64.0<1>:f r64.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r65.0<1>:f r65.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r66.0<1>:f r66.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r67.0<1>:f r67.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r126.0<0;1,0>:ud r25.0<1;1,0>:ud
(W)     shl (8|M0) r29.0<1>:ud r124.0<1;1,0>:ud 2:w
(W)     shr (8|M0) r30.0<1>:ud r121.0<1;1,0>:ud 0:w
(W)     mov (8|M0) r105.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r105.0<1>:f r105.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r68.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r69.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r70.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r71.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r68.0<1>:f r68.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r69.0<1>:f r69.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r70.0<1>:f r70.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r71.0<1>:f r71.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r126.1<0;1,0>:ud r24.0<1;1,0>:ud
(W)     shl (8|M0) r29.0<1>:ud r124.0<1;1,0>:ud 0:w
(W)     shr (8|M0) r30.0<1>:ud r120.0<1;1,0>:ud 4:w
(W)     mov (8|M0) r106.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r106.0<1>:f r106.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r72.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r73.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r74.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r75.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r72.0<1>:f r72.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r73.0<1>:f r73.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r74.0<1>:f r74.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r75.0<1>:f r75.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r126.1<0;1,0>:ud r25.0<1;1,0>:ud
(W)     shr (8|M0) r29.0<1>:ud r124.0<1;1,0>:ud 2:w
(W)     shr (8|M0) r30.0<1>:ud r121.0<1;1,0>:ud 4:w
(W)     mov (8|M0) r107.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r107.0<1>:f r107.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r76.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r77.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r78.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r79.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r76.0<1>:f r76.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r77.0<1>:f r77.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r78.0<1>:f r78.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r79.0<1>:f r79.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r126.2<0;1,0>:ud r24.0<1;1,0>:ud
(W)     shl (8|M0) r29.0<1>:ud r125.0<1;1,0>:ud 4:w
(W)     shr (8|M0) r30.0<1>:ud r122.0<1;1,0>:ud 0:w
(W)     mov (8|M0) r108.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r108.0<1>:f r108.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r80.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r81.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r82.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r83.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r80.0<1>:f r80.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r81.0<1>:f r81.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r82.0<1>:f r82.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r126.2<0;1,0>:ud r25.0<1;1,0>:ud
(W)     shl (8|M0) r29.0<1>:ud r125.0<1;1,0>:ud 2:w
(W)     shr (8|M0) r30.0<1>:ud r123.0<1;1,0>:ud 0:w
(W)     mov (8|M0) r109.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r109.0<1>:f r109.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r84.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r85.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r86.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r87.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r84.0<1>:f r84.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r126.3<0;1,0>:ud r24.0<1;1,0>:ud
(W)     shl (8|M0) r29.0<1>:ud r125.0<1;1,0>:ud 0:w
(W)     shr (8|M0) r30.0<1>:ud r122.0<1;1,0>:ud 4:w
(W)     mov (8|M0) r110.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r110.0<1>:f r110.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r88.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r89.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r90.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r91.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r88.0<1>:f r88.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r89.0<1>:f r89.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r90.0<1>:f r90.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r91.0<1>:f r91.0<4;1,0>:b {A@1}
(W)     shr (8|M0) r28.0<1>:ud r126.3<0;1,0>:ud r25.0<1;1,0>:ud
(W)     shr (8|M0) r29.0<1>:ud r125.0<1;1,0>:ud 2:w
(W)     shr (8|M0) r30.0<1>:ud r123.0<1;1,0>:ud 4:w
(W)     mov (8|M0) r111.0<1>:f r28.0<4;1,0>:b {A@1}
(W)     and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (8|M0) r30.0<1>:ud r30.0<1;0>:ud r26.0<0;0>:ud r29.0<1>:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x60606060:ud {A@1}
(W)     mul (8|M0) r111.0<1>:f r111.0<1;1,0>:f r27.0<0;1,0>:f {A@1}
(W)     xor (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x80808080:ud {A@1}
(W)     mov (8|M0) r92.0<4>:ub r30.0<4;1,0>:ub {A@1}
(W)     mov (8|M0) r93.0<4>:ub r30.1<4;1,0>:ub {A@1}
(W)     mov (8|M0) r94.0<4>:ub r30.2<4;1,0>:ub {A@1}
(W)     mov (8|M0) r95.0<4>:ub r30.3<4;1,0>:ub {A@1}
(W)     mov (8|M0) r92.0<1>:f r92.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r93.0<1>:f r93.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r94.0<1>:f r94.0<4;1,0>:b {A@1}
(W)     mov (8|M0) r95.0<1>:f r95.0<4;1,0>:b {A@1}
(W)     shl (1|M0) r200.0<1>:ud r0.8<0;1,0>:ub 3:w
(W)     mov (1|M0) r201.0<1>:ud 16:ud
(W)     mov (8|M0) r202.0<1>:f 0.0:f
// Ping-pong low projections in r128..191. Lane l takes channels 4l..4l+3 of each 32.
// A row accumulates four-value dots in part order 0, 2, 1, 3 for each half.
Lpairs:
(W)     add (8|M0) r16.0<1>:ud r8.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r17.0<1>:ud r9.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r18.0<1>:ud r10.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r19.0<1>:ud r11.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r20.0<1>:ud r12.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r21.0<1>:ud r13.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r22.0<1>:ud r14.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r23.0<1>:ud r15.0<1;1,0>:ud 1040:ud
(W)     send.ugm (8|M0) r160 r16 null:0 a0.0 0x22403500 {ExBSO,A@1,$0}
(W)     send.ugm (8|M0) r164 r17 null:0 a0.0 0x22403500 {ExBSO,A@1,$1}
(W)     send.ugm (8|M0) r168 r18 null:0 a0.0 0x22403500 {ExBSO,A@1,$2}
(W)     send.ugm (8|M0) r172 r19 null:0 a0.0 0x22403500 {ExBSO,A@1,$3}
(W)     send.ugm (8|M0) r176 r20 null:0 a0.0 0x22403500 {ExBSO,A@1,$4}
(W)     send.ugm (8|M0) r180 r21 null:0 a0.0 0x22403500 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) r184 r22 null:0 a0.0 0x22403500 {ExBSO,A@1,$6}
(W)     send.ugm (8|M0) r188 r23 null:0 a0.0 0x22403500 {ExBSO,A@1,$7}
        sync.allwr ($8,$9,$10,$11,$12,$13,$14,$15)
(W)     mul (8|M0) acc0.0<1>:f r131.0<1;1,0>:f r35.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r131.0<1;1,0>:f r67.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r130.0<1;0>:f r34.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r130.0<1;0>:f r66.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r129.0<1;0>:f r33.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r129.0<1;0>:f r65.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r128.0<1;0>:f r32.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r128.0<1;0>:f r64.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f r202.0<1;0>:f acc0.0<1;0>:f r96.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f r202.0<1;0>:f acc1.0<1;0>:f r104.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r139.0<1;1,0>:f r43.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r139.0<1;1,0>:f r75.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r138.0<1;0>:f r42.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r138.0<1;0>:f r74.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r137.0<1;0>:f r41.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r137.0<1;0>:f r73.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r136.0<1;0>:f r40.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r136.0<1;0>:f r72.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r98.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r106.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r135.0<1;1,0>:f r39.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r135.0<1;1,0>:f r71.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r134.0<1;0>:f r38.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r134.0<1;0>:f r70.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r133.0<1;0>:f r37.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r133.0<1;0>:f r69.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r132.0<1;0>:f r36.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r132.0<1;0>:f r68.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r97.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r105.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r143.0<1;1,0>:f r47.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r143.0<1;1,0>:f r79.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r142.0<1;0>:f r46.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r142.0<1;0>:f r78.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r141.0<1;0>:f r45.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r141.0<1;0>:f r77.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r140.0<1;0>:f r44.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r140.0<1;0>:f r76.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r99.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r107.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r147.0<1;1,0>:f r51.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r147.0<1;1,0>:f r83.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r146.0<1;0>:f r50.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r146.0<1;0>:f r82.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r145.0<1;0>:f r49.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r145.0<1;0>:f r81.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r144.0<1;0>:f r48.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r144.0<1;0>:f r80.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r100.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r108.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r155.0<1;1,0>:f r59.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r155.0<1;1,0>:f r91.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r154.0<1;0>:f r58.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r154.0<1;0>:f r90.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r153.0<1;0>:f r57.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r153.0<1;0>:f r89.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r152.0<1;0>:f r56.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r152.0<1;0>:f r88.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r102.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r110.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r151.0<1;1,0>:f r55.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r151.0<1;1,0>:f r87.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r150.0<1;0>:f r54.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r150.0<1;0>:f r86.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r149.0<1;0>:f r53.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r149.0<1;0>:f r85.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r148.0<1;0>:f r52.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r148.0<1;0>:f r84.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r101.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r109.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r159.0<1;1,0>:f r63.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r159.0<1;1,0>:f r95.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r158.0<1;0>:f r62.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r158.0<1;0>:f r94.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r157.0<1;0>:f r61.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r157.0<1;0>:f r93.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r156.0<1;0>:f r60.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r156.0<1;0>:f r92.0<1>:f
(W)     mad (8|M0) r192.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r103.0<1>:f
(W)     mad (8|M0) r193.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r111.0<1>:f
(W)     mov (8|M0) r194.0<1>:ud r192.0<8;4,1>:ud {A@1}
(W)     mov (8|M0) r195.0<1>:ud r192.4<8;4,1>:ud
(W)     add (8|M0) r194.0<1>:f r194.0<1;1,0>:f r195.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r195.0<1>:ud r194.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r196.0<1>:ud r194.2<4;2,1>:ud
(W)     add (4|M0) r195.0<1>:f r195.0<1;1,0>:f r196.0<1;1,0>:f {A@1}
(W)     add (1|M0) r197.0<1>:f r195.0<0;1,0>:f r195.1<0;1,0>:f {A@1}
(W)     add (1|M0) r197.1<1>:f r195.2<0;1,0>:f r195.3<0;1,0>:f
(W)     send.slm (1|M0) null r200 r197:1 0x0 0x02009504 {A@1,$8}
(W)     add (1|M0) r200.0<1>:ud r200.0<0;1,0>:ud 128:uw {$8.src}
(W)     add (1|M0) r201.0<1>:d r201.0<0;1,0>:d -1:w
(W)     cmp (1|M0) (ne)f0.0 null<1>:d r201.0<0;1,0>:d 0:w {A@1}
(W)     add (8|M0) r8.0<1>:ud r16.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r9.0<1>:ud r17.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r10.0<1>:ud r18.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r11.0<1>:ud r19.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r12.0<1>:ud r20.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r13.0<1>:ud r21.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r14.0<1>:ud r22.0<1;1,0>:ud 1040:ud
(W)     add (8|M0) r15.0<1>:ud r23.0<1;1,0>:ud 1040:ud
(W&~f0.0) jmpi Llast
(W)     send.ugm (8|M0) r128 r8 null:0 a0.0 0x22403500 {ExBSO,A@1,$8}
(W)     send.ugm (8|M0) r132 r9 null:0 a0.0 0x22403500 {ExBSO,A@1,$9}
(W)     send.ugm (8|M0) r136 r10 null:0 a0.0 0x22403500 {ExBSO,A@1,$10}
(W)     send.ugm (8|M0) r140 r11 null:0 a0.0 0x22403500 {ExBSO,A@1,$11}
(W)     send.ugm (8|M0) r144 r12 null:0 a0.0 0x22403500 {ExBSO,A@1,$12}
(W)     send.ugm (8|M0) r148 r13 null:0 a0.0 0x22403500 {ExBSO,A@1,$13}
(W)     send.ugm (8|M0) r152 r14 null:0 a0.0 0x22403500 {ExBSO,A@1,$14}
(W)     send.ugm (8|M0) r156 r15 null:0 a0.0 0x22403500 {ExBSO,A@1,$15}
Llast:
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
(W)     mul (8|M0) acc0.0<1>:f r163.0<1;1,0>:f r35.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r163.0<1;1,0>:f r67.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r34.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r162.0<1;0>:f r66.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r161.0<1;0>:f r33.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r65.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r32.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r160.0<1;0>:f r64.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f r202.0<1;0>:f acc0.0<1;0>:f r96.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f r202.0<1;0>:f acc1.0<1;0>:f r104.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r171.0<1;1,0>:f r43.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r171.0<1;1,0>:f r75.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r42.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r170.0<1;0>:f r74.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r169.0<1;0>:f r41.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r73.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r40.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r168.0<1;0>:f r72.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r98.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r106.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r167.0<1;1,0>:f r39.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r167.0<1;1,0>:f r71.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r166.0<1;0>:f r38.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r166.0<1;0>:f r70.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r165.0<1;0>:f r37.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r165.0<1;0>:f r69.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r36.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r164.0<1;0>:f r68.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r97.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r105.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r175.0<1;1,0>:f r47.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r175.0<1;1,0>:f r79.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r174.0<1;0>:f r46.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r174.0<1;0>:f r78.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r173.0<1;0>:f r45.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r173.0<1;0>:f r77.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r44.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r172.0<1;0>:f r76.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r99.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r107.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r179.0<1;1,0>:f r51.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r179.0<1;1,0>:f r83.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r178.0<1;0>:f r50.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r178.0<1;0>:f r82.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r177.0<1;0>:f r49.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r81.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r48.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r176.0<1;0>:f r80.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r100.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r108.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r187.0<1;1,0>:f r59.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r187.0<1;1,0>:f r91.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r186.0<1;0>:f r58.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r186.0<1;0>:f r90.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r185.0<1;0>:f r57.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r185.0<1;0>:f r89.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r56.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r184.0<1;0>:f r88.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r102.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r110.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r183.0<1;1,0>:f r55.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r183.0<1;1,0>:f r87.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r182.0<1;0>:f r54.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r182.0<1;0>:f r86.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r181.0<1;0>:f r53.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r181.0<1;0>:f r85.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r52.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r180.0<1;0>:f r84.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r101.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r109.0<1>:f
(W)     mul (8|M0) acc0.0<1>:f r191.0<1;1,0>:f r63.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r191.0<1;1,0>:f r95.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r190.0<1;0>:f r62.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r190.0<1;0>:f r94.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r189.0<1;0>:f r61.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r189.0<1;0>:f r93.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r60.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r188.0<1;0>:f r92.0<1>:f
(W)     mad (8|M0) r192.0<1>:f acc2.0<1;0>:f acc0.0<1;0>:f r103.0<1>:f
(W)     mad (8|M0) r193.0<1>:f acc3.0<1;0>:f acc1.0<1;0>:f r111.0<1>:f
(W)     mov (8|M0) r194.0<1>:ud r192.0<8;4,1>:ud {A@1}
(W)     mov (8|M0) r195.0<1>:ud r192.4<8;4,1>:ud
(W)     add (8|M0) r194.0<1>:f r194.0<1;1,0>:f r195.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r195.0<1>:ud r194.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r196.0<1>:ud r194.2<4;2,1>:ud
(W)     add (4|M0) r195.0<1>:f r195.0<1;1,0>:f r196.0<1;1,0>:f {A@1}
(W)     add (1|M0) r197.0<1>:f r195.0<0;1,0>:f r195.1<0;1,0>:f {A@1}
(W)     add (1|M0) r197.1<1>:f r195.2<0;1,0>:f r195.3<0;1,0>:f
(W)     send.slm (1|M0) null r200 r197:1 0x0 0x02009504 {A@1,$0}
(W)     add (1|M0) r200.0<1>:ud r200.0<0;1,0>:ud 128:uw {$0.src}
(W&f0.0) jmpi Lpairs
        sync.allrd null
(W)     send.slm (1|M0) r251 r240 null:0 0x0 0x0210001F {$11}
(W)     mov (1|M0) r250.2<1>:ud 0:ud
(W)     mov (2|M0) r250.10<1>:ub r240.11<0;1,0>:ub {A@1}
(W)     mov (8|M0) null<1>:ud r251.0<1;1,0>:ud {$11.dst}
(W)     send.gtwy (1|M0) null r250 null:0 0x0 0x02000004 {A@2,$12}
(W)     sync.bar null
// Gates are [token][stream][column]. Each native SIMD8 subgroup reads
// eight adjacent FP32 words per stream for tokens g and g+16 in decode order.
(W)     shl (1|M0) r115.1<1>:ud r0.1<0;1,0>:ud 3:w
(W)     mov (8|M0) r114.0<1>:ud r0.8<0;1,0>:ub
Lmix:
(W)     shl (8|M0) r119.0<1>:ud r114.0<1;1,0>:ud 3:w {A@1}
(W)     add (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud r1.0<1;1,0>:uw {A@1}
L8752:
(W) mov (1|M0) r2.0<1>:d 7:w
(W) shl (1|M0) r6.7<1>:d r5.4<0;1,0>:d 1:w
(W) mul (1|M0) r6.6<1>:d r5.4<0;1,0>:d 3:w
 bfn.0xEA (8|M0) r118.0<1>:ud r115.1<0;0>:ud r119.0<1;0>:ud r2.0<0>:ud {I@3} // s0|s1&s2
(W) mov (1|M0) a0.0<1>:ud r6.3<0;1,0>:d {A@1}
 add (8|M0) acc0.0<1>:d r5.4<0;1,0>:d r118.0<1;1,0>:d {I@2}
 add (8|M0) acc2.0<1>:d r6.7<0;1,0>:d r118.0<1;1,0>:d
 add (8|M0) r7.0<1>:d r6.6<0;1,0>:d r118.0<1;1,0>:d {Compacted}
 and (8|M0) r8.0<1>:d r119.0<1;1,0>:d 7:w {Compacted}
 shl (8|M0) r9.0<1>:d r118.0<1;1,0>:d 2:w {Compacted}
 shl (8|M0) r10.0<1>:d acc0.0<1;1,0>:d 2:w
 shl (8|M0) r11.0<1>:d acc2.0<1;1,0>:d 2:w
 shl (8|M0) r12.0<1>:d r7.0<1;1,0>:d 2:w {Compacted,I@5}
 send.ugm (8|M0) r123 r9 null:0 a0.0 0x22100500 {ExBSO,A@4,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
 send.ugm (8|M0) r122 r10 null:0 a0.0 0x22100500 {ExBSO,A@3,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
 send.ugm (8|M0) r121 r11 null:0 a0.0 0x22100500 {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
 send.ugm (8|M0) r120 r12 null:0 a0.0 0x22100500 {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W) mov (1|M0) r6.1<1>:f 0xB5BFBE8E:f
(W) mov (1|M0) r6.0<1>:f 0xBF317200:f
 shl (8|M0) r124.0<1>:d r8.0<1;1,0>:d 2:w {Compacted}
 shl (8|M0) r2.0<1>:d r114.0<1;1,0>:d 2:w {Compacted}
 shl (8|M0) r9.0<1>:d r114.0<1;1,0>:d 7:w {Compacted,$13.src}
(W) mul (8|M0) acc0.0<1>:d r2.0<1;1,0>:d r5.8<0;1,0>:uw {Compacted,I@2}
 sync.nop null {Compacted,$1.src}
 mach (8|M0) r3.0<1>:d r2.0<1;1,0>:d r5.4<0;1,0>:d {Compacted,$12.src}
(W) mov (1|M0) a0.2<1>:ud r6.2<0;1,0>:d {A@1}
 or (8|M0) r2.0<1>:d r124.0<1;1,0>:d r9.0<1;1,0>:d {Compacted,I@4}
 add (8|M0) acc0.0<1>:d r3.0<1;1,0>:d r118.0<1;1,0>:d {I@3}
 send.slm (8|M0) r18 r2 null:0 0x0 0x02100500 {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
 or (8|M0) r19.0<1>:d r2.0<1;1,0>:d 32:w {Compacted}
 shl (8|M0) r4.0<1>:d acc0.0<1;1,0>:d 2:w
 or (8|M0) r21.0<1>:d r2.0<1;1,0>:d 64:w {Compacted}
 send.ugm (8|M0) r10 r4 null:0 a0.2 0x22100500 {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
 sync.nop null {Compacted,$3.src}
 send.slm (8|M0) r4 r19 null:0 0x0 0x02100500 {$4} // wr:1+0, rd:1; load.slm.d32.a32
 send.slm (8|M0) r22 r21 null:0 0x0 0x02100500 {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
 add3 (8|M0) acc0.0<1>:d r3.0<1;0>:d r5.4<0;0>:d r118.0<1>:d
(W) mov (1|M0) a0.0<1>:ud r6.4<0;1,0>:d {A@1}
 add3 (8|M0) acc2.0<1>:d r3.0<1;0>:d r6.7<0;0>:d r118.0<1>:d
 mul (8|M0) r23.0<1>:f r18.0<1;1,0>:f -1.442695e+00:f {$2.dst}
 or (8|M0) r9.0<1>:d r2.0<1;1,0>:d 96:w {Compacted}
 shl (8|M0) r8.0<1>:d acc0.0<1;1,0>:d 2:w
 shl (8|M0) r7.0<1>:d r114.0<1;1,0>:d 4:w {Compacted}
 add3 (8|M0) r17.0<1>:d r3.0<1;0>:d r6.6<0;0>:d r118.0<1>:d
 shl (8|M0) r15.0<1>:d acc2.0<1;1,0>:d 2:w
 sync.nop null {Compacted,$4.dst}
 mul (8|M0) acc2.0<1>:f r4.0<1;1,0>:f -1.442695e+00:f {A@1}
 rndz (8|M0) r3.0<1>:f r23.0<1;1,0>:f {Compacted,F@2}
 send.ugm (8|M0) r16 r8 null:0 a0.2 0x22100500 {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
 sync.nop null {Compacted,$6.src}
 send.slm (8|M0) r8 r9 null:0 0x0 0x02100500 {$7} // wr:1+0, rd:1; load.slm.d32.a32
 send.ugm (8|M0) r11 r7 null:0 a0.0 0x22403500 {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
 send.ugm (8|M0) r20 r15 null:0 a0.2 0x22100500 {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
 rndz (8|M0) r26.0<1>:f acc2.0<1;1,0>:f {Compacted}
 mad (8|M0) acc2.0<1>:f -r18.0<1;0>:f r3.0<1;0>:f r6.0<0>:f {Compacted,F@2}
 mul (8|M0) acc3.0<1>:f r22.0<1;1,0>:f -1.442695e+00:f {$5.dst}
 mad (8|M0) acc0.0<1>:f -r4.0<1;0>:f r26.0<1;0>:f r6.0<0>:f {Compacted,F@3}
 mad (8|M0) acc1.0<1>:f acc2.0<1;0>:f r3.0<1;0>:f r6.1<0>:f {Compacted}
 rndz (8|M0) r28.0<1>:f acc3.0<1;1,0>:f {Compacted}
 shl (8|M0) r17.0<1>:d r17.0<1;1,0>:d 2:w {Compacted}
 mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r26.0<1;0>:f r6.1<0>:f {Compacted}
 mul (8|M0) r27.0<1>:f acc1.0<1;1,0>:f 1.442695e+00:f
 mad (8|M0) acc1.0<1>:f -r22.0<1;0>:f r28.0<1;0>:f r6.0<0>:f {Compacted,F@3}
 sync.nop null {Compacted,I@1}
 send.ugm (8|M0) r7 r17 null:0 a0.2 0x22100500 {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
 math.exp (8|M0) r23.0<1>:f r3.0<1;1,0>:f {$11}
 mul (8|M0) r2.0<1>:f acc0.0<1;1,0>:f 1.442695e+00:f
 math.exp (8|M0) r29.0<1>:f r27.0<1;1,0>:f {@3,$12}
 mul (8|M0) acc0.0<1>:f r8.0<1;1,0>:f -1.442695e+00:f {$7.dst}
 mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r28.0<1;0>:f r6.1<0>:f {Compacted}
 cmp (8|M0) (gt)f0.0 null<1>:f r18.0<1;1,0>:f 105.0:f
 math.exp (8|M0) r30.0<1>:f r26.0<1;1,0>:f {$2}
 rndz (8|M0) r9.0<1>:f acc0.0<1;1,0>:f {Compacted}
 sync.nop null {Compacted,$9.src}
 math.exp (8|M0) r15.0<1>:f r2.0<1;1,0>:f {@5,$4}
 mul (8|M0) r24.0<1>:f acc1.0<1;1,0>:f 1.442695e+00:f
 cmp (8|M0) (lt)f0.1 null<1>:f r18.0<1;1,0>:f -105.0:f
 cmp (8|M0) (gt)f1.0 null<1>:f r4.0<1;1,0>:f 105.0:f
 math.exp (8|M0) r19.0<1>:f r28.0<1;1,0>:f {$5}
 sync.nop null {Compacted,$12.dst}
 mul (8|M0) acc0.0<1>:f r23.0<1;1,0>:f r29.0<1;1,0>:f {Compacted,$11.dst}
 mad (8|M0) acc1.0<1>:f -r8.0<1;0>:f r9.0<1;0>:f r6.0<0>:f {Compacted,F@5}
 sync.nop null {Compacted,$10.src}
 math.exp (8|M0) r17.0<1>:f r24.0<1;1,0>:f {@5,$7}
 cmp (8|M0) (lt)f1.1 null<1>:f r4.0<1;1,0>:f -105.0:f
 sync.nop null {Compacted,$4.dst}
 mul (8|M0) acc2.0<1>:f r30.0<1;1,0>:f r15.0<1;1,0>:f {Compacted,$2.dst}
 add (8|M0) r23.0<1>:f acc0.0<1;1,0>:f 1.0:f {Compacted}
 mad (8|M0) acc0.0<1>:f acc1.0<1;0>:f r9.0<1;0>:f r6.1<0>:f {Compacted}
(f0.0) mov (8|M0) r23.0<1>:f 1.0:f
 cmp (8|M0) (gt)f0.0 null<1>:f r22.0<1;1,0>:f 105.0:f
 sync.nop null {Compacted,$7.dst}
 mul (8|M0) acc1.0<1>:f r19.0<1;1,0>:f r17.0<1;1,0>:f {Compacted,$5.dst}
 add (8|M0) r30.0<1>:f acc2.0<1;1,0>:f 1.0:f {Compacted}
 mul (8|M0) r31.0<1>:f acc0.0<1;1,0>:f 1.442695e+00:f
(~f0.1) sel (8|M0) r2.0<1>:f r23.0<1;1,0>:f inf:f {F@5}
(f1.0) mov (8|M0) r30.0<1>:f 1.0:f
 cmp (8|M0) (lt)f1.0 null<1>:f r22.0<1;1,0>:f -105.0:f
 math.exp (8|M0) r3.0<1>:f r9.0<1;1,0>:f {$11}
 add (8|M0) r19.0<1>:f acc1.0<1;1,0>:f 1.0:f {Compacted}
 math.exp (8|M0) r21.0<1>:f r31.0<1;1,0>:f {@5,$12}
 sync.nop null {Compacted,$11.src}
(~f1.1) sel (8|M0) r9.0<1>:f r30.0<1;1,0>:f inf:f {F@3}
(f0.0) mov (8|M0) r19.0<1>:f 1.0:f
 and (8|M0) (eq)f1.1 r15.0<1>:d r2.0<1;1,0>:d 2139095040:d {F@2}
(W) mov (1|M0) r5.1<1>:f 0x4F800000:f {Compacted}
 cmp (8|M0) (gt)f0.1 null<1>:f r8.0<1;1,0>:f 105.0:f
(~f1.0) sel (8|M0) r4.0<1>:f r19.0<1;1,0>:f inf:f {F@3}
 and (8|M0) (eq)f1.0 r17.0<1>:d r9.0<1;1,0>:d 2139095040:d {F@1}
 sync.nop null {Compacted,$12.dst}
 mul (8|M0) acc0.0<1>:f r3.0<1;1,0>:f r21.0<1;1,0>:f {Compacted,$11.dst}
 cmp (8|M0) (lt)f0.0 null<1>:f r8.0<1;1,0>:f -105.0:f
(f1.1) sel (8|M0) r21.0<1>:f r5.1<0;1,0>:f 1.0:f
 cmp (8|M0) (ge)f1.1 null<1>:ud r15.0<1;1,0>:ud 0x64000000:ud {A@1}
 add (8|M0) r3.0<1>:f acc0.0<1;1,0>:f 1.0:f {Compacted}
(W) mov (1|M0) r5.0<1>:uw f1.0<0;1,0>:uw {Compacted}
(f0.1) mov (8|M0) r3.0<1>:f 1.0:f
(f1.1) mov (8|M0) r21.0<1>:f 0x2F800000:f
(~f0.0) sel (8|M0) r18.0<1>:f r3.0<1;1,0>:f inf:f {F@2}
(W) mov (1|M0) f1.1<1>:uw r5.0<0;1,0>:uw {A@1}
 cmp (8|M0) (eq)f0.0 null<1>:d r15.0<1;1,0>:d 0:w {Compacted,F@1}
(W) mov (1|M0) r5.1<1>:hf 0x1:hf
 cmp (8|M0) (eq)f1.0 null<1>:d r17.0<1;1,0>:d 0:w
(f1.1) sel (8|M0) r23.0<1>:f r5.1<0;1,0>:f 1.0:f
(f0.0) sel (8|M0) r8.0<1>:uw r5.1<0;1,0>:uw 0x0:uw {F@2}
 cmp (8|M0) (ge)f1.1 null<1>:ud r17.0<1;1,0>:ud 0x64000000:ud {F@1}
 and (8|M0) (eq)f0.0 r19.0<1>:d r4.0<1;1,0>:d 2139095040:d
 and (8|M0) (eq)f0.1 null<1>:d r2.0<1;1,0>:d 8388607:d
(W) mov (1|M0) r3.0<1>:uw f1.0<0;1,0>:uw {Compacted}
(f1.0) sel (8|M0) r15.0<1>:uw r5.1<0;1,0>:uw 0x0:uw
 and (8|M0) (eq)f1.0 r24.0<1>:d r18.0<1;1,0>:d 2139095040:d
(f1.1) mov (8|M0) r23.0<1>:f 0x2F800000:f
 cmp (8|M0) (ge)f1.1 null<1>:ud r19.0<1;1,0>:ud 0x64000000:ud {A@1}
(f0.1) sel (8|M0) r22.0<1>:uw r5.1<0;1,0>:uw 0x0:uw
 and (8|M0) (eq)f0.1 null<1>:d r9.0<1;1,0>:d 8388607:d
(W) mov (1|M0) r3.1<1>:uw f1.0<0;1,0>:uw {Compacted}
 and (8|M0) (eq)f1.0 null<1>:d r4.0<1;1,0>:d 8388607:d
(f0.0) sel (8|M0) r27.0<1>:f r5.1<0;1,0>:f 1.0:f
(f1.1) mov (8|M0) r27.0<1>:f 0x2F800000:f
(W) mov (1|M0) f1.1<1>:uw r3.1<0;1,0>:uw {A@1}
(f0.1) sel (8|M0) r25.0<1>:uw r5.1<0;1,0>:uw 0x0:uw
(f1.0) sel (8|M0) r29.0<1>:uw r5.1<0;1,0>:uw 0x0:uw
 cmp (8|M0) (eq)f0.1 null<1>:d r19.0<1;1,0>:d 0:w
 and (8|M0) (eq)f1.0 null<1>:d r18.0<1;1,0>:d 8388607:d
 or (8|M0) (ne)f0.0 null<1>:uw r8.0<1;1,0>:uw r22.0<1;1,0>:uw
(f1.1) sel (8|M0) r8.0<1>:f r5.1<0;1,0>:f 1.0:f {I@1}
(W) mov (1|M0) f1.1<1>:uw r3.0<0;1,0>:uw {F@1}
 or (8|M0) (ne)f1.1 null<1>:uw r15.0<1;1,0>:uw r25.0<1;1,0>:uw
(f0.1) sel (8|M0) r28.0<1>:uw r5.1<0;1,0>:uw 0x0:uw
(W) mov (1|M0) r3.2<1>:uw f1.0<0;1,0>:uw {Compacted}
 cmp (8|M0) (ge)f0.1 null<1>:ud r24.0<1;1,0>:ud 0x64000000:ud
(W) mov (1|M0) r3.0<1>:uw f1.1<0;1,0>:uw {Compacted}
(W) mov (1|M0) f1.1<1>:uw r3.2<0;1,0>:uw {I@3}
 cmp (8|M0) (eq)f1.0 null<1>:d r24.0<1;1,0>:d 0:w
(W) mov (1|M0) r3.3<1>:uw f0.1<0;1,0>:uw
 mul (8|M0) r26.0<1>:f r2.0<1;1,0>:f r21.0<1;1,0>:f {Compacted}
(f1.1) sel (8|M0) r24.0<1>:uw r5.1<0;1,0>:uw 0x0:uw
(W) mov (1|M0) f1.1<1>:uw r3.3<0;1,0>:uw {I@2}
 sync.nop null {Compacted,$8.dst}
 mul (8|M0) acc0.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f {Compacted,$3.dst}
(W) not (1|M0) f0.0<1>:uw f0.0<0;1,0>:uw {Compacted}
 or (8|M0) (ne)f0.1 null<1>:uw r28.0<1;1,0>:uw r29.0<1;1,0>:uw
(f1.0) sel (8|M0) r22.0<1>:uw r5.1<0;1,0>:uw 0x0:uw
 mul (8|M0) r30.0<1>:f r9.0<1;1,0>:f r23.0<1;1,0>:f {Compacted}
 mul (8|M0) acc1.0<1>:f r16.0<1;1,0>:f r12.0<1;1,0>:f {Compacted,$6.dst}
 sync.nop null {Compacted,F@4}
 math.inv (8|M0) r26.0<1>:f r26.0<1;1,0>:f {$2}
 mul (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r123.0<1;1,0>:f {Compacted,$13.dst}
(f1.1) mov (8|M0) r8.0<1>:f 0x2F800000:f
 or (8|M0) (ne)f1.0 null<1>:uw r22.0<1;1,0>:uw r24.0<1;1,0>:uw {I@1}
(W) not (1|M0) f1.1<1>:uw r3.0<0;1,0>:uw {F@1}
 mul (8|M0) r31.0<1>:f r4.0<1;1,0>:f r27.0<1;1,0>:f {Compacted}
 math.inv (8|M0) r30.0<1>:f r30.0<1;1,0>:f {$3}
 mul (8|M0) acc2.0<1>:f r20.0<1;1,0>:f r13.0<1;1,0>:f {Compacted,$9.dst}
(W) not (1|M0) f0.1<1>:uw f0.1<0;1,0>:uw {Compacted}
 mul (8|M0) acc1.0<1>:f acc1.0<1;1,0>:f r122.0<1;1,0>:f {Compacted,$14.dst}
(f0.0) cmp (8|M0) (eq)f0.0 null<1>:f acc0.0<1;1,0>:f r2.0<1;1,0>:f
 mul (8|M0) acc0.0<1>:f r26.0<1;1,0>:f acc0.0<1;1,0>:f {$2.dst}
 mul (8|M0) r17.0<1>:f r18.0<1;1,0>:f r8.0<1;1,0>:f {Compacted}
 mul (8|M0) acc3.0<1>:f r7.0<1;1,0>:f r14.0<1;1,0>:f {Compacted,$10.dst}
 math.inv (8|M0) r31.0<1>:f r31.0<1;1,0>:f {@7,$4}
(W) not (1|M0) f1.0<1>:uw f1.0<0;1,0>:uw {Compacted}
 mul (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f r121.0<1;1,0>:f {Compacted,$15.dst}
(f1.1) cmp (8|M0) (eq)f1.1 null<1>:f acc1.0<1;1,0>:f r9.0<1;1,0>:f {I@3}
 mul (8|M0) acc1.0<1>:f r30.0<1;1,0>:f acc1.0<1;1,0>:f {$3.dst}
 mul (8|M0) r26.0<1>:f acc0.0<1;1,0>:f r21.0<1;1,0>:f {Compacted}
 math.inv (8|M0) r17.0<1>:f r17.0<1;1,0>:f {@6,$5}
 mul (8|M0) acc0.0<1>:f acc3.0<1;1,0>:f r120.0<1;1,0>:f {Compacted,$0.dst}
(f0.1) cmp (8|M0) (eq)f0.1 null<1>:f acc2.0<1;1,0>:f r4.0<1;1,0>:f {I@2}
(f0.0) mov (8|M0) r26.0<1>:f 1.0:f
 mul (8|M0) acc2.0<1>:f r31.0<1;1,0>:f acc2.0<1;1,0>:f {$4.dst}
 mul (8|M0) r30.0<1>:f acc1.0<1;1,0>:f r23.0<1;1,0>:f {Compacted}
(f1.0) cmp (8|M0) (eq)f1.0 null<1>:f acc0.0<1;1,0>:f r18.0<1;1,0>:f {I@1}
 add (8|M0) acc1.0<1>:f r26.0<1;1,0>:f 0.0:f {Compacted,F@4}
(f1.1) mov (8|M0) r30.0<1>:f 1.0:f
 mul (8|M0) r17.0<1>:f r17.0<1;1,0>:f acc0.0<1;1,0>:f {$5.dst}
 mul (8|M0) r31.0<1>:f acc2.0<1;1,0>:f r27.0<1;1,0>:f {Compacted}
 add (8|M0) r7.0<1>:f acc1.0<1;1,0>:f r30.0<1;1,0>:f {Compacted,F@3}
(f0.1) mov (8|M0) r31.0<1>:f 1.0:f
(W) mul (8|M0) acc0.0<1>:d r114.0<1;1,0>:d r5.8<0;1,0>:uw {Compacted,A@2}
 mul (8|M0) r17.0<1>:f r17.0<1;1,0>:f r8.0<1;1,0>:f {Compacted}
 add (8|M0) acc2.0<1>:f r7.0<1;1,0>:f r31.0<1;1,0>:f {Compacted,F@2}
 mach (8|M0) r3.0<1>:d r114.0<1;1,0>:d r5.4<0;1,0>:d {Compacted}
(f1.0) mov (8|M0) r17.0<1>:f 1.0:f
(W) mov (1|M0) a0.0<1>:ud r6.5<0;1,0>:d {A@1}
 add (8|M0) acc0.0<1>:d r3.0<1;1,0>:d r118.0<1;1,0>:d {I@2}
 add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f r17.0<1;1,0>:f {Compacted,F@1}
 shl (8|M0) r3.0<1>:d acc0.0<1;1,0>:d 2:w
 mul (8|M0) r17.0<1>:f acc2.0<1;1,0>:f 0.25:f {Compacted}
 send.ugm (8|M0) null r3 r17:1 a0.0 0x22000504 {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(W)     add (8|M0) r114.0<1>:ud r114.0<1;1,0>:ud 16:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r114.0<0;1,0>:ud 32:uw {A@1}
        sync.allrd null
(W&f0.0) jmpi Lmix
(W)     send.gtwy (1|M0) null r240 null:0 0x0 0x02000010 {EOT,A@1}
