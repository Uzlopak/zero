// One group per token. Keep the eight-route sum in r83:r98 for all four streams.
// Logical and native SIMD8 coincide. Lane l owns channels 16*l..16*l+15
// of a 128-channel part. r6 holds those lane origins in bytes.
// Registers by bank: the expert rows arrive in r32:r79, so the sum starts at an odd register (never in one bank pair with a
// row) and slots 0, 2, 3, 5, 6 take their route weight from a copy in r80, slots 1, 4, 7 from r107.
L0:
(W)     mov (8|M0) r31.0<1>:ud 0x0:ud
(W)     and (1|M0) r31.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r31.2<1>:ud r31.2<0;1,0>:ud 0x0:ud {A@1}
(W)     send.dc0 (8|M0) r2 r31 null:0 0x0 0x024844FD {A@1,$0}
(W)     mov (8|M0) r127.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (8|M0) r1.0<1>:uw 0x76543210:v
(W)     mov (4|M0) a0.0<1>:ud r3.4<1;1,0>:ud {$0.dst}
(W)     mov (4|M0) a0.4<1>:ud r4.0<1;1,0>:ud
// Borrow the low surface register for routes until the eight weights arrive.
(W)     mov (1|M0) a0.5<1>:ud r4.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) r23.0<1>:ud r4.1<0;1,0>:ud
(W)     mov (1|M0) r2.4<1>:f r3.2<0;1,0>:f
(W)     shl (1|M0) r4.0<1>:ud r0.8<0;1,0>:ub 9:w
(W)     shl (8|M0) r5.0<1>:ud r1.0<1;1,0>:uw 6:w {A@1}
(W)     add (8|M0) r6.0<1>:ud r5.0<1;1,0>:ud r4.0<0;1,0>:ud {A@1}
(W)     shl (1|M0) r15.0<1>:ud r0.1<0;1,0>:ud 6:w
(W)     add (1|M0) r20.0<1>:ud r15.0<0;1,0>:ud 32:uw {I@1}
(W)     send.ugm (1|M0) r10 r15 null:0 a0.6 0x22100500 {ExBSO,A@1,$4}
(W)     send.ugm (1|M0) r107 r20 null:0 a0.5 0x2210C500 {ExBSO,A@1,$7}
(W)     shl (1|M0) r14.2<1>:ud r0.1<0;1,0>:ud 13:w
(W)     add (8|M0) r16.0<1>:ud r6.0<1;1,0>:ud r14.2<0;1,0>:ud {A@1}
(W)     add (8|M0) r17.0<1>:ud r16.0<1;1,0>:ud 32:uw {I@1}
(W)     send.ugm (8|M0) r83 r16 null:0 a0.4 0x22804500 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) r91 r17 null:0 a0.4 0x22804500 {ExBSO,A@1,$6}
(W)     shl (1|M0) r14.0<1>:ud r0.1<0;1,0>:ud 16:w
(W)     add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud r14.0<0;1,0>:ud {I@1}
(W)     add (8|M0) r24.0<1>:ud r7.0<1;1,0>:ud 0:ud {A@1}
(W)     send.ugm (8|M0) r32 r24 null:0 a0.7 0x22804500 {ExBSO,A@1,$0}
(W)     add (8|M0) r25.0<1>:ud r7.0<1;1,0>:ud 32:ud {A@1}
(W)     send.ugm (8|M0) r40 r25 null:0 a0.7 0x22804500 {ExBSO,A@1,$1}
(W)     add (8|M0) r26.0<1>:ud r7.0<1;1,0>:ud 8192:ud {A@1}
(W)     send.ugm (8|M0) r48 r26 null:0 a0.7 0x22804500 {ExBSO,A@1,$2}
(W)     add (8|M0) r27.0<1>:ud r7.0<1;1,0>:ud 8224:ud {A@1}
(W)     send.ugm (8|M0) r56 r27 null:0 a0.7 0x22804500 {ExBSO,A@1,$3}
        sync.nop null {$4.dst}
