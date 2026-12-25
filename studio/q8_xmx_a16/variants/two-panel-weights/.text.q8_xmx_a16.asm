// Q8_0 x A16, native SIMD8. Each of 16 subgroups covers 16 tokens x 32 rows.
// r4..67 hold four adjacent eight-row FP32 sums per token. r68..99 hold
// four integer DPAS results for eight tokens. r101..108 hold scale products.
// r100 and r109..111 are the four weight scales, r112..119 their packed
// sources. r120..127 alternate token scales, r128..147 hold byte offsets.
// r152..183 and r216..247 alternate high and low activation planes for
// two eight-token tiles. Both tiles share the four weight panels in r184..215.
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
// The grid covers 16 tokens along x and 512 rows along y per work-group.
(W)      mov (1|M0) r3.2<1>:ud r1.8<0;1,0>:ub
(W)      mul (1|M0) r3.2<1>:ud r3.2<0;1,0>:ud 32:uw {I@1}
(W)      mul (1|M0) r3.3<1>:ud r1.6<0;1,0>:ud 512:uw
(W)      mul (1|M0) r3.6<1>:ud r1.1<0;1,0>:ud 16:uw
(W)      mov (1|M0) a0.0<1>:ud r3.1<0;1,0>:d
(W)      mov (1|M0) r116.0<1>:ud 4:w
(W)      add (1|M0) r3.4<1>:d r3.3<0;1,0>:d r3.2<0;1,0>:d {I@3}
// The chunk can have fewer live tokens than the packed allocation.
(W)      send.ugm (1|M0) r117 r116 null:0 a0.0 0x22108500 {ExBSO,A@2,$1}
(W)      sel (1|M0) (lt)f0.0 r3.7<1>:ud r2.2<0;1,0>:ud r117.0<0;1,0>:ud {$1.dst}
(W)      cmp (8|M0) (lt)f1.0 null<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud {I@1}
// Threads run in pairs, and a jump takes both. The pair leaves if its first row is past the end; a second thread without
// rows of its own repeats its partner's rows and stores the same values.
(W)      and (1|M0) r3.2<1>:ud r3.4<0;1,0>:ud 0xFFFFFFC0:ud
(W&f1.0)cmp (8|M0) (lt)f1.0 null<1>:ud r3.2<0;1,0>:ud r2.4<0;1,0>:ud {I@1}
(W&~f1.0)jmpi Lend
(W)      cmp (1|M0) (ge)f0.0 null<1>:ud r3.4<0;1,0>:ud r2.4<0;1,0>:ud
(W&f0.0) mov (1|M0) r3.4<1>:ud r3.2<0;1,0>:ud {I@1}
// Surfaces for the loads and the stores.
(W)      mov (1|M0) a0.0<1>:ud r2.5<0;1,0>:d
(W)      mov (1|M0) a0.1<1>:ud r2.6<0;1,0>:d
(W)      mov (1|M0) a0.2<1>:ud r2.7<0;1,0>:d
(W)      mov (1|M0) a0.3<1>:ud r3.0<0;1,0>:d
// r3.5 counts 32-channel blocks. Their scales precede the activation tiles.
(W)      shr (1|M0) r3.5<1>:ud r2.3<0;1,0>:ud 5:w
(W)      cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 0:ud {I@1}
(W&f0.0) jmpi Lend
(W)      shl (1|M0) r2.0<1>:d r2.2<0;1,0>:d 2:w
(W)      mul (8|M0) acc0.0<1>:d r2.2<0;1,0>:d r3.10<0;1,0>:uw {I@2}
        mach (8|M0) r68.0<1>:d r2.2<0;1,0>:d r3.5<0;1,0>:d
(W)      shl (1|M0) r68.0<1>:d r68.0<0;1,0>:d 2:w {I@1}
(W)      mul (8|M0) acc0.0<1>:d r3.6<0;1,0>:d r2.6<0;1,0>:uw {I@1}
        mach (8|M0) r74.0<1>:d r3.6<0;1,0>:d r2.3<0;1,0>:d
// Weights lie in tiles of eight rows: 128-byte pieces take turns by row, and 16-byte scale pieces the same way.
// The four tiles of this thread start at rows r71.0..3. Tiles past the end read the last one again.
        mov (8|M0) r70.0<1>:w 0x76543210:v
(W)     add (1|M0) r72.0<1>:d r2.4<0;1,0>:d -8:w
(W)     shl (4|M0) r71.0<1>:d r70.0<1;1,0>:w 3:w {I@2}
(W)     add (4|M0) r71.0<1>:d r71.0<1;1,0>:d r3.4<0;1,0>:d {I@1}
(W)     sel (4|M0) (lt)f0.0 r71.0<1>:ud r71.0<1;1,0>:ud r72.0<0;1,0>:ud {I@1}
(W)     mul (4|M0) r73.0<1>:ud r71.0<1;1,0>:ud r2.6<0;1,0>:uw {I@1}
        shl (8|M0) r69.0<1>:d r70.0<1;1,0>:w 7:w
        shl (8|M0) r70.0<1>:d r70.0<1;1,0>:w 4:w
(W)     shr (4|M0) r72.0<1>:ud r73.0<1;1,0>:ud 4:w {I@3}
        add (8|M0) r140.0<1>:d r69.0<1;1,0>:d r73.0<0;1,0>:d {I@3}
        add (8|M0) r141.0<1>:d r69.0<1;1,0>:d r73.1<0;1,0>:d
        add (8|M0) r142.0<1>:d r69.0<1;1,0>:d r73.2<0;1,0>:d
        add (8|M0) r143.0<1>:d r69.0<1;1,0>:d r73.3<0;1,0>:d
        add (8|M0) r144.0<1>:d r70.0<1;1,0>:d r72.0<0;1,0>:d {I@5}
        add (8|M0) r145.0<1>:d r70.0<1;1,0>:d r72.1<0;1,0>:d
        add (8|M0) r146.0<1>:d r70.0<1;1,0>:d r72.2<0;1,0>:d
        add (8|M0) r147.0<1>:d r70.0<1;1,0>:d r72.3<0;1,0>:d
(W)      shl (1|M0) r128.0<1>:d r74.0<0;1,0>:d 1:w {I@1}
(W)      add (1|M0) r128.0<1>:d r128.0<0;1,0>:d r68.0<0;1,0>:d {I@1}
// dpasw: a pair of threads shares each activation tile of eight tokens. The odd thread loads 128 bytes on, so that its
// tokens 4..7 lie in the registers dpasw takes rows 4..7 from, in both planes.
(W)      and (1|M0) r128.1<1>:ud r1.8<0;1,0>:ub 1:w {A@1}
(W)      shl (1|M0) r128.1<1>:ud r128.1<0;1,0>:ud 7:w {I@1}
(W)      add (1|M0) r128.0<1>:d r128.0<0;1,0>:d r128.1<0;1,0>:d {I@1}
(W)      shl (1|M0) r136.0<1>:d r3.6<0;1,0>:d 2:w {I@1}
(W)      add (1|M0) r149.0<1>:d r3.6<0;1,0>:d 8:w {I@1}
(W)      cmp (1|M0) (lt)f1.0 null<1>:ud r149.0<0;1,0>:ud r2.2<0;1,0>:ud {I@1}
(W)      mul (1|M0) r148.0<1>:d r2.3<0;1,0>:d 16:uw {I@1}
(W)      add (1|M0) r129.0<1>:d r128.0<0;1,0>:d r148.0<0;1,0>:d {I@1}
(W)      add (1|M0) r137.0<1>:d r136.0<0;1,0>:d 32:w {I@1}
(W&~f1.0)mov (1|M0) r129.0<1>:ud r128.0<0;1,0>:ud {I@1}
(W&~f1.0)mov (1|M0) r137.0<1>:ud r136.0<0;1,0>:ud {I@1}
(W)      mov (1|M0) r2.1<1>:d 0:w
        mov (8|M0) r4.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r5.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r6.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r7.0<1>:f 0.0:f {Compacted}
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
        mov (8|M0) r56.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r57.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r58.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r59.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r60.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r61.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r62.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r63.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r64.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r65.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r66.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r67.0<1>:f 0.0:f {Compacted}
        send.ugm (8|M0) r112 r144 null:0 a0.2 0x22201500 {ExBSO,A@1,$8}
        send.ugm (8|M0) r114 r145 null:0 a0.2 0x22201500 {ExBSO,A@1,$9}
        send.ugm (8|M0) r116 r146 null:0 a0.2 0x22201500 {ExBSO,A@1,$10}
        send.ugm (8|M0) r118 r147 null:0 a0.2 0x22201500 {ExBSO,A@1,$11}
(W)      add (1|M0) r132.0<1>:d r128.0<0;1,0>:d 256:w {A@1}
(W)      send.ugm (1|M0) r152 r128 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W)      send.ugm (1|M0) r156 r132 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)      add (1|M0) r133.0<1>:d r129.0<0;1,0>:d 256:w {A@1}
(W)      send.ugm (1|M0) r160 r129 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W)      send.ugm (1|M0) r164 r133 null:0 a0.0 0x2240E500 {ExBSO,A@1,$3}
        send.ugm (8|M0) r184 r140 null:0 a0.1 0x22804500 {ExBSO,A@1,$4}
        send.ugm (8|M0) r192 r141 null:0 a0.1 0x22804500 {ExBSO,A@1,$5}
        send.ugm (8|M0) r200 r142 null:0 a0.1 0x22804500 {ExBSO,A@1,$6}
        send.ugm (8|M0) r208 r143 null:0 a0.1 0x22804500 {ExBSO,A@1,$7}

// Load four FP16 scales per row at a time. On the final iteration
// suppress the last address advances so prefetch stays in bounds.
// Each integer dot uses signed high bytes, a shift by eight, then
// unsigned low bytes. Convert once and retain the original FP32 FMA order.
Lloop:
(W)      add (1|M0) r2.1<1>:d r2.1<0;1,0>:d 4:w
(W)      cmp (8|M0) (lt)f0.1 null<1>:ud r2.1<0;1,0>:ud r3.5<0;1,0>:ud {I@1}
// Block 0
        sync.allwr ($8,$9,$10,$11)
// Block 0's own token scales, asked for here: the loop's end has no token free for them.
(W)      send.ugm (1|M0) r120 r136 null:0 a0.0 0x2210C500 {ExBSO,A@1,$10}
(W)      send.ugm (1|M0) r121 r137 null:0 a0.0 0x2210C500 {ExBSO,A@1,$11}
        mov (8|M0) r148.0<1>:uw r112.0<2;1,0>:uw {A@1}
        mov (8|M0) r100.0<1>:f r148.0<1;1,0>:hf {I@1}
        mov (8|M0) r148.0<1>:uw r114.0<2;1,0>:uw {A@1}
        mov (8|M0) r109.0<1>:f r148.0<1;1,0>:hf {I@1}
        mov (8|M0) r148.0<1>:uw r116.0<2;1,0>:uw {A@1}
        mov (8|M0) r110.0<1>:f r148.0<1;1,0>:hf {I@1}
        mov (8|M0) r148.0<1>:uw r118.0<2;1,0>:uw {A@1}
        mov (8|M0) r111.0<1>:f r148.0<1;1,0>:hf {I@1}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)
