// The FP16 input of vae_conv_down, from an FP32 tensor [row + 1][group][column + 1][16] of 2 width by height pixels.
// y: [row + 1][group][pixel][16], `stride` pixels a group's row: from 0 the even columns (width of them, then zeros up to
// `odd`), from `odd` the odd columns. Rows 0 and height + 1 are zero, as is every pixel past width, which is the padding the
// strided convolution reads below and right of the picture.
// Args: x, y, width (half of x's), height, groups, plane_in (x's pixels from a group to the next), odd, stride.
// Grid (odd / 8, height + 2, groups). A thread: the 8 even and 8 odd pixels from column 16 t of one stored row of one group.
// No jumps.
//
// r4.0 8t, r4.1 how many of the eight exist, r4.2 the row loaded. r5 r6 addresses of x, r7 r8 of the even and odd pixels.
// r16..47 x, two registers a pixel; r64..71 the even pixels, r72..79 the odd ones. $1 $2 x, $3 $4 y.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {$0.dst}
(W)     mov (1|M0) a0.0<1>:ud r2.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.1<1>:ud r2.5<0;1,0>:ud
// 8t, and min(max(width - 8t, 0), 8) pixels in the inner rows, none in the border rows
(W)     shl (1|M0) r4.0<1>:ud r0.1<0;1,0>:ud 3:w {A@1}
(W)     add (1|M0) r4.1<1>:d r1.4<0;1,0>:d -r4.0<0;1,0>:d {I@1}
(W)     sel (1|M0) (lt)f0.0 r4.1<1>:d r4.1<0;1,0>:d 8:w {I@1}
(W)     sel (1|M0) (ge)f0.0 r4.1<1>:d r4.1<0;1,0>:d 0:w {I@1}
(W)     add (1|M0) r4.2<1>:ud r0.6<0;1,0>:ud -1:w {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r4.2<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r4.1<1>:d 0:w {I@2}
// the row loaded: min(m, height), as the last one has no row of x behind it
(W)     sel (1|M0) (lt)f0.0 r4.2<1>:ud r0.6<0;1,0>:ud r1.5<0;1,0>:ud {A@1}
// x: ((row * groups + g) * plane_in + 16t + 1) * 64
(W)     mul (1|M0) r5.0<1>:ud r4.2<0;1,0>:ud r1.12<0;1,0>:uw {A@1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r0.7<0;1,0>:ud {A@1}
(W)     mul (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r1.14<0;1,0>:uw {A@1}
(W)     shl (1|M0) r4.3<1>:ud r0.1<0;1,0>:ud 4:w
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r4.3<0;1,0>:ud {A@1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 1:uw {A@1}
(W)     shl (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 6:w {A@1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r2.2<0;1,0>:ud {A@1}
(W)     add (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud 512:uw {A@1}
// y: ((m * groups + g) * stride + 8t) * 32, the odd pixels odd * 32 further
(W)     mul (1|M0) r7.0<1>:ud r0.6<0;1,0>:ud r1.12<0;1,0>:uw {A@1}
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud r0.7<0;1,0>:ud {A@1}
(W)     mul (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud r2.2<0;1,0>:uw {A@1}
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud r4.0<0;1,0>:ud {A@1}
(W)     shl (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud r2.3<0;1,0>:ud {A@1}
(W)     shl (1|M0) r8.0<1>:ud r2.0<0;1,0>:ud 5:w
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud r7.0<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r16 r5 null:0 a0.0 0x2300F700 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) r32 r6 null:0 a0.0 0x2300F700 {ExBSO,A@1,$2}
        sync.nop null {$1.dst}
// even pixel k is x pixel 2k of the sixteen, odd pixel k the one after it
(W)     mov (8|M0) r64.0<1>:hf r16.0<1;1,0>:f
(W)     mov (8|M0) r64.8<1>:hf r17.0<1;1,0>:f
(W)     mov (8|M0) r72.0<1>:hf r18.0<1;1,0>:f
(W)     mov (8|M0) r72.8<1>:hf r19.0<1;1,0>:f
(W)     mov (8|M0) r65.0<1>:hf r20.0<1;1,0>:f
(W)     mov (8|M0) r65.8<1>:hf r21.0<1;1,0>:f
(W)     mov (8|M0) r73.0<1>:hf r22.0<1;1,0>:f
(W)     mov (8|M0) r73.8<1>:hf r23.0<1;1,0>:f
(W)     mov (8|M0) r66.0<1>:hf r24.0<1;1,0>:f
(W)     mov (8|M0) r66.8<1>:hf r25.0<1;1,0>:f
(W)     mov (8|M0) r74.0<1>:hf r26.0<1;1,0>:f
(W)     mov (8|M0) r74.8<1>:hf r27.0<1;1,0>:f
(W)     mov (8|M0) r67.0<1>:hf r28.0<1;1,0>:f
(W)     mov (8|M0) r67.8<1>:hf r29.0<1;1,0>:f
(W)     mov (8|M0) r75.0<1>:hf r30.0<1;1,0>:f
(W)     mov (8|M0) r75.8<1>:hf r31.0<1;1,0>:f
        sync.nop null {$2.dst}
(W)     mov (8|M0) r68.0<1>:hf r32.0<1;1,0>:f
(W)     mov (8|M0) r68.8<1>:hf r33.0<1;1,0>:f
(W)     mov (8|M0) r76.0<1>:hf r34.0<1;1,0>:f
(W)     mov (8|M0) r76.8<1>:hf r35.0<1;1,0>:f
(W)     mov (8|M0) r69.0<1>:hf r36.0<1;1,0>:f
(W)     mov (8|M0) r69.8<1>:hf r37.0<1;1,0>:f
(W)     mov (8|M0) r77.0<1>:hf r38.0<1;1,0>:f
(W)     mov (8|M0) r77.8<1>:hf r39.0<1;1,0>:f
(W)     mov (8|M0) r70.0<1>:hf r40.0<1;1,0>:f
(W)     mov (8|M0) r70.8<1>:hf r41.0<1;1,0>:f
(W)     mov (8|M0) r78.0<1>:hf r42.0<1;1,0>:f
(W)     mov (8|M0) r78.8<1>:hf r43.0<1;1,0>:f
(W)     mov (8|M0) r71.0<1>:hf r44.0<1;1,0>:f
(W)     mov (8|M0) r71.8<1>:hf r45.0<1;1,0>:f
(W)     mov (8|M0) r79.0<1>:hf r46.0<1;1,0>:f
(W)     mov (8|M0) r79.8<1>:hf r47.0<1;1,0>:f
        sync.nop null {A@1}
// zero the pixels that do not exist: k >= r4.1
(W)     cmp (8|M0) (le)f0.0 null<1>:d r4.1<0;1,0>:d 0:w
(W&f0.0) mov (8|M0) r64.0<1>:ud 0x0:ud
(W&f0.0) mov (8|M0) r72.0<1>:ud 0x0:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:d r4.1<0;1,0>:d 1:w
(W&f0.0) mov (8|M0) r65.0<1>:ud 0x0:ud
(W&f0.0) mov (8|M0) r73.0<1>:ud 0x0:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:d r4.1<0;1,0>:d 2:w
(W&f0.0) mov (8|M0) r66.0<1>:ud 0x0:ud
(W&f0.0) mov (8|M0) r74.0<1>:ud 0x0:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:d r4.1<0;1,0>:d 3:w
(W&f0.0) mov (8|M0) r67.0<1>:ud 0x0:ud
(W&f0.0) mov (8|M0) r75.0<1>:ud 0x0:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:d r4.1<0;1,0>:d 4:w
(W&f0.0) mov (8|M0) r68.0<1>:ud 0x0:ud
(W&f0.0) mov (8|M0) r76.0<1>:ud 0x0:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:d r4.1<0;1,0>:d 5:w
(W&f0.0) mov (8|M0) r69.0<1>:ud 0x0:ud
(W&f0.0) mov (8|M0) r77.0<1>:ud 0x0:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:d r4.1<0;1,0>:d 6:w
(W&f0.0) mov (8|M0) r70.0<1>:ud 0x0:ud
(W&f0.0) mov (8|M0) r78.0<1>:ud 0x0:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:d r4.1<0;1,0>:d 7:w
(W&f0.0) mov (8|M0) r71.0<1>:ud 0x0:ud
(W&f0.0) mov (8|M0) r79.0<1>:ud 0x0:ud
// the odd pixels only where their part of the row reaches: past it lies the next group
(W)     cmp (1|M0) (lt)f0.1 null<1>:d r4.0<0;1,0>:d r1.4<0;1,0>:d {A@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r7 r64:8 a0.1 0x2200E704 {ExBSO,A@1,$3}
(W&f0.1) send.ugm (1|M0) null r8 r72:8 a0.1 0x2200E704 {ExBSO,A@1,$4}
        sync.nop null {$3.src}
        sync.nop null {$4.src}
(W)     mov (8|M0) r127.0<1>:ud r0.0<1;1,0>:ud {A@1}
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