// The denominator is at least one, so it cannot be subnormal.
(W)     mul (1|M0) r9.0<1>:f r10.0<0;1,0>:f -1.442695e+00:f
(W)     rndz (1|M0) r9.0<1>:f r9.0<0;1,0>:f {F@1}
(W)     mov (1|M0) r9.1<1>:f 0xBF317200:f
(W)     mov (1|M0) r9.2<1>:f 0xB5BFBE8E:f
(W)     mad (1|M0) r9.3<1>:f -r10.0<0;0>:f r9.1<0;0>:f r9.0<0>:f {F@1}
(W)     mad (1|M0) r9.3<1>:f r9.3<0;0>:f r9.2<0;0>:f r9.0<0>:f {F@1}
(W)     mul (1|M0) r9.3<1>:f r9.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     math.exp (1|M0) r12.0<1>:f r9.0<0;1,0>:f {@1,$12}
(W)     math.exp (1|M0) r8.0<1>:f r9.3<0;1,0>:f {@1,$13}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r10.0<0;1,0>:f 105.0:f
(W)     cmp (1|M0) (lt)f0.1 null<1>:f r10.0<0;1,0>:f -105.0:f
        sync.nop null {$12.dst}
        sync.nop null {$13.dst}
(W)     mul (1|M0) r9.3<1>:f r12.0<0;1,0>:f r8.0<0;1,0>:f
(W)     add (1|M0) r9.3<1>:f r9.3<0;1,0>:f 1.0:f {F@1}
(W&f0.0) mov (1|M0) r9.3<1>:f 1.0:f {F@1}
(W&f0.1) mov (1|M0) r9.3<1>:f inf:f {F@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r9.3<0;1,0>:ud 0x64000000:ud {A@1}
(W)     mov (1|M0) r9.4<1>:f 1.0:f
(W&f1.0) mov (1|M0) r9.4<1>:f 0x2F800000:f {A@1}
(W)     mul (1|M0) r9.5<1>:f r9.3<0;1,0>:f r9.4<0;1,0>:f {F@1}
(W)     math.inv (1|M0) r12.0<1>:f r9.5<0;1,0>:f {@1,$14}
        sync.allwr null
(W)     mov (1|M0) a0.5<1>:ud r23.0<0;1,0>:ud
(W)     mov (8|M0) r80.0<1>:ud r107.0<1;1,0>:ud
// The gates of the four streams are neighbours, at ((260*token + stream) << 2) + 1024: one load, behind the sum.
(W)     mul (1|M0) r15.0<1>:ud r0.1<0;1,0>:ud 260:uw
(W)     shl (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 2:w {I@1}
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 1024:uw {I@1}
(W)     send.ugm (1|M0) r13 r15 null:0 a0.5 0x2210B500 {ExBSO,A@1,$8}
// Match moe_sum division, including the exact result for equal finite inputs.
(W)     cmp (8|M0) (eq)f0.0 null<1>:f r83.0<1;1,0>:f r9.3<0;1,0>:f
(W)     cmp (8|M0) (eq)f0.1 null<1>:f r84.0<1;1,0>:f r9.3<0;1,0>:f
(W)     cmp (8|M0) (eq)f1.0 null<1>:f r85.0<1;1,0>:f r9.3<0;1,0>:f
(W)     cmp (8|M0) (eq)f1.1 null<1>:f r86.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r83.0<1>:f r83.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r86.0<1>:f r86.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r83.0<1>:f r83.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W)     mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W)     mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W)     mul (8|M0) r86.0<1>:f r86.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W&f0.0) mov (8|M0) r83.0<1>:f 1.0:f {F@4}
(W&f0.1) mov (8|M0) r84.0<1>:f 1.0:f {F@4}
(W&f1.0) mov (8|M0) r85.0<1>:f 1.0:f {F@4}
(W&f1.1) mov (8|M0) r86.0<1>:f 1.0:f {F@4}
(W)     cmp (8|M0) (eq)f0.0 null<1>:f r87.0<1;1,0>:f r9.3<0;1,0>:f
(W)     cmp (8|M0) (eq)f0.1 null<1>:f r88.0<1;1,0>:f r9.3<0;1,0>:f
(W)     cmp (8|M0) (eq)f1.0 null<1>:f r89.0<1;1,0>:f r9.3<0;1,0>:f
(W)     cmp (8|M0) (eq)f1.1 null<1>:f r90.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W)     mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W)     mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W)     mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W&f0.0) mov (8|M0) r87.0<1>:f 1.0:f {F@4}
(W&f0.1) mov (8|M0) r88.0<1>:f 1.0:f {F@4}
(W&f1.0) mov (8|M0) r89.0<1>:f 1.0:f {F@4}
(W&f1.1) mov (8|M0) r90.0<1>:f 1.0:f {F@4}
(W)     cmp (8|M0) (eq)f0.0 null<1>:f r91.0<1;1,0>:f r9.3<0;1,0>:f
(W)     cmp (8|M0) (eq)f0.1 null<1>:f r92.0<1;1,0>:f r9.3<0;1,0>:f
(W)     cmp (8|M0) (eq)f1.0 null<1>:f r93.0<1;1,0>:f r9.3<0;1,0>:f
(W)     cmp (8|M0) (eq)f1.1 null<1>:f r94.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W)     mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W)     mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W)     mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W&f0.0) mov (8|M0) r91.0<1>:f 1.0:f {F@4}
(W&f0.1) mov (8|M0) r92.0<1>:f 1.0:f {F@4}
(W&f1.0) mov (8|M0) r93.0<1>:f 1.0:f {F@4}
(W&f1.1) mov (8|M0) r94.0<1>:f 1.0:f {F@4}
(W)     cmp (8|M0) (eq)f0.0 null<1>:f r95.0<1;1,0>:f r9.3<0;1,0>:f
(W)     cmp (8|M0) (eq)f0.1 null<1>:f r96.0<1;1,0>:f r9.3<0;1,0>:f
(W)     cmp (8|M0) (eq)f1.0 null<1>:f r97.0<1;1,0>:f r9.3<0;1,0>:f
(W)     cmp (8|M0) (eq)f1.1 null<1>:f r98.0<1;1,0>:f r9.3<0;1,0>:f
(W)     mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r98.0<1>:f r98.0<1;1,0>:f r12.0<0;1,0>:f {F@4}
(W)     mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W)     mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W)     mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W)     mul (8|M0) r98.0<1>:f r98.0<1;1,0>:f r9.4<0;1,0>:f {F@4}
(W&f0.0) mov (8|M0) r95.0<1>:f 1.0:f {F@4}
(W&f0.1) mov (8|M0) r96.0<1>:f 1.0:f {F@4}
(W&f1.0) mov (8|M0) r97.0<1>:f 1.0:f {F@4}
(W&f1.1) mov (8|M0) r98.0<1>:f 1.0:f {F@4}
// Three 16-GRF banks overlap route loads with accumulation in slot order.
(W)     add (8|M0) r28.0<1>:ud r7.0<1;1,0>:ud 16384:ud {A@1}
(W)     send.ugm (8|M0) r64 r28 null:0 a0.7 0x22804500 {ExBSO,A@1,$4}
(W)     add (8|M0) r29.0<1>:ud r7.0<1;1,0>:ud 16416:ud {A@1}
(W)     send.ugm (8|M0) r72 r29 null:0 a0.7 0x22804500 {ExBSO,A@1,$5}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r32.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r33.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r34.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r86.0<1>:f r86.0<1;0>:f r35.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r36.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r37.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r89.0<1>:f r89.0<1;0>:f r38.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r39.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r91.0<1>:f r91.0<1;0>:f r40.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r92.0<1>:f r92.0<1;0>:f r41.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r42.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r94.0<1>:f r94.0<1;0>:f r43.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r95.0<1>:f r95.0<1;0>:f r44.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r96.0<1>:f r96.0<1;0>:f r45.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r97.0<1>:f r97.0<1;0>:f r46.0<1;0>:f r80.0<0>:f
(W)     mad (8|M0) r98.0<1>:f r98.0<1;0>:f r47.0<1;0>:f r80.0<0>:f
(W)     add (8|M0) r24.0<1>:ud r7.0<1;1,0>:ud 24576:ud {A@1}
(W)     send.ugm (8|M0) r32 r24 null:0 a0.7 0x22804500 {ExBSO,A@1,$0}
(W)     add (8|M0) r25.0<1>:ud r7.0<1;1,0>:ud 24608:ud {A@1}
(W)     send.ugm (8|M0) r40 r25 null:0 a0.7 0x22804500 {ExBSO,A@1,$1}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r48.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r49.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r50.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r86.0<1>:f r86.0<1;0>:f r51.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r52.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r53.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r89.0<1>:f r89.0<1;0>:f r54.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r55.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r91.0<1>:f r91.0<1;0>:f r56.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r92.0<1>:f r92.0<1;0>:f r57.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r58.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r94.0<1>:f r94.0<1;0>:f r59.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r95.0<1>:f r95.0<1;0>:f r60.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r96.0<1>:f r96.0<1;0>:f r61.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r97.0<1>:f r97.0<1;0>:f r62.0<1;0>:f r107.1<0>:f
(W)     mad (8|M0) r98.0<1>:f r98.0<1;0>:f r63.0<1;0>:f r107.1<0>:f
(W)     add (8|M0) r26.0<1>:ud r7.0<1;1,0>:ud 32768:ud {A@1}
(W)     send.ugm (8|M0) r48 r26 null:0 a0.7 0x22804500 {ExBSO,A@1,$2}
(W)     add (8|M0) r27.0<1>:ud r7.0<1;1,0>:ud 32800:ud {A@1}
(W)     send.ugm (8|M0) r56 r27 null:0 a0.7 0x22804500 {ExBSO,A@1,$3}
        sync.nop null {$4.dst}
        sync.nop null {$5.dst}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r64.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r65.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r66.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r86.0<1>:f r86.0<1;0>:f r67.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r68.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r69.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r89.0<1>:f r89.0<1;0>:f r70.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r71.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r91.0<1>:f r91.0<1;0>:f r72.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r92.0<1>:f r92.0<1;0>:f r73.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r74.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r94.0<1>:f r94.0<1;0>:f r75.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r95.0<1>:f r95.0<1;0>:f r76.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r96.0<1>:f r96.0<1;0>:f r77.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r97.0<1>:f r97.0<1;0>:f r78.0<1;0>:f r80.2<0>:f