// The next panel's weights go into the other set of registers while this panel is computed.
        add (8|M0) r140.0<1>:d r140.0<1;1,0>:d 32:w
        send.ugm (8|M0) r216 r140 null:0 a0.1 0x22804500 {ExBSO,A@1,$4}
        add (8|M0) r141.0<1>:d r141.0<1;1,0>:d 32:w
        send.ugm (8|M0) r224 r141 null:0 a0.1 0x22804500 {ExBSO,A@1,$5}
        add (8|M0) r142.0<1>:d r142.0<1;1,0>:d 32:w
        send.ugm (8|M0) r232 r142 null:0 a0.1 0x22804500 {ExBSO,A@1,$6}
        add (8|M0) r143.0<1>:d r143.0<1;1,0>:d 32:w
        send.ugm (8|M0) r240 r143 null:0 a0.1 0x22804500 {ExBSO,A@1,$7}
(W)      add (1|M0) r136.0<1>:d r136.0<0;1,0>:d r2.0<0;1,0>:d
(W)      send.ugm (1|M0) r124 r136 null:0 a0.0 0x2210C500 {ExBSO,A@1,$8}
(W)      add (1|M0) r137.0<1>:d r137.0<0;1,0>:d r2.0<0;1,0>:d
(W)      send.ugm (1|M0) r125 r137 null:0 a0.0 0x2210C500 {ExBSO,A@1,$9}
        sync.nop null {Compacted,A@1}
        dpasw.8x8 (8|M0) r68:d null:d r184:b r152.0:b {$12}
        dpasw.8x8 (8|M0) r76:d null:d r192:b r152.0:b {$13}
        dpasw.8x8 (8|M0) r84:d null:d r200:b r152.0:b {$14}
        dpasw.8x8 (8|M0) r92:d null:d r208:b r152.0:b {$15}
(W)      add (1|M0) r128.0<1>:d r128.0<0;1,0>:d 512:w
(W)      add (1|M0) r132.0<1>:d r128.0<0;1,0>:d 256:w {I@1}
(W)      send.ugm (1|M0) r168 r128 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W)      send.ugm (1|M0) r172 r132 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)      add (1|M0) r129.0<1>:d r129.0<0;1,0>:d 512:w
(W)      add (1|M0) r133.0<1>:d r129.0<0;1,0>:d 256:w {I@1}
(W)      send.ugm (1|M0) r176 r129 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W)      send.ugm (1|M0) r180 r133 null:0 a0.0 0x2240E500 {ExBSO,A@1,$3}
        shl (8|M0) r68.0<1>:d r68.0<1;1,0>:d 8:w {Compacted,$12.dst}
        shl (8|M0) r69.0<1>:d r69.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r70.0<1>:d r70.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r71.0<1>:d r71.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w {Compacted,$13.dst}
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w {Compacted,$14.dst}
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r88.0<1>:d r88.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r89.0<1>:d r89.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r90.0<1>:d r90.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r91.0<1>:d r91.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r92.0<1>:d r92.0<1;1,0>:d 8:w {Compacted,$15.dst}
        shl (8|M0) r93.0<1>:d r93.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r94.0<1>:d r94.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r95.0<1>:d r95.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r96.0<1>:d r96.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r97.0<1>:d r97.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r98.0<1>:d r98.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r99.0<1>:d r99.0<1;1,0>:d 8:w {Compacted}
        sync.nop null {Compacted,I@1}
        dpasw.8x8 (8|M0) r68:d r68:d r184:b r156.0:ub {$12}
        dpasw.8x8 (8|M0) r76:d r76:d r192:b r156.0:ub {$13}
        dpasw.8x8 (8|M0) r84:d r84:d r200:b r156.0:ub {$14}
        dpasw.8x8 (8|M0) r92:d r92:d r208:b r156.0:ub {$15}
        sync.allrd ($12,$13,$14,$15)
        mul (8|M0) r101.0<1>:f r120.0<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r120.1<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r120.2<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r120.3<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r120.4<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r120.5<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r120.6<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r120.7<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mov (8|M0) r68.0<1>:f r68.0<1;1,0>:d {Compacted,$12.dst}
        mov (8|M0) r69.0<1>:f r69.0<1;1,0>:d {Compacted}
        mov (8|M0) r70.0<1>:f r70.0<1;1,0>:d {Compacted}
        mov (8|M0) r71.0<1>:f r71.0<1;1,0>:d {Compacted}
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d {Compacted}
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d {Compacted}
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d {Compacted}
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r4.0<1>:f r4.0<1;0>:f r101.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r102.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r12.0<1>:f r12.0<1;0>:f r103.0<1;0>:f r70.0<1>:f {Compacted}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r104.0<1;0>:f r71.0<1>:f {Compacted}
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r105.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r106.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r107.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r108.0<1;0>:f r75.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r120.0<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r120.1<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r120.2<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r120.3<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r120.4<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r120.5<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r120.6<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r120.7<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d {Compacted,$13.dst}
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d {Compacted}
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d {Compacted}
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d {Compacted}
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d {Compacted}
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d {Compacted}
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d {Compacted}
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r5.0<1>:f r5.0<1;0>:f r101.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r102.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r13.0<1>:f r13.0<1;0>:f r103.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r104.0<1;0>:f r79.0<1>:f {Compacted}
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r105.0<1;0>:f r80.0<1>:f {Compacted}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r106.0<1;0>:f r81.0<1>:f {Compacted}
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r107.0<1;0>:f r82.0<1>:f {Compacted}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r108.0<1;0>:f r83.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r120.0<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r120.1<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r120.2<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r120.3<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r120.4<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r120.5<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r120.6<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r120.7<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d {Compacted,$14.dst}
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d {Compacted}
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d {Compacted}
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d {Compacted}
        mov (8|M0) r88.0<1>:f r88.0<1;1,0>:d {Compacted}
        mov (8|M0) r89.0<1>:f r89.0<1;1,0>:d {Compacted}
        mov (8|M0) r90.0<1>:f r90.0<1;1,0>:d {Compacted}
        mov (8|M0) r91.0<1>:f r91.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r6.0<1>:f r6.0<1;0>:f r101.0<1;0>:f r84.0<1>:f {Compacted}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r102.0<1;0>:f r85.0<1>:f {Compacted}
        mad (8|M0) r14.0<1>:f r14.0<1;0>:f r103.0<1;0>:f r86.0<1>:f {Compacted}
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r104.0<1;0>:f r87.0<1>:f {Compacted}
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r105.0<1;0>:f r88.0<1>:f {Compacted}
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r106.0<1;0>:f r89.0<1>:f {Compacted}
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r107.0<1;0>:f r90.0<1>:f {Compacted}
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r108.0<1;0>:f r91.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r120.0<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r120.1<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r120.2<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r120.3<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r120.4<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r120.5<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r120.6<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r120.7<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mov (8|M0) r92.0<1>:f r92.0<1;1,0>:d {Compacted,$15.dst}
        mov (8|M0) r93.0<1>:f r93.0<1;1,0>:d {Compacted}
        mov (8|M0) r94.0<1>:f r94.0<1;1,0>:d {Compacted}
        mov (8|M0) r95.0<1>:f r95.0<1;1,0>:d {Compacted}
        mov (8|M0) r96.0<1>:f r96.0<1;1,0>:d {Compacted}
        mov (8|M0) r97.0<1>:f r97.0<1;1,0>:d {Compacted}
        mov (8|M0) r98.0<1>:f r98.0<1;1,0>:d {Compacted}
        mov (8|M0) r99.0<1>:f r99.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r7.0<1>:f r7.0<1;0>:f r101.0<1;0>:f r92.0<1>:f {Compacted}
        mad (8|M0) r11.0<1>:f r11.0<1;0>:f r102.0<1;0>:f r93.0<1>:f {Compacted}
        mad (8|M0) r15.0<1>:f r15.0<1;0>:f r103.0<1;0>:f r94.0<1>:f {Compacted}
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r104.0<1;0>:f r95.0<1>:f {Compacted}
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r105.0<1;0>:f r96.0<1>:f {Compacted}
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r106.0<1;0>:f r97.0<1>:f {Compacted}
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r107.0<1;0>:f r98.0<1>:f {Compacted}
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r108.0<1;0>:f r99.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        sync.nop null {Compacted,A@1}
        dpasw.8x8 (8|M0) r68:d null:d r184:b r160.0:b {$12}
        dpasw.8x8 (8|M0) r76:d null:d r192:b r160.0:b {$13}
        dpasw.8x8 (8|M0) r84:d null:d r200:b r160.0:b {$14}
        dpasw.8x8 (8|M0) r92:d null:d r208:b r160.0:b {$15}
        shl (8|M0) r68.0<1>:d r68.0<1;1,0>:d 8:w {Compacted,$12.dst}
        shl (8|M0) r69.0<1>:d r69.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r70.0<1>:d r70.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r71.0<1>:d r71.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w {Compacted,$13.dst}
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w {Compacted,$14.dst}
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r88.0<1>:d r88.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r89.0<1>:d r89.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r90.0<1>:d r90.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r91.0<1>:d r91.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r92.0<1>:d r92.0<1;1,0>:d 8:w {Compacted,$15.dst}
        shl (8|M0) r93.0<1>:d r93.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r94.0<1>:d r94.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r95.0<1>:d r95.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r96.0<1>:d r96.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r97.0<1>:d r97.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r98.0<1>:d r98.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r99.0<1>:d r99.0<1;1,0>:d 8:w {Compacted}
        sync.nop null {Compacted,I@1}
        dpasw.8x8 (8|M0) r68:d r68:d r184:b r164.0:ub {$12}
        dpasw.8x8 (8|M0) r76:d r76:d r192:b r164.0:ub {$13}
        dpasw.8x8 (8|M0) r84:d r84:d r200:b r164.0:ub {$14}
        dpasw.8x8 (8|M0) r92:d r92:d r208:b r164.0:ub {$15}
        sync.allrd ($12,$13,$14,$15)
        mul (8|M0) r101.0<1>:f r121.0<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r121.1<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r121.2<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r121.3<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r121.4<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r121.5<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r121.6<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r121.7<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mov (8|M0) r68.0<1>:f r68.0<1;1,0>:d {Compacted,$12.dst}
        mov (8|M0) r69.0<1>:f r69.0<1;1,0>:d {Compacted}
        mov (8|M0) r70.0<1>:f r70.0<1;1,0>:d {Compacted}
        mov (8|M0) r71.0<1>:f r71.0<1;1,0>:d {Compacted}
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d {Compacted}
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d {Compacted}
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d {Compacted}
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r101.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r102.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r103.0<1;0>:f r70.0<1>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r104.0<1;0>:f r71.0<1>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r105.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r106.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r107.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r108.0<1;0>:f r75.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r121.0<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r121.1<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r121.2<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r121.3<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r121.4<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r121.5<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r121.6<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r121.7<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d {Compacted,$13.dst}
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d {Compacted}
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d {Compacted}
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d {Compacted}
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d {Compacted}
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d {Compacted}
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d {Compacted}
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r101.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r102.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r103.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r104.0<1;0>:f r79.0<1>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r105.0<1;0>:f r80.0<1>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r106.0<1;0>:f r81.0<1>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r107.0<1;0>:f r82.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r108.0<1;0>:f r83.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r121.0<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r121.1<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r121.2<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r121.3<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r121.4<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r121.5<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r121.6<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r121.7<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d {Compacted,$14.dst}
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d {Compacted}
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d {Compacted}
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d {Compacted}
        mov (8|M0) r88.0<1>:f r88.0<1;1,0>:d {Compacted}
        mov (8|M0) r89.0<1>:f r89.0<1;1,0>:d {Compacted}
        mov (8|M0) r90.0<1>:f r90.0<1;1,0>:d {Compacted}
        mov (8|M0) r91.0<1>:f r91.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r101.0<1;0>:f r84.0<1>:f {Compacted}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r102.0<1;0>:f r85.0<1>:f {Compacted}
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r103.0<1;0>:f r86.0<1>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r104.0<1;0>:f r87.0<1>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r105.0<1;0>:f r88.0<1>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r106.0<1;0>:f r89.0<1>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r107.0<1;0>:f r90.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r108.0<1;0>:f r91.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r121.0<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r121.1<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r121.2<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r121.3<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r121.4<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r121.5<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r121.6<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r121.7<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mov (8|M0) r92.0<1>:f r92.0<1;1,0>:d {Compacted,$15.dst}
        mov (8|M0) r93.0<1>:f r93.0<1;1,0>:d {Compacted}
        mov (8|M0) r94.0<1>:f r94.0<1;1,0>:d {Compacted}
        mov (8|M0) r95.0<1>:f r95.0<1;1,0>:d {Compacted}
        mov (8|M0) r96.0<1>:f r96.0<1;1,0>:d {Compacted}
        mov (8|M0) r97.0<1>:f r97.0<1;1,0>:d {Compacted}
        mov (8|M0) r98.0<1>:f r98.0<1;1,0>:d {Compacted}
        mov (8|M0) r99.0<1>:f r99.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r101.0<1;0>:f r92.0<1>:f {Compacted}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r102.0<1;0>:f r93.0<1>:f {Compacted}
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r103.0<1;0>:f r94.0<1>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r104.0<1;0>:f r95.0<1>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r105.0<1;0>:f r96.0<1>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r106.0<1;0>:f r97.0<1>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r107.0<1;0>:f r98.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r108.0<1;0>:f r99.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
// Block 1
        mov (8|M0) r148.0<1>:uw r112.1<2;1,0>:uw {A@1}
        mov (8|M0) r100.0<1>:f r148.0<1;1,0>:hf {I@1}
        mov (8|M0) r148.0<1>:uw r114.1<2;1,0>:uw {A@1}
        mov (8|M0) r109.0<1>:f r148.0<1;1,0>:hf {I@1}
        mov (8|M0) r148.0<1>:uw r116.1<2;1,0>:uw {A@1}
        mov (8|M0) r110.0<1>:f r148.0<1;1,0>:hf {I@1}
        mov (8|M0) r148.0<1>:uw r118.1<2;1,0>:uw {A@1}
        mov (8|M0) r111.0<1>:f r148.0<1;1,0>:hf {I@1}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9)
        add (8|M0) r140.0<1>:d r140.0<1;1,0>:d 32:w
        send.ugm (8|M0) r184 r140 null:0 a0.1 0x22804500 {ExBSO,A@1,$4}
        add (8|M0) r141.0<1>:d r141.0<1;1,0>:d 32:w
        send.ugm (8|M0) r192 r141 null:0 a0.1 0x22804500 {ExBSO,A@1,$5}
        add (8|M0) r142.0<1>:d r142.0<1;1,0>:d 32:w
        send.ugm (8|M0) r200 r142 null:0 a0.1 0x22804500 {ExBSO,A@1,$6}
        add (8|M0) r143.0<1>:d r143.0<1;1,0>:d 32:w
        send.ugm (8|M0) r208 r143 null:0 a0.1 0x22804500 {ExBSO,A@1,$7}
