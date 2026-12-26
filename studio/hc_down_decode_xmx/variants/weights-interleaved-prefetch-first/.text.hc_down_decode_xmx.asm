// hc_down_decode_xmx(x, w, words, scales, y, norms, width, n, rank, scale, epsilon): one token on the matrix unit, adding in
// hc_down_prefill_long's order, so that the rows have its bits. Fixed shape: width 2048, rank 256, n 260, scale 0.25.
//
// Grid 33 groups of 8 SIMD8 threads. Group g < 32 has the rank rows 8g..8g+7, one a lane: thread t takes the channels
// 1024t..1024t+1023, which is long's partial sum t of each row, and threads 0 and 1 add the eight in order. Group 32 has the
// gate rows 256..259 (lanes 4-7 repeat them): thread j folds block j of every chunk of 256 channels, as long does, and
// threads 0 and 1 add the eight folds as (g0+g4)+(g2+g6) and so on.
//
// The norms first: thread t squares stream t >> 1, its 128-channel chunks 8 (t & 1) .. + 7, lane l the values 16l..16l+15,
// in hc_down_decode's order; the sixteen partials of a stream meet in shared local memory and are added in order.
//
// Shared local memory: 0..255 norm partials [chunk][stream], 256..511 the threads' sums [thread][lane].
//
// r4 thread, group, -, step, stream mask, stream base   r5 offsets into x   r6, r7 rows of weights and scales   r8 steps
// r12 norm * 32 per stream   r13 norms   r14.1 the step's factor   r16 sum   r96, r97 dpas   r120..151 FP16 weights
// r152..167 Q8 weights   r168..175 activations   r176..183 w, then temporaries   r200..215 x   r240..247 the eight parts
L0:
(W)     mov (8|M0) r31.0<1>:ud 0x0:ud
(W)     and (1|M0) r31.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r31.2<1>:ud r31.2<0;1,0>:ud 0x0:ud {A@1}
(W)     send.dc0 (8|M0) r2 r31 null:0 0x0 0x022843FD {A@1,$0}
(W)     mov (8|M0) r255.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (8|M0) r1.0<1>:uw 0x76543210:v
(W)     mov (1|M0) r4.0<1>:ud r0.8<0;1,0>:ub
(W)     mov (1|M0) r4.1<1>:ud r0.1<0;1,0>:ud
(W)     mov (1|M0) r254.2<1>:ud 0:ud
(W)     mov (2|M0) r254.10<1>:ub r0.11<0;1,0>:ub {A@1}
        sync.nop null {$0.dst}
