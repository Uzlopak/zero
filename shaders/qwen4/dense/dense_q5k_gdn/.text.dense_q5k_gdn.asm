// Decode GDN for width 2048, 16 key heads and 32 value heads. Eight SIMD8 subgroups per group.
// Rows 0..63 compute beta and alpha. The remaining 12288 compute Q, K, V and gate.
// a0.0..5 are x, Q5_K weights, projected, Q8 words, Q8 scales and rates respectively.
L0:
(W)     mov (8|M0) r31.0<1>:ud 0x0:ud
(W)     and (1|M0) r31.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r31.2<1>:ud r31.2<0;1,0>:ud 0x0:ud {A@1}
(W)     send.dc0 (8|M0) r2 r31 null:0 0x0 0x022843FD {A@1,$0}
(W)     mov (8|M0) r255.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (8|M0) r29.0<1>:ud r2.4<1;1,0>:ud {$0.dst}
(W)     mov (8|M0) a0.0<1>:ud r29.0<1;1,0>:ud {A@1}
(W)     shl (1|M0) r3.0<1>:ud r0.1<0;1,0>:ud 3:w
(W)     add (1|M0) r3.0<1>:ud r0.8<0;1,0>:ub r3.0<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.0<0;1,0>:ud 64:uw {A@1}
(W&f0.0) jmpi Lrates
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud -64:w {A@1}
(W)     shr (1|M0) r12.0<1>:ud r3.0<0;1,0>:ud 3:w {A@1}
(W)     and (1|M0) r180.0<1>:ud r3.0<0;1,0>:ud 7:ud
        sync.nop null {A@1}
(W)     mul (1|M0) r181.0<1>:ud r12.0<0;1,0>:ud 11264:uw
(W)     shl (1|M0) r182.0<1>:ud r180.0<0;1,0>:ud 4:w
(W)     shl (1|M0) r183.0<1>:ud r180.0<0;1,0>:ud 5:w
(W)     mul (1|M0) r184.0<1>:ud r180.0<0;1,0>:ud 32:uw
        sync.nop null {A@1}
(W)     add (1|M0) r12.0<1>:ud r181.0<0;1,0>:ud r182.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     shl (1|M0) r3.1<1>:ud r3.0<0;1,0>:ud 2:w {A@1}
(W)     mov (8|M0) r24.0<1>:uw 0x76543210:v
        shl (8|M0) r4.0<1>:ud r24.0<1;1,0>:uw 4:w {A@1}
(W)     mov (1|M0) r26.0<1>:ud 0x0F0F0F0F:ud
(W)     mov (1|M0) r3.2<1>:ud 4:ud
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 128:uw {A@1}
        add (8|M0) r6.0<1>:ud r4.0<1;1,0>:ud 256:uw
        add (8|M0) r7.0<1>:ud r4.0<1;1,0>:ud 384:uw
        add (8|M0) r8.0<1>:ud r4.0<1;1,0>:ud 512:uw
        add (8|M0) r9.0<1>:ud r4.0<1;1,0>:ud 640:uw
        add (8|M0) r10.0<1>:ud r4.0<1;1,0>:ud 768:uw
        add (8|M0) r11.0<1>:ud r4.0<1;1,0>:ud 896:uw
        mov (8|M0) r20.0<1>:f 0.0:f
(W)     add (1|M0) r13.0<1>:ud r181.0<0;1,0>:ud r183.0<0;1,0>:ud
(W)     add (1|M0) r14.0<1>:ud r181.0<0;1,0>:ud r184.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r15.0<1>:ud r12.0<0;1,0>:ud 1408:ud
(W)     add (1|M0) r16.0<1>:ud r13.0<0;1,0>:ud 1536:ud
(W)     add (1|M0) r17.0<1>:ud r14.0<0;1,0>:ud 1792:ud
        sync.nop null {A@1}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 128:ud
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 384:ud
        sync.nop null {A@1}
(W)     add (1|M0) r185.0<1>:ud r14.0<0;1,0>:ud 256:ud
(W)     add (1|M0) r186.0<1>:ud r14.0<0;1,0>:ud 512:ud
(W)     add (1|M0) r187.0<1>:ud r14.0<0;1,0>:ud 768:ud
(W)     add (1|M0) r188.0<1>:ud r17.0<0;1,0>:ud 256:ud
(W)     add (1|M0) r189.0<1>:ud r17.0<0;1,0>:ud 512:ud
(W)     add (1|M0) r190.0<1>:ud r17.0<0;1,0>:ud 768:ud
        sync.nop null {A@1}
// Each 1408-byte row has eight 176-byte blocks. Load the first block and its activations.
(W)     send.ugm (1|M0) r64 r12 null:0 a0.1 0x2214B500 {ExBSO,$8}
(W)     send.ugm (1|M0) r65 r13 null:0 a0.1 0x2214C500 {ExBSO,$9}
(W)     send.ugm (1|M0) r66 r14 null:0 a0.1 0x2214C500 {ExBSO,$10}
(W)     send.ugm (1|M0) r67 r185 null:0 a0.1 0x2214C500 {ExBSO,$14}
(W)     send.ugm (1|M0) r68 r186 null:0 a0.1 0x2214C500 {ExBSO,$4}
(W)     send.ugm (1|M0) r69 r187 null:0 a0.1 0x2214C500 {ExBSO,$5}
(W)     send.ugm (16|M0) r32 r4 null:0 a0.0 0x24803500 {ExBSO,$0}
(W)     send.ugm (16|M0) r40 r6 null:0 a0.0 0x24803500 {ExBSO,$1}
(W)     send.ugm (16|M0) r48 r8 null:0 a0.0 0x24803500 {ExBSO,$2}
(W)     send.ugm (16|M0) r56 r10 null:0 a0.0 0x24803500 {ExBSO,$3}
// Pipeline four pairs. Keep the odd weights in flight on $11..13 while consuming the even block.
// Alternate x between r32..63 and r128..159. Both blocks feed r20 in the original order.
Lblock:
(W)     send.ugm (1|M0) r72 r15 null:0 a0.1 0x2214B500 {ExBSO,$11}
(W)     send.ugm (1|M0) r73 r16 null:0 a0.1 0x2214C500 {ExBSO,$12}
(W)     send.ugm (1|M0) r74 r17 null:0 a0.1 0x2214C500 {ExBSO,$13}
(W)     send.ugm (1|M0) r75 r188 null:0 a0.1 0x2214C500 {ExBSO,$15}
(W)     send.ugm (1|M0) r76 r189 null:0 a0.1 0x2214C500 {ExBSO,$6}
(W)     send.ugm (1|M0) r77 r190 null:0 a0.1 0x2214C500 {ExBSO,$7}
(W)     add (1|M0) r3.2<1>:d r3.2<0;1,0>:d -1:w
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r3.2<0;1,0>:d 0:w {A@1}
// Reuse $0..7 for the next x loads as soon as the current x arrives. Wait on $8..10 only at unpack.
        sync.allwr ($0,$1,$2,$3)
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 1024:uw
        add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1024:uw
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1024:uw
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 1024:uw
        add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 1024:uw
        add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 1024:uw
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 1024:uw
        add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud 1024:uw
        sync.nop null {A@1}