(W)     mad (8|M0) r98.0<1>:f r98.0<1;0>:f r79.0<1;0>:f r80.2<0>:f
(W)     add (8|M0) r28.0<1>:ud r7.0<1;1,0>:ud 40960:ud {A@1}
(W)     send.ugm (8|M0) r64 r28 null:0 a0.7 0x22804500 {ExBSO,A@1,$4}
(W)     add (8|M0) r29.0<1>:ud r7.0<1;1,0>:ud 40992:ud {A@1}
(W)     send.ugm (8|M0) r72 r29 null:0 a0.7 0x22804500 {ExBSO,A@1,$5}
        sync.nop null {$0.dst}
        sync.nop null {$1.dst}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r32.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r33.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r34.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r86.0<1>:f r86.0<1;0>:f r35.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r36.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r37.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r89.0<1>:f r89.0<1;0>:f r38.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r39.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r91.0<1>:f r91.0<1;0>:f r40.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r92.0<1>:f r92.0<1;0>:f r41.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r42.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r94.0<1>:f r94.0<1;0>:f r43.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r95.0<1>:f r95.0<1;0>:f r44.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r96.0<1>:f r96.0<1;0>:f r45.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r97.0<1>:f r97.0<1;0>:f r46.0<1;0>:f r80.3<0>:f
