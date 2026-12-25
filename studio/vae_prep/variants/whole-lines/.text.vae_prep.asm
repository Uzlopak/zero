// A convolution's FP16 input, border included, from an FP32 tensor, both [row + 1][group][column + 1][16] (Planes in
// vae_planes.hpp). mode 0: copy; 1: RMS norm over a pixel's channels (eps 1e-12) times gamma; 2: that and SiLU; 3: the nearest
// pixel of an input half the size. Args: x, gamma, y, width, height (of y), groups, mode.
// A thread: eight stored columns of one stored row, from a multiple of 8, so that it writes whole lines; the border's pixels
// become zero. Grid (ceil((width + 2) / 8), height + 2).
// Lane c sums the squares of channel c over the groups in order; then c + (c + 1) for even c, l + (l + 4), 0 + 2 and 1 + 3, and both.
// Jumps depend on the mode and the groups only.
//
// r2 r3 r4 addresses of the next group's x, gamma and y; r5.0 r5.1 bytes to the next group of x and y, r5.2 groups left, r5.3 first
// x, r5.4 shift, r5.5 the first column, r5.6 columns stored (even); r7 a mask a pixel; r8 a factor a pixel; r12..15 addresses of
// two columns each at the right edge. r16..31 x, 2 registers a pixel; r32..47 the result; r48 r49 gamma; r64..79 sums or FP16
// with gaps; r80..95 scratch; r96..103 what is stored.
L0:
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {A@1}
(W)     mov (1|M0) a0.0<1>:ud r1.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.1<1>:ud r1.5<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.2<1>:ud r1.6<0;1,0>:ud {A@1}
(W)     mov (1|M0) r5.4<1>:ud 0:uw {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r1.3<0;1,0>:ud 3:uw {A@1}
(W&f0.0) mov (1|M0) r5.4<1>:ud 1:uw {A@1}
// columns of a group: whole tiles of 8 and two
(W)     shr (1|M0) r6.0<1>:ud r1.0<0;1,0>:ud r5.4<0;1,0>:ud {A@1}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 7:uw {A@1}
(W)     and (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 0xFFFFFFF8:ud {A@1}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 2:uw {A@1}
(W)     add (1|M0) r6.1<1>:ud r1.0<0;1,0>:ud 7:uw {A@1}
(W)     and (1|M0) r6.1<1>:ud r6.1<0;1,0>:ud 0xFFFFFFF8:ud {A@1}
(W)     add (1|M0) r6.1<1>:ud r6.1<0;1,0>:ud 2:uw {A@1}
(W)     shl (1|M0) r5.0<1>:ud r6.0<0;1,0>:ud 6:w {A@1}
(W)     shl (1|M0) r5.1<1>:ud r6.1<0;1,0>:ud 5:w {A@1}
(W)     shl (1|M0) r5.5<1>:ud r0.1<0;1,0>:ud 3:w {A@1}
(W)     add (1|M0) r5.6<1>:ud r1.0<0;1,0>:ud 3:uw {A@1}
(W)     and (1|M0) r5.6<1>:ud r5.6<0;1,0>:ud 0xFFFFFFFE:ud {A@1}
// x: row (r + shift) >> shift, at most the last one that has pixels, as a load at the right edge runs into the next row
(W)     add (1|M0) r6.2<1>:ud r0.6<0;1,0>:ud r5.4<0;1,0>:ud {A@1}
(W)     shr (1|M0) r6.2<1>:ud r6.2<0;1,0>:ud r5.4<0;1,0>:ud {A@1}
(W)     shr (1|M0) r6.3<1>:ud r1.1<0;1,0>:ud r5.4<0;1,0>:ud {A@1}
(W)     sel (1|M0) (lt)f0.0 r6.2<1>:ud r6.2<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W)     mul (1|M0) r6.2<1>:ud r6.2<0;1,0>:ud r1.4<0;1,0>:uw {A@1}
(W)     mul (1|M0) r6.2<1>:ud r6.2<0;1,0>:ud r6.0<0;1,0>:uw {A@1}
(W)     shr (1|M0) r6.3<1>:ud r5.5<0;1,0>:ud r5.4<0;1,0>:ud {A@1}
(W)     add (1|M0) r6.2<1>:ud r6.2<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W)     shl (1|M0) r5.3<1>:ud r6.2<0;1,0>:ud 6:w {A@1}
(W)     mul (1|M0) r6.4<1>:ud r0.6<0;1,0>:ud r1.4<0;1,0>:uw {A@1}
(W)     mul (1|M0) r6.4<1>:ud r6.4<0;1,0>:ud r6.2<0;1,0>:uw {A@1}
(W)     add (1|M0) r6.4<1>:ud r6.4<0;1,0>:ud r5.5<0;1,0>:ud {A@1}
(W)     shl (1|M0) r4.0<1>:ud r6.4<0;1,0>:ud 5:w {A@1}
// masks: column - 1 < width and row - 1 < height, unsigned
(W)     mov (8|M0) r9.0<1>:uw 0x76543210:uv {A@1}
(W)     add (8|M0) r10.0<1>:ud r9.0<1;1,0>:uw r5.5<0;1,0>:ud {A@1}
(W)     add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud -1:w {A@1}
(W)     cmp (8|M0) (lt)f0.0 r7.0<1>:ud r10.0<1;1,0>:ud r1.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r6.5<1>:ud r0.6<0;1,0>:ud -1:w {A@1}
(W)     cmp (1|M0) (lt)f0.0 r6.6<1>:ud r6.5<0;1,0>:ud r1.1<0;1,0>:ud {A@1}
(W)     and (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r6.6<0;1,0>:ud {A@1}
(W)     add (1|M0) r6.7<1>:ud r1.3<0;1,0>:ud -1:w {A@1}
(W)     mov (1|M0) r2.0<1>:ud r5.3<0;1,0>:ud {A@1}
(W)     mov (1|M0) r5.2<1>:ud r1.2<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r16 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$0}
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r6.7<0;1,0>:ud 2:uw {A@1}
(W&~f1.0) jmpi LStep

