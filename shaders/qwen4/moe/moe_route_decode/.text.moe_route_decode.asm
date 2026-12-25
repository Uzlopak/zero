// moe_route_decode(x, router, gate, y, gate_sum, counter, routes, used): moe_router_decode and moe_top in one
// launch. One native SIMD8 subgroup per row of the 256 x 2048 high-word router, grid {17, tokens}; row 256
// writes its shared gate at a stride of 16 floats. Each row's thread stores its logit with an atomic, waits for the
// answer and then counts itself on counter[token]; the 256th (old value & 255 == 255, so the counter is never
// reset and only has to start at zero) reads the logits past its L1 and picks the top `used` as moe_top does.
// 64-bit pointers: r1 (inline) x, router, gate, y; r2: gate_sum, counter, routes, used (r2.6). The high address
// halves take the carry from a compare: new low < step.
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
// A flag of a (1|M0) compare has only bit 0 written: the other bits of f0.0 hold whatever was there.
(W)     mov (1|M0) r7.0<1>:uw 0:uw
(W&f0.0) mov (1|M0) r7.0<1>:uw 1:uw {A@1}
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
// Row 256 only writes the shared gate.
(W)     cmp (16|M0) (eq)f0.0 null<1>:uw r7.0<0;1,0>:uw 0:uw {A@1}
(W&f0.0) jmpi Llogit
(W)     send.ugm (1|M0) null r84 r15:1 0x0 0x02008584 {A@1,$6}
(W)     jmpi Ldone
Llogit:
// The logit goes to L3 with an atomic store (its answer says it is there), then the thread counts itself.
(W)     mov (2|M0) r86.0<1>:ud r84.0<1;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r88 r86 r15:1 0x0 0x0410058B {A@1,$7}
(W)     shl (1|M0) r91.0<1>:ud r0.6<0;1,0>:ud 2:w
(W)     add (1|M0) r90.0<1>:ud r2.2<0;1,0>:ud r91.0<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (lt)f1.0 r91.1<1>:ud r90.0<0;1,0>:ud r91.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r90.1<1>:d r2.3<0;1,0>:d -r91.1<0;1,0>:d {A@1}
(W)     mov (8|M0) r93.0<1>:ud 1:ud
        sync.nop null {$7.dst}
(W)     send.ugm (1|M0) r92 r90 r93:1 0x0 0x0410058C {A@1,$8}
        sync.nop null {$8.dst}
(W)     and (1|M0) r92.1<1>:ud r92.0<0;1,0>:ud 255:uw {A@1}
// One thread of the group's 16 takes this branch alone: the kernel needs require_disable_eufusion, or the
// thread follows its fused partner's jump.
(W)     cmp (16|M0) (ne)f0.0 null<1>:ud r92.1<0;1,0>:ud 255:uw {A@1}
(W&f0.0) jmpi Ldone
// The token's last logit is in. All 256 come from L3 (L1 uncached): a line of this core's L1 could be an earlier
// token's. r40..r71 hold them, value i in lane i % 8 of r(40 + i / 8).
(W)     shl (1|M0) r9.0<1>:ud r0.6<0;1,0>:ud 10:w
(W)     add (1|M0) r86.0<1>:ud r1.6<0;1,0>:ud r9.0<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (lt)f1.0 r87.0<1>:ud r86.0<0;1,0>:ud r9.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r86.1<1>:d r1.7<0;1,0>:d -r87.0<0;1,0>:d {A@1}
(W)     add (1|M0) r88.0<1>:ud r86.0<0;1,0>:ud 256:uw {A@1}
(W)     cmp (1|M0) (lt)f1.0 r89.0<1>:ud r88.0<0;1,0>:ud 256:uw {A@1}
(W)     add (1|M0) r88.1<1>:d r86.1<0;1,0>:d -r89.0<0;1,0>:d {A@1}
(W)     add (1|M0) r90.0<1>:ud r86.0<0;1,0>:ud 512:uw {A@1}
(W)     cmp (1|M0) (lt)f1.0 r91.0<1>:ud r90.0<0;1,0>:ud 512:uw {A@1}
(W)     add (1|M0) r90.1<1>:d r86.1<0;1,0>:d -r91.0<0;1,0>:d {A@1}
(W)     add (1|M0) r92.0<1>:ud r86.0<0;1,0>:ud 768:uw {A@1}
(W)     cmp (1|M0) (lt)f1.0 r93.0<1>:ud r92.0<0;1,0>:ud 768:uw {A@1}
(W)     add (1|M0) r92.1<1>:d r86.1<0;1,0>:d -r93.0<0;1,0>:d {A@1}
(W)     send.ugm (1|M0) r40 r86 null:0 0x0 0x0284F580 {A@1,$0}
(W)     send.ugm (1|M0) r48 r88 null:0 0x0 0x0284F580 {A@1,$1}
(W)     send.ugm (1|M0) r56 r90 null:0 0x0 0x0284F580 {A@1,$2}
(W)     send.ugm (1|M0) r64 r92 null:0 0x0 0x0284F580 {A@1,$3}
// r101: 32 * lane, the first value of each dword of the index mask. r96, r97: the slots' weights.
(W)     mov (8|M0) r100.0<1>:w 0x76543210:v
(W)     shl (8|M0) r101.0<1>:ud r100.0<1;1,0>:w 5:w {A@1}
(W)     mov (8|M0) r96.0<1>:f 0.0:f
(W)     mov (8|M0) r97.0<1>:f 0.0:f
// r104: routes[token * 2 * used], one dword further after each store.
(W)     mul (1|M0) r102.0<1>:ud r0.6<0;1,0>:ud r2.12<0;1,0>:uw
(W)     shl (1|M0) r102.0<1>:ud r102.0<0;1,0>:ud 3:w {A@1}
(W)     add (1|M0) r104.0<1>:ud r2.4<0;1,0>:ud r102.0<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (lt)f1.0 r103.0<1>:ud r104.0<0;1,0>:ud r102.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r104.1<1>:d r2.5<0;1,0>:d -r103.0<0;1,0>:d {A@1}
(W)     mov (1|M0) r20.0<1>:ud 0:ud
        sync.allwr ($0,$1,$2,$3)
