// Each SIMD8 subgroup projects one row. The diagonal of the integer DPAS
// pairs each 32-channel weight block with the matching activation block.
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
(W)      cmp (8|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud r2.4<0;1,0>:ud {A@1}
(W&~f1.0)jmpi Lend
// Surfaces for the loads and the stores.
(W)      mov (1|M0) a0.0<1>:ud r2.5<0;1,0>:d
(W)      mov (1|M0) a0.1<1>:ud r2.6<0;1,0>:d
(W)      mov (1|M0) a0.2<1>:ud r2.7<0;1,0>:d
(W)      mov (1|M0) a0.3<1>:ud r3.0<0;1,0>:d

        mov (8|M0) r7.0<1>:w 0x76543210:v
        mov (8|M0) r4.0<1>:f 0.0:f
        mov (8|M0) r5.0<1>:ud r7.0<1;1,0>:uw {A@1}
        shl (8|M0) r6.0<1>:ud r5.0<1;1,0>:ud 9:w {A@1}
        shl (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 5:w {A@1}
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r2.3<0;1,0>:ud {A@1}
        add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 256:w {A@1}
(W)     mul (1|M0) r8.0<1>:ud r3.4<0;1,0>:ud r2.6<0;1,0>:uw {A@1}
(W)     shr (1|M0) r9.0<1>:ud r8.0<0;1,0>:ud 4:w {A@1}
(W)     shr (1|M0) r3.5<1>:ud r2.3<0;1,0>:ud 8:w
(W)     shl (1|M0) r3.6<1>:ud r3.4<0;1,0>:ud 2:w
// Pipeline consecutive 256-channel panels. The last iteration skips
// the speculative read, including for a single panel.
(W)     send.ugm (1|M0) r32 r8 null:0 a0.1 0x2284F500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r10 r9 null:0 a0.2 0x2214B500 {ExBSO,A@1,$1}
        send.ugm (8|M0) r16 r6 null:0 a0.0 0x22884500 {ExBSO,A@1,$2}
        send.ugm (8|M0) r24 r7 null:0 a0.0 0x22884500 {ExBSO,A@1,$3}
        send.ugm (8|M0) r11 r5 null:0 a0.0 0x22180500 {ExBSO,A@1,$4}
        sync.allrd ($0,$1,$2,$3,$4)
Lloop:
        add (1|M0) r3.5<1>:d r3.5<0;1,0>:d -1:w
        cmp (8|M0) (gt)f0.1 null<1>:d r3.5<0;1,0>:d 0:w {A@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 256:w
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 16:w
        add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 256:w
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 4096:w
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 4096:w
(W&~f0.1) jmpi Llast0
(W)     send.ugm (1|M0) r72 r8 null:0 a0.1 0x2284F500 {ExBSO,A@1,$8}
(W)     send.ugm (1|M0) r50 r9 null:0 a0.2 0x2214B500 {ExBSO,A@1,$9}
        send.ugm (8|M0) r56 r6 null:0 a0.0 0x22884500 {ExBSO,A@1,$10}
        send.ugm (8|M0) r64 r7 null:0 a0.0 0x22884500 {ExBSO,A@1,$11}
        send.ugm (8|M0) r51 r5 null:0 a0.0 0x22180500 {ExBSO,A@1,$12}
        sync.allrd ($8,$9,$10,$11,$12)
Llast0:
        sync.allwr ($0,$2)
        dpas.8x8 (8|M0) r40:d null:d r16:b r32.0:b {$5}
        mov (8|M0) r12.0<1>:f r10.0<1;1,0>:hf {$1.dst}
        sync.allwr ($4,$5)
        mul (8|M0) r13.0<1>:f r11.0<1;1,0>:f r12.0<1;1,0>:f {A@1}
        shl (8|M0) r40.0<1>:d r40.0<1;1,0>:d 8:w
        shl (8|M0) r41.0<1>:d r41.0<1;1,0>:d 8:w
        shl (8|M0) r42.0<1>:d r42.0<1;1,0>:d 8:w
        shl (8|M0) r43.0<1>:d r43.0<1;1,0>:d 8:w
        shl (8|M0) r44.0<1>:d r44.0<1;1,0>:d 8:w
        shl (8|M0) r45.0<1>:d r45.0<1;1,0>:d 8:w
        shl (8|M0) r46.0<1>:d r46.0<1;1,0>:d 8:w
        shl (8|M0) r47.0<1>:d r47.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        sync.allwr ($3)
        dpas.8x8 (8|M0) r40:d r40:d r24:ub r32.0:b {$6}
        sync.allwr ($6)
        mov (1|M0) r14.0<1>:f r40.0<0;1,0>:d
        mov (1|M0) r14.1<1>:f r41.1<0;1,0>:d
        mov (1|M0) r14.2<1>:f r42.2<0;1,0>:d
        mov (1|M0) r14.3<1>:f r43.3<0;1,0>:d
        mov (1|M0) r14.4<1>:f r44.4<0;1,0>:d
        mov (1|M0) r14.5<1>:f r45.5<0;1,0>:d
        mov (1|M0) r14.6<1>:f r46.6<0;1,0>:d
        mov (1|M0) r14.7<1>:f r47.7<0;1,0>:d
        sync.nop null {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.0<0;0>:f r14.0<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.1<0;0>:f r14.1<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.2<0;0>:f r14.2<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.3<0;0>:f r14.3<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.4<0;0>:f r14.4<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.5<0;0>:f r14.5<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.6<0;0>:f r14.6<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.7<0;0>:f r14.7<0>:f {A@1}
        sync.nop null {A@1}
(W&~f0.1) jmpi Lstore
        add (1|M0) r3.5<1>:d r3.5<0;1,0>:d -1:w
        cmp (8|M0) (gt)f0.1 null<1>:d r3.5<0;1,0>:d 0:w {A@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 256:w
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 16:w
        add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 256:w
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 4096:w
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 4096:w
(W&~f0.1) jmpi Llast1
(W)     send.ugm (1|M0) r32 r8 null:0 a0.1 0x2284F500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r10 r9 null:0 a0.2 0x2214B500 {ExBSO,A@1,$1}
        send.ugm (8|M0) r16 r6 null:0 a0.0 0x22884500 {ExBSO,A@1,$2}
        send.ugm (8|M0) r24 r7 null:0 a0.0 0x22884500 {ExBSO,A@1,$3}
        send.ugm (8|M0) r11 r5 null:0 a0.0 0x22180500 {ExBSO,A@1,$4}
        sync.allrd ($0,$1,$2,$3,$4)
Llast1:
        sync.allwr ($8,$10)
        dpas.8x8 (8|M0) r40:d null:d r56:b r72.0:b {$5}
        mov (8|M0) r12.0<1>:f r50.0<1;1,0>:hf {$9.dst}
        sync.allwr ($12,$5)
        mul (8|M0) r13.0<1>:f r51.0<1;1,0>:f r12.0<1;1,0>:f {A@1}
        shl (8|M0) r40.0<1>:d r40.0<1;1,0>:d 8:w
        shl (8|M0) r41.0<1>:d r41.0<1;1,0>:d 8:w
        shl (8|M0) r42.0<1>:d r42.0<1;1,0>:d 8:w
        shl (8|M0) r43.0<1>:d r43.0<1;1,0>:d 8:w
        shl (8|M0) r44.0<1>:d r44.0<1;1,0>:d 8:w
        shl (8|M0) r45.0<1>:d r45.0<1;1,0>:d 8:w
        shl (8|M0) r46.0<1>:d r46.0<1;1,0>:d 8:w
        shl (8|M0) r47.0<1>:d r47.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        sync.allwr ($11)
        dpas.8x8 (8|M0) r40:d r40:d r64:ub r72.0:b {$6}
        sync.allwr ($6)
        mov (1|M0) r14.0<1>:f r40.0<0;1,0>:d
        mov (1|M0) r14.1<1>:f r41.1<0;1,0>:d
        mov (1|M0) r14.2<1>:f r42.2<0;1,0>:d
        mov (1|M0) r14.3<1>:f r43.3<0;1,0>:d
        mov (1|M0) r14.4<1>:f r44.4<0;1,0>:d
        mov (1|M0) r14.5<1>:f r45.5<0;1,0>:d
        mov (1|M0) r14.6<1>:f r46.6<0;1,0>:d
        mov (1|M0) r14.7<1>:f r47.7<0;1,0>:d
        sync.nop null {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.0<0;0>:f r14.0<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.1<0;0>:f r14.1<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.2<0;0>:f r14.2<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.3<0;0>:f r14.3<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.4<0;0>:f r14.4<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.5<0;0>:f r14.5<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.6<0;0>:f r14.6<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.7<0;0>:f r14.7<0>:f {A@1}
        sync.nop null {A@1}
(W&f0.1)jmpi Lloop
Lstore:
(W)      mov (1|M0) r7.0<1>:ud r3.6<0;1,0>:ud
(W)      send.ugm (1|M0) null r7 r4:1 a0.3 0x22008504 {ExBSO,A@1,$0}
Lend:
(W)      mov (8|M0) r127.0<1>:f r1.0<1;1,0>:f
(W)      send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
