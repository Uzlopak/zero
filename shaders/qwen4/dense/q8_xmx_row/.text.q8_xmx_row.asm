// The general path projects one output row per SIMD8 subgroup. The diagonal
// of the integer DPAS pairs each weight block with its activation block.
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

(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.3<0;1,0>:ud 512:ud
(W)      mov (1|M0) r3.2<1>:ud r1.8<0;1,0>:ub
(W)      shl (1|M0) r3.3<1>:ud r1.1<0;1,0>:ud 2:w
(W)      add (1|M0) r3.4<1>:d r3.3<0;1,0>:d r3.2<0;1,0>:d {A@1}
(W&~f0.0) jmpi Lbase
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.4<0;1,0>:ud 2048:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Dstart
Lbase:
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
// Eight rows share a tile: 128-byte weight pieces and 16-byte scale pieces take turns by row.
(W)     and (1|M0) r80.1<1>:ud r3.4<0;1,0>:ud 7:w
(W)     and (1|M0) r80.2<1>:ud r3.4<0;1,0>:ud -8:w
(W)     mul (1|M0) r80.3<1>:ud r80.2<0;1,0>:ud r2.6<0;1,0>:uw {I@1}
(W)     shl (1|M0) r80.4<1>:ud r80.1<0;1,0>:ud 7:w
(W)     shl (1|M0) r80.5<1>:ud r80.1<0;1,0>:ud 4:w
(W)     shr (1|M0) r80.6<1>:ud r80.3<0;1,0>:ud 4:w {I@3}
(W)     add (1|M0) r8.0<1>:ud r80.3<0;1,0>:ud r80.4<0;1,0>:ud {I@3}
(W)     add (1|M0) r9.0<1>:ud r80.6<0;1,0>:ud r80.5<0;1,0>:ud {I@2}
(W)     shr (1|M0) r3.5<1>:ud r2.3<0;1,0>:ud 8:w
(W)     shl (1|M0) r3.6<1>:ud r3.4<0;1,0>:ud 2:w
// Pipeline consecutive 256-channel panels. The last iteration skips
// the speculative read, including for a single panel.
(W)     add (1|M0) r81.0<1>:ud r8.0<0;1,0>:ud 1024:w {I@4}
(W)     send.ugm (1|M0) r32 r8 null:0 a0.1 0x2240E500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r36 r81 null:0 a0.1 0x2240E500 {ExBSO,A@1,$7}
(W)     send.ugm (1|M0) r10 r9 null:0 a0.2 0x2214B500 {ExBSO,A@1,$1}
        send.ugm (8|M0) r16 r6 null:0 a0.0 0x22884500 {ExBSO,A@1,$2}
        send.ugm (8|M0) r24 r7 null:0 a0.0 0x22884500 {ExBSO,A@1,$3}
        send.ugm (8|M0) r11 r5 null:0 a0.0 0x22180500 {ExBSO,A@1,$4}
        sync.allrd ($0,$1,$2,$3,$4,$7)
Lloop:
        add (1|M0) r3.5<1>:d r3.5<0;1,0>:d -1:w
        cmp (8|M0) (gt)f0.1 null<1>:d r3.5<0;1,0>:d 0:w {A@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 2048:w
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:w
        add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 256:w
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 4096:w
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 4096:w
(W&~f0.1) jmpi Llast0
(W)     add (1|M0) r81.0<1>:ud r8.0<0;1,0>:ud 1024:w {I@5}
(W)     send.ugm (1|M0) r72 r8 null:0 a0.1 0x2240E500 {ExBSO,A@1,$8}
(W)     send.ugm (1|M0) r76 r81 null:0 a0.1 0x2240E500 {ExBSO,A@1,$13}
(W)     send.ugm (1|M0) r50 r9 null:0 a0.2 0x2214B500 {ExBSO,A@1,$9}
        send.ugm (8|M0) r56 r6 null:0 a0.0 0x22884500 {ExBSO,A@1,$10}
        send.ugm (8|M0) r64 r7 null:0 a0.0 0x22884500 {ExBSO,A@1,$11}
        send.ugm (8|M0) r51 r5 null:0 a0.0 0x22180500 {ExBSO,A@1,$12}
        sync.allrd ($8,$9,$10,$11,$12,$13)
Llast0:
        sync.allwr ($0,$2,$7)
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
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 2048:w
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:w
        add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 256:w
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 4096:w
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 4096:w
(W&~f0.1) jmpi Llast1
(W)     add (1|M0) r81.0<1>:ud r8.0<0;1,0>:ud 1024:w {I@5}
(W)     send.ugm (1|M0) r32 r8 null:0 a0.1 0x2240E500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r36 r81 null:0 a0.1 0x2240E500 {ExBSO,A@1,$7}
(W)     send.ugm (1|M0) r10 r9 null:0 a0.2 0x2214B500 {ExBSO,A@1,$1}
        send.ugm (8|M0) r16 r6 null:0 a0.0 0x22884500 {ExBSO,A@1,$2}
        send.ugm (8|M0) r24 r7 null:0 a0.0 0x22884500 {ExBSO,A@1,$3}
        send.ugm (8|M0) r11 r5 null:0 a0.0 0x22180500 {ExBSO,A@1,$4}
        sync.allrd ($0,$1,$2,$3,$4,$7)
Llast1:
        sync.allwr ($8,$10,$13)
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

// For shared-expert down (512 -> 2048), each SIMD8 lane owns an output row.
// Keep the general dispatch grid and let surplus subgroups exit here.
Dstart:
(W)     shl (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 3:w {A@1}
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud r2.4<0;1,0>:ud {A@1}
(W&~f1.0) jmpi Dend
(W)     mov (1|M0) a0.0<1>:ud r2.5<0;1,0>:d
(W)     mov (1|M0) a0.1<1>:ud r2.6<0;1,0>:d
(W)     mov (1|M0) a0.2<1>:ud r2.7<0;1,0>:d
(W)     mov (1|M0) a0.3<1>:ud r3.0<0;1,0>:d
        mov (8|M0) r7.0<1>:w 0x76543210:v
        mov (8|M0) r4.0<1>:f 0.0:f
        mov (8|M0) r14.0<1>:ud r7.0<1;1,0>:uw {A@1}
        add (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r3.4<0;1,0>:ud {A@1}
// Tile base plus 128 bytes of weights and 16 bytes of scales a lane.
(W)     mul (1|M0) r86.0<1>:ud r3.4<0;1,0>:ud r2.6<0;1,0>:uw {A@1}
        shl (8|M0) r84.0<1>:ud r7.0<1;1,0>:uw 7:w
        shl (8|M0) r85.0<1>:ud r7.0<1;1,0>:uw 4:w
(W)     shr (1|M0) r86.1<1>:ud r86.0<0;1,0>:ud 4:w {I@3}
        add (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud r86.0<0;1,0>:ud {I@3}
        add (8|M0) r85.0<1>:ud r85.0<1;1,0>:ud r86.1<0;1,0>:ud {I@2}
        mov (8|M0) r8.0<1>:ud r84.0<1;1,0>:ud {I@2}
        mov (8|M0) r9.0<1>:ud r85.0<1;1,0>:ud {I@2}
        sync.nop null {A@1}
        shl (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 2:w
(W)     shr (1|M0) r3.5<1>:ud r2.3<0;1,0>:ud 6:w
(W)     mov (1|M0) r3.6<1>:ud 0:ud
(W)     mov (1|M0) r5.0<1>:ud 0:ud
(W)     mov (1|M0) r6.0<1>:ud r2.3<0;1,0>:ud
(W)     add (1|M0) r7.0<1>:ud r2.3<0;1,0>:ud 256:ud
// q16_pack writes only token zero. Zero the other DPAS rows once.
        mov (8|M0) r17.0<1>:ud 0:ud
        mov (8|M0) r18.0<1>:ud 0:ud
        mov (8|M0) r19.0<1>:ud 0:ud
        mov (8|M0) r20.0<1>:ud 0:ud
        mov (8|M0) r21.0<1>:ud 0:ud
        mov (8|M0) r22.0<1>:ud 0:ud
        mov (8|M0) r23.0<1>:ud 0:ud
        mov (8|M0) r25.0<1>:ud 0:ud
        mov (8|M0) r26.0<1>:ud 0:ud
        mov (8|M0) r27.0<1>:ud 0:ud
        mov (8|M0) r28.0<1>:ud 0:ud
        mov (8|M0) r29.0<1>:ud 0:ud
        mov (8|M0) r30.0<1>:ud 0:ud
        mov (8|M0) r31.0<1>:ud 0:ud
        mov (8|M0) r57.0<1>:ud 0:ud
        mov (8|M0) r58.0<1>:ud 0:ud
        mov (8|M0) r59.0<1>:ud 0:ud
        mov (8|M0) r60.0<1>:ud 0:ud
        mov (8|M0) r61.0<1>:ud 0:ud
        mov (8|M0) r62.0<1>:ud 0:ud
        mov (8|M0) r63.0<1>:ud 0:ud
        mov (8|M0) r65.0<1>:ud 0:ud
        mov (8|M0) r66.0<1>:ud 0:ud
        mov (8|M0) r67.0<1>:ud 0:ud
        mov (8|M0) r68.0<1>:ud 0:ud
        mov (8|M0) r69.0<1>:ud 0:ud
        mov (8|M0) r70.0<1>:ud 0:ud
        mov (8|M0) r71.0<1>:ud 0:ud
// The first DPAS result row holds all eight outputs. Load both 32-channel
// blocks together, then apply their scales in order from one word per lane.
Dloop:
        sync.nop null {A@1}
        add (8|M0) r80.0<1>:ud r8.0<1;1,0>:ud 32:ud
        sync.nop null {A@1}
(W)     add (1|M0) r81.0<1>:ud r6.0<0;1,0>:ud 512:ud
        sync.nop null {A@1}
(W)     add (1|M0) r82.0<1>:ud r7.0<0;1,0>:ud 512:ud
        sync.nop null {A@1}
(W)     add (1|M0) r83.0<1>:ud r5.0<0;1,0>:ud 32:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r32 r8 null:0 a0.1 0x22804500 {ExBSO,$0}
        send.ugm (8|M0) r10 r9 null:0 a0.2 0x22100500 {ExBSO,$1}
(W)     send.ugm (1|M0) r16 r6 null:0 a0.0 0x2210C500 {ExBSO,$2}
(W)     send.ugm (1|M0) r24 r7 null:0 a0.0 0x2210C500 {ExBSO,$3}
(W)     send.ugm (1|M0) r11 r5 null:0 a0.0 0x22108500 {ExBSO,$4}
        send.ugm (8|M0) r72 r80 null:0 a0.1 0x22804500 {ExBSO,$7}
(W)     send.ugm (1|M0) r56 r81 null:0 a0.0 0x2210C500 {ExBSO,$8}
(W)     send.ugm (1|M0) r64 r82 null:0 a0.0 0x2210C500 {ExBSO,$9}
(W)     send.ugm (1|M0) r51 r83 null:0 a0.0 0x22108500 {ExBSO,$10}
        sync.allrd ($0,$1,$2,$3,$4,$7,$8,$9,$10)
        sync.allwr ($0,$1,$2,$3,$4)
        mov (8|M0) r12.0<1>:f r10.0<2;1,0>:hf
        sync.nop null {A@1}
        shr (8|M0) r50.0<1>:ud r10.0<1;1,0>:ud 16:w
        sync.nop null {A@1}
        mov (8|M0) r52.0<1>:f r50.0<2;1,0>:hf
        mul (8|M0) r13.0<1>:f r11.0<0;1,0>:f r12.0<1;1,0>:f
        dpas.8x8 (8|M0) r40:d null:d r32:b r16.0:b {$5}
        sync.allwr ($5)
        shl (8|M0) r40.0<1>:d r40.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r40:d r40:d r32:b r24.0:ub {$6}
        sync.allwr ($6)
        mov (8|M0) r40.0<1>:f r40.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r4.0<1>:f r4.0<1;0>:f r13.0<1;0>:f r40.0<1>:f {A@1}
        sync.nop null {A@1}
        sync.allwr ($7,$8,$9,$10)
        mul (8|M0) r53.0<1>:f r51.0<0;1,0>:f r52.0<1;1,0>:f
        dpas.8x8 (8|M0) r40:d null:d r72:b r56.0:b {$5}
        sync.allwr ($5)
        shl (8|M0) r40.0<1>:d r40.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r40:d r40:d r72:b r64.0:ub {$6}
        sync.allwr ($6)
        mov (8|M0) r40.0<1>:f r40.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r4.0<1>:f r4.0<1;0>:f r53.0<1;0>:f r40.0<1>:f {A@1}
        sync.nop null {A@1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 64:ud
// r5 counts 64 a step: two steps to a weight piece, four to a scale piece.
(W)     and (1|M0) r87.0<1>:ud r5.0<0;1,0>:ud 64:w {I@1}
(W)     and (1|M0) r87.1<1>:ud r5.0<0;1,0>:ud -128:w
(W)     and (1|M0) r87.2<1>:ud r5.0<0;1,0>:ud 192:w
(W)     and (1|M0) r87.3<1>:ud r5.0<0;1,0>:ud -256:w
(W)     shl (1|M0) r87.1<1>:ud r87.1<0;1,0>:ud 3:w {I@3}
(W)     shr (1|M0) r87.2<1>:ud r87.2<0;1,0>:ud 4:w {I@3}
(W)     shr (1|M0) r87.3<1>:ud r87.3<0;1,0>:ud 1:w {I@3}
        add3 (8|M0) r8.0<1>:d r84.0<1;0>:d r87.0<0;0>:d r87.1<0>:d {I@3}
        add3 (8|M0) r9.0<1>:d r85.0<1;0>:d r87.2<0;0>:d r87.3<0>:d {I@2}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 1024:ud
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 1024:ud
(W)     add (1|M0) r3.5<1>:d r3.5<0;1,0>:d -1:w
(W)     cmp (8|M0) (gt)f0.1 null<1>:d r3.5<0;1,0>:d 0:w {A@1}
        sync.nop null {A@1}
(W&f0.1) jmpi Dloop
        sync.nop null {A@1}
        send.ugm (8|M0) null r15 r4:1 a0.3 0x22000504 {ExBSO,$0}
        sync.nop null {$0.src}
Dend:
(W)     mov (8|M0) r127.0<1>:f r1.0<1;1,0>:f
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
