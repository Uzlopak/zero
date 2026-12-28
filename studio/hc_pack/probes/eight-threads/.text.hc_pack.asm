// Probe: 8 threads a token and stream, each taking two pieces of 128 adjacent channels, one after the other, so half as many
// threads and half the barrier. Combine only: a plain call gives wrong results. Lane k reads and writes 32 bytes at 32-byte
// pitch. The first piece uses x r48-r63 and block r64-r79, the second x r80-r95 and block r96-r111. The pieces' sums go to
// SLM entries 2t and 2t+1 of thread t, so threads 0 and 1 add them in the shipped order.
L0:
(W)     mov (8|M0) r31.0<1>:ud 0x0:ud
(W)     and (1|M0) r31.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r31.2<1>:ud r31.2<0;1,0>:ud 0x0:ud {A@1}
(W)     send.dc0 (8|M0) r2 r31 null:0 0x0 0x022843FD {A@1,$0}
(W)     mov (8|M0) r127.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (8|M0) r1.0<1>:uw 0x76543210:v
(W)     shl (1|M0) r4.0<1>:ud r0.8<0;1,0>:ub 10:w
(W)     mov (2|M0) a0.0<1>:ud r2.6<1;1,0>:ud {$0.dst}
(W)     mov (4|M0) a0.2<1>:ud r3.0<1;1,0>:ud
(W)     shl (8|M0) r5.0<1>:ud r1.0<1;1,0>:uw 5:w {A@1}
(W)     shl (1|M0) r4.2<1>:ud r0.1<0;1,0>:ud 13:w
(W)     add (8|M0) r6.0<1>:ud r5.0<1;1,0>:ud r4.0<0;1,0>:ud {A@1}
(W)     add (8|M0) r18.0<1>:ud r6.0<1;1,0>:ud r4.2<0;1,0>:ud {A@1}
(W)     add (8|M0) r19.0<1>:ud r18.0<1;1,0>:ud 256:uw {I@1}
(W)     add (8|M0) r20.0<1>:ud r18.0<1;1,0>:ud 512:uw {I@2}
(W)     add (8|M0) r21.0<1>:ud r19.0<1;1,0>:ud 512:uw {I@2}
(W)     send.ugm (8|M0) r48 r18 null:0 a0.0 0x22804500 {ExBSO,A@1,$2}
(W)     send.ugm (8|M0) r56 r19 null:0 a0.0 0x22804500 {ExBSO,A@1,$3}
(W)     send.ugm (8|M0) r80 r20 null:0 a0.0 0x22804500 {ExBSO,A@1,$7}
(W)     send.ugm (8|M0) r88 r21 null:0 a0.0 0x22804500 {ExBSO,A@1,$8}
(W)     shr (1|M0) r14.0<1>:ud r0.1<0;1,0>:ud 2:w
(W)     and (1|M0) r14.1<1>:ud r0.1<0;1,0>:ud 3:uw
(W)     shl (1|M0) r14.2<1>:ud r14.0<0;1,0>:ud 13:w {I@2}
(W)     mul (1|M0) r14.3<1>:ud r14.0<0;1,0>:ud 260:uw {I@1}
(W)     add (1|M0) r15.0<1>:ud r14.3<0;1,0>:ud r14.1<0;1,0>:ud {I@1}
(W)     shl (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 2:w {I@1}
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 1024:uw {I@1}
(W)     send.ugm (1|M0) r9 r15 null:0 a0.5 0x22100500 {ExBSO,A@1,$4}
(W)     add (8|M0) r16.0<1>:ud r6.0<1;1,0>:ud r14.2<0;1,0>:ud {A@1}
(W)     add (8|M0) r17.0<1>:ud r16.0<1;1,0>:ud 256:uw {I@1}
(W)     add (8|M0) r22.0<1>:ud r16.0<1;1,0>:ud 512:uw {I@2}
(W)     add (8|M0) r23.0<1>:ud r17.0<1;1,0>:ud 512:uw {I@2}
(W)     send.ugm (8|M0) r64 r16 null:0 a0.4 0x22804500 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) r72 r17 null:0 a0.4 0x22804500 {ExBSO,A@1,$6}
(W)     send.ugm (8|M0) r96 r22 null:0 a0.4 0x22804500 {ExBSO,A@1,$9}
(W)     send.ugm (8|M0) r104 r23 null:0 a0.4 0x22804500 {ExBSO,A@1,$10}
        sync.nop null {$4.dst}