// Pass 1: the squares.
(W)     mov (16|M0) r64.0<1>:ud 0x0:ud {A@1}
(W)     mov (16|M0) r66.0<1>:ud 0x0:ud
(W)     mov (16|M0) r68.0<1>:ud 0x0:ud
(W)     mov (16|M0) r70.0<1>:ud 0x0:ud
(W)     mov (16|M0) r72.0<1>:ud 0x0:ud
(W)     mov (16|M0) r74.0<1>:ud 0x0:ud
(W)     mov (16|M0) r76.0<1>:ud 0x0:ud
(W)     mov (16|M0) r78.0<1>:ud 0x0:ud
        sync.nop null {A@1}
LSum:
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud r5.0<0;1,0>:ud {$0.src}
(W)     add (1|M0) r5.2<1>:d r5.2<0;1,0>:d -1:w
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r5.2<0;1,0>:d 0:w {I@1}
        sync.nop null {$0.dst}
(W)     mad (16|M0) r64.0<1>:f r64.0<1;0>:f r16.0<1;0>:f r16.0<1>:f {F@7}
(W)     mad (16|M0) r66.0<1>:f r66.0<1;0>:f r18.0<1;0>:f r18.0<1>:f {F@7}
(W)     mad (16|M0) r68.0<1>:f r68.0<1;0>:f r20.0<1;0>:f r20.0<1>:f {F@7}
(W)     mad (16|M0) r70.0<1>:f r70.0<1;0>:f r22.0<1;0>:f r22.0<1>:f {F@7}
(W)     mad (16|M0) r72.0<1>:f r72.0<1;0>:f r24.0<1;0>:f r24.0<1>:f {F@7}
(W)     mad (16|M0) r74.0<1>:f r74.0<1;0>:f r26.0<1;0>:f r26.0<1>:f {F@7}
(W)     mad (16|M0) r76.0<1>:f r76.0<1;0>:f r28.0<1;0>:f r28.0<1>:f {F@7}
(W)     mad (16|M0) r78.0<1>:f r78.0<1;0>:f r30.0<1;0>:f r30.0<1>:f {F@7}
(W&f0.0) send.ugm (1|M0) r16 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$0}
(W&f0.0) jmpi LSum

// A pixel's sum into r10.p, then r8 = rsqrt(sum / channels + eps). a0.12: its sums, a0.13: r10.p.
        sync.nop null {A@1}
