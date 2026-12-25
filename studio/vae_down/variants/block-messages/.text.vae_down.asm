// Half the size, for the VAE encoder; both sides FP32, [row][group][column][16] with a border of one.
// step 0, the AvgDown3D shortcut of one frame: the mean of 2x2 pixels. temporal 1: of the same channel. temporal 2: output
//   channel 2c + 1 has the mean of channel c, the even ones are zero (the frame that is missing).
// step 1: y += x at the odd rows and columns, which is what the strided convolution keeps of the ordinary one.
// Args: x, y, stride_in, plane_in, stride_out, plane_out, temporal, step. Grid (ceil(width / 8), height, groups) of y.
// A thread: 8 columns of one row of one group. It writes whole tiles, as vae_conv does. Jumps depend on temporal and step only.
//
// r10..r41 row 2Y (step 0 only), r42..r73 row 2Y + 1: pixel i in two registers from r10 + 2i and r42 + 2i.
// r80..r95 the result, pixel p in r80 + 2p and r81 + 2p; r96..r111 with temporal 2, or the old y.
// r4.0 r4.1 group of x, r5 r6 r7 r8 addresses of x, r9 of y. $1 $2 row 2Y, $3 $4 row 2Y + 1, $5 y.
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
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.1<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (eq)f0.1 null<1>:ud r2.0<0;1,0>:ud 2:uw
// r4.0 the group of x: half of y's for temporal 2; r4.1 which half of its channels
(W)     and (1|M0) r4.1<1>:ud r0.7<0;1,0>:ud 1:uw
(W)     mov (1|M0) r4.0<1>:ud r0.7<0;1,0>:ud
(W&f0.1) shr (1|M0) r4.0<1>:ud r0.7<0;1,0>:ud 1:w {I@1}
// x: row 2Y + 1 of memory, column 16 * tile + 1; 64 bytes a pixel
(W)     shl (1|M0) r4.2<1>:ud r0.6<0;1,0>:ud 1:w
(W)     add (1|M0) r4.2<1>:ud r4.2<0;1,0>:ud 1:uw {I@1}
(W)     mul (1|M0) r4.2<1>:ud r4.2<0;1,0>:ud r1.8<0;1,0>:uw {I@1}
(W)     mul (1|M0) r4.3<1>:ud r4.0<0;1,0>:ud r1.10<0;1,0>:uw {I@4}
(W)     shl (1|M0) r4.4<1>:ud r0.1<0;1,0>:ud 4:w
(W)     add (1|M0) r4.2<1>:ud r4.2<0;1,0>:ud r4.3<0;1,0>:ud {A@1}
(W)     add (1|M0) r4.2<1>:ud r4.2<0;1,0>:ud r4.4<0;1,0>:ud {A@1}
(W)     shl (1|M0) r4.2<1>:ud r4.2<0;1,0>:ud 6:w {A@1}
(W)     add (1|M0) r4.2<1>:ud r4.2<0;1,0>:ud 64:uw {A@1}
(W)     add (1|M0) r5.0<1>:ud r4.2<0;1,0>:ud r2.2<0;1,0>:ud {A@1}
(W)     add (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud 512:uw {A@1}
(W)     shl (1|M0) r4.5<1>:ud r1.4<0;1,0>:ud 6:w
(W)     add (1|M0) r7.0<1>:ud r5.0<0;1,0>:ud r4.5<0;1,0>:ud {A@1}
(W)     add (1|M0) r8.0<1>:ud r7.0<0;1,0>:ud 512:uw {A@1}
// y: row Y + 1 of memory, column 8 * tile + 1
(W)     add (1|M0) r4.6<1>:ud r0.6<0;1,0>:ud 1:uw
(W)     mul (1|M0) r4.6<1>:ud r4.6<0;1,0>:ud r1.12<0;1,0>:uw {A@1}
(W)     mul (1|M0) r4.7<1>:ud r0.7<0;1,0>:ud r1.14<0;1,0>:uw
(W)     add (1|M0) r4.6<1>:ud r4.6<0;1,0>:ud r4.7<0;1,0>:ud {A@1}
(W)     shl (1|M0) r4.7<1>:ud r0.1<0;1,0>:ud 3:w {A@1}
(W)     add (1|M0) r4.6<1>:ud r4.6<0;1,0>:ud r4.7<0;1,0>:ud {A@1}
(W)     shl (1|M0) r4.6<1>:ud r4.6<0;1,0>:ud 6:w {A@1}
(W)     add (1|M0) r4.6<1>:ud r4.6<0;1,0>:ud 64:uw {A@1}
(W)     add (1|M0) r9.0<1>:ud r4.6<0;1,0>:ud r2.3<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r42 r7 null:0 a0.0 0x2300F700 {ExBSO,A@1,$3}
(W)     send.ugm (1|M0) r58 r8 null:0 a0.0 0x2300F700 {ExBSO,A@1,$4}
(W&f0.0) jmpi LOdd

// step 0
(W)     send.ugm (1|M0) r10 r5 null:0 a0.0 0x2300F700 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) r26 r6 null:0 a0.0 0x2300F700 {ExBSO,A@1,$2}
        sync.nop null {$1.dst}
        sync.nop null {$3.dst}