// a0.0 x, a0.1 w, a0.2 words, a0.3 scales, a0.4 y, a0.5 norms. f1.0: the gate group.
(W)     mov (4|M0) a0.0<1>:ud r2.0<1;1,0>:ud
(W)     mov (2|M0) a0.4<1>:ud r2.4<1;1,0>:ud
(W)     cmp (8|M0) (eq)f1.0 null<1>:ud r4.1<0;1,0>:ud 32:uw {A@1}
// The weights are asked for first, so that they arrive while the norms are worked out. r10.0: the first channel (rank 1024t,
// gate 32t). r8.0, r8.1: the distances of block B and of the next step in channels; r8.2, r8.3: in the scales; r8.4, r8.5: in
// the weights.
(W)     shl (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 10:w
(W&f1.0) shl (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 5:w {A@1}
(W)     mov (1|M0) r8.0<1>:ud 32:uw
(W)     mov (1|M0) r8.1<1>:ud 64:uw
(W)     mov (1|M0) r8.2<1>:ud 16:uw
(W)     mov (1|M0) r8.3<1>:ud 32:uw
(W)     mov (1|M0) r8.4<1>:ud 256:uw
(W)     mov (1|M0) r8.5<1>:ud 512:uw
(W&f1.0) mov (1|M0) r8.0<1>:ud 256:uw {A@1}
(W&f1.0) mov (1|M0) r8.1<1>:ud 512:uw
(W&f1.0) mov (1|M0) r8.2<1>:ud 64:uw
(W&f1.0) mov (1|M0) r8.3<1>:ud 128:uw
(W&f1.0) mov (1|M0) r8.4<1>:ud 1024:uw
(W&f1.0) mov (1|M0) r8.5<1>:ud 2048:uw
// Interleaved weights: rows 8g..8g+7 take turns every 32 bytes (the gate rows 256..259 every 128), their scales every two.
// Lane l's row is 8g + l, or gate row l & 3. r6 = g * 65536 + channel * 8 + lane * 32 (gate: channel * 4),
// r7 = g * 4096 + channel / 2 + lane * 2 (gate: channel / 4).
(W)     mov (8|M0) r9.0<1>:ud r1.0<1;1,0>:uw {A@1}
(W&f1.0) and (8|M0) r9.0<1>:ud r1.0<1;1,0>:uw 3:uw {A@1}
(W)     shl (1|M0) r10.1<1>:ud r4.1<0;1,0>:ud 16:w
(W)     shl (1|M0) r10.2<1>:ud r10.0<0;1,0>:ud 3:w {A@1}
(W&f1.0) shl (1|M0) r10.2<1>:ud r10.0<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r10.2<0;1,0>:ud {A@1}
(W)     shl (8|M0) r6.0<1>:ud r9.0<1;1,0>:ud 5:w {A@1}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r10.1<0;1,0>:ud {A@1}
(W)     shl (1|M0) r10.1<1>:ud r4.1<0;1,0>:ud 12:w
(W)     shr (1|M0) r10.2<1>:ud r10.0<0;1,0>:ud 1:w {A@1}
(W&f1.0) shr (1|M0) r10.2<1>:ud r10.0<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r10.2<0;1,0>:ud {A@1}
(W)     shl (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 1:w {A@1}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r10.1<0;1,0>:ud {A@1}
// All of the thread's weights, loaded without a destination into the cache: the loads of the steps below then find them.
(W)     mov (1|M0) r10.7<1>:ud 0:ud
(W)     mov (8|M0) r188.0<1>:ud r6.0<1;1,0>:ud {A@1}
Lprefetch:
(W)     add (8|M0) r189.0<1>:ud r188.0<1;1,0>:ud r8.4<0;1,0>:ud {A@1}
(W)     send.ugm (8|M0) null r188 null:0 a0.2 0x22004500 {ExBSO,A@1,$14}
(W)     send.ugm (8|M0) null r189 null:0 a0.2 0x22004500 {ExBSO,A@1,$15}
        sync.allrd ($14,$15)
(W)     add (8|M0) r188.0<1>:ud r188.0<1;1,0>:ud r8.5<0;1,0>:ud {A@1}
(W)     add (1|M0) r10.7<1>:ud r10.7<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r10.7<0;1,0>:ud 16:uw {I@1}
(W&f0.0) jmpi Lprefetch
// Squares. r186, r187: the lanes' byte offsets of the first and second eight values of a chunk.
(W)     shr (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 1:w
(W)     and (1|M0) r5.1<1>:ud r4.0<0;1,0>:ud 1:uw
(W)     shl (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 13:w {A@1}
(W)     shl (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud 12:w {A@1}
(W)     shl (8|M0) r186.0<1>:ud r1.0<1;1,0>:uw 6:w {A@1}
(W)     add3 (8|M0) r186.0<1>:d r186.0<1;0>:d r5.0<0;0>:d r5.1<0>:d {A@1}
(W)     add (8|M0) r187.0<1>:ud r186.0<1;1,0>:ud 32:uw {A@1}
(W)     mov (1|M0) r4.3<1>:ud 0:ud
(W)     mov (1|M0) a0.12<1>:uw 1184:uw
Lnorm:
(W)     send.ugm (8|M0) r200 r186 null:0 a0.0 0x22804500 {ExBSO,A@1,$1}
(W)     send.ugm (8|M0) r208 r187 null:0 a0.0 0x22804500 {ExBSO,A@1,$2}
        sync.allwr ($1,$2)
// A float4 dot a quarter of the lane's sixteen: the product of component 3, then 2, 1, 0 fused in.
(W)     mul (8|M0) r30.0<1>:f r203.0<1;1,0>:f r203.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r31.0<1>:f r207.0<1;1,0>:f r207.0<1;1,0>:f
(W)     mul (8|M0) r32.0<1>:f r211.0<1;1,0>:f r211.0<1;1,0>:f
(W)     mul (8|M0) r33.0<1>:f r215.0<1;1,0>:f r215.0<1;1,0>:f
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r202.0<1;0>:f r202.0<1>:f {F@4}
(W)     mad (8|M0) r31.0<1>:f r31.0<1;0>:f r206.0<1;0>:f r206.0<1>:f {F@4}
(W)     mad (8|M0) r32.0<1>:f r32.0<1;0>:f r210.0<1;0>:f r210.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r214.0<1;0>:f r214.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r201.0<1;0>:f r201.0<1>:f {F@4}
(W)     mad (8|M0) r31.0<1>:f r31.0<1;0>:f r205.0<1;0>:f r205.0<1>:f {F@4}
(W)     mad (8|M0) r32.0<1>:f r32.0<1;0>:f r209.0<1;0>:f r209.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r213.0<1;0>:f r213.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r200.0<1;0>:f r200.0<1>:f {F@4}
(W)     mad (8|M0) r31.0<1>:f r31.0<1;0>:f r204.0<1;0>:f r204.0<1>:f {F@4}
(W)     mad (8|M0) r32.0<1>:f r32.0<1;0>:f r208.0<1;0>:f r208.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r212.0<1;0>:f r212.0<1>:f {F@4}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r31.0<1;1,0>:f {F@3}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r32.0<1;1,0>:f {F@1}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r33.0<1;1,0>:f {F@1}
// The eight lanes: a_i = l_i + l_(i+4), then (a0 + a2) + (a1 + a3).
(W)     mov (4|M0) r35.0<1>:ud r30.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r34.0<1>:f r30.0<1;1,0>:f r35.0<1;1,0>:f {I@1}
(W)     mov (2|M0) r36.0<1>:ud r34.2<1;1,0>:ud {F@1}
(W)     add (2|M0) r36.0<1>:f r34.0<1;1,0>:f r36.0<1;1,0>:f {I@1}
(W)     add (1|M0) r[a0.12]<1>:f r36.0<0;1,0>:f r36.1<0;1,0>:f {F@1}
(W)     add (1|M0) a0.12<1>:uw a0.12<0;1,0>:uw 4:uw {F@1}
(W)     add (8|M0) r186.0<1>:ud r186.0<1;1,0>:ud 512:uw
(W)     add (8|M0) r187.0<1>:ud r187.0<1;1,0>:ud 512:uw
(W)     add (1|M0) r4.3<1>:ud r4.3<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r4.3<0;1,0>:ud 8:uw {I@1}
(W&f0.0) jmpi Lnorm
// r37 holds the partials of the chunks 8 (t & 1) + lane, at (chunk * 4 + stream) dwords.
(W)     shr (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 1:w
(W)     and (1|M0) r5.1<1>:ud r4.0<0;1,0>:ud 1:uw
(W)     shl (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 2:w {A@1}
(W)     shl (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud 7:w {A@1}
(W)     shl (8|M0) r38.0<1>:ud r1.0<1;1,0>:uw 4:w {A@1}
(W)     add3 (8|M0) r38.0<1>:d r38.0<1;0>:d r5.0<0;0>:d r5.1<0>:d {A@1}
(W)     send.slm (8|M0) null r38 r37:1 0x0 0x02000504 {A@1,$1}
        sync.allrd ($1)
(W)     send.slm (1|M0) r184 r255 null:0 0x0 0x0210001F {A@1,$13}
(W)     mov (8|M0) null<1>:ud r184.0<1;1,0>:ud {$13.dst}
(W)     send.gtwy (1|M0) null r254 null:0 0x0 0x02000004 {A@1,$14}
(W)     sync.bar null
// All 64 partials, then each stream's sixteen added in chunk order, four streams side by side.
(W)     mov (1|M0) r40.0<1>:ud 0:ud
(W)     send.slm (1|M0) r48 r40 null:0 0x0 0x0280F500 {A@1,$1}
        sync.nop null {$1.dst}
(W)     mov (4|M0) r57.0<1>:ud r48.0<1;1,0>:ud
(W)     mov (4|M0) r56.0<1>:ud r48.4<1;1,0>:ud
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r56.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r56.0<1>:ud r49.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r49.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r56.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r56.0<1>:ud r50.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r50.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r56.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r56.0<1>:ud r51.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r51.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r56.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r56.0<1>:ud r52.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r52.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r56.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r56.0<1>:ud r53.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r53.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r56.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r56.0<1>:ud r54.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r54.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r56.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r56.0<1>:ud r55.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r55.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r56.0<1;1,0>:f {A@1}
// r = rsqrt(sum / 2048 + epsilon), the sums and the factor as hc_down_decode takes them.
(W)     mul (4|M0) r58.0<1>:f r57.0<1;1,0>:f 0x3A000000:f {A@1}
(W)     add (4|M0) r58.0<1>:f r58.0<1;1,0>:f r3.2<0;1,0>:f {F@1}
(W)     math.rsqt (4|M0) r13.0<1>:f r58.0<1;1,0>:f {@1,$9}
        sync.nop null {$9.dst}
(W)     mul (4|M0) r12.0<1>:f r13.0<1;1,0>:f 32.0:f
// Group 0 stores the norms, both threads of its first pair.
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.1<0;1,0>:ud 0:uw
(W&f0.0) cmp (1|M0) (lt)f0.0 null<1>:ud r4.0<0;1,0>:ud 2:uw {A@1}
(W)     mov (1|M0) r39.0<1>:ud 0:ud
(W&f0.0) send.ugm (1|M0) null r39 r13:1 a0.5 0x2200B504 {ExBSO,A@1,$2}
// The step's channels: block A from r10.0, block B r8.0 channels further, the next step r8.1 further.
// Rank: A = 1024t + 64i, B = A + 32. Gate: A = 512i + 32t, B = A + 256. The stream is ((i & mask) + base) >> 2.
(W)     mov (1|M0) r4.3<1>:ud 0:ud
(W)     mov (1|M0) r4.4<1>:ud 0:ud
(W)     shr (1|M0) r4.5<1>:ud r4.0<0;1,0>:ud 1:w
(W)     shl (1|M0) r4.5<1>:ud r4.5<0;1,0>:ud 2:w {A@1}
(W&f1.0) mov (1|M0) r4.4<1>:ud 15:uw {A@1}
(W&f1.0) mov (1|M0) r4.5<1>:ud 0:ud
(W)     shl (1|M0) r5.0<1>:ud r10.0<0;1,0>:ud 2:w {A@1}
(W)     shl (1|M0) r5.1<1>:ud r8.0<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r5.0<0;1,0>:ud {A@1}
(W)     shl (1|M0) r5.2<1>:ud r8.1<0;1,0>:ud 2:w {A@1}
// Unpacking: byte pairs with 0x80 flipped in the mantissa of 1536 read 1664 + weight.
(W)     mov (1|M0) r15.0<1>:ud 0x00FF00FF:ud
(W)     mov (1|M0) r15.1<1>:ud 0x66806680:ud
(W)     mov (8|M0) r16.0<1>:f 0.0:f
// First loads: x, w, weights and scales of both blocks.
(W)     mov (8|M0) r186.0<1>:ud r7.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r187.0<1>:ud r7.0<1;1,0>:ud r8.2<0;1,0>:ud
(W)     mov (8|M0) r188.0<1>:ud r6.0<1;1,0>:ud
(W)     add (8|M0) r189.0<1>:ud r6.0<1;1,0>:ud r8.4<0;1,0>:ud
(W)     mov (1|M0) r190.0<1>:ud r5.0<0;1,0>:ud
(W)     mov (1|M0) r191.0<1>:ud r5.1<0;1,0>:ud
(W)     send.ugm (1|M0) r200 r190 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) r204 r191 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) r176 r190 null:0 a0.1 0x2240E500 {ExBSO,A@1,$3}
(W)     send.ugm (1|M0) r180 r191 null:0 a0.1 0x2240E500 {ExBSO,A@1,$4}
(W)     send.ugm (8|M0) r216 r188 null:0 a0.2 0x22804500 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) r224 r189 null:0 a0.2 0x22804500 {ExBSO,A@1,$6}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r8.5<0;1,0>:ud
(W)     mov (8|M0) r192.0<1>:ud r6.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r193.0<1>:ud r6.0<1;1,0>:ud r8.4<0;1,0>:ud {I@2}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r8.5<0;1,0>:ud
(W)     send.ugm (8|M0) r100 r192 null:0 a0.2 0x22804500 {ExBSO,A@1,$11}
(W)     send.ugm (8|M0) r108 r193 null:0 a0.2 0x22804500 {ExBSO,A@1,$12}
(W)     send.ugm (8|M0) r232 r186 null:0 a0.3 0x22100B00 {ExBSO,A@1,$7}
(W)     send.ugm (8|M0) r233 r187 null:0 a0.3 0x22100B00 {ExBSO,A@1,$8}
Lstep:
// The factor of this step's stream.
(W)     and (1|M0) r10.3<1>:ud r4.3<0;1,0>:ud r4.4<0;1,0>:ud
(W)     add (1|M0) r10.3<1>:ud r10.3<0;1,0>:ud r4.5<0;1,0>:ud {I@1}
(W)     shr (1|M0) r10.3<1>:ud r10.3<0;1,0>:ud 2:w {I@1}
(W)     shl (1|M0) r10.3<1>:ud r10.3<0;1,0>:ud 2:w {I@1}
(W)     add (1|M0) a0.12<1>:uw r10.6<0;1,0>:uw 384:uw {I@1}
(W)     mov (1|M0) r14.1<1>:f r[a0.12]<0;1,0>:f {A@1}
        sync.allwr ($1,$2,$3,$4)
// a = (x * w) * factor, its FP16 value and FP16 rounding error, as long converts. A, B, C, D are a block's channels 0-7, 8-15,
// 16-23 and 24-31; a dword d of a dpas row holds the channels d and 16 + d. r168..171 (block A), r172..175 (block B): errors
// 0-7, errors 8-15, values 0-7, values 8-15.
(W)     mul (8|M0) r200.0<1>:f r200.0<1;1,0>:f r176.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r201.0<1>:f r201.0<1;1,0>:f r177.0<1;1,0>:f
(W)     mul (8|M0) r202.0<1>:f r202.0<1;1,0>:f r178.0<1;1,0>:f
(W)     mul (8|M0) r203.0<1>:f r203.0<1;1,0>:f r179.0<1;1,0>:f
(W)     mul (8|M0) r204.0<1>:f r204.0<1;1,0>:f r180.0<1;1,0>:f
(W)     mul (8|M0) r205.0<1>:f r205.0<1;1,0>:f r181.0<1;1,0>:f
(W)     mul (8|M0) r206.0<1>:f r206.0<1;1,0>:f r182.0<1;1,0>:f
(W)     mul (8|M0) r207.0<1>:f r207.0<1;1,0>:f r183.0<1;1,0>:f
(W)     mul (8|M0) r200.0<1>:f r200.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r201.0<1>:f r201.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r202.0<1>:f r202.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r203.0<1>:f r203.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r204.0<1>:f r204.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r205.0<1>:f r205.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r206.0<1>:f r206.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r207.0<1>:f r207.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mov (8|M0) r170.0<2>:hf r200.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r171.0<2>:hf r201.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r176.0<2>:hf r202.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r177.0<2>:hf r203.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r178.0<1>:f r170.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r179.0<1>:f r171.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r180.0<1>:f r176.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r181.0<1>:f r177.0<2;1,0>:hf {F@4}
(W)     add (8|M0) r200.0<1>:f r200.0<1;1,0>:f -r178.0<1;1,0>:f {F@4}
(W)     add (8|M0) r201.0<1>:f r201.0<1;1,0>:f -r179.0<1;1,0>:f {F@4}
(W)     add (8|M0) r202.0<1>:f r202.0<1;1,0>:f -r180.0<1;1,0>:f {F@4}
(W)     add (8|M0) r203.0<1>:f r203.0<1;1,0>:f -r181.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r170.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r171.1<2>:uw r177.0<2;1,0>:uw
(W)     mov (8|M0) r168.0<2>:hf r200.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r169.0<2>:hf r201.0<1;1,0>:f
(W)     mov (8|M0) r176.0<2>:hf r202.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r177.0<2>:hf r203.0<1;1,0>:f
(W)     mov (8|M0) r168.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r169.1<2>:uw r177.0<2;1,0>:uw
(W)     mov (8|M0) r174.0<2>:hf r204.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r175.0<2>:hf r205.0<1;1,0>:f
(W)     mov (8|M0) r176.0<2>:hf r206.0<1;1,0>:f
(W)     mov (8|M0) r177.0<2>:hf r207.0<1;1,0>:f
(W)     mov (8|M0) r178.0<1>:f r174.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r179.0<1>:f r175.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r180.0<1>:f r176.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r181.0<1>:f r177.0<2;1,0>:hf {F@4}
(W)     add (8|M0) r204.0<1>:f r204.0<1;1,0>:f -r178.0<1;1,0>:f {F@4}
(W)     add (8|M0) r205.0<1>:f r205.0<1;1,0>:f -r179.0<1;1,0>:f {F@4}
(W)     add (8|M0) r206.0<1>:f r206.0<1;1,0>:f -r180.0<1;1,0>:f {F@4}
(W)     add (8|M0) r207.0<1>:f r207.0<1;1,0>:f -r181.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r174.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r175.1<2>:uw r177.0<2;1,0>:uw
(W)     mov (8|M0) r172.0<2>:hf r204.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r173.0<2>:hf r205.0<1;1,0>:f
(W)     mov (8|M0) r176.0<2>:hf r206.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r177.0<2>:hf r207.0<1;1,0>:f
(W)     mov (8|M0) r172.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r173.1<2>:uw r177.0<2;1,0>:uw
// This step's weights have been waiting in r216 (even steps) or r100 (odd steps). Copy them to r152 and ask for the weights two
// steps on in the same place: a request then has two steps to arrive.
(W)     and (1|M0) (eq)f0.1 null<1>:ud r4.3<0;1,0>:ud 1:uw
(W)     cmp (8|M0) (lt)f0.0 null<1>:ud r4.3<0;1,0>:ud 14:uw
(W&~f0.1) jmpi Lodd
        sync.allwr ($5,$6)
(W)     mov (16|M0) r152.0<1>:ud r216.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r154.0<1>:ud r218.0<1;1,0>:ud
(W)     mov (16|M0) r156.0<1>:ud r220.0<1;1,0>:ud
(W)     mov (16|M0) r158.0<1>:ud r222.0<1;1,0>:ud
(W)     mov (16|M0) r160.0<1>:ud r224.0<1;1,0>:ud
(W)     mov (16|M0) r162.0<1>:ud r226.0<1;1,0>:ud
(W)     mov (16|M0) r164.0<1>:ud r228.0<1;1,0>:ud
(W)     mov (16|M0) r166.0<1>:ud r230.0<1;1,0>:ud
(W)     mov (8|M0) r188.0<1>:ud r6.0<1;1,0>:ud
(W)     add (8|M0) r189.0<1>:ud r6.0<1;1,0>:ud r8.4<0;1,0>:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r8.5<0;1,0>:ud
(W&f0.0) send.ugm (8|M0) r216 r188 null:0 a0.2 0x22804500 {ExBSO,A@1,$5}
(W&f0.0) send.ugm (8|M0) r224 r189 null:0 a0.2 0x22804500 {ExBSO,A@1,$6}
(W)     jmpi Lcopied
Lodd:
        sync.allwr ($11,$12)
(W)     mov (16|M0) r152.0<1>:ud r100.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r154.0<1>:ud r102.0<1;1,0>:ud
(W)     mov (16|M0) r156.0<1>:ud r104.0<1;1,0>:ud
(W)     mov (16|M0) r158.0<1>:ud r106.0<1;1,0>:ud
(W)     mov (16|M0) r160.0<1>:ud r108.0<1;1,0>:ud
(W)     mov (16|M0) r162.0<1>:ud r110.0<1;1,0>:ud
(W)     mov (16|M0) r164.0<1>:ud r112.0<1;1,0>:ud
(W)     mov (16|M0) r166.0<1>:ud r114.0<1;1,0>:ud
(W)     mov (8|M0) r192.0<1>:ud r6.0<1;1,0>:ud
(W)     add (8|M0) r193.0<1>:ud r6.0<1;1,0>:ud r8.4<0;1,0>:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r8.5<0;1,0>:ud
(W&f0.0) send.ugm (8|M0) r100 r192 null:0 a0.2 0x22804500 {ExBSO,A@1,$11}
(W&f0.0) send.ugm (8|M0) r108 r193 null:0 a0.2 0x22804500 {ExBSO,A@1,$12}
Lcopied:
(W)     mov (8|M0) r122.0<2>:uw r152.1<2;1,0>:uw {A@1}
(W)     mov (8|M0) r122.1<2>:uw r156.1<2;1,0>:uw
(W)     mov (8|M0) r152.1<2>:uw r156.0<2;1,0>:uw
(W)     shr (8|M0) r123.0<1>:ud r122.0<1;1,0>:ud 8:uw {I@2}
(W)     shr (8|M0) r121.0<1>:ud r152.0<1;1,0>:ud 8:uw {I@2}
(W)     bfn.0x78 (8|M0) r120.0<1>:ud r152.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@3}
(W)     bfn.0x78 (8|M0) r121.0<1>:ud r121.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@2}
(W)     bfn.0x78 (8|M0) r122.0<1>:ud r122.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@6}
(W)     bfn.0x78 (8|M0) r123.0<1>:ud r123.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@5}
(W)     add (16|M0) r120.0<1>:hf r120.0<1;1,0>:hf -1664.0:hf {I@4}
(W)     add (16|M0) r121.0<1>:hf r121.0<1;1,0>:hf -1664.0:hf {I@3}
(W)     add (16|M0) r122.0<1>:hf r122.0<1;1,0>:hf -1664.0:hf {I@2}
(W)     add (16|M0) r123.0<1>:hf r123.0<1;1,0>:hf -1664.0:hf {I@1}
(W)     mov (8|M0) r126.0<2>:uw r153.1<2;1,0>:uw
(W)     mov (8|M0) r126.1<2>:uw r157.1<2;1,0>:uw
(W)     mov (8|M0) r153.1<2>:uw r157.0<2;1,0>:uw
(W)     shr (8|M0) r127.0<1>:ud r126.0<1;1,0>:ud 8:uw {I@2}
(W)     shr (8|M0) r125.0<1>:ud r153.0<1;1,0>:ud 8:uw {I@2}
(W)     bfn.0x78 (8|M0) r124.0<1>:ud r153.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@3}
(W)     bfn.0x78 (8|M0) r125.0<1>:ud r125.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@2}
(W)     bfn.0x78 (8|M0) r126.0<1>:ud r126.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@6}
(W)     bfn.0x78 (8|M0) r127.0<1>:ud r127.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@5}
(W)     add (16|M0) r124.0<1>:hf r124.0<1;1,0>:hf -1664.0:hf {I@4}
(W)     add (16|M0) r125.0<1>:hf r125.0<1;1,0>:hf -1664.0:hf {I@3}
(W)     add (16|M0) r126.0<1>:hf r126.0<1;1,0>:hf -1664.0:hf {I@2}
(W)     add (16|M0) r127.0<1>:hf r127.0<1;1,0>:hf -1664.0:hf {I@1}
(W)     mov (8|M0) r130.0<2>:uw r154.1<2;1,0>:uw
(W)     mov (8|M0) r130.1<2>:uw r158.1<2;1,0>:uw
(W)     mov (8|M0) r154.1<2>:uw r158.0<2;1,0>:uw
(W)     shr (8|M0) r131.0<1>:ud r130.0<1;1,0>:ud 8:uw {I@2}
(W)     shr (8|M0) r129.0<1>:ud r154.0<1;1,0>:ud 8:uw {I@2}
(W)     bfn.0x78 (8|M0) r128.0<1>:ud r154.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@3}
(W)     bfn.0x78 (8|M0) r129.0<1>:ud r129.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@2}
(W)     bfn.0x78 (8|M0) r130.0<1>:ud r130.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@6}
(W)     bfn.0x78 (8|M0) r131.0<1>:ud r131.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@5}
(W)     add (16|M0) r128.0<1>:hf r128.0<1;1,0>:hf -1664.0:hf {I@4}
(W)     add (16|M0) r129.0<1>:hf r129.0<1;1,0>:hf -1664.0:hf {I@3}
(W)     add (16|M0) r130.0<1>:hf r130.0<1;1,0>:hf -1664.0:hf {I@2}
(W)     add (16|M0) r131.0<1>:hf r131.0<1;1,0>:hf -1664.0:hf {I@1}
(W)     mov (8|M0) r134.0<2>:uw r155.1<2;1,0>:uw
(W)     mov (8|M0) r134.1<2>:uw r159.1<2;1,0>:uw
(W)     mov (8|M0) r155.1<2>:uw r159.0<2;1,0>:uw
(W)     shr (8|M0) r135.0<1>:ud r134.0<1;1,0>:ud 8:uw {I@2}
(W)     shr (8|M0) r133.0<1>:ud r155.0<1;1,0>:ud 8:uw {I@2}
(W)     bfn.0x78 (8|M0) r132.0<1>:ud r155.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@3}
(W)     bfn.0x78 (8|M0) r133.0<1>:ud r133.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@2}
(W)     bfn.0x78 (8|M0) r134.0<1>:ud r134.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@6}
(W)     bfn.0x78 (8|M0) r135.0<1>:ud r135.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@5}
(W)     add (16|M0) r132.0<1>:hf r132.0<1;1,0>:hf -1664.0:hf {I@4}
(W)     add (16|M0) r133.0<1>:hf r133.0<1;1,0>:hf -1664.0:hf {I@3}
(W)     add (16|M0) r134.0<1>:hf r134.0<1;1,0>:hf -1664.0:hf {I@2}
(W)     add (16|M0) r135.0<1>:hf r135.0<1;1,0>:hf -1664.0:hf {I@1}
(W)     mov (8|M0) r138.0<2>:uw r160.1<2;1,0>:uw
(W)     mov (8|M0) r138.1<2>:uw r164.1<2;1,0>:uw
(W)     mov (8|M0) r160.1<2>:uw r164.0<2;1,0>:uw
(W)     shr (8|M0) r139.0<1>:ud r138.0<1;1,0>:ud 8:uw {I@2}
(W)     shr (8|M0) r137.0<1>:ud r160.0<1;1,0>:ud 8:uw {I@2}
(W)     bfn.0x78 (8|M0) r136.0<1>:ud r160.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@3}
(W)     bfn.0x78 (8|M0) r137.0<1>:ud r137.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@2}
(W)     bfn.0x78 (8|M0) r138.0<1>:ud r138.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@6}
(W)     bfn.0x78 (8|M0) r139.0<1>:ud r139.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@5}
(W)     add (16|M0) r136.0<1>:hf r136.0<1;1,0>:hf -1664.0:hf {I@4}
(W)     add (16|M0) r137.0<1>:hf r137.0<1;1,0>:hf -1664.0:hf {I@3}
(W)     add (16|M0) r138.0<1>:hf r138.0<1;1,0>:hf -1664.0:hf {I@2}
(W)     add (16|M0) r139.0<1>:hf r139.0<1;1,0>:hf -1664.0:hf {I@1}
(W)     mov (8|M0) r142.0<2>:uw r161.1<2;1,0>:uw
(W)     mov (8|M0) r142.1<2>:uw r165.1<2;1,0>:uw
(W)     mov (8|M0) r161.1<2>:uw r165.0<2;1,0>:uw
(W)     shr (8|M0) r143.0<1>:ud r142.0<1;1,0>:ud 8:uw {I@2}
(W)     shr (8|M0) r141.0<1>:ud r161.0<1;1,0>:ud 8:uw {I@2}
(W)     bfn.0x78 (8|M0) r140.0<1>:ud r161.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@3}
(W)     bfn.0x78 (8|M0) r141.0<1>:ud r141.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@2}
(W)     bfn.0x78 (8|M0) r142.0<1>:ud r142.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@6}
(W)     bfn.0x78 (8|M0) r143.0<1>:ud r143.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@5}
(W)     add (16|M0) r140.0<1>:hf r140.0<1;1,0>:hf -1664.0:hf {I@4}
(W)     add (16|M0) r141.0<1>:hf r141.0<1;1,0>:hf -1664.0:hf {I@3}
(W)     add (16|M0) r142.0<1>:hf r142.0<1;1,0>:hf -1664.0:hf {I@2}
(W)     add (16|M0) r143.0<1>:hf r143.0<1;1,0>:hf -1664.0:hf {I@1}
(W)     mov (8|M0) r146.0<2>:uw r162.1<2;1,0>:uw
(W)     mov (8|M0) r146.1<2>:uw r166.1<2;1,0>:uw
(W)     mov (8|M0) r162.1<2>:uw r166.0<2;1,0>:uw
(W)     shr (8|M0) r147.0<1>:ud r146.0<1;1,0>:ud 8:uw {I@2}
(W)     shr (8|M0) r145.0<1>:ud r162.0<1;1,0>:ud 8:uw {I@2}
(W)     bfn.0x78 (8|M0) r144.0<1>:ud r162.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@3}
(W)     bfn.0x78 (8|M0) r145.0<1>:ud r145.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@2}
(W)     bfn.0x78 (8|M0) r146.0<1>:ud r146.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@6}
(W)     bfn.0x78 (8|M0) r147.0<1>:ud r147.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@5}
(W)     add (16|M0) r144.0<1>:hf r144.0<1;1,0>:hf -1664.0:hf {I@4}
(W)     add (16|M0) r145.0<1>:hf r145.0<1;1,0>:hf -1664.0:hf {I@3}
(W)     add (16|M0) r146.0<1>:hf r146.0<1;1,0>:hf -1664.0:hf {I@2}
(W)     add (16|M0) r147.0<1>:hf r147.0<1;1,0>:hf -1664.0:hf {I@1}
(W)     mov (8|M0) r150.0<2>:uw r163.1<2;1,0>:uw
(W)     mov (8|M0) r150.1<2>:uw r167.1<2;1,0>:uw
(W)     mov (8|M0) r163.1<2>:uw r167.0<2;1,0>:uw
(W)     shr (8|M0) r151.0<1>:ud r150.0<1;1,0>:ud 8:uw {I@2}
(W)     shr (8|M0) r149.0<1>:ud r163.0<1;1,0>:ud 8:uw {I@2}
(W)     bfn.0x78 (8|M0) r148.0<1>:ud r163.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@3}
(W)     bfn.0x78 (8|M0) r149.0<1>:ud r149.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@2}
(W)     bfn.0x78 (8|M0) r150.0<1>:ud r150.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@6}
(W)     bfn.0x78 (8|M0) r151.0<1>:ud r151.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@5}
(W)     add (16|M0) r148.0<1>:hf r148.0<1;1,0>:hf -1664.0:hf {I@4}
(W)     add (16|M0) r149.0<1>:hf r149.0<1;1,0>:hf -1664.0:hf {I@3}
(W)     add (16|M0) r150.0<1>:hf r150.0<1;1,0>:hf -1664.0:hf {I@2}
(W)     add (16|M0) r151.0<1>:hf r151.0<1;1,0>:hf -1664.0:hf {I@1}
// The next step's x and w, unless this is the last: their registers are free now.
(W)     cmp (8|M0) (lt)f0.0 null<1>:ud r4.3<0;1,0>:ud 15:uw
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.2<0;1,0>:ud
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r5.2<0;1,0>:ud
(W)     mov (1|M0) r190.0<1>:ud r5.0<0;1,0>:ud {I@2}
(W)     mov (1|M0) r191.0<1>:ud r5.1<0;1,0>:ud {I@2}
(W&f0.0) send.ugm (1|M0) r200 r190 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W&f0.0) send.ugm (1|M0) r204 r191 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W&f0.0) send.ugm (1|M0) r176 r190 null:0 a0.1 0x2240E500 {ExBSO,A@1,$3}
(W&f0.0) send.ugm (1|M0) r180 r191 null:0 a0.1 0x2240E500 {ExBSO,A@1,$4}
// The rounding errors go first, as in long. Two chains, one a block, take turns.
        sync.nop null {A@1}
        dpas.8x1 (8|M0) r96:f null:f r120:hf r168.0:hf {$9}
        dpas.8x1 (8|M0) r97:f null:f r136:hf r172.0:hf {$10}
        sync.nop null {$9.dst}
        dpas.8x1 (8|M0) r96:f r96:f r128:hf r169.0:hf {$9}
        sync.nop null {$10.dst}
        dpas.8x1 (8|M0) r97:f r97:f r144:hf r173.0:hf {$10}
        sync.nop null {$9.dst}
        dpas.8x1 (8|M0) r96:f r96:f r120:hf r170.0:hf {$9}
        sync.nop null {$10.dst}
        dpas.8x1 (8|M0) r97:f r97:f r136:hf r174.0:hf {$10}
        sync.nop null {$9.dst}
        dpas.8x1 (8|M0) r96:f r96:f r128:hf r171.0:hf {$9}
        sync.nop null {$10.dst}
        dpas.8x1 (8|M0) r97:f r97:f r144:hf r175.0:hf {$10}
