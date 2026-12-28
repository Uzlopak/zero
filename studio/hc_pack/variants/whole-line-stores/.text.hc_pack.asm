// One group per token and stream. Each SIMD8 lane owns 16 adjacent channels.
// Add the block to the residual (when combining) and write the stream's RMS norm. No packed copy of x*w is written:
// every hc_down kernel reads the residual itself. The norm weights (a0.1) and the packed pointer (a0.2) are unused.
L0:
(W)     mov (8|M0) r31.0<1>:ud 0x0:ud
(W)     and (1|M0) r31.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r31.2<1>:ud r31.2<0;1,0>:ud 0x0:ud {A@1}
(W)     send.dc0 (8|M0) r2 r31 null:0 0x0 0x022843FD {A@1,$0}
(W)     mov (8|M0) r127.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (8|M0) r1.0<1>:uw 0x76543210:v
(W)     shl (1|M0) r4.0<1>:ud r0.8<0;1,0>:ub 9:w
(W)     mov (2|M0) a0.0<1>:ud r2.6<1;1,0>:ud {$0.dst}
(W)     mov (4|M0) a0.2<1>:ud r3.0<1;1,0>:ud
(W)     shl (8|M0) r5.0<1>:ud r1.0<1;1,0>:uw 6:w {A@1}
(W)     shl (1|M0) r4.2<1>:ud r0.1<0;1,0>:ud 13:w
(W)     add (8|M0) r6.0<1>:ud r5.0<1;1,0>:ud r4.0<0;1,0>:ud {A@1}
(W)     add (8|M0) r18.0<1>:ud r6.0<1;1,0>:ud r4.2<0;1,0>:ud {A@1}
(W)     add (8|M0) r19.0<1>:ud r18.0<1;1,0>:ud 32:ud {I@1}
(W)     send.ugm (8|M0) r48 r18 null:0 a0.0 0x22804500 {ExBSO,A@1,$2}
(W)     send.ugm (8|M0) r56 r19 null:0 a0.0 0x22804500 {ExBSO,A@1,$3}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.5<0;1,0>:ud 0:uw
(W&f0.0) jmpi Lpack
(W)     shr (1|M0) r14.0<1>:ud r0.1<0;1,0>:ud 2:w
(W)     and (1|M0) r14.1<1>:ud r0.1<0;1,0>:ud 3:uw
(W)     shl (1|M0) r14.2<1>:ud r14.0<0;1,0>:ud 13:w {I@2}
(W)     mul (1|M0) r14.3<1>:ud r14.0<0;1,0>:ud 260:uw {I@1}
(W)     add (1|M0) r15.0<1>:ud r14.3<0;1,0>:ud r14.1<0;1,0>:ud {I@1}
(W)     shl (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 2:w {I@1}
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 1024:uw {I@1}
(W)     send.ugm (1|M0) r10 r15 null:0 a0.5 0x22100500 {ExBSO,A@1,$4}
(W)     add (8|M0) r16.0<1>:ud r6.0<1;1,0>:ud r14.2<0;1,0>:ud {A@1}
(W)     add (8|M0) r17.0<1>:ud r16.0<1;1,0>:ud 32:uw {I@1}
(W)     send.ugm (8|M0) r80 r16 null:0 a0.4 0x22804500 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) r88 r17 null:0 a0.4 0x22804500 {ExBSO,A@1,$6}
        sync.nop null {$4.dst}
// The denominator is at least one, so it cannot be subnormal.
(W)     mul (1|M0) r11.0<1>:f r10.0<0;1,0>:f -1.442695e+00:f
(W)     rndz (1|M0) r11.0<1>:f r11.0<0;1,0>:f {F@1}
(W)     mov (1|M0) r11.1<1>:f 0xBF317200:f
(W)     mov (1|M0) r11.2<1>:f 0xB5BFBE8E:f
(W)     mad (1|M0) r11.3<1>:f -r10.0<0;0>:f r11.1<0;0>:f r11.0<0>:f {F@1}
(W)     mad (1|M0) r11.3<1>:f r11.3<0;0>:f r11.2<0;0>:f r11.0<0>:f {F@1}
(W)     mul (1|M0) r11.3<1>:f r11.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     math.exp (1|M0) r12.0<1>:f r11.0<0;1,0>:f {@1,$12}
(W)     math.exp (1|M0) r13.0<1>:f r11.3<0;1,0>:f {@1,$13}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r10.0<0;1,0>:f 105.0:f
(W)     cmp (1|M0) (lt)f0.1 null<1>:f r10.0<0;1,0>:f -105.0:f
        sync.nop null {$12.dst}
        sync.nop null {$13.dst}
(W)     mul (1|M0) r11.3<1>:f r12.0<0;1,0>:f r13.0<0;1,0>:f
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
        sync.allwr null
