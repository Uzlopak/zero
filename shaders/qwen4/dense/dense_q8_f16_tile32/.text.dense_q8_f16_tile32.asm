// SIMD8 HC down projection. 32 tokens by 24 rows, eight independent K partitions.
// r16..111 are twelve FP32 accumulator tiles. r112..175 hold two
// activation tiles (value and rounding error). r176..223 hold three
// decoded weight tiles. r224..247 switch from packed Q8 to DPAS results.
// r248..255 hold the four pairs of activation addresses.
L0:
(W)     mov (8|M0) r127.0<1>:ud 0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     sync.allrd null
(W)     sync.allwr null
// r2 contains first row, token, partition, K/32, current block,
// activation tile stride and the first block address in bytes.
(W)     mul (1|M0) r2.0<1>:d r0.1<0;1,0>:d 24:w
(W)     mul (1|M0) r2.1<1>:d r0.6<0;1,0>:d 32:w
(W)     mov (1|M0) r2.2<1>:d r0.8<0;1,0>:ub
(W)     shr (1|M0) r2.3<1>:ud r5.3<0;1,0>:ud 5:w
(W)     mov (1|M0) r2.4<1>:d r2.2<0;1,0>:d {I@2}
(W)     shl (1|M0) r2.5<1>:d r5.3<0;1,0>:d 4:w
(W)     shl (1|M0) r2.7<1>:d r2.2<0;1,0>:d 9:w
(W)     mul (1|M0) r2.6<1>:d r2.1<0;1,0>:d r5.6<0;1,0>:uw
(W)     mul (1|M0) r3.0<1>:d r2.1<0;1,0>:d r5.7<0;1,0>:uw
(W)     shl (1|M0) r3.0<1>:d r3.0<0;1,0>:d 16:w {I@1}
(W)     add (1|M0) r2.6<1>:d r2.6<0;1,0>:d r3.0<0;1,0>:d {I@1}
(W)     shl (1|M0) r2.6<1>:d r2.6<0;1,0>:d 1:w {I@1}
(W)     add (1|M0) r2.6<1>:d r2.6<0;1,0>:d r2.7<0;1,0>:d {I@1}
        mov (8|M0) r3.0<1>:w 0x76543210:v
(W)     add (1|M0) r4.0<1>:d r5.4<0;1,0>:d -1:w
        add (8|M0) r15.0<1>:d r2.0<0;1,0>:d r3.0<1;1,0>:w {I@2}
(W)     shl (1|M0) r2.7<1>:d r2.2<0;1,0>:d 5:w
        sel (8|M0) (lt)f0.0 r3.0<1>:ud r15.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) acc0.0<1>:d r3.0<1;1,0>:d r5.6<0;1,0>:uw {I@1}
        mach (8|M0) r7.0<1>:d r3.0<1;1,0>:d r5.3<0;1,0>:d
        add (8|M0) r7.0<1>:d r7.0<1;1,0>:d r2.7<0;1,0>:d {I@1}
        shr (8|M0) r11.0<1>:ud r7.0<1;1,0>:ud 4:w {I@1}
        add (8|M0) r11.0<1>:d r11.0<1;1,0>:d r5.7<0;1,0>:d {I@1}
        add (8|M0) r15.0<1>:d r15.0<1;1,0>:d 8:w
        sel (8|M0) (lt)f0.0 r3.0<1>:ud r15.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) acc0.0<1>:d r3.0<1;1,0>:d r5.6<0;1,0>:uw {I@1}
        mach (8|M0) r8.0<1>:d r3.0<1;1,0>:d r5.3<0;1,0>:d
        add (8|M0) r8.0<1>:d r8.0<1;1,0>:d r2.7<0;1,0>:d {I@1}
        shr (8|M0) r12.0<1>:ud r8.0<1;1,0>:ud 4:w {I@1}
        add (8|M0) r12.0<1>:d r12.0<1;1,0>:d r5.7<0;1,0>:d {I@1}
        add (8|M0) r15.0<1>:d r15.0<1;1,0>:d 8:w
        sel (8|M0) (lt)f0.0 r3.0<1>:ud r15.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) acc0.0<1>:d r3.0<1;1,0>:d r5.6<0;1,0>:uw {I@1}
        mach (8|M0) r9.0<1>:d r3.0<1;1,0>:d r5.3<0;1,0>:d
        add (8|M0) r9.0<1>:d r9.0<1;1,0>:d r2.7<0;1,0>:d {I@1}
        shr (8|M0) r13.0<1>:ud r9.0<1;1,0>:ud 4:w {I@1}
        add (8|M0) r13.0<1>:d r13.0<1;1,0>:d r5.7<0;1,0>:d {I@1}
(W)     mov (1|M0) a0.0<1>:ud r6.0<0;1,0>:ud
(W)     mov (1|M0) a0.1<1>:ud r6.1<0;1,0>:ud
(W)     mov (1|M0) a0.2<1>:ud r6.2<0;1,0>:ud
(W)     mov (1|M0) a0.3<1>:ud r6.3<0;1,0>:ud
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
        mov (8|M0) r68.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r69.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r70.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r71.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r72.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r73.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r74.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r75.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r76.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r77.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r78.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r79.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r80.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r81.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r82.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r83.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r84.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r85.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r86.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r87.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r88.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r89.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r90.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r91.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r92.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r93.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r94.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r95.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r96.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r97.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r98.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r99.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r100.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r101.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r102.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r103.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r104.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r105.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r106.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r107.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r108.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r109.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r110.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r111.0<1>:f 0.0:f {Compacted}
// Each subgroup visits its original K blocks in steps of eight.
Lblock:
        sync.nop null {A@1}
        send.ugm (8|M0) r224 r7 null:0 a0.2 0x22804500 {ExBSO,$0}
        send.ugm (8|M0) r232 r8 null:0 a0.2 0x22804500 {ExBSO,$1}
        send.ugm (8|M0) r240 r9 null:0 a0.2 0x22804500 {ExBSO,$2}
        send.ugm (8|M0) r3 r11 null:0 a0.3 0x22100B00 {ExBSO,$3}
        send.ugm (8|M0) r4 r12 null:0 a0.3 0x22100B00 {ExBSO,$4}
        send.ugm (8|M0) r15 r13 null:0 a0.3 0x22100B00 {ExBSO,$5}