// sum = fma(block, scale, sum), block A then block B.
        sync.allwr ($7,$8)
(W)     mov (8|M0) r234.0<1>:f r232.0<2;1,0>:hf {A@1}
(W)     mov (8|M0) r235.0<1>:f r233.0<2;1,0>:hf
        sync.nop null {$9.dst}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r96.0<1;0>:f r234.0<1>:f {F@2}
        sync.nop null {$10.dst}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r97.0<1;0>:f r235.0<1>:f {F@1}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r8.3<0;1,0>:ud
(W)     mov (8|M0) r186.0<1>:ud r7.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r187.0<1>:ud r7.0<1;1,0>:ud r8.2<0;1,0>:ud {I@2}
(W&f0.0) send.ugm (8|M0) r232 r186 null:0 a0.3 0x22100B00 {ExBSO,A@1,$7}
(W&f0.0) send.ugm (8|M0) r233 r187 null:0 a0.3 0x22100B00 {ExBSO,A@1,$8}
(W)     add (1|M0) r4.3<1>:ud r4.3<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r4.3<0;1,0>:ud 16:uw {I@1}
(W&f0.1) jmpi Lstep
// The thread's sums, then threads 0 and 1 add the eight.
(W)     shl (8|M0) r38.0<1>:ud r1.0<1;1,0>:uw 2:w
(W)     shl (1|M0) r10.4<1>:ud r4.0<0;1,0>:ud 5:w
(W)     add (1|M0) r10.4<1>:ud r10.4<0;1,0>:ud 256:uw {I@1}
(W)     add (8|M0) r38.0<1>:ud r38.0<1;1,0>:ud r10.4<0;1,0>:ud {I@1}
(W)     send.slm (8|M0) null r38 r16:1 0x0 0x02000504 {A@1,$1}
        sync.allrd ($1)
