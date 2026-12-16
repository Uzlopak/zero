// A subgroup owns eight output rows across 48 tokens. Keep the decoded
// Q5_K tile private and alternate two activation buffers in SLM.
// r8..55 hold six FP32 tiles. r56..75 cache the header, fifth bits and
// current nibble panel. r76..91 hold the two decoded FP16 operands.
// r92..107 alternate between values and errors. r116..123 hold products.
// r112 is the thread header for EOT. The highest register used is r126.
L0:
(W)     mov (8|M0) r126.0<1>:ud 0x0:ud
(W)     and (1|M0) r126.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r126.2<1>:ud r126.2<0;1,0>:ud 0x0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r126 null:0 0x0 0x021842FD {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0) r112.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (1|M0) r3.0<1>:ud r0.8<0;1,0>:ub
(W)     mul (1|M0) r3.1<1>:ud r0.1<0;1,0>:ud 48:uw
(W)     shl (1|M0) r3.2<1>:ud r0.6<0;1,0>:ud 7:ud
(W)     shl (1|M0) r5.0<1>:ud r3.0<0;1,0>:ud 3:ud {I@3}
(W)     add (1|M0) r3.2<1>:ud r3.2<0;1,0>:ud r5.0<0;1,0>:ud {I@1}
        mov (8|M0) r4.0<1>:uw 0x76543210:v
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:uw r3.2<0;1,0>:ud {I@1}
        sync.nop null {$0.dst}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.0<0;1,0>:ud 0:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     shr (1|M0) r5.0<1>:ud r2.1<0;1,0>:ud 8:ud
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.0<0;1,0>:ud 0:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     shl (1|M0) r3.3<1>:ud r5.0<0;1,0>:ud 3:ud
(W)     mul (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 176:uw {I@2}
        mul (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud r5.0<0;1,0>:uw {I@1}
(W)     mov (1|M0) r3.4<1>:ud 0:ud
(W)     mov (1|M0) r3.5<1>:ud 0:ud
(W)     mov (1|M0) r3.7<1>:ud 0:ud
(W)     add (1|M0) r5.0<1>:ud r2.0<0;1,0>:ud -1:d
(W)     shr (1|M0) r5.1<1>:ud r3.1<0;1,0>:ud 3:ud
(W)     shr (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 3:ud {I@2}
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r3.0<0;1,0>:ud 6:ud {I@1}
(W)     add (1|M0) r5.2<1>:ud r3.0<0;1,0>:ud -6:d
(W&f1.0) sel (1|M0) r5.2<1>:ud r3.0<0;1,0>:ud r5.2<0;1,0>:ud {I@1}
(W&f1.0) sel (1|M0) r6.0<1>:ud r1.0<0;1,0>:ud r1.2<0;1,0>:ud
(W&f1.0) sel (1|M0) r6.1<1>:ud r1.1<0;1,0>:ud r1.3<0;1,0>:ud
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r5.2<0;1,0>:ud {I@2}
(W)     sel (1|M0) (lt)f0.0 r5.1<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud {I@1}
(W)     mul (1|M0) r3.6<1>:ud r5.1<0;1,0>:ud r2.2<0;1,0>:uw {I@1}
(W)     shl (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud 4:ud {I@1}
(W)     shl (1|M0) r6.2<1>:ud r3.0<0;1,0>:ud 9:ud
(W)     shl (1|M0) r6.3<1>:ud r5.2<0;1,0>:ud 6:ud
(W)     add (1|M0) r6.5<1>:ud r6.3<0;1,0>:ud 32:ud {I@1}
(W&f1.0) sel (1|M0) r6.3<1>:ud r6.3<0;1,0>:ud r6.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r6.3<1>:ud r6.3<0;1,0>:ud 6144:ud {I@1}
(W)     mov (1|M0) r5.3<1>:ud 0x001F001F:ud
(W)     mov (1|M0) r5.4<1>:ud 0x64006400:ud
(W)     mov (1|M0) r5.5<1>:ud 0x0F0F0F0F:ud
(W)     mov (1|M0) r7.2<1>:ud 0:ud
(W)     mov (2|M0) r7.10<1>:ub r0.11<0;1,0>:ub {I@1}
        mov (8|M0) r8.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r9.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r10.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r11.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r12.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r13.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r14.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r15.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r16.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r17.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r18.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r19.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r20.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r21.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r22.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r23.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r24.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r25.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r26.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r27.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r28.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r29.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r30.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r31.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r32.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r33.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r34.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r35.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r36.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r37.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r38.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r39.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r40.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r41.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r42.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r43.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r44.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r45.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r46.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r47.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r48.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r49.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r50.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r51.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r52.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r53.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r54.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r55.0<1>:f 0.0:f {Compacted}

// The first 6144 bytes in each 6528-byte buffer hold the six tiles of
// values followed by six tiles of errors. The last 384 bytes interleave
// the two sums for each tile so one 64-byte read retrieves both vectors.
Lstep:
// Subgroups 0..5 copy values, the next 6 copy the rounding errors.
// Each 256-byte half holds eight tokens with eight channel pairs each.
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.0<0;1,0>:ud 12:ud {I@1}
(W&f0.0) jmpi Lweights
(W)     addc (1|M0) r116.0<1>:ud r3.6<0;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r116.1<1>:ud r113.0<0;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r5.0<1>:ud r3.6<0;1,0>:ud 256:ud
(W)     send.ugm (1|M0) r76 r116 null:0 0x0 0x0280F580 {A@1,$0}
(W)     addc (1|M0) r117.0<1>:ud r5.0<0;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r117.1<1>:ud r113.0<0;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r84 r117 null:0 0x0 0x0280F580 {A@1,$1}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud 512:ud
Lweights:
(W)     and (1|M0) r5.0<1>:ud r3.4<0;1,0>:ud 7:ud
(W)     and (1|M0) r5.1<1>:ud r3.4<0;1,0>:ud 1:ud
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r5.0<0;1,0>:ud 0:ud {I@2}
(W&f0.0) jmpi Lpanel
// One 176-byte block per row. Retain the four header dwords and
// all 32 fifth-bit bytes across the eight 32-channel steps.
        add (8|M0) r108.0<1>:ud r4.0<1;1,0>:ud r3.7<0;1,0>:ud
        addc (8|M0) r109.0<1>:ud r108.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
        mov (8|M0) r113.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r118.1<2>:ud r113.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
        mov (8|M0) r118.0<2>:ud r109.0<1;1,0>:ud {I@1}
        send.ugm (8|M0) r56 r118 null:0 0x0 0x04403580 {A@1,$2}
        add (8|M0) r108.0<1>:ud r108.0<1;1,0>:ud 16:ud
        addc (8|M0) r109.0<1>:ud r108.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
        mov (8|M0) r113.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r120.1<2>:ud r113.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
        mov (8|M0) r120.0<2>:ud r109.0<1;1,0>:ud {I@1}
        send.ugm (8|M0) r60 r120 null:0 0x0 0x04804580 {A@1,$3}
(W)     add (1|M0) r6.4<1>:ud r3.7<0;1,0>:ud 48:ud
(W)     add (1|M0) r3.7<1>:ud r3.7<0;1,0>:ud 176:ud
Lpanel:
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r5.1<0;1,0>:ud 0:ud {I@1}
(W&f0.0) jmpi Lcopy
        add (8|M0) r108.0<1>:ud r4.0<1;1,0>:ud r6.4<0;1,0>:ud {I@1}
        addc (8|M0) r109.0<1>:ud r108.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
        mov (8|M0) r113.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r122.1<2>:ud r113.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
        mov (8|M0) r122.0<2>:ud r109.0<1;1,0>:ud {I@1}
        send.ugm (8|M0) r68 r122 null:0 0x0 0x04804580 {A@1,$4}
(W)     add (1|M0) r6.4<1>:ud r6.4<0;1,0>:ud 32:ud
Lcopy:
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.0<0;1,0>:ud 12:ud {I@1}
(W&f0.0) jmpi Ldecode
(W)     add (1|M0) r124.0<1>:ud r3.5<0;1,0>:ud r6.2<0;1,0>:ud
(W)     add (1|M0) r125.0<1>:ud r3.5<0;1,0>:ud r6.3<0;1,0>:ud
(W)     add (1|M0) r126.0<1>:ud r124.0<0;1,0>:ud 256:ud {I@2}
        mov (8|M0) r92.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r93.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r94.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r95.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r96.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r97.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r98.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r99.0<1>:ud 0x3c003c00:ud
        sync.allwr ($0,$1)
(W)     send.slm (1|M0) null r124 r76:8 0x0 0x0200E704 {A@1,$5}
(W)     send.slm (1|M0) null r126 r84:8 0x0 0x0200E704 {A@1,$6}
        dpas.8x8 (8|M0) r100:f null:f r92:hf r76.0:hf {$7}
        dpas.8x8 (8|M0) r100:f r100:f r92:hf r84.0:hf {$7}
        sync.nop null {$7.dst}
        mov (1|M0) r108.0<1>:f r100.0<0;1,0>:f
        mov (1|M0) r108.1<1>:f r101.0<0;1,0>:f
        mov (1|M0) r108.2<1>:f r102.0<0;1,0>:f
        mov (1|M0) r108.3<1>:f r103.0<0;1,0>:f
        mov (1|M0) r108.4<1>:f r104.0<0;1,0>:f
        mov (1|M0) r108.5<1>:f r105.0<0;1,0>:f
        mov (1|M0) r108.6<1>:f r106.0<0;1,0>:f
        mov (1|M0) r108.7<1>:f r107.0<0;1,0>:f
(W)     send.slm (1|M0) null r125 r108:1 0x0 0x0200C504 {A@1,$8}
Ldecode:
// Signal after publishing the activation tiles. Decode the weights while
// the other subgroups arrive, then wait before reading the shared tiles.
(W)     send.slm (1|M0) r109 r0 null:0 0x0 0x0210001F {A@1,$0}
(W)     mov (8|M0) null<1>:ud r109.0<1;1,0>:ud {$0.dst}
(W)     send.gtwy (1|M0) null r7 null:0 0x0 0x02000004 {A@1,$1}

// The first four scales and minima use the low six bits of each byte.
// The other four combine the remaining two bits with the last header word.
(W)     and (1|M0) r5.2<1>:ud r5.0<0;1,0>:ud 3:ud
(W)     shl (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud 2:ud
(W)     shl (1|M0) r5.2<1>:ud r5.2<0;1,0>:ud 3:ud {I@2}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r5.0<0;1,0>:ud 4:ud {I@1}
        sync.allwr ($2)
        shr (8|M0) r111.0<1>:ud r57.0<1;1,0>:ud r5.2<0;1,0>:ud {I@1}
        shr (8|M0) r110.0<1>:ud r58.0<1;1,0>:ud r5.2<0;1,0>:ud
(W&f0.0) jmpi Ldirect
        shr (8|M0) r109.0<1>:ud r59.0<1;1,0>:ud r5.2<0;1,0>:ud
        shr (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud 2:ud {I@3}
        shr (8|M0) r110.0<1>:ud r110.0<1;1,0>:ud 2:ud {I@3}
        and (8|M0) r113.0<1>:ud r109.0<1;1,0>:ud 15:ud {I@3}
        shr (8|M0) r109.0<1>:ud r109.0<1;1,0>:ud 4:ud
        and (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud 48:ud {I@4}
        and (8|M0) r110.0<1>:ud r110.0<1;1,0>:ud 48:ud {I@4}
        and (8|M0) r109.0<1>:ud r109.0<1;1,0>:ud 15:ud {I@3}
        or (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r113.0<1;1,0>:ud {I@3}
        or (8|M0) r110.0<1>:ud r110.0<1;1,0>:ud r109.0<1;1,0>:ud {I@2}
Ldirect:
        and (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud 63:ud {I@1}
        and (8|M0) r110.0<1>:ud r110.0<1;1,0>:ud 63:ud {I@2}
        mov (8|M0) r114.0<1>:f r56.0<2;1,0>:hf
        shr (8|M0) r115.0<1>:ud r56.0<1;1,0>:ud 16:uw
        mov (8|M0) r115.0<1>:f -r115.0<2;1,0>:hf {I@1}
        mov (8|M0) r111.0<1>:f r111.0<1;1,0>:ud {A@2}
        mov (8|M0) r110.0<1>:f r110.0<1;1,0>:ud {A@2}
        mul (8|M0) r114.0<1>:f r114.0<1;1,0>:f r111.0<1;1,0>:f {A@2}
        mul (8|M0) r115.0<1>:f r115.0<1;1,0>:f r110.0<1;1,0>:f {A@2}
        sync.allrd ($5,$6,$8)
        sync.allwr ($3,$4)
        shr (8|M0) r92.0<1>:ud r60.0<1;1,0>:ud r5.0<0;1,0>:ud
        shr (8|M0) r93.0<1>:ud r61.0<1;1,0>:ud r5.0<0;1,0>:ud
        shr (8|M0) r94.0<1>:ud r62.0<1;1,0>:ud r5.0<0;1,0>:ud
        shr (8|M0) r95.0<1>:ud r63.0<1;1,0>:ud r5.0<0;1,0>:ud
        shr (8|M0) r96.0<1>:ud r64.0<1;1,0>:ud r5.0<0;1,0>:ud
        shr (8|M0) r97.0<1>:ud r65.0<1;1,0>:ud r5.0<0;1,0>:ud
        shr (8|M0) r98.0<1>:ud r66.0<1;1,0>:ud r5.0<0;1,0>:ud
        shr (8|M0) r99.0<1>:ud r67.0<1;1,0>:ud r5.0<0;1,0>:ud
        shr (8|M0) r100.0<1>:ud r68.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r101.0<1>:ud r69.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r102.0<1>:ud r70.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r103.0<1>:ud r71.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r104.0<1>:ud r72.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r105.0<1>:ud r73.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r106.0<1>:ud r74.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r107.0<1>:ud r75.0<1;1,0>:ud r5.1<0;1,0>:ud
        sync.nop null {A@1}
        shl (8|M0) r92.0<1>:ud r92.0<1;1,0>:ud 4:ud
        shl (8|M0) r93.0<1>:ud r93.0<1;1,0>:ud 4:ud
        shl (8|M0) r94.0<1>:ud r94.0<1;1,0>:ud 4:ud
        shl (8|M0) r95.0<1>:ud r95.0<1;1,0>:ud 4:ud
        shl (8|M0) r96.0<1>:ud r96.0<1;1,0>:ud 4:ud
        shl (8|M0) r97.0<1>:ud r97.0<1;1,0>:ud 4:ud
        shl (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud 4:ud
        shl (8|M0) r99.0<1>:ud r99.0<1;1,0>:ud 4:ud
        sync.nop null {A@1}
        and (8|M0) r92.0<1>:ud r92.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r93.0<1>:ud r93.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r94.0<1>:ud r94.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r95.0<1>:ud r95.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r96.0<1>:ud r96.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r97.0<1>:ud r97.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r99.0<1>:ud r99.0<1;1,0>:ud 0x10101010:ud
        sync.nop null {I@1}
        bfn.0xF8 (8|M0) r92.0<1>:ud r100.0<1;0>:ud r5.5<0;0>:ud r92.0<1>:ud
        bfn.0xF8 (8|M0) r93.0<1>:ud r101.0<1;0>:ud r5.5<0;0>:ud r93.0<1>:ud
        bfn.0xF8 (8|M0) r94.0<1>:ud r102.0<1;0>:ud r5.5<0;0>:ud r94.0<1>:ud
        bfn.0xF8 (8|M0) r95.0<1>:ud r103.0<1;0>:ud r5.5<0;0>:ud r95.0<1>:ud
        bfn.0xF8 (8|M0) r96.0<1>:ud r104.0<1;0>:ud r5.5<0;0>:ud r96.0<1>:ud
        bfn.0xF8 (8|M0) r97.0<1>:ud r105.0<1;0>:ud r5.5<0;0>:ud r97.0<1>:ud
        bfn.0xF8 (8|M0) r98.0<1>:ud r106.0<1;0>:ud r5.5<0;0>:ud r98.0<1>:ud
        bfn.0xF8 (8|M0) r99.0<1>:ud r107.0<1;0>:ud r5.5<0;0>:ud r99.0<1>:ud
// Multiplying by 257 separates the two bytes of each pair. The exact
// FP16 subtraction removes the exponent bias after masking both mantissas.
        sync.nop null {I@1}
        mul (8|M0) r76.0<1>:ud r92.0<2;1,0>:uw 257:uw
        mul (8|M0) r77.0<1>:ud r92.1<2;1,0>:uw 257:uw
        mul (8|M0) r78.0<1>:ud r93.0<2;1,0>:uw 257:uw
        mul (8|M0) r79.0<1>:ud r93.1<2;1,0>:uw 257:uw
        mul (8|M0) r80.0<1>:ud r94.0<2;1,0>:uw 257:uw
        mul (8|M0) r81.0<1>:ud r94.1<2;1,0>:uw 257:uw
        mul (8|M0) r82.0<1>:ud r95.0<2;1,0>:uw 257:uw
        mul (8|M0) r83.0<1>:ud r95.1<2;1,0>:uw 257:uw
        mul (8|M0) r84.0<1>:ud r96.0<2;1,0>:uw 257:uw
        mul (8|M0) r85.0<1>:ud r96.1<2;1,0>:uw 257:uw
        mul (8|M0) r86.0<1>:ud r97.0<2;1,0>:uw 257:uw
        mul (8|M0) r87.0<1>:ud r97.1<2;1,0>:uw 257:uw
        mul (8|M0) r88.0<1>:ud r98.0<2;1,0>:uw 257:uw
        mul (8|M0) r89.0<1>:ud r98.1<2;1,0>:uw 257:uw
        mul (8|M0) r90.0<1>:ud r99.0<2;1,0>:uw 257:uw
        mul (8|M0) r91.0<1>:ud r99.1<2;1,0>:uw 257:uw
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r76.0<1>:ud r76.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r77.0<1>:ud r77.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r78.0<1>:ud r78.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r79.0<1>:ud r79.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r80.0<1>:ud r80.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r81.0<1>:ud r81.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r82.0<1>:ud r82.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r83.0<1>:ud r83.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r84.0<1>:ud r84.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r85.0<1>:ud r85.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r86.0<1>:ud r86.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r87.0<1>:ud r87.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r88.0<1>:ud r88.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r89.0<1>:ud r89.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r90.0<1>:ud r90.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r91.0<1>:ud r91.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        sync.nop null {A@1}
        add (8|M0) r76.0<1>:hf r76.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r76.8<1>:hf r76.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r77.0<1>:hf r77.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r77.8<1>:hf r77.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r78.0<1>:hf r78.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r78.8<1>:hf r78.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r79.0<1>:hf r79.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r79.8<1>:hf r79.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r80.0<1>:hf r80.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r80.8<1>:hf r80.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r81.0<1>:hf r81.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r81.8<1>:hf r81.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r82.0<1>:hf r82.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r82.8<1>:hf r82.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r83.0<1>:hf r83.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r83.8<1>:hf r83.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r84.0<1>:hf r84.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r84.8<1>:hf r84.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r85.0<1>:hf r85.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r85.8<1>:hf r85.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r86.0<1>:hf r86.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r86.8<1>:hf r86.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r87.0<1>:hf r87.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r87.8<1>:hf r87.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r88.0<1>:hf r88.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r88.8<1>:hf r88.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r89.0<1>:hf r89.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r89.8<1>:hf r89.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r90.0<1>:hf r90.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r90.8<1>:hf r90.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r91.0<1>:hf r91.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r91.8<1>:hf r91.8<1;1,0>:hf -1024.0:hf
(W)     sync.bar null

// Logical and hardware SIMD8 coincide. Lane l reads word token*8+l,
// so the eight channel pairs of each token span consecutive SLM banks.
        sync.nop null {A@1}
// Preserve the four DPAS operations in order, followed by the scale
// and minimum FMAs. The next step writes the opposite buffer, so its
// barrier also protects this step's reads from reuse two steps later.
// Token tile 0
(W)     add (1|M0) r116.0<1>:ud r3.5<0;1,0>:ud 0:ud
(W)     add (1|M0) r117.0<1>:ud r3.5<0;1,0>:ud 256:ud
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 3072:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 3328:ud
(W)     add (1|M0) r120.0<1>:ud r3.5<0;1,0>:ud 6144:ud
(W)     send.slm (1|M0) r92 r116 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r117 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r120 null:0 0x0 0x0220D500 {$6}
        sync.allwr ($2,$3)
        sync.allrd ($6)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {$8.dst}
(W)     send.slm (1|M0) r92 r110 null:0 0x0 0x0280F500 {$4}
(W)     send.slm (1|M0) r100 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($4,$5)
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.allwr ($6)
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
        sync.nop null {$8.dst}
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r11.0<1>:f r11.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r12.0<1>:f r12.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r13.0<1>:f r13.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r14.0<1>:f r14.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r15.0<1>:f r15.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r115.0<1;0>:f r108.0<0>:f {A@1}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r115.0<1;0>:f r108.1<0>:f
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r115.0<1;0>:f r108.2<0>:f
        mad (8|M0) r11.0<1>:f r11.0<1;0>:f r115.0<1;0>:f r108.3<0>:f
        mad (8|M0) r12.0<1>:f r12.0<1;0>:f r115.0<1;0>:f r108.4<0>:f
        mad (8|M0) r13.0<1>:f r13.0<1;0>:f r115.0<1;0>:f r108.5<0>:f
        mad (8|M0) r14.0<1>:f r14.0<1;0>:f r115.0<1;0>:f r108.6<0>:f
        mad (8|M0) r15.0<1>:f r15.0<1;0>:f r115.0<1;0>:f r108.7<0>:f
        sync.nop null {A@1}
// Token tile 1
(W)     add (1|M0) r116.0<1>:ud r3.5<0;1,0>:ud 512:ud
(W)     add (1|M0) r117.0<1>:ud r3.5<0;1,0>:ud 768:ud
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 3584:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 3840:ud
(W)     add (1|M0) r120.0<1>:ud r3.5<0;1,0>:ud 6208:ud
(W)     send.slm (1|M0) r92 r116 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r117 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r120 null:0 0x0 0x0220D500 {$6}
        sync.allwr ($2,$3)
        sync.allrd ($6)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {$8.dst}
(W)     send.slm (1|M0) r92 r110 null:0 0x0 0x0280F500 {$4}
(W)     send.slm (1|M0) r100 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($4,$5)
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.allwr ($6)
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
        sync.nop null {$8.dst}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r115.0<1;0>:f r108.0<0>:f {A@1}
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r115.0<1;0>:f r108.1<0>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r115.0<1;0>:f r108.2<0>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r115.0<1;0>:f r108.3<0>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r115.0<1;0>:f r108.4<0>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r115.0<1;0>:f r108.5<0>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r115.0<1;0>:f r108.6<0>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r115.0<1;0>:f r108.7<0>:f
        sync.nop null {A@1}
// Token tile 2
(W)     add (1|M0) r116.0<1>:ud r3.5<0;1,0>:ud 1024:ud
(W)     add (1|M0) r117.0<1>:ud r3.5<0;1,0>:ud 1280:ud
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 4096:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 4352:ud
(W)     add (1|M0) r120.0<1>:ud r3.5<0;1,0>:ud 6272:ud
(W)     send.slm (1|M0) r92 r116 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r117 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r120 null:0 0x0 0x0220D500 {$6}
        sync.allwr ($2,$3)
        sync.allrd ($6)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {$8.dst}
(W)     send.slm (1|M0) r92 r110 null:0 0x0 0x0280F500 {$4}
(W)     send.slm (1|M0) r100 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($4,$5)
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.allwr ($6)
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
        sync.nop null {$8.dst}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r115.0<1;0>:f r108.0<0>:f {A@1}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r115.0<1;0>:f r108.1<0>:f
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r115.0<1;0>:f r108.2<0>:f
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r115.0<1;0>:f r108.3<0>:f
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r115.0<1;0>:f r108.4<0>:f
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r115.0<1;0>:f r108.5<0>:f
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r115.0<1;0>:f r108.6<0>:f
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r115.0<1;0>:f r108.7<0>:f
        sync.nop null {A@1}
// Token tile 3
(W)     add (1|M0) r116.0<1>:ud r3.5<0;1,0>:ud 1536:ud
(W)     add (1|M0) r117.0<1>:ud r3.5<0;1,0>:ud 1792:ud
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 4608:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 4864:ud
(W)     add (1|M0) r120.0<1>:ud r3.5<0;1,0>:ud 6336:ud
(W)     send.slm (1|M0) r92 r116 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r117 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r120 null:0 0x0 0x0220D500 {$6}
        sync.allwr ($2,$3)
        sync.allrd ($6)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {$8.dst}
(W)     send.slm (1|M0) r92 r110 null:0 0x0 0x0280F500 {$4}
(W)     send.slm (1|M0) r100 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($4,$5)
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.allwr ($6)
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
        sync.nop null {$8.dst}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r115.0<1;0>:f r108.0<0>:f {A@1}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r115.0<1;0>:f r108.1<0>:f
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r115.0<1;0>:f r108.2<0>:f
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r115.0<1;0>:f r108.3<0>:f
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r115.0<1;0>:f r108.4<0>:f
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r115.0<1;0>:f r108.5<0>:f
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r115.0<1;0>:f r108.6<0>:f
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r115.0<1;0>:f r108.7<0>:f
        sync.nop null {A@1}
// Token tile 4
(W)     add (1|M0) r116.0<1>:ud r3.5<0;1,0>:ud 2048:ud
(W)     add (1|M0) r117.0<1>:ud r3.5<0;1,0>:ud 2304:ud
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 5120:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 5376:ud
(W)     add (1|M0) r120.0<1>:ud r3.5<0;1,0>:ud 6400:ud
(W)     send.slm (1|M0) r92 r116 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r117 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r120 null:0 0x0 0x0220D500 {$6}
        sync.allwr ($2,$3)
        sync.allrd ($6)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {$8.dst}
(W)     send.slm (1|M0) r92 r110 null:0 0x0 0x0280F500 {$4}
(W)     send.slm (1|M0) r100 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($4,$5)
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.allwr ($6)
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
        sync.nop null {$8.dst}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r115.0<1;0>:f r108.0<0>:f {A@1}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r115.0<1;0>:f r108.1<0>:f
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r115.0<1;0>:f r108.2<0>:f
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r115.0<1;0>:f r108.3<0>:f
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r115.0<1;0>:f r108.4<0>:f
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r115.0<1;0>:f r108.5<0>:f
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r115.0<1;0>:f r108.6<0>:f
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r115.0<1;0>:f r108.7<0>:f
        sync.nop null {A@1}
// Token tile 5
(W)     add (1|M0) r116.0<1>:ud r3.5<0;1,0>:ud 2560:ud
(W)     add (1|M0) r117.0<1>:ud r3.5<0;1,0>:ud 2816:ud
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 5632:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 5888:ud
(W)     add (1|M0) r120.0<1>:ud r3.5<0;1,0>:ud 6464:ud
(W)     send.slm (1|M0) r92 r116 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r117 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r120 null:0 0x0 0x0220D500 {$6}
        sync.allwr ($2,$3)
        sync.allrd ($6)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {$8.dst}
(W)     send.slm (1|M0) r92 r110 null:0 0x0 0x0280F500 {$4}
(W)     send.slm (1|M0) r100 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($4,$5)
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.allwr ($6)
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
        sync.nop null {$8.dst}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r115.0<1;0>:f r108.0<0>:f {A@1}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r115.0<1;0>:f r108.1<0>:f
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r115.0<1;0>:f r108.2<0>:f
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r115.0<1;0>:f r108.3<0>:f
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r115.0<1;0>:f r108.4<0>:f
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r115.0<1;0>:f r108.5<0>:f
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r115.0<1;0>:f r108.6<0>:f
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r115.0<1;0>:f r108.7<0>:f
(W)     add (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 1:ud
(W)     xor (1|M0) r3.5<1>:ud r3.5<0;1,0>:ud 6528:ud
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.4<0;1,0>:ud r3.3<0;1,0>:ud {I@2}
(W&f0.0) jmpi Lstep

// One eight-row block per live token. Address arithmetic stays A64.
(W)     mul (1|M0) r5.0<1>:ud r3.1<0;1,0>:ud r2.4<0;1,0>:uw
(W)     shl (1|M0) r5.1<1>:ud r2.2<0;1,0>:ud 2:ud
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r3.2<0;1,0>:ud {I@2}
(W)     shl (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 2:ud {I@1}
(W)     add (1|M0) r5.2<1>:ud r2.0<0;1,0>:ud -r3.1<0;1,0>:d
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 0:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r8:1 0x0 0x0200B784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 1:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r9:1 0x0 0x0200B784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 2:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r10:1 0x0 0x0200B784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 3:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r11:1 0x0 0x0200B784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 4:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r12:1 0x0 0x0200B784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 5:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r13:1 0x0 0x0200B784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 6:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r14:1 0x0 0x0200B784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 7:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r15:1 0x0 0x0200B784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 8:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$0.src}
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r16:1 0x0 0x0200B784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 9:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$1.src}
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r17:1 0x0 0x0200B784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 10:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$2.src}
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r18:1 0x0 0x0200B784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 11:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$3.src}
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r19:1 0x0 0x0200B784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 12:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$4.src}
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r20:1 0x0 0x0200B784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 13:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$5.src}
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r21:1 0x0 0x0200B784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 14:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$6.src}
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r22:1 0x0 0x0200B784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 15:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$7.src}
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r23:1 0x0 0x0200B784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 16:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$0.src}
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r24:1 0x0 0x0200B784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 17:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$1.src}
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r25:1 0x0 0x0200B784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 18:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$2.src}
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r26:1 0x0 0x0200B784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 19:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$3.src}
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r27:1 0x0 0x0200B784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 20:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$4.src}
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r28:1 0x0 0x0200B784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 21:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$5.src}
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r29:1 0x0 0x0200B784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 22:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$6.src}
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r30:1 0x0 0x0200B784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 23:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$7.src}
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r31:1 0x0 0x0200B784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 24:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$0.src}
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r32:1 0x0 0x0200B784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 25:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$1.src}
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r33:1 0x0 0x0200B784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 26:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$2.src}
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r34:1 0x0 0x0200B784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 27:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$3.src}
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r35:1 0x0 0x0200B784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 28:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$4.src}
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r36:1 0x0 0x0200B784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 29:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$5.src}
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r37:1 0x0 0x0200B784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 30:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$6.src}
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r38:1 0x0 0x0200B784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 31:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$7.src}
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r39:1 0x0 0x0200B784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 32:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$0.src}
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r40:1 0x0 0x0200B784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 33:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$1.src}
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r41:1 0x0 0x0200B784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 34:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$2.src}
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r42:1 0x0 0x0200B784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 35:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$3.src}
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r43:1 0x0 0x0200B784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 36:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$4.src}
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r44:1 0x0 0x0200B784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 37:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$5.src}
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r45:1 0x0 0x0200B784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 38:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$6.src}
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r46:1 0x0 0x0200B784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 39:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$7.src}
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r47:1 0x0 0x0200B784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 40:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$0.src}
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r48:1 0x0 0x0200B784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 41:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$1.src}
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r49:1 0x0 0x0200B784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 42:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$2.src}
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r50:1 0x0 0x0200B784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 43:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$3.src}
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r51:1 0x0 0x0200B784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 44:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$4.src}
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r52:1 0x0 0x0200B784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 45:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$5.src}
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r53:1 0x0 0x0200B784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 46:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$6.src}
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r54:1 0x0 0x0200B784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 47:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.nop null {$7.src}
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r55:1 0x0 0x0200B784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
Ldone:
(W)     send.gtwy (1|M0) null r112 null:0 0x0 0x02000010 {EOT,A@1}
