// Two BF16 output rows, eight tokens. Logical SIMD16 sums keep the reduction order of ple_bf16_batch.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.7<0;1,0>:d     0:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.6<1>:d     r3.6<0;1,0>:d     3:w               {I@3}
(W)     shl (1|M0)               r102.3<1>:d   r3.1<0;1,0>:d     4:w
(W)     shl (1|M0)               r102.2<1>:d   r3.8<0;1,0>:ub    1:w
(W)     add (1|M0)               r2.7<1>:d     r1.6<0;1,0>:d     -r2.6<0;1,0>:d   {I@3}
(W)     add (1|M0)               r102.1<1>:d   r102.3<0;1,0>:d   r102.2<0;1,0>:d  {I@2}
        sync.nop null {A@1}
// Input and output widths fit in 16 bits. Form all eight token indices together,
// clamping inactive rows to the last input before converting to byte offsets.
(W)     mov (8|M0) r100.0<1>:w 0x76543210:v
(W)     add (1|M0) r101.0<1>:d r1.6<0;1,0>:d -1:w
(W)     add (8|M0) r100.0<1>:uw r100.0<1;1,0>:uw r2.12<0;1,0>:uw {I@2}
(W)     mul (1|M0) r124.0<1>:ud r102.2<0;1,0>:uw r1.14<0;1,0>:uw
(W)     sel (8|M0) (lt)f0.0 r100.0<1>:uw r100.0<1;1,0>:uw r101.0<0;1,0>:uw {I@2}
(W)     shl (1|M0) r124.0<1>:ud r124.0<0;1,0>:ud 1:w {I@2}
(W)     mul (8|M0) r101.0<1>:ud r100.0<1;1,0>:uw r1.14<0;1,0>:uw {I@2}
(W)     shl (1|M0) r125.0<1>:ud r1.7<0;1,0>:ud 1:w
(W)     add (1|M0) r124.0<1>:ud r124.0<0;1,0>:ud r2.1<0;1,0>:ud {I@3}
(W)     shl (8|M0) r101.0<1>:ud r101.0<1;1,0>:ud 2:w {I@3}
(W)     add (1|M0) r125.0<1>:ud r124.0<0;1,0>:ud r125.0<0;1,0>:ud {I@2}
(W)     mov (1|M0) r2.5<1>:d 0:w
(W)     mov (1|M0) r116.0<1>:ud r101.0<0;1,0>:ud {I@3}
(W)     mov (1|M0) r117.0<1>:ud r101.1<0;1,0>:ud
(W)     mov (1|M0) r118.0<1>:ud r101.2<0;1,0>:ud
(W)     mov (1|M0) r119.0<1>:ud r101.3<0;1,0>:ud
(W)     mov (1|M0) r120.0<1>:ud r101.4<0;1,0>:ud
(W)     mov (1|M0) r121.0<1>:ud r101.5<0;1,0>:ud
(W)     mov (1|M0) r122.0<1>:ud r101.6<0;1,0>:ud
(W)     mov (1|M0) r123.0<1>:ud r101.7<0;1,0>:ud
(W)     mov (1|M0) a0.0<1>:ud r2.3<0;1,0>:ud
(W)     mov (1|M0) a0.2<1>:ud r2.2<0;1,0>:ud
(W)     mov (16|M0) r68.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r70.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r72.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r74.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r76.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r78.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r80.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r82.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r84.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r86.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r88.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r90.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r92.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r94.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r96.0<1>:f 0.0:f {Compacted}
(W)     mov (16|M0) r98.0<1>:f 0.0:f {Compacted}
L1136:
// r104..111 hold both weight rows. One 256-byte load per token fills r4..67.
(W)     send.ugm (1|M0) r104 r124 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r108 r125 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r4 r116 null:0 a0.2 0x2280F500 {ExBSO,$3}
(W)     send.ugm (1|M0) r12 r117 null:0 a0.2 0x2280F500 {ExBSO,$4}
(W)     send.ugm (1|M0) r20 r118 null:0 a0.2 0x2280F500 {ExBSO,$5}
(W)     send.ugm (1|M0) r28 r119 null:0 a0.2 0x2280F500 {ExBSO,$6}
(W)     send.ugm (1|M0) r36 r120 null:0 a0.2 0x2280F500 {ExBSO,$7}
(W)     send.ugm (1|M0) r44 r121 null:0 a0.2 0x2280F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r52 r122 null:0 a0.2 0x2280F500 {ExBSO,$9}
(W)     send.ugm (1|M0) r60 r123 null:0 a0.2 0x2280F500 {ExBSO,$10}
(W)     add (1|M0) r2.5<1>:d r2.5<0;1,0>:d 64:w
(W)     cmp (16|M0) (lt)f0.1 null<1>:d r2.5<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
// Each native SIMD8 half advances by 16 columns per FMA. Keep the 16 sums in r68..99.
(W)     shl (8|M0) r112.0<1>:ud r104.0<1;1,0>:uw 16:ud {$1.dst}
(W)     shl (8|M0) r113.0<1>:ud r104.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r114.0<1>:ud r108.0<1;1,0>:uw 16:ud {$2.dst}
(W)     shl (8|M0) r115.0<1>:ud r108.8<1;1,0>:uw 16:ud
(W)     add (1|M0) r124.0<1>:d r124.0<0;1,0>:d 128:w
(W)     add (1|M0) r125.0<1>:d r125.0<0;1,0>:d 128:w
        sync.nop null {A@1}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r4.0<1;0>:f r112.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r4.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r5.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r5.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r12.0<1;0>:f r112.0<1>:f {Compacted,$4.dst}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r12.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r13.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r13.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r20.0<1;0>:f r112.0<1>:f {Compacted,$5.dst}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r20.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r21.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r21.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r28.0<1;0>:f r112.0<1>:f {Compacted,$6.dst}
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r28.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r29.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r29.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r36.0<1;0>:f r112.0<1>:f {Compacted,$7.dst}
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r36.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r37.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r37.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r44.0<1;0>:f r112.0<1>:f {Compacted,$8.dst}
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r44.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r45.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r45.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r52.0<1;0>:f r112.0<1>:f {Compacted,$9.dst}
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r52.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r53.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r53.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r60.0<1;0>:f r112.0<1>:f {Compacted,$10.dst}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r60.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r61.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r61.0<1;0>:f r115.0<1>:f {Compacted}
        sync.nop null {F@1}
