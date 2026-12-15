L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop
        nop
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r4.0<1>:ud    r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r16.2<1>:d    r4.1<0;1,0>:d     4:w               {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.2<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L24048                  L24048
L344:
// A group owns 128 channels and 16 tokens. Lane l of native SIMD8 subgroup g
// owns channel 8*g+l for all four streams. r7..8 hold the 16 x byte offsets,
// clamped to the last live token. r1 holds the Q6_K row offsets in bytes.
(W)     shl (1|M0)               r6.7<1>:d     r4.8<0;1,0>:ub    3:w
        sync.nop                             null                             {Compacted,$0.dst}
        sync.nop null {$1.dst}
(W)     add (1|M0)               r6.7<1>:d     r5.4<0;1,0>:d     -r16.2<0;1,0>:d
(W)     sel (1|M0)    (lt)f0.0   r16.7<1>:ud   r6.7<0;1,0>:ud    0x10:uw              {I@1}
(W)     add (1|M0)               r13.1<1>:d    r16.7<0;1,0>:d    -1:w               {I@1}
        mov (8|M0)               r2.0<1>:w     0x76543210:v
(W) shl (1|M0) r5.0<1>:d r4.6<0;1,0>:d 7:w
(W) shl (1|M0) r5.2<1>:d r4.8<0;1,0>:ub 3:w
(W) add (1|M0) r5.0<1>:d r5.0<0;1,0>:d r5.2<0;1,0>:d {I@1}
        add (8|M0) r1.0<1>:d r5.0<0;1,0>:d r2.0<1;1,0>:w {I@1}
        mul (8|M0) r1.0<1>:ud r1.0<1;1,0>:ud 212:uw {I@1}
        add (8|M0) r1.0<1>:ud r1.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W) mul (1|M0) r5.1<1>:ud r5.5<0;1,0>:ud 212:uw
