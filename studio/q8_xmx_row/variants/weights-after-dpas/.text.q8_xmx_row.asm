// a64-inline with {Compacted} on every instruction that has a compact form.
// The general path projects one output row per SIMD8 subgroup. The diagonal
// of the integer DPAS pairs each weight block with its activation block.
// 64-bit pointers instead of surfaces. Inline payload r1: activations r1.0, weights r1.2, scales r1.4,
// k r1.6, n r1.7. y's pointer comes with the cross-thread data, loaded into r124 and waited for at the store.
// Address payloads are r88..r101; r97..r99 also take carries and low words.
L0:
(W)      or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
        sync.nop null {Compacted,A@1}

(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r1.6<0;1,0>:ud 512:ud
(W)      mov (1|M0) r3.2<1>:ud r0.8<0;1,0>:ub
(W)      shl (1|M0) r3.3<1>:ud r0.1<0;1,0>:ud 2:w
(W)      add (1|M0) r3.4<1>:d r3.3<0;1,0>:d r3.2<0;1,0>:d {A@1}
(W&~f0.0) jmpi Lbase
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r1.7<0;1,0>:ud 2048:ud
        sync.nop null {Compacted,A@1}
(W&f0.0) jmpi Dstart
Lbase:
(W)      cmp (8|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud r1.7<0;1,0>:ud {A@1}
(W&~f1.0)jmpi Lend

        mov (8|M0) r7.0<1>:w 0x76543210:v
        mov (8|M0) r4.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r5.0<1>:ud r7.0<1;1,0>:uw {A@1}
        shl (8|M0) r6.0<1>:ud r5.0<1;1,0>:ud 9:w {A@1}
        shl (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 5:w {A@1}
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r1.6<0;1,0>:ud {Compacted,A@1}
        add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 256:w {A@1}
// Eight rows share a tile: 128-byte weight pieces and 16-byte scale pieces take turns by row.
(W)     and (1|M0) r80.1<1>:ud r3.4<0;1,0>:ud 7:w
(W)     and (1|M0) r80.2<1>:ud r3.4<0;1,0>:ud -8:w
(W)     mul (1|M0) r80.3<1>:ud r80.2<0;1,0>:ud r1.12<0;1,0>:uw {I@1}
(W)     shl (1|M0) r80.4<1>:ud r80.1<0;1,0>:ud 7:w
(W)     shl (1|M0) r80.5<1>:ud r80.1<0;1,0>:ud 4:w
(W)     shr (1|M0) r80.6<1>:ud r80.3<0;1,0>:ud 4:w {I@3}
(W)     add (1|M0) r8.0<1>:ud r80.3<0;1,0>:ud r80.4<0;1,0>:ud {I@3}
(W)     add (1|M0) r9.0<1>:ud r80.6<0;1,0>:ud r80.5<0;1,0>:ud {I@2}
(W)     shr (1|M0) r3.5<1>:ud r1.6<0;1,0>:ud 8:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 0:ud {I@1}
(W&f0.0) jmpi Lend
(W)     shl (1|M0) r3.6<1>:ud r3.4<0;1,0>:ud 2:w
// y's pointer, waited for at Lstore.
(W)      mov (8|M0) r126.0<1>:ud 0x0:ud
(W)      and (1|M0) r126.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)      add (1|M0) r126.2<1>:ud r126.2<0;1,0>:ud 0x0:ud {I@1}
(W)      send.dc0 (8|M0) r124 r126 null:0 0x0 0x022843FD {A@1,$15}
// Pipeline consecutive 256-channel panels. The last iteration skips
// the speculative read, including for a single panel.
// Loads of the shared activations and of the weights alternate, so that not all threads ask for the same lines at once.
// Act lo (r88), act hi (r90), act scales (r92): activations pointer + r6, r7, r5.
        addc (8|M0) r99.0<1>:ud r6.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.1<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r88.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r88.1<2>:ud r98.0<1;1,0>:ud {I@2}
        addc (8|M0) r99.0<1>:ud r7.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.1<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r90.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r90.1<2>:ud r98.0<1;1,0>:ud {I@2}
        addc (8|M0) r99.0<1>:ud r5.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.1<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r92.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r92.1<2>:ud r98.0<1;1,0>:ud {I@2}
// Weights (r94), weights + 1024 (r95), weight scales (r96).
(W)     addc (1|M0) r94.0<1>:ud r8.0<0;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r97.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r94.1<1>:ud r97.0<0;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     addc (1|M0) r95.0<1>:ud r94.0<0;1,0>:ud 1024:ud {AccWrEn,I@3}
(W)     mov (1|M0) r97.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r95.1<1>:ud r97.0<0;1,0>:ud r94.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r96.0<1>:ud r9.0<0;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r97.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r96.1<1>:ud r97.0<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
        send.ugm (8|M0) r16 r88 null:0 0x0 0x04884580 {A@1,$2}
(W)     send.ugm (1|M0) r32 r94 null:0 0x0 0x0244E580 {A@1,$0}
        send.ugm (8|M0) r24 r90 null:0 0x0 0x04884580 {A@1,$3}
(W)     send.ugm (1|M0) r36 r95 null:0 0x0 0x0244E580 {A@1,$7}
        send.ugm (8|M0) r11 r92 null:0 0x0 0x04180580 {A@1,$4}
(W)     send.ugm (1|M0) r10 r96 null:0 0x0 0x0214B580 {A@1,$1}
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
        addc (8|M0) r99.0<1>:ud r6.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.1<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r88.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r88.1<2>:ud r98.0<1;1,0>:ud {I@2}
        addc (8|M0) r99.0<1>:ud r7.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.1<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r90.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r90.1<2>:ud r98.0<1;1,0>:ud {I@2}
        addc (8|M0) r99.0<1>:ud r5.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.1<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r92.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r92.1<2>:ud r98.0<1;1,0>:ud {I@2}
(W)     addc (1|M0) r94.0<1>:ud r8.0<0;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r97.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r94.1<1>:ud r97.0<0;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     addc (1|M0) r95.0<1>:ud r94.0<0;1,0>:ud 1024:ud {AccWrEn,I@3}
(W)     mov (1|M0) r97.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r95.1<1>:ud r97.0<0;1,0>:ud r94.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r96.0<1>:ud r9.0<0;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r97.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r96.1<1>:ud r97.0<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
        send.ugm (8|M0) r56 r88 null:0 0x0 0x04884580 {A@1,$10}
(W)     send.ugm (1|M0) r72 r94 null:0 0x0 0x0244E580 {A@1,$8}
        send.ugm (8|M0) r64 r90 null:0 0x0 0x04884580 {A@1,$11}
(W)     send.ugm (1|M0) r76 r95 null:0 0x0 0x0244E580 {A@1,$13}
        send.ugm (8|M0) r51 r92 null:0 0x0 0x04180580 {A@1,$12}
(W)     send.ugm (1|M0) r50 r96 null:0 0x0 0x0214B580 {A@1,$9}
        sync.allrd ($8,$9,$10,$11,$12,$13)
Llast0:
        sync.allwr ($0,$2,$7)
        dpas.8x8 (8|M0) r40:d null:d r16:b r32.0:b {$5}
        mov (8|M0) r12.0<1>:f r10.0<1;1,0>:hf {$1.dst}
        sync.allwr ($4,$5)
        mul (8|M0) r13.0<1>:f r11.0<1;1,0>:f r12.0<1;1,0>:f {Compacted,A@1}
        shl (8|M0) r40.0<1>:d r40.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r41.0<1>:d r41.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r42.0<1>:d r42.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r43.0<1>:d r43.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r44.0<1>:d r44.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r45.0<1>:d r45.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r46.0<1>:d r46.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r47.0<1>:d r47.0<1;1,0>:d 8:w {Compacted}
        sync.nop null {Compacted,A@1}
        sync.allwr ($3)
        dpas.8x8 (8|M0) r40:d r40:d r24:ub r32.0:b {$6}
        sync.allwr ($6)
        mov (1|M0) r14.0<1>:f r40.0<0;1,0>:d {Compacted}
        mov (1|M0) r14.1<1>:f r41.1<0;1,0>:d {Compacted}
        mov (1|M0) r14.2<1>:f r42.2<0;1,0>:d
        mov (1|M0) r14.3<1>:f r43.3<0;1,0>:d {Compacted}
        mov (1|M0) r14.4<1>:f r44.4<0;1,0>:d
        mov (1|M0) r14.5<1>:f r45.5<0;1,0>:d
        mov (1|M0) r14.6<1>:f r46.6<0;1,0>:d
        mov (1|M0) r14.7<1>:f r47.7<0;1,0>:d
        sync.nop null {Compacted,A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.0<0;0>:f r14.0<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.1<0;0>:f r14.1<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.2<0;0>:f r14.2<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.3<0;0>:f r14.3<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.4<0;0>:f r14.4<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.5<0;0>:f r14.5<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.6<0;0>:f r14.6<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.7<0;0>:f r14.7<0>:f {A@1}
        sync.nop null {Compacted,A@1}
(W&~f0.1) jmpi Lstore
        add (1|M0) r3.5<1>:d r3.5<0;1,0>:d -1:w
        cmp (8|M0) (gt)f0.1 null<1>:d r3.5<0;1,0>:d 0:w {A@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 2048:w
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:w
        add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 256:w
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 4096:w
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 4096:w
(W&~f0.1) jmpi Llast1
        addc (8|M0) r99.0<1>:ud r6.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.1<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r88.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r88.1<2>:ud r98.0<1;1,0>:ud {I@2}
        addc (8|M0) r99.0<1>:ud r7.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.1<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r90.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r90.1<2>:ud r98.0<1;1,0>:ud {I@2}
        addc (8|M0) r99.0<1>:ud r5.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.1<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r92.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r92.1<2>:ud r98.0<1;1,0>:ud {I@2}
(W)     addc (1|M0) r94.0<1>:ud r8.0<0;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r97.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r94.1<1>:ud r97.0<0;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     addc (1|M0) r95.0<1>:ud r94.0<0;1,0>:ud 1024:ud {AccWrEn,I@3}
(W)     mov (1|M0) r97.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r95.1<1>:ud r97.0<0;1,0>:ud r94.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r96.0<1>:ud r9.0<0;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r97.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r96.1<1>:ud r97.0<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
        send.ugm (8|M0) r16 r88 null:0 0x0 0x04884580 {A@1,$2}
(W)     send.ugm (1|M0) r32 r94 null:0 0x0 0x0244E580 {A@1,$0}
        send.ugm (8|M0) r24 r90 null:0 0x0 0x04884580 {A@1,$3}
(W)     send.ugm (1|M0) r36 r95 null:0 0x0 0x0244E580 {A@1,$7}
        send.ugm (8|M0) r11 r92 null:0 0x0 0x04180580 {A@1,$4}
(W)     send.ugm (1|M0) r10 r96 null:0 0x0 0x0214B580 {A@1,$1}
        sync.allrd ($0,$1,$2,$3,$4,$7)
Llast1:
        sync.allwr ($8,$10,$13)
        dpas.8x8 (8|M0) r40:d null:d r56:b r72.0:b {$5}
        mov (8|M0) r12.0<1>:f r50.0<1;1,0>:hf {$9.dst}
        sync.allwr ($12,$5)
        mul (8|M0) r13.0<1>:f r51.0<1;1,0>:f r12.0<1;1,0>:f {Compacted,A@1}
        shl (8|M0) r40.0<1>:d r40.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r41.0<1>:d r41.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r42.0<1>:d r42.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r43.0<1>:d r43.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r44.0<1>:d r44.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r45.0<1>:d r45.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r46.0<1>:d r46.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r47.0<1>:d r47.0<1;1,0>:d 8:w {Compacted}
        sync.nop null {Compacted,A@1}
        sync.allwr ($11)
        dpas.8x8 (8|M0) r40:d r40:d r64:ub r72.0:b {$6}
        sync.allwr ($6)
        mov (1|M0) r14.0<1>:f r40.0<0;1,0>:d {Compacted}
        mov (1|M0) r14.1<1>:f r41.1<0;1,0>:d {Compacted}
        mov (1|M0) r14.2<1>:f r42.2<0;1,0>:d
        mov (1|M0) r14.3<1>:f r43.3<0;1,0>:d {Compacted}
        mov (1|M0) r14.4<1>:f r44.4<0;1,0>:d
        mov (1|M0) r14.5<1>:f r45.5<0;1,0>:d
        mov (1|M0) r14.6<1>:f r46.6<0;1,0>:d
        mov (1|M0) r14.7<1>:f r47.7<0;1,0>:d
        sync.nop null {Compacted,A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.0<0;0>:f r14.0<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.1<0;0>:f r14.1<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.2<0;0>:f r14.2<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.3<0;0>:f r14.3<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.4<0;0>:f r14.4<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.5<0;0>:f r14.5<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.6<0;0>:f r14.6<0>:f {A@1}
        mad (1|M0) r4.0<1>:f r4.0<0;0>:f r13.7<0;0>:f r14.7<0>:f {A@1}
        sync.nop null {Compacted,A@1}
(W&f0.1)jmpi Lloop
Lstore:
        sync.nop null {Compacted,$15.dst}
(W)     addc (1|M0) r97.0<1>:ud r3.6<0;1,0>:ud r124.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r98.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r97.1<1>:ud r98.0<0;1,0>:ud r124.1<0;1,0>:ud {I@1}
(W)      send.ugm (1|M0) null r97 r4:1 0x0 0x02008584 {A@1,$0}
Lend:
(W)      mov (8|M0) r127.0<1>:f r0.0<1;1,0>:f {Compacted}
(W)      send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}

// For shared-expert down (512 -> 2048), each SIMD8 lane owns an output row.
// Keep the general dispatch grid and let surplus subgroups exit here.
Dstart:
(W)     shl (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 3:w {A@1}
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud r1.7<0;1,0>:ud {A@1}
(W&~f1.0) jmpi Dend
(W)      mov (8|M0) r126.0<1>:ud 0x0:ud
(W)      and (1|M0) r126.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)      add (1|M0) r126.2<1>:ud r126.2<0;1,0>:ud 0x0:ud {I@1}
(W)      send.dc0 (8|M0) r124 r126 null:0 0x0 0x022843FD {A@1,$15}
        mov (8|M0) r7.0<1>:w 0x76543210:v
        mov (8|M0) r4.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r14.0<1>:ud r7.0<1;1,0>:uw {A@1}
        add (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r3.4<0;1,0>:ud {Compacted,A@1}
// Tile base plus 128 bytes of weights and 16 bytes of scales a lane.
(W)     mul (1|M0) r86.0<1>:ud r3.4<0;1,0>:ud r1.12<0;1,0>:uw {A@1}
        shl (8|M0) r84.0<1>:ud r7.0<1;1,0>:uw 7:w
        shl (8|M0) r85.0<1>:ud r7.0<1;1,0>:uw 4:w
(W)     shr (1|M0) r86.1<1>:ud r86.0<0;1,0>:ud 4:w {I@3}
        add (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud r86.0<0;1,0>:ud {Compacted,I@3}
        add (8|M0) r85.0<1>:ud r85.0<1;1,0>:ud r86.1<0;1,0>:ud {Compacted,I@2}
        mov (8|M0) r8.0<1>:ud r84.0<1;1,0>:ud {I@2}
        mov (8|M0) r9.0<1>:ud r85.0<1;1,0>:ud {I@2}
        sync.nop null {Compacted,A@1}
        shl (8|M0) r15.0<1>:ud r14.0<1;1,0>:ud 2:w
(W)     shr (1|M0) r3.5<1>:ud r1.6<0;1,0>:ud 6:w
(W)     mov (1|M0) r3.6<1>:ud 0:ud
(W)     mov (1|M0) r5.0<1>:ud 0:ud
(W)     mov (1|M0) r6.0<1>:ud r1.6<0;1,0>:ud
(W)     add (1|M0) r7.0<1>:ud r1.6<0;1,0>:ud 256:ud
// One activation row gives all eight outputs. Load both 32-channel
// blocks together, then apply their scales in order from one word per lane.
// The next step's weights are asked for, into the same registers, as soon as
// dpas has read the current ones. Here the first step's.
        sync.nop null {Compacted,A@1}
        add (8|M0) r80.0<1>:ud r8.0<1;1,0>:ud 32:ud {Compacted}
        addc (8|M0) r99.0<1>:ud r8.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.3<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r88.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r88.1<2>:ud r98.0<1;1,0>:ud {I@2}
        addc (8|M0) r99.0<1>:ud r80.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.3<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r90.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r90.1<2>:ud r98.0<1;1,0>:ud {I@2}
        addc (8|M0) r99.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.5<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r92.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r92.1<2>:ud r98.0<1;1,0>:ud {I@2}
        send.ugm (8|M0) r32 r88 null:0 0x0 0x04844580 {A@1,$0}
        send.ugm (8|M0) r10 r92 null:0 0x0 0x04100580 {$1}
        send.ugm (8|M0) r72 r90 null:0 0x0 0x04844580 {$7}
Dloop:
        sync.nop null {Compacted,A@1}
(W)     add (1|M0) r81.0<1>:ud r6.0<0;1,0>:ud 512:ud {Compacted}
(W)     add (1|M0) r82.0<1>:ud r7.0<0;1,0>:ud 512:ud {Compacted}
(W)     add (1|M0) r83.0<1>:ud r5.0<0;1,0>:ud 32:ud {Compacted}
// Activations and their scales: lo, hi, scale of the first block (r94, r95, r96), of the second (r97, r100, r101).
(W)     addc (1|M0) r94.0<1>:ud r6.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r98.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r94.1<1>:ud r98.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r95.0<1>:ud r7.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r98.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r95.1<1>:ud r98.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r96.0<1>:ud r5.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r98.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r96.1<1>:ud r98.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r97.0<1>:ud r81.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r98.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r97.1<1>:ud r98.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r100.0<1>:ud r82.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r98.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r100.1<1>:ud r98.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r101.0<1>:ud r83.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r98.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r101.1<1>:ud r98.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r16 r94 null:0 0x0 0x0210C580 {A@1,$2}
(W)     send.ugm (1|M0) r24 r95 null:0 0x0 0x0210C580 {$3}
(W)     send.ugm (1|M0) r11 r96 null:0 0x0 0x02108580 {$4}
(W)     send.ugm (1|M0) r56 r97 null:0 0x0 0x0210C580 {$8}
(W)     send.ugm (1|M0) r64 r100 null:0 0x0 0x0210C580 {$9}
(W)     send.ugm (1|M0) r51 r101 null:0 0x0 0x02108580 {$10}
        sync.allrd ($0,$1,$2,$3,$4,$7,$8,$9,$10)
// On to the next step, so that its weights' addresses are ready. f0.1 stays for the sends and the jump.
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 64:ud {Compacted,A@1}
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
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 1024:ud {Compacted}
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 1024:ud {Compacted}
(W)     add (1|M0) r3.5<1>:d r3.5<0;1,0>:d -1:w
(W)     cmp (8|M0) (gt)f0.1 null<1>:d r3.5<0;1,0>:d 0:w {A@1}
        add (8|M0) r80.0<1>:ud r8.0<1;1,0>:ud 32:ud {Compacted,A@1}
// Weights of both blocks (r88, r90) and their scales (r92), per lane.
        addc (8|M0) r99.0<1>:ud r8.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.3<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r88.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r88.1<2>:ud r98.0<1;1,0>:ud {I@2}
        addc (8|M0) r99.0<1>:ud r80.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.3<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r90.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r90.1<2>:ud r98.0<1;1,0>:ud {I@2}
        addc (8|M0) r99.0<1>:ud r9.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r1.5<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r92.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r92.1<2>:ud r98.0<1;1,0>:ud {I@2}
        sync.allwr ($0,$1,$2,$3,$4)
        mov (8|M0) r12.0<1>:f r10.0<2;1,0>:hf
        sync.nop null {Compacted,A@1}
        shr (8|M0) r50.0<1>:ud r10.0<1;1,0>:ud 16:w
        sync.nop null {Compacted,A@1}
        mov (8|M0) r52.0<1>:f r50.0<2;1,0>:hf
        mul (8|M0) r13.0<1>:f r11.0<0;1,0>:f r12.0<1;1,0>:f {Compacted}
        dpas.8x1 (8|M0) r40:d null:d r32:b r16.0:b {$5}
        sync.allwr ($5)
        shl (8|M0) r40.0<1>:d r40.0<1;1,0>:d 8:w {Compacted}
        sync.nop null {Compacted,A@1}
        dpas.8x1 (8|M0) r40:d r40:d r32:b r24.0:ub {Compacted,$6}
        sync.allwr ($6)
(f0.1)  send.ugm (8|M0) r32 r88 null:0 0x0 0x04844580 {A@1,$0}
(f0.1)  send.ugm (8|M0) r10 r92 null:0 0x0 0x04100580 {$1}
        mov (8|M0) r40.0<1>:f r40.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r4.0<1>:f r4.0<1;0>:f r13.0<1;0>:f r40.0<1>:f {Compacted,A@1}
        sync.nop null {Compacted,A@1}
        sync.allwr ($7,$8,$9,$10)
        mul (8|M0) r53.0<1>:f r51.0<0;1,0>:f r52.0<1;1,0>:f {Compacted}
        dpas.8x1 (8|M0) r40:d null:d r72:b r56.0:b {$5}
        sync.allwr ($5)
        shl (8|M0) r40.0<1>:d r40.0<1;1,0>:d 8:w {Compacted}
        sync.nop null {Compacted,A@1}
        dpas.8x1 (8|M0) r40:d r40:d r72:b r64.0:ub {Compacted,$6}
        sync.allwr ($6)
(f0.1)  send.ugm (8|M0) r72 r90 null:0 0x0 0x04844580 {A@1,$7}
        mov (8|M0) r40.0<1>:f r40.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r4.0<1>:f r4.0<1;0>:f r53.0<1;0>:f r40.0<1>:f {Compacted,A@1}
        sync.nop null {Compacted,A@1}
(W&f0.1) jmpi Dloop
        sync.nop null {Compacted,$15.dst}
        addc (8|M0) r99.0<1>:ud r15.0<1;1,0>:ud r124.0<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r98.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r98.0<1>:ud r98.0<1;1,0>:ud r124.1<0;1,0>:ud {Compacted,I@1}
        mov (8|M0) r88.0<2>:ud r99.0<1;1,0>:ud {I@3}
        mov (8|M0) r88.1<2>:ud r98.0<1;1,0>:ud {I@2}
        sync.nop null {Compacted,A@1}
        send.ugm (8|M0) null r88 r4:1 0x0 0x04000584 {$0}
        sync.nop null {Compacted,$0.src}
Dend:
(W)     mov (8|M0) r127.0<1>:f r0.0<1;1,0>:f {Compacted}
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