// The denominator is at least one, so it cannot be subnormal.
(W)     mul (1|M0) r11.0<1>:f r9.0<0;1,0>:f -1.442695e+00:f
(W)     rndz (1|M0) r11.0<1>:f r11.0<0;1,0>:f {F@1}
(W)     mov (1|M0) r11.1<1>:f 0xBF317200:f
(W)     mov (1|M0) r11.2<1>:f 0xB5BFBE8E:f
(W)     mad (1|M0) r11.3<1>:f -r9.0<0;0>:f r11.1<0;0>:f r11.0<0>:f {F@1}
(W)     mad (1|M0) r11.3<1>:f r11.3<0;0>:f r11.2<0;0>:f r11.0<0>:f {F@1}
(W)     mul (1|M0) r11.3<1>:f r11.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     math.exp (1|M0) r12.0<1>:f r11.0<0;1,0>:f {@1,$12}
(W)     math.exp (1|M0) r7.0<1>:f r11.3<0;1,0>:f {@1,$13}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r9.0<0;1,0>:f 105.0:f
(W)     cmp (1|M0) (lt)f0.1 null<1>:f r9.0<0;1,0>:f -105.0:f
        sync.nop null {$12.dst}
        sync.nop null {$13.dst}
(W)     mul (1|M0) r11.3<1>:f r12.0<0;1,0>:f r7.0<0;1,0>:f
(W)     add (1|M0) r11.3<1>:f r11.3<0;1,0>:f 1.0:f {F@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r11.3<0;1,0>:ud 0x64000000:ud {A@1}
(W)     mov (1|M0) r11.4<1>:f 1.0:f
(W&f1.0) mov (1|M0) r11.4<1>:f 0x2F800000:f {A@1}
(W)     mul (1|M0) r11.3<1>:f r11.3<0;1,0>:f r11.4<0;1,0>:f {F@1}
(W)     math.inv (1|M0) r12.0<1>:f r11.3<0;1,0>:f {@1,$14}
(W)     mul (1|M0) r11.0<1>:f r12.0<0;1,0>:f 2.0:f {$14.dst}
(W)     mul (1|M0) r11.0<1>:f r11.0<0;1,0>:f r11.4<0;1,0>:f {F@1}
(W&f0.0) mov (1|M0) r11.0<1>:f 2.0:f {F@1}
(W&f0.1) mov (1|M0) r11.0<1>:f 0.0:f {F@1}
        sync.nop null {A@1}
// The gate again in other registers: a mad's three registers must not share a parity or a bank pair.
(W)     mov (1|M0) r8.0<1>:f r11.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r9.0<1>:f r11.0<0;1,0>:f
(W)     mov (1|M0) r10.0<1>:f r11.0<0;1,0>:f
// The first piece.
        sync.nop null {$2.dst}
        sync.nop null {$3.dst}
        sync.nop null {$5.dst}
        sync.nop null {$6.dst}
(W)     mad (8|M0) r48.0<1>:f r48.0<1;0>:f r64.0<1;0>:f r11.0<0>:f {A@1}
(W)     mad (8|M0) r49.0<1>:f r49.0<1;0>:f r65.0<1;0>:f r8.0<0>:f
(W)     mad (8|M0) r50.0<1>:f r50.0<1;0>:f r66.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r51.0<1>:f r51.0<1;0>:f r67.0<1;0>:f r8.0<0>:f
(W)     mad (8|M0) r52.0<1>:f r52.0<1;0>:f r68.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r53.0<1>:f r53.0<1;0>:f r69.0<1;0>:f r8.0<0>:f
(W)     mad (8|M0) r54.0<1>:f r54.0<1;0>:f r70.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r55.0<1>:f r55.0<1;0>:f r71.0<1;0>:f r8.0<0>:f
(W)     mad (8|M0) r56.0<1>:f r56.0<1;0>:f r72.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r57.0<1>:f r57.0<1;0>:f r73.0<1;0>:f r10.0<0>:f
(W)     mad (8|M0) r58.0<1>:f r58.0<1;0>:f r74.0<1;0>:f r9.0<0>:f
(W)     mad (8|M0) r59.0<1>:f r59.0<1;0>:f r75.0<1;0>:f r8.0<0>:f
(W)     mad (8|M0) r60.0<1>:f r60.0<1;0>:f r76.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r61.0<1>:f r61.0<1;0>:f r77.0<1;0>:f r8.0<0>:f
(W)     mad (8|M0) r62.0<1>:f r62.0<1;0>:f r78.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r63.0<1>:f r63.0<1;0>:f r79.0<1;0>:f r8.0<0>:f
(W)     send.ugm (8|M0) null r18 r48:8 a0.0 0x22004504 {ExBSO,A@1,$0}
(W)     send.ugm (8|M0) null r19 r56:8 a0.0 0x22004504 {ExBSO,A@1,$1}
(W)     mul (8|M0) acc0.0<1>:f r51.0<1;1,0>:f r51.0<1;1,0>:f {A@1}
(W)     mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r55.0<1;1,0>:f
(W)     mul (8|M0) acc2.0<1>:f r59.0<1;1,0>:f r59.0<1;1,0>:f
(W)     mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r63.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r50.0<1>:f {F@4}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r54.0<1;0>:f r54.0<1>:f {F@4}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r58.0<1>:f {F@4}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r62.0<1>:f {F@4}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r49.0<1;0>:f r49.0<1>:f {F@4}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r53.0<1;0>:f r53.0<1>:f {F@4}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r57.0<1;0>:f r57.0<1>:f {F@4}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r61.0<1>:f {F@4}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r48.0<1>:f {F@4}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r52.0<1;0>:f r52.0<1>:f {F@4}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r56.0<1>:f {F@4}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r60.0<1>:f {F@4}
(W)     mov (8|M0) r24.0<1>:f acc0.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r25.0<1>:f acc2.0<1;1,0>:f
(W)     mov (8|M0) r26.0<1>:f acc1.0<1;1,0>:f
(W)     mov (8|M0) r27.0<1>:f acc3.0<1;1,0>:f
(W)     mov (8|M0) r28.0<1>:ud r24.0<8;4,2>:ud {A@1}
(W)     mov (8|M0) r30.0<1>:ud r26.0<8;4,2>:ud
(W)     mov (8|M0) r29.0<1>:ud r24.1<8;4,2>:ud
(W)     mov (8|M0) r31.0<1>:ud r26.1<8;4,2>:ud
(W)     add (8|M0) r32.0<1>:f r28.0<1;1,0>:f r30.0<1;1,0>:f {A@1}
(W)     add (8|M0) r32.0<1>:f r32.0<1;1,0>:f r29.0<1;1,0>:f {F@1}
(W)     add (8|M0) r32.0<1>:f r32.0<1;1,0>:f r31.0<1;1,0>:f {F@1}
(W)     mov (4|M0) r36.0<1>:ud r32.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r32.0<1>:f r32.0<1;1,0>:f r36.0<1;1,0>:f {A@1}
(W)     mov (2|M0) r36.0<1>:ud r32.2<1;1,0>:ud {A@1}
(W)     add (2|M0) r32.0<1>:f r32.0<1;1,0>:f r36.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r36.0<1>:ud r32.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r34.0<1>:f r32.0<0;1,0>:f r36.0<0;1,0>:f {A@1}
// The second piece.
        sync.nop null {$7.dst}
        sync.nop null {$8.dst}
        sync.nop null {$9.dst}
        sync.nop null {$10.dst}
(W)     mad (8|M0) r80.0<1>:f r80.0<1;0>:f r96.0<1;0>:f r11.0<0>:f {A@1}
(W)     mad (8|M0) r81.0<1>:f r81.0<1;0>:f r97.0<1;0>:f r8.0<0>:f
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r98.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r99.0<1;0>:f r8.0<0>:f
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r100.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r101.0<1;0>:f r8.0<0>:f
(W)     mad (8|M0) r86.0<1>:f r86.0<1;0>:f r102.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r103.0<1;0>:f r8.0<0>:f
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r104.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r89.0<1>:f r89.0<1;0>:f r105.0<1;0>:f r10.0<0>:f
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r106.0<1;0>:f r9.0<0>:f
(W)     mad (8|M0) r91.0<1>:f r91.0<1;0>:f r107.0<1;0>:f r8.0<0>:f
(W)     mad (8|M0) r92.0<1>:f r92.0<1;0>:f r108.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r109.0<1;0>:f r8.0<0>:f
(W)     mad (8|M0) r94.0<1>:f r94.0<1;0>:f r110.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r95.0<1>:f r95.0<1;0>:f r111.0<1;0>:f r8.0<0>:f
(W)     send.ugm (8|M0) null r20 r80:8 a0.0 0x22004504 {ExBSO,A@1,$11}
(W)     send.ugm (8|M0) null r21 r88:8 a0.0 0x22004504 {ExBSO,A@1,$15}
(W)     mul (8|M0) acc0.0<1>:f r83.0<1;1,0>:f r83.0<1;1,0>:f {A@1}
(W)     mul (8|M0) acc1.0<1>:f r87.0<1;1,0>:f r87.0<1;1,0>:f
(W)     mul (8|M0) acc2.0<1>:f r91.0<1;1,0>:f r91.0<1;1,0>:f
(W)     mul (8|M0) acc3.0<1>:f r95.0<1;1,0>:f r95.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r82.0<1>:f {F@4}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r86.0<1>:f {F@4}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r90.0<1;0>:f r90.0<1>:f {F@4}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r94.0<1;0>:f r94.0<1>:f {F@4}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r81.0<1>:f {F@4}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r85.0<1>:f {F@4}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r89.0<1;0>:f r89.0<1>:f {F@4}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r93.0<1;0>:f r93.0<1>:f {F@4}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r80.0<1>:f {F@4}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r84.0<1>:f {F@4}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r88.0<1;0>:f r88.0<1>:f {F@4}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r92.0<1;0>:f r92.0<1>:f {F@4}
(W)     mov (8|M0) r24.0<1>:f acc0.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r25.0<1>:f acc2.0<1;1,0>:f
(W)     mov (8|M0) r26.0<1>:f acc1.0<1;1,0>:f
(W)     mov (8|M0) r27.0<1>:f acc3.0<1;1,0>:f
(W)     mov (8|M0) r28.0<1>:ud r24.0<8;4,2>:ud {A@1}
(W)     mov (8|M0) r30.0<1>:ud r26.0<8;4,2>:ud
(W)     mov (8|M0) r29.0<1>:ud r24.1<8;4,2>:ud
(W)     mov (8|M0) r31.0<1>:ud r26.1<8;4,2>:ud
(W)     add (8|M0) r32.0<1>:f r28.0<1;1,0>:f r30.0<1;1,0>:f {A@1}
(W)     add (8|M0) r32.0<1>:f r32.0<1;1,0>:f r29.0<1;1,0>:f {F@1}
(W)     add (8|M0) r32.0<1>:f r32.0<1;1,0>:f r31.0<1;1,0>:f {F@1}
(W)     mov (4|M0) r36.0<1>:ud r32.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r32.0<1>:f r32.0<1;1,0>:f r36.0<1;1,0>:f {A@1}
(W)     mov (2|M0) r36.0<1>:ud r32.2<1;1,0>:ud {A@1}
(W)     add (2|M0) r32.0<1>:f r32.0<1;1,0>:f r36.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r36.0<1>:ud r32.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r35.0<1>:f r32.0<0;1,0>:f r36.0<0;1,0>:f {A@1}
// r4.0 is the thread number times 1024, so r10 is its first SLM byte: eight bytes a thread.
(W)     shr (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 7:w {A@1}
(W)     add (1|M0) r13.0<1>:ud r10.0<0;1,0>:ud 4:uw {I@1}
(W)     shl (1|M0) r11.0<1>:ud r0.1<0;1,0>:ud 2:w
(W)     mov (1|M0) r12.0<1>:ud 0:ud
(W)     send.slm (1|M0) null r10 r34:1 0x0 0x02000504 {A@1,$2}
(W)     send.slm (1|M0) null r13 r35:1 0x0 0x02000504 {A@1,$3}
(W)     mov (8|M0) r112.0<1>:ud r127.0<1;1,0>:ud
        sync.allrd null
(W)     send.slm (1|M0) r123 r112 null:0 0x0 0x0210001F {A@1,$4}
(W)     mov (1|M0) r122.2<1>:ud 0:ud
(W)     mov (2|M0) r122.10<1>:ub r112.11<0;1,0>:ub {A@1}
(W)     mov (8|M0) null<1>:ud r123.0<1;1,0>:ud {$4.dst}
(W)     send.gtwy (1|M0) null r122 null:0 0x0 0x02000004 {A@2,$12}
(W)     sync.bar null
// Threads 0 and 1 run fused and must jump alike, so both go on.
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r4.0<0;1,0>:ud 2048:uw
(W&f0.0) jmpi Lend
// Subgroups 0 and 1 sum the 16 part totals in decode order and store the same value.
(W)     send.slm (1|M0) r32 r12 null:0 0x0 0x0220D500 {$0}
(W)     add (1|M0) r20.0<1>:f r32.0<0;1,0>:f 0.0:f {$0.dst}
(W)     add (1|M0) r20.0<1>:f r32.1<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r32.2<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r32.3<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r32.4<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r32.5<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r32.6<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r32.7<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r33.0<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r33.1<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r33.2<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r33.3<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r33.4<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r33.5<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r33.6<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     add (1|M0) r20.0<1>:f r33.7<0;1,0>:f r20.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r20.0<1>:f r20.0<0;1,0>:f 0x3A000000:f {F@1}
(W)     add (1|M0) r20.0<1>:f r20.0<0;1,0>:f r2.4<0;1,0>:f {F@1}
(W)     math.rsqt (1|M0) r21.0<1>:f r20.0<0;1,0>:f {@1,$1}
        sync.nop null {$1.dst}
(W)     send.ugm (1|M0) null r11 r21:1 a0.3 0x22000504 {ExBSO,A@1,$2}
        sync.allrd null
Lend:
(W)     send.gtwy (1|M0) null r112 null:0 0x0 0x02000010 {EOT,A@1}