(W)     mad (8|M0) r48.0<1>:f r48.0<1;0>:f r80.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r49.0<1>:f r49.0<1;0>:f r81.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r50.0<1>:f r50.0<1;0>:f r82.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r51.0<1>:f r51.0<1;0>:f r83.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r52.0<1>:f r52.0<1;0>:f r84.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r53.0<1>:f r53.0<1;0>:f r85.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r54.0<1>:f r54.0<1;0>:f r86.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r55.0<1>:f r55.0<1;0>:f r87.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r56.0<1>:f r56.0<1;0>:f r88.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r57.0<1>:f r57.0<1;0>:f r89.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r58.0<1>:f r58.0<1;0>:f r90.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r59.0<1>:f r59.0<1;0>:f r91.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r60.0<1>:f r60.0<1;0>:f r92.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r61.0<1>:f r61.0<1;0>:f r93.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r62.0<1>:f r62.0<1;0>:f r94.0<1;0>:f r11.0<0>:f
(W)     mad (8|M0) r63.0<1>:f r63.0<1;0>:f r95.0<1;0>:f r11.0<0>:f
// Store whole 64-byte lines: lane k takes 32 bytes at 32-byte pitch, channels 8k..8k+7. Channel 16l+j is r(48+j) lane l,
// so channel 8k+j is r(48+j) lane k/2 for even k and r(56+j) lane k/2 for odd k: r80-r87 interleave lanes 0-3 of the two
// halves (the first 256 bytes), r88-r95 lanes 4-7 (the second).
(W)     mov (4|M0) r80.0<2>:ud r48.0<1;1,0>:ud {A@1}
(W)     mov (4|M0) r80.1<2>:ud r56.0<1;1,0>:ud
(W)     mov (4|M0) r81.0<2>:ud r49.0<1;1,0>:ud
(W)     mov (4|M0) r81.1<2>:ud r57.0<1;1,0>:ud
(W)     mov (4|M0) r82.0<2>:ud r50.0<1;1,0>:ud
(W)     mov (4|M0) r82.1<2>:ud r58.0<1;1,0>:ud
(W)     mov (4|M0) r83.0<2>:ud r51.0<1;1,0>:ud
(W)     mov (4|M0) r83.1<2>:ud r59.0<1;1,0>:ud
(W)     mov (4|M0) r84.0<2>:ud r52.0<1;1,0>:ud
(W)     mov (4|M0) r84.1<2>:ud r60.0<1;1,0>:ud
(W)     mov (4|M0) r85.0<2>:ud r53.0<1;1,0>:ud
(W)     mov (4|M0) r85.1<2>:ud r61.0<1;1,0>:ud
(W)     mov (4|M0) r86.0<2>:ud r54.0<1;1,0>:ud
(W)     mov (4|M0) r86.1<2>:ud r62.0<1;1,0>:ud
(W)     mov (4|M0) r87.0<2>:ud r55.0<1;1,0>:ud
(W)     mov (4|M0) r87.1<2>:ud r63.0<1;1,0>:ud
(W)     mov (4|M0) r88.0<2>:ud r48.4<1;1,0>:ud
(W)     mov (4|M0) r88.1<2>:ud r56.4<1;1,0>:ud
(W)     mov (4|M0) r89.0<2>:ud r49.4<1;1,0>:ud
(W)     mov (4|M0) r89.1<2>:ud r57.4<1;1,0>:ud
(W)     mov (4|M0) r90.0<2>:ud r50.4<1;1,0>:ud
(W)     mov (4|M0) r90.1<2>:ud r58.4<1;1,0>:ud
(W)     mov (4|M0) r91.0<2>:ud r51.4<1;1,0>:ud
(W)     mov (4|M0) r91.1<2>:ud r59.4<1;1,0>:ud
(W)     mov (4|M0) r92.0<2>:ud r52.4<1;1,0>:ud
(W)     mov (4|M0) r92.1<2>:ud r60.4<1;1,0>:ud
(W)     mov (4|M0) r93.0<2>:ud r53.4<1;1,0>:ud
(W)     mov (4|M0) r93.1<2>:ud r61.4<1;1,0>:ud
(W)     mov (4|M0) r94.0<2>:ud r54.4<1;1,0>:ud
(W)     mov (4|M0) r94.1<2>:ud r62.4<1;1,0>:ud
(W)     mov (4|M0) r95.0<2>:ud r55.4<1;1,0>:ud
(W)     mov (4|M0) r95.1<2>:ud r63.4<1;1,0>:ud
(W)     shl (8|M0) r24.0<1>:ud r1.0<1;1,0>:uw 5:w
(W)     add (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud r18.0<0;1,0>:ud {I@1}
(W)     add (8|M0) r25.0<1>:ud r24.0<1;1,0>:ud 256:uw {I@1}
(W)     send.ugm (8|M0) null r24 r80:8 a0.0 0x22004504 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) null r25 r88:8 a0.0 0x22004504 {ExBSO,A@1,$6}
        sync.allrd null
Lpack:
        sync.allwr null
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
(W)     shl (1|M0) r11.0<1>:ud r0.1<0;1,0>:ud 2:w
(W)     mov (1|M0) r12.0<1>:ud 0:ud
(W)     mov (4|M0) r88.0<1>:ud r108.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r108.0<1>:f r108.0<1;1,0>:f r88.0<1;1,0>:f {A@1}
(W)     mov (2|M0) r88.0<1>:ud r108.2<1;1,0>:ud {A@1}
(W)     add (2|M0) r108.0<1>:f r108.0<1;1,0>:f r88.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r88.0<1>:ud r108.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r108.0<1>:f r108.0<0;1,0>:f r88.0<0;1,0>:f {A@1}
(W)     send.slm (1|M0) null r10 r108:1 0x0 0x02000504 {A@1,$2}
(W)     mov (8|M0) r112.0<1>:ud r127.0<1;1,0>:ud
        sync.allrd null
(W)     send.slm (1|M0) r123 r112 null:0 0x0 0x0210001F {A@1,$11}
(W)     mov (1|M0) r122.2<1>:ud 0:ud
(W)     mov (2|M0) r122.10<1>:ub r112.11<0;1,0>:ub {A@1}
(W)     mov (8|M0) null<1>:ud r123.0<1;1,0>:ud {$11.dst}
(W)     send.gtwy (1|M0) null r122 null:0 0x0 0x02000004 {A@2,$12}
(W)     sync.bar null
// r4.0 is the thread number times 512. Threads 0 and 1 run fused and must jump alike, so both go on.
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r4.0<0;1,0>:ud 1024:uw
(W&f0.0) jmpi Lend
// Subgroups 0 and 1 sum the 16 contiguous part totals in decode order and store the same value.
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
