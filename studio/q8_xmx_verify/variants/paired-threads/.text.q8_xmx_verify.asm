// One native SIMD8 subgroup per eight Q8_0 outputs. Lane l owns row
// 32*group + 8*subgroup + l. The eight DPAS results are token rows.
L0:
// Fetch the cross-thread constants (arguments) into r2..r3.
(W)      mov (8|M0) r126.0<1>:ud 0x0:ud
(W)      and (1|M0) r126.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)      add (1|M0) r126.2<1>:ud r126.2<0;1,0>:ud 0x0:ud {I@1}
(W)      send.dc0 (8|M0) r2 r126 null:0 0x0 0x022843FD {A@1,$0}
(W)      mov (8|M0) r1.0<1>:ud r0.0<1;1,0>:ud
(W)      or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
        sync.nop null {Compacted,A@1}
        sync.nop null {Compacted,$0.dst}

(W)      mov (1|M0) r3.2<1>:ud r1.8<0;1,0>:ub
(W)      shl (1|M0) r3.3<1>:ud r1.1<0;1,0>:ud 2:w
(W)      add (1|M0) r3.4<1>:d r3.3<0;1,0>:d r3.2<0;1,0>:d {A@1}
(W)      shl (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 3:w {A@1}
// Threads run in pairs, and a jump takes both. The pair leaves if its first row is past the end; a second thread without
// rows of its own repeats its partner's rows and stores the same values.
(W)     and (1|M0)               r3.3<1>:ud    r3.4<0;1,0>:ud    0xFFFFFFF0:ud              {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.3<0;1,0>:ud    r2.4<0;1,0>:ud             {I@1}
(W&~f1.0)jmpi                                Lend
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r3.4<0;1,0>:ud    r2.4<0;1,0>:ud
(W&f0.0) mov (1|M0)              r3.4<1>:ud    r3.3<0;1,0>:ud                             {I@1}
// Surfaces for the loads and the stores.
(W)      mov (1|M0) a0.0<1>:ud r2.5<0;1,0>:d
(W)      mov (1|M0) a0.1<1>:ud r2.6<0;1,0>:d
(W)      mov (1|M0) a0.2<1>:ud r2.7<0;1,0>:d
(W)      mov (1|M0) a0.3<1>:ud r3.0<0;1,0>:d

        mov (8|M0) r7.0<1>:w 0x76543210:v
// The eight rows share a tile: 128 bytes of weights and 16 bytes of scales a lane.
(W)     mul (1|M0) r105.0<1>:ud r3.4<0;1,0>:ud r2.6<0;1,0>:uw {A@1}
        shl (8|M0) r106.0<1>:ud r7.0<1;1,0>:uw 7:w
        shl (8|M0) r107.0<1>:ud r7.0<1;1,0>:uw 4:w
(W)     shr (1|M0) r105.1<1>:ud r105.0<0;1,0>:ud 4:w {I@3}
        add (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud r105.0<0;1,0>:ud {I@3}
        add (8|M0) r107.0<1>:ud r107.0<1;1,0>:ud r105.1<0;1,0>:ud {I@2}
        mov (8|M0) r4.0<1>:ud r106.0<1;1,0>:ud {I@2}
        add (8|M0) r5.0<1>:ud r106.0<1;1,0>:ud 32:w
        mov (8|M0) r6.0<1>:ud r107.0<1;1,0>:ud {I@3}
(W)     mov (1|M0) r7.0<1>:ud 0:ud
(W)     shr (1|M0) r3.5<1>:ud r2.3<0;1,0>:ud 6:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 0:ud {I@1}
(W&f0.0) jmpi Lend
(W)     shl (1|M0) r3.6<1>:ud r3.4<0;1,0>:ud 2:w
(W)     shl (1|M0) r3.7<1>:ud r2.4<0;1,0>:ud 2:w
// The fixed eight-token pack begins with K bytes of FP32 scales. Each
// 32-channel block has 256 signed high bytes followed by 256 unsigned lows.
(W)     add (1|M0) r8.0<1>:ud r2.3<0;1,0>:ud 0:w
(W)     add (1|M0) r9.0<1>:ud r2.3<0;1,0>:ud 256:w
(W)     add (1|M0) r10.0<1>:ud r2.3<0;1,0>:ud 512:w
(W)     add (1|M0) r11.0<1>:ud r2.3<0;1,0>:ud 768:w
        mov (8|M0) r16.0<1>:f 0.0:f
        mov (8|M0) r17.0<1>:f 0.0:f
        mov (8|M0) r18.0<1>:f 0.0:f
        mov (8|M0) r19.0<1>:f 0.0:f
        mov (8|M0) r20.0<1>:f 0.0:f
        mov (8|M0) r21.0<1>:f 0.0:f
        mov (8|M0) r22.0<1>:f 0.0:f
        mov (8|M0) r23.0<1>:f 0.0:f
// Two sets of registers take turns: the next 64 channels load while the current ones are multiplied.
// K is a multiple of 256, so the loop does two steps a round. The last step loads nothing.
        sync.nop null {A@1}
        send.ugm (8|M0) r24 r4 null:0 a0.1 0x22804500 {ExBSO,$0}
        send.ugm (8|M0) r32 r5 null:0 a0.1 0x22804500 {ExBSO,$1}
        send.ugm (8|M0) r12 r6 null:0 a0.2 0x22100500 {ExBSO,$2}
(W)     send.ugm (1|M0) r14 r7 null:0 a0.0 0x2220D500 {ExBSO,$3}
(W)     send.ugm (1|M0) r40 r8 null:0 a0.0 0x2300F700 {ExBSO,$4}
(W)     send.ugm (1|M0) r56 r10 null:0 a0.0 0x2300F700 {ExBSO,$5}
        sync.allrd ($0,$1,$2,$3,$4,$5)
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 64:w
// r7 counts 64 a step: two steps to a weight piece, four to a scale piece.
(W)     and (1|M0) r108.0<1>:ud r7.0<0;1,0>:ud 64:w {I@1}
(W)     and (1|M0) r108.1<1>:ud r7.0<0;1,0>:ud -128:w
(W)     and (1|M0) r108.2<1>:ud r7.0<0;1,0>:ud 192:w
(W)     and (1|M0) r108.3<1>:ud r7.0<0;1,0>:ud -256:w
(W)     shl (1|M0) r108.1<1>:ud r108.1<0;1,0>:ud 3:w {I@3}
(W)     shr (1|M0) r108.2<1>:ud r108.2<0;1,0>:ud 4:w {I@3}
(W)     shr (1|M0) r108.3<1>:ud r108.3<0;1,0>:ud 1:w {I@3}
        add3 (8|M0) r4.0<1>:d r106.0<1;0>:d r108.0<0;0>:d r108.1<0>:d {I@3}
        add3 (8|M0) r6.0<1>:d r107.0<1;0>:d r108.2<0;0>:d r108.3<0>:d {I@2}
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 32:w {I@2}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 1024:w
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 1024:w
Lloop:
        sync.nop null {A@1}
        send.ugm (8|M0) r128 r4 null:0 a0.1 0x22804500 {ExBSO,$6}
        send.ugm (8|M0) r136 r5 null:0 a0.1 0x22804500 {ExBSO,$7}
        send.ugm (8|M0) r177 r6 null:0 a0.2 0x22100500 {ExBSO,$12}
(W)     send.ugm (1|M0) r178 r7 null:0 a0.0 0x2220D500 {ExBSO,$13}
(W)     send.ugm (1|M0) r144 r8 null:0 a0.0 0x2300F700 {ExBSO,$14}
(W)     send.ugm (1|M0) r160 r10 null:0 a0.0 0x2300F700 {ExBSO,$15}
        sync.allrd ($6,$7,$12,$13,$14,$15)
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 64:w
// r7 counts 64 a step: two steps to a weight piece, four to a scale piece.
(W)     and (1|M0) r108.0<1>:ud r7.0<0;1,0>:ud 64:w {I@1}
(W)     and (1|M0) r108.1<1>:ud r7.0<0;1,0>:ud -128:w
(W)     and (1|M0) r108.2<1>:ud r7.0<0;1,0>:ud 192:w
(W)     and (1|M0) r108.3<1>:ud r7.0<0;1,0>:ud -256:w
(W)     shl (1|M0) r108.1<1>:ud r108.1<0;1,0>:ud 3:w {I@3}
(W)     shr (1|M0) r108.2<1>:ud r108.2<0;1,0>:ud 4:w {I@3}
(W)     shr (1|M0) r108.3<1>:ud r108.3<0;1,0>:ud 1:w {I@3}
        add3 (8|M0) r4.0<1>:d r106.0<1;0>:d r108.0<0;0>:d r108.1<0>:d {I@3}
        add3 (8|M0) r6.0<1>:d r107.0<1;0>:d r108.2<0;0>:d r108.3<0>:d {I@2}
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 32:w {I@2}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 1024:w
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 1024:w
        sync.allwr ($0,$4)
        dpas.8x8 (8|M0) r72:d null:d r24:b r40.0:b {$8}
        sync.allwr ($1,$5)
        dpas.8x8 (8|M0) r80:d null:d r32:b r56.0:b {$9}
        sync.allwr ($2,$3)
// Each lane reads one pair of consecutive FP16 weight scales. Match
// prefill by multiplying scales before the FP32 FMA, in block order.
        mov (8|M0) r104.0<1>:uw r12.0<2;1,0>:uw
        mov (8|M0) r13.0<1>:f r104.0<1;1,0>:hf {A@1}
        sync.allwr ($8)
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r72:d r72:d r24:b r48.0:ub {$10}
        mul (8|M0) r88.0<1>:f r14.0<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r89.0<1>:f r14.1<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r90.0<1>:f r14.2<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r91.0<1>:f r14.3<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r92.0<1>:f r14.4<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r93.0<1>:f r14.5<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r94.0<1>:f r14.6<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r95.0<1>:f r14.7<0;1,0>:f r13.0<1;1,0>:f
        mov (8|M0) r104.0<1>:uw r12.1<2;1,0>:uw
        mov (8|M0) r13.0<1>:f r104.0<1;1,0>:hf {A@1}
        sync.allwr ($9)
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r80:d r80:d r32:b r64.0:ub {$11}
        mul (8|M0) r96.0<1>:f r15.0<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r97.0<1>:f r15.1<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r98.0<1>:f r15.2<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r99.0<1>:f r15.3<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r100.0<1>:f r15.4<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r101.0<1>:f r15.5<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r102.0<1>:f r15.6<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r103.0<1>:f r15.7<0;1,0>:f r13.0<1;1,0>:f
        sync.allwr ($10)
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r88.0<1;0>:f r72.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r89.0<1;0>:f r73.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r90.0<1;0>:f r74.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r91.0<1;0>:f r75.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r92.0<1;0>:f r76.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r93.0<1;0>:f r77.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r94.0<1;0>:f r78.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r95.0<1;0>:f r79.0<1>:f
        sync.allwr ($11)
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r96.0<1;0>:f r80.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r97.0<1;0>:f r81.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r98.0<1;0>:f r82.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r99.0<1;0>:f r83.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r100.0<1;0>:f r84.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r101.0<1;0>:f r85.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r102.0<1;0>:f r86.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r103.0<1;0>:f r87.0<1>:f
        sync.nop null {A@1}
(W)     add (1|M0) r3.5<1>:d r3.5<0;1,0>:d -2:w
(W)     cmp (8|M0) (gt)f0.1 null<1>:d r3.5<0;1,0>:d 0:w {A@1}
        sync.nop null {A@1}
(W&~f0.1) jmpi Llast
        send.ugm (8|M0) r24 r4 null:0 a0.1 0x22804500 {ExBSO,$0}
        send.ugm (8|M0) r32 r5 null:0 a0.1 0x22804500 {ExBSO,$1}
        send.ugm (8|M0) r12 r6 null:0 a0.2 0x22100500 {ExBSO,$2}
(W)     send.ugm (1|M0) r14 r7 null:0 a0.0 0x2220D500 {ExBSO,$3}
(W)     send.ugm (1|M0) r40 r8 null:0 a0.0 0x2300F700 {ExBSO,$4}
(W)     send.ugm (1|M0) r56 r10 null:0 a0.0 0x2300F700 {ExBSO,$5}
        sync.allrd ($0,$1,$2,$3,$4,$5)
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 64:w
// r7 counts 64 a step: two steps to a weight piece, four to a scale piece.
(W)     and (1|M0) r108.0<1>:ud r7.0<0;1,0>:ud 64:w {I@1}
(W)     and (1|M0) r108.1<1>:ud r7.0<0;1,0>:ud -128:w
(W)     and (1|M0) r108.2<1>:ud r7.0<0;1,0>:ud 192:w
(W)     and (1|M0) r108.3<1>:ud r7.0<0;1,0>:ud -256:w
(W)     shl (1|M0) r108.1<1>:ud r108.1<0;1,0>:ud 3:w {I@3}
(W)     shr (1|M0) r108.2<1>:ud r108.2<0;1,0>:ud 4:w {I@3}
(W)     shr (1|M0) r108.3<1>:ud r108.3<0;1,0>:ud 1:w {I@3}
        add3 (8|M0) r4.0<1>:d r106.0<1;0>:d r108.0<0;0>:d r108.1<0>:d {I@3}
        add3 (8|M0) r6.0<1>:d r107.0<1;0>:d r108.2<0;0>:d r108.3<0>:d {I@2}
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 32:w {I@2}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 1024:w
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 1024:w
Llast:
        sync.allwr ($6,$14)
        dpas.8x8 (8|M0) r72:d null:d r128:b r144.0:b {$8}
        sync.allwr ($7,$15)
        dpas.8x8 (8|M0) r80:d null:d r136:b r160.0:b {$9}
        sync.allwr ($12,$13)
// Each lane reads one pair of consecutive FP16 weight scales. Match
// prefill by multiplying scales before the FP32 FMA, in block order.
        mov (8|M0) r104.0<1>:uw r177.0<2;1,0>:uw
        mov (8|M0) r13.0<1>:f r104.0<1;1,0>:hf {A@1}
        sync.allwr ($8)
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r72:d r72:d r128:b r152.0:ub {$10}
        mul (8|M0) r88.0<1>:f r178.0<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r89.0<1>:f r178.1<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r90.0<1>:f r178.2<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r91.0<1>:f r178.3<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r92.0<1>:f r178.4<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r93.0<1>:f r178.5<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r94.0<1>:f r178.6<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r95.0<1>:f r178.7<0;1,0>:f r13.0<1;1,0>:f
        mov (8|M0) r104.0<1>:uw r177.1<2;1,0>:uw
        mov (8|M0) r13.0<1>:f r104.0<1;1,0>:hf {A@1}
        sync.allwr ($9)
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r80:d r80:d r136:b r168.0:ub {$11}
        mul (8|M0) r96.0<1>:f r179.0<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r97.0<1>:f r179.1<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r98.0<1>:f r179.2<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r99.0<1>:f r179.3<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r100.0<1>:f r179.4<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r101.0<1>:f r179.5<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r102.0<1>:f r179.6<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r103.0<1>:f r179.7<0;1,0>:f r13.0<1;1,0>:f
        sync.allwr ($10)
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r88.0<1;0>:f r72.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r89.0<1;0>:f r73.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r90.0<1;0>:f r74.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r91.0<1;0>:f r75.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r92.0<1;0>:f r76.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r93.0<1;0>:f r77.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r94.0<1;0>:f r78.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r95.0<1;0>:f r79.0<1>:f
        sync.allwr ($11)
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r96.0<1;0>:f r80.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r97.0<1;0>:f r81.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r98.0<1;0>:f r82.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r99.0<1;0>:f r83.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r100.0<1;0>:f r84.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r101.0<1;0>:f r85.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r102.0<1;0>:f r86.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r103.0<1;0>:f r87.0<1>:f
        sync.nop null {A@1}
(W&f0.1) jmpi Lloop
// The packed inputs are padded. Store only the live verification prefix.
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.2<0;1,0>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r40.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r40 r16:1 a0.3 0x2200C504 {ExBSO,A@1,$0}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.2<0;1,0>:ud 1:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r41.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r41 r17:1 a0.3 0x2200C504 {ExBSO,A@1,$1}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.2<0;1,0>:ud 2:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r42.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r42 r18:1 a0.3 0x2200C504 {ExBSO,A@1,$2}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.2<0;1,0>:ud 3:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r43.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r43 r19:1 a0.3 0x2200C504 {ExBSO,A@1,$3}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.2<0;1,0>:ud 4:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r44.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r44 r20:1 a0.3 0x2200C504 {ExBSO,A@1,$4}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.2<0;1,0>:ud 5:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r45.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r45 r21:1 a0.3 0x2200C504 {ExBSO,A@1,$5}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.2<0;1,0>:ud 6:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r46.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r46 r22:1 a0.3 0x2200C504 {ExBSO,A@1,$6}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.2<0;1,0>:ud 7:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r47.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r47 r23:1 a0.3 0x2200C504 {ExBSO,A@1,$7}
Lend:
(W)      mov (8|M0) r127.0<1>:f r1.0<1;1,0>:f
(W)      send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