(W)      add (1|M0) r136.0<1>:d r136.0<0;1,0>:d r2.0<0;1,0>:d
(W)      send.ugm (1|M0) r120 r136 null:0 a0.0 0x2210C500 {ExBSO,A@1,$8}
(W)      add (1|M0) r137.0<1>:d r137.0<0;1,0>:d r2.0<0;1,0>:d
(W)      send.ugm (1|M0) r121 r137 null:0 a0.0 0x2210C500 {ExBSO,A@1,$9}
        sync.nop null {Compacted,A@1}
        dpasw.8x8 (8|M0) r68:d null:d r216:b r168.0:b {$12}
        dpasw.8x8 (8|M0) r76:d null:d r224:b r168.0:b {$13}
        dpasw.8x8 (8|M0) r84:d null:d r232:b r168.0:b {$14}
        dpasw.8x8 (8|M0) r92:d null:d r240:b r168.0:b {$15}
(W)      add (1|M0) r128.0<1>:d r128.0<0;1,0>:d 512:w
(W)      add (1|M0) r132.0<1>:d r128.0<0;1,0>:d 256:w {I@1}
(W)      send.ugm (1|M0) r152 r128 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W)      send.ugm (1|M0) r156 r132 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)      add (1|M0) r129.0<1>:d r129.0<0;1,0>:d 512:w
(W)      add (1|M0) r133.0<1>:d r129.0<0;1,0>:d 256:w {I@1}
(W)      send.ugm (1|M0) r160 r129 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W)      send.ugm (1|M0) r164 r133 null:0 a0.0 0x2240E500 {ExBSO,A@1,$3}
        shl (8|M0) r68.0<1>:d r68.0<1;1,0>:d 8:w {Compacted,$12.dst}
        shl (8|M0) r69.0<1>:d r69.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r70.0<1>:d r70.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r71.0<1>:d r71.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w {Compacted,$13.dst}
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w {Compacted,$14.dst}
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r88.0<1>:d r88.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r89.0<1>:d r89.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r90.0<1>:d r90.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r91.0<1>:d r91.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r92.0<1>:d r92.0<1;1,0>:d 8:w {Compacted,$15.dst}
        shl (8|M0) r93.0<1>:d r93.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r94.0<1>:d r94.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r95.0<1>:d r95.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r96.0<1>:d r96.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r97.0<1>:d r97.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r98.0<1>:d r98.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r99.0<1>:d r99.0<1;1,0>:d 8:w {Compacted}
        sync.nop null {Compacted,I@1}
        dpasw.8x8 (8|M0) r68:d r68:d r216:b r172.0:ub {$12}
        dpasw.8x8 (8|M0) r76:d r76:d r224:b r172.0:ub {$13}
        dpasw.8x8 (8|M0) r84:d r84:d r232:b r172.0:ub {$14}
        dpasw.8x8 (8|M0) r92:d r92:d r240:b r172.0:ub {$15}
        sync.allrd ($12,$13,$14,$15)
        mul (8|M0) r101.0<1>:f r124.0<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r124.1<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r124.2<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r124.3<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r124.4<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r124.5<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r124.6<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r124.7<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mov (8|M0) r68.0<1>:f r68.0<1;1,0>:d {Compacted,$12.dst}
        mov (8|M0) r69.0<1>:f r69.0<1;1,0>:d {Compacted}
        mov (8|M0) r70.0<1>:f r70.0<1;1,0>:d {Compacted}
        mov (8|M0) r71.0<1>:f r71.0<1;1,0>:d {Compacted}
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d {Compacted}
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d {Compacted}
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d {Compacted}
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r4.0<1>:f r4.0<1;0>:f r101.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r102.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r12.0<1>:f r12.0<1;0>:f r103.0<1;0>:f r70.0<1>:f {Compacted}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r104.0<1;0>:f r71.0<1>:f {Compacted}
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r105.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r106.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r107.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r108.0<1;0>:f r75.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r124.0<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r124.1<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r124.2<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r124.3<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r124.4<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r124.5<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r124.6<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r124.7<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d {Compacted,$13.dst}
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d {Compacted}
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d {Compacted}
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d {Compacted}
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d {Compacted}
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d {Compacted}
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d {Compacted}
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r5.0<1>:f r5.0<1;0>:f r101.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r102.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r13.0<1>:f r13.0<1;0>:f r103.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r104.0<1;0>:f r79.0<1>:f {Compacted}
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r105.0<1;0>:f r80.0<1>:f {Compacted}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r106.0<1;0>:f r81.0<1>:f {Compacted}
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r107.0<1;0>:f r82.0<1>:f {Compacted}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r108.0<1;0>:f r83.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r124.0<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r124.1<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r124.2<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r124.3<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r124.4<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r124.5<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r124.6<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r124.7<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d {Compacted,$14.dst}
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d {Compacted}
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d {Compacted}
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d {Compacted}
        mov (8|M0) r88.0<1>:f r88.0<1;1,0>:d {Compacted}
        mov (8|M0) r89.0<1>:f r89.0<1;1,0>:d {Compacted}
        mov (8|M0) r90.0<1>:f r90.0<1;1,0>:d {Compacted}
        mov (8|M0) r91.0<1>:f r91.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r6.0<1>:f r6.0<1;0>:f r101.0<1;0>:f r84.0<1>:f {Compacted}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r102.0<1;0>:f r85.0<1>:f {Compacted}
        mad (8|M0) r14.0<1>:f r14.0<1;0>:f r103.0<1;0>:f r86.0<1>:f {Compacted}
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r104.0<1;0>:f r87.0<1>:f {Compacted}
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r105.0<1;0>:f r88.0<1>:f {Compacted}
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r106.0<1;0>:f r89.0<1>:f {Compacted}
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r107.0<1;0>:f r90.0<1>:f {Compacted}
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r108.0<1;0>:f r91.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r124.0<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r124.1<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r124.2<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r124.3<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r124.4<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r124.5<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r124.6<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r124.7<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mov (8|M0) r92.0<1>:f r92.0<1;1,0>:d {Compacted,$15.dst}
        mov (8|M0) r93.0<1>:f r93.0<1;1,0>:d {Compacted}
        mov (8|M0) r94.0<1>:f r94.0<1;1,0>:d {Compacted}
        mov (8|M0) r95.0<1>:f r95.0<1;1,0>:d {Compacted}
        mov (8|M0) r96.0<1>:f r96.0<1;1,0>:d {Compacted}
        mov (8|M0) r97.0<1>:f r97.0<1;1,0>:d {Compacted}
        mov (8|M0) r98.0<1>:f r98.0<1;1,0>:d {Compacted}
        mov (8|M0) r99.0<1>:f r99.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r7.0<1>:f r7.0<1;0>:f r101.0<1;0>:f r92.0<1>:f {Compacted}
        mad (8|M0) r11.0<1>:f r11.0<1;0>:f r102.0<1;0>:f r93.0<1>:f {Compacted}
        mad (8|M0) r15.0<1>:f r15.0<1;0>:f r103.0<1;0>:f r94.0<1>:f {Compacted}
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r104.0<1;0>:f r95.0<1>:f {Compacted}
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r105.0<1;0>:f r96.0<1>:f {Compacted}
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r106.0<1;0>:f r97.0<1>:f {Compacted}
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r107.0<1;0>:f r98.0<1>:f {Compacted}
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r108.0<1;0>:f r99.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        sync.nop null {Compacted,A@1}
        dpasw.8x8 (8|M0) r68:d null:d r216:b r176.0:b {$12}
        dpasw.8x8 (8|M0) r76:d null:d r224:b r176.0:b {$13}
        dpasw.8x8 (8|M0) r84:d null:d r232:b r176.0:b {$14}
        dpasw.8x8 (8|M0) r92:d null:d r240:b r176.0:b {$15}
        shl (8|M0) r68.0<1>:d r68.0<1;1,0>:d 8:w {Compacted,$12.dst}
        shl (8|M0) r69.0<1>:d r69.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r70.0<1>:d r70.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r71.0<1>:d r71.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w {Compacted,$13.dst}
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w {Compacted,$14.dst}
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r88.0<1>:d r88.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r89.0<1>:d r89.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r90.0<1>:d r90.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r91.0<1>:d r91.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r92.0<1>:d r92.0<1;1,0>:d 8:w {Compacted,$15.dst}
        shl (8|M0) r93.0<1>:d r93.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r94.0<1>:d r94.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r95.0<1>:d r95.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r96.0<1>:d r96.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r97.0<1>:d r97.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r98.0<1>:d r98.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r99.0<1>:d r99.0<1;1,0>:d 8:w {Compacted}
        sync.nop null {Compacted,I@1}
        dpasw.8x8 (8|M0) r68:d r68:d r216:b r180.0:ub {$12}
        dpasw.8x8 (8|M0) r76:d r76:d r224:b r180.0:ub {$13}
        dpasw.8x8 (8|M0) r84:d r84:d r232:b r180.0:ub {$14}
        dpasw.8x8 (8|M0) r92:d r92:d r240:b r180.0:ub {$15}
        sync.allrd ($12,$13,$14,$15)
        mul (8|M0) r101.0<1>:f r125.0<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r125.1<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r125.2<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r125.3<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r125.4<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r125.5<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r125.6<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r125.7<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mov (8|M0) r68.0<1>:f r68.0<1;1,0>:d {Compacted,$12.dst}
        mov (8|M0) r69.0<1>:f r69.0<1;1,0>:d {Compacted}
        mov (8|M0) r70.0<1>:f r70.0<1;1,0>:d {Compacted}
        mov (8|M0) r71.0<1>:f r71.0<1;1,0>:d {Compacted}
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d {Compacted}
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d {Compacted}
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d {Compacted}
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r101.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r102.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r103.0<1;0>:f r70.0<1>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r104.0<1;0>:f r71.0<1>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r105.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r106.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r107.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r108.0<1;0>:f r75.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r125.0<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r125.1<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r125.2<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r125.3<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r125.4<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r125.5<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r125.6<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r125.7<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d {Compacted,$13.dst}
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d {Compacted}
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d {Compacted}
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d {Compacted}
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d {Compacted}
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d {Compacted}
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d {Compacted}
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r101.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r102.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r103.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r104.0<1;0>:f r79.0<1>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r105.0<1;0>:f r80.0<1>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r106.0<1;0>:f r81.0<1>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r107.0<1;0>:f r82.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r108.0<1;0>:f r83.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r125.0<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r125.1<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r125.2<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r125.3<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r125.4<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r125.5<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r125.6<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r125.7<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d {Compacted,$14.dst}
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d {Compacted}
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d {Compacted}
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d {Compacted}
        mov (8|M0) r88.0<1>:f r88.0<1;1,0>:d {Compacted}
        mov (8|M0) r89.0<1>:f r89.0<1;1,0>:d {Compacted}
        mov (8|M0) r90.0<1>:f r90.0<1;1,0>:d {Compacted}
        mov (8|M0) r91.0<1>:f r91.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r101.0<1;0>:f r84.0<1>:f {Compacted}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r102.0<1;0>:f r85.0<1>:f {Compacted}
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r103.0<1;0>:f r86.0<1>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r104.0<1;0>:f r87.0<1>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r105.0<1;0>:f r88.0<1>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r106.0<1;0>:f r89.0<1>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r107.0<1;0>:f r90.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r108.0<1;0>:f r91.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r125.0<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r125.1<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r125.2<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r125.3<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r125.4<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r125.5<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r125.6<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r125.7<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mov (8|M0) r92.0<1>:f r92.0<1;1,0>:d {Compacted,$15.dst}
        mov (8|M0) r93.0<1>:f r93.0<1;1,0>:d {Compacted}
        mov (8|M0) r94.0<1>:f r94.0<1;1,0>:d {Compacted}
        mov (8|M0) r95.0<1>:f r95.0<1;1,0>:d {Compacted}
        mov (8|M0) r96.0<1>:f r96.0<1;1,0>:d {Compacted}
        mov (8|M0) r97.0<1>:f r97.0<1;1,0>:d {Compacted}
        mov (8|M0) r98.0<1>:f r98.0<1;1,0>:d {Compacted}
        mov (8|M0) r99.0<1>:f r99.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r101.0<1;0>:f r92.0<1>:f {Compacted}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r102.0<1;0>:f r93.0<1>:f {Compacted}
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r103.0<1;0>:f r94.0<1>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r104.0<1;0>:f r95.0<1>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r105.0<1;0>:f r96.0<1>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r106.0<1;0>:f r97.0<1>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r107.0<1;0>:f r98.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r108.0<1;0>:f r99.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
// Block 2
        mov (8|M0) r148.0<1>:uw r113.0<2;1,0>:uw {A@1}
        mov (8|M0) r100.0<1>:f r148.0<1;1,0>:hf {I@1}
        mov (8|M0) r148.0<1>:uw r115.0<2;1,0>:uw {A@1}
        mov (8|M0) r109.0<1>:f r148.0<1;1,0>:hf {I@1}
        mov (8|M0) r148.0<1>:uw r117.0<2;1,0>:uw {A@1}
        mov (8|M0) r110.0<1>:f r148.0<1;1,0>:hf {I@1}
        mov (8|M0) r148.0<1>:uw r119.0<2;1,0>:uw {A@1}
        mov (8|M0) r111.0<1>:f r148.0<1;1,0>:hf {I@1}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9)
        add (8|M0) r140.0<1>:d r140.0<1;1,0>:d 32:w
        send.ugm (8|M0) r216 r140 null:0 a0.1 0x22804500 {ExBSO,A@1,$4}
        add (8|M0) r141.0<1>:d r141.0<1;1,0>:d 32:w
        send.ugm (8|M0) r224 r141 null:0 a0.1 0x22804500 {ExBSO,A@1,$5}
        add (8|M0) r142.0<1>:d r142.0<1;1,0>:d 32:w
        send.ugm (8|M0) r232 r142 null:0 a0.1 0x22804500 {ExBSO,A@1,$6}
        add (8|M0) r143.0<1>:d r143.0<1;1,0>:d 32:w
        send.ugm (8|M0) r240 r143 null:0 a0.1 0x22804500 {ExBSO,A@1,$7}