(W) mov (1|M0) r13.0<1>:d 0:w
(W) mov (1|M0) r13.6<1>:f 0.0:f
        add (8|M0) r7.0<1>:d r2.0<1;1,0>:w 0:w
        sel (8|M0) (lt)f0.0 r7.0<1>:ud r7.0<1;1,0>:ud r13.1<0;1,0>:ud {I@1}
        add (8|M0) r7.0<1>:d r7.0<1;1,0>:d r16.2<0;1,0>:d {I@1}
        mul (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r5.12<0;1,0>:uw {I@1}
        shl (8|M0) r7.0<1>:d r7.0<1;1,0>:d 2:w {I@1}
        add (8|M0) r7.0<1>:d r7.0<1;1,0>:d r5.7<0;1,0>:d {I@1}
        add (8|M0) r8.0<1>:d r2.0<1;1,0>:w 8:w
        sel (8|M0) (lt)f0.0 r8.0<1>:ud r8.0<1;1,0>:ud r13.1<0;1,0>:ud {I@1}
        add (8|M0) r8.0<1>:d r8.0<1;1,0>:d r16.2<0;1,0>:d {I@1}
        mul (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud r5.12<0;1,0>:uw {I@1}
        shl (8|M0) r8.0<1>:d r8.0<1;1,0>:d 2:w {I@1}
        add (8|M0) r8.0<1>:d r8.0<1;1,0>:d r5.7<0;1,0>:d {I@1}
Lstream:
// Rows are 212 bytes. Fetch d at 208, then eight signed scales per half at 192+8*h.
(W) mov (1|M0) a0.0<1>:ud r6.2<0;1,0>:d {A@1}
        add (8|M0) r3.0<1>:d r1.0<1;1,0>:d 208:w {I@2}
        send.ugm (8|M0) r21 r3 null:0 a0.0 0x22100B00 {ExBSO,A@1,$0}
        mov (8|M0) r64.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r65.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r66.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r67.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r68.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r69.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r70.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r71.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r72.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r73.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r74.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r75.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r76.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r77.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r78.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r79.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r3.0<1>:uw r21.0<2;1,0>:uw {$0.dst}
        mov (8|M0) r21.0<1>:f r3.0<1;1,0>:hf {I@1}
(W) mov (1|M0) r13.2<1>:d 0:w
Lhalf:
(W) shl (1|M0) r13.3<1>:d r13.2<0;1,0>:d 3:w {A@1}
(W) mov (1|M0) a0.0<1>:ud r6.2<0;1,0>:d {A@1}
        add3 (8|M0) r2.0<1>:d r1.0<1;0>:d r13.3<0;0>:d 192:w {I@2}
        send.ugm (8|M0) r11 r2 null:0 a0.0 0x22201500 {ExBSO,A@1,$3}
(W) shl (1|M0) r13.4<1>:d r13.2<0;1,0>:d 6:w
(W) shl (1|M0) r13.5<1>:d r13.2<0;1,0>:d 5:w
(W) shl (1|M0) r13.7<1>:d r13.2<0;1,0>:d 9:w
(W) mov (1|M0) r16.0<1>:d 0:w
        sync.nop null {$3.dst}
Loctet:
// Eight Q6_K values per quarter. r14..15 and r17..18 hold the low nibbles,
// r19..20 hold the high pairs. Shift by 2*q and combine before subtracting 32.
// r32..47 hold one activation vector per token. Reuse its address register
// r48..63 as the partial sum after the corresponding send completes.
// Interleave 16 independent dot products while preserving each FP32 FMA chain.
(W) mov (1|M0) a0.0<1>:ud r6.2<0;1,0>:d {A@1}
        add3 (8|M0) r2.0<1>:d r1.0<1;0>:d r13.4<0;0>:d r16.0<0>:d {A@1}
        add (8|M0) r3.0<1>:d r2.0<1;1,0>:d 32:w {I@1}
        add3 (8|M0) r9.0<1>:d r1.0<1;0>:d r13.5<0;0>:d r16.0<0>:d
        add (8|M0) r9.0<1>:d r9.0<1;1,0>:d 128:w {I@1}
        send.ugm (8|M0) r14 r2 null:0 a0.0 0x22201500 {ExBSO,A@4,$4}
        send.ugm (8|M0) r17 r3 null:0 a0.0 0x22201500 {ExBSO,A@3,$5}
        send.ugm (8|M0) r19 r9 null:0 a0.0 0x22201500 {ExBSO,A@1,$6}
(W) mad (1|M0) r16.1<1>:d r13.7<0;0>:d r16.0<0;0>:d 4:w
(W) and (1|M0) r16.3<1>:d r16.0<0;1,0>:d 16:w
(W) shr (1|M0) r16.3<1>:ud r16.3<0;1,0>:ud 1:w {I@1}
(W) mov (1|M0) a0.0<1>:ud r6.1<0;1,0>:d {A@1}
        sync.nop null {$4.dst}
        sync.nop null {$5.dst}
        sync.nop null {$6.dst}
// Quarter 0
        add (8|M0) r9.0<1>:d r7.0<1;1,0>:d r16.1<0;1,0>:d {A@1}
        add (8|M0) r10.0<1>:d r8.0<1;1,0>:d r16.1<0;1,0>:d
(W) add (1|M0) r16.1<1>:d r16.1<0;1,0>:d 128:w
(W) mov (1|M0) r48.0<1>:ud r9.0<0;1,0>:ud {I@3}
(W) mov (1|M0) r49.0<1>:ud r9.1<0;1,0>:ud
(W) mov (1|M0) r50.0<1>:ud r9.2<0;1,0>:ud
(W) mov (1|M0) r51.0<1>:ud r9.3<0;1,0>:ud
(W) mov (1|M0) r52.0<1>:ud r9.4<0;1,0>:ud
(W) mov (1|M0) r53.0<1>:ud r9.5<0;1,0>:ud
(W) mov (1|M0) r54.0<1>:ud r9.6<0;1,0>:ud
(W) mov (1|M0) r55.0<1>:ud r9.7<0;1,0>:ud
(W) mov (1|M0) r56.0<1>:ud r10.0<0;1,0>:ud
(W) mov (1|M0) r57.0<1>:ud r10.1<0;1,0>:ud
(W) mov (1|M0) r58.0<1>:ud r10.2<0;1,0>:ud
(W) mov (1|M0) r59.0<1>:ud r10.3<0;1,0>:ud
(W) mov (1|M0) r60.0<1>:ud r10.4<0;1,0>:ud
(W) mov (1|M0) r61.0<1>:ud r10.5<0;1,0>:ud
(W) mov (1|M0) r62.0<1>:ud r10.6<0;1,0>:ud
(W) mov (1|M0) r63.0<1>:ud r10.7<0;1,0>:ud
(W) send.ugm (1|M0) r32 r48 null:0 a0.0 0x2210C500 {ExBSO,$0}
(W) send.ugm (1|M0) r33 r49 null:0 a0.0 0x2210C500 {ExBSO,$1}
(W) send.ugm (1|M0) r34 r50 null:0 a0.0 0x2210C500 {ExBSO,$2}
(W) send.ugm (1|M0) r35 r51 null:0 a0.0 0x2210C500 {ExBSO,$3}
(W) send.ugm (1|M0) r36 r52 null:0 a0.0 0x2210C500 {ExBSO,$4}
(W) send.ugm (1|M0) r37 r53 null:0 a0.0 0x2210C500 {ExBSO,$5}
(W) send.ugm (1|M0) r38 r54 null:0 a0.0 0x2210C500 {ExBSO,$6}
(W) send.ugm (1|M0) r39 r55 null:0 a0.0 0x2210C500 {ExBSO,$7}
(W) send.ugm (1|M0) r40 r56 null:0 a0.0 0x2210C500 {ExBSO,$8}
(W) send.ugm (1|M0) r41 r57 null:0 a0.0 0x2210C500 {ExBSO,$9}
(W) send.ugm (1|M0) r42 r58 null:0 a0.0 0x2210C500 {ExBSO,$10}
(W) send.ugm (1|M0) r43 r59 null:0 a0.0 0x2210C500 {ExBSO,$11}
(W) send.ugm (1|M0) r44 r60 null:0 a0.0 0x2210C500 {ExBSO,$12}
(W) send.ugm (1|M0) r45 r61 null:0 a0.0 0x2210C500 {ExBSO,$13}
(W) send.ugm (1|M0) r46 r62 null:0 a0.0 0x2210C500 {ExBSO,$14}
(W) send.ugm (1|M0) r47 r63 null:0 a0.0 0x2210C500 {ExBSO,$15}
        shr (8|M0) r30.0<1>:ud r11.0<1;1,0>:ud r16.3<0;1,0>:ud
        mov (8|M0) r30.0<1>:f r30.0<4;1,0>:b {I@1}
        mul (8|M0) r30.0<1>:f r21.0<1;1,0>:f r30.0<1;1,0>:f {A@1}
        shr (8|M0) r2.0<1>:ud r14.0<1;1,0>:ud 0:w
        shr (8|M0) r3.0<1>:ud r19.0<1;1,0>:ud 0:w
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x0F0F0F0F:ud {I@2}
        and (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x03030303:ud {I@2}
        shl (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 4:w {I@1}
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r3.0<1;1,0>:ud {I@1}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@1}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@1}
        mov (8|M0) r22.0<1>:f r2.0<4;1,0>:b {I@1}
        mov (8|M0) r31.0<4>:ub r2.1<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.2<4;1,0>:ub {A@1}
        mov (8|M0) r24.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.3<4;1,0>:ub {A@1}
        mov (8|M0) r25.0<1>:f r31.0<4;1,0>:b {A@1}
        shr (8|M0) r2.0<1>:ud r15.0<1;1,0>:ud 0:w
        shr (8|M0) r3.0<1>:ud r20.0<1;1,0>:ud 0:w
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x0F0F0F0F:ud {I@2}
        and (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x03030303:ud {I@2}
        shl (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 4:w {I@1}
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r3.0<1;1,0>:ud {I@1}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@1}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@1}
        mov (8|M0) r26.0<1>:f r2.0<4;1,0>:b {I@1}
        mov (8|M0) r31.0<4>:ub r2.1<4;1,0>:ub {A@1}
        mov (8|M0) r27.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.2<4;1,0>:ub {A@1}
        mov (8|M0) r28.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.3<4;1,0>:ub {A@1}
        mov (8|M0) r29.0<1>:f r31.0<4;1,0>:b {A@1}
        mad (8|M0) r48.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r32.0<0>:f {Compacted,$0.dst}
        mad (8|M0) r49.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r33.0<0>:f {Compacted,$1.dst}
        mad (8|M0) r50.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r34.0<0>:f {Compacted,$2.dst}
        mad (8|M0) r51.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r35.0<0>:f {Compacted,$3.dst}
        mad (8|M0) r52.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r36.0<0>:f {Compacted,$4.dst}
        mad (8|M0) r53.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r37.0<0>:f {Compacted,$5.dst}
        mad (8|M0) r54.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r38.0<0>:f {Compacted,$6.dst}
        mad (8|M0) r55.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r39.0<0>:f {Compacted,$7.dst}
        mad (8|M0) r56.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r40.0<0>:f {Compacted,$8.dst}
        mad (8|M0) r57.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r41.0<0>:f {Compacted,$9.dst}
        mad (8|M0) r58.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r42.0<0>:f {Compacted,$10.dst}
        mad (8|M0) r59.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r43.0<0>:f {Compacted,$11.dst}
        mad (8|M0) r60.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r44.0<0>:f {Compacted,$12.dst}
        mad (8|M0) r61.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r45.0<0>:f {Compacted,$13.dst}
        mad (8|M0) r62.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r46.0<0>:f {Compacted,$14.dst}
        mad (8|M0) r63.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r47.0<0>:f {Compacted,$15.dst}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r23.0<1;0>:f r32.1<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r23.0<1;0>:f r33.1<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r23.0<1;0>:f r34.1<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r23.0<1;0>:f r35.1<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r23.0<1;0>:f r36.1<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r23.0<1;0>:f r37.1<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r23.0<1;0>:f r38.1<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r23.0<1;0>:f r39.1<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r23.0<1;0>:f r40.1<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r23.0<1;0>:f r41.1<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r23.0<1;0>:f r42.1<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r23.0<1;0>:f r43.1<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r23.0<1;0>:f r44.1<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r23.0<1;0>:f r45.1<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r23.0<1;0>:f r46.1<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r23.0<1;0>:f r47.1<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r24.0<1;0>:f r32.2<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r24.0<1;0>:f r33.2<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r24.0<1;0>:f r34.2<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r24.0<1;0>:f r35.2<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r24.0<1;0>:f r36.2<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r24.0<1;0>:f r37.2<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r24.0<1;0>:f r38.2<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r24.0<1;0>:f r39.2<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r24.0<1;0>:f r40.2<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r24.0<1;0>:f r41.2<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r24.0<1;0>:f r42.2<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r24.0<1;0>:f r43.2<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r24.0<1;0>:f r44.2<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r24.0<1;0>:f r45.2<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r24.0<1;0>:f r46.2<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r24.0<1;0>:f r47.2<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r25.0<1;0>:f r32.3<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r25.0<1;0>:f r33.3<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r25.0<1;0>:f r34.3<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r25.0<1;0>:f r35.3<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r25.0<1;0>:f r36.3<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r25.0<1;0>:f r37.3<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r25.0<1;0>:f r38.3<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r25.0<1;0>:f r39.3<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r25.0<1;0>:f r40.3<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r25.0<1;0>:f r41.3<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r25.0<1;0>:f r42.3<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r25.0<1;0>:f r43.3<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r25.0<1;0>:f r44.3<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r25.0<1;0>:f r45.3<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r25.0<1;0>:f r46.3<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r25.0<1;0>:f r47.3<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r26.0<1;0>:f r32.4<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r26.0<1;0>:f r33.4<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r26.0<1;0>:f r34.4<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r26.0<1;0>:f r35.4<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r26.0<1;0>:f r36.4<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r26.0<1;0>:f r37.4<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r26.0<1;0>:f r38.4<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r26.0<1;0>:f r39.4<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r26.0<1;0>:f r40.4<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r26.0<1;0>:f r41.4<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r26.0<1;0>:f r42.4<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r26.0<1;0>:f r43.4<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r26.0<1;0>:f r44.4<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r26.0<1;0>:f r45.4<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r26.0<1;0>:f r46.4<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r26.0<1;0>:f r47.4<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r27.0<1;0>:f r32.5<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r27.0<1;0>:f r33.5<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r27.0<1;0>:f r34.5<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r27.0<1;0>:f r35.5<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r27.0<1;0>:f r36.5<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r27.0<1;0>:f r37.5<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r27.0<1;0>:f r38.5<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r27.0<1;0>:f r39.5<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r27.0<1;0>:f r40.5<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r27.0<1;0>:f r41.5<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r27.0<1;0>:f r42.5<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r27.0<1;0>:f r43.5<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r27.0<1;0>:f r44.5<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r27.0<1;0>:f r45.5<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r27.0<1;0>:f r46.5<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r27.0<1;0>:f r47.5<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r28.0<1;0>:f r32.6<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r28.0<1;0>:f r33.6<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r28.0<1;0>:f r34.6<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r28.0<1;0>:f r35.6<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r28.0<1;0>:f r36.6<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r28.0<1;0>:f r37.6<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r28.0<1;0>:f r38.6<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r28.0<1;0>:f r39.6<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r28.0<1;0>:f r40.6<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r28.0<1;0>:f r41.6<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r28.0<1;0>:f r42.6<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r28.0<1;0>:f r43.6<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r28.0<1;0>:f r44.6<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r28.0<1;0>:f r45.6<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r28.0<1;0>:f r46.6<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r28.0<1;0>:f r47.6<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r29.0<1;0>:f r32.7<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r29.0<1;0>:f r33.7<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r29.0<1;0>:f r34.7<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r29.0<1;0>:f r35.7<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r29.0<1;0>:f r36.7<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r29.0<1;0>:f r37.7<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r29.0<1;0>:f r38.7<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r29.0<1;0>:f r39.7<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r29.0<1;0>:f r40.7<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r29.0<1;0>:f r41.7<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r29.0<1;0>:f r42.7<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r29.0<1;0>:f r43.7<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r29.0<1;0>:f r44.7<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r29.0<1;0>:f r45.7<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r29.0<1;0>:f r46.7<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r29.0<1;0>:f r47.7<0>:f {Compacted}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r48.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r49.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r50.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r51.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r52.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r53.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r54.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r55.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r56.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r57.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r58.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r59.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r60.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r61.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r62.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r63.0<1;0>:f r30.0<1>:f {Compacted}
// Quarter 1
        add (8|M0) r9.0<1>:d r7.0<1;1,0>:d r16.1<0;1,0>:d {A@1}
        add (8|M0) r10.0<1>:d r8.0<1;1,0>:d r16.1<0;1,0>:d
(W) add (1|M0) r16.1<1>:d r16.1<0;1,0>:d 128:w
(W) mov (1|M0) r48.0<1>:ud r9.0<0;1,0>:ud {I@3}
(W) mov (1|M0) r49.0<1>:ud r9.1<0;1,0>:ud
(W) mov (1|M0) r50.0<1>:ud r9.2<0;1,0>:ud
(W) mov (1|M0) r51.0<1>:ud r9.3<0;1,0>:ud
(W) mov (1|M0) r52.0<1>:ud r9.4<0;1,0>:ud
(W) mov (1|M0) r53.0<1>:ud r9.5<0;1,0>:ud
(W) mov (1|M0) r54.0<1>:ud r9.6<0;1,0>:ud
(W) mov (1|M0) r55.0<1>:ud r9.7<0;1,0>:ud
(W) mov (1|M0) r56.0<1>:ud r10.0<0;1,0>:ud
(W) mov (1|M0) r57.0<1>:ud r10.1<0;1,0>:ud
(W) mov (1|M0) r58.0<1>:ud r10.2<0;1,0>:ud
(W) mov (1|M0) r59.0<1>:ud r10.3<0;1,0>:ud
(W) mov (1|M0) r60.0<1>:ud r10.4<0;1,0>:ud
(W) mov (1|M0) r61.0<1>:ud r10.5<0;1,0>:ud
(W) mov (1|M0) r62.0<1>:ud r10.6<0;1,0>:ud
(W) mov (1|M0) r63.0<1>:ud r10.7<0;1,0>:ud
(W) send.ugm (1|M0) r32 r48 null:0 a0.0 0x2210C500 {ExBSO,$0}
(W) send.ugm (1|M0) r33 r49 null:0 a0.0 0x2210C500 {ExBSO,$1}
(W) send.ugm (1|M0) r34 r50 null:0 a0.0 0x2210C500 {ExBSO,$2}
(W) send.ugm (1|M0) r35 r51 null:0 a0.0 0x2210C500 {ExBSO,$3}
(W) send.ugm (1|M0) r36 r52 null:0 a0.0 0x2210C500 {ExBSO,$4}
(W) send.ugm (1|M0) r37 r53 null:0 a0.0 0x2210C500 {ExBSO,$5}
(W) send.ugm (1|M0) r38 r54 null:0 a0.0 0x2210C500 {ExBSO,$6}
(W) send.ugm (1|M0) r39 r55 null:0 a0.0 0x2210C500 {ExBSO,$7}
(W) send.ugm (1|M0) r40 r56 null:0 a0.0 0x2210C500 {ExBSO,$8}
(W) send.ugm (1|M0) r41 r57 null:0 a0.0 0x2210C500 {ExBSO,$9}
(W) send.ugm (1|M0) r42 r58 null:0 a0.0 0x2210C500 {ExBSO,$10}
(W) send.ugm (1|M0) r43 r59 null:0 a0.0 0x2210C500 {ExBSO,$11}
(W) send.ugm (1|M0) r44 r60 null:0 a0.0 0x2210C500 {ExBSO,$12}
(W) send.ugm (1|M0) r45 r61 null:0 a0.0 0x2210C500 {ExBSO,$13}
(W) send.ugm (1|M0) r46 r62 null:0 a0.0 0x2210C500 {ExBSO,$14}
(W) send.ugm (1|M0) r47 r63 null:0 a0.0 0x2210C500 {ExBSO,$15}
        shr (8|M0) r30.0<1>:ud r11.0<1;1,0>:ud r16.3<0;1,0>:ud
        mov (8|M0) r31.0<4>:ub r30.2<4;1,0>:ub {A@1}
        mov (8|M0) r30.0<1>:f r31.0<4;1,0>:b {A@1}
        mul (8|M0) r30.0<1>:f r21.0<1;1,0>:f r30.0<1;1,0>:f {A@1}
        shr (8|M0) r2.0<1>:ud r17.0<1;1,0>:ud 0:w
        shr (8|M0) r3.0<1>:ud r19.0<1;1,0>:ud 2:w
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x0F0F0F0F:ud {I@2}
        and (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x03030303:ud {I@2}
        shl (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 4:w {I@1}
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r3.0<1;1,0>:ud {I@1}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@1}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@1}
        mov (8|M0) r22.0<1>:f r2.0<4;1,0>:b {I@1}
        mov (8|M0) r31.0<4>:ub r2.1<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.2<4;1,0>:ub {A@1}
        mov (8|M0) r24.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.3<4;1,0>:ub {A@1}
        mov (8|M0) r25.0<1>:f r31.0<4;1,0>:b {A@1}
        shr (8|M0) r2.0<1>:ud r18.0<1;1,0>:ud 0:w
        shr (8|M0) r3.0<1>:ud r20.0<1;1,0>:ud 2:w
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x0F0F0F0F:ud {I@2}
        and (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x03030303:ud {I@2}
        shl (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 4:w {I@1}
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r3.0<1;1,0>:ud {I@1}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@1}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@1}
        mov (8|M0) r26.0<1>:f r2.0<4;1,0>:b {I@1}
        mov (8|M0) r31.0<4>:ub r2.1<4;1,0>:ub {A@1}
        mov (8|M0) r27.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.2<4;1,0>:ub {A@1}
        mov (8|M0) r28.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.3<4;1,0>:ub {A@1}
        mov (8|M0) r29.0<1>:f r31.0<4;1,0>:b {A@1}
        mad (8|M0) r48.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r32.0<0>:f {Compacted,$0.dst}
        mad (8|M0) r49.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r33.0<0>:f {Compacted,$1.dst}
        mad (8|M0) r50.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r34.0<0>:f {Compacted,$2.dst}
        mad (8|M0) r51.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r35.0<0>:f {Compacted,$3.dst}
        mad (8|M0) r52.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r36.0<0>:f {Compacted,$4.dst}
        mad (8|M0) r53.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r37.0<0>:f {Compacted,$5.dst}
        mad (8|M0) r54.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r38.0<0>:f {Compacted,$6.dst}
        mad (8|M0) r55.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r39.0<0>:f {Compacted,$7.dst}
        mad (8|M0) r56.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r40.0<0>:f {Compacted,$8.dst}
        mad (8|M0) r57.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r41.0<0>:f {Compacted,$9.dst}
        mad (8|M0) r58.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r42.0<0>:f {Compacted,$10.dst}
        mad (8|M0) r59.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r43.0<0>:f {Compacted,$11.dst}
        mad (8|M0) r60.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r44.0<0>:f {Compacted,$12.dst}
        mad (8|M0) r61.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r45.0<0>:f {Compacted,$13.dst}
        mad (8|M0) r62.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r46.0<0>:f {Compacted,$14.dst}
        mad (8|M0) r63.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r47.0<0>:f {Compacted,$15.dst}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r23.0<1;0>:f r32.1<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r23.0<1;0>:f r33.1<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r23.0<1;0>:f r34.1<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r23.0<1;0>:f r35.1<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r23.0<1;0>:f r36.1<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r23.0<1;0>:f r37.1<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r23.0<1;0>:f r38.1<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r23.0<1;0>:f r39.1<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r23.0<1;0>:f r40.1<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r23.0<1;0>:f r41.1<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r23.0<1;0>:f r42.1<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r23.0<1;0>:f r43.1<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r23.0<1;0>:f r44.1<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r23.0<1;0>:f r45.1<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r23.0<1;0>:f r46.1<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r23.0<1;0>:f r47.1<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r24.0<1;0>:f r32.2<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r24.0<1;0>:f r33.2<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r24.0<1;0>:f r34.2<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r24.0<1;0>:f r35.2<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r24.0<1;0>:f r36.2<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r24.0<1;0>:f r37.2<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r24.0<1;0>:f r38.2<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r24.0<1;0>:f r39.2<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r24.0<1;0>:f r40.2<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r24.0<1;0>:f r41.2<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r24.0<1;0>:f r42.2<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r24.0<1;0>:f r43.2<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r24.0<1;0>:f r44.2<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r24.0<1;0>:f r45.2<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r24.0<1;0>:f r46.2<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r24.0<1;0>:f r47.2<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r25.0<1;0>:f r32.3<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r25.0<1;0>:f r33.3<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r25.0<1;0>:f r34.3<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r25.0<1;0>:f r35.3<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r25.0<1;0>:f r36.3<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r25.0<1;0>:f r37.3<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r25.0<1;0>:f r38.3<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r25.0<1;0>:f r39.3<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r25.0<1;0>:f r40.3<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r25.0<1;0>:f r41.3<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r25.0<1;0>:f r42.3<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r25.0<1;0>:f r43.3<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r25.0<1;0>:f r44.3<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r25.0<1;0>:f r45.3<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r25.0<1;0>:f r46.3<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r25.0<1;0>:f r47.3<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r26.0<1;0>:f r32.4<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r26.0<1;0>:f r33.4<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r26.0<1;0>:f r34.4<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r26.0<1;0>:f r35.4<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r26.0<1;0>:f r36.4<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r26.0<1;0>:f r37.4<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r26.0<1;0>:f r38.4<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r26.0<1;0>:f r39.4<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r26.0<1;0>:f r40.4<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r26.0<1;0>:f r41.4<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r26.0<1;0>:f r42.4<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r26.0<1;0>:f r43.4<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r26.0<1;0>:f r44.4<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r26.0<1;0>:f r45.4<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r26.0<1;0>:f r46.4<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r26.0<1;0>:f r47.4<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r27.0<1;0>:f r32.5<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r27.0<1;0>:f r33.5<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r27.0<1;0>:f r34.5<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r27.0<1;0>:f r35.5<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r27.0<1;0>:f r36.5<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r27.0<1;0>:f r37.5<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r27.0<1;0>:f r38.5<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r27.0<1;0>:f r39.5<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r27.0<1;0>:f r40.5<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r27.0<1;0>:f r41.5<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r27.0<1;0>:f r42.5<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r27.0<1;0>:f r43.5<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r27.0<1;0>:f r44.5<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r27.0<1;0>:f r45.5<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r27.0<1;0>:f r46.5<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r27.0<1;0>:f r47.5<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r28.0<1;0>:f r32.6<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r28.0<1;0>:f r33.6<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r28.0<1;0>:f r34.6<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r28.0<1;0>:f r35.6<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r28.0<1;0>:f r36.6<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r28.0<1;0>:f r37.6<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r28.0<1;0>:f r38.6<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r28.0<1;0>:f r39.6<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r28.0<1;0>:f r40.6<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r28.0<1;0>:f r41.6<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r28.0<1;0>:f r42.6<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r28.0<1;0>:f r43.6<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r28.0<1;0>:f r44.6<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r28.0<1;0>:f r45.6<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r28.0<1;0>:f r46.6<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r28.0<1;0>:f r47.6<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r29.0<1;0>:f r32.7<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r29.0<1;0>:f r33.7<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r29.0<1;0>:f r34.7<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r29.0<1;0>:f r35.7<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r29.0<1;0>:f r36.7<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r29.0<1;0>:f r37.7<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r29.0<1;0>:f r38.7<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r29.0<1;0>:f r39.7<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r29.0<1;0>:f r40.7<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r29.0<1;0>:f r41.7<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r29.0<1;0>:f r42.7<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r29.0<1;0>:f r43.7<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r29.0<1;0>:f r44.7<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r29.0<1;0>:f r45.7<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r29.0<1;0>:f r46.7<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r29.0<1;0>:f r47.7<0>:f {Compacted}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r48.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r49.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r50.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r51.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r52.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r53.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r54.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r55.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r56.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r57.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r58.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r59.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r60.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r61.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r62.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r63.0<1;0>:f r30.0<1>:f {Compacted}
// Quarter 2
        add (8|M0) r9.0<1>:d r7.0<1;1,0>:d r16.1<0;1,0>:d {A@1}
        add (8|M0) r10.0<1>:d r8.0<1;1,0>:d r16.1<0;1,0>:d
(W) add (1|M0) r16.1<1>:d r16.1<0;1,0>:d 128:w
(W) mov (1|M0) r48.0<1>:ud r9.0<0;1,0>:ud {I@3}
(W) mov (1|M0) r49.0<1>:ud r9.1<0;1,0>:ud
(W) mov (1|M0) r50.0<1>:ud r9.2<0;1,0>:ud
(W) mov (1|M0) r51.0<1>:ud r9.3<0;1,0>:ud
(W) mov (1|M0) r52.0<1>:ud r9.4<0;1,0>:ud
(W) mov (1|M0) r53.0<1>:ud r9.5<0;1,0>:ud
(W) mov (1|M0) r54.0<1>:ud r9.6<0;1,0>:ud
(W) mov (1|M0) r55.0<1>:ud r9.7<0;1,0>:ud
(W) mov (1|M0) r56.0<1>:ud r10.0<0;1,0>:ud
(W) mov (1|M0) r57.0<1>:ud r10.1<0;1,0>:ud
(W) mov (1|M0) r58.0<1>:ud r10.2<0;1,0>:ud
(W) mov (1|M0) r59.0<1>:ud r10.3<0;1,0>:ud
(W) mov (1|M0) r60.0<1>:ud r10.4<0;1,0>:ud
(W) mov (1|M0) r61.0<1>:ud r10.5<0;1,0>:ud
(W) mov (1|M0) r62.0<1>:ud r10.6<0;1,0>:ud
(W) mov (1|M0) r63.0<1>:ud r10.7<0;1,0>:ud
(W) send.ugm (1|M0) r32 r48 null:0 a0.0 0x2210C500 {ExBSO,$0}
(W) send.ugm (1|M0) r33 r49 null:0 a0.0 0x2210C500 {ExBSO,$1}
(W) send.ugm (1|M0) r34 r50 null:0 a0.0 0x2210C500 {ExBSO,$2}
(W) send.ugm (1|M0) r35 r51 null:0 a0.0 0x2210C500 {ExBSO,$3}
(W) send.ugm (1|M0) r36 r52 null:0 a0.0 0x2210C500 {ExBSO,$4}
(W) send.ugm (1|M0) r37 r53 null:0 a0.0 0x2210C500 {ExBSO,$5}
(W) send.ugm (1|M0) r38 r54 null:0 a0.0 0x2210C500 {ExBSO,$6}
(W) send.ugm (1|M0) r39 r55 null:0 a0.0 0x2210C500 {ExBSO,$7}
(W) send.ugm (1|M0) r40 r56 null:0 a0.0 0x2210C500 {ExBSO,$8}
(W) send.ugm (1|M0) r41 r57 null:0 a0.0 0x2210C500 {ExBSO,$9}
(W) send.ugm (1|M0) r42 r58 null:0 a0.0 0x2210C500 {ExBSO,$10}
(W) send.ugm (1|M0) r43 r59 null:0 a0.0 0x2210C500 {ExBSO,$11}
(W) send.ugm (1|M0) r44 r60 null:0 a0.0 0x2210C500 {ExBSO,$12}
(W) send.ugm (1|M0) r45 r61 null:0 a0.0 0x2210C500 {ExBSO,$13}
(W) send.ugm (1|M0) r46 r62 null:0 a0.0 0x2210C500 {ExBSO,$14}
(W) send.ugm (1|M0) r47 r63 null:0 a0.0 0x2210C500 {ExBSO,$15}
        shr (8|M0) r30.0<1>:ud r12.0<1;1,0>:ud r16.3<0;1,0>:ud
        mov (8|M0) r30.0<1>:f r30.0<4;1,0>:b {I@1}
        mul (8|M0) r30.0<1>:f r21.0<1;1,0>:f r30.0<1;1,0>:f {A@1}
        shr (8|M0) r2.0<1>:ud r14.0<1;1,0>:ud 4:w
        shr (8|M0) r3.0<1>:ud r19.0<1;1,0>:ud 4:w
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x0F0F0F0F:ud {I@2}
        and (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x03030303:ud {I@2}
        shl (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 4:w {I@1}
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r3.0<1;1,0>:ud {I@1}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@1}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@1}
        mov (8|M0) r22.0<1>:f r2.0<4;1,0>:b {I@1}
        mov (8|M0) r31.0<4>:ub r2.1<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.2<4;1,0>:ub {A@1}
        mov (8|M0) r24.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.3<4;1,0>:ub {A@1}
        mov (8|M0) r25.0<1>:f r31.0<4;1,0>:b {A@1}
        shr (8|M0) r2.0<1>:ud r15.0<1;1,0>:ud 4:w
        shr (8|M0) r3.0<1>:ud r20.0<1;1,0>:ud 4:w
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x0F0F0F0F:ud {I@2}
        and (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x03030303:ud {I@2}
        shl (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 4:w {I@1}
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r3.0<1;1,0>:ud {I@1}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@1}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@1}
        mov (8|M0) r26.0<1>:f r2.0<4;1,0>:b {I@1}
        mov (8|M0) r31.0<4>:ub r2.1<4;1,0>:ub {A@1}
        mov (8|M0) r27.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.2<4;1,0>:ub {A@1}
        mov (8|M0) r28.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.3<4;1,0>:ub {A@1}
        mov (8|M0) r29.0<1>:f r31.0<4;1,0>:b {A@1}
        mad (8|M0) r48.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r32.0<0>:f {Compacted,$0.dst}
        mad (8|M0) r49.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r33.0<0>:f {Compacted,$1.dst}
        mad (8|M0) r50.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r34.0<0>:f {Compacted,$2.dst}
        mad (8|M0) r51.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r35.0<0>:f {Compacted,$3.dst}
        mad (8|M0) r52.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r36.0<0>:f {Compacted,$4.dst}
        mad (8|M0) r53.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r37.0<0>:f {Compacted,$5.dst}
        mad (8|M0) r54.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r38.0<0>:f {Compacted,$6.dst}
        mad (8|M0) r55.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r39.0<0>:f {Compacted,$7.dst}
        mad (8|M0) r56.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r40.0<0>:f {Compacted,$8.dst}
        mad (8|M0) r57.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r41.0<0>:f {Compacted,$9.dst}
        mad (8|M0) r58.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r42.0<0>:f {Compacted,$10.dst}
        mad (8|M0) r59.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r43.0<0>:f {Compacted,$11.dst}
        mad (8|M0) r60.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r44.0<0>:f {Compacted,$12.dst}
        mad (8|M0) r61.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r45.0<0>:f {Compacted,$13.dst}
        mad (8|M0) r62.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r46.0<0>:f {Compacted,$14.dst}
        mad (8|M0) r63.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r47.0<0>:f {Compacted,$15.dst}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r23.0<1;0>:f r32.1<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r23.0<1;0>:f r33.1<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r23.0<1;0>:f r34.1<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r23.0<1;0>:f r35.1<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r23.0<1;0>:f r36.1<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r23.0<1;0>:f r37.1<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r23.0<1;0>:f r38.1<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r23.0<1;0>:f r39.1<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r23.0<1;0>:f r40.1<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r23.0<1;0>:f r41.1<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r23.0<1;0>:f r42.1<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r23.0<1;0>:f r43.1<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r23.0<1;0>:f r44.1<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r23.0<1;0>:f r45.1<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r23.0<1;0>:f r46.1<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r23.0<1;0>:f r47.1<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r24.0<1;0>:f r32.2<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r24.0<1;0>:f r33.2<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r24.0<1;0>:f r34.2<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r24.0<1;0>:f r35.2<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r24.0<1;0>:f r36.2<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r24.0<1;0>:f r37.2<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r24.0<1;0>:f r38.2<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r24.0<1;0>:f r39.2<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r24.0<1;0>:f r40.2<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r24.0<1;0>:f r41.2<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r24.0<1;0>:f r42.2<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r24.0<1;0>:f r43.2<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r24.0<1;0>:f r44.2<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r24.0<1;0>:f r45.2<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r24.0<1;0>:f r46.2<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r24.0<1;0>:f r47.2<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r25.0<1;0>:f r32.3<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r25.0<1;0>:f r33.3<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r25.0<1;0>:f r34.3<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r25.0<1;0>:f r35.3<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r25.0<1;0>:f r36.3<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r25.0<1;0>:f r37.3<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r25.0<1;0>:f r38.3<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r25.0<1;0>:f r39.3<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r25.0<1;0>:f r40.3<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r25.0<1;0>:f r41.3<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r25.0<1;0>:f r42.3<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r25.0<1;0>:f r43.3<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r25.0<1;0>:f r44.3<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r25.0<1;0>:f r45.3<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r25.0<1;0>:f r46.3<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r25.0<1;0>:f r47.3<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r26.0<1;0>:f r32.4<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r26.0<1;0>:f r33.4<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r26.0<1;0>:f r34.4<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r26.0<1;0>:f r35.4<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r26.0<1;0>:f r36.4<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r26.0<1;0>:f r37.4<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r26.0<1;0>:f r38.4<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r26.0<1;0>:f r39.4<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r26.0<1;0>:f r40.4<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r26.0<1;0>:f r41.4<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r26.0<1;0>:f r42.4<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r26.0<1;0>:f r43.4<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r26.0<1;0>:f r44.4<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r26.0<1;0>:f r45.4<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r26.0<1;0>:f r46.4<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r26.0<1;0>:f r47.4<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r27.0<1;0>:f r32.5<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r27.0<1;0>:f r33.5<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r27.0<1;0>:f r34.5<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r27.0<1;0>:f r35.5<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r27.0<1;0>:f r36.5<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r27.0<1;0>:f r37.5<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r27.0<1;0>:f r38.5<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r27.0<1;0>:f r39.5<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r27.0<1;0>:f r40.5<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r27.0<1;0>:f r41.5<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r27.0<1;0>:f r42.5<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r27.0<1;0>:f r43.5<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r27.0<1;0>:f r44.5<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r27.0<1;0>:f r45.5<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r27.0<1;0>:f r46.5<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r27.0<1;0>:f r47.5<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r28.0<1;0>:f r32.6<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r28.0<1;0>:f r33.6<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r28.0<1;0>:f r34.6<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r28.0<1;0>:f r35.6<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r28.0<1;0>:f r36.6<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r28.0<1;0>:f r37.6<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r28.0<1;0>:f r38.6<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r28.0<1;0>:f r39.6<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r28.0<1;0>:f r40.6<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r28.0<1;0>:f r41.6<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r28.0<1;0>:f r42.6<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r28.0<1;0>:f r43.6<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r28.0<1;0>:f r44.6<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r28.0<1;0>:f r45.6<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r28.0<1;0>:f r46.6<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r28.0<1;0>:f r47.6<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r29.0<1;0>:f r32.7<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r29.0<1;0>:f r33.7<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r29.0<1;0>:f r34.7<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r29.0<1;0>:f r35.7<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r29.0<1;0>:f r36.7<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r29.0<1;0>:f r37.7<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r29.0<1;0>:f r38.7<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r29.0<1;0>:f r39.7<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r29.0<1;0>:f r40.7<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r29.0<1;0>:f r41.7<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r29.0<1;0>:f r42.7<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r29.0<1;0>:f r43.7<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r29.0<1;0>:f r44.7<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r29.0<1;0>:f r45.7<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r29.0<1;0>:f r46.7<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r29.0<1;0>:f r47.7<0>:f {Compacted}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r48.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r49.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r50.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r51.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r52.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r53.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r54.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r55.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r56.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r57.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r58.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r59.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r60.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r61.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r62.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r63.0<1;0>:f r30.0<1>:f {Compacted}
// Quarter 3
        add (8|M0) r9.0<1>:d r7.0<1;1,0>:d r16.1<0;1,0>:d {A@1}
        add (8|M0) r10.0<1>:d r8.0<1;1,0>:d r16.1<0;1,0>:d
(W) add (1|M0) r16.1<1>:d r16.1<0;1,0>:d 128:w
(W) mov (1|M0) r48.0<1>:ud r9.0<0;1,0>:ud {I@3}
(W) mov (1|M0) r49.0<1>:ud r9.1<0;1,0>:ud
(W) mov (1|M0) r50.0<1>:ud r9.2<0;1,0>:ud
(W) mov (1|M0) r51.0<1>:ud r9.3<0;1,0>:ud
(W) mov (1|M0) r52.0<1>:ud r9.4<0;1,0>:ud
(W) mov (1|M0) r53.0<1>:ud r9.5<0;1,0>:ud
(W) mov (1|M0) r54.0<1>:ud r9.6<0;1,0>:ud
(W) mov (1|M0) r55.0<1>:ud r9.7<0;1,0>:ud
(W) mov (1|M0) r56.0<1>:ud r10.0<0;1,0>:ud
(W) mov (1|M0) r57.0<1>:ud r10.1<0;1,0>:ud
(W) mov (1|M0) r58.0<1>:ud r10.2<0;1,0>:ud
(W) mov (1|M0) r59.0<1>:ud r10.3<0;1,0>:ud
(W) mov (1|M0) r60.0<1>:ud r10.4<0;1,0>:ud
(W) mov (1|M0) r61.0<1>:ud r10.5<0;1,0>:ud
(W) mov (1|M0) r62.0<1>:ud r10.6<0;1,0>:ud
(W) mov (1|M0) r63.0<1>:ud r10.7<0;1,0>:ud
(W) send.ugm (1|M0) r32 r48 null:0 a0.0 0x2210C500 {ExBSO,$0}
(W) send.ugm (1|M0) r33 r49 null:0 a0.0 0x2210C500 {ExBSO,$1}
(W) send.ugm (1|M0) r34 r50 null:0 a0.0 0x2210C500 {ExBSO,$2}
(W) send.ugm (1|M0) r35 r51 null:0 a0.0 0x2210C500 {ExBSO,$3}
(W) send.ugm (1|M0) r36 r52 null:0 a0.0 0x2210C500 {ExBSO,$4}
(W) send.ugm (1|M0) r37 r53 null:0 a0.0 0x2210C500 {ExBSO,$5}
(W) send.ugm (1|M0) r38 r54 null:0 a0.0 0x2210C500 {ExBSO,$6}
(W) send.ugm (1|M0) r39 r55 null:0 a0.0 0x2210C500 {ExBSO,$7}
(W) send.ugm (1|M0) r40 r56 null:0 a0.0 0x2210C500 {ExBSO,$8}
(W) send.ugm (1|M0) r41 r57 null:0 a0.0 0x2210C500 {ExBSO,$9}
(W) send.ugm (1|M0) r42 r58 null:0 a0.0 0x2210C500 {ExBSO,$10}
(W) send.ugm (1|M0) r43 r59 null:0 a0.0 0x2210C500 {ExBSO,$11}
(W) send.ugm (1|M0) r44 r60 null:0 a0.0 0x2210C500 {ExBSO,$12}
(W) send.ugm (1|M0) r45 r61 null:0 a0.0 0x2210C500 {ExBSO,$13}
(W) send.ugm (1|M0) r46 r62 null:0 a0.0 0x2210C500 {ExBSO,$14}
(W) send.ugm (1|M0) r47 r63 null:0 a0.0 0x2210C500 {ExBSO,$15}
        shr (8|M0) r30.0<1>:ud r12.0<1;1,0>:ud r16.3<0;1,0>:ud
        mov (8|M0) r31.0<4>:ub r30.2<4;1,0>:ub {A@1}
        mov (8|M0) r30.0<1>:f r31.0<4;1,0>:b {A@1}
        mul (8|M0) r30.0<1>:f r21.0<1;1,0>:f r30.0<1;1,0>:f {A@1}
        shr (8|M0) r2.0<1>:ud r17.0<1;1,0>:ud 4:w
        shr (8|M0) r3.0<1>:ud r19.0<1;1,0>:ud 6:w
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x0F0F0F0F:ud {I@2}
        and (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x03030303:ud {I@2}
        shl (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 4:w {I@1}
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r3.0<1;1,0>:ud {I@1}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@1}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@1}
        mov (8|M0) r22.0<1>:f r2.0<4;1,0>:b {I@1}
        mov (8|M0) r31.0<4>:ub r2.1<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.2<4;1,0>:ub {A@1}
        mov (8|M0) r24.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.3<4;1,0>:ub {A@1}
        mov (8|M0) r25.0<1>:f r31.0<4;1,0>:b {A@1}
        shr (8|M0) r2.0<1>:ud r18.0<1;1,0>:ud 4:w
        shr (8|M0) r3.0<1>:ud r20.0<1;1,0>:ud 6:w
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x0F0F0F0F:ud {I@2}
        and (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x03030303:ud {I@2}
        shl (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 4:w {I@1}
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r3.0<1;1,0>:ud {I@1}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@1}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@1}
        mov (8|M0) r26.0<1>:f r2.0<4;1,0>:b {I@1}
        mov (8|M0) r31.0<4>:ub r2.1<4;1,0>:ub {A@1}
        mov (8|M0) r27.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.2<4;1,0>:ub {A@1}
        mov (8|M0) r28.0<1>:f r31.0<4;1,0>:b {A@1}
        mov (8|M0) r31.0<4>:ub r2.3<4;1,0>:ub {A@1}
        mov (8|M0) r29.0<1>:f r31.0<4;1,0>:b {A@1}
        mad (8|M0) r48.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r32.0<0>:f {Compacted,$0.dst}
        mad (8|M0) r49.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r33.0<0>:f {Compacted,$1.dst}
        mad (8|M0) r50.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r34.0<0>:f {Compacted,$2.dst}
        mad (8|M0) r51.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r35.0<0>:f {Compacted,$3.dst}
        mad (8|M0) r52.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r36.0<0>:f {Compacted,$4.dst}
        mad (8|M0) r53.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r37.0<0>:f {Compacted,$5.dst}
        mad (8|M0) r54.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r38.0<0>:f {Compacted,$6.dst}
        mad (8|M0) r55.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r39.0<0>:f {Compacted,$7.dst}
        mad (8|M0) r56.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r40.0<0>:f {Compacted,$8.dst}
        mad (8|M0) r57.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r41.0<0>:f {Compacted,$9.dst}
        mad (8|M0) r58.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r42.0<0>:f {Compacted,$10.dst}
        mad (8|M0) r59.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r43.0<0>:f {Compacted,$11.dst}
        mad (8|M0) r60.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r44.0<0>:f {Compacted,$12.dst}
        mad (8|M0) r61.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r45.0<0>:f {Compacted,$13.dst}
        mad (8|M0) r62.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r46.0<0>:f {Compacted,$14.dst}
        mad (8|M0) r63.0<1>:f r13.6<0;0>:f r22.0<1;0>:f r47.0<0>:f {Compacted,$15.dst}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r23.0<1;0>:f r32.1<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r23.0<1;0>:f r33.1<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r23.0<1;0>:f r34.1<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r23.0<1;0>:f r35.1<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r23.0<1;0>:f r36.1<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r23.0<1;0>:f r37.1<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r23.0<1;0>:f r38.1<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r23.0<1;0>:f r39.1<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r23.0<1;0>:f r40.1<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r23.0<1;0>:f r41.1<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r23.0<1;0>:f r42.1<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r23.0<1;0>:f r43.1<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r23.0<1;0>:f r44.1<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r23.0<1;0>:f r45.1<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r23.0<1;0>:f r46.1<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r23.0<1;0>:f r47.1<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r24.0<1;0>:f r32.2<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r24.0<1;0>:f r33.2<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r24.0<1;0>:f r34.2<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r24.0<1;0>:f r35.2<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r24.0<1;0>:f r36.2<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r24.0<1;0>:f r37.2<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r24.0<1;0>:f r38.2<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r24.0<1;0>:f r39.2<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r24.0<1;0>:f r40.2<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r24.0<1;0>:f r41.2<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r24.0<1;0>:f r42.2<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r24.0<1;0>:f r43.2<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r24.0<1;0>:f r44.2<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r24.0<1;0>:f r45.2<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r24.0<1;0>:f r46.2<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r24.0<1;0>:f r47.2<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r25.0<1;0>:f r32.3<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r25.0<1;0>:f r33.3<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r25.0<1;0>:f r34.3<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r25.0<1;0>:f r35.3<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r25.0<1;0>:f r36.3<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r25.0<1;0>:f r37.3<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r25.0<1;0>:f r38.3<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r25.0<1;0>:f r39.3<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r25.0<1;0>:f r40.3<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r25.0<1;0>:f r41.3<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r25.0<1;0>:f r42.3<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r25.0<1;0>:f r43.3<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r25.0<1;0>:f r44.3<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r25.0<1;0>:f r45.3<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r25.0<1;0>:f r46.3<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r25.0<1;0>:f r47.3<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r26.0<1;0>:f r32.4<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r26.0<1;0>:f r33.4<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r26.0<1;0>:f r34.4<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r26.0<1;0>:f r35.4<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r26.0<1;0>:f r36.4<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r26.0<1;0>:f r37.4<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r26.0<1;0>:f r38.4<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r26.0<1;0>:f r39.4<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r26.0<1;0>:f r40.4<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r26.0<1;0>:f r41.4<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r26.0<1;0>:f r42.4<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r26.0<1;0>:f r43.4<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r26.0<1;0>:f r44.4<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r26.0<1;0>:f r45.4<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r26.0<1;0>:f r46.4<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r26.0<1;0>:f r47.4<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r27.0<1;0>:f r32.5<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r27.0<1;0>:f r33.5<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r27.0<1;0>:f r34.5<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r27.0<1;0>:f r35.5<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r27.0<1;0>:f r36.5<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r27.0<1;0>:f r37.5<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r27.0<1;0>:f r38.5<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r27.0<1;0>:f r39.5<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r27.0<1;0>:f r40.5<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r27.0<1;0>:f r41.5<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r27.0<1;0>:f r42.5<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r27.0<1;0>:f r43.5<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r27.0<1;0>:f r44.5<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r27.0<1;0>:f r45.5<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r27.0<1;0>:f r46.5<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r27.0<1;0>:f r47.5<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r28.0<1;0>:f r32.6<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r28.0<1;0>:f r33.6<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r28.0<1;0>:f r34.6<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r28.0<1;0>:f r35.6<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r28.0<1;0>:f r36.6<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r28.0<1;0>:f r37.6<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r28.0<1;0>:f r38.6<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r28.0<1;0>:f r39.6<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r28.0<1;0>:f r40.6<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r28.0<1;0>:f r41.6<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r28.0<1;0>:f r42.6<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r28.0<1;0>:f r43.6<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r28.0<1;0>:f r44.6<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r28.0<1;0>:f r45.6<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r28.0<1;0>:f r46.6<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r28.0<1;0>:f r47.6<0>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r29.0<1;0>:f r32.7<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r29.0<1;0>:f r33.7<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r29.0<1;0>:f r34.7<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r29.0<1;0>:f r35.7<0>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r29.0<1;0>:f r36.7<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r29.0<1;0>:f r37.7<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r29.0<1;0>:f r38.7<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r29.0<1;0>:f r39.7<0>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r29.0<1;0>:f r40.7<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r29.0<1;0>:f r41.7<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r29.0<1;0>:f r42.7<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r29.0<1;0>:f r43.7<0>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r29.0<1;0>:f r44.7<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r29.0<1;0>:f r45.7<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r29.0<1;0>:f r46.7<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r29.0<1;0>:f r47.7<0>:f {Compacted}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r48.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r49.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r50.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r51.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r52.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r53.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r54.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r55.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r56.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r57.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r58.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r59.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r60.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r61.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r62.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r63.0<1;0>:f r30.0<1>:f {Compacted}
(W) add (1|M0) r16.0<1>:d r16.0<0;1,0>:d 8:w {A@1}
(W) cmp (1|M0) (lt)f0.0 null<1>:d r16.0<0;1,0>:d 32:w {I@1}
(W&f0.0) jmpi Loctet
(W) add (1|M0) r13.2<1>:d r13.2<0;1,0>:d 1:w {A@1}
(W) cmp (1|M0) (lt)f0.0 null<1>:d r13.2<0;1,0>:d 2:w {I@1}
(W&f0.0) jmpi Lhalf
(W) add (1|M0) r13.0<1>:d r13.0<0;1,0>:d 1:w {A@1}
(W) cmp (1|M0) (lt)f0.0 null<1>:d r13.0<0;1,0>:d 4:w {I@1}
(W&~f0.0) jmpi Lmix
// Shift completed streams up by 16 GRFs, highest first. Reuse r64..79 for the next stream.
        mov (8|M0) r127.0<1>:f r111.0<1;1,0>:f {Compacted}
        mov (8|M0) r126.0<1>:f r110.0<1;1,0>:f {Compacted}
        mov (8|M0) r125.0<1>:f r109.0<1;1,0>:f {Compacted}
        mov (8|M0) r124.0<1>:f r108.0<1;1,0>:f {Compacted}
        mov (8|M0) r123.0<1>:f r107.0<1;1,0>:f {Compacted}
        mov (8|M0) r122.0<1>:f r106.0<1;1,0>:f {Compacted}
        mov (8|M0) r121.0<1>:f r105.0<1;1,0>:f {Compacted}
        mov (8|M0) r120.0<1>:f r104.0<1;1,0>:f {Compacted}
        mov (8|M0) r119.0<1>:f r103.0<1;1,0>:f {Compacted}
        mov (8|M0) r118.0<1>:f r102.0<1;1,0>:f {Compacted}
        mov (8|M0) r117.0<1>:f r101.0<1;1,0>:f {Compacted}
        mov (8|M0) r116.0<1>:f r100.0<1;1,0>:f {Compacted}
        mov (8|M0) r115.0<1>:f r99.0<1;1,0>:f {Compacted}
        mov (8|M0) r114.0<1>:f r98.0<1;1,0>:f {Compacted}
        mov (8|M0) r113.0<1>:f r97.0<1;1,0>:f {Compacted}
        mov (8|M0) r112.0<1>:f r96.0<1;1,0>:f {Compacted}
        mov (8|M0) r111.0<1>:f r95.0<1;1,0>:f {Compacted}
        mov (8|M0) r110.0<1>:f r94.0<1;1,0>:f {Compacted}
        mov (8|M0) r109.0<1>:f r93.0<1;1,0>:f {Compacted}
        mov (8|M0) r108.0<1>:f r92.0<1;1,0>:f {Compacted}
        mov (8|M0) r107.0<1>:f r91.0<1;1,0>:f {Compacted}
        mov (8|M0) r106.0<1>:f r90.0<1;1,0>:f {Compacted}
        mov (8|M0) r105.0<1>:f r89.0<1;1,0>:f {Compacted}
        mov (8|M0) r104.0<1>:f r88.0<1;1,0>:f {Compacted}
        mov (8|M0) r103.0<1>:f r87.0<1;1,0>:f {Compacted}
        mov (8|M0) r102.0<1>:f r86.0<1;1,0>:f {Compacted}
        mov (8|M0) r101.0<1>:f r85.0<1;1,0>:f {Compacted}
        mov (8|M0) r100.0<1>:f r84.0<1;1,0>:f {Compacted}
        mov (8|M0) r99.0<1>:f r83.0<1;1,0>:f {Compacted}
        mov (8|M0) r98.0<1>:f r82.0<1;1,0>:f {Compacted}
        mov (8|M0) r97.0<1>:f r81.0<1;1,0>:f {Compacted}
        mov (8|M0) r96.0<1>:f r80.0<1;1,0>:f {Compacted}
        mov (8|M0) r95.0<1>:f r79.0<1;1,0>:f {Compacted}
        mov (8|M0) r94.0<1>:f r78.0<1;1,0>:f {Compacted}
        mov (8|M0) r93.0<1>:f r77.0<1;1,0>:f {Compacted}
        mov (8|M0) r92.0<1>:f r76.0<1;1,0>:f {Compacted}
        mov (8|M0) r91.0<1>:f r75.0<1;1,0>:f {Compacted}
        mov (8|M0) r90.0<1>:f r74.0<1;1,0>:f {Compacted}
        mov (8|M0) r89.0<1>:f r73.0<1;1,0>:f {Compacted}
        mov (8|M0) r88.0<1>:f r72.0<1;1,0>:f {Compacted}
        mov (8|M0) r87.0<1>:f r71.0<1;1,0>:f {Compacted}
        mov (8|M0) r86.0<1>:f r70.0<1;1,0>:f {Compacted}
        mov (8|M0) r85.0<1>:f r69.0<1;1,0>:f {Compacted}
        mov (8|M0) r84.0<1>:f r68.0<1;1,0>:f {Compacted}
        mov (8|M0) r83.0<1>:f r67.0<1;1,0>:f {Compacted}
        mov (8|M0) r82.0<1>:f r66.0<1;1,0>:f {Compacted}
        mov (8|M0) r81.0<1>:f r65.0<1;1,0>:f {Compacted}
        mov (8|M0) r80.0<1>:f r64.0<1;1,0>:f {Compacted}
        add (8|M0) r1.0<1>:d r1.0<1;1,0>:d r5.1<0;1,0>:d
(W) jmpi Lstream
Lmix:
(W)     shl (1|M0)               r5.3<1>:d     r5.5<0;1,0>:d     3:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r5.2<1>:d     r5.0<0;1,0>:d     r5.5<0;1,0>:d
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:ud                   {I@2}
(W)     add (1|M0)               r2.0<1>:d     r5.1<0;1,0>:d     r5.3<0;1,0>:d    {$9.src}
(W)     mad (1|M0)               r6.0<1>:d     r5.1<0;0>:d       r5.5<0;0>:d       12:w
(W)     shl (1|M0)               r3.0<1>:d     r5.2<0;1,0>:d     2:w               {Compacted,I@4}
(W)     send.ugm (1|M0)          r12      r7      null:0  a0.0        0x2210C500           {ExBSO,A@4,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r11      r3      null:0  a0.0        0x2210C500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x2210C500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.ugm (1|M0)          r2       r6      null:0  a0.0        0x2210C500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        mov (8|M0) r20.0<1>:d 0:w
Ltoken:
// Stream s, token t lives in GRF 112-16*s+t. Read four vectors in stream order.
// a0.8..11 are byte offsets, separate from the bindless surface descriptors.
(W) shl (1|M0) r35.0<1>:d r20.0<0;1,0>:d 5:w {A@1}
(W) add (1|M0) a0.8<1>:uw r35.0<0;1,0>:uw 3584:uw {I@1}
(W) add (1|M0) a0.9<1>:uw r35.0<0;1,0>:uw 3072:uw {I@1}
(W) add (1|M0) a0.10<1>:uw r35.0<0;1,0>:uw 2560:uw {I@1}
(W) add (1|M0) a0.11<1>:uw r35.0<0;1,0>:uw 2048:uw {I@1}
        add (8|M0)               r27.0<1>:d    r16.2<0;1,0>:d    r20.0<1;1,0>:d   {A@1}
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r7.0<1>:d     r27.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
        add (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     1:w               {Compacted}
(W)     mach (1|M0)              r6.0<1>:d     r7.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted,$13.src}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
        add (8|M0)               r14.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@4}
        sync.nop null {A@1}
(W)     mach (1|M0)              r6.0<1>:d     r9.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r10.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@6}
        sync.nop null {A@1}
        shl (8|M0)               r15.0<1>:d    r27.0<1;1,0>:d    4:w               {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted,I@6}
        sync.nop null {A@1}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@6}