// Each 32-channel slab holds eight tokens. In each SIMD8 block read,
// lane l receives pair words l and 8+l of each token. Channel / 2
// indexes the word and channel & 1 selects its FP16 half.
(W)     mov (1|M0) r248.0<1>:d r2.6<0;1,0>:d {I@1}
(W)     add (1|M0) r249.0<1>:d r248.0<0;1,0>:d 256:w {I@1}
(W)     send.ugm (1|M0) r112 r248 null:0 a0.0 0x2280F500 {ExBSO,A@2,$6}
(W)     send.ugm (1|M0) r120 r249 null:0 a0.0 0x2280F500 {ExBSO,A@1,$7}
(W)     send.ugm (1|M0) r128 r248 null:0 a0.1 0x2280F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r136 r249 null:0 a0.1 0x2280F500 {ExBSO,$9}
// Redirect missing token tiles to the first tile. Only live tokens store.
(W)     add (1|M0) r2.7<1>:ud r2.1<0;1,0>:ud 8:ud
(W)     add (1|M0) r250.0<1>:d r248.0<0;1,0>:d r2.5<0;1,0>:d
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r2.7<0;1,0>:ud r5.2<0;1,0>:ud {I@2}
(W&f0.0) mov (1|M0) r250.0<1>:d r2.6<0;1,0>:d
(W)     add (1|M0) r251.0<1>:d r250.0<0;1,0>:d 256:w {I@1}
(W)     send.ugm (1|M0) r144 r250 null:0 a0.0 0x2280F500 {ExBSO,A@2,$10}
(W)     send.ugm (1|M0) r152 r251 null:0 a0.0 0x2280F500 {ExBSO,A@1,$11}
(W)     send.ugm (1|M0) r160 r250 null:0 a0.1 0x2280F500 {ExBSO,$12}
(W)     send.ugm (1|M0) r168 r251 null:0 a0.1 0x2280F500 {ExBSO,$13}
(W)     add (1|M0) r2.7<1>:ud r2.1<0;1,0>:ud 16:ud
(W)     add (1|M0) r252.0<1>:d r250.0<0;1,0>:d r2.5<0;1,0>:d
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r2.7<0;1,0>:ud r5.2<0;1,0>:ud {I@2}
(W&f0.0) mov (1|M0) r252.0<1>:d r2.6<0;1,0>:d
(W)     add (1|M0) r253.0<1>:d r252.0<0;1,0>:d 256:w {I@1}
(W)     add (1|M0) r2.7<1>:ud r2.1<0;1,0>:ud 24:ud
(W)     add (1|M0) r254.0<1>:d r252.0<0;1,0>:d r2.5<0;1,0>:d
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r2.7<0;1,0>:ud r5.2<0;1,0>:ud {I@2}
(W&f0.0) mov (1|M0) r254.0<1>:d r2.6<0;1,0>:d
(W)     add (1|M0) r255.0<1>:d r254.0<0;1,0>:d 256:w {I@1}
        sync.allrd null
        add (8|M0) r7.0<1>:d r7.0<1;1,0>:d 256:w
        add (8|M0) r11.0<1>:d r11.0<1;1,0>:d 16:w
        add (8|M0) r8.0<1>:d r8.0<1;1,0>:d 256:w
        add (8|M0) r12.0<1>:d r12.0<1;1,0>:d 16:w
        add (8|M0) r9.0<1>:d r9.0<1;1,0>:d 256:w
        add (8|M0) r13.0<1>:d r13.0<1;1,0>:d 16:w