(W)     add (16|M0) r10.0<1>:f r10.0<1;1,0>:f r12.0<1;1,0>:f
(W)     add (16|M0) r42.0<1>:f r42.0<1;1,0>:f r44.0<1;1,0>:f
(W)     add (16|M0) r14.0<1>:f r14.0<1;1,0>:f r16.0<1;1,0>:f
(W)     add (16|M0) r46.0<1>:f r46.0<1;1,0>:f r48.0<1;1,0>:f
(W)     add (16|M0) r18.0<1>:f r18.0<1;1,0>:f r20.0<1;1,0>:f
(W)     add (16|M0) r50.0<1>:f r50.0<1;1,0>:f r52.0<1;1,0>:f
(W)     add (16|M0) r22.0<1>:f r22.0<1;1,0>:f r24.0<1;1,0>:f
(W)     add (16|M0) r54.0<1>:f r54.0<1;1,0>:f r56.0<1;1,0>:f
        sync.nop null {$2.dst}
        sync.nop null {$4.dst}
(W)     add (16|M0) r26.0<1>:f r26.0<1;1,0>:f r28.0<1;1,0>:f
(W)     add (16|M0) r58.0<1>:f r58.0<1;1,0>:f r60.0<1;1,0>:f
(W)     add (16|M0) r30.0<1>:f r30.0<1;1,0>:f r32.0<1;1,0>:f
(W)     add (16|M0) r62.0<1>:f r62.0<1;1,0>:f r64.0<1;1,0>:f
(W)     add (16|M0) r34.0<1>:f r34.0<1;1,0>:f r36.0<1;1,0>:f
(W)     add (16|M0) r66.0<1>:f r66.0<1;1,0>:f r68.0<1;1,0>:f
(W)     add (16|M0) r38.0<1>:f r38.0<1;1,0>:f r40.0<1;1,0>:f
(W)     add (16|M0) r70.0<1>:f r70.0<1;1,0>:f r72.0<1;1,0>:f
        sync.nop null {F@1}
(W)     add (16|M0) r80.0<1>:f r10.0<1;1,0>:f r42.0<1;1,0>:f
(W)     add (16|M0) r82.0<1>:f r14.0<1;1,0>:f r46.0<1;1,0>:f
(W)     add (16|M0) r84.0<1>:f r18.0<1;1,0>:f r50.0<1;1,0>:f
(W)     add (16|M0) r86.0<1>:f r22.0<1;1,0>:f r54.0<1;1,0>:f
(W)     add (16|M0) r88.0<1>:f r26.0<1;1,0>:f r58.0<1;1,0>:f
(W)     add (16|M0) r90.0<1>:f r30.0<1;1,0>:f r62.0<1;1,0>:f
(W)     add (16|M0) r92.0<1>:f r34.0<1;1,0>:f r66.0<1;1,0>:f
(W)     add (16|M0) r94.0<1>:f r38.0<1;1,0>:f r70.0<1;1,0>:f
        sync.nop null {F@1}
(W)     mul (16|M0) r80.0<1>:f r80.0<1;1,0>:f 0.25:f
(W)     mul (16|M0) r82.0<1>:f r82.0<1;1,0>:f 0.25:f
(W)     mul (16|M0) r84.0<1>:f r84.0<1;1,0>:f 0.25:f
(W)     mul (16|M0) r86.0<1>:f r86.0<1;1,0>:f 0.25:f
(W)     mul (16|M0) r88.0<1>:f r88.0<1;1,0>:f 0.25:f
(W)     mul (16|M0) r90.0<1>:f r90.0<1;1,0>:f 0.25:f
(W)     mul (16|M0) r92.0<1>:f r92.0<1;1,0>:f 0.25:f
(W)     mul (16|M0) r94.0<1>:f r94.0<1;1,0>:f 0.25:f
        sync.nop null {F@1}