(W)     mad (8|M0) r98.0<1>:f r98.0<1;0>:f r47.0<1;0>:f r80.3<0>:f
(W)     add (8|M0) r24.0<1>:ud r7.0<1;1,0>:ud 49152:ud {A@1}
(W)     send.ugm (8|M0) r32 r24 null:0 a0.7 0x22804500 {ExBSO,A@1,$0}
(W)     add (8|M0) r25.0<1>:ud r7.0<1;1,0>:ud 49184:ud {A@1}
(W)     send.ugm (8|M0) r40 r25 null:0 a0.7 0x22804500 {ExBSO,A@1,$1}
        sync.nop null {$2.dst}
        sync.nop null {$3.dst}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r48.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r49.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r50.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r86.0<1>:f r86.0<1;0>:f r51.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r52.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r53.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r89.0<1>:f r89.0<1;0>:f r54.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r55.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r91.0<1>:f r91.0<1;0>:f r56.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r92.0<1>:f r92.0<1;0>:f r57.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r58.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r94.0<1>:f r94.0<1;0>:f r59.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r95.0<1>:f r95.0<1;0>:f r60.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r96.0<1>:f r96.0<1;0>:f r61.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r97.0<1>:f r97.0<1;0>:f r62.0<1;0>:f r107.4<0>:f