(W)     add (1|M0) r2.4<1>:d r2.4<0;1,0>:d 8:w
(W)     add (1|M0) r2.6<1>:d r2.6<0;1,0>:d 4096:w
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r2.4<0;1,0>:ud r2.3<0;1,0>:ud {I@2}
// Widen the two signed bytes in each pair. Flipping bit 7 and adding
// the half exponent makes 1152 + q exactly, including q = -128.
        sync.allwr ($0,$3)
        mov (8|M0) r14.0<1>:uw r3.0<2;1,0>:uw
        mov (8|M0) r3.0<1>:f r14.0<1;1,0>:hf {I@1}
        xor (8|M0) r176.0<2>:uw r224.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r177.0<2>:uw r224.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r178.0<2>:uw r225.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r179.0<2>:uw r225.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r180.0<2>:uw r226.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r181.0<2>:uw r226.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r182.0<2>:uw r227.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r183.0<2>:uw r227.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r184.0<2>:uw r228.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r185.0<2>:uw r228.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r186.0<2>:uw r229.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r187.0<2>:uw r229.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r188.0<2>:uw r230.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r189.0<2>:uw r230.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r190.0<2>:uw r231.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r191.0<2>:uw r231.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r176.1<2>:uw r224.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r177.1<2>:uw r224.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r178.1<2>:uw r225.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r179.1<2>:uw r225.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r180.1<2>:uw r226.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r181.1<2>:uw r226.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r182.1<2>:uw r227.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r183.1<2>:uw r227.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r184.1<2>:uw r228.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r185.1<2>:uw r228.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r186.1<2>:uw r229.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r187.1<2>:uw r229.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r188.1<2>:uw r230.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r189.1<2>:uw r230.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r190.1<2>:uw r231.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r191.1<2>:uw r231.3<4;1,0>:ub 0x6480:uw
        sync.nop null {A@1}
        add (8|M0) r176.0<1>:hf r176.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r176.8<1>:hf r176.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r177.0<1>:hf r177.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r177.8<1>:hf r177.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r178.0<1>:hf r178.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r178.8<1>:hf r178.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r179.0<1>:hf r179.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r179.8<1>:hf r179.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r180.0<1>:hf r180.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r180.8<1>:hf r180.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r181.0<1>:hf r181.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r181.8<1>:hf r181.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r182.0<1>:hf r182.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r182.8<1>:hf r182.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r183.0<1>:hf r183.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r183.8<1>:hf r183.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r184.0<1>:hf r184.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r184.8<1>:hf r184.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r185.0<1>:hf r185.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r185.8<1>:hf r185.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r186.0<1>:hf r186.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r186.8<1>:hf r186.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r187.0<1>:hf r187.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r187.8<1>:hf r187.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r188.0<1>:hf r188.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r188.8<1>:hf r188.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r189.0<1>:hf r189.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r189.8<1>:hf r189.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r190.0<1>:hf r190.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r190.8<1>:hf r190.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r191.0<1>:hf r191.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r191.8<1>:hf r191.8<1;1,0>:hf -1152.0:hf
        sync.allwr ($1,$4)
        mov (8|M0) r14.0<1>:uw r4.0<2;1,0>:uw
        mov (8|M0) r4.0<1>:f r14.0<1;1,0>:hf {I@1}
        xor (8|M0) r192.0<2>:uw r232.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r193.0<2>:uw r232.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r194.0<2>:uw r233.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r195.0<2>:uw r233.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r196.0<2>:uw r234.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r197.0<2>:uw r234.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r198.0<2>:uw r235.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r199.0<2>:uw r235.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r200.0<2>:uw r236.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r201.0<2>:uw r236.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r202.0<2>:uw r237.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r203.0<2>:uw r237.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r204.0<2>:uw r238.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r205.0<2>:uw r238.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r206.0<2>:uw r239.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r207.0<2>:uw r239.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r192.1<2>:uw r232.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r193.1<2>:uw r232.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r194.1<2>:uw r233.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r195.1<2>:uw r233.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r196.1<2>:uw r234.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r197.1<2>:uw r234.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r198.1<2>:uw r235.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r199.1<2>:uw r235.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r200.1<2>:uw r236.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r201.1<2>:uw r236.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r202.1<2>:uw r237.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r203.1<2>:uw r237.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r204.1<2>:uw r238.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r205.1<2>:uw r238.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r206.1<2>:uw r239.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r207.1<2>:uw r239.3<4;1,0>:ub 0x6480:uw
        sync.nop null {A@1}
        add (8|M0) r192.0<1>:hf r192.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r192.8<1>:hf r192.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r193.0<1>:hf r193.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r193.8<1>:hf r193.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r194.0<1>:hf r194.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r194.8<1>:hf r194.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r195.0<1>:hf r195.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r195.8<1>:hf r195.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r196.0<1>:hf r196.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r196.8<1>:hf r196.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r197.0<1>:hf r197.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r197.8<1>:hf r197.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r198.0<1>:hf r198.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r198.8<1>:hf r198.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r199.0<1>:hf r199.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r199.8<1>:hf r199.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r200.0<1>:hf r200.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r200.8<1>:hf r200.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r201.0<1>:hf r201.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r201.8<1>:hf r201.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r202.0<1>:hf r202.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r202.8<1>:hf r202.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r203.0<1>:hf r203.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r203.8<1>:hf r203.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r204.0<1>:hf r204.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r204.8<1>:hf r204.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r205.0<1>:hf r205.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r205.8<1>:hf r205.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r206.0<1>:hf r206.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r206.8<1>:hf r206.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r207.0<1>:hf r207.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r207.8<1>:hf r207.8<1;1,0>:hf -1152.0:hf
        sync.allwr ($2,$5)
        mov (8|M0) r14.0<1>:uw r15.0<2;1,0>:uw
        mov (8|M0) r15.0<1>:f r14.0<1;1,0>:hf {I@1}
        xor (8|M0) r208.0<2>:uw r240.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r209.0<2>:uw r240.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r210.0<2>:uw r241.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r211.0<2>:uw r241.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r212.0<2>:uw r242.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r213.0<2>:uw r242.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r214.0<2>:uw r243.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r215.0<2>:uw r243.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r216.0<2>:uw r244.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r217.0<2>:uw r244.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r218.0<2>:uw r245.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r219.0<2>:uw r245.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r220.0<2>:uw r246.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r221.0<2>:uw r246.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r222.0<2>:uw r247.0<4;1,0>:ub 0x6480:uw
        xor (8|M0) r223.0<2>:uw r247.2<4;1,0>:ub 0x6480:uw
        xor (8|M0) r208.1<2>:uw r240.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r209.1<2>:uw r240.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r210.1<2>:uw r241.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r211.1<2>:uw r241.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r212.1<2>:uw r242.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r213.1<2>:uw r242.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r214.1<2>:uw r243.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r215.1<2>:uw r243.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r216.1<2>:uw r244.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r217.1<2>:uw r244.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r218.1<2>:uw r245.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r219.1<2>:uw r245.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r220.1<2>:uw r246.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r221.1<2>:uw r246.3<4;1,0>:ub 0x6480:uw
        xor (8|M0) r222.1<2>:uw r247.1<4;1,0>:ub 0x6480:uw
        xor (8|M0) r223.1<2>:uw r247.3<4;1,0>:ub 0x6480:uw
        sync.nop null {A@1}
        add (8|M0) r208.0<1>:hf r208.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r208.8<1>:hf r208.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r209.0<1>:hf r209.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r209.8<1>:hf r209.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r210.0<1>:hf r210.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r210.8<1>:hf r210.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r211.0<1>:hf r211.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r211.8<1>:hf r211.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r212.0<1>:hf r212.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r212.8<1>:hf r212.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r213.0<1>:hf r213.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r213.8<1>:hf r213.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r214.0<1>:hf r214.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r214.8<1>:hf r214.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r215.0<1>:hf r215.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r215.8<1>:hf r215.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r216.0<1>:hf r216.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r216.8<1>:hf r216.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r217.0<1>:hf r217.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r217.8<1>:hf r217.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r218.0<1>:hf r218.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r218.8<1>:hf r218.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r219.0<1>:hf r219.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r219.8<1>:hf r219.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r220.0<1>:hf r220.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r220.8<1>:hf r220.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r221.0<1>:hf r221.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r221.8<1>:hf r221.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r222.0<1>:hf r222.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r222.8<1>:hf r222.8<1;1,0>:hf -1152.0:hf
        add (8|M0) r223.0<1>:hf r223.0<1;1,0>:hf -1152.0:hf
        add (8|M0) r223.8<1>:hf r223.8<1;1,0>:hf -1152.0:hf