(W)     send.ugm (16|M0) r128 r4 null:0 a0.0 0x24803500 {ExBSO,$0}
(W)     send.ugm (16|M0) r136 r6 null:0 a0.0 0x24803500 {ExBSO,$1}
(W)     send.ugm (16|M0) r144 r8 null:0 a0.0 0x24803500 {ExBSO,$2}
(W)     send.ugm (16|M0) r152 r10 null:0 a0.0 0x24803500 {ExBSO,$3}
        sync.allwr ($8,$9,$10,$14,$4,$5)
// Bytes 0..3 hold d and dmin. Decode eight 6-bit scales and minima from the next three words.
// The last four use a nibble from word 3 and two high bits from the corresponding earlier byte.
(W)     mov (2|M0) r23.0<1>:f r64.0<1;1,0>:hf
(W)     and (1|M0) r22.0<1>:ud r64.1<0;1,0>:ud 0x3F3F3F3F:ud
(W)     and (1|M0) r22.2<1>:ud r64.2<0;1,0>:ud 0x3F3F3F3F:ud
(W)     shr (1|M0) r22.1<1>:ud r64.1<0;1,0>:ud 2:w
(W)     shr (1|M0) r22.3<1>:ud r64.2<0;1,0>:ud 2:w
(W)     shr (1|M0) r23.2<1>:ud r64.3<0;1,0>:ud 4:w
(W)     and (1|M0) r22.1<1>:ud r22.1<0;1,0>:ud 0x30303030:ud {A@1}
(W)     and (1|M0) r22.3<1>:ud r22.3<0;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (1|M0) r22.1<1>:ud r64.3<0;0>:ud r26.0<0;0>:ud r22.1<0>:ud {A@1}
(W)     bfn.0xF8 (1|M0) r22.3<1>:ud r23.2<0;0>:ud r26.0<0;0>:ud r22.3<0>:ud {A@1}
// The scales and minima go to r176 and r19: in r24 and r25 they were in one bank. r19 is odd, so that no mad
// reads three even registers.
        mov (8|M0) r176.0<4>:ub r22.0<1;1,0>:ub {A@1}
        mov (8|M0) r19.0<4>:ub r22.8<1;1,0>:ub {A@1}
        mov (8|M0) r176.0<1>:f r176.0<4;1,0>:ub {A@1}
        mov (8|M0) r19.0<1>:f r19.0<4;1,0>:ub {A@1}
        mul (8|M0) r176.0<1>:f r23.0<0;1,0>:f r176.0<1;1,0>:f {A@1}
        mul (8|M0) r19.0<1>:f -r23.1<0;1,0>:f r19.0<1;1,0>:f {A@1}
