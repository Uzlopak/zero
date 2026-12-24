// Each SIMD8 subgroup accumulates 64 tokens across two sets of eight rows.
// r8..55 and r128..207 hold alternating FP32 row tiles for each token.
// r56..67 and r208..219 cache the headers and fifth bits. The two sets of
// eight decoded rows occupy r76..91 and r228..243. Their products land in
// r116..123 and r244..251. r68..75 and r220..227 hold FP16 errors.
L0:
(W)     mov (8|M0) r126.0<1>:ud 0x0:ud
(W)     and (1|M0) r126.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r126.2<1>:ud r126.2<0;1,0>:ud 0x0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r126 null:0 0x0 0x021842FD {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0) r255.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (1|M0) r3.0<1>:ud r0.8<0;1,0>:ub
(W)     mul (1|M0) r3.1<1>:ud r0.1<0;1,0>:ud 64:uw
(W)     shl (1|M0) r3.2<1>:ud r0.6<0;1,0>:ud 8:ud
(W)     shl (1|M0) r5.0<1>:ud r3.0<0;1,0>:ud 4:ud {I@3}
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
// A final 128-row half-group still needs every subgroup at the barrier.
// Give inactive subgroups valid weight addresses and skip their stores.
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.2<0;1,0>:ud r2.2<0;1,0>:ud
(W&~f0.0) jmpi Lin
        mov (8|M0) r4.0<1>:ud 0:ud