// Separate the odd and even registers for each DPAS K16 operand.
// Compute value low, value high, error low, error high in that order.
// The F-pipe wait protects the last MAD before reusing a product.
        sync.nop null {A@1}
        sync.allwr ($6,$7)
        mov (8|M0) r14.0<1>:ud r113.0<1;1,0>:ud
        mov (8|M0) r113.0<1>:ud r114.0<1;1,0>:ud
        mov (8|M0) r114.0<1>:ud r116.0<1;1,0>:ud
        mov (8|M0) r116.0<1>:ud r120.0<1;1,0>:ud
        mov (8|M0) r120.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r115.0<1;1,0>:ud
        mov (8|M0) r115.0<1>:ud r118.0<1;1,0>:ud
        mov (8|M0) r118.0<1>:ud r124.0<1;1,0>:ud
        mov (8|M0) r124.0<1>:ud r121.0<1;1,0>:ud
        mov (8|M0) r121.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r117.0<1;1,0>:ud
        mov (8|M0) r117.0<1>:ud r122.0<1;1,0>:ud
        mov (8|M0) r122.0<1>:ud r14.0<1;1,0>:ud {I@2}
        mov (8|M0) r14.0<1>:ud r119.0<1;1,0>:ud
        mov (8|M0) r119.0<1>:ud r126.0<1;1,0>:ud
        mov (8|M0) r126.0<1>:ud r125.0<1;1,0>:ud
        mov (8|M0) r125.0<1>:ud r123.0<1;1,0>:ud
        mov (8|M0) r123.0<1>:ud r14.0<1;1,0>:ud {I@4}
        sync.allwr ($8,$9)
        mov (8|M0) r14.0<1>:ud r129.0<1;1,0>:ud
        mov (8|M0) r129.0<1>:ud r130.0<1;1,0>:ud
        mov (8|M0) r130.0<1>:ud r132.0<1;1,0>:ud
        mov (8|M0) r132.0<1>:ud r136.0<1;1,0>:ud
        mov (8|M0) r136.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r131.0<1;1,0>:ud
        mov (8|M0) r131.0<1>:ud r134.0<1;1,0>:ud
        mov (8|M0) r134.0<1>:ud r140.0<1;1,0>:ud
        mov (8|M0) r140.0<1>:ud r137.0<1;1,0>:ud
        mov (8|M0) r137.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r133.0<1;1,0>:ud
        mov (8|M0) r133.0<1>:ud r138.0<1;1,0>:ud
        mov (8|M0) r138.0<1>:ud r14.0<1;1,0>:ud {I@2}
        mov (8|M0) r14.0<1>:ud r135.0<1;1,0>:ud
        mov (8|M0) r135.0<1>:ud r142.0<1;1,0>:ud
        mov (8|M0) r142.0<1>:ud r141.0<1;1,0>:ud
        mov (8|M0) r141.0<1>:ud r139.0<1;1,0>:ud
        mov (8|M0) r139.0<1>:ud r14.0<1;1,0>:ud {I@4}
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r224:f null:f r176:hf r112.0:hf {$0}
        dpas.8x8 (8|M0) r224:f r224:f r184:hf r120.0:hf {$0}
        dpas.8x8 (8|M0) r224:f r224:f r176:hf r128.0:hf {$0}
        dpas.8x8 (8|M0) r224:f r224:f r184:hf r136.0:hf {$0}
        dpas.8x8 (8|M0) r232:f null:f r192:hf r112.0:hf {$1}
        dpas.8x8 (8|M0) r232:f r232:f r200:hf r120.0:hf {$1}
        dpas.8x8 (8|M0) r232:f r232:f r192:hf r128.0:hf {$1}
        dpas.8x8 (8|M0) r232:f r232:f r200:hf r136.0:hf {$1}
        dpas.8x8 (8|M0) r240:f null:f r208:hf r112.0:hf {$2}
        dpas.8x8 (8|M0) r240:f r240:f r216:hf r120.0:hf {$2}
        dpas.8x8 (8|M0) r240:f r240:f r208:hf r128.0:hf {$2}
        dpas.8x8 (8|M0) r240:f r240:f r216:hf r136.0:hf {$2}
        sync.nop null {$0.dst}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r3.0<1;0>:f r224.0<1>:f {A@1}
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r3.0<1;0>:f r225.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r3.0<1;0>:f r226.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r3.0<1;0>:f r227.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r3.0<1;0>:f r228.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r3.0<1;0>:f r229.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r3.0<1;0>:f r230.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r3.0<1;0>:f r231.0<1>:f
        sync.nop null {$1.dst}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r4.0<1;0>:f r232.0<1>:f {A@1}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r4.0<1;0>:f r233.0<1>:f
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r4.0<1;0>:f r234.0<1>:f
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r4.0<1;0>:f r235.0<1>:f
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r4.0<1;0>:f r236.0<1>:f
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r4.0<1;0>:f r237.0<1>:f
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r4.0<1;0>:f r238.0<1>:f
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r4.0<1;0>:f r239.0<1>:f
        sync.nop null {$2.dst}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r15.0<1;0>:f r240.0<1>:f {A@1}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r15.0<1;0>:f r241.0<1>:f
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r15.0<1;0>:f r242.0<1>:f
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r15.0<1;0>:f r243.0<1>:f
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r15.0<1;0>:f r244.0<1>:f
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r15.0<1;0>:f r245.0<1>:f
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r15.0<1;0>:f r246.0<1>:f
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r15.0<1;0>:f r247.0<1>:f
// Refill the first bank for tokens 16..23 while processing tokens 8..15.
(W)     send.ugm (1|M0) r112 r252 null:0 a0.0 0x2280F500 {ExBSO,A@2,$6}
(W)     send.ugm (1|M0) r120 r253 null:0 a0.0 0x2280F500 {ExBSO,A@1,$7}
(W)     send.ugm (1|M0) r128 r252 null:0 a0.1 0x2280F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r136 r253 null:0 a0.1 0x2280F500 {ExBSO,$9}
        sync.allwr ($10,$11)
        mov (8|M0) r14.0<1>:ud r145.0<1;1,0>:ud
        mov (8|M0) r145.0<1>:ud r146.0<1;1,0>:ud
        mov (8|M0) r146.0<1>:ud r148.0<1;1,0>:ud
        mov (8|M0) r148.0<1>:ud r152.0<1;1,0>:ud
        mov (8|M0) r152.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r147.0<1;1,0>:ud
        mov (8|M0) r147.0<1>:ud r150.0<1;1,0>:ud
        mov (8|M0) r150.0<1>:ud r156.0<1;1,0>:ud
        mov (8|M0) r156.0<1>:ud r153.0<1;1,0>:ud
        mov (8|M0) r153.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r149.0<1;1,0>:ud
        mov (8|M0) r149.0<1>:ud r154.0<1;1,0>:ud
        mov (8|M0) r154.0<1>:ud r14.0<1;1,0>:ud {I@2}
        mov (8|M0) r14.0<1>:ud r151.0<1;1,0>:ud
        mov (8|M0) r151.0<1>:ud r158.0<1;1,0>:ud
        mov (8|M0) r158.0<1>:ud r157.0<1;1,0>:ud
        mov (8|M0) r157.0<1>:ud r155.0<1;1,0>:ud
        mov (8|M0) r155.0<1>:ud r14.0<1;1,0>:ud {I@4}
        sync.allwr ($12,$13)
        mov (8|M0) r14.0<1>:ud r161.0<1;1,0>:ud
        mov (8|M0) r161.0<1>:ud r162.0<1;1,0>:ud
        mov (8|M0) r162.0<1>:ud r164.0<1;1,0>:ud
        mov (8|M0) r164.0<1>:ud r168.0<1;1,0>:ud
        mov (8|M0) r168.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r163.0<1;1,0>:ud
        mov (8|M0) r163.0<1>:ud r166.0<1;1,0>:ud
        mov (8|M0) r166.0<1>:ud r172.0<1;1,0>:ud
        mov (8|M0) r172.0<1>:ud r169.0<1;1,0>:ud
        mov (8|M0) r169.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r165.0<1;1,0>:ud
        mov (8|M0) r165.0<1>:ud r170.0<1;1,0>:ud
        mov (8|M0) r170.0<1>:ud r14.0<1;1,0>:ud {I@2}
        mov (8|M0) r14.0<1>:ud r167.0<1;1,0>:ud
        mov (8|M0) r167.0<1>:ud r174.0<1;1,0>:ud
        mov (8|M0) r174.0<1>:ud r173.0<1;1,0>:ud
        mov (8|M0) r173.0<1>:ud r171.0<1;1,0>:ud
        mov (8|M0) r171.0<1>:ud r14.0<1;1,0>:ud {I@4}
        sync.nop null {A@1}
        sync.nop null {F@1}
        dpas.8x8 (8|M0) r224:f null:f r176:hf r144.0:hf {$0}
        dpas.8x8 (8|M0) r224:f r224:f r184:hf r152.0:hf {$0}
        dpas.8x8 (8|M0) r224:f r224:f r176:hf r160.0:hf {$0}
        dpas.8x8 (8|M0) r224:f r224:f r184:hf r168.0:hf {$0}
        sync.nop null {F@1}
        dpas.8x8 (8|M0) r232:f null:f r192:hf r144.0:hf {$1}
        dpas.8x8 (8|M0) r232:f r232:f r200:hf r152.0:hf {$1}
        dpas.8x8 (8|M0) r232:f r232:f r192:hf r160.0:hf {$1}
        dpas.8x8 (8|M0) r232:f r232:f r200:hf r168.0:hf {$1}
        sync.nop null {F@1}
        dpas.8x8 (8|M0) r240:f null:f r208:hf r144.0:hf {$2}
        dpas.8x8 (8|M0) r240:f r240:f r216:hf r152.0:hf {$2}
        dpas.8x8 (8|M0) r240:f r240:f r208:hf r160.0:hf {$2}
        dpas.8x8 (8|M0) r240:f r240:f r216:hf r168.0:hf {$2}
        sync.nop null {$0.dst}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r3.0<1;0>:f r224.0<1>:f {A@1}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r3.0<1;0>:f r225.0<1>:f
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r3.0<1;0>:f r226.0<1>:f
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r3.0<1;0>:f r227.0<1>:f
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r3.0<1;0>:f r228.0<1>:f
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r3.0<1;0>:f r229.0<1>:f
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r3.0<1;0>:f r230.0<1>:f
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r3.0<1;0>:f r231.0<1>:f
        sync.nop null {$1.dst}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r4.0<1;0>:f r232.0<1>:f {A@1}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r4.0<1;0>:f r233.0<1>:f
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r4.0<1;0>:f r234.0<1>:f
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r4.0<1;0>:f r235.0<1>:f
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r4.0<1;0>:f r236.0<1>:f
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r4.0<1;0>:f r237.0<1>:f
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r4.0<1;0>:f r238.0<1>:f
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r4.0<1;0>:f r239.0<1>:f
        sync.nop null {$2.dst}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r15.0<1;0>:f r240.0<1>:f {A@1}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r15.0<1;0>:f r241.0<1>:f
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r15.0<1;0>:f r242.0<1>:f
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r15.0<1;0>:f r243.0<1>:f
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r15.0<1;0>:f r244.0<1>:f
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r15.0<1;0>:f r245.0<1>:f
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r15.0<1;0>:f r246.0<1>:f
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r15.0<1;0>:f r247.0<1>:f
// Refill the second bank for tokens 24..31.
(W)     send.ugm (1|M0) r144 r254 null:0 a0.0 0x2280F500 {ExBSO,A@2,$10}
(W)     send.ugm (1|M0) r152 r255 null:0 a0.0 0x2280F500 {ExBSO,A@1,$11}
(W)     send.ugm (1|M0) r160 r254 null:0 a0.1 0x2280F500 {ExBSO,$12}
(W)     send.ugm (1|M0) r168 r255 null:0 a0.1 0x2280F500 {ExBSO,$13}
        sync.allwr ($6,$7)
        mov (8|M0) r14.0<1>:ud r113.0<1;1,0>:ud
        mov (8|M0) r113.0<1>:ud r114.0<1;1,0>:ud
        mov (8|M0) r114.0<1>:ud r116.0<1;1,0>:ud
        mov (8|M0) r116.0<1>:ud r120.0<1;1,0>:ud
        mov (8|M0) r120.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r115.0<1;1,0>:ud
        mov (8|M0) r115.0<1>:ud r118.0<1;1,0>:ud
        mov (8|M0) r118.0<1>:ud r124.0<1;1,0>:ud
        mov (8|M0) r124.0<1>:ud r121.0<1;1,0>:ud
        mov (8|M0) r121.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r117.0<1;1,0>:ud
        mov (8|M0) r117.0<1>:ud r122.0<1;1,0>:ud
        mov (8|M0) r122.0<1>:ud r14.0<1;1,0>:ud {I@2}
        mov (8|M0) r14.0<1>:ud r119.0<1;1,0>:ud
        mov (8|M0) r119.0<1>:ud r126.0<1;1,0>:ud
        mov (8|M0) r126.0<1>:ud r125.0<1;1,0>:ud
        mov (8|M0) r125.0<1>:ud r123.0<1;1,0>:ud
        mov (8|M0) r123.0<1>:ud r14.0<1;1,0>:ud {I@4}
        sync.allwr ($8,$9)
        mov (8|M0) r14.0<1>:ud r129.0<1;1,0>:ud
        mov (8|M0) r129.0<1>:ud r130.0<1;1,0>:ud
        mov (8|M0) r130.0<1>:ud r132.0<1;1,0>:ud
        mov (8|M0) r132.0<1>:ud r136.0<1;1,0>:ud
        mov (8|M0) r136.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r131.0<1;1,0>:ud
        mov (8|M0) r131.0<1>:ud r134.0<1;1,0>:ud
        mov (8|M0) r134.0<1>:ud r140.0<1;1,0>:ud
        mov (8|M0) r140.0<1>:ud r137.0<1;1,0>:ud
        mov (8|M0) r137.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r133.0<1;1,0>:ud
        mov (8|M0) r133.0<1>:ud r138.0<1;1,0>:ud
        mov (8|M0) r138.0<1>:ud r14.0<1;1,0>:ud {I@2}
        mov (8|M0) r14.0<1>:ud r135.0<1;1,0>:ud
        mov (8|M0) r135.0<1>:ud r142.0<1;1,0>:ud
        mov (8|M0) r142.0<1>:ud r141.0<1;1,0>:ud
        mov (8|M0) r141.0<1>:ud r139.0<1;1,0>:ud
        mov (8|M0) r139.0<1>:ud r14.0<1;1,0>:ud {I@4}
        sync.nop null {A@1}
        sync.nop null {F@1}
        dpas.8x8 (8|M0) r224:f null:f r176:hf r112.0:hf {$0}
        dpas.8x8 (8|M0) r224:f r224:f r184:hf r120.0:hf {$0}
        dpas.8x8 (8|M0) r224:f r224:f r176:hf r128.0:hf {$0}
        dpas.8x8 (8|M0) r224:f r224:f r184:hf r136.0:hf {$0}
        sync.nop null {F@1}
        dpas.8x8 (8|M0) r232:f null:f r192:hf r112.0:hf {$1}
        dpas.8x8 (8|M0) r232:f r232:f r200:hf r120.0:hf {$1}
        dpas.8x8 (8|M0) r232:f r232:f r192:hf r128.0:hf {$1}
        dpas.8x8 (8|M0) r232:f r232:f r200:hf r136.0:hf {$1}
        sync.nop null {F@1}
        dpas.8x8 (8|M0) r240:f null:f r208:hf r112.0:hf {$2}
        dpas.8x8 (8|M0) r240:f r240:f r216:hf r120.0:hf {$2}
        dpas.8x8 (8|M0) r240:f r240:f r208:hf r128.0:hf {$2}
        dpas.8x8 (8|M0) r240:f r240:f r216:hf r136.0:hf {$2}
        sync.nop null {$0.dst}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r3.0<1;0>:f r224.0<1>:f {A@1}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r3.0<1;0>:f r225.0<1>:f
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r3.0<1;0>:f r226.0<1>:f
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r3.0<1;0>:f r227.0<1>:f
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r3.0<1;0>:f r228.0<1>:f
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r3.0<1;0>:f r229.0<1>:f
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r3.0<1;0>:f r230.0<1>:f
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r3.0<1;0>:f r231.0<1>:f
        sync.nop null {$1.dst}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r4.0<1;0>:f r232.0<1>:f {A@1}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r4.0<1;0>:f r233.0<1>:f
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r4.0<1;0>:f r234.0<1>:f
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r4.0<1;0>:f r235.0<1>:f
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r4.0<1;0>:f r236.0<1>:f
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r4.0<1;0>:f r237.0<1>:f
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r4.0<1;0>:f r238.0<1>:f
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r4.0<1;0>:f r239.0<1>:f
        sync.nop null {$2.dst}
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r15.0<1;0>:f r240.0<1>:f {A@1}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r15.0<1;0>:f r241.0<1>:f
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r15.0<1;0>:f r242.0<1>:f
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r15.0<1;0>:f r243.0<1>:f
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r15.0<1;0>:f r244.0<1>:f
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r15.0<1;0>:f r245.0<1>:f
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r15.0<1;0>:f r246.0<1>:f
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r15.0<1;0>:f r247.0<1>:f
        sync.allwr ($10,$11)
        mov (8|M0) r14.0<1>:ud r145.0<1;1,0>:ud
        mov (8|M0) r145.0<1>:ud r146.0<1;1,0>:ud
        mov (8|M0) r146.0<1>:ud r148.0<1;1,0>:ud
        mov (8|M0) r148.0<1>:ud r152.0<1;1,0>:ud
        mov (8|M0) r152.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r147.0<1;1,0>:ud
        mov (8|M0) r147.0<1>:ud r150.0<1;1,0>:ud
        mov (8|M0) r150.0<1>:ud r156.0<1;1,0>:ud
        mov (8|M0) r156.0<1>:ud r153.0<1;1,0>:ud
        mov (8|M0) r153.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r149.0<1;1,0>:ud
        mov (8|M0) r149.0<1>:ud r154.0<1;1,0>:ud
        mov (8|M0) r154.0<1>:ud r14.0<1;1,0>:ud {I@2}
        mov (8|M0) r14.0<1>:ud r151.0<1;1,0>:ud
        mov (8|M0) r151.0<1>:ud r158.0<1;1,0>:ud
        mov (8|M0) r158.0<1>:ud r157.0<1;1,0>:ud
        mov (8|M0) r157.0<1>:ud r155.0<1;1,0>:ud
        mov (8|M0) r155.0<1>:ud r14.0<1;1,0>:ud {I@4}
        sync.allwr ($12,$13)
        mov (8|M0) r14.0<1>:ud r161.0<1;1,0>:ud
        mov (8|M0) r161.0<1>:ud r162.0<1;1,0>:ud
        mov (8|M0) r162.0<1>:ud r164.0<1;1,0>:ud
        mov (8|M0) r164.0<1>:ud r168.0<1;1,0>:ud
        mov (8|M0) r168.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r163.0<1;1,0>:ud
        mov (8|M0) r163.0<1>:ud r166.0<1;1,0>:ud
        mov (8|M0) r166.0<1>:ud r172.0<1;1,0>:ud
        mov (8|M0) r172.0<1>:ud r169.0<1;1,0>:ud
        mov (8|M0) r169.0<1>:ud r14.0<1;1,0>:ud {I@4}
        mov (8|M0) r14.0<1>:ud r165.0<1;1,0>:ud
        mov (8|M0) r165.0<1>:ud r170.0<1;1,0>:ud
        mov (8|M0) r170.0<1>:ud r14.0<1;1,0>:ud {I@2}
        mov (8|M0) r14.0<1>:ud r167.0<1;1,0>:ud
        mov (8|M0) r167.0<1>:ud r174.0<1;1,0>:ud
        mov (8|M0) r174.0<1>:ud r173.0<1;1,0>:ud
        mov (8|M0) r173.0<1>:ud r171.0<1;1,0>:ud
        mov (8|M0) r171.0<1>:ud r14.0<1;1,0>:ud {I@4}
        sync.nop null {A@1}
        sync.nop null {F@1}
        dpas.8x8 (8|M0) r224:f null:f r176:hf r144.0:hf {$0}
        dpas.8x8 (8|M0) r224:f r224:f r184:hf r152.0:hf {$0}
        dpas.8x8 (8|M0) r224:f r224:f r176:hf r160.0:hf {$0}
        dpas.8x8 (8|M0) r224:f r224:f r184:hf r168.0:hf {$0}
        sync.nop null {F@1}
        dpas.8x8 (8|M0) r232:f null:f r192:hf r144.0:hf {$1}
        dpas.8x8 (8|M0) r232:f r232:f r200:hf r152.0:hf {$1}
        dpas.8x8 (8|M0) r232:f r232:f r192:hf r160.0:hf {$1}
        dpas.8x8 (8|M0) r232:f r232:f r200:hf r168.0:hf {$1}
        sync.nop null {F@1}
        dpas.8x8 (8|M0) r240:f null:f r208:hf r144.0:hf {$2}
        dpas.8x8 (8|M0) r240:f r240:f r216:hf r152.0:hf {$2}
        dpas.8x8 (8|M0) r240:f r240:f r208:hf r160.0:hf {$2}
        dpas.8x8 (8|M0) r240:f r240:f r216:hf r168.0:hf {$2}
        sync.nop null {$0.dst}
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r3.0<1;0>:f r224.0<1>:f {A@1}
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r3.0<1;0>:f r225.0<1>:f
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r3.0<1;0>:f r226.0<1>:f
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r3.0<1;0>:f r227.0<1>:f
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r3.0<1;0>:f r228.0<1>:f
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r3.0<1;0>:f r229.0<1>:f
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r3.0<1;0>:f r230.0<1>:f
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r3.0<1;0>:f r231.0<1>:f
        sync.nop null {$1.dst}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r4.0<1;0>:f r232.0<1>:f {A@1}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r4.0<1;0>:f r233.0<1>:f
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r4.0<1;0>:f r234.0<1>:f
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r4.0<1;0>:f r235.0<1>:f
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r4.0<1;0>:f r236.0<1>:f
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r4.0<1;0>:f r237.0<1>:f
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r4.0<1;0>:f r238.0<1>:f
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r4.0<1;0>:f r239.0<1>:f
        sync.nop null {$2.dst}
        mad (8|M0) r104.0<1>:f r104.0<1;0>:f r15.0<1;0>:f r240.0<1>:f {A@1}
        mad (8|M0) r105.0<1>:f r105.0<1;0>:f r15.0<1;0>:f r241.0<1>:f
        mad (8|M0) r106.0<1>:f r106.0<1;0>:f r15.0<1;0>:f r242.0<1>:f
        mad (8|M0) r107.0<1>:f r107.0<1;0>:f r15.0<1;0>:f r243.0<1>:f
        mad (8|M0) r108.0<1>:f r108.0<1;0>:f r15.0<1;0>:f r244.0<1>:f
        mad (8|M0) r109.0<1>:f r109.0<1;0>:f r15.0<1;0>:f r245.0<1>:f
        mad (8|M0) r110.0<1>:f r110.0<1;0>:f r15.0<1;0>:f r246.0<1>:f
        mad (8|M0) r111.0<1>:f r111.0<1;0>:f r15.0<1;0>:f r247.0<1>:f
        sync.nop null {A@1}