(W)      add (1|M0) r136.0<1>:d r136.0<0;1,0>:d r2.0<0;1,0>:d
(W)      send.ugm (1|M0) r124 r136 null:0 a0.0 0x2210C500 {ExBSO,A@1,$8}
(W)      add (1|M0) r137.0<1>:d r137.0<0;1,0>:d r2.0<0;1,0>:d
(W)      send.ugm (1|M0) r125 r137 null:0 a0.0 0x2210C500 {ExBSO,A@1,$9}
        sync.nop null {Compacted,A@1}
        dpasw.8x8 (8|M0) r68:d null:d r184:b r152.0:b {$12}
        dpasw.8x8 (8|M0) r76:d null:d r192:b r152.0:b {$13}
        dpasw.8x8 (8|M0) r84:d null:d r200:b r152.0:b {$14}
        dpasw.8x8 (8|M0) r92:d null:d r208:b r152.0:b {$15}
(W)      add (1|M0) r128.0<1>:d r128.0<0;1,0>:d 512:w
(W)      add (1|M0) r132.0<1>:d r128.0<0;1,0>:d 256:w {I@1}
(W)      send.ugm (1|M0) r168 r128 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W)      send.ugm (1|M0) r172 r132 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)      add (1|M0) r129.0<1>:d r129.0<0;1,0>:d 512:w
(W)      add (1|M0) r133.0<1>:d r129.0<0;1,0>:d 256:w {I@1}
(W)      send.ugm (1|M0) r176 r129 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W)      send.ugm (1|M0) r180 r133 null:0 a0.0 0x2240E500 {ExBSO,A@1,$3}
        shl (8|M0) r68.0<1>:d r68.0<1;1,0>:d 8:w {Compacted,$12.dst}
        shl (8|M0) r69.0<1>:d r69.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r70.0<1>:d r70.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r71.0<1>:d r71.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w {Compacted,$13.dst}
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w {Compacted,$14.dst}
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r88.0<1>:d r88.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r89.0<1>:d r89.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r90.0<1>:d r90.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r91.0<1>:d r91.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r92.0<1>:d r92.0<1;1,0>:d 8:w {Compacted,$15.dst}
        shl (8|M0) r93.0<1>:d r93.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r94.0<1>:d r94.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r95.0<1>:d r95.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r96.0<1>:d r96.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r97.0<1>:d r97.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r98.0<1>:d r98.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r99.0<1>:d r99.0<1;1,0>:d 8:w {Compacted}
        sync.nop null {Compacted,I@1}
        dpasw.8x8 (8|M0) r68:d r68:d r184:b r156.0:ub {$12}
        dpasw.8x8 (8|M0) r76:d r76:d r192:b r156.0:ub {$13}
        dpasw.8x8 (8|M0) r84:d r84:d r200:b r156.0:ub {$14}
        dpasw.8x8 (8|M0) r92:d r92:d r208:b r156.0:ub {$15}
        sync.allrd ($12,$13,$14,$15)
        mul (8|M0) r101.0<1>:f r120.0<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r120.1<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r120.2<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r120.3<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r120.4<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r120.5<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r120.6<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r120.7<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mov (8|M0) r68.0<1>:f r68.0<1;1,0>:d {Compacted,$12.dst}
        mov (8|M0) r69.0<1>:f r69.0<1;1,0>:d {Compacted}
        mov (8|M0) r70.0<1>:f r70.0<1;1,0>:d {Compacted}
        mov (8|M0) r71.0<1>:f r71.0<1;1,0>:d {Compacted}
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d {Compacted}
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d {Compacted}
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d {Compacted}
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r4.0<1>:f r4.0<1;0>:f r101.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r102.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r12.0<1>:f r12.0<1;0>:f r103.0<1;0>:f r70.0<1>:f {Compacted}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r104.0<1;0>:f r71.0<1>:f {Compacted}
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r105.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r106.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r107.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r108.0<1;0>:f r75.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r120.0<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r120.1<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r120.2<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r120.3<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r120.4<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r120.5<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r120.6<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r120.7<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d {Compacted,$13.dst}
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d {Compacted}
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d {Compacted}
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d {Compacted}
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d {Compacted}
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d {Compacted}
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d {Compacted}
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r5.0<1>:f r5.0<1;0>:f r101.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r102.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r13.0<1>:f r13.0<1;0>:f r103.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r104.0<1;0>:f r79.0<1>:f {Compacted}
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r105.0<1;0>:f r80.0<1>:f {Compacted}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r106.0<1;0>:f r81.0<1>:f {Compacted}
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r107.0<1;0>:f r82.0<1>:f {Compacted}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r108.0<1;0>:f r83.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r120.0<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r120.1<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r120.2<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r120.3<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r120.4<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r120.5<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r120.6<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r120.7<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d {Compacted,$14.dst}
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d {Compacted}
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d {Compacted}
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d {Compacted}
        mov (8|M0) r88.0<1>:f r88.0<1;1,0>:d {Compacted}
        mov (8|M0) r89.0<1>:f r89.0<1;1,0>:d {Compacted}
        mov (8|M0) r90.0<1>:f r90.0<1;1,0>:d {Compacted}
        mov (8|M0) r91.0<1>:f r91.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r6.0<1>:f r6.0<1;0>:f r101.0<1;0>:f r84.0<1>:f {Compacted}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r102.0<1;0>:f r85.0<1>:f {Compacted}
        mad (8|M0) r14.0<1>:f r14.0<1;0>:f r103.0<1;0>:f r86.0<1>:f {Compacted}
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r104.0<1;0>:f r87.0<1>:f {Compacted}
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r105.0<1;0>:f r88.0<1>:f {Compacted}
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r106.0<1;0>:f r89.0<1>:f {Compacted}
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r107.0<1;0>:f r90.0<1>:f {Compacted}
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r108.0<1;0>:f r91.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r120.0<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r120.1<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r120.2<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r120.3<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r120.4<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r120.5<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r120.6<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r120.7<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mov (8|M0) r92.0<1>:f r92.0<1;1,0>:d {Compacted,$15.dst}
        mov (8|M0) r93.0<1>:f r93.0<1;1,0>:d {Compacted}
        mov (8|M0) r94.0<1>:f r94.0<1;1,0>:d {Compacted}
        mov (8|M0) r95.0<1>:f r95.0<1;1,0>:d {Compacted}
        mov (8|M0) r96.0<1>:f r96.0<1;1,0>:d {Compacted}
        mov (8|M0) r97.0<1>:f r97.0<1;1,0>:d {Compacted}
        mov (8|M0) r98.0<1>:f r98.0<1;1,0>:d {Compacted}
        mov (8|M0) r99.0<1>:f r99.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r7.0<1>:f r7.0<1;0>:f r101.0<1;0>:f r92.0<1>:f {Compacted}
        mad (8|M0) r11.0<1>:f r11.0<1;0>:f r102.0<1;0>:f r93.0<1>:f {Compacted}
        mad (8|M0) r15.0<1>:f r15.0<1;0>:f r103.0<1;0>:f r94.0<1>:f {Compacted}
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r104.0<1;0>:f r95.0<1>:f {Compacted}
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r105.0<1;0>:f r96.0<1>:f {Compacted}
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r106.0<1;0>:f r97.0<1>:f {Compacted}
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r107.0<1;0>:f r98.0<1>:f {Compacted}
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r108.0<1;0>:f r99.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        sync.nop null {Compacted,A@1}
        dpasw.8x8 (8|M0) r68:d null:d r184:b r160.0:b {$12}
        dpasw.8x8 (8|M0) r76:d null:d r192:b r160.0:b {$13}
        dpasw.8x8 (8|M0) r84:d null:d r200:b r160.0:b {$14}
        dpasw.8x8 (8|M0) r92:d null:d r208:b r160.0:b {$15}
        shl (8|M0) r68.0<1>:d r68.0<1;1,0>:d 8:w {Compacted,$12.dst}
        shl (8|M0) r69.0<1>:d r69.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r70.0<1>:d r70.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r71.0<1>:d r71.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w {Compacted,$13.dst}
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w {Compacted,$14.dst}
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r88.0<1>:d r88.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r89.0<1>:d r89.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r90.0<1>:d r90.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r91.0<1>:d r91.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r92.0<1>:d r92.0<1;1,0>:d 8:w {Compacted,$15.dst}
        shl (8|M0) r93.0<1>:d r93.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r94.0<1>:d r94.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r95.0<1>:d r95.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r96.0<1>:d r96.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r97.0<1>:d r97.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r98.0<1>:d r98.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r99.0<1>:d r99.0<1;1,0>:d 8:w {Compacted}
        sync.nop null {Compacted,I@1}
        dpasw.8x8 (8|M0) r68:d r68:d r184:b r164.0:ub {$12}
        dpasw.8x8 (8|M0) r76:d r76:d r192:b r164.0:ub {$13}
        dpasw.8x8 (8|M0) r84:d r84:d r200:b r164.0:ub {$14}
        dpasw.8x8 (8|M0) r92:d r92:d r208:b r164.0:ub {$15}
        sync.allrd ($12,$13,$14,$15)
        mul (8|M0) r101.0<1>:f r121.0<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r121.1<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r121.2<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r121.3<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r121.4<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r121.5<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r121.6<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r121.7<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mov (8|M0) r68.0<1>:f r68.0<1;1,0>:d {Compacted,$12.dst}
        mov (8|M0) r69.0<1>:f r69.0<1;1,0>:d {Compacted}
        mov (8|M0) r70.0<1>:f r70.0<1;1,0>:d {Compacted}
        mov (8|M0) r71.0<1>:f r71.0<1;1,0>:d {Compacted}
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d {Compacted}
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d {Compacted}
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d {Compacted}
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r101.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r102.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r103.0<1;0>:f r70.0<1>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r104.0<1;0>:f r71.0<1>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r105.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r106.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r107.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r108.0<1;0>:f r75.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r121.0<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r121.1<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r121.2<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r121.3<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r121.4<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r121.5<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r121.6<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r121.7<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d {Compacted,$13.dst}
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d {Compacted}
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d {Compacted}
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d {Compacted}
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d {Compacted}
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d {Compacted}
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d {Compacted}
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r101.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r102.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r103.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r104.0<1;0>:f r79.0<1>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r105.0<1;0>:f r80.0<1>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r106.0<1;0>:f r81.0<1>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r107.0<1;0>:f r82.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r108.0<1;0>:f r83.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r121.0<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r121.1<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r121.2<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r121.3<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r121.4<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r121.5<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r121.6<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r121.7<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d {Compacted,$14.dst}
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d {Compacted}
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d {Compacted}
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d {Compacted}
        mov (8|M0) r88.0<1>:f r88.0<1;1,0>:d {Compacted}
        mov (8|M0) r89.0<1>:f r89.0<1;1,0>:d {Compacted}
        mov (8|M0) r90.0<1>:f r90.0<1;1,0>:d {Compacted}
        mov (8|M0) r91.0<1>:f r91.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r101.0<1;0>:f r84.0<1>:f {Compacted}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r102.0<1;0>:f r85.0<1>:f {Compacted}
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r103.0<1;0>:f r86.0<1>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r104.0<1;0>:f r87.0<1>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r105.0<1;0>:f r88.0<1>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r106.0<1;0>:f r89.0<1>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r107.0<1;0>:f r90.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r108.0<1;0>:f r91.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r121.0<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r121.1<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r121.2<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r121.3<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r121.4<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r121.5<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r121.6<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r121.7<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mov (8|M0) r92.0<1>:f r92.0<1;1,0>:d {Compacted,$15.dst}
        mov (8|M0) r93.0<1>:f r93.0<1;1,0>:d {Compacted}
        mov (8|M0) r94.0<1>:f r94.0<1;1,0>:d {Compacted}
        mov (8|M0) r95.0<1>:f r95.0<1;1,0>:d {Compacted}
        mov (8|M0) r96.0<1>:f r96.0<1;1,0>:d {Compacted}
        mov (8|M0) r97.0<1>:f r97.0<1;1,0>:d {Compacted}
        mov (8|M0) r98.0<1>:f r98.0<1;1,0>:d {Compacted}
        mov (8|M0) r99.0<1>:f r99.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r101.0<1;0>:f r92.0<1>:f {Compacted}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r102.0<1;0>:f r93.0<1>:f {Compacted}
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r103.0<1;0>:f r94.0<1>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r104.0<1;0>:f r95.0<1>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r105.0<1;0>:f r96.0<1>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r106.0<1;0>:f r97.0<1>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r107.0<1;0>:f r98.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r108.0<1;0>:f r99.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
// Block 3
        mov (8|M0) r148.0<1>:uw r113.1<2;1,0>:uw {A@1}
        mov (8|M0) r100.0<1>:f r148.0<1;1,0>:hf {I@1}
        mov (8|M0) r148.0<1>:uw r115.1<2;1,0>:uw {A@1}
        mov (8|M0) r109.0<1>:f r148.0<1;1,0>:hf {I@1}
        mov (8|M0) r148.0<1>:uw r117.1<2;1,0>:uw {A@1}
        mov (8|M0) r110.0<1>:f r148.0<1;1,0>:hf {I@1}
        mov (8|M0) r148.0<1>:uw r119.1<2;1,0>:uw {A@1}
        mov (8|M0) r111.0<1>:f r148.0<1;1,0>:hf {I@1}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9)