(W&~f0.1) jmpi LStore

// temporal 2: channels 8h .. 8h + 7 of x (register r80 + 2p + h) to the odd lanes
(W)     shl (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 2560:uw {A@1}
(W)     mov (1|M0) a0.8<1>:uw r4.2<0;1,0>:uw {A@1}
(W)     mov (16|M0) r96.0<1>:ud 0x0:ud
(W)     mov (16|M0) r98.0<1>:ud 0x0:ud
(W)     mov (16|M0) r100.0<1>:ud 0x0:ud
(W)     mov (16|M0) r102.0<1>:ud 0x0:ud
(W)     mov (16|M0) r104.0<1>:ud 0x0:ud
(W)     mov (16|M0) r106.0<1>:ud 0x0:ud
(W)     mov (16|M0) r108.0<1>:ud 0x0:ud
(W)     mov (16|M0) r110.0<1>:ud 0x0:ud
        sync.nop null {A@1}
(W)     mov (4|M0) r96.1<2>:ud r[a0.8]<1;1,0>:ud
(W)     mov (4|M0) r97.1<2>:ud r[a0.8,16]<1;1,0>:ud
(W)     mov (4|M0) r98.1<2>:ud r[a0.8,64]<1;1,0>:ud
(W)     mov (4|M0) r99.1<2>:ud r[a0.8,80]<1;1,0>:ud
(W)     mov (4|M0) r100.1<2>:ud r[a0.8,128]<1;1,0>:ud
(W)     mov (4|M0) r101.1<2>:ud r[a0.8,144]<1;1,0>:ud
(W)     mov (4|M0) r102.1<2>:ud r[a0.8,192]<1;1,0>:ud
(W)     mov (4|M0) r103.1<2>:ud r[a0.8,208]<1;1,0>:ud
(W)     mov (4|M0) r104.1<2>:ud r[a0.8,256]<1;1,0>:ud
(W)     mov (4|M0) r105.1<2>:ud r[a0.8,272]<1;1,0>:ud
(W)     mov (4|M0) r106.1<2>:ud r[a0.8,320]<1;1,0>:ud
(W)     mov (4|M0) r107.1<2>:ud r[a0.8,336]<1;1,0>:ud
(W)     mov (4|M0) r108.1<2>:ud r[a0.8,384]<1;1,0>:ud
(W)     mov (4|M0) r109.1<2>:ud r[a0.8,400]<1;1,0>:ud
(W)     mov (4|M0) r110.1<2>:ud r[a0.8,448]<1;1,0>:ud
(W)     mov (4|M0) r111.1<2>:ud r[a0.8,464]<1;1,0>:ud
(W)     send.ugm (1|M0) null r9 r96:16 a0.1 0x2200F704 {ExBSO,A@1,$5}
        sync.nop null {$5.src}
(W)     jmpi LEnd

// step 1: pixels 1, 3, .. 15 of row 2Y + 1
LOdd:
(W)     send.ugm (1|M0) r96 r9 null:0 a0.1 0x2300F700 {ExBSO,A@1,$5}
        sync.nop null {$5.dst}
        sync.nop null {$3.dst}
(W)     add (16|M0) r80.0<1>:f r96.0<1;1,0>:f r44.0<1;1,0>:f
(W)     add (16|M0) r82.0<1>:f r98.0<1;1,0>:f r48.0<1;1,0>:f
(W)     add (16|M0) r84.0<1>:f r100.0<1;1,0>:f r52.0<1;1,0>:f
(W)     add (16|M0) r86.0<1>:f r102.0<1;1,0>:f r56.0<1;1,0>:f
        sync.nop null {$4.dst}
(W)     add (16|M0) r88.0<1>:f r104.0<1;1,0>:f r60.0<1;1,0>:f
(W)     add (16|M0) r90.0<1>:f r106.0<1;1,0>:f r64.0<1;1,0>:f
(W)     add (16|M0) r92.0<1>:f r108.0<1;1,0>:f r68.0<1;1,0>:f
(W)     add (16|M0) r94.0<1>:f r110.0<1;1,0>:f r72.0<1;1,0>:f
LStore:
(W)     send.ugm (1|M0) null r9 r80:16 a0.1 0x2200F704 {ExBSO,A@1,$5}
        sync.nop null {$5.src}
LEnd:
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
