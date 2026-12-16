// GDN prefill for 16 key heads and 32 value heads, each 128 floats wide.
// One native SIMD8 subgroup advances two adjacent state rows for every live
// token. r32..47 and r48..63 hold those rows, r64..79 the shared key and
// r80..95 the shared query. r112 holds only the end-of-thread header.
// Use byte offsets into the seven surfaces. The step pointer is stateless.
L0:
(W)     mov (8|M0)               r31.0<1>:ud  0x0:ud
(W)     and (1|M0)               r31.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r31.2<1>:ud  r31.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r31    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r112.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (2|M0) r4.0<1>:ud r2.6<1;1,0>:ud {$0.dst}
(W)     send.ugm (1|M0) r4 r4 null:0 0x0 0x02109580 {A@1,$1}
// The byte offset in y is head*512 + (group_x*16 + subgroup)*8.
// Each SIMD8 lane owns float4 words lane + {0,8,16,24} within a row.
(W)     shl (1|M0) r7.0<1>:ud r0.6<0;1,0>:ud 2:w
(W)     mov (1|M0) r31.0<1>:ud r0.8<0;1,0>:ub {$0.src}
(W)     shl (1|M0) r31.1<1>:ud r0.1<0;1,0>:ud 4:w
(W)     shl (1|M0) r31.2<1>:ud r0.6<0;1,0>:ud 9:w
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud r31.1<0;1,0>:ud {I@2}
(W)     and (1|M0) r31.3<1>:ud r31.2<0;1,0>:ud 0x1e00:ud {I@2}
(W)     shl (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud 3:w {I@2}
        mov (8|M0) r8.0<1>:uw 0x76543210:v
(W)     add (1|M0) r24.0<1>:ud r31.0<0;1,0>:ud r31.2<0;1,0>:ud {I@2}
        shl (8|M0) r9.0<1>:ud r8.0<1;1,0>:uw 4:w {I@2}
(W)     add (1|M0) r25.0<1>:ud r24.0<0;1,0>:ud 16384:w {I@2}
(W)     shl (1|M0) r31.4<1>:ud r24.0<0;1,0>:ud 7:w {I@3}
        add (8|M0) r12.0<1>:ud r9.0<1;1,0>:ud r31.3<0;1,0>:ud {I@3}
        add (8|M0) r16.0<1>:ud r9.0<1;1,0>:ud r31.4<0;1,0>:ud {I@2}
        add (8|M0) r8.0<1>:ud r12.0<1;1,0>:ud 8192:w {I@2}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.1<0;1,0>:ud 0:w {$1.dst}
(W&f0.0) jmpi Ldone
(W)     mov (1|M0) a0.0<1>:ud r3.1<0;1,0>:ud
(W)     send.ugm (1|M0) r6 r7 null:0 a0.0 0x22108500 {ExBSO,A@1,$0}
(W)     mov (1|M0) a0.0<1>:ud r3.2<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r5 r7 null:0 a0.0 0x22108500 {ExBSO,A@1,$1}
(W)     mov (1|M0) a0.0<1>:ud r3.4<0;1,0>:ud {A@1}
        add (8|M0) r17.0<1>:ud r16.0<1;1,0>:ud 128:w
        add (8|M0) r18.0<1>:ud r16.0<1;1,0>:ud 256:w
        add (8|M0) r19.0<1>:ud r16.0<1;1,0>:ud 384:w
        add (8|M0) r20.0<1>:ud r16.0<1;1,0>:ud 512:w
        add (8|M0) r21.0<1>:ud r16.0<1;1,0>:ud 640:w
        add (8|M0) r22.0<1>:ud r16.0<1;1,0>:ud 768:w
        add (8|M0) r23.0<1>:ud r16.0<1;1,0>:ud 896:w
        add (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud 128:w
        add (8|M0) r10.0<1>:ud r8.0<1;1,0>:ud 256:w
        add (8|M0) r11.0<1>:ud r8.0<1;1,0>:ud 384:w
        add (8|M0) r13.0<1>:ud r12.0<1;1,0>:ud 128:w
        add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud 256:w
        add (8|M0) r15.0<1>:ud r12.0<1;1,0>:ud 384:w
        sync.nop null {A@1}
        send.ugm (8|M0) r32 r16 null:0 a0.0 0x22403500 {ExBSO,$2}
        send.ugm (8|M0) r36 r17 null:0 a0.0 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r40 r18 null:0 a0.0 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r44 r19 null:0 a0.0 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r48 r20 null:0 a0.0 0x22403500 {ExBSO,$6}
        send.ugm (8|M0) r52 r21 null:0 a0.0 0x22403500 {ExBSO,$7}
        send.ugm (8|M0) r56 r22 null:0 a0.0 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r60 r23 null:0 a0.0 0x22403500 {ExBSO,$9}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9)
// r8..11 and r12..15 address K and Q. Load the two consecutive V values
// together. Advance by 8192 floats for QKV and 32 floats for each gate.
Ltoken:
(W)     mov (1|M0) a0.0<1>:ud r3.5<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r26 r7 null:0 a0.0 0x22108500 {ExBSO,A@1,$0}
(W)     mov (1|M0) a0.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r27 r7 null:0 a0.0 0x22108500 {ExBSO,A@1,$1}
(W)     mov (1|M0) a0.0<1>:ud r3.0<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r28 r25 null:0 a0.0 0x22109500 {ExBSO,A@1,$2}
        send.ugm (8|M0) r64 r8 null:0 a0.0 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r68 r9 null:0 a0.0 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r72 r10 null:0 a0.0 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r76 r11 null:0 a0.0 0x22403500 {ExBSO,$6}
        send.ugm (8|M0) r80 r12 null:0 a0.0 0x22403500 {ExBSO,$7}
        send.ugm (8|M0) r84 r13 null:0 a0.0 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r88 r14 null:0 a0.0 0x22403500 {ExBSO,$9}
        send.ugm (8|M0) r92 r15 null:0 a0.0 0x22403500 {ExBSO,$10}
        sync.allrd ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10)
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 128:w
(W)     add (1|M0) r25.0<1>:ud r25.0<0;1,0>:ud 32768:ud
        add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 32768:ud
        add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 32768:ud
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 32768:ud
        add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud 32768:ud
        add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud 32768:ud
        add (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud 32768:ud
        add (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 32768:ud
        add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 32768:ud
// Share the sigmoid and decay across both rows, including the strict
// softplus threshold and the original log2/exp2 conversion constants.
(W)     add (1|M0) r31.0<1>:f r26.0<0;1,0>:f r6.0<0;1,0>:f {$0.dst}
(W)     mul (1|M0) r1.0<1>:f r27.0<0;1,0>:f -1.442695e+00:f {$1.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r31.0<0;1,0>:f 20.0:f {F@2}
(W)     math.exp (1|M0) r2.0<1>:f r1.0<0;1,0>:f {@2,$11}
(W&f0.0) jmpi Lscale
(W)     mul (1|M0) r26.0<1>:f r31.0<0;1,0>:f 1.442695e+00:f
(W)     math.exp (1|M0) r27.0<1>:f r26.0<0;1,0>:f {@1,$12}
(W)     add (1|M0) r31.0<1>:f r27.0<0;1,0>:f 1.0:f {$12.dst}
        sync.nop null {$11.src}
(W)     math.log (1|M0) r1.0<1>:f r31.0<0;1,0>:f {@1,$13}
(W)     mul (1|M0) r31.0<1>:f r1.0<0;1,0>:f 6.931472e-01:f {$13.dst}
Lscale:
(W)     mul (1|M0) r26.0<1>:f r31.0<0;1,0>:f 1.442695e+00:f {F@1}
(W)     add (1|M0) r27.0<1>:f r2.0<0;1,0>:f 1.0:f {$11.dst}
(W)     mul (1|M0) r26.0<1>:f r26.0<0;1,0>:f r5.0<0;1,0>:f {F@2}
(W)     math.inv (1|M0) r29.0<1>:f r27.0<0;1,0>:f {@2,$12}
(W)     math.exp (1|M0) r30.0<1>:f r26.0<0;1,0>:f {@1,$13}
// Alternate rows on acc0 and acc1. Each chain visits float4 words
// 1, 0, 2, 3 from w to x, followed by the same adjacent-pair tree as gdn.
        sync.allwr ($3,$4,$5,$6)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r71.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r71.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r70.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r69.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r68.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r67.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r66.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r65.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r64.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r64.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r75.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r74.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r73.0<1;0>:f r57.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r72.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r47.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r79.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r46.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r78.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r77.0<1;0>:f r61.0<1>:f
        mad (8|M0) r1.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r44.0<1>:f
        mad (8|M0) r2.0<1>:f acc1.0<1;0>:f r76.0<1;0>:f r60.0<1>:f
(W)     add (1|M0) r26.0<1>:f r1.0<0;1,0>:f r1.1<0;1,0>:f {F@2}
(W)     add (1|M0) r27.0<1>:f r2.0<0;1,0>:f r2.1<0;1,0>:f {F@2}
(W)     add (1|M0) r26.1<1>:f r1.2<0;1,0>:f r1.3<0;1,0>:f
(W)     add (1|M0) r27.1<1>:f r2.2<0;1,0>:f r2.3<0;1,0>:f
(W)     add (1|M0) r26.2<1>:f r1.4<0;1,0>:f r1.5<0;1,0>:f
(W)     add (1|M0) r27.2<1>:f r2.4<0;1,0>:f r2.5<0;1,0>:f
(W)     add (1|M0) r26.3<1>:f r1.6<0;1,0>:f r1.7<0;1,0>:f
(W)     add (1|M0) r27.3<1>:f r2.6<0;1,0>:f r2.7<0;1,0>:f
(W)     add (1|M0) r31.0<1>:f r26.0<0;1,0>:f r26.1<0;1,0>:f {F@6}
(W)     add (1|M0) r31.2<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@6}
(W)     add (1|M0) r31.1<1>:f r26.2<0;1,0>:f r26.3<0;1,0>:f {F@4}
(W)     add (1|M0) r31.3<1>:f r27.2<0;1,0>:f r27.3<0;1,0>:f {F@4}
(W)     add (1|M0) r1.0<1>:f r31.0<0;1,0>:f r31.1<0;1,0>:f {F@2}
(W)     add (1|M0) r1.1<1>:f r31.2<0;1,0>:f r31.3<0;1,0>:f {F@2}
// The two deltas share a gate. Round state * decay before the fused update.
        sync.allwr ($2,$12,$13)
(W)     mad (1|M0) r2.0<1>:f r28.0<0;0>:f r1.0<0;0>:f -r30.0<0>:f {F@2}
(W)     mad (1|M0) r2.1<1>:f r28.1<0;0>:f r1.1<0;0>:f -r30.0<0>:f {F@2}
(W)     mul (2|M0) r26.0<1>:f r2.0<1;1,0>:f r29.0<0;1,0>:f {F@1}
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r64.0<1;0>:f r26.0<0>:f {F@5}
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r65.0<1;0>:f r26.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r66.0<1;0>:f r26.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r67.0<1;0>:f r26.0<0>:f
        mul (8|M0) acc0.0<1>:f r36.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r37.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r38.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r36.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r26.0<0>:f
        mad (8|M0) r37.0<1>:f acc1.0<1;0>:f r69.0<1;0>:f r26.0<0>:f
        mad (8|M0) r38.0<1>:f acc2.0<1;0>:f r70.0<1;0>:f r26.0<0>:f
        mad (8|M0) r39.0<1>:f acc3.0<1;0>:f r71.0<1;0>:f r26.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r26.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r73.0<1;0>:f r26.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r74.0<1;0>:f r26.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r75.0<1;0>:f r26.0<0>:f
        mul (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r45.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r46.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r44.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r26.0<0>:f
        mad (8|M0) r45.0<1>:f acc1.0<1;0>:f r77.0<1;0>:f r26.0<0>:f
        mad (8|M0) r46.0<1>:f acc2.0<1;0>:f r78.0<1;0>:f r26.0<0>:f
        mad (8|M0) r47.0<1>:f acc3.0<1;0>:f r79.0<1;0>:f r26.0<0>:f
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r64.0<1;0>:f r26.1<0>:f
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r65.0<1;0>:f r26.1<0>:f
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r66.0<1;0>:f r26.1<0>:f
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r67.0<1;0>:f r26.1<0>:f
        mul (8|M0) acc0.0<1>:f r52.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r53.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r52.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r26.1<0>:f
        mad (8|M0) r53.0<1>:f acc1.0<1;0>:f r69.0<1;0>:f r26.1<0>:f
        mad (8|M0) r54.0<1>:f acc2.0<1;0>:f r70.0<1;0>:f r26.1<0>:f
        mad (8|M0) r55.0<1>:f acc3.0<1;0>:f r71.0<1;0>:f r26.1<0>:f
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r26.1<0>:f
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r73.0<1;0>:f r26.1<0>:f
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r74.0<1;0>:f r26.1<0>:f
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r75.0<1;0>:f r26.1<0>:f
        mul (8|M0) acc0.0<1>:f r60.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r61.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r62.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r60.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r26.1<0>:f
        mad (8|M0) r61.0<1>:f acc1.0<1;0>:f r77.0<1;0>:f r26.1<0>:f
        mad (8|M0) r62.0<1>:f acc2.0<1;0>:f r78.0<1;0>:f r26.1<0>:f
        mad (8|M0) r63.0<1>:f acc3.0<1;0>:f r79.0<1;0>:f r26.1<0>:f
// Apply the same dot product order to the updated rows and the query.
        sync.allwr ($7,$8,$9,$10)
        sync.nop null {F@1}
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r87.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r87.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r80.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r91.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r90.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r89.0<1;0>:f r57.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r88.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r47.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r95.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r46.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r94.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r93.0<1;0>:f r61.0<1>:f
        mad (8|M0) r1.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r44.0<1>:f
        mad (8|M0) r2.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r60.0<1>:f
(W)     add (1|M0) r26.0<1>:f r1.0<0;1,0>:f r1.1<0;1,0>:f {F@2}
(W)     add (1|M0) r27.0<1>:f r2.0<0;1,0>:f r2.1<0;1,0>:f {F@2}
(W)     add (1|M0) r26.1<1>:f r1.2<0;1,0>:f r1.3<0;1,0>:f
(W)     add (1|M0) r27.1<1>:f r2.2<0;1,0>:f r2.3<0;1,0>:f
(W)     add (1|M0) r26.2<1>:f r1.4<0;1,0>:f r1.5<0;1,0>:f
(W)     add (1|M0) r27.2<1>:f r2.4<0;1,0>:f r2.5<0;1,0>:f
(W)     add (1|M0) r26.3<1>:f r1.6<0;1,0>:f r1.7<0;1,0>:f
(W)     add (1|M0) r27.3<1>:f r2.6<0;1,0>:f r2.7<0;1,0>:f
(W)     add (1|M0) r31.0<1>:f r26.0<0;1,0>:f r26.1<0;1,0>:f {F@6}
(W)     add (1|M0) r31.2<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@6}
(W)     add (1|M0) r31.1<1>:f r26.2<0;1,0>:f r26.3<0;1,0>:f {F@4}
(W)     add (1|M0) r31.3<1>:f r27.2<0;1,0>:f r27.3<0;1,0>:f {F@4}
(W)     add (1|M0) r1.0<1>:f r31.0<0;1,0>:f r31.1<0;1,0>:f {F@2}
(W)     add (1|M0) r1.1<1>:f r31.2<0;1,0>:f r31.3<0;1,0>:f {F@2}
(W)     mov (1|M0) a0.0<1>:ud r3.3<0;1,0>:ud {A@1}
(W)     add (1|M0) r4.1<1>:d r4.1<0;1,0>:d -1:w
(W)     mul (2|M0) r2.0<1>:f r1.0<1;1,0>:f 0x3DB504F3:f {F@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r4.1<0;1,0>:ud 0:w {I@1}
(W)     send.ugm (1|M0) null r24 r2:1 a0.0 0x22009504 {ExBSO,A@1,$14}
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 16384:w {$14.src}
(W&f0.0) jmpi Ltoken
(W)     mov (1|M0) a0.0<1>:ud r3.4<0;1,0>:ud {A@1}
        send.ugm (8|M0) null r16 r32:4 a0.0 0x22003504 {ExBSO,A@1,$0}
        send.ugm (8|M0) null r17 r36:4 a0.0 0x22003504 {ExBSO,$1}
        send.ugm (8|M0) null r18 r40:4 a0.0 0x22003504 {ExBSO,$2}
        send.ugm (8|M0) null r19 r44:4 a0.0 0x22003504 {ExBSO,$3}
        send.ugm (8|M0) null r20 r48:4 a0.0 0x22003504 {ExBSO,$4}
        send.ugm (8|M0) null r21 r52:4 a0.0 0x22003504 {ExBSO,$5}
        send.ugm (8|M0) null r22 r56:4 a0.0 0x22003504 {ExBSO,$6}
        send.ugm (8|M0) null r23 r60:4 a0.0 0x22003504 {ExBSO,$7}
Ldone:
(W)     send.gtwy (1|M0) null r112 null:0 0x0 0x02000010 {EOT,A@1}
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
        illegal
        illegal