(W)     mov (1|M0) a0.12<1>:uw 2048:uw
(W)     mov (1|M0) a0.13<1>:uw 320:uw
LPixel:
(W)     mov (8|M0) r80.0<1>:ud r[a0.12]<2;1,0>:ud {A@1}
(W)     mov (8|M0) r81.0<1>:ud r[a0.12,4]<2;1,0>:ud {A@1}
(W)     add (8|M0) r82.0<1>:f r80.0<1;1,0>:f r81.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r83.0<1>:ud r82.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r84.0<1>:f r82.0<1;1,0>:f r83.0<1;1,0>:f {A@1}
(W)     add (1|M0) r85.0<1>:f r84.0<0;1,0>:f r84.2<0;1,0>:f {A@1}
(W)     add (1|M0) r85.1<1>:f r84.1<0;1,0>:f r84.3<0;1,0>:f {A@1}
(W)     add (1|M0) r85.2<1>:f r85.0<0;1,0>:f r85.1<0;1,0>:f {A@1}
(W)     mov (1|M0) r[a0.13]<1>:ud r85.2<0;1,0>:ud {A@1}
(W)     add (1|M0) a0.12<1>:uw a0.12<0;1,0>:uw 64:uw {A@1}
(W)     add (1|M0) a0.13<1>:uw a0.13<0;1,0>:uw 4:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.13<0;1,0>:uw 352:uw {A@1}
(W&f0.0) jmpi LPixel
(W)     shl (1|M0) r11.0<1>:ud r1.2<0;1,0>:ud 4:w {A@1}
(W)     mov (1|M0) r11.1<1>:f r11.0<0;1,0>:ud {A@1}
        sync.nop null {A@1}
(W)     math.inv (1|M0) r11.2<1>:f r11.1<0;1,0>:f {$2}
        sync.nop null {$2.dst}