(W)     mad (8|M0) r98.0<1>:f r98.0<1;0>:f r63.0<1;0>:f r107.4<0>:f
(W)     add (8|M0) r26.0<1>:ud r7.0<1;1,0>:ud 57344:ud {A@1}
(W)     send.ugm (8|M0) r48 r26 null:0 a0.7 0x22804500 {ExBSO,A@1,$2}
(W)     add (8|M0) r27.0<1>:ud r7.0<1;1,0>:ud 57376:ud {A@1}
(W)     send.ugm (8|M0) r56 r27 null:0 a0.7 0x22804500 {ExBSO,A@1,$3}
        sync.nop null {$4.dst}
        sync.nop null {$5.dst}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r64.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r65.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r66.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r86.0<1>:f r86.0<1;0>:f r67.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r68.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r69.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r89.0<1>:f r89.0<1;0>:f r70.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r71.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r91.0<1>:f r91.0<1;0>:f r72.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r92.0<1>:f r92.0<1;0>:f r73.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r74.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r94.0<1>:f r94.0<1;0>:f r75.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r95.0<1>:f r95.0<1;0>:f r76.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r96.0<1>:f r96.0<1;0>:f r77.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r97.0<1>:f r97.0<1;0>:f r78.0<1;0>:f r80.5<0>:f
(W)     mad (8|M0) r98.0<1>:f r98.0<1;0>:f r79.0<1;0>:f r80.5<0>:f
// The four stream scales, one a lane, with the steps of the gate above: in three pieces, so that the math runs beside
// the last two route slots. The denominator is at least one, so it cannot be subnormal. r9.1 and r9.2 still hold ln 2.
        sync.nop null {$8.dst}
(W)     mul (4|M0) r110.0<1>:f r13.0<1;1,0>:f -1.442695e+00:f
(W)     rndz (4|M0) r110.0<1>:f r110.0<1;1,0>:f {F@1}
(W)     mad (4|M0) r101.0<1>:f -r13.0<1;0>:f r9.1<0;0>:f r110.0<1>:f {F@1}
(W)     mad (4|M0) r101.0<1>:f r101.0<1;0>:f r9.2<0;0>:f r110.0<1>:f {F@1}
(W)     mul (4|M0) r101.0<1>:f r101.0<1;1,0>:f 1.442695e+00:f {F@1}
(W)     math.exp (4|M0) r102.0<1>:f r110.0<1;1,0>:f {@1,$12}
(W)     math.exp (4|M0) r105.0<1>:f r101.0<1;1,0>:f {@1,$13}
        sync.nop null {$0.dst}
        sync.nop null {$1.dst}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r32.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r33.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r34.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r86.0<1>:f r86.0<1;0>:f r35.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r36.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r37.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r89.0<1>:f r89.0<1;0>:f r38.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r39.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r91.0<1>:f r91.0<1;0>:f r40.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r92.0<1>:f r92.0<1;0>:f r41.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r42.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r94.0<1>:f r94.0<1;0>:f r43.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r95.0<1>:f r95.0<1;0>:f r44.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r96.0<1>:f r96.0<1;0>:f r45.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r97.0<1>:f r97.0<1;0>:f r46.0<1;0>:f r80.6<0>:f
(W)     mad (8|M0) r98.0<1>:f r98.0<1;0>:f r47.0<1;0>:f r80.6<0>:f
(W)     cmp (4|M0) (gt)f0.0 null<1>:f r13.0<1;1,0>:f 105.0:f
(W)     cmp (4|M0) (lt)f0.1 null<1>:f r13.0<1;1,0>:f -105.0:f
        sync.nop null {$12.dst}
        sync.nop null {$13.dst}
