// One native SIMD8 subgroup per row of the 256 x 2048 high-word router.
// Group Y is the token. Row 256 writes its shared gate at a stride of 16 floats.
// 64-bit pointers from the inline payload (r1: x, router, gate, y; r2.0: gate_sum), no surfaces.
// The high address halves take the carry from a compare: new low < step.
L0:
(W)     mov (8|M0)               r31.0<1>:ud  0x0:ud
(W)     and (1|M0)               r31.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r31.2<1>:ud  r31.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r31    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r112.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0) r10.0<1>:ud r0.1<0;1,0>:ud 4:w
(W)     add (1|M0) r10.0<1>:ud r0.8<0;1,0>:ub r10.0<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r10.0<0;1,0>:ud 256:uw {I@1}
(W&f0.0) jmpi Ldone
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r10.0<0;1,0>:ud 256:uw
(W)     and (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 255:uw
(W)     shl (1|M0) r11.0<1>:ud r10.0<0;1,0>:ud 2:w {I@1}
(W)     shl (1|M0) r8.0<1>:ud r10.0<0;1,0>:ud 12:w {I@2}
(W)     shl (1|M0) r4.0<1>:ud r0.6<0;1,0>:ud 13:w
(W)     shl (1|M0) r9.0<1>:ud r0.6<0;1,0>:ud 10:w
(W&f0.0) shl (1|M0) r9.0<1>:ud r0.6<0;1,0>:ud 6:w {I@1}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r9.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r6.0<1>:ud r4.0<0;1,0>:ud 8192:uw
(W)     mov (8|M0) r96.0<1>:f 0.0:f
(W)     mov (8|M0) r97.0<1>:f 0.0:f
// r80 x tile, r81 x tile + 256 B, r82 weights, r84 output.
        sync.nop null {$0.dst}
(W)     mov (1|M0) r80.0<1>:ud r1.0<0;1,0>:ud
(W)     mov (1|M0) r80.1<1>:ud r1.1<0;1,0>:ud
(W)     mov (1|M0) r82.0<1>:ud r1.2<0;1,0>:ud
(W)     mov (1|M0) r82.1<1>:ud r1.3<0;1,0>:ud
(W&f0.0) mov (1|M0) r82.0<1>:ud r1.4<0;1,0>:ud {I@2}
(W&f0.0) mov (1|M0) r82.1<1>:ud r1.5<0;1,0>:ud {I@2}
(W)     mov (1|M0) r84.0<1>:ud r1.6<0;1,0>:ud
(W)     mov (1|M0) r84.1<1>:ud r1.7<0;1,0>:ud
(W&f0.0) mov (1|M0) r84.0<1>:ud r2.0<0;1,0>:ud {I@2}
(W&f0.0) mov (1|M0) r84.1<1>:ud r2.1<0;1,0>:ud {I@2}
(W)     add (1|M0) r80.0<1>:ud r80.0<0;1,0>:ud r4.0<0;1,0>:ud {I@7}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r80.0<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r80.1<1>:d r80.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     add (1|M0) r82.0<1>:ud r82.0<0;1,0>:ud r8.0<0;1,0>:ud {I@7}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r82.0<0;1,0>:ud r8.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r82.1<1>:d r82.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     add (1|M0) r84.0<1>:ud r84.0<0;1,0>:ud r11.0<0;1,0>:ud {I@7}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r84.0<0;1,0>:ud r11.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r84.1<1>:d r84.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     add (1|M0) r81.0<1>:ud r80.0<0;1,0>:ud 256:uw {I@7}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r81.0<0;1,0>:ud 256:uw {I@1}
(W)     add (1|M0) r81.1<1>:d r80.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     send.ugm (1|M0) r48 r82 null:0 0x0 0x0280F580 {A@1,$4}
(W)     send.ugm (1|M0) r16 r80 null:0 0x0 0x0280F580 {A@1,$0}
(W)     send.ugm (1|M0) r24 r81 null:0 0x0 0x0280F580 {A@1,$1}
(W)     add (1|M0) r80.0<1>:ud r80.0<0;1,0>:ud 512:uw {$0.src}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r80.0<0;1,0>:ud 512:uw {I@1}
(W)     add (1|M0) r80.1<1>:d r80.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     add (1|M0) r81.0<1>:ud r81.0<0;1,0>:ud 512:uw {$1.src}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r81.0<0;1,0>:ud 512:uw {I@1}
(W)     add (1|M0) r81.1<1>:d r81.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     add (1|M0) r82.0<1>:ud r82.0<0;1,0>:ud 256:uw {$4.src}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r82.0<0;1,0>:ud 256:uw {I@1}
(W)     add (1|M0) r82.1<1>:d r82.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:uw
// Ping-pong 128-column tiles. r16..31 and r32..47 hold x, r48..55
// and r56..63 hold packed weights. Shift the high words into r64..79
// to recover the exact FP32 values. r96 and r97 keep the two halves
// of the logical SIMD16 sum in column order.
Ltile:
(W)     send.ugm (1|M0) r56 r82 null:0 0x0 0x0280F580 {A@1,$5}
(W)     send.ugm (1|M0) r32 r80 null:0 0x0 0x0280F580 {A@1,$2}
(W)     send.ugm (1|M0) r40 r81 null:0 0x0 0x0280F580 {A@1,$3}
(W)     add (1|M0) r80.0<1>:ud r80.0<0;1,0>:ud 512:uw {$2.src}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r80.0<0;1,0>:ud 512:uw {I@1}
(W)     add (1|M0) r80.1<1>:d r80.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     add (1|M0) r81.0<1>:ud r81.0<0;1,0>:ud 512:uw {$3.src}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r81.0<0;1,0>:ud 512:uw {I@1}
(W)     add (1|M0) r81.1<1>:d r81.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     add (1|M0) r82.0<1>:ud r82.0<0;1,0>:ud 256:uw {$5.src}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r82.0<0;1,0>:ud 256:uw {I@1}
(W)     add (1|M0) r82.1<1>:d r82.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r4.0<0;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (8|M0) r64.0<1>:ud r48.0<1;1,0>:uw 16:ud {$4.dst}
(W)     shl (8|M0) r65.0<1>:ud r48.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r66.0<1>:ud r49.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r67.0<1>:ud r49.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r68.0<1>:ud r50.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r69.0<1>:ud r50.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r70.0<1>:ud r51.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r71.0<1>:ud r51.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r72.0<1>:ud r52.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r73.0<1>:ud r52.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r74.0<1>:ud r53.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r75.0<1>:ud r53.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r76.0<1>:ud r54.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r77.0<1>:ud r54.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r78.0<1>:ud r55.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r79.0<1>:ud r55.8<1;1,0>:uw 16:ud
        sync.nop null {A@1}
(W)     mad (8|M0) acc0.0<1>:f r96.0<1;0>:f r16.0<1;0>:f r64.0<1>:f {$0.dst}
(W)     mad (8|M0) acc1.0<1>:f r97.0<1;0>:f r17.0<1;0>:f r65.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r18.0<1;0>:f r66.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r19.0<1;0>:f r67.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r20.0<1;0>:f r68.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r21.0<1;0>:f r69.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r22.0<1;0>:f r70.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r23.0<1;0>:f r71.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r24.0<1;0>:f r72.0<1>:f {$1.dst}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r25.0<1;0>:f r73.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r26.0<1;0>:f r74.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r27.0<1;0>:f r75.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r28.0<1;0>:f r76.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r29.0<1;0>:f r77.0<1>:f
(W)     mad (8|M0) r96.0<1>:f acc0.0<1;0>:f r30.0<1;0>:f r78.0<1>:f
(W)     mad (8|M0) r97.0<1>:f acc1.0<1;0>:f r31.0<1;0>:f r79.0<1>:f
(W&~f0.0) jmpi Llast
(W)     send.ugm (1|M0) r48 r82 null:0 0x0 0x0280F580 {A@1,$4}
(W)     send.ugm (1|M0) r16 r80 null:0 0x0 0x0280F580 {A@1,$0}
(W)     send.ugm (1|M0) r24 r81 null:0 0x0 0x0280F580 {A@1,$1}
(W)     add (1|M0) r80.0<1>:ud r80.0<0;1,0>:ud 512:uw {$0.src}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r80.0<0;1,0>:ud 512:uw {I@1}
(W)     add (1|M0) r80.1<1>:d r80.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     add (1|M0) r81.0<1>:ud r81.0<0;1,0>:ud 512:uw {$1.src}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r81.0<0;1,0>:ud 512:uw {I@1}
(W)     add (1|M0) r81.1<1>:d r81.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     add (1|M0) r82.0<1>:ud r82.0<0;1,0>:ud 256:uw {$4.src}
(W)     cmp (1|M0) (lt)f1.0 r83.0<1>:ud r82.0<0;1,0>:ud 256:uw {I@1}
(W)     add (1|M0) r82.1<1>:d r82.1<0;1,0>:d -r83.0<0;1,0>:d {I@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:uw
(W)     shl (8|M0) r64.0<1>:ud r56.0<1;1,0>:uw 16:ud {$5.dst}
(W)     shl (8|M0) r65.0<1>:ud r56.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r66.0<1>:ud r57.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r67.0<1>:ud r57.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r68.0<1>:ud r58.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r69.0<1>:ud r58.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r70.0<1>:ud r59.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r71.0<1>:ud r59.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r72.0<1>:ud r60.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r73.0<1>:ud r60.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r74.0<1>:ud r61.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r75.0<1>:ud r61.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r76.0<1>:ud r62.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r77.0<1>:ud r62.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r78.0<1>:ud r63.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r79.0<1>:ud r63.8<1;1,0>:uw 16:ud
        sync.nop null {A@1}
(W)     mad (8|M0) acc0.0<1>:f r96.0<1;0>:f r32.0<1;0>:f r64.0<1>:f {$2.dst}
(W)     mad (8|M0) acc1.0<1>:f r97.0<1;0>:f r33.0<1;0>:f r65.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r66.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r35.0<1;0>:f r67.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r68.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r69.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r70.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r39.0<1;0>:f r71.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r40.0<1;0>:f r72.0<1>:f {$3.dst}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r73.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r42.0<1;0>:f r74.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r43.0<1;0>:f r75.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r44.0<1;0>:f r76.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r77.0<1>:f
(W)     mad (8|M0) r96.0<1>:f acc0.0<1;0>:f r46.0<1;0>:f r78.0<1>:f
(W)     mad (8|M0) r97.0<1>:f acc1.0<1;0>:f r47.0<1;0>:f r79.0<1>:f
(W)     jmpi Ltile
// Consume the last outstanding tile without reading past column 2047.
Llast:
(W)     shl (8|M0) r64.0<1>:ud r56.0<1;1,0>:uw 16:ud {$5.dst}
(W)     shl (8|M0) r65.0<1>:ud r56.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r66.0<1>:ud r57.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r67.0<1>:ud r57.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r68.0<1>:ud r58.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r69.0<1>:ud r58.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r70.0<1>:ud r59.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r71.0<1>:ud r59.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r72.0<1>:ud r60.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r73.0<1>:ud r60.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r74.0<1>:ud r61.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r75.0<1>:ud r61.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r76.0<1>:ud r62.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r77.0<1>:ud r62.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r78.0<1>:ud r63.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r79.0<1>:ud r63.8<1;1,0>:uw 16:ud
        sync.nop null {A@1}
(W)     mad (8|M0) acc0.0<1>:f r96.0<1;0>:f r32.0<1;0>:f r64.0<1>:f {$2.dst}
(W)     mad (8|M0) acc1.0<1>:f r97.0<1;0>:f r33.0<1;0>:f r65.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r66.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r35.0<1;0>:f r67.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r68.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r69.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r70.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r39.0<1;0>:f r71.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r40.0<1;0>:f r72.0<1>:f {$3.dst}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r73.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r42.0<1;0>:f r74.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r43.0<1;0>:f r75.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r44.0<1;0>:f r76.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r77.0<1>:f
(W)     mad (8|M0) r96.0<1>:f acc0.0<1;0>:f r46.0<1;0>:f r78.0<1>:f
(W)     mad (8|M0) r97.0<1>:f acc1.0<1;0>:f r47.0<1;0>:f r79.0<1>:f
// Match the router reduction by pairing lanes at distances 8, 4, 2 and 1.
(W)     add (8|M0) r12.0<1>:f r96.0<1;1,0>:f r97.0<1;1,0>:f {F@1}
(W)     mov (4|M0) r13.0<1>:ud r12.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r14.0<1>:f r12.0<1;1,0>:f r13.0<1;1,0>:f {I@1}
(W)     add (1|M0) r15.0<1>:f r14.0<0;1,0>:f r14.2<0;1,0>:f {F@1}
(W)     add (1|M0) r15.1<1>:f r14.1<0;1,0>:f r14.3<0;1,0>:f
(W)     add (1|M0) r15.0<1>:f r15.0<0;1,0>:f r15.1<0;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r84 r15:1 0x0 0x02008584 {A@1,$6}
Ldone:
(W)     send.gtwy (1|M0) null r112 null:0 0x0 0x02000010 {EOT,A@1}
        illegal