// One slot a round: the largest logit left, the lowest index among equals (a taken one becomes -inf).
Lslot:
(W)     sel (16|M0) (ge)f0.0 r72.0<1>:f r40.0<1;1,0>:f r42.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r74.0<1>:f r44.0<1;1,0>:f r46.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r76.0<1>:f r48.0<1;1,0>:f r50.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r78.0<1>:f r52.0<1;1,0>:f r54.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r80.0<1>:f r56.0<1;1,0>:f r58.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r82.0<1>:f r60.0<1;1,0>:f r62.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r84.0<1>:f r64.0<1;1,0>:f r66.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r86.0<1>:f r68.0<1;1,0>:f r70.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r72.0<1>:f r72.0<1;1,0>:f r74.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r76.0<1>:f r76.0<1;1,0>:f r78.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r80.0<1>:f r80.0<1;1,0>:f r82.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r84.0<1>:f r84.0<1;1,0>:f r86.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r72.0<1>:f r72.0<1;1,0>:f r76.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r80.0<1>:f r80.0<1;1,0>:f r84.0<1;1,0>:f {A@1}
(W)     sel (16|M0) (ge)f0.0 r72.0<1>:f r72.0<1;1,0>:f r80.0<1;1,0>:f {A@1}
(W)     sel (8|M0) (ge)f0.0 r72.0<1>:f r72.0<1;1,0>:f r73.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r74.0<1>:ud r72.4<1;1,0>:ud {A@1}
(W)     sel (4|M0) (ge)f0.0 r72.0<1>:f r72.0<1;1,0>:f r74.0<1;1,0>:f {A@1}
(W)     mov (2|M0) r74.0<1>:ud r72.2<1;1,0>:ud {A@1}
(W)     sel (2|M0) (ge)f0.0 r72.0<1>:f r72.0<1;1,0>:f r74.0<1;1,0>:f {A@1}
(W)     sel (1|M0) (ge)f0.0 r75.0<1>:f r72.0<0;1,0>:f r72.1<0;1,0>:f {A@1}
// No number at all: -inf, the maximum of no candidate.
(W)     cmp (1|M0) (eq)f0.0 null<1>:f r75.0<0;1,0>:f r75.0<0;1,0>:f {A@1}
(W&~f0.0) mov (1|M0) r75.0<1>:f -inf:f {A@1}
// r90: a bit per value equal to the maximum.
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r40.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.0<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r42.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.1<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r44.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.2<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r46.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.3<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r48.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.4<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r50.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.5<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r52.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.6<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r54.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.7<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r56.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.8<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r58.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.9<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r60.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.10<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r62.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.11<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r64.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.12<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r66.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.13<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r68.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.14<1>:uw f0.0<0;1,0>:uw {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:f r70.0<1;1,0>:f r75.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r90.15<1>:uw f0.0<0;1,0>:uw {A@1}
// The first set bit, or 0xffffffff when there is none (and for a maximum of -inf, as moe_top).
(W)     fbl (8|M0) r91.0<1>:ud r90.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r92.0<1>:ud r91.0<1;1,0>:ud r101.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r90.0<1;1,0>:ud 0:ud {A@1}
(W&f0.0) mov (8|M0) r92.0<1>:ud 0xFFFFFFFF:ud {A@1}
(W)     sel (4|M0) (lt)f0.0 r92.0<1>:ud r92.0<1;1,0>:ud r92.4<1;1,0>:ud {A@1}
(W)     sel (2|M0) (lt)f0.0 r92.0<1>:ud r92.0<1;1,0>:ud r92.2<1;1,0>:ud {A@1}
(W)     sel (1|M0) (lt)f0.0 r93.0<1>:ud r92.0<0;1,0>:ud r92.1<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (eq)f1.0 null<1>:f r75.0<0;1,0>:f -inf:f {A@1}
(W&f1.0) mov (1|M0) r93.0<1>:ud 0xFFFFFFFF:ud {A@1}
(W)     cmp (1|M0) (ne)f1.1 null<1>:ud r93.0<0;1,0>:ud 0xFFFFFFFF:ud {A@1}
(W)     shl (1|M0) r93.1<1>:ud r93.0<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r93.1<1>:ud r93.1<0;1,0>:ud 1280:uw {A@1}
(W)     mov (1|M0) a0.0<1>:uw r93.2<0;1,0>:uw {A@1}
(W&f1.1) mov (1|M0) r[a0.0]<1>:f -inf:f {A@1}
(W)     mov (1|M0) r94.0<1>:ud r93.0<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r104 r94:1 0x0 0x02008584 {A@1,$4}
        sync.nop null {$4.src}
(W)     add (1|M0) r104.0<1>:ud r104.0<0;1,0>:ud 4:uw
(W)     cmp (1|M0) (lt)f1.0 r103.0<1>:ud r104.0<0;1,0>:ud 4:uw {A@1}
(W)     add (1|M0) r104.1<1>:d r104.1<0;1,0>:d -r103.0<0;1,0>:d {A@1}
// exp(maximum - largest) with moe_top's instructions: exp2 of the two parts of the range reduction.
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r20.0<0;1,0>:ud 0:ud {A@1}
(W&f0.0) mov (1|M0) r108.1<1>:f r75.0<0;1,0>:f {A@1}
(W&f0.0) mov (1|M0) r108.2<1>:f 0.0:f {A@1}
(W)     add (1|M0) r110.0<1>:f r75.0<0;1,0>:f -r108.1<0;1,0>:f {A@1}
(W)     mul (1|M0) r110.1<1>:f r110.0<0;1,0>:f 1.442695e+00:f {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r110.0<0;1,0>:f -105.0:f {A@1}
(W)     rndz (1|M0) r110.2<1>:f r110.1<0;1,0>:f {A@1}
(W)     mov (1|M0) r110.3<1>:ud 0xBF317200:ud
(W)     math.exp (1|M0) r111.0<1>:f r110.2<0;1,0>:f {@1,$9}
(W)     mad (1|M0) r110.4<1>:f r110.0<0;0>:f r110.3<0;0>:f r110.2<0>:f {A@1}
(W)     mov (1|M0) r110.5<1>:ud 0xB5BFBE8E:ud
(W)     cmp (1|M0) (gt)f0.1 null<1>:f r110.0<0;1,0>:f 105.0:f {A@1}
(W)     mad (1|M0) r110.6<1>:f r110.4<0;0>:f r110.5<0;0>:f r110.2<0>:f {A@1}
(W)     mul (1|M0) r110.7<1>:f r110.6<0;1,0>:f 1.442695e+00:f {A@1}
(W)     math.exp (1|M0) r111.1<1>:f r110.7<0;1,0>:f {@1,$10}
        sync.nop null {$9.dst}
        sync.nop null {$10.dst}
(W)     mul (1|M0) r110.7<1>:f r111.0<0;1,0>:f r111.1<0;1,0>:f
(W&~f0.0) sel (1|M0) r110.7<1>:f r110.7<0;1,0>:f 0.0:f {A@1}
(W&~f0.1) sel (1|M0) r110.7<1>:f r110.7<0;1,0>:f inf:f {A@1}
(W)     add (1|M0) r108.2<1>:f r108.2<0;1,0>:f r110.7<0;1,0>:f {A@1}
(W)     shl (1|M0) r111.2<1>:ud r20.0<0;1,0>:ud 2:w
(W)     add (1|M0) r111.2<1>:ud r111.2<0;1,0>:ud 3072:uw {A@1}
(W)     mov (1|M0) a0.0<1>:uw r111.4<0;1,0>:uw {A@1}
(W)     mov (1|M0) r[a0.0]<1>:f r110.7<0;1,0>:f {A@1}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 1:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r20.0<0;1,0>:ud r2.6<0;1,0>:ud {A@1}
(W&f0.0) jmpi Lslot
// weight / total for every slot, with moe_top's division: a huge divisor scaled down, x / x = 1.
(W)     and (1|M0) (eq)f1.0 r113.0<1>:d r108.2<0;1,0>:d 2139095040:d {A@1}
(W)     mov (1|M0) r113.1<1>:f 0x4F800000:f
(W&f1.0) sel (1|M0) r113.1<1>:f r113.1<0;1,0>:f 1.0:f {A@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r113.0<0;1,0>:ud 0x64000000:ud {A@1}
(W&~f1.0) sel (1|M0) r113.2<1>:f r113.1<0;1,0>:f 0x2F800000:f {A@1}
(W)     mul (1|M0) r113.3<1>:f r108.2<0;1,0>:f r113.2<0;1,0>:f {A@1}
(W)     math.inv (1|M0) r113.4<1>:f r113.3<0;1,0>:f {@1,$11}
        sync.nop null {$11.dst}
(W)     mul (16|M0) acc0.0<1>:f r113.4<0;1,0>:f r96.0<1;1,0>:f {A@1}
(W)     and (1|M0) r113.5<1>:d r108.2<0;1,0>:d 8388607:d {A@1}
(W)     mul (16|M0) acc0.0<1>:f acc0.0<1;1,0>:f r113.2<0;1,0>:f {A@1}
(W)     cmp (16|M0) (eq)f0.1 null<1>:d r113.5<0;1,0>:d 0:w {A@1}
(W&~f0.1) cmp (16|M0) (eq)f0.1 null<1>:d r113.0<0;1,0>:d 0:w {A@1}
(W)     not (1|M0) f0.0<1>:uw f0.1<0;1,0>:uw {A@1}
(W&f0.0) cmp (16|M0) (eq)f0.0 null<1>:f r96.0<1;1,0>:f r108.2<0;1,0>:f {A@1}
(W&~f0.0) sel (16|M0) r114.0<1>:f acc0.0<1;1,0>:f 1.0:f {A@1}
// r104 now stands at the weights: routes[token * 2 * used + used].
(W)     mov (1|M0) r20.0<1>:ud 0:ud
Lweight:
(W)     shl (1|M0) r111.2<1>:ud r20.0<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r111.2<1>:ud r111.2<0;1,0>:ud 3648:uw {A@1}
(W)     mov (1|M0) a0.0<1>:uw r111.4<0;1,0>:uw {A@1}
(W)     mov (1|M0) r94.0<1>:f r[a0.0]<0;1,0>:f {A@1}
(W)     send.ugm (1|M0) null r104 r94:1 0x0 0x02008584 {A@1,$4}
        sync.nop null {$4.src}
(W)     add (1|M0) r104.0<1>:ud r104.0<0;1,0>:ud 4:uw
(W)     cmp (1|M0) (lt)f1.0 r103.0<1>:ud r104.0<0;1,0>:ud 4:uw {A@1}
(W)     add (1|M0) r104.1<1>:d r104.1<0;1,0>:d -r103.0<0;1,0>:d {A@1}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r20.0<0;1,0>:ud r2.6<0;1,0>:ud {A@1}
(W&f0.0) jmpi Lweight
Ldone:
(W)     send.gtwy (1|M0) null r112 null:0 0x0 0x02000010 {EOT,A@1}
        illegal