(W)     shl (8|M0) r112.0<1>:ud r105.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r113.0<1>:ud r105.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r114.0<1>:ud r109.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r115.0<1>:ud r109.8<1;1,0>:uw 16:ud
        sync.nop null {A@1}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r6.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r6.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r7.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r7.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r116.0<1>:d r116.0<0;1,0>:d 256:w
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r14.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r14.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r15.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r15.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r117.0<1>:d r117.0<0;1,0>:d 256:w
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r22.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r22.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r23.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r23.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r118.0<1>:d r118.0<0;1,0>:d 256:w
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r30.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r30.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r31.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r31.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r119.0<1>:d r119.0<0;1,0>:d 256:w
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r38.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r38.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r39.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r39.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r120.0<1>:d r120.0<0;1,0>:d 256:w
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r46.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r46.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r47.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r47.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r121.0<1>:d r121.0<0;1,0>:d 256:w
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r54.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r54.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r55.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r55.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r122.0<1>:d r122.0<0;1,0>:d 256:w
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r62.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r62.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r63.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r63.0<1;0>:f r115.0<1>:f {Compacted}
(W)     add (1|M0) r123.0<1>:d r123.0<0;1,0>:d 256:w
        sync.nop null {F@1}
(W)     shl (8|M0) r112.0<1>:ud r106.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r113.0<1>:ud r106.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r114.0<1>:ud r110.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r115.0<1>:ud r110.8<1;1,0>:uw 16:ud
        sync.nop null {A@1}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r8.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r8.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r9.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r9.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r16.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r16.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r17.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r17.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r24.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r24.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r25.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r25.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r32.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r32.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r33.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r33.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r40.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r40.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r41.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r41.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r48.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r48.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r49.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r49.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r56.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r56.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r57.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r57.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r64.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r65.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r65.0<1;0>:f r115.0<1>:f {Compacted}
        sync.nop null {F@1}