Lin:
        mul (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud r5.0<0;1,0>:uw {I@1}
(W)     shl (1|M0) r127.4<1>:ud r5.0<0;1,0>:ud 3:ud {I@1}
        add (8|M0) r254.0<1>:ud r4.0<1;1,0>:ud r127.4<0;1,0>:ud {I@1}
(W)     mov (1|M0) r3.4<1>:ud 0:ud
(W)     mov (1|M0) r3.5<1>:ud 0:ud
(W)     mov (1|M0) r3.7<1>:ud 0:ud
(W)     add (1|M0) r5.0<1>:ud r2.0<0;1,0>:ud -1:d
(W)     shr (1|M0) r5.1<1>:ud r3.1<0;1,0>:ud 3:ud
(W)     shr (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 3:ud {I@2}
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r3.0<0;1,0>:ud 8:ud {I@1}
(W)     add (1|M0) r5.2<1>:ud r3.0<0;1,0>:ud -8:d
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
(W)     add (1|M0) r6.3<1>:ud r6.3<0;1,0>:ud 8192:ud {I@1}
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
        mov (8|M0) r128.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r129.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r130.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r131.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r132.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r133.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r134.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r135.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r136.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r137.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r138.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r139.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r140.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r141.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r142.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r143.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r144.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r145.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r146.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r147.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r148.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r149.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r150.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r151.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r152.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r153.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r154.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r155.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r156.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r157.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r158.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r159.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r160.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r161.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r162.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r163.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r164.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r165.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r166.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r167.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r168.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r169.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r170.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r171.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r172.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r173.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r174.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r175.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r176.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r177.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r178.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r179.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r180.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r181.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r182.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r183.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r184.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r185.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r186.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r187.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r188.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r189.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r190.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r191.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r192.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r193.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r194.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r195.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r196.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r197.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r198.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r199.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r200.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r201.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r202.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r203.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r204.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r205.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r206.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r207.0<1>:f 0.0:f {Compacted}
(W)     addc (1|M0) r110.0<1>:ud r3.6<0;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r110.1<1>:ud r113.0<0;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r127.0<1>:ud r3.6<0;1,0>:ud 256:ud
(W)     send.ugm (1|M0) r76 r110 null:0 0x0 0x0280F580 {A@1,$0}
(W)     addc (1|M0) r111.0<1>:ud r127.0<0;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r111.1<1>:ud r113.0<0;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r84 r111 null:0 0x0 0x0280F580 {A@1,$1}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud 512:ud
Lstep:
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
        send.ugm (8|M0) r56 r118 null:0 0x0 0x04483580 {A@1,$2}
        add (8|M0) r108.0<1>:ud r108.0<1;1,0>:ud 16:ud
        addc (8|M0) r109.0<1>:ud r108.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
        mov (8|M0) r113.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r120.1<2>:ud r113.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
        mov (8|M0) r120.0<2>:ud r109.0<1;1,0>:ud {I@1}
        send.ugm (8|M0) r60 r120 null:0 0x0 0x04884580 {A@1,$3}
        sync.nop null {A@1}
        add (8|M0) r108.0<1>:ud r254.0<1;1,0>:ud r3.7<0;1,0>:ud
        addc (8|M0) r109.0<1>:ud r108.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
        mov (8|M0) r113.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r92.1<2>:ud r113.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
        mov (8|M0) r92.0<2>:ud r109.0<1;1,0>:ud {I@1}
        send.ugm (8|M0) r208 r92 null:0 0x0 0x04483580 {A@1,$9}
        add (8|M0) r108.0<1>:ud r108.0<1;1,0>:ud 16:ud
        addc (8|M0) r109.0<1>:ud r108.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
        mov (8|M0) r113.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r94.1<2>:ud r113.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
        mov (8|M0) r94.0<2>:ud r109.0<1;1,0>:ud {I@1}
        send.ugm (8|M0) r212 r94 null:0 0x0 0x04884580 {A@1,$10}
(W)     add (1|M0) r6.4<1>:ud r3.7<0;1,0>:ud 48:ud
(W)     add (1|M0) r3.7<1>:ud r3.7<0;1,0>:ud 176:ud
Lpanel:
// Load the same 32 bytes per row twice, advancing only after the high
// nibbles. Reusing the decode registers frees two GRF ranges for SLM reads.
        add (8|M0) r108.0<1>:ud r4.0<1;1,0>:ud r6.4<0;1,0>:ud {I@1}
        addc (8|M0) r109.0<1>:ud r108.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
        mov (8|M0) r113.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r122.1<2>:ud r113.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
        mov (8|M0) r122.0<2>:ud r109.0<1;1,0>:ud {I@1}
        send.ugm (8|M0) r228 r122 null:0 0x0 0x04884580 {A@1,$4}
        sync.nop null {A@1}
        add (8|M0) r108.0<1>:ud r254.0<1;1,0>:ud r6.4<0;1,0>:ud {I@1}
        addc (8|M0) r109.0<1>:ud r108.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
        mov (8|M0) r113.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r96.1<2>:ud r113.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
        mov (8|M0) r96.0<2>:ud r109.0<1;1,0>:ud {I@1}
        send.ugm (8|M0) r236 r96 null:0 0x0 0x04884580 {A@1,$11}
(W)     shl (1|M0) r5.7<1>:ud r5.1<0;1,0>:ud 5:w
(W)     add (1|M0) r6.4<1>:ud r6.4<0;1,0>:ud r5.7<0;1,0>:ud {I@1}
Lcopy:
// The first eight subgroups copy values and the other eight copy errors.
// Wait for the second set of weight loads to consume r92..97 before reuse.
(W)     add (1|M0) r124.0<1>:ud r3.5<0;1,0>:ud r6.2<0;1,0>:ud
(W)     add (1|M0) r125.0<1>:ud r3.5<0;1,0>:ud r6.3<0;1,0>:ud
(W)     add (1|M0) r126.0<1>:ud r124.0<0;1,0>:ud 256:ud {I@2}
        sync.allrd ($9,$10,$11)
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
// Signal after publishing the activation tiles. Decode the weights while
// the other subgroups arrive, then wait before reading the shared tiles.
(W)     send.slm (1|M0) r109 r0 null:0 0x0 0x0210001F {A@1,$0}
(W)     mov (8|M0) null<1>:ud r109.0<1;1,0>:ud {$0.dst}
(W)     send.gtwy (1|M0) null r7 null:0 0x0 0x02000004 {A@1,$1}
// The first four scales and minima use the low six bits of each byte.
// The other four combine the remaining two bits with the last header word.
// Rotating right by (j - 4) mod 32 puts bit j of every byte in bit 4.
// Mask after rotation so bits from neighboring bytes cannot contribute.
(W)     add (1|M0) r5.6<1>:ud r5.0<0;1,0>:ud 28:ud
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
        ror (8|M0) r92.0<1>:ud r60.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r93.0<1>:ud r61.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r94.0<1>:ud r62.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r95.0<1>:ud r63.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r96.0<1>:ud r64.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r97.0<1>:ud r65.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r98.0<1>:ud r66.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r99.0<1>:ud r67.0<1;1,0>:ud r5.6<0;1,0>:ud
        shr (8|M0) r100.0<1>:ud r228.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r101.0<1>:ud r229.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r102.0<1>:ud r230.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r103.0<1>:ud r231.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r104.0<1>:ud r232.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r105.0<1>:ud r233.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r106.0<1>:ud r234.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r107.0<1>:ud r235.0<1;1,0>:ud r5.1<0;1,0>:ud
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
        sync.nop null {A@1}
// Decode rows 8..15 with the same scale index and nibble selection.
        sync.allwr ($9)
        shr (8|M0) r111.0<1>:ud r209.0<1;1,0>:ud r5.2<0;1,0>:ud {I@1}
        shr (8|M0) r110.0<1>:ud r210.0<1;1,0>:ud r5.2<0;1,0>:ud
(W&f0.0) jmpi Lother
        shr (8|M0) r109.0<1>:ud r211.0<1;1,0>:ud r5.2<0;1,0>:ud
        shr (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud 2:ud {I@3}
        shr (8|M0) r110.0<1>:ud r110.0<1;1,0>:ud 2:ud {I@3}
        and (8|M0) r113.0<1>:ud r109.0<1;1,0>:ud 15:ud {I@3}
        shr (8|M0) r109.0<1>:ud r109.0<1;1,0>:ud 4:ud
        and (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud 48:ud {I@4}
        and (8|M0) r110.0<1>:ud r110.0<1;1,0>:ud 48:ud {I@4}
        and (8|M0) r109.0<1>:ud r109.0<1;1,0>:ud 15:ud {I@3}
        or (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r113.0<1;1,0>:ud {I@3}
        or (8|M0) r110.0<1>:ud r110.0<1;1,0>:ud r109.0<1;1,0>:ud {I@2}
Lother:
        and (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud 63:ud {I@1}
        and (8|M0) r110.0<1>:ud r110.0<1;1,0>:ud 63:ud {I@2}
        mov (8|M0) r252.0<1>:f r208.0<2;1,0>:hf
        shr (8|M0) r253.0<1>:ud r208.0<1;1,0>:ud 16:uw
        mov (8|M0) r253.0<1>:f -r253.0<2;1,0>:hf {I@1}
        mov (8|M0) r111.0<1>:f r111.0<1;1,0>:ud {A@2}
        mov (8|M0) r110.0<1>:f r110.0<1;1,0>:ud {A@2}
        mul (8|M0) r252.0<1>:f r252.0<1;1,0>:f r111.0<1;1,0>:f {A@2}
        mul (8|M0) r253.0<1>:f r253.0<1;1,0>:f r110.0<1;1,0>:f {A@2}
        sync.allrd ($5,$6,$8)
        sync.allwr ($10,$11)
        ror (8|M0) r92.0<1>:ud r212.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r93.0<1>:ud r213.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r94.0<1>:ud r214.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r95.0<1>:ud r215.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r96.0<1>:ud r216.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r97.0<1>:ud r217.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r98.0<1>:ud r218.0<1;1,0>:ud r5.6<0;1,0>:ud
        ror (8|M0) r99.0<1>:ud r219.0<1;1,0>:ud r5.6<0;1,0>:ud
        shr (8|M0) r100.0<1>:ud r236.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r101.0<1>:ud r237.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r102.0<1>:ud r238.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r103.0<1>:ud r239.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r104.0<1>:ud r240.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r105.0<1>:ud r241.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r106.0<1>:ud r242.0<1;1,0>:ud r5.1<0;1,0>:ud
        shr (8|M0) r107.0<1>:ud r243.0<1;1,0>:ud r5.1<0;1,0>:ud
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
        mul (8|M0) r228.0<1>:ud r92.0<2;1,0>:uw 257:uw
        mul (8|M0) r229.0<1>:ud r92.1<2;1,0>:uw 257:uw
        mul (8|M0) r230.0<1>:ud r93.0<2;1,0>:uw 257:uw
        mul (8|M0) r231.0<1>:ud r93.1<2;1,0>:uw 257:uw
        mul (8|M0) r232.0<1>:ud r94.0<2;1,0>:uw 257:uw
        mul (8|M0) r233.0<1>:ud r94.1<2;1,0>:uw 257:uw
        mul (8|M0) r234.0<1>:ud r95.0<2;1,0>:uw 257:uw
        mul (8|M0) r235.0<1>:ud r95.1<2;1,0>:uw 257:uw
        mul (8|M0) r236.0<1>:ud r96.0<2;1,0>:uw 257:uw
        mul (8|M0) r237.0<1>:ud r96.1<2;1,0>:uw 257:uw
        mul (8|M0) r238.0<1>:ud r97.0<2;1,0>:uw 257:uw
        mul (8|M0) r239.0<1>:ud r97.1<2;1,0>:uw 257:uw
        mul (8|M0) r240.0<1>:ud r98.0<2;1,0>:uw 257:uw
        mul (8|M0) r241.0<1>:ud r98.1<2;1,0>:uw 257:uw
        mul (8|M0) r242.0<1>:ud r99.0<2;1,0>:uw 257:uw
        mul (8|M0) r243.0<1>:ud r99.1<2;1,0>:uw 257:uw
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r228.0<1>:ud r228.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r229.0<1>:ud r229.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r230.0<1>:ud r230.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r231.0<1>:ud r231.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r232.0<1>:ud r232.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r233.0<1>:ud r233.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r234.0<1>:ud r234.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r235.0<1>:ud r235.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r236.0<1>:ud r236.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r237.0<1>:ud r237.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r238.0<1>:ud r238.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r239.0<1>:ud r239.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r240.0<1>:ud r240.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r241.0<1>:ud r241.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r242.0<1>:ud r242.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        bfn.0xF8 (8|M0) r243.0<1>:ud r243.0<1;0>:ud r5.3<0;0>:ud r5.4<0>:ud
        sync.nop null {A@1}
        add (8|M0) r228.0<1>:hf r228.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r228.8<1>:hf r228.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r229.0<1>:hf r229.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r229.8<1>:hf r229.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r230.0<1>:hf r230.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r230.8<1>:hf r230.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r231.0<1>:hf r231.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r231.8<1>:hf r231.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r232.0<1>:hf r232.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r232.8<1>:hf r232.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r233.0<1>:hf r233.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r233.8<1>:hf r233.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r234.0<1>:hf r234.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r234.8<1>:hf r234.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r235.0<1>:hf r235.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r235.8<1>:hf r235.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r236.0<1>:hf r236.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r236.8<1>:hf r236.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r237.0<1>:hf r237.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r237.8<1>:hf r237.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r238.0<1>:hf r238.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r238.8<1>:hf r238.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r239.0<1>:hf r239.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r239.8<1>:hf r239.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r240.0<1>:hf r240.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r240.8<1>:hf r240.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r241.0<1>:hf r241.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r241.8<1>:hf r241.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r242.0<1>:hf r242.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r242.8<1>:hf r242.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r243.0<1>:hf r243.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r243.8<1>:hf r243.8<1;1,0>:hf -1024.0:hf
(W)     sync.bar null
// Logical and hardware SIMD8 coincide. Lane l reads word token*8+l,
// so the eight channel pairs of each token span consecutive SLM banks.
        sync.nop null {A@1}
// Both eight-row products use the same SLM operands. Apply values then
// errors in the original DPAS order. Save the sum in r112 so r108..109
// can receive the next tile while scale and minimum FMAs run. Alternate
// SLM buffers so each barrier protects the previous step from overwrite.
(W)     add (1|M0) r124.0<1>:ud r3.5<0;1,0>:ud 0:ud
(W)     add (1|M0) r125.0<1>:ud r3.5<0;1,0>:ud 256:ud
(W)     add (1|M0) r126.0<1>:ud r3.5<0;1,0>:ud 8192:ud
(W)     send.slm (1|M0) r92 r124 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r125 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r126 null:0 0x0 0x0220D500 {$6}
// Once both value products have read r92..107, load the next tile there.
// Wait for $8 and update rows 0..7, then wait for $9 before replacing
// the shared error operands. Start the next value DPAS in r116..123
// while rows 8..15 use r244..251. Reuse r244..251 after their scale FMAs,
// keeping the current sum in r112 until the last minimum FMA.
// A product waits for the one it adds to, so the products of the two row
// sets alternate, and the sums of the previous tile fill the other gaps.
// Token tile 0
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 4096:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 4352:ud
(W)     send.slm (1|M0) r68 r110 null:0 0x0 0x0280F500 {A@1,$4}
(W)     send.slm (1|M0) r220 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($2,$3)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        dpas.8x8 (8|M0) r244:f null:f r228:hf r92.0:hf {$9}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r100.0:hf {$9}
        sync.allwr ($4,$5,$6)
        add (8|M0) r112.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
(W)     add (1|M0) r124.0<1>:ud r3.5<0;1,0>:ud 512:ud
(W)     add (1|M0) r125.0<1>:ud r3.5<0;1,0>:ud 768:ud
(W)     add (1|M0) r126.0<1>:ud r3.5<0;1,0>:ud 8256:ud
        sync.allrd ($8,$9)
(W)     send.slm (1|M0) r92 r124 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r125 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r126 null:0 0x0 0x0220D500 {$6}
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r68.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r228:hf r68.0:hf {$9}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r220.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r220.0:hf {$9}
        sync.allwr ($8)
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r12.0<1>:f r12.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r14.0<1>:f r14.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r115.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r115.0<1;0>:f r112.1<0>:f
        mad (8|M0) r12.0<1>:f r12.0<1;0>:f r115.0<1;0>:f r112.2<0>:f
        mad (8|M0) r14.0<1>:f r14.0<1;0>:f r115.0<1;0>:f r112.3<0>:f
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r115.0<1;0>:f r112.4<0>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r115.0<1;0>:f r112.5<0>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r115.0<1;0>:f r112.6<0>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r115.0<1;0>:f r112.7<0>:f
        sync.allwr ($9)
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 4608:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 4864:ud
(W)     send.slm (1|M0) r68 r110 null:0 0x0 0x0280F500 {A@1,$4}
(W)     send.slm (1|M0) r220 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($2,$3)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r252.0<1;0>:f r244.0<1>:f {A@1}
        mad (8|M0) r11.0<1>:f r11.0<1;0>:f r252.0<1;0>:f r245.0<1>:f
        mad (8|M0) r13.0<1>:f r13.0<1;0>:f r252.0<1;0>:f r246.0<1>:f
        mad (8|M0) r15.0<1>:f r15.0<1;0>:f r252.0<1;0>:f r247.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r252.0<1;0>:f r248.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r252.0<1;0>:f r249.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r252.0<1;0>:f r250.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r252.0<1;0>:f r251.0<1>:f
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r244:f null:f r228:hf r92.0:hf {$9}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r253.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r11.0<1>:f r11.0<1;0>:f r253.0<1;0>:f r112.1<0>:f
        mad (8|M0) r13.0<1>:f r13.0<1;0>:f r253.0<1;0>:f r112.2<0>:f
        mad (8|M0) r15.0<1>:f r15.0<1;0>:f r253.0<1;0>:f r112.3<0>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r253.0<1;0>:f r112.4<0>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r253.0<1;0>:f r112.5<0>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r253.0<1;0>:f r112.6<0>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r253.0<1;0>:f r112.7<0>:f
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r100.0:hf {$9}
// Token tile 1
        sync.allwr ($4,$5,$6)
        add (8|M0) r112.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
(W)     add (1|M0) r124.0<1>:ud r3.5<0;1,0>:ud 1024:ud
(W)     add (1|M0) r125.0<1>:ud r3.5<0;1,0>:ud 1280:ud
(W)     add (1|M0) r126.0<1>:ud r3.5<0;1,0>:ud 8320:ud
        sync.allrd ($8,$9)
(W)     send.slm (1|M0) r92 r124 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r125 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r126 null:0 0x0 0x0220D500 {$6}
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r68.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r228:hf r68.0:hf {$9}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r220.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r220.0:hf {$9}
        sync.allwr ($8)
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r115.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r115.0<1;0>:f r112.1<0>:f
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r115.0<1;0>:f r112.2<0>:f
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r115.0<1;0>:f r112.3<0>:f
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r115.0<1;0>:f r112.4<0>:f
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r115.0<1;0>:f r112.5<0>:f
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r115.0<1;0>:f r112.6<0>:f
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r115.0<1;0>:f r112.7<0>:f
        sync.allwr ($9)
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 5120:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 5376:ud
(W)     send.slm (1|M0) r68 r110 null:0 0x0 0x0280F500 {A@1,$4}
(W)     send.slm (1|M0) r220 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($2,$3)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r252.0<1;0>:f r244.0<1>:f {A@1}
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r252.0<1;0>:f r245.0<1>:f
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r252.0<1;0>:f r246.0<1>:f
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r252.0<1;0>:f r247.0<1>:f
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r252.0<1;0>:f r248.0<1>:f
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r252.0<1;0>:f r249.0<1>:f
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r252.0<1;0>:f r250.0<1>:f
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r252.0<1;0>:f r251.0<1>:f
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r244:f null:f r228:hf r92.0:hf {$9}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r253.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r253.0<1;0>:f r112.1<0>:f
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r253.0<1;0>:f r112.2<0>:f
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r253.0<1;0>:f r112.3<0>:f
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r253.0<1;0>:f r112.4<0>:f
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r253.0<1;0>:f r112.5<0>:f
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r253.0<1;0>:f r112.6<0>:f
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r253.0<1;0>:f r112.7<0>:f
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r100.0:hf {$9}
// Token tile 2
        sync.allwr ($4,$5,$6)
        add (8|M0) r112.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
(W)     add (1|M0) r124.0<1>:ud r3.5<0;1,0>:ud 1536:ud
(W)     add (1|M0) r125.0<1>:ud r3.5<0;1,0>:ud 1792:ud
(W)     add (1|M0) r126.0<1>:ud r3.5<0;1,0>:ud 8384:ud
        sync.allrd ($8,$9)
(W)     send.slm (1|M0) r92 r124 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r125 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r126 null:0 0x0 0x0220D500 {$6}
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r68.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r228:hf r68.0:hf {$9}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r220.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r220.0:hf {$9}
        sync.allwr ($8)
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r115.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r115.0<1;0>:f r112.1<0>:f
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r115.0<1;0>:f r112.2<0>:f
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r115.0<1;0>:f r112.3<0>:f
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r115.0<1;0>:f r112.4<0>:f
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r115.0<1;0>:f r112.5<0>:f
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r115.0<1;0>:f r112.6<0>:f
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r115.0<1;0>:f r112.7<0>:f
        sync.allwr ($9)
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 5632:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 5888:ud
(W)     send.slm (1|M0) r68 r110 null:0 0x0 0x0280F500 {A@1,$4}
(W)     send.slm (1|M0) r220 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($2,$3)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r252.0<1;0>:f r244.0<1>:f {A@1}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r252.0<1;0>:f r245.0<1>:f
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r252.0<1;0>:f r246.0<1>:f
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r252.0<1;0>:f r247.0<1>:f
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r252.0<1;0>:f r248.0<1>:f
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r252.0<1;0>:f r249.0<1>:f
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r252.0<1;0>:f r250.0<1>:f
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r252.0<1;0>:f r251.0<1>:f
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r244:f null:f r228:hf r92.0:hf {$9}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r253.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r253.0<1;0>:f r112.1<0>:f
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r253.0<1;0>:f r112.2<0>:f
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r253.0<1;0>:f r112.3<0>:f
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r253.0<1;0>:f r112.4<0>:f
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r253.0<1;0>:f r112.5<0>:f
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r253.0<1;0>:f r112.6<0>:f
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r253.0<1;0>:f r112.7<0>:f
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r100.0:hf {$9}
// Token tile 3
        sync.allwr ($4,$5,$6)
        add (8|M0) r112.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
(W)     add (1|M0) r124.0<1>:ud r3.5<0;1,0>:ud 2048:ud
(W)     add (1|M0) r125.0<1>:ud r3.5<0;1,0>:ud 2304:ud
(W)     add (1|M0) r126.0<1>:ud r3.5<0;1,0>:ud 8448:ud
        sync.allrd ($8,$9)
(W)     send.slm (1|M0) r92 r124 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r125 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r126 null:0 0x0 0x0220D500 {$6}
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r68.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r228:hf r68.0:hf {$9}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r220.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r220.0:hf {$9}
        sync.allwr ($8)
        mad (8|M0) r128.0<1>:f r128.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r130.0<1>:f r130.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r132.0<1>:f r132.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r134.0<1>:f r134.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r136.0<1>:f r136.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r138.0<1>:f r138.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r140.0<1>:f r140.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r142.0<1>:f r142.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r128.0<1>:f r128.0<1;0>:f r115.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r130.0<1>:f r130.0<1;0>:f r115.0<1;0>:f r112.1<0>:f
        mad (8|M0) r132.0<1>:f r132.0<1;0>:f r115.0<1;0>:f r112.2<0>:f
        mad (8|M0) r134.0<1>:f r134.0<1;0>:f r115.0<1;0>:f r112.3<0>:f
        mad (8|M0) r136.0<1>:f r136.0<1;0>:f r115.0<1;0>:f r112.4<0>:f
        mad (8|M0) r138.0<1>:f r138.0<1;0>:f r115.0<1;0>:f r112.5<0>:f
        mad (8|M0) r140.0<1>:f r140.0<1;0>:f r115.0<1;0>:f r112.6<0>:f
        mad (8|M0) r142.0<1>:f r142.0<1;0>:f r115.0<1;0>:f r112.7<0>:f
        sync.allwr ($9)
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 6144:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 6400:ud
(W)     send.slm (1|M0) r68 r110 null:0 0x0 0x0280F500 {A@1,$4}
(W)     send.slm (1|M0) r220 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($2,$3)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        mad (8|M0) r129.0<1>:f r129.0<1;0>:f r252.0<1;0>:f r244.0<1>:f {A@1}
        mad (8|M0) r131.0<1>:f r131.0<1;0>:f r252.0<1;0>:f r245.0<1>:f
        mad (8|M0) r133.0<1>:f r133.0<1;0>:f r252.0<1;0>:f r246.0<1>:f
        mad (8|M0) r135.0<1>:f r135.0<1;0>:f r252.0<1;0>:f r247.0<1>:f
        mad (8|M0) r137.0<1>:f r137.0<1;0>:f r252.0<1;0>:f r248.0<1>:f
        mad (8|M0) r139.0<1>:f r139.0<1;0>:f r252.0<1;0>:f r249.0<1>:f
        mad (8|M0) r141.0<1>:f r141.0<1;0>:f r252.0<1;0>:f r250.0<1>:f
        mad (8|M0) r143.0<1>:f r143.0<1;0>:f r252.0<1;0>:f r251.0<1>:f
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r244:f null:f r228:hf r92.0:hf {$9}
        mad (8|M0) r129.0<1>:f r129.0<1;0>:f r253.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r131.0<1>:f r131.0<1;0>:f r253.0<1;0>:f r112.1<0>:f
        mad (8|M0) r133.0<1>:f r133.0<1;0>:f r253.0<1;0>:f r112.2<0>:f
        mad (8|M0) r135.0<1>:f r135.0<1;0>:f r253.0<1;0>:f r112.3<0>:f
        mad (8|M0) r137.0<1>:f r137.0<1;0>:f r253.0<1;0>:f r112.4<0>:f
        mad (8|M0) r139.0<1>:f r139.0<1;0>:f r253.0<1;0>:f r112.5<0>:f
        mad (8|M0) r141.0<1>:f r141.0<1;0>:f r253.0<1;0>:f r112.6<0>:f
        mad (8|M0) r143.0<1>:f r143.0<1;0>:f r253.0<1;0>:f r112.7<0>:f
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r100.0:hf {$9}
// Token tile 4
        sync.allwr ($4,$5,$6)
        add (8|M0) r112.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
(W)     add (1|M0) r124.0<1>:ud r3.5<0;1,0>:ud 2560:ud
(W)     add (1|M0) r125.0<1>:ud r3.5<0;1,0>:ud 2816:ud
(W)     add (1|M0) r126.0<1>:ud r3.5<0;1,0>:ud 8512:ud
        sync.allrd ($8,$9)
(W)     send.slm (1|M0) r92 r124 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r125 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r126 null:0 0x0 0x0220D500 {$6}
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r68.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r228:hf r68.0:hf {$9}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r220.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r220.0:hf {$9}
        sync.allwr ($8)
        mad (8|M0) r144.0<1>:f r144.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r144.0<1>:f r144.0<1;0>:f r115.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f r115.0<1;0>:f r112.1<0>:f
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f r115.0<1;0>:f r112.2<0>:f
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f r115.0<1;0>:f r112.3<0>:f
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f r115.0<1;0>:f r112.4<0>:f
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f r115.0<1;0>:f r112.5<0>:f
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f r115.0<1;0>:f r112.6<0>:f
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f r115.0<1;0>:f r112.7<0>:f
        sync.allwr ($9)
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 6656:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 6912:ud
(W)     send.slm (1|M0) r68 r110 null:0 0x0 0x0280F500 {A@1,$4}
(W)     send.slm (1|M0) r220 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($2,$3)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f r252.0<1;0>:f r244.0<1>:f {A@1}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f r252.0<1;0>:f r245.0<1>:f
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f r252.0<1;0>:f r246.0<1>:f
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f r252.0<1;0>:f r247.0<1>:f
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f r252.0<1;0>:f r248.0<1>:f
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f r252.0<1;0>:f r249.0<1>:f
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f r252.0<1;0>:f r250.0<1>:f
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f r252.0<1;0>:f r251.0<1>:f
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r244:f null:f r228:hf r92.0:hf {$9}
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f r253.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f r253.0<1;0>:f r112.1<0>:f
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f r253.0<1;0>:f r112.2<0>:f
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f r253.0<1;0>:f r112.3<0>:f
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f r253.0<1;0>:f r112.4<0>:f
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f r253.0<1;0>:f r112.5<0>:f
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f r253.0<1;0>:f r112.6<0>:f
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f r253.0<1;0>:f r112.7<0>:f
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r100.0:hf {$9}
// Token tile 5
        sync.allwr ($4,$5,$6)
        add (8|M0) r112.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
(W)     add (1|M0) r124.0<1>:ud r3.5<0;1,0>:ud 3072:ud
(W)     add (1|M0) r125.0<1>:ud r3.5<0;1,0>:ud 3328:ud
(W)     add (1|M0) r126.0<1>:ud r3.5<0;1,0>:ud 8576:ud
        sync.allrd ($8,$9)
(W)     send.slm (1|M0) r92 r124 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r125 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r126 null:0 0x0 0x0220D500 {$6}
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r68.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r228:hf r68.0:hf {$9}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r220.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r220.0:hf {$9}
        sync.allwr ($8)
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r115.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r115.0<1;0>:f r112.1<0>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r115.0<1;0>:f r112.2<0>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r115.0<1;0>:f r112.3<0>:f
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f r115.0<1;0>:f r112.4<0>:f
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f r115.0<1;0>:f r112.5<0>:f
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f r115.0<1;0>:f r112.6<0>:f
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f r115.0<1;0>:f r112.7<0>:f
        sync.allwr ($9)
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 7168:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 7424:ud
(W)     send.slm (1|M0) r68 r110 null:0 0x0 0x0280F500 {A@1,$4}
(W)     send.slm (1|M0) r220 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($2,$3)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r252.0<1;0>:f r244.0<1>:f {A@1}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r252.0<1;0>:f r245.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r252.0<1;0>:f r246.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r252.0<1;0>:f r247.0<1>:f
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f r252.0<1;0>:f r248.0<1>:f
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f r252.0<1;0>:f r249.0<1>:f
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f r252.0<1;0>:f r250.0<1>:f
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f r252.0<1;0>:f r251.0<1>:f
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r244:f null:f r228:hf r92.0:hf {$9}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r253.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r253.0<1;0>:f r112.1<0>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r253.0<1;0>:f r112.2<0>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r253.0<1;0>:f r112.3<0>:f
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f r253.0<1;0>:f r112.4<0>:f
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f r253.0<1;0>:f r112.5<0>:f
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f r253.0<1;0>:f r112.6<0>:f
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f r253.0<1;0>:f r112.7<0>:f
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r100.0:hf {$9}
// Token tile 6
        sync.allwr ($4,$5,$6)
        add (8|M0) r112.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
(W)     add (1|M0) r124.0<1>:ud r3.5<0;1,0>:ud 3584:ud
(W)     add (1|M0) r125.0<1>:ud r3.5<0;1,0>:ud 3840:ud
(W)     add (1|M0) r126.0<1>:ud r3.5<0;1,0>:ud 8640:ud
        sync.allrd ($8,$9)
(W)     send.slm (1|M0) r92 r124 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r100 r125 null:0 0x0 0x0280F500 {$3}
(W)     send.slm (1|M0) r108 r126 null:0 0x0 0x0220D500 {$6}
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r68.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r228:hf r68.0:hf {$9}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r220.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r220.0:hf {$9}
        sync.allwr ($8)
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f r115.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f r115.0<1;0>:f r112.1<0>:f
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f r115.0<1;0>:f r112.2<0>:f
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f r115.0<1;0>:f r112.3<0>:f
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f r115.0<1;0>:f r112.4<0>:f
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f r115.0<1;0>:f r112.5<0>:f
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f r115.0<1;0>:f r112.6<0>:f
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f r115.0<1;0>:f r112.7<0>:f
        sync.allwr ($9)
(W)     add (1|M0) r110.0<1>:ud r3.5<0;1,0>:ud 7680:ud
(W)     add (1|M0) r111.0<1>:ud r3.5<0;1,0>:ud 7936:ud
(W)     send.slm (1|M0) r68 r110 null:0 0x0 0x0280F500 {A@1,$4}
(W)     send.slm (1|M0) r220 r111 null:0 0x0 0x0280F500 {$5}
        sync.allwr ($2,$3)
        dpas.8x8 (8|M0) r116:f null:f r76:hf r92.0:hf {$8}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f r252.0<1;0>:f r244.0<1>:f {A@1}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f r252.0<1;0>:f r245.0<1>:f
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f r252.0<1;0>:f r246.0<1>:f
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f r252.0<1;0>:f r247.0<1>:f
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f r252.0<1;0>:f r248.0<1>:f
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f r252.0<1;0>:f r249.0<1>:f
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f r252.0<1;0>:f r250.0<1>:f
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f r252.0<1;0>:f r251.0<1>:f
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r100.0:hf {$8}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r244:f null:f r228:hf r92.0:hf {$9}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f r253.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f r253.0<1;0>:f r112.1<0>:f
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f r253.0<1;0>:f r112.2<0>:f
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f r253.0<1;0>:f r112.3<0>:f
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f r253.0<1;0>:f r112.4<0>:f
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f r253.0<1;0>:f r112.5<0>:f
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f r253.0<1;0>:f r112.6<0>:f
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f r253.0<1;0>:f r112.7<0>:f
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r100.0:hf {$9}
// Token tile 7
        sync.allwr ($4,$5,$6)
        add (8|M0) r112.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
        sync.allrd ($8,$9)
        dpas.8x8 (8|M0) r116:f r116:f r76:hf r68.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r228:hf r68.0:hf {$9}
        dpas.8x8 (8|M0) r116:f r116:f r84:hf r220.0:hf {$8}
        dpas.8x8 (8|M0) r244:f r244:f r236:hf r220.0:hf {$9}
        sync.allwr ($8,$9)
(W)     add (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 1:ud
(W)     xor (1|M0) r3.5<1>:ud r3.5<0;1,0>:ud 8704:ud
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.4<0;1,0>:ud r3.3<0;1,0>:ud {I@2}
// Only prefetch the next K step if it exists. Its activation loads may
// reuse the decoded weights once both final DPAS products have completed.
(W&~f0.0) jmpi Ldrain
(W)     addc (1|M0) r110.0<1>:ud r3.6<0;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r110.1<1>:ud r113.0<0;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r127.0<1>:ud r3.6<0;1,0>:ud 256:ud
(W)     send.ugm (1|M0) r76 r110 null:0 0x0 0x0280F580 {A@1,$0}
(W)     addc (1|M0) r111.0<1>:ud r127.0<0;1,0>:ud r6.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r111.1<1>:ud r113.0<0;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r84 r111 null:0 0x0 0x0280F580 {A@1,$1}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud 512:ud
Ldrain:
        mad (8|M0) r192.0<1>:f r192.0<1;0>:f r114.0<1;0>:f r116.0<1>:f {A@1}
        mad (8|M0) r194.0<1>:f r194.0<1;0>:f r114.0<1;0>:f r117.0<1>:f
        mad (8|M0) r196.0<1>:f r196.0<1;0>:f r114.0<1;0>:f r118.0<1>:f
        mad (8|M0) r198.0<1>:f r198.0<1;0>:f r114.0<1;0>:f r119.0<1>:f
        mad (8|M0) r200.0<1>:f r200.0<1;0>:f r114.0<1;0>:f r120.0<1>:f
        mad (8|M0) r202.0<1>:f r202.0<1;0>:f r114.0<1;0>:f r121.0<1>:f
        mad (8|M0) r204.0<1>:f r204.0<1;0>:f r114.0<1;0>:f r122.0<1>:f
        mad (8|M0) r206.0<1>:f r206.0<1;0>:f r114.0<1;0>:f r123.0<1>:f
        mad (8|M0) r192.0<1>:f r192.0<1;0>:f r115.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r194.0<1>:f r194.0<1;0>:f r115.0<1;0>:f r112.1<0>:f
        mad (8|M0) r196.0<1>:f r196.0<1;0>:f r115.0<1;0>:f r112.2<0>:f
        mad (8|M0) r198.0<1>:f r198.0<1;0>:f r115.0<1;0>:f r112.3<0>:f
        mad (8|M0) r200.0<1>:f r200.0<1;0>:f r115.0<1;0>:f r112.4<0>:f
        mad (8|M0) r202.0<1>:f r202.0<1;0>:f r115.0<1;0>:f r112.5<0>:f
        mad (8|M0) r204.0<1>:f r204.0<1;0>:f r115.0<1;0>:f r112.6<0>:f
        mad (8|M0) r206.0<1>:f r206.0<1;0>:f r115.0<1;0>:f r112.7<0>:f
        sync.nop null {A@1}
        mad (8|M0) r193.0<1>:f r193.0<1;0>:f r252.0<1;0>:f r244.0<1>:f {A@1}
        mad (8|M0) r195.0<1>:f r195.0<1;0>:f r252.0<1;0>:f r245.0<1>:f
        mad (8|M0) r197.0<1>:f r197.0<1;0>:f r252.0<1;0>:f r246.0<1>:f
        mad (8|M0) r199.0<1>:f r199.0<1;0>:f r252.0<1;0>:f r247.0<1>:f
        mad (8|M0) r201.0<1>:f r201.0<1;0>:f r252.0<1;0>:f r248.0<1>:f
        mad (8|M0) r203.0<1>:f r203.0<1;0>:f r252.0<1;0>:f r249.0<1>:f
        mad (8|M0) r205.0<1>:f r205.0<1;0>:f r252.0<1;0>:f r250.0<1>:f
        mad (8|M0) r207.0<1>:f r207.0<1;0>:f r252.0<1;0>:f r251.0<1>:f
        mad (8|M0) r193.0<1>:f r193.0<1;0>:f r253.0<1;0>:f r112.0<0>:f {A@1}
        mad (8|M0) r195.0<1>:f r195.0<1;0>:f r253.0<1;0>:f r112.1<0>:f
        mad (8|M0) r197.0<1>:f r197.0<1;0>:f r253.0<1;0>:f r112.2<0>:f
        mad (8|M0) r199.0<1>:f r199.0<1;0>:f r253.0<1;0>:f r112.3<0>:f
        mad (8|M0) r201.0<1>:f r201.0<1;0>:f r253.0<1;0>:f r112.4<0>:f
        mad (8|M0) r203.0<1>:f r203.0<1;0>:f r253.0<1;0>:f r112.5<0>:f
        mad (8|M0) r205.0<1>:f r205.0<1;0>:f r253.0<1;0>:f r112.6<0>:f
        mad (8|M0) r207.0<1>:f r207.0<1;0>:f r253.0<1;0>:f r112.7<0>:f
        sync.nop null {A@1}
(W&f0.0) jmpi Lstep
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.2<0;1,0>:ud r2.2<0;1,0>:ud
(W&f0.0) jmpi Ldone
// One 64-byte store, a whole cache line, per live token. Address arithmetic stays A64.
(W)     mul (1|M0) r5.0<1>:ud r3.1<0;1,0>:ud r2.4<0;1,0>:uw
(W)     shl (1|M0) r5.1<1>:ud r2.2<0;1,0>:ud 2:ud
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r3.2<0;1,0>:ud {I@2}
(W)     shl (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 2:ud {I@1}
(W)     add (1|M0) r5.2<1>:ud r2.0<0;1,0>:ud -r3.1<0;1,0>:d
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 0:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     and (1|M0) r5.4<1>:ud r3.0<0;1,0>:ud 2:ud
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.4<0;1,0>:ud 0:ud {I@1}
(W&f0.0) jmpi Lplain
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r5.2<0;1,0>:ud 64:ud
(W&f0.0) jmpi Lplain
(W)     shl (1|M0) r5.5<1>:ud r5.1<0;1,0>:ud 5:ud
(W)     shl (1|M0) r5.6<1>:ud r5.1<0;1,0>:ud 6:ud
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.5<0;1,0>:ud {I@2}
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r144:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r146:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r148:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r150:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r152:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r154:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r156:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r158:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r160:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r162:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r164:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r166:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r168:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r170:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r172:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r174:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r176:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r178:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r180:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r182:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r184:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r186:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r188:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r190:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r192:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r194:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r196:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r198:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r200:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r202:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r204:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r206:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud -r5.6<0;1,0>:d {I@1}
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r8:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r10:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r12:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r14:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r16:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r18:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r20:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r22:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r24:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r26:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r28:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r30:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r32:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r34:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r36:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r38:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r40:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r42:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r44:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r46:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r48:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r50:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r52:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r54:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r128:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r130:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r132:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r134:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r136:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r138:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r140:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r142:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     jmpi Ldone
Lplain:
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r8:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 1:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r10:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 2:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r12:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 3:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r14:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 4:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r16:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 5:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r18:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 6:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r20:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 7:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r22:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 8:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r24:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 9:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r26:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 10:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r28:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 11:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r30:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 12:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r32:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 13:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r34:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 14:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r36:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 15:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r38:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 16:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r40:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 17:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r42:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 18:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r44:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 19:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r46:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 20:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r48:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 21:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r50:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 22:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r52:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 23:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r54:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 24:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r128:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 25:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r130:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 26:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r132:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 27:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r134:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 28:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r136:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 29:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r138:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 30:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r140:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 31:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r142:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 32:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r144:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 33:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r146:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 34:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r148:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 35:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r150:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 36:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r152:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 37:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r154:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 38:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r156:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 39:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r158:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 40:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r160:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 41:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r162:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 42:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r164:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 43:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r166:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 44:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r168:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 45:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r170:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 46:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r172:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 47:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r174:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 48:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r176:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 49:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r178:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 50:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r180:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 51:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r182:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 52:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r184:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 53:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r186:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 54:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r188:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 55:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r190:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 56:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($0)
(W)     addc (1|M0) r56.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r56.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r56 r192:2 0x0 0x0200C784 {A@1,$0}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 57:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($1)
(W)     addc (1|M0) r57.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r57.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r57 r194:2 0x0 0x0200C784 {A@1,$1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 58:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($2)
(W)     addc (1|M0) r58.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r58.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r58 r196:2 0x0 0x0200C784 {A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 59:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($3)
(W)     addc (1|M0) r59.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r59.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r59 r198:2 0x0 0x0200C784 {A@1,$3}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 60:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($4)
(W)     addc (1|M0) r60.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r60.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r60 r200:2 0x0 0x0200C784 {A@1,$4}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 61:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($5)
(W)     addc (1|M0) r61.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r61.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r61 r202:2 0x0 0x0200C784 {A@1,$5}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 62:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($6)
(W)     addc (1|M0) r62.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r62.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r62 r204:2 0x0 0x0200C784 {A@1,$6}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r5.2<0;1,0>:ud 63:ud {I@1}
(W&f0.0) jmpi Ldone
        sync.allrd ($7)
(W)     addc (1|M0) r63.0<1>:ud r5.0<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r63.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r63 r206:2 0x0 0x0200C784 {A@1,$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud
Ldone:
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