(W)     mul (8|M0) r8.0<1>:f r10.0<1;1,0>:f r11.2<0;1,0>:f {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:f r10.0<1;1,0>:f r11.1<0;1,0>:f {A@1}
(W&~f0.0) sel (8|M0) r8.0<1>:f r8.0<1;1,0>:f 1.0:f {A@1}
(W)     add (8|M0) r8.0<1>:f r8.0<1;1,0>:f 1e-12:f {A@1}
        sync.nop null {A@1}
(W)     math.rsqt (8|M0) r8.0<1>:f r8.0<1;1,0>:f {$2}
        sync.nop null {$2.dst}
(W)     mov (1|M0) r2.0<1>:ud r5.3<0;1,0>:ud {A@1}
(W)     mov (1|M0) r3.0<1>:ud 0:uw {A@1}
(W)     mov (1|M0) r5.2<1>:ud r1.2<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r16 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r48 r3 null:0 a0.1 0x2220D500 {ExBSO,A@1,$1}

// Pass 2, a group a round.
LStep:
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud r5.0<0;1,0>:ud {$0.src}
(W)     add (1|M0) r5.2<1>:d r5.2<0;1,0>:d -1:w {A@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r5.2<0;1,0>:d 0:w {I@1}
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r6.7<0;1,0>:ud 2:uw
        sync.nop null {$0.dst}
(W&f1.0) jmpi LNorm
(W)     mov (16|M0) r64.0<2>:hf r16.0<1;1,0>:f {A@1}
(W)     mov (16|M0) r68.0<2>:hf r18.0<1;1,0>:f
(W)     mov (16|M0) r72.0<2>:hf r20.0<1;1,0>:f
(W)     mov (16|M0) r76.0<2>:hf r22.0<1;1,0>:f
(W)     mov (16|M0) r80.0<2>:hf r24.0<1;1,0>:f
(W)     mov (16|M0) r84.0<2>:hf r26.0<1;1,0>:f
(W)     mov (16|M0) r88.0<2>:hf r28.0<1;1,0>:f
(W)     mov (16|M0) r92.0<2>:hf r30.0<1;1,0>:f
(W&f0.0) send.ugm (1|M0) r16 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$0}
(W)     jmpi LPack
LNorm:
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 64:uw {$1.src}
        sync.nop null {$1.dst}
(W)     mul (16|M0) r80.0<1>:f r48.0<1;1,0>:f r8.0<0;1,0>:f {A@1}
(W)     mul (16|M0) r82.0<1>:f r48.0<1;1,0>:f r8.1<0;1,0>:f
(W)     mul (16|M0) r84.0<1>:f r48.0<1;1,0>:f r8.2<0;1,0>:f
(W)     mul (16|M0) r86.0<1>:f r48.0<1;1,0>:f r8.3<0;1,0>:f
(W)     mul (16|M0) r88.0<1>:f r48.0<1;1,0>:f r8.4<0;1,0>:f
(W)     mul (16|M0) r90.0<1>:f r48.0<1;1,0>:f r8.5<0;1,0>:f
(W)     mul (16|M0) r92.0<1>:f r48.0<1;1,0>:f r8.6<0;1,0>:f
(W)     mul (16|M0) r94.0<1>:f r48.0<1;1,0>:f r8.7<0;1,0>:f
(W)     mul (16|M0) r32.0<1>:f r80.0<1;1,0>:f r16.0<1;1,0>:f {F@7}
(W)     mul (16|M0) r34.0<1>:f r82.0<1;1,0>:f r18.0<1;1,0>:f {F@7}
(W)     mul (16|M0) r36.0<1>:f r84.0<1;1,0>:f r20.0<1;1,0>:f {F@7}
(W)     mul (16|M0) r38.0<1>:f r86.0<1;1,0>:f r22.0<1;1,0>:f {F@7}
(W)     mul (16|M0) r40.0<1>:f r88.0<1;1,0>:f r24.0<1;1,0>:f {F@7}
(W)     mul (16|M0) r42.0<1>:f r90.0<1;1,0>:f r26.0<1;1,0>:f {F@7}
(W)     mul (16|M0) r44.0<1>:f r92.0<1;1,0>:f r28.0<1;1,0>:f {F@7}
(W)     mul (16|M0) r46.0<1>:f r94.0<1;1,0>:f r30.0<1;1,0>:f {F@7}
(W&f0.0) send.ugm (1|M0) r16 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$0}
(W&f0.0) send.ugm (1|M0) r48 r3 null:0 a0.1 0x2220D500 {ExBSO,A@1,$1}
(W)     cmp (1|M0) (eq)f1.0 null<1>:ud r1.3<0;1,0>:ud 2:uw
(W&~f1.0) jmpi LConvert
// v / (1 + exp(-v)), exp as 2^(-v / ln 2)
(W)     mul (16|M0) r80.0<1>:f r32.0<1;1,0>:f -1.442695e+00:f {A@1}
(W)     mul (16|M0) r82.0<1>:f r34.0<1;1,0>:f -1.442695e+00:f
(W)     mul (16|M0) r84.0<1>:f r36.0<1;1,0>:f -1.442695e+00:f
(W)     mul (16|M0) r86.0<1>:f r38.0<1;1,0>:f -1.442695e+00:f
(W)     mul (16|M0) r88.0<1>:f r40.0<1;1,0>:f -1.442695e+00:f
(W)     mul (16|M0) r90.0<1>:f r42.0<1;1,0>:f -1.442695e+00:f
(W)     mul (16|M0) r92.0<1>:f r44.0<1;1,0>:f -1.442695e+00:f
(W)     mul (16|M0) r94.0<1>:f r46.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
(W)     math.exp (16|M0) r80.0<1>:f r80.0<1;1,0>:f {$2}
(W)     math.exp (16|M0) r82.0<1>:f r82.0<1;1,0>:f {$3}
(W)     math.exp (16|M0) r84.0<1>:f r84.0<1;1,0>:f {$4}
(W)     math.exp (16|M0) r86.0<1>:f r86.0<1;1,0>:f {$5}
(W)     math.exp (16|M0) r88.0<1>:f r88.0<1;1,0>:f {$6}
(W)     math.exp (16|M0) r90.0<1>:f r90.0<1;1,0>:f {$7}
(W)     math.exp (16|M0) r92.0<1>:f r92.0<1;1,0>:f {$8}
(W)     math.exp (16|M0) r94.0<1>:f r94.0<1;1,0>:f {$9}
(W)     add (16|M0) r80.0<1>:f r80.0<1;1,0>:f 1.0:f {$2.dst}
(W)     add (16|M0) r82.0<1>:f r82.0<1;1,0>:f 1.0:f {$3.dst}
(W)     add (16|M0) r84.0<1>:f r84.0<1;1,0>:f 1.0:f {$4.dst}
(W)     add (16|M0) r86.0<1>:f r86.0<1;1,0>:f 1.0:f {$5.dst}
(W)     add (16|M0) r88.0<1>:f r88.0<1;1,0>:f 1.0:f {$6.dst}
(W)     add (16|M0) r90.0<1>:f r90.0<1;1,0>:f 1.0:f {$7.dst}
(W)     add (16|M0) r92.0<1>:f r92.0<1;1,0>:f 1.0:f {$8.dst}
(W)     add (16|M0) r94.0<1>:f r94.0<1;1,0>:f 1.0:f {$9.dst}
        sync.nop null {A@1}