(W)     mul (4|M0) r101.0<1>:f r102.0<1;1,0>:f r105.0<1;1,0>:f
(W)     add (4|M0) r101.0<1>:f r101.0<1;1,0>:f 1.0:f {F@1}
(W)     cmp (4|M0) (ge)f1.0 null<1>:ud r101.0<1;1,0>:ud 0x64000000:ud {A@1}
(W)     mov (4|M0) r103.0<1>:f 1.0:f
(W&f1.0) mov (4|M0) r103.0<1>:f 0x2F800000:f {A@1}
(W)     mul (4|M0) r101.0<1>:f r101.0<1;1,0>:f r103.0<1;1,0>:f {F@1}
(W)     math.inv (4|M0) r102.0<1>:f r101.0<1;1,0>:f {@1,$14}
        sync.nop null {$2.dst}
        sync.nop null {$3.dst}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r48.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r49.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r50.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r86.0<1>:f r86.0<1;0>:f r51.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r52.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r53.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r89.0<1>:f r89.0<1;0>:f r54.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r55.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r91.0<1>:f r91.0<1;0>:f r56.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r92.0<1>:f r92.0<1;0>:f r57.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r58.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r94.0<1>:f r94.0<1;0>:f r59.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r95.0<1>:f r95.0<1;0>:f r60.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r96.0<1>:f r96.0<1;0>:f r61.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r97.0<1>:f r97.0<1;0>:f r62.0<1;0>:f r107.7<0>:f
(W)     mad (8|M0) r98.0<1>:f r98.0<1;0>:f r63.0<1;0>:f r107.7<0>:f
(W)     mul (4|M0) r106.0<1>:f r102.0<1;1,0>:f 2.0:f {$14.dst}
(W)     mul (4|M0) r106.0<1>:f r106.0<1;1,0>:f r103.0<1;1,0>:f {F@1}
(W&f0.0) mov (4|M0) r106.0<1>:f 2.0:f {F@1}
(W&f0.1) mov (4|M0) r106.0<1>:f 0.0:f {F@1}
(W)     shl (1|M0) r24.0<1>:ud r0.1<0;1,0>:ud 2:w
        sync.nop null {A@1}
// Match hc_pack reduction order. Each stream adds into the residual and writes one sum per part, with a single barrier
// after all four streams. No packed copy of x*w is written: every hc_down kernel reads the residual itself. The norm
// weights (a0.1) and the packed pointer (a0.2) are unused.
// A stream's rows are asked for a round ahead: the even streams' in r48:r63 at r18, r19 and the odd ones' in r64:r79 at
// r20, r21, so the loop is two rounds long.
(W)     shl (1|M0) r4.2<1>:ud r24.0<0;1,0>:ud 13:w {A@1}
(W)     add (8|M0) r18.0<1>:ud r6.0<1;1,0>:ud r4.2<0;1,0>:ud {A@1}
(W)     add (8|M0) r19.0<1>:ud r18.0<1;1,0>:ud 32:ud {I@1}
(W)     send.ugm (8|M0) r48 r18 null:0 a0.0 0x22844500 {ExBSO,A@1,$2}
(W)     send.ugm (8|M0) r56 r19 null:0 a0.0 0x22844500 {ExBSO,A@1,$3}
Lstream:
// An even stream. The next one's rows are 8192 bytes on.
(W)     add (8|M0) r20.0<1>:ud r18.0<1;1,0>:ud 8192:ud {A@1}
(W)     add (8|M0) r21.0<1>:ud r19.0<1;1,0>:ud 8192:ud {A@1}
(W)     send.ugm (8|M0) r64 r20 null:0 a0.0 0x22844500 {ExBSO,A@1,$9}
(W)     send.ugm (8|M0) r72 r21 null:0 a0.0 0x22844500 {ExBSO,A@1,$10}
(W)     and (1|M0) r14.1<1>:ud r24.0<0;1,0>:ud 3:uw
        sync.nop null {A@1}
        sync.nop null {$2.dst}
        sync.nop null {$3.dst}