(W)     send.slm (1|M0) r184 r255 null:0 0x0 0x0210001F {A@1,$13}
(W)     mov (8|M0) null<1>:ud r184.0<1;1,0>:ud {$13.dst}
(W)     send.gtwy (1|M0) null r254 null:0 0x0 0x02000004 {A@1,$14}
(W)     sync.bar null
(W)     cmp (8|M0) (lt)f0.0 null<1>:ud r4.0<0;1,0>:ud 2:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r40.0<1>:ud 256:uw
(W)     send.slm (1|M0) r240 r40 null:0 0x0 0x0280F500 {A@1,$1}
        sync.nop null {$1.dst}
(W&f1.0) jmpi Lgate
// Rank rows: the eight partial sums in order, then undo the 32 and take the quarter (2^-7) and SiLU, as long does.
(W)     add (8|M0) r60.0<1>:f r240.0<1;1,0>:f r241.0<1;1,0>:f {A@1}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r242.0<1;1,0>:f {F@1}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r243.0<1;1,0>:f {F@1}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r244.0<1;1,0>:f {F@1}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r245.0<1;1,0>:f {F@1}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r246.0<1;1,0>:f {F@1}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r247.0<1;1,0>:f {F@1}
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f 0x3C000000:f {F@1}
(W)     mul (8|M0) acc0.0<1>:f r60.0<1;1,0>:f -1.442695e+00:f {A@1}
(W)     mov (1|M0) r66.6<1>:f 0xBF317200:f {I@2}
(W)     rndz (8|M0) r61.0<1>:f acc0.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r60.0<1;1,0>:f 105.0:f
(W)     mad (8|M0) acc0.0<1>:f -r60.0<1;0>:f r61.0<1;0>:f r66.6<0>:f {F@2}
(W)     mov (1|M0) r66.6<1>:f 0xB5BFBE8E:f
(W)     cmp (8|M0) (lt)f0.0 null<1>:f r60.0<1;1,0>:f -105.0:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r61.0<1;0>:f r66.6<0>:f {F@2}
        sync.nop null {F@1}