(W)     mach (1|M0)              r6.0<1>:d     r10.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r14.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted}
(W)     send.ugm (1|M0)          r31      r8      null:0  a0.2        0x2210C500           {ExBSO,A@5,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,$14.src}
        send.ugm (8|M0)          r7       r15     null:0  a0.0        0x22403500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     shl (1|M0)               r15.0<1>:d    r5.1<0;1,0>:d     2:w               {Compacted,$15.src}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
(W)     mach (1|M0)              r6.0<1>:d     r14.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        sync.nop null {A@1}
(W)     send.ugm (1|M0)          r32      r15     null:0  a0.2        0x2210C500           {ExBSO,A@4,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mov (8|M0) r26.0<1>:f r[a0.8]<8;8,1>:f {A@1}
        sync.nop null {$0.src}
(W)     shl (1|M0)               r17.0<1>:d    r5.1<0;1,0>:d     2:w               {Compacted}
        mov (8|M0) r23.0<1>:f r[a0.9]<8;8,1>:f {A@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0)          r34      r17     null:0  a0.2        0x2210C500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mov (8|M0) r22.0<1>:f r[a0.10]<8;8,1>:f {A@1}
        sync.nop null {A@1}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    -1.442695e+00:f               {A@1}
        sync.nop                             null                             {Compacted,I@1}
        mov (8|M0) r19.0<1>:f r[a0.11]<8;8,1>:f {A@1}
(W)     mov (1|M0)               r5.2<1>:f     0xBF317200:f
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
        rndz (8|M0)              r17.0<1>:f    acc0.0<1;1,0>:f                  {Compacted,$3.src}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    -1.442695e+00:f               {A@1}
(W)     shl (1|M0)               r6.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r22.0<1;1,0>:f    -1.442695e+00:f               {A@1}
        mad (8|M0)               acc2.0<1>:f   -r26.0<1;0>:f     r17.0<1;0>:f      r5.2<0>:f        {Compacted,F@3}
(W)     mov (1|M0)               r5.1<1>:f     0xB5BFBE8E:f                               {I@1}
        rndz (8|M0)              r28.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rndz (8|M0)              r25.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r5.1<0>:f        {Compacted,F@3}
        mad (8|M0)               acc1.0<1>:f   -r23.0<1;0>:f     r28.0<1;0>:f      r5.2<0>:f        {Compacted,F@3}
        mul (8|M0)               acc2.0<1>:f   r19.0<1;1,0>:f    -1.442695e+00:f               {A@1}
        mad (8|M0)               acc3.0<1>:f   -r22.0<1;0>:f     r25.0<1;0>:f      r5.2<0>:f        {Compacted,F@4}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r5.1<0>:f        {Compacted}
        rndz (8|M0)              r24.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
(W)     send.ugm (1|M0)          r33      r6      null:0  a0.2        0x2210C500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        math.exp (8|M0)          r18.0<1>:f    r17.0<1;1,0>:f                   {$7}
        mul (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r29.0<1>:f    r14.0<1;1,0>:f                   {@4,$8}
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r5.1<0>:f        {Compacted}
        math.exp (8|M0)          r17.0<1>:f    r28.0<1;1,0>:f                   {$9}
        mad (8|M0)               acc1.0<1>:f   -r19.0<1;0>:f     r24.0<1;0>:f      r5.2<0>:f        {Compacted,F@3}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r26.0<1;1,0>:f    105.0:f
        mul (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r28.0<1>:f    r21.0<1;1,0>:f                   {@5,$1}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r24.0<1;0>:f      r5.1<0>:f        {Compacted}
        math.exp (8|M0)          r14.0<1>:f    r25.0<1;1,0>:f                   {$2}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r26.0<1;1,0>:f    -105.0:f
        cmp (8|M0)    (gt)f0.1   null<1>:f     r23.0<1;1,0>:f    105.0:f
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$7.dst}
        math.exp (8|M0)          r25.0<1>:f    r15.0<1;1,0>:f                   {@5,$4}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r23.0<1;1,0>:f    -105.0:f
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               r18.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
(f0.0)  mov (8|M0)               r18.0<1>:f    1.0:f
        cmp (8|M0)    (gt)f0.0   null<1>:f     r22.0<1;1,0>:f    105.0:f
        mul (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r17.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
(~f1.0) sel (8|M0)               r25.0<1>:f    r18.0<1;1,0>:f    inf:f               {F@5}
(f0.1)  mov (8|M0)               r17.0<1>:f    1.0:f
        cmp (8|M0)    (lt)f1.0   null<1>:f     r22.0<1;1,0>:f    -105.0:f
        math.exp (8|M0)          r15.0<1>:f    r24.0<1;1,0>:f                   {$5}
        add (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r21.0<1>:f    r21.0<1;1,0>:f                   {@7,$7}
        sync.nop                             null                             {Compacted,$5.src}
(~f1.1) sel (8|M0)               r24.0<1>:f    r17.0<1;1,0>:f    inf:f               {F@3}
(f0.0)  mov (8|M0)               r14.0<1>:f    1.0:f
        cmp (8|M0)    (gt)f0.1   null<1>:f     r19.0<1;1,0>:f    105.0:f
        and (8|M0)    (eq)f1.1   r17.0<1>:d    r25.0<1;1,0>:d    2139095040:d               {F@3}
(~f1.0) sel (8|M0)               r23.0<1>:f    r14.0<1;1,0>:f    inf:f               {F@2}
        and (8|M0)    (eq)f1.0   r14.0<1>:d    r24.0<1;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r5.4<1>:f     0x4F800000:f                               {Compacted}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$5.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r19.0<1;1,0>:f    -105.0:f
        add (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r5.12<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(f1.1)  sel (8|M0)               r19.0<1>:f    r5.4<0;1,0>:f     1.0:f               {F@4}
(f0.1)  mov (8|M0)               r15.0<1>:f    1.0:f
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x64000000:ud              {A@2}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r17.0<1;1,0>:d    0:w               {F@1}
(~f0.0) sel (8|M0)               r22.0<1>:f    r15.0<1;1,0>:f    inf:f
(W)     mov (1|M0)               f0.0<1>:uw    r5.12<0;1,0>:uw                  {A@1}
(W)     mov (1|M0)               r5.6<1>:hf    0x1:hf
        and (8|M0)    (eq)f1.0   null<1>:d     r25.0<1;1,0>:d    8388607:d
(f1.1)  mov (8|M0)               r19.0<1>:f    0x2F800000:f
        cmp (8|M0)    (eq)f1.1   null<1>:d     r14.0<1;1,0>:d    0:w               {F@1}
(f0.1)  sel (8|M0)               r29.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw
(f0.0)  sel (8|M0)               r18.0<1>:f    r5.4<0;1,0>:f     1.0:f
        and (8|M0)    (eq)f0.1   r17.0<1>:d    r23.0<1;1,0>:d    2139095040:d
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r14.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.0)  sel (8|M0)               r28.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw
(W)     mov (1|M0)               r5.7<1>:uw    f1.1<0;1,0>:uw
(f1.1)  sel (8|M0)               r35.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw
        and (8|M0)    (eq)f1.0   null<1>:d     r24.0<1;1,0>:d    8388607:d
        and (8|M0)    (eq)f1.1   r26.0<1>:d    r22.0<1;1,0>:d    2139095040:d
(f0.0)  mov (8|M0)               r18.0<1>:f    0x2F800000:f
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f1.0)  sel (8|M0)               r30.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw
(W)     mov (1|M0)               r5.12<1>:uw   f1.1<0;1,0>:uw
        and (8|M0)    (eq)f1.0   null<1>:d     r23.0<1;1,0>:d    8388607:d
(f0.1)  sel (8|M0)               r21.0<1>:f    r5.4<0;1,0>:f     1.0:f
(f0.0)  mov (8|M0)               r21.0<1>:f    0x2F800000:f
(W)     mov (1|M0)               f0.0<1>:uw    r5.12<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r17.0<1;1,0>:d    0:w
        or (8|M0)     (ne)f0.1   null<1>:uw    r29.0<1;1,0>:uw   r28.0<1;1,0>:uw
(f1.0)  sel (8|M0)               r29.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw
        and (8|M0)    (eq)f1.0   null<1>:d     r22.0<1;1,0>:d    8388607:d
(f0.0)  sel (8|M0)               r17.0<1>:f    r5.4<0;1,0>:f     1.0:f               {I@4}
(W)     mov (1|M0)               f0.0<1>:uw    r5.7<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f0.0   null<1>:uw    r35.0<1;1,0>:uw   r30.0<1;1,0>:uw
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$14.dst}
(W)     mov (1|M0)               r5.13<1>:uw   f1.0<0;1,0>:uw
(f1.1)  sel (8|M0)               r31.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw              {F@1}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r26.0<1;1,0>:ud   0x64000000:ud
(W)     mov (1|M0)               r5.7<1>:uw    f0.0<0;1,0>:uw
(W)     mov (1|M0)               f0.0<1>:uw    r5.13<0;1,0>:uw                  {I@4}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r26.0<1;1,0>:d    0:w
(W)     mov (1|M0)               r5.14<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r15.0<1>:f    r25.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        or (8|M0)     (ne)f1.1   null<1>:uw    r31.0<1;1,0>:uw   r29.0<1;1,0>:uw  {I@6}
(f0.0)  sel (8|M0)               r29.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw
(W)     mov (1|M0)               f0.0<1>:uw    r5.14<0;1,0>:uw                  {I@3}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {$8}
(f1.0)  sel (8|M0)               r30.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw
        mul (8|M0)               r14.0<1>:f    r24.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$10.dst}
(f0.0)  mov (8|M0)               r17.0<1>:f    0x2F800000:f
        or (8|M0)     (ne)f1.0   null<1>:uw    r30.0<1;1,0>:uw   r29.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc1.0<1>:f   r32.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$0.dst}