// Lane l owns bytes 4l..4l+3 of the fifth-bit plane at byte 16 and each 32-byte stretch at 48.
// Merge one bit per byte into each nibble, then apply scale and minimum with a single mad.
        shl (8|M0) r84.0<1>:ud r65.0<1;1,0>:ud 4:w
        shl (8|M0) r85.0<1>:ud r65.0<1;1,0>:ud 3:w
        shl (8|M0) r86.0<1>:ud r65.0<1;1,0>:ud 2:w
        shl (8|M0) r87.0<1>:ud r65.0<1;1,0>:ud 1:w
        shr (8|M0) r81.0<1>:ud r66.0<1;1,0>:ud 4:w
        shr (8|M0) r83.0<1>:ud r67.0<1;1,0>:ud 4:w
        and (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r85.0<1>:ud r85.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r86.0<1>:ud r86.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r80.0<1>:ud r66.0<1;0>:ud r26.0<0;0>:ud r84.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r81.0<1>:ud r81.0<1;0>:ud r26.0<0;0>:ud r85.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r82.0<1>:ud r67.0<1;0>:ud r26.0<0;0>:ud r86.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r83.0<1>:ud r83.0<1;0>:ud r26.0<0;0>:ud r87.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r100.0<4>:ub r80.3<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r81.3<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r82.3<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r83.3<4;1,0>:ub
        mov (8|M0) r96.0<4>:ub r80.2<4;1,0>:ub
        mov (8|M0) r97.0<4>:ub r81.2<4;1,0>:ub
        mov (8|M0) r98.0<4>:ub r82.2<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r83.2<4;1,0>:ub
        mov (8|M0) r92.0<4>:ub r80.1<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r81.1<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r82.1<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r83.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r100.0<1>:f r100.0<4;1,0>:ub
// Unpack sub-blocks 4..7 in r112..119 while converting 0..3. Gather bytes 1..3 in r164..175.
        shl (8|M0) r116.0<1>:ud r65.0<1;1,0>:ud 0:w
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:ub
        shr (8|M0) r117.0<1>:ud r65.0<1;1,0>:ud 1:w
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:ub
        shr (8|M0) r118.0<1>:ud r65.0<1;1,0>:ud 2:w
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:ub
        shr (8|M0) r119.0<1>:ud r65.0<1;1,0>:ud 3:w
        mov (8|M0) r96.0<1>:f r96.0<4;1,0>:ub
        shr (8|M0) r113.0<1>:ud r68.0<1;1,0>:ud 4:w
        mov (8|M0) r97.0<1>:f r97.0<4;1,0>:ub
        shr (8|M0) r115.0<1>:ud r69.0<1;1,0>:ud 4:w
        mov (8|M0) r98.0<1>:f r98.0<4;1,0>:ub
        and (8|M0) r116.0<1>:ud r116.0<1;1,0>:ud 0x10101010:ud {I@4}
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:ub
        and (8|M0) r117.0<1>:ud r117.0<1;1,0>:ud 0x10101010:ud {I@4}
        mov (8|M0) r92.0<1>:f r92.0<4;1,0>:ub
        and (8|M0) r118.0<1>:ud r118.0<1;1,0>:ud 0x10101010:ud {I@4}
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:ub
        and (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 0x10101010:ud {I@4}
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:ub
        bfn.0xF8 (8|M0) r112.0<1>:ud r68.0<1;0>:ud r26.0<0;0>:ud r116.0<1>:ud {I@4}
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:ub
        bfn.0xF8 (8|M0) r113.0<1>:ud r113.0<1;0>:ud r26.0<0;0>:ud r117.0<1>:ud {I@4}
        mov (8|M0) r88.0<1>:f r80.0<4;1,0>:ub
        bfn.0xF8 (8|M0) r114.0<1>:ud r69.0<1;0>:ud r26.0<0;0>:ud r118.0<1>:ud {I@4}
        mov (8|M0) r89.0<1>:f r81.0<4;1,0>:ub
        bfn.0xF8 (8|M0) r115.0<1>:ud r115.0<1;0>:ud r26.0<0;0>:ud r119.0<1>:ud {I@4}
        mov (8|M0) r90.0<1>:f r82.0<4;1,0>:ub
        mov (8|M0) r91.0<1>:f r83.0<4;1,0>:ub
        sync.nop null {A@1}
        mad (8|M0) r100.0<1>:f r19.0<0;0>:f r100.0<1;0>:f r176.0<0>:f {F@4}
        mov (8|M0) r172.0<4>:ub r112.3<4;1,0>:ub
        mad (8|M0) r101.0<1>:f r19.1<0;0>:f r101.0<1;0>:f r176.1<0>:f {F@4}
        mov (8|M0) r173.0<4>:ub r113.3<4;1,0>:ub
        mad (8|M0) r102.0<1>:f r19.2<0;0>:f r102.0<1;0>:f r176.2<0>:f {F@4}
        mov (8|M0) r174.0<4>:ub r114.3<4;1,0>:ub
        mad (8|M0) r103.0<1>:f r19.3<0;0>:f r103.0<1;0>:f r176.3<0>:f {F@4}
        mov (8|M0) r175.0<4>:ub r115.3<4;1,0>:ub
        mad (8|M0) r96.0<1>:f r19.0<0;0>:f r96.0<1;0>:f r176.0<0>:f {F@4}
        mov (8|M0) r168.0<4>:ub r112.2<4;1,0>:ub
        mad (8|M0) r97.0<1>:f r19.1<0;0>:f r97.0<1;0>:f r176.1<0>:f {F@4}
        mov (8|M0) r169.0<4>:ub r113.2<4;1,0>:ub
        mad (8|M0) r98.0<1>:f r19.2<0;0>:f r98.0<1;0>:f r176.2<0>:f {F@4}
        mov (8|M0) r170.0<4>:ub r114.2<4;1,0>:ub
        mad (8|M0) r99.0<1>:f r19.3<0;0>:f r99.0<1;0>:f r176.3<0>:f {F@4}
        mov (8|M0) r171.0<4>:ub r115.2<4;1,0>:ub
        mad (8|M0) r92.0<1>:f r19.0<0;0>:f r92.0<1;0>:f r176.0<0>:f {F@4}
        mov (8|M0) r164.0<4>:ub r112.1<4;1,0>:ub
        mad (8|M0) r93.0<1>:f r19.1<0;0>:f r93.0<1;0>:f r176.1<0>:f {F@4}
        mov (8|M0) r165.0<4>:ub r113.1<4;1,0>:ub
        mad (8|M0) r94.0<1>:f r19.2<0;0>:f r94.0<1;0>:f r176.2<0>:f {F@4}
        mov (8|M0) r166.0<4>:ub r114.1<4;1,0>:ub
        mad (8|M0) r95.0<1>:f r19.3<0;0>:f r95.0<1;0>:f r176.3<0>:f {F@4}
        mov (8|M0) r167.0<4>:ub r115.1<4;1,0>:ub
        mad (8|M0) r88.0<1>:f r19.0<0;0>:f r88.0<1;0>:f r176.0<0>:f {F@4}
        mad (8|M0) r89.0<1>:f r19.1<0;0>:f r89.0<1;0>:f r176.1<0>:f {F@4}
        mad (8|M0) r90.0<1>:f r19.2<0;0>:f r90.0<1;0>:f r176.2<0>:f {F@4}
        mad (8|M0) r91.0<1>:f r19.3<0;0>:f r91.0<1;0>:f r176.3<0>:f {F@4}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r100.0<1;1,0>:f r38.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r101.0<1;1,0>:f r39.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r102.0<1;1,0>:f r46.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r103.0<1;1,0>:f r47.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r44.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r93.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r94.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r95.0<1;0>:f r43.0<1>:f
        mad (8|M0) r108.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r32.0<1>:f
        mad (8|M0) r109.0<1>:f acc1.0<1;0>:f r89.0<1;0>:f r33.0<1>:f
        mad (8|M0) r110.0<1>:f acc2.0<1;0>:f r90.0<1;0>:f r40.0<1>:f
        mad (8|M0) r111.0<1>:f acc3.0<1;0>:f r91.0<1;0>:f r41.0<1>:f
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r108.0<1;1,0>:f {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r109.0<1;1,0>:f {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r110.0<1;1,0>:f {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r111.0<1;1,0>:f {A@1}
        mov (8|M0) r172.0<1>:f r172.0<4;1,0>:ub
        mov (8|M0) r173.0<1>:f r173.0<4;1,0>:ub
        mov (8|M0) r174.0<1>:f r174.0<4;1,0>:ub
        mov (8|M0) r175.0<1>:f r175.0<4;1,0>:ub
        mov (8|M0) r168.0<1>:f r168.0<4;1,0>:ub
        mov (8|M0) r169.0<1>:f r169.0<4;1,0>:ub
        mov (8|M0) r170.0<1>:f r170.0<4;1,0>:ub
        mov (8|M0) r171.0<1>:f r171.0<4;1,0>:ub
        mov (8|M0) r164.0<1>:f r164.0<4;1,0>:ub
        mov (8|M0) r165.0<1>:f r165.0<4;1,0>:ub
        mov (8|M0) r166.0<1>:f r166.0<4;1,0>:ub
        mov (8|M0) r167.0<1>:f r167.0<4;1,0>:ub
        mov (8|M0) r160.0<1>:f r112.0<4;1,0>:ub
        mov (8|M0) r161.0<1>:f r113.0<4;1,0>:ub
        mov (8|M0) r162.0<1>:f r114.0<4;1,0>:ub
        mov (8|M0) r163.0<1>:f r115.0<4;1,0>:ub
        mad (8|M0) r172.0<1>:f r19.4<0;0>:f r172.0<1;0>:f r176.4<0>:f {F@4}
        mad (8|M0) r173.0<1>:f r19.5<0;0>:f r173.0<1;0>:f r176.5<0>:f {F@4}
        mad (8|M0) r174.0<1>:f r19.6<0;0>:f r174.0<1;0>:f r176.6<0>:f {F@4}
        mad (8|M0) r175.0<1>:f r19.7<0;0>:f r175.0<1;0>:f r176.7<0>:f {F@4}
        mad (8|M0) r168.0<1>:f r19.4<0;0>:f r168.0<1;0>:f r176.4<0>:f {F@4}
        mad (8|M0) r169.0<1>:f r19.5<0;0>:f r169.0<1;0>:f r176.5<0>:f {F@4}
        mad (8|M0) r170.0<1>:f r19.6<0;0>:f r170.0<1;0>:f r176.6<0>:f {F@4}
        mad (8|M0) r171.0<1>:f r19.7<0;0>:f r171.0<1;0>:f r176.7<0>:f {F@4}
// Start the dot products with bytes 3 and 2 as bytes 1 and 0 finish dequantization.
        mul (8|M0) acc0.0<1>:f r172.0<1;1,0>:f r54.0<1;1,0>:f {F@4}
        mad (8|M0) r164.0<1>:f r19.4<0;0>:f r164.0<1;0>:f r176.4<0>:f {F@4}
        mul (8|M0) acc1.0<1>:f r173.0<1;1,0>:f r55.0<1;1,0>:f {F@4}
        mad (8|M0) r165.0<1>:f r19.5<0;0>:f r165.0<1;0>:f r176.5<0>:f {F@4}
        mul (8|M0) acc2.0<1>:f r174.0<1;1,0>:f r62.0<1;1,0>:f {F@4}
        mad (8|M0) r166.0<1>:f r19.6<0;0>:f r166.0<1;0>:f r176.6<0>:f {F@4}
        mul (8|M0) acc3.0<1>:f r175.0<1;1,0>:f r63.0<1;1,0>:f {F@4}
        mad (8|M0) r167.0<1>:f r19.7<0;0>:f r167.0<1;0>:f r176.7<0>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r52.0<1>:f {F@4}
        mad (8|M0) r160.0<1>:f r19.4<0;0>:f r160.0<1;0>:f r176.4<0>:f {F@4}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r53.0<1>:f {F@4}
        mad (8|M0) r161.0<1>:f r19.5<0;0>:f r161.0<1;0>:f r176.5<0>:f {F@4}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r60.0<1>:f {F@4}
        mad (8|M0) r162.0<1>:f r19.6<0;0>:f r162.0<1;0>:f r176.6<0>:f {F@4}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r171.0<1;0>:f r61.0<1>:f {F@4}
        mad (8|M0) r163.0<1>:f r19.7<0;0>:f r163.0<1;0>:f r176.7<0>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r50.0<1>:f {F@4}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r165.0<1;0>:f r51.0<1>:f {F@4}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r166.0<1;0>:f r58.0<1>:f {F@4}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r167.0<1;0>:f r59.0<1>:f {F@4}
        mad (8|M0) r108.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r48.0<1>:f {F@4}
        mad (8|M0) r109.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r49.0<1>:f {F@4}
        mad (8|M0) r110.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r56.0<1>:f {F@4}
        mad (8|M0) r111.0<1>:f acc3.0<1;0>:f r163.0<1;0>:f r57.0<1>:f {F@4}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r108.0<1;1,0>:f {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r109.0<1;1,0>:f {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r110.0<1;1,0>:f {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r111.0<1;1,0>:f {A@1}
        sync.allwr ($0,$1,$2,$3,$11,$12,$13,$15,$6,$7)
// Avoid reading beyond the row on the last pair. Otherwise start the next even block now.
(W&~f0.0) jmpi Llast
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 2816:uw
(W)     add (1|M0) r185.0<1>:ud r185.0<0;1,0>:ud 2816:uw
(W)     add (1|M0) r186.0<1>:ud r186.0<0;1,0>:ud 2816:uw
(W)     add (1|M0) r187.0<1>:ud r187.0<0;1,0>:ud 2816:uw
(W)     add (1|M0) r188.0<1>:ud r188.0<0;1,0>:ud 2816:uw
(W)     add (1|M0) r189.0<1>:ud r189.0<0;1,0>:ud 2816:uw
(W)     add (1|M0) r190.0<1>:ud r190.0<0;1,0>:ud 2816:uw
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 2816:uw
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 2816:uw
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 2816:uw
(W)     add (1|M0) r16.0<1>:ud r16.0<0;1,0>:ud 2816:uw
(W)     add (1|M0) r17.0<1>:ud r17.0<0;1,0>:ud 2816:uw
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r64 r12 null:0 a0.1 0x2214B500 {ExBSO,$8}
(W)     send.ugm (1|M0) r65 r13 null:0 a0.1 0x2214C500 {ExBSO,$9}
(W)     send.ugm (1|M0) r66 r14 null:0 a0.1 0x2214C500 {ExBSO,$10}
(W)     send.ugm (1|M0) r67 r185 null:0 a0.1 0x2214C500 {ExBSO,$14}
(W)     send.ugm (1|M0) r68 r186 null:0 a0.1 0x2214C500 {ExBSO,$4}
(W)     send.ugm (1|M0) r69 r187 null:0 a0.1 0x2214C500 {ExBSO,$5}
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 1024:uw
        add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1024:uw
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1024:uw
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 1024:uw
        add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 1024:uw
        add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 1024:uw
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 1024:uw
        add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud 1024:uw
        sync.nop null {A@1}
(W)     send.ugm (16|M0) r32 r4 null:0 a0.0 0x24803500 {ExBSO,$0}
(W)     send.ugm (16|M0) r40 r6 null:0 a0.0 0x24803500 {ExBSO,$1}
(W)     send.ugm (16|M0) r48 r8 null:0 a0.0 0x24803500 {ExBSO,$2}
(W)     send.ugm (16|M0) r56 r10 null:0 a0.0 0x24803500 {ExBSO,$3}
Llast:
(W)     mov (2|M0) r23.0<1>:f r72.0<1;1,0>:hf
(W)     and (1|M0) r22.0<1>:ud r72.1<0;1,0>:ud 0x3F3F3F3F:ud
(W)     and (1|M0) r22.2<1>:ud r72.2<0;1,0>:ud 0x3F3F3F3F:ud
(W)     shr (1|M0) r22.1<1>:ud r72.1<0;1,0>:ud 2:w
(W)     shr (1|M0) r22.3<1>:ud r72.2<0;1,0>:ud 2:w
(W)     shr (1|M0) r23.2<1>:ud r72.3<0;1,0>:ud 4:w
(W)     and (1|M0) r22.1<1>:ud r22.1<0;1,0>:ud 0x30303030:ud {A@1}
(W)     and (1|M0) r22.3<1>:ud r22.3<0;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (1|M0) r22.1<1>:ud r72.3<0;0>:ud r26.0<0;0>:ud r22.1<0>:ud {A@1}
(W)     bfn.0xF8 (1|M0) r22.3<1>:ud r23.2<0;0>:ud r26.0<0;0>:ud r22.3<0>:ud {A@1}
// The scales and minima go to r176 and r19: in r24 and r25 they were in one bank. r19 is odd, so that no mad
// reads three even registers.
        mov (8|M0) r176.0<4>:ub r22.0<1;1,0>:ub {A@1}
        mov (8|M0) r19.0<4>:ub r22.8<1;1,0>:ub {A@1}
        mov (8|M0) r176.0<1>:f r176.0<4;1,0>:ub {A@1}
        mov (8|M0) r19.0<1>:f r19.0<4;1,0>:ub {A@1}
        mul (8|M0) r176.0<1>:f r23.0<0;1,0>:f r176.0<1;1,0>:f {A@1}
        mul (8|M0) r19.0<1>:f -r23.1<0;1,0>:f r19.0<1;1,0>:f {A@1}
        shl (8|M0) r84.0<1>:ud r73.0<1;1,0>:ud 4:w
        shl (8|M0) r85.0<1>:ud r73.0<1;1,0>:ud 3:w
        shl (8|M0) r86.0<1>:ud r73.0<1;1,0>:ud 2:w
        shl (8|M0) r87.0<1>:ud r73.0<1;1,0>:ud 1:w
        shr (8|M0) r81.0<1>:ud r74.0<1;1,0>:ud 4:w
        shr (8|M0) r83.0<1>:ud r75.0<1;1,0>:ud 4:w
        and (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r85.0<1>:ud r85.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r86.0<1>:ud r86.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r80.0<1>:ud r74.0<1;0>:ud r26.0<0;0>:ud r84.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r81.0<1>:ud r81.0<1;0>:ud r26.0<0;0>:ud r85.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r82.0<1>:ud r75.0<1;0>:ud r26.0<0;0>:ud r86.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r83.0<1>:ud r83.0<1;0>:ud r26.0<0;0>:ud r87.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r100.0<4>:ub r80.3<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r81.3<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r82.3<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r83.3<4;1,0>:ub
        mov (8|M0) r96.0<4>:ub r80.2<4;1,0>:ub
        mov (8|M0) r97.0<4>:ub r81.2<4;1,0>:ub
        mov (8|M0) r98.0<4>:ub r82.2<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r83.2<4;1,0>:ub
        mov (8|M0) r92.0<4>:ub r80.1<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r81.1<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r82.1<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r83.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r100.0<1>:f r100.0<4;1,0>:ub
        shl (8|M0) r116.0<1>:ud r73.0<1;1,0>:ud 0:w
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:ub
        shr (8|M0) r117.0<1>:ud r73.0<1;1,0>:ud 1:w
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:ub
        shr (8|M0) r118.0<1>:ud r73.0<1;1,0>:ud 2:w
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:ub
        shr (8|M0) r119.0<1>:ud r73.0<1;1,0>:ud 3:w
        mov (8|M0) r96.0<1>:f r96.0<4;1,0>:ub
        shr (8|M0) r113.0<1>:ud r76.0<1;1,0>:ud 4:w
        mov (8|M0) r97.0<1>:f r97.0<4;1,0>:ub
        shr (8|M0) r115.0<1>:ud r77.0<1;1,0>:ud 4:w
        mov (8|M0) r98.0<1>:f r98.0<4;1,0>:ub
        and (8|M0) r116.0<1>:ud r116.0<1;1,0>:ud 0x10101010:ud {I@4}
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:ub
        and (8|M0) r117.0<1>:ud r117.0<1;1,0>:ud 0x10101010:ud {I@4}
        mov (8|M0) r92.0<1>:f r92.0<4;1,0>:ub
        and (8|M0) r118.0<1>:ud r118.0<1;1,0>:ud 0x10101010:ud {I@4}
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:ub
        and (8|M0) r119.0<1>:ud r119.0<1;1,0>:ud 0x10101010:ud {I@4}
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:ub
        bfn.0xF8 (8|M0) r112.0<1>:ud r76.0<1;0>:ud r26.0<0;0>:ud r116.0<1>:ud {I@4}
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:ub
        bfn.0xF8 (8|M0) r113.0<1>:ud r113.0<1;0>:ud r26.0<0;0>:ud r117.0<1>:ud {I@4}
        mov (8|M0) r88.0<1>:f r80.0<4;1,0>:ub
        bfn.0xF8 (8|M0) r114.0<1>:ud r77.0<1;0>:ud r26.0<0;0>:ud r118.0<1>:ud {I@4}
        mov (8|M0) r89.0<1>:f r81.0<4;1,0>:ub
        bfn.0xF8 (8|M0) r115.0<1>:ud r115.0<1;0>:ud r26.0<0;0>:ud r119.0<1>:ud {I@4}
        mov (8|M0) r90.0<1>:f r82.0<4;1,0>:ub
        mov (8|M0) r91.0<1>:f r83.0<4;1,0>:ub
        sync.nop null {A@1}
        mad (8|M0) r100.0<1>:f r19.0<0;0>:f r100.0<1;0>:f r176.0<0>:f {F@4}
        mov (8|M0) r172.0<4>:ub r112.3<4;1,0>:ub
        mad (8|M0) r101.0<1>:f r19.1<0;0>:f r101.0<1;0>:f r176.1<0>:f {F@4}
        mov (8|M0) r173.0<4>:ub r113.3<4;1,0>:ub
        mad (8|M0) r102.0<1>:f r19.2<0;0>:f r102.0<1;0>:f r176.2<0>:f {F@4}
        mov (8|M0) r174.0<4>:ub r114.3<4;1,0>:ub
        mad (8|M0) r103.0<1>:f r19.3<0;0>:f r103.0<1;0>:f r176.3<0>:f {F@4}
        mov (8|M0) r175.0<4>:ub r115.3<4;1,0>:ub
        mad (8|M0) r96.0<1>:f r19.0<0;0>:f r96.0<1;0>:f r176.0<0>:f {F@4}
        mov (8|M0) r168.0<4>:ub r112.2<4;1,0>:ub
        mad (8|M0) r97.0<1>:f r19.1<0;0>:f r97.0<1;0>:f r176.1<0>:f {F@4}
        mov (8|M0) r169.0<4>:ub r113.2<4;1,0>:ub
        mad (8|M0) r98.0<1>:f r19.2<0;0>:f r98.0<1;0>:f r176.2<0>:f {F@4}
        mov (8|M0) r170.0<4>:ub r114.2<4;1,0>:ub
        mad (8|M0) r99.0<1>:f r19.3<0;0>:f r99.0<1;0>:f r176.3<0>:f {F@4}
        mov (8|M0) r171.0<4>:ub r115.2<4;1,0>:ub
        mad (8|M0) r92.0<1>:f r19.0<0;0>:f r92.0<1;0>:f r176.0<0>:f {F@4}
        mov (8|M0) r164.0<4>:ub r112.1<4;1,0>:ub
        mad (8|M0) r93.0<1>:f r19.1<0;0>:f r93.0<1;0>:f r176.1<0>:f {F@4}
        mov (8|M0) r165.0<4>:ub r113.1<4;1,0>:ub
        mad (8|M0) r94.0<1>:f r19.2<0;0>:f r94.0<1;0>:f r176.2<0>:f {F@4}
        mov (8|M0) r166.0<4>:ub r114.1<4;1,0>:ub
        mad (8|M0) r95.0<1>:f r19.3<0;0>:f r95.0<1;0>:f r176.3<0>:f {F@4}
        mov (8|M0) r167.0<4>:ub r115.1<4;1,0>:ub
        mad (8|M0) r88.0<1>:f r19.0<0;0>:f r88.0<1;0>:f r176.0<0>:f {F@4}
        mad (8|M0) r89.0<1>:f r19.1<0;0>:f r89.0<1;0>:f r176.1<0>:f {F@4}
        mad (8|M0) r90.0<1>:f r19.2<0;0>:f r90.0<1;0>:f r176.2<0>:f {F@4}
        mad (8|M0) r91.0<1>:f r19.3<0;0>:f r91.0<1;0>:f r176.3<0>:f {F@4}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r100.0<1;1,0>:f r134.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r101.0<1;1,0>:f r135.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r102.0<1;1,0>:f r142.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r103.0<1;1,0>:f r143.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r140.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r93.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r94.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r95.0<1;0>:f r139.0<1>:f
        mad (8|M0) r108.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r128.0<1>:f
        mad (8|M0) r109.0<1>:f acc1.0<1;0>:f r89.0<1;0>:f r129.0<1>:f
        mad (8|M0) r110.0<1>:f acc2.0<1;0>:f r90.0<1;0>:f r136.0<1>:f
        mad (8|M0) r111.0<1>:f acc3.0<1;0>:f r91.0<1;0>:f r137.0<1>:f
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r108.0<1;1,0>:f {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r109.0<1;1,0>:f {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r110.0<1;1,0>:f {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r111.0<1;1,0>:f {A@1}
        mov (8|M0) r172.0<1>:f r172.0<4;1,0>:ub
        mov (8|M0) r173.0<1>:f r173.0<4;1,0>:ub
        mov (8|M0) r174.0<1>:f r174.0<4;1,0>:ub
        mov (8|M0) r175.0<1>:f r175.0<4;1,0>:ub
        mov (8|M0) r168.0<1>:f r168.0<4;1,0>:ub
        mov (8|M0) r169.0<1>:f r169.0<4;1,0>:ub
        mov (8|M0) r170.0<1>:f r170.0<4;1,0>:ub
        mov (8|M0) r171.0<1>:f r171.0<4;1,0>:ub
        mov (8|M0) r164.0<1>:f r164.0<4;1,0>:ub
        mov (8|M0) r165.0<1>:f r165.0<4;1,0>:ub
        mov (8|M0) r166.0<1>:f r166.0<4;1,0>:ub
        mov (8|M0) r167.0<1>:f r167.0<4;1,0>:ub
        mov (8|M0) r160.0<1>:f r112.0<4;1,0>:ub
        mov (8|M0) r161.0<1>:f r113.0<4;1,0>:ub
        mov (8|M0) r162.0<1>:f r114.0<4;1,0>:ub
        mov (8|M0) r163.0<1>:f r115.0<4;1,0>:ub
        mad (8|M0) r172.0<1>:f r19.4<0;0>:f r172.0<1;0>:f r176.4<0>:f {F@4}
        mad (8|M0) r173.0<1>:f r19.5<0;0>:f r173.0<1;0>:f r176.5<0>:f {F@4}
        mad (8|M0) r174.0<1>:f r19.6<0;0>:f r174.0<1;0>:f r176.6<0>:f {F@4}
        mad (8|M0) r175.0<1>:f r19.7<0;0>:f r175.0<1;0>:f r176.7<0>:f {F@4}
        mad (8|M0) r168.0<1>:f r19.4<0;0>:f r168.0<1;0>:f r176.4<0>:f {F@4}
        mad (8|M0) r169.0<1>:f r19.5<0;0>:f r169.0<1;0>:f r176.5<0>:f {F@4}
        mad (8|M0) r170.0<1>:f r19.6<0;0>:f r170.0<1;0>:f r176.6<0>:f {F@4}
        mad (8|M0) r171.0<1>:f r19.7<0;0>:f r171.0<1;0>:f r176.7<0>:f {F@4}
        mul (8|M0) acc0.0<1>:f r172.0<1;1,0>:f r150.0<1;1,0>:f {F@4}
        mad (8|M0) r164.0<1>:f r19.4<0;0>:f r164.0<1;0>:f r176.4<0>:f {F@4}
        mul (8|M0) acc1.0<1>:f r173.0<1;1,0>:f r151.0<1;1,0>:f {F@4}
        mad (8|M0) r165.0<1>:f r19.5<0;0>:f r165.0<1;0>:f r176.5<0>:f {F@4}
        mul (8|M0) acc2.0<1>:f r174.0<1;1,0>:f r158.0<1;1,0>:f {F@4}
        mad (8|M0) r166.0<1>:f r19.6<0;0>:f r166.0<1;0>:f r176.6<0>:f {F@4}
        mul (8|M0) acc3.0<1>:f r175.0<1;1,0>:f r159.0<1;1,0>:f {F@4}
        mad (8|M0) r167.0<1>:f r19.7<0;0>:f r167.0<1;0>:f r176.7<0>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r148.0<1>:f {F@4}
        mad (8|M0) r160.0<1>:f r19.4<0;0>:f r160.0<1;0>:f r176.4<0>:f {F@4}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r169.0<1;0>:f r149.0<1>:f {F@4}
        mad (8|M0) r161.0<1>:f r19.5<0;0>:f r161.0<1;0>:f r176.5<0>:f {F@4}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r156.0<1>:f {F@4}
        mad (8|M0) r162.0<1>:f r19.6<0;0>:f r162.0<1;0>:f r176.6<0>:f {F@4}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r171.0<1;0>:f r157.0<1>:f {F@4}
        mad (8|M0) r163.0<1>:f r19.7<0;0>:f r163.0<1;0>:f r176.7<0>:f {F@4}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r146.0<1>:f {F@4}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r165.0<1;0>:f r147.0<1>:f {F@4}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r166.0<1;0>:f r154.0<1>:f {F@4}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r167.0<1;0>:f r155.0<1>:f {F@4}
        mad (8|M0) r108.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r144.0<1>:f {F@4}
        mad (8|M0) r109.0<1>:f acc1.0<1;0>:f r161.0<1;0>:f r145.0<1>:f {F@4}
        mad (8|M0) r110.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r152.0<1>:f {F@4}
        mad (8|M0) r111.0<1>:f acc3.0<1;0>:f r163.0<1;0>:f r153.0<1>:f {F@4}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r108.0<1;1,0>:f {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r109.0<1;1,0>:f {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r110.0<1;1,0>:f {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r111.0<1;1,0>:f {A@1}
(W&f0.0) jmpi Lblock
// Match dense_q5k reduction distances 4, 2, 1.
(W)     mov (4|M0) r4.0<1>:ud r20.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r5.0<1>:f r20.0<1;1,0>:f r4.0<1;1,0>:f {A@1}
(W)     add (1|M0) r6.0<1>:f r5.0<0;1,0>:f r5.2<0;1,0>:f {A@1}
(W)     add (1|M0) r6.1<1>:f r5.1<0;1,0>:f r5.3<0;1,0>:f
(W)     add (1|M0) r28.0<1>:f r6.0<0;1,0>:f r6.1<0;1,0>:f {A@1}
(W)     mov (1|M0) r4.0<1>:ud r3.1<0;1,0>:ud
(W)     send.ugm (1|M0) null r4 r28:1 a0.2 0x22008504 {ExBSO,A@1,$0}
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
// One Q8_0 row per subgroup. Lane l processes panels l and l+8, advancing by 16 each iteration.
// The two accumulators preserve the logical SIMD16 order of dense_proj_q8.
Lrates:
(W)     mov (8|M0) r16.0<1>:uw 0x76543210:v
// Eight rows share a tile: 128-byte weight pieces and 16-byte scale pieces take turns by row.
(W)     and (1|M0) r17.1<1>:ud r3.0<0;1,0>:ud 7:w
(W)     and (1|M0) r17.2<1>:ud r3.0<0;1,0>:ud -8:w
(W)     shl (1|M0) r17.3<1>:ud r17.1<0;1,0>:ud 7:w {I@2}
(W)     shl (1|M0) r17.4<1>:ud r17.1<0;1,0>:ud 4:w
(W)     shl (1|M0) r17.5<1>:ud r17.2<0;1,0>:ud 11:w {I@3}
(W)     shl (1|M0) r17.6<1>:ud r17.2<0;1,0>:ud 7:w
(W)     add (1|M0) r17.0<1>:ud r17.5<0;1,0>:ud r17.3<0;1,0>:ud {I@2}
(W)     add (1|M0) r14.0<1>:ud r17.6<0;1,0>:ud r17.4<0;1,0>:ud {I@2}
(W)     shl (1|M0) r15.0<1>:ud r3.0<0;1,0>:ud 2:w
(W)     mov (1|M0) r3.2<1>:d 8:w
        shl (8|M0) r4.0<1>:ud r16.0<1;1,0>:uw 6:w {A@1}
        shl (8|M0) r12.0<1>:ud r16.0<1;1,0>:uw 4:w
        add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r17.0<0;1,0>:ud {A@1}
        add (8|M0) r13.0<1>:ud r12.0<1;1,0>:ud 1024:uw {A@1}
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 16:uw
        add (8|M0) r6.0<1>:ud r4.0<1;1,0>:ud 32:uw
        add (8|M0) r7.0<1>:ud r4.0<1;1,0>:ud 48:uw
        add (8|M0) r8.0<1>:ud r4.0<1;1,0>:ud 512:uw
        add (8|M0) r9.0<1>:ud r4.0<1;1,0>:ud 528:uw
        add (8|M0) r10.0<1>:ud r4.0<1;1,0>:ud 544:uw
        add (8|M0) r11.0<1>:ud r4.0<1;1,0>:ud 560:uw
        mov (8|M0) r20.0<1>:f 0.0:f
        mov (8|M0) r21.0<1>:f 0.0:f
        sync.nop null {A@1}
Lpanels:
        send.ugm (8|M0) r32 r4 null:0 a0.0 0x22403500 {ExBSO,$0}
        send.ugm (8|M0) r36 r5 null:0 a0.0 0x22403500 {ExBSO,$1}
        send.ugm (8|M0) r40 r6 null:0 a0.0 0x22403500 {ExBSO,$2}
        send.ugm (8|M0) r44 r7 null:0 a0.0 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r48 r8 null:0 a0.0 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r52 r9 null:0 a0.0 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r56 r10 null:0 a0.0 0x22403500 {ExBSO,$6}
        send.ugm (8|M0) r60 r11 null:0 a0.0 0x22403500 {ExBSO,$7}
        send.ugm (8|M0) r64 r12 null:0 a0.3 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r68 r13 null:0 a0.3 0x22403500 {ExBSO,$9}
(W)     send.ugm (1|M0) r72 r14 null:0 a0.4 0x2210B500 {ExBSO,$10}
(W)     add (1|M0) r3.2<1>:d r3.2<0;1,0>:d -1:w
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r3.2<0;1,0>:d 0:w {A@1}
        sync.allwr ($8,$9,$10,$14,$4,$5)
(W)     mov (1|M0) r74.0<1>:f r72.0<0;1,0>:hf
(W)     mov (1|M0) r74.1<1>:f r72.0<0;1,0>:hf
(W)     mov (1|M0) r74.2<1>:f r72.1<0;1,0>:hf
(W)     mov (1|M0) r74.3<1>:f r72.1<0;1,0>:hf
(W)     mov (1|M0) r74.4<1>:f r72.2<0;1,0>:hf
(W)     mov (1|M0) r74.5<1>:f r72.2<0;1,0>:hf
(W)     mov (1|M0) r74.6<1>:f r72.3<0;1,0>:hf
(W)     mov (1|M0) r74.7<1>:f r72.3<0;1,0>:hf
(W)     mov (1|M0) r75.0<1>:f r72.4<0;1,0>:hf
(W)     mov (1|M0) r75.1<1>:f r72.4<0;1,0>:hf
(W)     mov (1|M0) r75.2<1>:f r72.5<0;1,0>:hf
(W)     mov (1|M0) r75.3<1>:f r72.5<0;1,0>:hf
(W)     mov (1|M0) r75.4<1>:f r72.6<0;1,0>:hf
(W)     mov (1|M0) r75.5<1>:f r72.6<0;1,0>:hf
(W)     mov (1|M0) r75.6<1>:f r72.7<0;1,0>:hf
(W)     mov (1|M0) r75.7<1>:f r72.7<0;1,0>:hf
        mov (8|M0) r104.0<4>:ub r64.3<4;1,0>:ub
        mov (8|M0) r105.0<4>:ub r65.3<4;1,0>:ub
        mov (8|M0) r122.0<4>:ub r66.3<4;1,0>:ub
        mov (8|M0) r107.0<4>:ub r67.3<4;1,0>:ub
        mov (8|M0) r108.0<4>:ub r68.3<4;1,0>:ub
        mov (8|M0) r109.0<4>:ub r69.3<4;1,0>:ub
        mov (8|M0) r110.0<4>:ub r70.3<4;1,0>:ub
        mov (8|M0) r111.0<4>:ub r71.3<4;1,0>:ub
        mov (8|M0) r96.0<4>:ub r64.2<4;1,0>:ub
        mov (8|M0) r97.0<4>:ub r65.2<4;1,0>:ub
        mov (8|M0) r98.0<4>:ub r66.2<4;1,0>:ub
        mov (8|M0) r99.0<4>:ub r67.2<4;1,0>:ub
        mov (8|M0) r100.0<4>:ub r68.2<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r69.2<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r70.2<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r71.2<4;1,0>:ub
        mov (8|M0) r88.0<4>:ub r64.1<4;1,0>:ub
        mov (8|M0) r89.0<4>:ub r65.1<4;1,0>:ub
        mov (8|M0) r90.0<4>:ub r66.1<4;1,0>:ub
        mov (8|M0) r91.0<4>:ub r67.1<4;1,0>:ub
        mov (8|M0) r92.0<4>:ub r68.1<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r69.1<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r70.1<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r71.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r104.0<1>:f r104.0<4;1,0>:b
        mov (8|M0) r105.0<1>:f r105.0<4;1,0>:b
        mov (8|M0) r122.0<1>:f r122.0<4;1,0>:b
        mov (8|M0) r107.0<1>:f r107.0<4;1,0>:b
        mov (8|M0) r108.0<1>:f r108.0<4;1,0>:b
        mov (8|M0) r109.0<1>:f r109.0<4;1,0>:b
        mov (8|M0) r110.0<1>:f r110.0<4;1,0>:b
        mov (8|M0) r111.0<1>:f r111.0<4;1,0>:b
        mov (8|M0) r96.0<1>:f r96.0<4;1,0>:b
        mov (8|M0) r97.0<1>:f r97.0<4;1,0>:b
        mov (8|M0) r98.0<1>:f r98.0<4;1,0>:b
        mov (8|M0) r99.0<1>:f r99.0<4;1,0>:b
        mov (8|M0) r100.0<1>:f r100.0<4;1,0>:b
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:b
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:b
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:b
        mov (8|M0) r88.0<1>:f r88.0<4;1,0>:b
        mov (8|M0) r89.0<1>:f r89.0<4;1,0>:b
        mov (8|M0) r90.0<1>:f r90.0<4;1,0>:b
        mov (8|M0) r91.0<1>:f r91.0<4;1,0>:b
        mov (8|M0) r92.0<1>:f r92.0<4;1,0>:b
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:b
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:b
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:b
        mov (8|M0) r80.0<1>:f r64.0<4;1,0>:b
        mov (8|M0) r81.0<1>:f r65.0<4;1,0>:b
        mov (8|M0) r82.0<1>:f r66.0<4;1,0>:b
        mov (8|M0) r83.0<1>:f r67.0<4;1,0>:b
        mov (8|M0) r84.0<1>:f r68.0<4;1,0>:b
        mov (8|M0) r121.0<1>:f r69.0<4;1,0>:b
        mov (8|M0) r86.0<1>:f r70.0<4;1,0>:b
        mov (8|M0) r87.0<1>:f r71.0<4;1,0>:b
        sync.nop null {A@1}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
// Contract panel words 1, 0, 2, 3 in that order, high byte first.
        mul (8|M0) acc0.0<1>:f r105.0<1;1,0>:f r39.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r109.0<1;1,0>:f r55.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r97.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r93.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r122.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r94.0<1;0>:f r57.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r107.0<1;0>:f r47.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r99.0<1;0>:f r46.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r95.0<1;0>:f r61.0<1>:f
// The two row sums are in r79 and r120, so that no mad below reads three registers of one parity.
        mad (8|M0) r79.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r44.0<1>:f
        mad (8|M0) r120.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r60.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r79.0<1;0>:f r74.0<1>:f {A@1}
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r120.0<1;0>:f r75.0<1>:f {A@1}
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 1024:uw
        add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1024:uw
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1024:uw
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 1024:uw
        add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 1024:uw
        add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 1024:uw
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 1024:uw
        add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud 1024:uw
        add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud 2048:uw
        add (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud 2048:uw
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 128:uw
        sync.nop null {A@1}
(W&f0.0) jmpi Lpanels
// Reduce adjacent pairs within each group of eight and combine the two halves last.
(W)     add (1|M0) r22.0<1>:f r20.0<0;1,0>:f r20.1<0;1,0>:f {A@1}
(W)     add (1|M0) r22.1<1>:f r20.2<0;1,0>:f r20.3<0;1,0>:f {A@1}
(W)     add (1|M0) r22.2<1>:f r20.4<0;1,0>:f r20.5<0;1,0>:f {A@1}
(W)     add (1|M0) r22.3<1>:f r20.6<0;1,0>:f r20.7<0;1,0>:f {A@1}
(W)     add (1|M0) r23.0<1>:f r21.0<0;1,0>:f r21.1<0;1,0>:f {A@1}
(W)     add (1|M0) r23.1<1>:f r21.2<0;1,0>:f r21.3<0;1,0>:f {A@1}
(W)     add (1|M0) r23.2<1>:f r21.4<0;1,0>:f r21.5<0;1,0>:f {A@1}
(W)     add (1|M0) r23.3<1>:f r21.6<0;1,0>:f r21.7<0;1,0>:f {A@1}
(W)     add (1|M0) r24.0<1>:f r22.0<0;1,0>:f r22.1<0;1,0>:f {A@1}
(W)     add (1|M0) r24.1<1>:f r22.2<0;1,0>:f r22.3<0;1,0>:f {A@1}
(W)     add (1|M0) r25.0<1>:f r23.0<0;1,0>:f r23.1<0;1,0>:f {A@1}
(W)     add (1|M0) r25.1<1>:f r23.2<0;1,0>:f r23.3<0;1,0>:f {A@1}
(W)     add (1|M0) r26.0<1>:f r24.0<0;1,0>:f r24.1<0;1,0>:f {A@1}
(W)     add (1|M0) r29.0<1>:f r25.0<0;1,0>:f r25.1<0;1,0>:f {A@1}
(W)     add (1|M0) r28.0<1>:f r26.0<0;1,0>:f r29.0<0;1,0>:f {A@1}
(W)     send.ugm (1|M0) null r15 r28:1 a0.5 0x22008504 {ExBSO,A@1,$0}
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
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