// The next iteration's first panel. The last iteration keeps the address and loads the same bytes again.
(f0.1)  add (8|M0) r140.0<1>:d r140.0<1;1,0>:d 928:w
        send.ugm (8|M0) r184 r140 null:0 a0.1 0x22804500 {ExBSO,A@1,$4}
(f0.1)  add (8|M0) r141.0<1>:d r141.0<1;1,0>:d 928:w
        send.ugm (8|M0) r192 r141 null:0 a0.1 0x22804500 {ExBSO,A@1,$5}
(f0.1)  add (8|M0) r142.0<1>:d r142.0<1;1,0>:d 928:w
        send.ugm (8|M0) r200 r142 null:0 a0.1 0x22804500 {ExBSO,A@1,$6}
(f0.1)  add (8|M0) r143.0<1>:d r143.0<1;1,0>:d 928:w
        send.ugm (8|M0) r208 r143 null:0 a0.1 0x22804500 {ExBSO,A@1,$7}
// The next four scales: 8 bytes on within the row's 16-byte piece, else 120 bytes to its next piece.
// They keep $8..$11 until block 0 reads them. The token scales take $1 and $3, so the activations come in one load of 512 bytes a tile.
(W)     and (1|M0) r149.0<1>:d r2.1<0;1,0>:d 4:w
(W)     mul (1|M0) r149.0<1>:d r149.0<0;1,0>:d 28:w {I@1}
(W)     add (1|M0) r149.1<1>:d -r149.0<0;1,0>:d 120:w {I@1}
        sync.nop null {I@1}
(f0.1)  add (8|M0) r144.0<1>:d r144.0<1;1,0>:d r149.1<0;1,0>:d
        send.ugm (8|M0) r112 r144 null:0 a0.2 0x22201500 {ExBSO,A@1,$8}
(f0.1)  add (8|M0) r145.0<1>:d r145.0<1;1,0>:d r149.1<0;1,0>:d
        send.ugm (8|M0) r114 r145 null:0 a0.2 0x22201500 {ExBSO,A@1,$9}