(W&f0.0) jmpi Lblock
// Each SIMD8 lane owns one row. A tile has eight consecutive token
// vectors per partition, 32 bytes apart for contiguous SLM banks.
(W)     shl (1|M0) r128.0<1>:d r2.2<0;1,0>:d 8:w
(W)     add (1|M0) r128.0<1>:d r128.0<0;1,0>:d 0x10000000:d {I@1}
(W)     add (1|M0) r129.0<1>:d r128.0<0;1,0>:d 2048:w {I@1}
(W)     add (1|M0) r130.0<1>:d r128.0<0;1,0>:d 4096:w
(W)     add (1|M0) r131.0<1>:d r128.0<0;1,0>:d 6144:w
(W)     add (1|M0) r132.0<1>:d r128.0<0;1,0>:d 8192:w
(W)     add (1|M0) r133.0<1>:d r128.0<0;1,0>:d 10240:w
(W)     add (1|M0) r134.0<1>:d r128.0<0;1,0>:d 12288:w
(W)     add (1|M0) r135.0<1>:d r128.0<0;1,0>:d 14336:w
(W)     add (1|M0) r136.0<1>:d r128.0<0;1,0>:d 16384:w
(W)     add (1|M0) r137.0<1>:d r128.0<0;1,0>:d 18432:w
(W)     add (1|M0) r138.0<1>:d r128.0<0;1,0>:d 20480:w
(W)     add (1|M0) r139.0<1>:d r128.0<0;1,0>:d 22528:w
        sync.nop null {A@1}