(W)     mad (8|M0) r48.0<1>:f r48.0<1;0>:f r83.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r49.0<1>:f r49.0<1;0>:f r84.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r50.0<1>:f r50.0<1;0>:f r85.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r51.0<1>:f r51.0<1;0>:f r86.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r52.0<1>:f r52.0<1;0>:f r87.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r53.0<1>:f r53.0<1;0>:f r88.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r54.0<1>:f r54.0<1;0>:f r89.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r55.0<1>:f r55.0<1;0>:f r90.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r56.0<1>:f r56.0<1;0>:f r91.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r57.0<1>:f r57.0<1;0>:f r92.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r58.0<1>:f r58.0<1;0>:f r93.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r59.0<1>:f r59.0<1;0>:f r94.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r60.0<1>:f r60.0<1;0>:f r95.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r61.0<1>:f r61.0<1;0>:f r96.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r62.0<1>:f r62.0<1;0>:f r97.0<1;0>:f r106.0<0>:f
(W)     mad (8|M0) r63.0<1>:f r63.0<1;0>:f r98.0<1;0>:f r106.0<0>:f
// The next stream's scale moves down to lane 0.
(W)     mov (4|M0) r106.0<1>:ud r106.1<1;1,0>:ud {A@1}
(W)     send.ugm (8|M0) null r18 r48:8 a0.0 0x22004504 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) null r19 r56:8 a0.0 0x22004504 {ExBSO,A@1,$6}
        sync.allrd null
// Sum of squares: four chains side by side, then added in turn, which is the order of one chain after the other.
// An accumulator read waits for its chain; {A@1} also waits for the residual's mads above.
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
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f {F@3}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc2.0<1;1,0>:f {F@1}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc3.0<1;1,0>:f {F@1}
(W)     mov (8|M0) r108.0<1>:f acc0.0<1;1,0>:f {F@1}
(W)     shr (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 7:w
(W)     shl (1|M0) r24.2<1>:ud r14.1<0;1,0>:ud 6:w
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud r24.2<0;1,0>:ud {I@1}
(W)     mov (4|M0) r100.0<1>:ud r108.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r108.0<1>:f r108.0<1;1,0>:f r100.0<1;1,0>:f {A@1}
(W)     mov (2|M0) r100.0<1>:ud r108.2<1;1,0>:ud {A@1}
(W)     add (2|M0) r108.0<1>:f r108.0<1;1,0>:f r100.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r100.0<1>:ud r108.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r108.0<1>:f r108.0<0;1,0>:f r100.0<0;1,0>:f {A@1}
(W)     send.slm (1|M0) null r10 r108:1 0x0 0x02000504 {A@1,$4}
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 1:uw
        sync.allrd null
// The odd stream after it. Stream 1 also asks for stream 2; stream 3 has no next one and asks for nothing.
(W)     and (1|M0) r14.1<1>:ud r24.0<0;1,0>:ud 3:uw {A@1}
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r14.1<0;1,0>:ud 3:uw {I@1}
(W&f1.0) add (8|M0) r18.0<1>:ud r20.0<1;1,0>:ud 8192:ud {A@1}
(W&f1.0) add (8|M0) r19.0<1>:ud r21.0<1;1,0>:ud 8192:ud
(W&f1.0) send.ugm (8|M0) r48 r18 null:0 a0.0 0x22844500 {ExBSO,A@1,$2}
(W&f1.0) send.ugm (8|M0) r56 r19 null:0 a0.0 0x22844500 {ExBSO,A@1,$3}
        sync.nop null {A@1}
        sync.nop null {$9.dst}
        sync.nop null {$10.dst}
// No bank is free of both rounds' operands: these rows take the scale from r81.
(W)     mov (1|M0) r81.0<1>:ud r106.0<0;1,0>:ud {A@1}
(W)     mad (8|M0) r64.0<1>:f r64.0<1;0>:f r83.0<1;0>:f r81.0<0>:f {A@1}
(W)     mad (8|M0) r65.0<1>:f r65.0<1;0>:f r84.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r66.0<1>:f r66.0<1;0>:f r85.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r67.0<1>:f r67.0<1;0>:f r86.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r68.0<1>:f r68.0<1;0>:f r87.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r69.0<1>:f r69.0<1;0>:f r88.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r70.0<1>:f r70.0<1;0>:f r89.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r71.0<1>:f r71.0<1;0>:f r90.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r72.0<1>:f r72.0<1;0>:f r91.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r73.0<1>:f r73.0<1;0>:f r92.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r74.0<1>:f r74.0<1;0>:f r93.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r75.0<1>:f r75.0<1;0>:f r94.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r76.0<1>:f r76.0<1;0>:f r95.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r77.0<1>:f r77.0<1;0>:f r96.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r78.0<1>:f r78.0<1;0>:f r97.0<1;0>:f r81.0<0>:f
(W)     mad (8|M0) r79.0<1>:f r79.0<1;0>:f r98.0<1;0>:f r81.0<0>:f
(W)     mov (4|M0) r106.0<1>:ud r106.1<1;1,0>:ud {A@1}
(W)     send.ugm (8|M0) null r20 r64:8 a0.0 0x22004504 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) null r21 r72:8 a0.0 0x22004504 {ExBSO,A@1,$6}
        sync.allrd null