(W)     math.inv (16|M0) r80.0<1>:f r80.0<1;1,0>:f {$2}
(W)     math.inv (16|M0) r82.0<1>:f r82.0<1;1,0>:f {$3}
(W)     math.inv (16|M0) r84.0<1>:f r84.0<1;1,0>:f {$4}
(W)     math.inv (16|M0) r86.0<1>:f r86.0<1;1,0>:f {$5}
(W)     math.inv (16|M0) r88.0<1>:f r88.0<1;1,0>:f {$6}
(W)     math.inv (16|M0) r90.0<1>:f r90.0<1;1,0>:f {$7}
(W)     math.inv (16|M0) r92.0<1>:f r92.0<1;1,0>:f {$8}
(W)     math.inv (16|M0) r94.0<1>:f r94.0<1;1,0>:f {$9}
(W)     mul (16|M0) r32.0<1>:f r32.0<1;1,0>:f r80.0<1;1,0>:f {$2.dst}
(W)     mul (16|M0) r34.0<1>:f r34.0<1;1,0>:f r82.0<1;1,0>:f {$3.dst}
(W)     mul (16|M0) r36.0<1>:f r36.0<1;1,0>:f r84.0<1;1,0>:f {$4.dst}
(W)     mul (16|M0) r38.0<1>:f r38.0<1;1,0>:f r86.0<1;1,0>:f {$5.dst}
(W)     mul (16|M0) r40.0<1>:f r40.0<1;1,0>:f r88.0<1;1,0>:f {$6.dst}
(W)     mul (16|M0) r42.0<1>:f r42.0<1;1,0>:f r90.0<1;1,0>:f {$7.dst}
(W)     mul (16|M0) r44.0<1>:f r44.0<1;1,0>:f r92.0<1;1,0>:f {$8.dst}
(W)     mul (16|M0) r46.0<1>:f r46.0<1;1,0>:f r94.0<1;1,0>:f {$9.dst}
LConvert:
(W)     mov (16|M0) r64.0<2>:hf r32.0<1;1,0>:f {A@1}
(W)     mov (16|M0) r68.0<2>:hf r34.0<1;1,0>:f
(W)     mov (16|M0) r72.0<2>:hf r36.0<1;1,0>:f
(W)     mov (16|M0) r76.0<2>:hf r38.0<1;1,0>:f
(W)     mov (16|M0) r80.0<2>:hf r40.0<1;1,0>:f
(W)     mov (16|M0) r84.0<2>:hf r42.0<1;1,0>:f
(W)     mov (16|M0) r88.0<2>:hf r44.0<1;1,0>:f
(W)     mov (16|M0) r92.0<2>:hf r46.0<1;1,0>:f
LPack:
        sync.allrd ($10,$11,$12,$13,$14)
        sync.nop null {A@1}