(W)     send.slm (1|M0) null r128 r16:8 0x0 0x0200E704 {$0}
(W)     send.slm (1|M0) null r129 r24:8 0x0 0x0200E704 {$1}
(W)     send.slm (1|M0) null r130 r32:8 0x0 0x0200E704 {$2}
(W)     send.slm (1|M0) null r131 r40:8 0x0 0x0200E704 {$3}
(W)     send.slm (1|M0) null r132 r48:8 0x0 0x0200E704 {$4}
(W)     send.slm (1|M0) null r133 r56:8 0x0 0x0200E704 {$5}
(W)     send.slm (1|M0) null r134 r64:8 0x0 0x0200E704 {$6}
(W)     send.slm (1|M0) null r135 r72:8 0x0 0x0200E704 {$7}
(W)     send.slm (1|M0) null r136 r80:8 0x0 0x0200E704 {$8}
(W)     send.slm (1|M0) null r137 r88:8 0x0 0x0200E704 {$9}
(W)     send.slm (1|M0) null r138 r96:8 0x0 0x0200E704 {$10}
(W)     send.slm (1|M0) null r139 r104:8 0x0 0x0200E704 {$11}
(W)     sync.allrd null
(W)     sync.allwr null
(W)     send.slm (1|M0)          r7       r0     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r14.2<1>:f    0.0:f
(W)     mov (2|M0)               r14.10<1>:ub  r0.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r7.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     sync.allrd null
// Subgroup s now handles token s of each tile. Read its eight rows
// per partition as one block, then sum partitions strictly in K order.
(W)     shl (1|M0) r16.0<1>:d r2.2<0;1,0>:d 5:w
(W)     add (1|M0) r16.0<1>:d r16.0<0;1,0>:d 0x10000000:d {I@1}
(W)     add (1|M0) r16.1<1>:d r2.1<0;1,0>:d r2.2<0;1,0>:d
(W)     add (1|M0) r16.3<1>:d r2.0<0;1,0>:d 24:w
(W)     add (1|M0) r16.4<1>:d r2.1<0;1,0>:d 32:w
        mov (8|M0) r17.0<1>:w 0x76543210:v