(f0.1)  add (8|M0) r146.0<1>:d r146.0<1;1,0>:d r149.1<0;1,0>:d
        send.ugm (8|M0) r116 r146 null:0 a0.2 0x22201500 {ExBSO,A@1,$10}
(f0.1)  add (8|M0) r147.0<1>:d r147.0<1;1,0>:d r149.1<0;1,0>:d
        send.ugm (8|M0) r118 r147 null:0 a0.2 0x22201500 {ExBSO,A@1,$11}
(W&f0.1)add (1|M0) r136.0<1>:d r136.0<0;1,0>:d r2.0<0;1,0>:d
(W&f0.1)add (1|M0) r137.0<1>:d r137.0<0;1,0>:d r2.0<0;1,0>:d
        sync.nop null {Compacted,A@1}
        dpasw.8x8 (8|M0) r68:d null:d r216:b r168.0:b {$12}
        dpasw.8x8 (8|M0) r76:d null:d r224:b r168.0:b {$13}
        dpasw.8x8 (8|M0) r84:d null:d r232:b r168.0:b {$14}
        dpasw.8x8 (8|M0) r92:d null:d r240:b r168.0:b {$15}
(W&f0.1)add (1|M0) r128.0<1>:d r128.0<0;1,0>:d 512:w
(W)      add (1|M0) r132.0<1>:d r128.0<0;1,0>:d 256:w {A@1}
(W)      send.ugm (1|M0) r152 r128 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W)      send.ugm (1|M0) r156 r132 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W&f0.1)add (1|M0) r129.0<1>:d r129.0<0;1,0>:d 512:w
(W)      add (1|M0) r133.0<1>:d r129.0<0;1,0>:d 256:w {A@1}
(W)      send.ugm (1|M0) r160 r129 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W)      send.ugm (1|M0) r164 r133 null:0 a0.0 0x2240E500 {ExBSO,A@1,$3}
        shl (8|M0) r68.0<1>:d r68.0<1;1,0>:d 8:w {Compacted,$12.dst}
        shl (8|M0) r69.0<1>:d r69.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r70.0<1>:d r70.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r71.0<1>:d r71.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w {Compacted,$13.dst}
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w {Compacted,$14.dst}
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r88.0<1>:d r88.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r89.0<1>:d r89.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r90.0<1>:d r90.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r91.0<1>:d r91.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r92.0<1>:d r92.0<1;1,0>:d 8:w {Compacted,$15.dst}
        shl (8|M0) r93.0<1>:d r93.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r94.0<1>:d r94.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r95.0<1>:d r95.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r96.0<1>:d r96.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r97.0<1>:d r97.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r98.0<1>:d r98.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r99.0<1>:d r99.0<1;1,0>:d 8:w {Compacted}
        sync.nop null {Compacted,I@1}
        dpasw.8x8 (8|M0) r68:d r68:d r216:b r172.0:ub {$12}
        dpasw.8x8 (8|M0) r76:d r76:d r224:b r172.0:ub {$13}
        dpasw.8x8 (8|M0) r84:d r84:d r232:b r172.0:ub {$14}
        dpasw.8x8 (8|M0) r92:d r92:d r240:b r172.0:ub {$15}
        sync.allrd ($12,$13,$14,$15)
        mul (8|M0) r101.0<1>:f r124.0<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r124.1<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r124.2<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r124.3<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r124.4<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r124.5<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r124.6<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r124.7<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mov (8|M0) r68.0<1>:f r68.0<1;1,0>:d {Compacted,$12.dst}
        mov (8|M0) r69.0<1>:f r69.0<1;1,0>:d {Compacted}
        mov (8|M0) r70.0<1>:f r70.0<1;1,0>:d {Compacted}
        mov (8|M0) r71.0<1>:f r71.0<1;1,0>:d {Compacted}
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d {Compacted}
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d {Compacted}
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d {Compacted}
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r4.0<1>:f r4.0<1;0>:f r101.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r102.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r12.0<1>:f r12.0<1;0>:f r103.0<1;0>:f r70.0<1>:f {Compacted}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r104.0<1;0>:f r71.0<1>:f {Compacted}
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r105.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r106.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r107.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r108.0<1;0>:f r75.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r124.0<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r124.1<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r124.2<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r124.3<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r124.4<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r124.5<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r124.6<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r124.7<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d {Compacted,$13.dst}
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d {Compacted}
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d {Compacted}
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d {Compacted}
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d {Compacted}
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d {Compacted}
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d {Compacted}
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r5.0<1>:f r5.0<1;0>:f r101.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r102.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r13.0<1>:f r13.0<1;0>:f r103.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r104.0<1;0>:f r79.0<1>:f {Compacted}
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r105.0<1;0>:f r80.0<1>:f {Compacted}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r106.0<1;0>:f r81.0<1>:f {Compacted}
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r107.0<1;0>:f r82.0<1>:f {Compacted}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r108.0<1;0>:f r83.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r124.0<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r124.1<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r124.2<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r124.3<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r124.4<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r124.5<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r124.6<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r124.7<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d {Compacted,$14.dst}
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d {Compacted}
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d {Compacted}
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d {Compacted}
        mov (8|M0) r88.0<1>:f r88.0<1;1,0>:d {Compacted}
        mov (8|M0) r89.0<1>:f r89.0<1;1,0>:d {Compacted}
        mov (8|M0) r90.0<1>:f r90.0<1;1,0>:d {Compacted}
        mov (8|M0) r91.0<1>:f r91.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r6.0<1>:f r6.0<1;0>:f r101.0<1;0>:f r84.0<1>:f {Compacted}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r102.0<1;0>:f r85.0<1>:f {Compacted}
        mad (8|M0) r14.0<1>:f r14.0<1;0>:f r103.0<1;0>:f r86.0<1>:f {Compacted}
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r104.0<1;0>:f r87.0<1>:f {Compacted}
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r105.0<1;0>:f r88.0<1>:f {Compacted}
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r106.0<1;0>:f r89.0<1>:f {Compacted}
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r107.0<1;0>:f r90.0<1>:f {Compacted}
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r108.0<1;0>:f r91.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r124.0<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r124.1<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r124.2<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r124.3<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r124.4<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r124.5<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r124.6<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r124.7<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mov (8|M0) r92.0<1>:f r92.0<1;1,0>:d {Compacted,$15.dst}
        mov (8|M0) r93.0<1>:f r93.0<1;1,0>:d {Compacted}
        mov (8|M0) r94.0<1>:f r94.0<1;1,0>:d {Compacted}
        mov (8|M0) r95.0<1>:f r95.0<1;1,0>:d {Compacted}
        mov (8|M0) r96.0<1>:f r96.0<1;1,0>:d {Compacted}
        mov (8|M0) r97.0<1>:f r97.0<1;1,0>:d {Compacted}
        mov (8|M0) r98.0<1>:f r98.0<1;1,0>:d {Compacted}
        mov (8|M0) r99.0<1>:f r99.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r7.0<1>:f r7.0<1;0>:f r101.0<1;0>:f r92.0<1>:f {Compacted}
        mad (8|M0) r11.0<1>:f r11.0<1;0>:f r102.0<1;0>:f r93.0<1>:f {Compacted}
        mad (8|M0) r15.0<1>:f r15.0<1;0>:f r103.0<1;0>:f r94.0<1>:f {Compacted}
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r104.0<1;0>:f r95.0<1>:f {Compacted}
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r105.0<1;0>:f r96.0<1>:f {Compacted}
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r106.0<1;0>:f r97.0<1>:f {Compacted}
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r107.0<1;0>:f r98.0<1>:f {Compacted}
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r108.0<1;0>:f r99.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        sync.nop null {Compacted,A@1}
        dpasw.8x8 (8|M0) r68:d null:d r216:b r176.0:b {$12}
        dpasw.8x8 (8|M0) r76:d null:d r224:b r176.0:b {$13}
        dpasw.8x8 (8|M0) r84:d null:d r232:b r176.0:b {$14}
        dpasw.8x8 (8|M0) r92:d null:d r240:b r176.0:b {$15}
        shl (8|M0) r68.0<1>:d r68.0<1;1,0>:d 8:w {Compacted,$12.dst}
        shl (8|M0) r69.0<1>:d r69.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r70.0<1>:d r70.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r71.0<1>:d r71.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w {Compacted,$13.dst}
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w {Compacted,$14.dst}
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r88.0<1>:d r88.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r89.0<1>:d r89.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r90.0<1>:d r90.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r91.0<1>:d r91.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r92.0<1>:d r92.0<1;1,0>:d 8:w {Compacted,$15.dst}
        shl (8|M0) r93.0<1>:d r93.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r94.0<1>:d r94.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r95.0<1>:d r95.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r96.0<1>:d r96.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r97.0<1>:d r97.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r98.0<1>:d r98.0<1;1,0>:d 8:w {Compacted}
        shl (8|M0) r99.0<1>:d r99.0<1;1,0>:d 8:w {Compacted}
        sync.nop null {Compacted,I@1}
        dpasw.8x8 (8|M0) r68:d r68:d r216:b r180.0:ub {$12}
        dpasw.8x8 (8|M0) r76:d r76:d r224:b r180.0:ub {$13}
        dpasw.8x8 (8|M0) r84:d r84:d r232:b r180.0:ub {$14}
        dpasw.8x8 (8|M0) r92:d r92:d r240:b r180.0:ub {$15}
        sync.allrd ($12,$13,$14,$15)
        mul (8|M0) r101.0<1>:f r125.0<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r125.1<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r125.2<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r125.3<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r125.4<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r125.5<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r125.6<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r125.7<0;1,0>:f r100.0<1;1,0>:f {Compacted}
        mov (8|M0) r68.0<1>:f r68.0<1;1,0>:d {Compacted,$12.dst}
        mov (8|M0) r69.0<1>:f r69.0<1;1,0>:d {Compacted}
        mov (8|M0) r70.0<1>:f r70.0<1;1,0>:d {Compacted}
        mov (8|M0) r71.0<1>:f r71.0<1;1,0>:d {Compacted}
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d {Compacted}
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d {Compacted}
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d {Compacted}
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r101.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r102.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r103.0<1;0>:f r70.0<1>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r104.0<1;0>:f r71.0<1>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r105.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r106.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r107.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r108.0<1;0>:f r75.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r125.0<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r125.1<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r125.2<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r125.3<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r125.4<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r125.5<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r125.6<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r125.7<0;1,0>:f r109.0<1;1,0>:f {Compacted}
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d {Compacted,$13.dst}
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d {Compacted}
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d {Compacted}
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d {Compacted}
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d {Compacted}
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d {Compacted}
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d {Compacted}
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r101.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r102.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r103.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r104.0<1;0>:f r79.0<1>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r105.0<1;0>:f r80.0<1>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r106.0<1;0>:f r81.0<1>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r107.0<1;0>:f r82.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r108.0<1;0>:f r83.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r125.0<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r125.1<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r125.2<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r125.3<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r125.4<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r125.5<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r125.6<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r125.7<0;1,0>:f r110.0<1;1,0>:f {Compacted}
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d {Compacted,$14.dst}
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d {Compacted}
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d {Compacted}
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d {Compacted}
        mov (8|M0) r88.0<1>:f r88.0<1;1,0>:d {Compacted}
        mov (8|M0) r89.0<1>:f r89.0<1;1,0>:d {Compacted}
        mov (8|M0) r90.0<1>:f r90.0<1;1,0>:d {Compacted}
        mov (8|M0) r91.0<1>:f r91.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r101.0<1;0>:f r84.0<1>:f {Compacted}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r102.0<1;0>:f r85.0<1>:f {Compacted}
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r103.0<1;0>:f r86.0<1>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r104.0<1;0>:f r87.0<1>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r105.0<1;0>:f r88.0<1>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r106.0<1;0>:f r89.0<1>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r107.0<1;0>:f r90.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r108.0<1;0>:f r91.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
        mul (8|M0) r101.0<1>:f r125.0<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r125.1<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r125.2<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r104.0<1>:f r125.3<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r105.0<1>:f r125.4<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r106.0<1>:f r125.5<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r107.0<1>:f r125.6<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mul (8|M0) r108.0<1>:f r125.7<0;1,0>:f r111.0<1;1,0>:f {Compacted}
        mov (8|M0) r92.0<1>:f r92.0<1;1,0>:d {Compacted,$15.dst}
        mov (8|M0) r93.0<1>:f r93.0<1;1,0>:d {Compacted}
        mov (8|M0) r94.0<1>:f r94.0<1;1,0>:d {Compacted}
        mov (8|M0) r95.0<1>:f r95.0<1;1,0>:d {Compacted}
        mov (8|M0) r96.0<1>:f r96.0<1;1,0>:d {Compacted}
        mov (8|M0) r97.0<1>:f r97.0<1;1,0>:d {Compacted}
        mov (8|M0) r98.0<1>:f r98.0<1;1,0>:d {Compacted}
        mov (8|M0) r99.0<1>:f r99.0<1;1,0>:d {Compacted}
        sync.nop null {Compacted,A@1}
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r101.0<1;0>:f r92.0<1>:f {Compacted}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r102.0<1;0>:f r93.0<1>:f {Compacted}
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r103.0<1;0>:f r94.0<1>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r104.0<1;0>:f r95.0<1>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r105.0<1;0>:f r96.0<1>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r106.0<1;0>:f r97.0<1>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r107.0<1;0>:f r98.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r108.0<1;0>:f r99.0<1>:f {Compacted}
        sync.nop null {Compacted,A@1}