(W)     cmp (1|M0) (eq)f1.0 null<1>:ud r1.3<0;1,0>:ud 3:uw
(W&f1.0) jmpi LTwice
(W)     and (16|M0) r96.0<1>:uw r64.0<2;1,0>:uw r7.0<0;1,0>:uw
(W)     and (16|M0) r97.0<1>:uw r68.0<2;1,0>:uw r7.2<0;1,0>:uw
(W)     and (16|M0) r98.0<1>:uw r72.0<2;1,0>:uw r7.4<0;1,0>:uw
(W)     and (16|M0) r99.0<1>:uw r76.0<2;1,0>:uw r7.6<0;1,0>:uw
(W)     and (16|M0) r100.0<1>:uw r80.0<2;1,0>:uw r7.8<0;1,0>:uw
(W)     and (16|M0) r101.0<1>:uw r84.0<2;1,0>:uw r7.10<0;1,0>:uw
(W)     and (16|M0) r102.0<1>:uw r88.0<2;1,0>:uw r7.12<0;1,0>:uw
(W)     and (16|M0) r103.0<1>:uw r92.0<2;1,0>:uw r7.14<0;1,0>:uw
(W)     jmpi LStore
// Stored columns 8n + 0..7 come from 4n + 0, 1, 1, 2, 2, 3, 3, 4.
LTwice:
(W)     and (16|M0) r96.0<1>:uw r64.0<2;1,0>:uw r7.0<0;1,0>:uw
(W)     and (16|M0) r97.0<1>:uw r68.0<2;1,0>:uw r7.2<0;1,0>:uw
(W)     and (16|M0) r98.0<1>:uw r68.0<2;1,0>:uw r7.4<0;1,0>:uw
(W)     and (16|M0) r99.0<1>:uw r72.0<2;1,0>:uw r7.6<0;1,0>:uw
(W)     and (16|M0) r100.0<1>:uw r72.0<2;1,0>:uw r7.8<0;1,0>:uw
(W)     and (16|M0) r101.0<1>:uw r76.0<2;1,0>:uw r7.10<0;1,0>:uw
(W)     and (16|M0) r102.0<1>:uw r76.0<2;1,0>:uw r7.12<0;1,0>:uw
(W)     and (16|M0) r103.0<1>:uw r80.0<2;1,0>:uw r7.14<0;1,0>:uw
// All eight columns in one message, or the pairs that exist. Predicates instead of jumps: the thread next door may differ.
LStore:
        sync.nop null {A@1}
(W)     mov (1|M0) r12.0<1>:ud r4.0<0;1,0>:ud
(W)     add (1|M0) r13.0<1>:ud r4.0<0;1,0>:ud 64:uw
(W)     add (1|M0) r14.0<1>:ud r4.0<0;1,0>:ud 128:uw
(W)     add (1|M0) r15.0<1>:ud r4.0<0;1,0>:ud 192:uw
(W)     add (1|M0) r6.0<1>:d r5.6<0;1,0>:d -r5.5<0;1,0>:d
(W)     cmp (1|M0) (ge)f1.0 null<1>:d r6.0<0;1,0>:d 8:w {A@1}
(W)     cmp (1|M0) (ge)f1.1 null<1>:d r6.0<0;1,0>:d 8:w {A@1}
(W&f1.0) send.ugm (1|M0) null r4 r96:8 a0.2 0x2200F504 {ExBSO,A@1,$10}
(W&~f1.1) cmp (1|M0) (le)f1.1 null<1>:d r6.0<0;1,0>:d 0:w {A@1}
(W&~f1.1) send.ugm (1|M0) null r12 r96:2 a0.2 0x2200C704 {ExBSO,A@1,$11}
(W&~f1.1) cmp (1|M0) (le)f1.1 null<1>:d r6.0<0;1,0>:d 2:w {A@1}
(W&~f1.1) send.ugm (1|M0) null r13 r98:2 a0.2 0x2200C704 {ExBSO,A@1,$12}
(W&~f1.1) cmp (1|M0) (le)f1.1 null<1>:d r6.0<0;1,0>:d 4:w {A@1}
(W&~f1.1) send.ugm (1|M0) null r14 r100:2 a0.2 0x2200C704 {ExBSO,A@1,$13}
(W&~f1.1) cmp (1|M0) (le)f1.1 null<1>:d r6.0<0;1,0>:d 6:w {A@1}
(W&~f1.1) send.ugm (1|M0) null r15 r102:2 a0.2 0x2200C704 {ExBSO,A@1,$14}
        sync.allrd ($10,$11,$12,$13,$14)
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r5.1<0;1,0>:ud
(W&f0.0) jmpi LStep
        sync.allrd null
(W)     mov (8|M0) r112.0<1>:ud r0.0<1;1,0>:ud {A@1}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1}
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