(W)     mov (1|M0)               r92.2<1>:f    0xB5BFBE8E:f
(W)     mov (1|M0)               r92.1<1>:f    0xBF317200:f
(W)     mov (1|M0) a0.0<1>:ud r6.4<0;1,0>:ud
Ltoken:
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r16.1<0;1,0>:ud r5.2<0;1,0>:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     mov (1|M0) r16.2<1>:d r2.0<0;1,0>:d
(W)     mul (1|M0) r16.5<1>:d r16.1<0;1,0>:d r5.8<0;1,0>:uw
(W)     mul (1|M0) r16.6<1>:d r16.1<0;1,0>:d r5.9<0;1,0>:uw
(W)     shl (1|M0) r16.6<1>:d r16.6<0;1,0>:d 16:w {I@1}
(W)     add (1|M0) r16.5<1>:d r16.5<0;1,0>:d r16.6<0;1,0>:d {I@1}
Lrows:
(W)     add (1|M0) r20.0<1>:d r16.0<0;1,0>:d 0:w
(W)     add (1|M0) r21.0<1>:d r16.0<0;1,0>:d 256:w
(W)     add (1|M0) r22.0<1>:d r16.0<0;1,0>:d 512:w
(W)     add (1|M0) r23.0<1>:d r16.0<0;1,0>:d 768:w
(W)     add (1|M0) r24.0<1>:d r16.0<0;1,0>:d 1024:w
(W)     add (1|M0) r25.0<1>:d r16.0<0;1,0>:d 1280:w
(W)     add (1|M0) r26.0<1>:d r16.0<0;1,0>:d 1536:w
(W)     add (1|M0) r27.0<1>:d r16.0<0;1,0>:d 1792:w
        sync.nop null {A@1}