(W)     math.exp (8|M0) r61.0<1>:f r61.0<1;1,0>:f {$9}
(W)     mul (8|M0) r62.0<1>:f acc0.0<1;1,0>:f 1.442695e+00:f
(W)     mov (1|M0) r66.6<1>:f 0x4F800000:f
        sync.nop null {F@2}
(W)     math.exp (8|M0) r62.0<1>:f r62.0<1;1,0>:f {$4}
        sync.allwr ($4,$9)
(W)     mul (8|M0) acc0.0<1>:f r61.0<1;1,0>:f r62.0<1;1,0>:f
(W)     add (8|M0) r61.0<1>:f acc0.0<1;1,0>:f 1.0:f {F@1}
(W&f0.1) mov (8|M0) r61.0<1>:f 1.0:f {F@1}
(W&~f0.0) sel (8|M0) r63.0<1>:f r61.0<1;1,0>:f inf:f {A@1}
(W)     and (8|M0) (eq)f1.0 r64.0<1>:d r63.0<1;1,0>:d 2139095040:d {A@1}
(W)     cmp (8|M0) (ge)f1.1 null<1>:ud r64.0<1;1,0>:ud 0x64000000:ud {I@1}
(W&f1.0) sel (8|M0) r61.0<1>:f r66.6<0;1,0>:f 1.0:f {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:d r64.0<1;1,0>:d 0:w {A@1}
(W)     and (8|M0) (eq)f1.0 null<1>:d r63.0<1;1,0>:d 8388607:d {A@1}
(W&f1.1) mov (8|M0) r61.0<1>:f 0x2F800000:f {A@1}
(W)     mul (8|M0) r62.0<1>:f r63.0<1;1,0>:f r61.0<1;1,0>:f {F@1}
        sync.nop null {F@1}
(W)     math.inv (8|M0) r62.0<1>:f r62.0<1;1,0>:f {$0}
(W)     mul (8|M0) acc0.0<1>:f r62.0<1;1,0>:f r60.0<1;1,0>:f {$0.dst}
(W)     mul (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r61.0<1;1,0>:f {F@1}
(W)     mov (1|M0) r61.8<1>:uw 0x1:uw {A@1}
(W&f0.1) sel (8|M0) r61.0<1>:uw r61.8<0;1,0>:uw 0x0:uw {A@1}
(W&f1.0) sel (8|M0) r65.0<1>:uw r61.8<0;1,0>:uw 0x0:uw {A@1}
(W)     or (8|M0) (ne)f0.1 null<1>:uw r61.0<1;1,0>:uw r65.0<1;1,0>:uw {A@1}
(W)     not (1|M0) f0.1<1>:uw f0.1<0;1,0>:uw {A@1}
(W&f0.1) cmp (8|M0) (eq)f0.1 null<1>:f r60.0<1;1,0>:f r63.0<1;1,0>:f {A@1}
(W&~f0.1) sel (8|M0) r68.0<1>:f acc0.0<1;1,0>:f 1.0:f {A@1}
(W)     shl (1|M0) r39.0<1>:ud r4.1<0;1,0>:ud 5:w
(W)     send.ugm (1|M0) null r39 r68:1 a0.4 0x2200C504 {ExBSO,A@1,$2}
(W)     jmpi Ldone
Lgate:
(W)     add (8|M0) r60.0<1>:f r240.0<1;1,0>:f r244.0<1;1,0>:f {A@1}
(W)     add (8|M0) r61.0<1>:f r242.0<1;1,0>:f r246.0<1;1,0>:f
(W)     add (8|M0) r62.0<1>:f r241.0<1;1,0>:f r245.0<1;1,0>:f
(W)     add (8|M0) r63.0<1>:f r243.0<1;1,0>:f r247.0<1;1,0>:f
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r61.0<1;1,0>:f {F@3}
(W)     add (8|M0) r62.0<1>:f r62.0<1;1,0>:f r63.0<1;1,0>:f {F@2}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r62.0<1;1,0>:f {F@1}
(W)     mul (8|M0) r68.0<1>:f r60.0<1;1,0>:f 0x3C000000:f {F@1}
(W)     mov (1|M0) r39.0<1>:ud 1024:uw
(W)     send.ugm (1|M0) null r39 r68:1 a0.4 0x2200B504 {ExBSO,A@1,$2}
Ldone:
        sync.allrd null
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