(W)     not (1|M0)               f0.0<1>:uw    r5.7<0;1,0>:uw                   {F@2}
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$3.dst}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {$9}
        mul (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    acc0.0<1;1,0>:f  {$8.dst}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r25.0<1;1,0>:f
        mul (8|M0)               r8.0<1>:f     r23.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$11.dst}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r15.0<1>:f    acc3.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@3,$10}
        mul (8|M0)               r7.0<1>:f     r22.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {I@3}
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    acc0.0<1;1,0>:f  {$9.dst}
(f0.1)  mov (8|M0)               r15.0<1>:f    1.0:f
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@6,$11}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r23.0<1;1,0>:f   {I@2}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$13.dst}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    0.0:f               {Compacted,F@5}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r22.0<1;1,0>:f   {I@1}
(f0.0)  mov (8|M0)               r14.0<1>:f    1.0:f
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     acc2.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@3}
(f1.1)  mov (8|M0)               r8.0<1>:f     1.0:f
(W)     mul (1|M0)               acc0.0<1>:d   r27.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,F@2}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:d    r20.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@2}
(W)     mach (1|M0)              r6.0<1>:d     r27.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(f1.0)  mov (8|M0)               r7.0<1>:f     1.0:f
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r10.0<1;1,0>:ud   r16.7<0;1,0>:ud  {I@3}
(W)     add (1|M0)               r5.3<1>:d     r6.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
        add (8|M0)               r7.0<1>:f     acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r6.0<1>:d     r5.3<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r7:1    a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        sync.nop null {$12.src}
        mov (8|M0) r20.0<1>:d r10.0<1;1,0>:d {A@1}
(W&f0.1) jmpi Ltoken
L24048:
        join (8|M0)                          L24064
L24064:
(W)     mov (8|M0)               r112.0<1>:f   r4.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L24088:
(W)     mov (16|M0)              null<1>:ud    0x63A66C70:ud
(W)     mov (16|M0)              null<1>:ud    0xF755CE1B:ud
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