(W)     send.slm (1|M0) r28 r20 null:0 0x0 0x0210C500 {$0}
(W)     send.slm (1|M0) r29 r21 null:0 0x0 0x0210C500 {$1}
(W)     send.slm (1|M0) r30 r22 null:0 0x0 0x0210C500 {$2}
(W)     send.slm (1|M0) r31 r23 null:0 0x0 0x0210C500 {$3}
(W)     send.slm (1|M0) r32 r24 null:0 0x0 0x0210C500 {$4}
(W)     send.slm (1|M0) r33 r25 null:0 0x0 0x0210C500 {$5}
(W)     send.slm (1|M0) r34 r26 null:0 0x0 0x0210C500 {$6}
(W)     send.slm (1|M0) r35 r27 null:0 0x0 0x0210C500 {$7}
        add (8|M0) r18.0<1>:d r16.2<0;1,0>:d r17.0<1;1,0>:w
        add (8|M0) r19.0<1>:d r16.5<0;1,0>:d r18.0<1;1,0>:d {I@1}
        cmp (8|M0) (lt)f1.0 null<1>:ud r18.0<1;1,0>:ud r5.5<0;1,0>:ud
        shl (8|M0) r19.0<1>:d r19.0<1;1,0>:d 2:w {I@2}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        add (8|M0) r28.0<1>:f r28.0<1;1,0>:f r29.0<1;1,0>:f
        add (8|M0) r28.0<1>:f r28.0<1;1,0>:f r30.0<1;1,0>:f {F@1}
        add (8|M0) r28.0<1>:f r28.0<1;1,0>:f r31.0<1;1,0>:f {F@1}
        add (8|M0) r28.0<1>:f r28.0<1;1,0>:f r32.0<1;1,0>:f {F@1}
        add (8|M0) r28.0<1>:f r28.0<1;1,0>:f r33.0<1;1,0>:f {F@1}
        add (8|M0) r28.0<1>:f r28.0<1;1,0>:f r34.0<1;1,0>:f {F@1}
        add (8|M0) r28.0<1>:f r28.0<1;1,0>:f r35.0<1;1,0>:f {F@1}
        mul (8|M0) r115.0<1>:f r28.0<1;1,0>:f r5.6<0;1,0>:f {F@1}
// Retain the original SiLU range reduction and reciprocal for rows below rank.
(~f1.0) goto (8|M0)                          Lscaled                  Lscaled
        mul (8|M0)               acc0.0<1>:f   r115.0<1;1,0>:f   -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r115.0<1;1,0>:f   105.0:f
        rndz (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f
        cmp (8|M0)    (lt)f1.1   null<1>:f     r115.0<1;1,0>:f   -105.0:f
        mad (8|M0)               acc0.0<1>:f   -r115.0<1;0>:f    r3.0<1;0>:f       r92.1<0>:f       {F@2}
        math.exp (8|M0)          r8.0<1>:f     r3.0<1;1,0>:f                    {$12}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r92.2<0>:f
(W)     mov (1|M0)               r5.0<1>:f     0x4F800000:f
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
(W)     mov (1|M0)               r6.10<1>:hf   0x1:hf
        math.exp (8|M0)          r9.0<1>:f     r7.0<1;1,0>:f                    {@2,$13}
        sync.nop                             null                             {$13.dst}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {$12.dst}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f
(f0.1)  mov (8|M0)               r8.0<1>:f     1.0:f
(~f1.1) sel (8|M0)               r10.0<1>:f    r8.0<1;1,0>:f     inf:f               {F@1}
        and (8|M0)    (eq)f0.1   r36.0<1>:d     r10.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r36.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r4.0<1>:f     r5.0<0;1,0>:f     1.0:f
        cmp (8|M0)    (eq)f0.1   null<1>:d     r36.0<1;1,0>:d     0:w               {F@1}
(f1.0)  mov (8|M0)               r4.0<1>:f     0x2F800000:f
        and (8|M0)    (eq)f1.0   null<1>:d     r10.0<1;1,0>:d    8388607:d               {F@1}
(f0.1)  sel (8|M0)               r7.0<1>:uw    r6.10<0;1,0>:uw   0x0:uw
        mul (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f    r4.0<1;1,0>:f
(f1.0)  sel (8|M0)               r8.0<1>:uw    r6.10<0;1,0>:uw   0x0:uw
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$14}
        or (8|M0)     (ne)f0.1   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r115.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r115.0<1;1,0>:f   r10.0<1;1,0>:f   {I@1}
(~f1.1) sel (8|M0)               r115.0<1>:f   acc0.0<1;1,0>:f   1.0:f
Lscaled:
        join (8|M0)                          Lstored
        cmp (8|M0) (lt)f1.0 null<1>:ud r18.0<1;1,0>:ud r5.4<0;1,0>:ud
(f1.0)  send.ugm (8|M0) null r19 r115:1 a0.0 0x22000504 {ExBSO,A@1,$8}
Lstored:
(W)     sync.allrd null
(W)     add (1|M0) r16.0<1>:d r16.0<0;1,0>:d 2048:w
(W)     add (1|M0) r16.2<1>:d r16.2<0;1,0>:d 8:w
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r16.2<0;1,0>:ud r16.3<0;1,0>:ud {I@1}
(W&f0.0) jmpi Lrows
(W)     add (1|M0) r16.1<1>:d r16.1<0;1,0>:d 8:w
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r16.1<0;1,0>:ud r16.4<0;1,0>:ud {I@1}
(W&f0.0) jmpi Ltoken
Ldone:
(W)     mov (8|M0)               r255.0<1>:f   r0.0<1;1,0>:f
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