(W)     mul (8|M0) acc0.0<1>:f r67.0<1;1,0>:f r67.0<1;1,0>:f {A@1}
(W)     mul (8|M0) acc1.0<1>:f r71.0<1;1,0>:f r71.0<1;1,0>:f
(W)     mul (8|M0) acc2.0<1>:f r75.0<1;1,0>:f r75.0<1;1,0>:f
(W)     mul (8|M0) acc3.0<1>:f r79.0<1;1,0>:f r79.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r66.0<1>:f {F@4}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r70.0<1;0>:f r70.0<1>:f {F@4}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r74.0<1;0>:f r74.0<1>:f {F@4}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r78.0<1;0>:f r78.0<1>:f {F@4}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r65.0<1>:f {F@4}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r69.0<1;0>:f r69.0<1>:f {F@4}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r73.0<1;0>:f r73.0<1>:f {F@4}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r77.0<1;0>:f r77.0<1>:f {F@4}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r64.0<1;0>:f r64.0<1>:f {F@4}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r68.0<1;0>:f r68.0<1>:f {F@4}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r72.0<1;0>:f r72.0<1>:f {F@4}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r76.0<1;0>:f r76.0<1>:f {F@4}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f {F@3}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc2.0<1;1,0>:f {F@1}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc3.0<1;1,0>:f {F@1}
(W)     mov (8|M0) r108.0<1>:f acc0.0<1;1,0>:f {F@1}
(W)     shr (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 7:w
(W)     shl (1|M0) r24.2<1>:ud r14.1<0;1,0>:ud 6:w
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud r24.2<0;1,0>:ud {I@1}
(W)     mov (4|M0) r100.0<1>:ud r108.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r108.0<1>:f r108.0<1;1,0>:f r100.0<1;1,0>:f {A@1}
(W)     mov (2|M0) r100.0<1>:ud r108.2<1;1,0>:ud {A@1}
(W)     add (2|M0) r108.0<1>:f r108.0<1;1,0>:f r100.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r100.0<1>:ud r108.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r108.0<1>:f r108.0<0;1,0>:f r100.0<0;1,0>:f {A@1}
(W)     send.slm (1|M0) null r10 r108:1 0x0 0x02000504 {A@1,$4}
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 1:uw
        sync.allrd null
(W&f1.0) jmpi Lstream
(W)     mov (8|M0) r112.0<1>:ud r127.0<1;1,0>:ud
        sync.allrd null
(W)     send.slm (1|M0) r123 r112 null:0 0x0 0x0210001F {A@1,$11}
(W)     mov (1|M0) r122.2<1>:ud 0:ud
(W)     mov (2|M0) r122.10<1>:ub r112.11<0;1,0>:ub {A@1}
(W)     mov (8|M0) null<1>:ud r123.0<1;1,0>:ud {$11.dst}
(W)     send.gtwy (1|M0) null r122 null:0 0x0 0x02000004 {A@2,$12}
(W)     sync.bar null
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r4.0<0;1,0>:ud 2048:uw
(W&f0.0) jmpi Lend
// The first four native SIMD8 subgroups each load one 64-byte SLM row.
// Word p holds part p, contiguous across banks. Sum the 16 words in order.
(W)     shr (1|M0) r12.0<1>:ud r4.0<0;1,0>:ud 3:w
(W)     shl (1|M0) r11.0<1>:ud r0.1<0;1,0>:ud 4:w
(W)     shr (1|M0) r11.1<1>:ud r4.0<0;1,0>:ud 7:w
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r11.1<0;1,0>:ud {I@1}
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
(W)     send.ugm (1|M0) null r11 r21:1 a0.3 0x22000504 {ExBSO,$2}
        sync.allrd null
Lend:
(W)     send.gtwy (1|M0) null r112 null:0 0x0 0x02000010 {EOT,A@1}