(W)     shl (8|M0) r112.0<1>:ud r107.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r113.0<1>:ud r107.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r114.0<1>:ud r111.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r115.0<1>:ud r111.8<1;1,0>:uw 16:ud
        sync.nop null {A@1}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r10.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r10.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r11.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r11.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r18.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r18.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r19.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r19.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r26.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r26.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r27.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r27.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r34.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r34.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r35.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r35.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r42.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r42.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r43.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r43.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r50.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r50.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r51.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r51.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r58.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r58.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r59.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r59.0<1;0>:f r115.0<1>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r112.0<1>:f {Compacted}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r66.0<1;0>:f r114.0<1>:f {Compacted}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r67.0<1;0>:f r113.0<1>:f {Compacted}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r67.0<1;0>:f r115.0<1>:f {Compacted}
        sync.nop null {A@1}
(f0.1)  goto.b (16|M0)                       L2872                  L1136
L2872:
        join (16|M0)                         L2888
L2888:
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,F@6}
(W)     mach (1|M0)              r4.0<1>:d     r2.6<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,F@3}
(W)     cmp (16|M0)   (ne)f1.0   null<1>:d     r1.6<0;1,0>:d     r2.6<0;1,0>:d
(W)     add (1|M0)               r102.2<1>:d   r4.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r4.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r4.0<1>:f     r68.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r5.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf
(W)     mov (4|M0)               r4.0<1>:ud    r5.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r4.0<1>:f     r5.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                               {A@1}
(W)     add (1|M0)               r102.3<1>:f   r4.4<0;1,0>:f     r4.5<0;1,0>:f
(W)     add (8|M0)               r4.8<1>:w     r4.0<1;1,0>:w     8:w               {A@1}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     0:w               {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw
        and (16|M0)   (ne)f0.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(~f0.1) goto (16|M0)                         L3224                  L3224
L3168:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3224:
        join (16|M0)                         L3240
L3240:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$3.src}
        mov (16|M0)              r5.0<1>:ud    r70.0<1;1,0>:ud
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L3448                  L3448
L3376:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     or (1|M0)                r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3448:
        join (16|M0)                         L3464
L3464:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     1:w
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r2.7<0;1,0>:ud    0x1:uw
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$4.src}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w
(W)     add (1|M0)               r102.2<1>:d   r5.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r72.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r102.3<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw
        and (16|M0)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f0.0) goto (16|M0)                         L3784                  L3784
L3728:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3784:
        join (16|M0)                         L3800
L3800:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$5.src}
        mov (16|M0)              r5.0<1>:ud    r74.0<1;1,0>:ud
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L4008                  L4008
L3936:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4008:
        join (16|M0)                         L4024
L4024:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     2:w
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.7<0;1,0>:ud    0x2:uw
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$6.src}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     0:w
(W)     add (1|M0)               r102.2<1>:d   r5.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r76.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r102.3<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f1.1) goto (16|M0)                         L4344                  L4344
L4288:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4344:
        join (16|M0)                         L4360
L4360:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$7.src}
        mov (16|M0)              r5.0<1>:ud    r78.0<1;1,0>:ud
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L4568                  L4568
L4496:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     or (1|M0)                r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4568:
        join (16|M0)                         L4584