(W&f0.1)jmpi Lloop
        sync.allwr
// Full tiles use one contiguous 128-byte store per token.
(W)      mul (8|M0) acc0.0<1>:d r3.6<0;1,0>:d r2.8<0;1,0>:uw
        mach (8|M0) r72.0<1>:d r3.6<0;1,0>:d r2.4<0;1,0>:d
(W)      shl (1|M0) r3.2<1>:d r2.4<0;1,0>:d 2:w
(W)      add (1|M0) r68.0<1>:d r72.0<0;1,0>:d r3.4<0;1,0>:d {I@2}
(W)      shl (1|M0) r68.0<1>:d r68.0<0;1,0>:d 2:w {I@1}
// r2.0 counts the live tokens remaining in the tile.
(W)      add (1|M0) r2.0<1>:d r3.7<0;1,0>:d -r3.6<0;1,0>:d
// Both threads of a pair store whole tiles, or both go to the tail.
(W)      and (1|M0) r3.3<1>:ud r3.4<0;1,0>:ud 0xFFFFFFC0:ud
(W)      add (1|M0) r3.3<1>:d r3.3<0;1,0>:d 64:w {I@1}
(W)      cmp (1|M0) (gt)f0.0 null<1>:ud r3.3<0;1,0>:ud r2.4<0;1,0>:ud {I@1}
(W&f0.0)jmpi Ltail
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 0:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r68 r4:4 a0.3 0x2200E504 {ExBSO,A@1,$0}
(W)      add (1|M0) r69.0<1>:ud r68.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 1:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r69 r8:4 a0.3 0x2200E504 {ExBSO,A@1,$1}
(W)      add (1|M0) r70.0<1>:ud r69.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 2:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r70 r12:4 a0.3 0x2200E504 {ExBSO,A@1,$2}
(W)      add (1|M0) r71.0<1>:ud r70.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 3:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r71 r16:4 a0.3 0x2200E504 {ExBSO,A@1,$3}
(W)      add (1|M0) r72.0<1>:ud r71.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 4:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r72 r20:4 a0.3 0x2200E504 {ExBSO,A@1,$4}
(W)      add (1|M0) r73.0<1>:ud r72.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 5:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r73 r24:4 a0.3 0x2200E504 {ExBSO,A@1,$5}
(W)      add (1|M0) r74.0<1>:ud r73.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 6:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r74 r28:4 a0.3 0x2200E504 {ExBSO,A@1,$6}
(W)      add (1|M0) r75.0<1>:ud r74.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 7:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r75 r32:4 a0.3 0x2200E504 {ExBSO,A@1,$7}
(W)      add (1|M0) r76.0<1>:ud r75.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 8:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r76 r36:4 a0.3 0x2200E504 {ExBSO,A@1,$8}
(W)      add (1|M0) r77.0<1>:ud r76.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 9:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r77 r40:4 a0.3 0x2200E504 {ExBSO,A@1,$9}
(W)      add (1|M0) r78.0<1>:ud r77.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 10:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r78 r44:4 a0.3 0x2200E504 {ExBSO,A@1,$10}
(W)      add (1|M0) r79.0<1>:ud r78.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 11:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r79 r48:4 a0.3 0x2200E504 {ExBSO,A@1,$11}
(W)      add (1|M0) r80.0<1>:ud r79.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 12:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r80 r52:4 a0.3 0x2200E504 {ExBSO,A@1,$12}
(W)      add (1|M0) r81.0<1>:ud r80.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 13:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r81 r56:4 a0.3 0x2200E504 {ExBSO,A@1,$13}
(W)      add (1|M0) r82.0<1>:ud r81.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 14:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r82 r60:4 a0.3 0x2200E504 {ExBSO,A@1,$14}
(W)      add (1|M0) r83.0<1>:ud r82.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (le)f1.0 null<1>:d r2.0<0;1,0>:d 15:w {I@1}
(W&f1.0)jmpi Lend
(W)      send.ugm (1|M0) null r83 r64:4 a0.3 0x2200E504 {ExBSO,A@1,$15}
(W)      jmpi Lend
Ltail:
// A vector past the last row stores nothing: its count of live tokens becomes 0 instead of a jump.
// A partial row tile has one, two or three complete SIMD8 vectors, a full one beside it in the pair has four.
(W)      add (1|M0) r3.3<1>:d r3.4<0;1,0>:d 0:w
(W)      cmp (1|M0) (ge)f0.0 null<1>:ud r3.3<0;1,0>:ud r2.4<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r2.0<1>:d 0:w {I@1}
(W)      add (1|M0) r72.0<1>:ud r68.0<0;1,0>:ud 0:w {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 0:w {I@1}
(W&f1.0)send.ugm (1|M0) null r72 r4:1 a0.3 0x2200C504 {ExBSO,A@1,$0}
(W)      add (1|M0) r73.0<1>:ud r72.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 1:w {I@1}
(W&f1.0)send.ugm (1|M0) null r73 r8:1 a0.3 0x2200C504 {ExBSO,A@1,$1}
(W)      add (1|M0) r74.0<1>:ud r73.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 2:w {I@1}
(W&f1.0)send.ugm (1|M0) null r74 r12:1 a0.3 0x2200C504 {ExBSO,A@1,$2}
(W)      add (1|M0) r75.0<1>:ud r74.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 3:w {I@1}
(W&f1.0)send.ugm (1|M0) null r75 r16:1 a0.3 0x2200C504 {ExBSO,A@1,$3}
(W)      add (1|M0) r76.0<1>:ud r75.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 4:w {I@1}
(W&f1.0)send.ugm (1|M0) null r76 r20:1 a0.3 0x2200C504 {ExBSO,A@1,$4}
(W)      add (1|M0) r77.0<1>:ud r76.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 5:w {I@1}
(W&f1.0)send.ugm (1|M0) null r77 r24:1 a0.3 0x2200C504 {ExBSO,A@1,$5}
(W)      add (1|M0) r78.0<1>:ud r77.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 6:w {I@1}
(W&f1.0)send.ugm (1|M0) null r78 r28:1 a0.3 0x2200C504 {ExBSO,A@1,$6}
(W)      add (1|M0) r79.0<1>:ud r78.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 7:w {I@1}
(W&f1.0)send.ugm (1|M0) null r79 r32:1 a0.3 0x2200C504 {ExBSO,A@1,$7}
(W)      add (1|M0) r80.0<1>:ud r79.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 8:w {I@1}
(W&f1.0)send.ugm (1|M0) null r80 r36:1 a0.3 0x2200C504 {ExBSO,A@1,$8}
(W)      add (1|M0) r81.0<1>:ud r80.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 9:w {I@1}
(W&f1.0)send.ugm (1|M0) null r81 r40:1 a0.3 0x2200C504 {ExBSO,A@1,$9}
(W)      add (1|M0) r82.0<1>:ud r81.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 10:w {I@1}
(W&f1.0)send.ugm (1|M0) null r82 r44:1 a0.3 0x2200C504 {ExBSO,A@1,$10}
(W)      add (1|M0) r83.0<1>:ud r82.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 11:w {I@1}
(W&f1.0)send.ugm (1|M0) null r83 r48:1 a0.3 0x2200C504 {ExBSO,A@1,$11}
(W)      add (1|M0) r84.0<1>:ud r83.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 12:w {I@1}
(W&f1.0)send.ugm (1|M0) null r84 r52:1 a0.3 0x2200C504 {ExBSO,A@1,$12}
(W)      add (1|M0) r85.0<1>:ud r84.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 13:w {I@1}
(W&f1.0)send.ugm (1|M0) null r85 r56:1 a0.3 0x2200C504 {ExBSO,A@1,$13}
(W)      add (1|M0) r86.0<1>:ud r85.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 14:w {I@1}
(W&f1.0)send.ugm (1|M0) null r86 r60:1 a0.3 0x2200C504 {ExBSO,A@1,$14}
(W)      add (1|M0) r87.0<1>:ud r86.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 15:w {I@1}
(W&f1.0)send.ugm (1|M0) null r87 r64:1 a0.3 0x2200C504 {ExBSO,A@1,$15}
(W)      add (1|M0) r3.3<1>:d r3.4<0;1,0>:d 8:w
(W)      cmp (1|M0) (ge)f0.0 null<1>:ud r3.3<0;1,0>:ud r2.4<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r2.0<1>:d 0:w {I@1}
(W)      add (1|M0) r88.0<1>:ud r68.0<0;1,0>:ud 32:w {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 0:w {I@1}
(W&f1.0)send.ugm (1|M0) null r88 r5:1 a0.3 0x2200C504 {ExBSO,A@1,$0}
(W)      add (1|M0) r89.0<1>:ud r88.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 1:w {I@1}
(W&f1.0)send.ugm (1|M0) null r89 r9:1 a0.3 0x2200C504 {ExBSO,A@1,$1}
(W)      add (1|M0) r90.0<1>:ud r89.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 2:w {I@1}
(W&f1.0)send.ugm (1|M0) null r90 r13:1 a0.3 0x2200C504 {ExBSO,A@1,$2}
(W)      add (1|M0) r91.0<1>:ud r90.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 3:w {I@1}
(W&f1.0)send.ugm (1|M0) null r91 r17:1 a0.3 0x2200C504 {ExBSO,A@1,$3}
(W)      add (1|M0) r92.0<1>:ud r91.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 4:w {I@1}
(W&f1.0)send.ugm (1|M0) null r92 r21:1 a0.3 0x2200C504 {ExBSO,A@1,$4}
(W)      add (1|M0) r93.0<1>:ud r92.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 5:w {I@1}
(W&f1.0)send.ugm (1|M0) null r93 r25:1 a0.3 0x2200C504 {ExBSO,A@1,$5}
(W)      add (1|M0) r94.0<1>:ud r93.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 6:w {I@1}
(W&f1.0)send.ugm (1|M0) null r94 r29:1 a0.3 0x2200C504 {ExBSO,A@1,$6}
(W)      add (1|M0) r95.0<1>:ud r94.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 7:w {I@1}
(W&f1.0)send.ugm (1|M0) null r95 r33:1 a0.3 0x2200C504 {ExBSO,A@1,$7}
(W)      add (1|M0) r96.0<1>:ud r95.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 8:w {I@1}
(W&f1.0)send.ugm (1|M0) null r96 r37:1 a0.3 0x2200C504 {ExBSO,A@1,$8}
(W)      add (1|M0) r97.0<1>:ud r96.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 9:w {I@1}
(W&f1.0)send.ugm (1|M0) null r97 r41:1 a0.3 0x2200C504 {ExBSO,A@1,$9}
(W)      add (1|M0) r98.0<1>:ud r97.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 10:w {I@1}
(W&f1.0)send.ugm (1|M0) null r98 r45:1 a0.3 0x2200C504 {ExBSO,A@1,$10}
(W)      add (1|M0) r99.0<1>:ud r98.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 11:w {I@1}
(W&f1.0)send.ugm (1|M0) null r99 r49:1 a0.3 0x2200C504 {ExBSO,A@1,$11}
(W)      add (1|M0) r100.0<1>:ud r99.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 12:w {I@1}
(W&f1.0)send.ugm (1|M0) null r100 r53:1 a0.3 0x2200C504 {ExBSO,A@1,$12}
(W)      add (1|M0) r101.0<1>:ud r100.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 13:w {I@1}
(W&f1.0)send.ugm (1|M0) null r101 r57:1 a0.3 0x2200C504 {ExBSO,A@1,$13}
(W)      add (1|M0) r102.0<1>:ud r101.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 14:w {I@1}
(W&f1.0)send.ugm (1|M0) null r102 r61:1 a0.3 0x2200C504 {ExBSO,A@1,$14}
(W)      add (1|M0) r103.0<1>:ud r102.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 15:w {I@1}
(W&f1.0)send.ugm (1|M0) null r103 r65:1 a0.3 0x2200C504 {ExBSO,A@1,$15}
(W)      add (1|M0) r3.3<1>:d r3.4<0;1,0>:d 16:w
(W)      cmp (1|M0) (ge)f0.0 null<1>:ud r3.3<0;1,0>:ud r2.4<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r2.0<1>:d 0:w {I@1}
(W)      add (1|M0) r104.0<1>:ud r68.0<0;1,0>:ud 64:w {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 0:w {I@1}
(W&f1.0)send.ugm (1|M0) null r104 r6:1 a0.3 0x2200C504 {ExBSO,A@1,$0}
(W)      add (1|M0) r105.0<1>:ud r104.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 1:w {I@1}
(W&f1.0)send.ugm (1|M0) null r105 r10:1 a0.3 0x2200C504 {ExBSO,A@1,$1}
(W)      add (1|M0) r106.0<1>:ud r105.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 2:w {I@1}
(W&f1.0)send.ugm (1|M0) null r106 r14:1 a0.3 0x2200C504 {ExBSO,A@1,$2}
(W)      add (1|M0) r107.0<1>:ud r106.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 3:w {I@1}
(W&f1.0)send.ugm (1|M0) null r107 r18:1 a0.3 0x2200C504 {ExBSO,A@1,$3}
(W)      add (1|M0) r108.0<1>:ud r107.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 4:w {I@1}
(W&f1.0)send.ugm (1|M0) null r108 r22:1 a0.3 0x2200C504 {ExBSO,A@1,$4}
(W)      add (1|M0) r109.0<1>:ud r108.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 5:w {I@1}
(W&f1.0)send.ugm (1|M0) null r109 r26:1 a0.3 0x2200C504 {ExBSO,A@1,$5}
(W)      add (1|M0) r110.0<1>:ud r109.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 6:w {I@1}
(W&f1.0)send.ugm (1|M0) null r110 r30:1 a0.3 0x2200C504 {ExBSO,A@1,$6}
(W)      add (1|M0) r111.0<1>:ud r110.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 7:w {I@1}
(W&f1.0)send.ugm (1|M0) null r111 r34:1 a0.3 0x2200C504 {ExBSO,A@1,$7}
(W)      add (1|M0) r112.0<1>:ud r111.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 8:w {I@1}
(W&f1.0)send.ugm (1|M0) null r112 r38:1 a0.3 0x2200C504 {ExBSO,A@1,$8}
(W)      add (1|M0) r113.0<1>:ud r112.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 9:w {I@1}
(W&f1.0)send.ugm (1|M0) null r113 r42:1 a0.3 0x2200C504 {ExBSO,A@1,$9}
(W)      add (1|M0) r114.0<1>:ud r113.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 10:w {I@1}
(W&f1.0)send.ugm (1|M0) null r114 r46:1 a0.3 0x2200C504 {ExBSO,A@1,$10}
(W)      add (1|M0) r115.0<1>:ud r114.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 11:w {I@1}
(W&f1.0)send.ugm (1|M0) null r115 r50:1 a0.3 0x2200C504 {ExBSO,A@1,$11}
(W)      add (1|M0) r116.0<1>:ud r115.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 12:w {I@1}
(W&f1.0)send.ugm (1|M0) null r116 r54:1 a0.3 0x2200C504 {ExBSO,A@1,$12}
(W)      add (1|M0) r117.0<1>:ud r116.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 13:w {I@1}
(W&f1.0)send.ugm (1|M0) null r117 r58:1 a0.3 0x2200C504 {ExBSO,A@1,$13}
(W)      add (1|M0) r118.0<1>:ud r117.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 14:w {I@1}
(W&f1.0)send.ugm (1|M0) null r118 r62:1 a0.3 0x2200C504 {ExBSO,A@1,$14}
(W)      add (1|M0) r119.0<1>:ud r118.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 15:w {I@1}
(W&f1.0)send.ugm (1|M0) null r119 r66:1 a0.3 0x2200C504 {ExBSO,A@1,$15}
(W)      add (1|M0) r3.3<1>:d r3.4<0;1,0>:d 24:w
(W)      cmp (1|M0) (ge)f0.0 null<1>:ud r3.3<0;1,0>:ud r2.4<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r2.0<1>:d 0:w {I@1}
(W)      add (1|M0) r120.0<1>:ud r68.0<0;1,0>:ud 96:w {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 0:w {I@1}
(W&f1.0)send.ugm (1|M0) null r120 r7:1 a0.3 0x2200C504 {ExBSO,A@1,$0}
(W)      add (1|M0) r121.0<1>:ud r120.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 1:w {I@1}
(W&f1.0)send.ugm (1|M0) null r121 r11:1 a0.3 0x2200C504 {ExBSO,A@1,$1}
(W)      add (1|M0) r122.0<1>:ud r121.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 2:w {I@1}
(W&f1.0)send.ugm (1|M0) null r122 r15:1 a0.3 0x2200C504 {ExBSO,A@1,$2}
(W)      add (1|M0) r123.0<1>:ud r122.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 3:w {I@1}
(W&f1.0)send.ugm (1|M0) null r123 r19:1 a0.3 0x2200C504 {ExBSO,A@1,$3}
(W)      add (1|M0) r124.0<1>:ud r123.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 4:w {I@1}
(W&f1.0)send.ugm (1|M0) null r124 r23:1 a0.3 0x2200C504 {ExBSO,A@1,$4}
(W)      add (1|M0) r125.0<1>:ud r124.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 5:w {I@1}
(W&f1.0)send.ugm (1|M0) null r125 r27:1 a0.3 0x2200C504 {ExBSO,A@1,$5}
(W)      add (1|M0) r126.0<1>:ud r125.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 6:w {I@1}
(W&f1.0)send.ugm (1|M0) null r126 r31:1 a0.3 0x2200C504 {ExBSO,A@1,$6}
(W)      add (1|M0) r127.0<1>:ud r126.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 7:w {I@1}
(W&f1.0)send.ugm (1|M0) null r127 r35:1 a0.3 0x2200C504 {ExBSO,A@1,$7}
(W)      add (1|M0) r128.0<1>:ud r127.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 8:w {I@1}
(W&f1.0)send.ugm (1|M0) null r128 r39:1 a0.3 0x2200C504 {ExBSO,A@1,$8}
(W)      add (1|M0) r129.0<1>:ud r128.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 9:w {I@1}
(W&f1.0)send.ugm (1|M0) null r129 r43:1 a0.3 0x2200C504 {ExBSO,A@1,$9}
(W)      add (1|M0) r130.0<1>:ud r129.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 10:w {I@1}
(W&f1.0)send.ugm (1|M0) null r130 r47:1 a0.3 0x2200C504 {ExBSO,A@1,$10}
(W)      add (1|M0) r131.0<1>:ud r130.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 11:w {I@1}
(W&f1.0)send.ugm (1|M0) null r131 r51:1 a0.3 0x2200C504 {ExBSO,A@1,$11}
(W)      add (1|M0) r132.0<1>:ud r131.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 12:w {I@1}
(W&f1.0)send.ugm (1|M0) null r132 r55:1 a0.3 0x2200C504 {ExBSO,A@1,$12}
(W)      add (1|M0) r133.0<1>:ud r132.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 13:w {I@1}
(W&f1.0)send.ugm (1|M0) null r133 r59:1 a0.3 0x2200C504 {ExBSO,A@1,$13}
(W)      add (1|M0) r134.0<1>:ud r133.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 14:w {I@1}
(W&f1.0)send.ugm (1|M0) null r134 r63:1 a0.3 0x2200C504 {ExBSO,A@1,$14}
(W)      add (1|M0) r135.0<1>:ud r134.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)      cmp (1|M0) (gt)f1.0 null<1>:d r2.0<0;1,0>:d 15:w {I@1}
(W&f1.0)send.ugm (1|M0) null r135 r67:1 a0.3 0x2200C504 {ExBSO,A@1,$15}
Lend:
(W)      mov (8|M0) r255.0<1>:f r1.0<1;1,0>:f {Compacted}
(W)      send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