L4584:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     3:w
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r2.7<0;1,0>:ud    0x3:uw
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$8.src}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r4.0<1;1,0>:w     0:w
(W)     add (1|M0)               r102.2<1>:d   r5.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r80.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r102.3<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f1.0) goto (16|M0)                         L4904                  L4904
L4848:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4904:
        join (16|M0)                         L4920
L4920:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$9.src}
        mov (16|M0)              r5.0<1>:ud    r82.0<1;1,0>:ud
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L5128                  L5128
L5056:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5128:
        join (16|M0)                         L5144
L5144:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     4:w
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r2.7<0;1,0>:ud    0x4:uw
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$10.src}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     0:w
(W)     add (1|M0)               r102.2<1>:d   r5.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r84.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r102.3<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f0.1) goto (16|M0)                         L5464                  L5464
L5408:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5464:
        join (16|M0)                         L5480
L5480:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$11.src}
        mov (16|M0)              r5.0<1>:ud    r86.0<1;1,0>:ud
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L5688                  L5688
L5616:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     or (1|M0)                r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5688:
        join (16|M0)                         L5704
L5704:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     5:w
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r2.7<0;1,0>:ud    0x5:uw
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$12.src}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w
(W)     add (1|M0)               r102.2<1>:d   r5.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r88.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r102.3<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw
        and (16|M0)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f0.0) goto (16|M0)                         L6024                  L6024
L5968:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6024:
        join (16|M0)                         L6040
L6040:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$13.src}
        mov (16|M0)              r5.0<1>:ud    r90.0<1;1,0>:ud
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L6248                  L6248
L6176:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6248:
        join (16|M0)                         L6264
L6264:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     6:w
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.7<0;1,0>:ud    0x6:uw
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$14.src}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     0:w
(W)     add (1|M0)               r102.2<1>:d   r5.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r92.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r102.3<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f1.1) goto (16|M0)                         L6584                  L6584
L6528:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6584:
        join (16|M0)                         L6600
L6600:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$15.src}
        mov (16|M0)              r5.0<1>:ud    r94.0<1;1,0>:ud
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L6808                  L6808
L6736:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     or (1|M0)                r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6808:
        join (16|M0)                         L6824
L6824:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     7:w
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r2.7<0;1,0>:ud    0x7:uw
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$0.src}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r4.0<1;1,0>:w     0:w
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     r102.1<0;1,0>:d  {Compacted,I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r96.0<1;1,0>:f                  {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.0<0;1,0>:uw    0x0:uw              {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r7.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.0<0;1,0>:uw    0x0:uw
        and (16|M0)   (ne)f1.0   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(~f1.0) goto (16|M0)                         L7136                  L7136
L7080:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:ud    r7.0<0;1,0>:d     2:w
(W)     mov (1|M0)               r2.0<1>:f     r7.1<0;1,0>:f                    {Compacted,A@1}
(W)     send.ugm (1|M0)          null     r4      r2:1    a0.0        0x22008504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L7136:
        join (16|M0)                         L7152
L7152:
(W)     mov (16|M0)              r4.0<1>:ud    0x0:ud                              {$1.src}
        mov (16|M0)              r4.0<1>:ud    r98.0<1;1,0>:ud
(W)     add (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r2.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r2.0<1>:f     r4.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f
(W)     add (1|M0)               r2.1<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L7352                  L7352
L7288:
(W)     shl (1|M0)               r2.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.0<1>:ud    r2.0<0;1,0>:d     4:w               {I@2}
(W)     mov (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f                    {Compacted,A@1}
(W)     send.ugm (1|M0)          null     r4      r2:1    a0.0        0x22008504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L7352:
        join (16|M0)                         L7368
L7368:
(W)     mov (8|M0)               r112.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7392:
(W)     mov (16|M0)              null<1>:ud    0x72CA09DE:ud
(W)     mov (16|M0)              null<1>:ud    0x50105C72:ud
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
