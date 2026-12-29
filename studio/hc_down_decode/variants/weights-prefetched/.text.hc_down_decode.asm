// hc_down_decode(x, w, words, scales, y, norms, width, n, rank, scale, epsilon): one token on the matrix unit, adding in
// hc_down_prefill_long's order, so that the rows have its bits. Fixed shape: width 2048, rank 256, n 260 (with the gate rows)
// or 256, scale 0.25; of the values after norms only epsilon is read. Words and scales as pack_q8_interleaved gives them.
//
// Grid 33 groups (32 without the gate rows) of 8 SIMD8 threads. Group g < 32 has the rank rows 8g..8g+7, one a lane: thread t takes the channels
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
// r12 norm * 32 per stream   r13 norms   r19.0 the step's factor   r16 sum   r96, r97 dpas   r120..151 FP16 weights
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
// This thread's weights go to L3 before the norm pass, 512 bytes a message, so that memory works beside it and the loop's
// loads find them there. Rank thread t: 8 KB from group * 65536 + 8192t. Gate thread t: 4 KB from 2097152 + 4096t.
(W)     shl (1|M0) r20.0<1>:ud r4.1<0;1,0>:ud 16:w {A@1}
(W)     shl (1|M0) r21.0<1>:ud r4.0<0;1,0>:ud 13:w
(W&f1.0) shl (1|M0) r21.0<1>:ud r4.0<0;1,0>:ud 12:w {I@1}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud r21.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W)     send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W)     send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W)     send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W)     send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W)     send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W)     send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W)     send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
// The gate group has its 32 KB by now.
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W&~f1.0) send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W&~f1.0) send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W&~f1.0) send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W&~f1.0) send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W&~f1.0) send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W&~f1.0) send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W&~f1.0) send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 512:uw
(W&~f1.0) send.ugm (1|M0) null r20 null:0 a0.2 0x2204F700 {ExBSO,A@1,$14}
        sync.nop null {$14.src}
// Squares. r186, r187: the lanes' byte offsets of the first and second eight values of a chunk.
(W)     shr (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 1:w
(W)     and (1|M0) r5.1<1>:ud r4.0<0;1,0>:ud 1:uw
(W)     shl (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 13:w {A@1}
(W)     shl (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud 12:w {A@1}
(W)     shl (8|M0) r186.0<1>:ud r1.0<1;1,0>:uw 6:w {A@1}
(W)     add3 (8|M0) r186.0<1>:d r186.0<1;0>:d r5.0<0;0>:d r5.1<0>:d {A@1}
(W)     add (8|M0) r187.0<1>:ud r186.0<1;1,0>:ud 32:uw {A@1}
// All eight turns' chunks are asked for before the first is squared: turn k's two loads land in r(40+16k)..r(55+16k).
// Its address offsets are turn 0's plus 512k bytes, in r(168+2k) and r(169+2k).
(W)     add (8|M0) r170.0<1>:ud r186.0<1;1,0>:ud 512:uw {A@1}
(W)     add (8|M0) r171.0<1>:ud r187.0<1;1,0>:ud 512:uw
(W)     add (8|M0) r172.0<1>:ud r186.0<1;1,0>:ud 1024:uw
(W)     add (8|M0) r173.0<1>:ud r187.0<1;1,0>:ud 1024:uw
(W)     add (8|M0) r174.0<1>:ud r186.0<1;1,0>:ud 1536:uw
(W)     add (8|M0) r175.0<1>:ud r187.0<1;1,0>:ud 1536:uw
(W)     add (8|M0) r176.0<1>:ud r186.0<1;1,0>:ud 2048:uw
(W)     add (8|M0) r177.0<1>:ud r187.0<1;1,0>:ud 2048:uw
(W)     add (8|M0) r178.0<1>:ud r186.0<1;1,0>:ud 2560:uw
(W)     add (8|M0) r179.0<1>:ud r187.0<1;1,0>:ud 2560:uw
(W)     add (8|M0) r180.0<1>:ud r186.0<1;1,0>:ud 3072:uw
(W)     add (8|M0) r181.0<1>:ud r187.0<1;1,0>:ud 3072:uw
(W)     add (8|M0) r182.0<1>:ud r186.0<1;1,0>:ud 3584:uw
(W)     add (8|M0) r183.0<1>:ud r187.0<1;1,0>:ud 3584:uw
(W)     send.ugm (8|M0) r40 r186 null:0 a0.0 0x22804500 {ExBSO,A@1,$0}
(W)     send.ugm (8|M0) r48 r187 null:0 a0.0 0x22804500 {ExBSO,A@1,$1}
(W)     send.ugm (8|M0) r56 r170 null:0 a0.0 0x22804500 {ExBSO,A@1,$2}
(W)     send.ugm (8|M0) r64 r171 null:0 a0.0 0x22804500 {ExBSO,A@1,$3}
(W)     send.ugm (8|M0) r72 r172 null:0 a0.0 0x22804500 {ExBSO,A@1,$4}
(W)     send.ugm (8|M0) r80 r173 null:0 a0.0 0x22804500 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) r88 r174 null:0 a0.0 0x22804500 {ExBSO,A@1,$6}
(W)     send.ugm (8|M0) r96 r175 null:0 a0.0 0x22804500 {ExBSO,A@1,$7}
(W)     send.ugm (8|M0) r104 r176 null:0 a0.0 0x22804500 {ExBSO,A@1,$8}
(W)     send.ugm (8|M0) r112 r177 null:0 a0.0 0x22804500 {ExBSO,A@1,$9}
(W)     send.ugm (8|M0) r120 r178 null:0 a0.0 0x22804500 {ExBSO,A@1,$10}
(W)     send.ugm (8|M0) r128 r179 null:0 a0.0 0x22804500 {ExBSO,A@1,$11}
(W)     send.ugm (8|M0) r136 r180 null:0 a0.0 0x22804500 {ExBSO,A@1,$12}
(W)     send.ugm (8|M0) r144 r181 null:0 a0.0 0x22804500 {ExBSO,A@1,$13}
(W)     send.ugm (8|M0) r152 r182 null:0 a0.0 0x22804500 {ExBSO,A@1,$14}
(W)     send.ugm (8|M0) r160 r183 null:0 a0.0 0x22804500 {ExBSO,A@1,$15}
// A float4 dot a quarter of the lane's sixteen: the product of component 3, then 2, 1, 0 fused in. Two turns a time, so that
// no mad waits for the one before. Quarter q's sum, registers chosen off the banks of what is added to it:
//   turn 2p:     r(192+p), r(196+p), r(216+p), r(220+p)
//   turn 2p + 1: r(200+p), r(204+p), r(208+p), r(212+p)
// Turns 0 and 1.
        sync.allwr ($0,$1)
(W)     mul (8|M0) r192.0<1>:f r43.0<1;1,0>:f r43.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r196.0<1>:f r47.0<1;1,0>:f r47.0<1;1,0>:f
(W)     mul (8|M0) r216.0<1>:f r51.0<1;1,0>:f r51.0<1;1,0>:f
(W)     mul (8|M0) r220.0<1>:f r55.0<1;1,0>:f r55.0<1;1,0>:f
        sync.allwr ($2,$3)
(W)     mul (8|M0) r200.0<1>:f r59.0<1;1,0>:f r59.0<1;1,0>:f
(W)     mul (8|M0) r204.0<1>:f r63.0<1;1,0>:f r63.0<1;1,0>:f
(W)     mul (8|M0) r208.0<1>:f r67.0<1;1,0>:f r67.0<1;1,0>:f
(W)     mul (8|M0) r212.0<1>:f r71.0<1;1,0>:f r71.0<1;1,0>:f
(W)     mad (8|M0) r192.0<1>:f r192.0<1;0>:f r42.0<1;0>:f r42.0<1>:f {F@7}
(W)     mad (8|M0) r196.0<1>:f r196.0<1;0>:f r46.0<1;0>:f r46.0<1>:f {F@7}
(W)     mad (8|M0) r216.0<1>:f r216.0<1;0>:f r50.0<1;0>:f r50.0<1>:f {F@7}
(W)     mad (8|M0) r220.0<1>:f r220.0<1;0>:f r54.0<1;0>:f r54.0<1>:f {F@7}
(W)     mad (8|M0) r200.0<1>:f r200.0<1;0>:f r58.0<1;0>:f r58.0<1>:f {F@7}
(W)     mad (8|M0) r204.0<1>:f r204.0<1;0>:f r62.0<1;0>:f r62.0<1>:f {F@7}
(W)     mad (8|M0) r208.0<1>:f r208.0<1;0>:f r66.0<1;0>:f r66.0<1>:f {F@7}
(W)     mad (8|M0) r212.0<1>:f r212.0<1;0>:f r70.0<1;0>:f r70.0<1>:f {F@7}
(W)     mad (8|M0) r192.0<1>:f r192.0<1;0>:f r41.0<1;0>:f r41.0<1>:f {F@7}
(W)     mad (8|M0) r196.0<1>:f r196.0<1;0>:f r45.0<1;0>:f r45.0<1>:f {F@7}
(W)     mad (8|M0) r216.0<1>:f r216.0<1;0>:f r49.0<1;0>:f r49.0<1>:f {F@7}
(W)     mad (8|M0) r220.0<1>:f r220.0<1;0>:f r53.0<1;0>:f r53.0<1>:f {F@7}
(W)     mad (8|M0) r200.0<1>:f r200.0<1;0>:f r57.0<1;0>:f r57.0<1>:f {F@7}
(W)     mad (8|M0) r204.0<1>:f r204.0<1;0>:f r61.0<1;0>:f r61.0<1>:f {F@7}
(W)     mad (8|M0) r208.0<1>:f r208.0<1;0>:f r65.0<1;0>:f r65.0<1>:f {F@7}
(W)     mad (8|M0) r212.0<1>:f r212.0<1;0>:f r69.0<1;0>:f r69.0<1>:f {F@7}
(W)     mad (8|M0) r192.0<1>:f r192.0<1;0>:f r40.0<1;0>:f r40.0<1>:f {F@7}
(W)     mad (8|M0) r196.0<1>:f r196.0<1;0>:f r44.0<1;0>:f r44.0<1>:f {F@7}
(W)     mad (8|M0) r216.0<1>:f r216.0<1;0>:f r48.0<1;0>:f r48.0<1>:f {F@7}
(W)     mad (8|M0) r220.0<1>:f r220.0<1;0>:f r52.0<1;0>:f r52.0<1>:f {F@7}
(W)     mad (8|M0) r200.0<1>:f r200.0<1;0>:f r56.0<1;0>:f r56.0<1>:f {F@7}
(W)     mad (8|M0) r204.0<1>:f r204.0<1;0>:f r60.0<1;0>:f r60.0<1>:f {F@7}
(W)     mad (8|M0) r208.0<1>:f r208.0<1;0>:f r64.0<1;0>:f r64.0<1>:f {F@7}
(W)     mad (8|M0) r212.0<1>:f r212.0<1;0>:f r68.0<1;0>:f r68.0<1>:f {F@7}
// Turns 2 and 3.
        sync.allwr ($4,$5)
(W)     mul (8|M0) r193.0<1>:f r75.0<1;1,0>:f r75.0<1;1,0>:f
(W)     mul (8|M0) r197.0<1>:f r79.0<1;1,0>:f r79.0<1;1,0>:f
(W)     mul (8|M0) r217.0<1>:f r83.0<1;1,0>:f r83.0<1;1,0>:f
(W)     mul (8|M0) r221.0<1>:f r87.0<1;1,0>:f r87.0<1;1,0>:f
        sync.allwr ($6,$7)
(W)     mul (8|M0) r201.0<1>:f r91.0<1;1,0>:f r91.0<1;1,0>:f
(W)     mul (8|M0) r205.0<1>:f r95.0<1;1,0>:f r95.0<1;1,0>:f
(W)     mul (8|M0) r209.0<1>:f r99.0<1;1,0>:f r99.0<1;1,0>:f
(W)     mul (8|M0) r213.0<1>:f r103.0<1;1,0>:f r103.0<1;1,0>:f
(W)     mad (8|M0) r193.0<1>:f r193.0<1;0>:f r74.0<1;0>:f r74.0<1>:f {F@7}
(W)     mad (8|M0) r197.0<1>:f r197.0<1;0>:f r78.0<1;0>:f r78.0<1>:f {F@7}
(W)     mad (8|M0) r217.0<1>:f r217.0<1;0>:f r82.0<1;0>:f r82.0<1>:f {F@7}
(W)     mad (8|M0) r221.0<1>:f r221.0<1;0>:f r86.0<1;0>:f r86.0<1>:f {F@7}
(W)     mad (8|M0) r201.0<1>:f r201.0<1;0>:f r90.0<1;0>:f r90.0<1>:f {F@7}
(W)     mad (8|M0) r205.0<1>:f r205.0<1;0>:f r94.0<1;0>:f r94.0<1>:f {F@7}
(W)     mad (8|M0) r209.0<1>:f r209.0<1;0>:f r98.0<1;0>:f r98.0<1>:f {F@7}
(W)     mad (8|M0) r213.0<1>:f r213.0<1;0>:f r102.0<1;0>:f r102.0<1>:f {F@7}
(W)     mad (8|M0) r193.0<1>:f r193.0<1;0>:f r73.0<1;0>:f r73.0<1>:f {F@7}
(W)     mad (8|M0) r197.0<1>:f r197.0<1;0>:f r77.0<1;0>:f r77.0<1>:f {F@7}
(W)     mad (8|M0) r217.0<1>:f r217.0<1;0>:f r81.0<1;0>:f r81.0<1>:f {F@7}
(W)     mad (8|M0) r221.0<1>:f r221.0<1;0>:f r85.0<1;0>:f r85.0<1>:f {F@7}
(W)     mad (8|M0) r201.0<1>:f r201.0<1;0>:f r89.0<1;0>:f r89.0<1>:f {F@7}
(W)     mad (8|M0) r205.0<1>:f r205.0<1;0>:f r93.0<1;0>:f r93.0<1>:f {F@7}
(W)     mad (8|M0) r209.0<1>:f r209.0<1;0>:f r97.0<1;0>:f r97.0<1>:f {F@7}
(W)     mad (8|M0) r213.0<1>:f r213.0<1;0>:f r101.0<1;0>:f r101.0<1>:f {F@7}
(W)     mad (8|M0) r193.0<1>:f r193.0<1;0>:f r72.0<1;0>:f r72.0<1>:f {F@7}
(W)     mad (8|M0) r197.0<1>:f r197.0<1;0>:f r76.0<1;0>:f r76.0<1>:f {F@7}
(W)     mad (8|M0) r217.0<1>:f r217.0<1;0>:f r80.0<1;0>:f r80.0<1>:f {F@7}
(W)     mad (8|M0) r221.0<1>:f r221.0<1;0>:f r84.0<1;0>:f r84.0<1>:f {F@7}
(W)     mad (8|M0) r201.0<1>:f r201.0<1;0>:f r88.0<1;0>:f r88.0<1>:f {F@7}
(W)     mad (8|M0) r205.0<1>:f r205.0<1;0>:f r92.0<1;0>:f r92.0<1>:f {F@7}
(W)     mad (8|M0) r209.0<1>:f r209.0<1;0>:f r96.0<1;0>:f r96.0<1>:f {F@7}
(W)     mad (8|M0) r213.0<1>:f r213.0<1;0>:f r100.0<1;0>:f r100.0<1>:f {F@7}
// Turns 4 and 5.
        sync.allwr ($8,$9)
(W)     mul (8|M0) r194.0<1>:f r107.0<1;1,0>:f r107.0<1;1,0>:f
(W)     mul (8|M0) r198.0<1>:f r111.0<1;1,0>:f r111.0<1;1,0>:f
(W)     mul (8|M0) r218.0<1>:f r115.0<1;1,0>:f r115.0<1;1,0>:f
(W)     mul (8|M0) r222.0<1>:f r119.0<1;1,0>:f r119.0<1;1,0>:f
        sync.allwr ($10,$11)
(W)     mul (8|M0) r202.0<1>:f r123.0<1;1,0>:f r123.0<1;1,0>:f
(W)     mul (8|M0) r206.0<1>:f r127.0<1;1,0>:f r127.0<1;1,0>:f
(W)     mul (8|M0) r210.0<1>:f r131.0<1;1,0>:f r131.0<1;1,0>:f
(W)     mul (8|M0) r214.0<1>:f r135.0<1;1,0>:f r135.0<1;1,0>:f
(W)     mad (8|M0) r194.0<1>:f r194.0<1;0>:f r106.0<1;0>:f r106.0<1>:f {F@7}
(W)     mad (8|M0) r198.0<1>:f r198.0<1;0>:f r110.0<1;0>:f r110.0<1>:f {F@7}
(W)     mad (8|M0) r218.0<1>:f r218.0<1;0>:f r114.0<1;0>:f r114.0<1>:f {F@7}
(W)     mad (8|M0) r222.0<1>:f r222.0<1;0>:f r118.0<1;0>:f r118.0<1>:f {F@7}
(W)     mad (8|M0) r202.0<1>:f r202.0<1;0>:f r122.0<1;0>:f r122.0<1>:f {F@7}
(W)     mad (8|M0) r206.0<1>:f r206.0<1;0>:f r126.0<1;0>:f r126.0<1>:f {F@7}
(W)     mad (8|M0) r210.0<1>:f r210.0<1;0>:f r130.0<1;0>:f r130.0<1>:f {F@7}
(W)     mad (8|M0) r214.0<1>:f r214.0<1;0>:f r134.0<1;0>:f r134.0<1>:f {F@7}
(W)     mad (8|M0) r194.0<1>:f r194.0<1;0>:f r105.0<1;0>:f r105.0<1>:f {F@7}
(W)     mad (8|M0) r198.0<1>:f r198.0<1;0>:f r109.0<1;0>:f r109.0<1>:f {F@7}
(W)     mad (8|M0) r218.0<1>:f r218.0<1;0>:f r113.0<1;0>:f r113.0<1>:f {F@7}
(W)     mad (8|M0) r222.0<1>:f r222.0<1;0>:f r117.0<1;0>:f r117.0<1>:f {F@7}
(W)     mad (8|M0) r202.0<1>:f r202.0<1;0>:f r121.0<1;0>:f r121.0<1>:f {F@7}
(W)     mad (8|M0) r206.0<1>:f r206.0<1;0>:f r125.0<1;0>:f r125.0<1>:f {F@7}
(W)     mad (8|M0) r210.0<1>:f r210.0<1;0>:f r129.0<1;0>:f r129.0<1>:f {F@7}
(W)     mad (8|M0) r214.0<1>:f r214.0<1;0>:f r133.0<1;0>:f r133.0<1>:f {F@7}
(W)     mad (8|M0) r194.0<1>:f r194.0<1;0>:f r104.0<1;0>:f r104.0<1>:f {F@7}
(W)     mad (8|M0) r198.0<1>:f r198.0<1;0>:f r108.0<1;0>:f r108.0<1>:f {F@7}
(W)     mad (8|M0) r218.0<1>:f r218.0<1;0>:f r112.0<1;0>:f r112.0<1>:f {F@7}
(W)     mad (8|M0) r222.0<1>:f r222.0<1;0>:f r116.0<1;0>:f r116.0<1>:f {F@7}
(W)     mad (8|M0) r202.0<1>:f r202.0<1;0>:f r120.0<1;0>:f r120.0<1>:f {F@7}
(W)     mad (8|M0) r206.0<1>:f r206.0<1;0>:f r124.0<1;0>:f r124.0<1>:f {F@7}
(W)     mad (8|M0) r210.0<1>:f r210.0<1;0>:f r128.0<1;0>:f r128.0<1>:f {F@7}
(W)     mad (8|M0) r214.0<1>:f r214.0<1;0>:f r132.0<1;0>:f r132.0<1>:f {F@7}
// Turns 6 and 7.
        sync.allwr ($12,$13)
(W)     mul (8|M0) r195.0<1>:f r139.0<1;1,0>:f r139.0<1;1,0>:f
(W)     mul (8|M0) r199.0<1>:f r143.0<1;1,0>:f r143.0<1;1,0>:f
(W)     mul (8|M0) r219.0<1>:f r147.0<1;1,0>:f r147.0<1;1,0>:f
(W)     mul (8|M0) r223.0<1>:f r151.0<1;1,0>:f r151.0<1;1,0>:f
        sync.allwr ($14,$15)
(W)     mul (8|M0) r203.0<1>:f r155.0<1;1,0>:f r155.0<1;1,0>:f
(W)     mul (8|M0) r207.0<1>:f r159.0<1;1,0>:f r159.0<1;1,0>:f
(W)     mul (8|M0) r211.0<1>:f r163.0<1;1,0>:f r163.0<1;1,0>:f
(W)     mul (8|M0) r215.0<1>:f r167.0<1;1,0>:f r167.0<1;1,0>:f
(W)     mad (8|M0) r195.0<1>:f r195.0<1;0>:f r138.0<1;0>:f r138.0<1>:f {F@7}
(W)     mad (8|M0) r199.0<1>:f r199.0<1;0>:f r142.0<1;0>:f r142.0<1>:f {F@7}
(W)     mad (8|M0) r219.0<1>:f r219.0<1;0>:f r146.0<1;0>:f r146.0<1>:f {F@7}
(W)     mad (8|M0) r223.0<1>:f r223.0<1;0>:f r150.0<1;0>:f r150.0<1>:f {F@7}
(W)     mad (8|M0) r203.0<1>:f r203.0<1;0>:f r154.0<1;0>:f r154.0<1>:f {F@7}
(W)     mad (8|M0) r207.0<1>:f r207.0<1;0>:f r158.0<1;0>:f r158.0<1>:f {F@7}
(W)     mad (8|M0) r211.0<1>:f r211.0<1;0>:f r162.0<1;0>:f r162.0<1>:f {F@7}
(W)     mad (8|M0) r215.0<1>:f r215.0<1;0>:f r166.0<1;0>:f r166.0<1>:f {F@7}
(W)     mad (8|M0) r195.0<1>:f r195.0<1;0>:f r137.0<1;0>:f r137.0<1>:f {F@7}
(W)     mad (8|M0) r199.0<1>:f r199.0<1;0>:f r141.0<1;0>:f r141.0<1>:f {F@7}
(W)     mad (8|M0) r219.0<1>:f r219.0<1;0>:f r145.0<1;0>:f r145.0<1>:f {F@7}
(W)     mad (8|M0) r223.0<1>:f r223.0<1;0>:f r149.0<1;0>:f r149.0<1>:f {F@7}
(W)     mad (8|M0) r203.0<1>:f r203.0<1;0>:f r153.0<1;0>:f r153.0<1>:f {F@7}
(W)     mad (8|M0) r207.0<1>:f r207.0<1;0>:f r157.0<1;0>:f r157.0<1>:f {F@7}
(W)     mad (8|M0) r211.0<1>:f r211.0<1;0>:f r161.0<1;0>:f r161.0<1>:f {F@7}
(W)     mad (8|M0) r215.0<1>:f r215.0<1;0>:f r165.0<1;0>:f r165.0<1>:f {F@7}
(W)     mad (8|M0) r195.0<1>:f r195.0<1;0>:f r136.0<1;0>:f r136.0<1>:f {F@7}
(W)     mad (8|M0) r199.0<1>:f r199.0<1;0>:f r140.0<1;0>:f r140.0<1>:f {F@7}
(W)     mad (8|M0) r219.0<1>:f r219.0<1;0>:f r144.0<1;0>:f r144.0<1>:f {F@7}
(W)     mad (8|M0) r223.0<1>:f r223.0<1;0>:f r148.0<1;0>:f r148.0<1>:f {F@7}
(W)     mad (8|M0) r203.0<1>:f r203.0<1;0>:f r152.0<1;0>:f r152.0<1>:f {F@7}
(W)     mad (8|M0) r207.0<1>:f r207.0<1;0>:f r156.0<1;0>:f r156.0<1>:f {F@7}
(W)     mad (8|M0) r211.0<1>:f r211.0<1;0>:f r160.0<1;0>:f r160.0<1>:f {F@7}
(W)     mad (8|M0) r215.0<1>:f r215.0<1;0>:f r164.0<1;0>:f r164.0<1>:f {F@7}
// The rest of each turn, a step for all eight turns at once, so that nothing waits. The quarters in order: turn 2p's sum ends
// in r(192+p), turn 2p + 1's in r(200+p).
(W)     add (8|M0) r192.0<1>:f r192.0<1;1,0>:f r196.0<1;1,0>:f
(W)     add (8|M0) r200.0<1>:f r200.0<1;1,0>:f r204.0<1;1,0>:f
(W)     add (8|M0) r193.0<1>:f r193.0<1;1,0>:f r197.0<1;1,0>:f
(W)     add (8|M0) r201.0<1>:f r201.0<1;1,0>:f r205.0<1;1,0>:f
(W)     add (8|M0) r194.0<1>:f r194.0<1;1,0>:f r198.0<1;1,0>:f
(W)     add (8|M0) r202.0<1>:f r202.0<1;1,0>:f r206.0<1;1,0>:f
(W)     add (8|M0) r195.0<1>:f r195.0<1;1,0>:f r199.0<1;1,0>:f {F@7}
(W)     add (8|M0) r203.0<1>:f r203.0<1;1,0>:f r207.0<1;1,0>:f {F@7}
(W)     add (8|M0) r192.0<1>:f r192.0<1;1,0>:f r216.0<1;1,0>:f {F@7}
(W)     add (8|M0) r200.0<1>:f r200.0<1;1,0>:f r208.0<1;1,0>:f {F@7}
(W)     add (8|M0) r193.0<1>:f r193.0<1;1,0>:f r217.0<1;1,0>:f {F@7}
(W)     add (8|M0) r201.0<1>:f r201.0<1;1,0>:f r209.0<1;1,0>:f {F@7}
(W)     add (8|M0) r194.0<1>:f r194.0<1;1,0>:f r218.0<1;1,0>:f {F@7}
(W)     add (8|M0) r202.0<1>:f r202.0<1;1,0>:f r210.0<1;1,0>:f {F@7}
(W)     add (8|M0) r195.0<1>:f r195.0<1;1,0>:f r219.0<1;1,0>:f {F@7}
(W)     add (8|M0) r203.0<1>:f r203.0<1;1,0>:f r211.0<1;1,0>:f {F@7}
(W)     add (8|M0) r192.0<1>:f r192.0<1;1,0>:f r220.0<1;1,0>:f {F@7}
(W)     add (8|M0) r200.0<1>:f r200.0<1;1,0>:f r212.0<1;1,0>:f {F@7}
(W)     add (8|M0) r193.0<1>:f r193.0<1;1,0>:f r221.0<1;1,0>:f {F@7}
(W)     add (8|M0) r201.0<1>:f r201.0<1;1,0>:f r213.0<1;1,0>:f {F@7}
(W)     add (8|M0) r194.0<1>:f r194.0<1;1,0>:f r222.0<1;1,0>:f {F@7}
(W)     add (8|M0) r202.0<1>:f r202.0<1;1,0>:f r214.0<1;1,0>:f {F@7}
(W)     add (8|M0) r195.0<1>:f r195.0<1;1,0>:f r223.0<1;1,0>:f {F@7}
(W)     add (8|M0) r203.0<1>:f r203.0<1;1,0>:f r215.0<1;1,0>:f {F@7}
// The eight lanes: a_i = l_i + l_(i+4), then (a0 + a2) + (a1 + a3), into r37.k. A turn's scratch is r(196+p) or r(204+p).
(W)     mov (4|M0) r196.0<1>:ud r192.4<1;1,0>:ud {F@7}
(W)     mov (4|M0) r204.0<1>:ud r200.4<1;1,0>:ud {F@6}
(W)     mov (4|M0) r197.0<1>:ud r193.4<1;1,0>:ud {F@5}
(W)     mov (4|M0) r205.0<1>:ud r201.4<1;1,0>:ud {F@4}
(W)     mov (4|M0) r198.0<1>:ud r194.4<1;1,0>:ud {F@3}
(W)     mov (4|M0) r206.0<1>:ud r202.4<1;1,0>:ud {F@2}
(W)     mov (4|M0) r199.0<1>:ud r195.4<1;1,0>:ud {F@1}
(W)     mov (4|M0) r207.0<1>:ud r203.4<1;1,0>:ud
(W)     add (4|M0) r192.0<1>:f r192.0<1;1,0>:f r196.0<1;1,0>:f {I@7}
(W)     add (4|M0) r200.0<1>:f r200.0<1;1,0>:f r204.0<1;1,0>:f {I@7}
(W)     add (4|M0) r193.0<1>:f r193.0<1;1,0>:f r197.0<1;1,0>:f {I@6}
(W)     add (4|M0) r201.0<1>:f r201.0<1;1,0>:f r205.0<1;1,0>:f {I@5}
(W)     add (4|M0) r194.0<1>:f r194.0<1;1,0>:f r198.0<1;1,0>:f {I@4}
(W)     add (4|M0) r202.0<1>:f r202.0<1;1,0>:f r206.0<1;1,0>:f {I@3}
(W)     add (4|M0) r195.0<1>:f r195.0<1;1,0>:f r199.0<1;1,0>:f {I@2}
(W)     add (4|M0) r203.0<1>:f r203.0<1;1,0>:f r207.0<1;1,0>:f {I@1}
(W)     mov (2|M0) r196.0<1>:ud r192.2<1;1,0>:ud {F@7}
(W)     mov (2|M0) r204.0<1>:ud r200.2<1;1,0>:ud {F@6}
(W)     mov (2|M0) r197.0<1>:ud r193.2<1;1,0>:ud {F@5}
(W)     mov (2|M0) r205.0<1>:ud r201.2<1;1,0>:ud {F@4}
(W)     mov (2|M0) r198.0<1>:ud r194.2<1;1,0>:ud {F@3}
(W)     mov (2|M0) r206.0<1>:ud r202.2<1;1,0>:ud {F@2}
(W)     mov (2|M0) r199.0<1>:ud r195.2<1;1,0>:ud {F@1}
(W)     mov (2|M0) r207.0<1>:ud r203.2<1;1,0>:ud
(W)     add (2|M0) r196.0<1>:f r192.0<1;1,0>:f r196.0<1;1,0>:f {I@7}
(W)     add (2|M0) r204.0<1>:f r200.0<1;1,0>:f r204.0<1;1,0>:f {I@7}
(W)     add (2|M0) r197.0<1>:f r193.0<1;1,0>:f r197.0<1;1,0>:f {I@6}
(W)     add (2|M0) r205.0<1>:f r201.0<1;1,0>:f r205.0<1;1,0>:f {I@5}
(W)     add (2|M0) r198.0<1>:f r194.0<1;1,0>:f r198.0<1;1,0>:f {I@4}
(W)     add (2|M0) r206.0<1>:f r202.0<1;1,0>:f r206.0<1;1,0>:f {I@3}
(W)     add (2|M0) r199.0<1>:f r195.0<1;1,0>:f r199.0<1;1,0>:f {I@2}
(W)     add (2|M0) r207.0<1>:f r203.0<1;1,0>:f r207.0<1;1,0>:f {I@1}
(W)     add (1|M0) r37.0<1>:f r196.0<0;1,0>:f r196.1<0;1,0>:f {F@7}
(W)     add (1|M0) r37.1<1>:f r204.0<0;1,0>:f r204.1<0;1,0>:f {F@7}
(W)     add (1|M0) r37.2<1>:f r197.0<0;1,0>:f r197.1<0;1,0>:f {F@6}
(W)     add (1|M0) r37.3<1>:f r205.0<0;1,0>:f r205.1<0;1,0>:f {F@5}
(W)     add (1|M0) r37.4<1>:f r198.0<0;1,0>:f r198.1<0;1,0>:f {F@4}
(W)     add (1|M0) r37.5<1>:f r206.0<0;1,0>:f r206.1<0;1,0>:f {F@3}
(W)     add (1|M0) r37.6<1>:f r199.0<0;1,0>:f r199.1<0;1,0>:f {F@2}
(W)     add (1|M0) r37.7<1>:f r207.0<0;1,0>:f r207.1<0;1,0>:f {F@1}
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
(W)     mov (4|M0) r59.0<1>:ud r48.4<1;1,0>:ud
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r59.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r59.0<1>:ud r49.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r49.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r59.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r59.0<1>:ud r50.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r50.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r59.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r59.0<1>:ud r51.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r51.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r59.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r59.0<1>:ud r52.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r52.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r59.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r59.0<1>:ud r53.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r53.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r59.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r59.0<1>:ud r54.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r54.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r59.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r59.0<1>:ud r55.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r55.0<1;1,0>:f {F@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r59.0<1;1,0>:f {A@1}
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
// The setup's chains take turns, so that none waits for its own results.
// r8.0, r8.1 are channels. r8.2, r8.3: the same two distances in the scales; r8.4, r8.5: in the weights.
// Interleaved weights: rows 8g..8g+7 take turns every 32 bytes (the gate rows 256..259 every 128); the scales lie row by
// row, 512 bytes each. Lane l's row is 8g + l, or gate row l & 3. r6 = g * 65536 + channel * 8 + lane * 32
// (gate: channel * 4), r7 = g * 4096 + lane * 512 + channel / 16.
(W)     shl (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 10:w {A@1}
(W)     mov (8|M0) r9.0<1>:ud r1.0<1;1,0>:uw
(W)     mov (1|M0) r8.0<1>:ud 32:uw
(W)     mov (1|M0) r8.1<1>:ud 64:uw
(W)     shr (1|M0) r4.5<1>:ud r4.0<0;1,0>:ud 1:w
(W)     shl (1|M0) r10.1<1>:ud r4.1<0;1,0>:ud 16:w
(W)     shl (1|M0) r10.3<1>:ud r4.1<0;1,0>:ud 12:w
(W&f1.0) shl (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 5:w {I@7}
(W&f1.0) and (8|M0) r9.0<1>:ud r1.0<1;1,0>:uw 3:uw {I@7}
(W&f1.0) mov (1|M0) r8.0<1>:ud 256:uw {I@7}
(W&f1.0) mov (1|M0) r8.1<1>:ud 512:uw {I@7}
(W)     shl (1|M0) r4.5<1>:ud r4.5<0;1,0>:ud 2:w {I@7}
(W)     mov (1|M0) r4.3<1>:ud 0:ud
(W)     mov (1|M0) r4.4<1>:ud 0:ud
(W)     mov (1|M0) r8.2<1>:ud 2:uw
(W)     mov (1|M0) r8.3<1>:ud 4:uw
(W)     mov (1|M0) r8.4<1>:ud 256:uw
(W)     mov (1|M0) r8.5<1>:ud 512:uw
(W)     shl (1|M0) r10.2<1>:ud r10.0<0;1,0>:ud 3:w {I@7}
(W)     shr (1|M0) r10.4<1>:ud r10.0<0;1,0>:ud 4:w
(W)     shl (1|M0) r5.0<1>:ud r10.0<0;1,0>:ud 2:w
(W)     shl (1|M0) r5.1<1>:ud r8.0<0;1,0>:ud 2:w
(W)     shl (1|M0) r5.2<1>:ud r8.1<0;1,0>:ud 2:w
(W)     shl (8|M0) r6.0<1>:ud r9.0<1;1,0>:ud 5:w
(W)     shl (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 9:w
(W&f1.0) shl (1|M0) r10.2<1>:ud r10.0<0;1,0>:ud 2:w {I@7}
(W&f1.0) mov (1|M0) r4.4<1>:ud 15:uw
(W&f1.0) mov (1|M0) r4.5<1>:ud 0:ud
(W&f1.0) mov (1|M0) r8.2<1>:ud 16:uw
(W&f1.0) mov (1|M0) r8.3<1>:ud 32:uw
(W&f1.0) mov (1|M0) r8.4<1>:ud 1024:uw
(W&f1.0) mov (1|M0) r8.5<1>:ud 2048:uw
(W)     add (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r10.2<0;1,0>:ud {I@7}
(W)     add (1|M0) r10.3<1>:ud r10.3<0;1,0>:ud r10.4<0;1,0>:ud
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r5.0<0;1,0>:ud
// Unpacking: byte pairs with 0x80 flipped in the mantissa of 1536 read 1664 + weight.
(W)     mov (1|M0) r15.0<1>:ud 0x00FF00FF:ud
(W)     mov (1|M0) r15.1<1>:ud 0x66806680:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r10.1<0;1,0>:ud {I@5}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r10.3<0;1,0>:ud {I@5}
(W)     mov (1|M0) r190.0<1>:ud r5.0<0;1,0>:ud
(W)     mov (1|M0) r191.0<1>:ud r5.1<0;1,0>:ud {I@5}
(W)     mov (8|M0) r16.0<1>:f 0.0:f
// First loads: x, w, weights and scales of both blocks.
(W)     mov (8|M0) r188.0<1>:ud r6.0<1;1,0>:ud {I@4}
(W)     mov (8|M0) r186.0<1>:ud r7.0<1;1,0>:ud {I@4}
(W)     add (8|M0) r189.0<1>:ud r6.0<1;1,0>:ud r8.4<0;1,0>:ud
(W)     add (8|M0) r187.0<1>:ud r7.0<1;1,0>:ud r8.2<0;1,0>:ud
(W)     send.ugm (1|M0) r200 r190 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) r204 r191 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) r176 r190 null:0 a0.1 0x2240E500 {ExBSO,A@1,$3}
(W)     send.ugm (1|M0) r180 r191 null:0 a0.1 0x2240E500 {ExBSO,A@1,$4}
(W)     send.ugm (8|M0) r216 r188 null:0 a0.2 0x22844500 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) r224 r189 null:0 a0.2 0x22844500 {ExBSO,A@1,$6}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r8.5<0;1,0>:ud
(W)     mov (8|M0) r192.0<1>:ud r6.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r193.0<1>:ud r6.0<1;1,0>:ud r8.4<0;1,0>:ud {I@2}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r8.5<0;1,0>:ud
(W)     send.ugm (8|M0) r100 r192 null:0 a0.2 0x22844500 {ExBSO,A@1,$11}
(W)     send.ugm (8|M0) r108 r193 null:0 a0.2 0x22844500 {ExBSO,A@1,$12}
(W)     send.ugm (8|M0) r232 r186 null:0 a0.3 0x22100B00 {ExBSO,A@1,$7}
(W)     send.ugm (8|M0) r233 r187 null:0 a0.3 0x22100B00 {ExBSO,A@1,$8}
// The step's factor is r19.0. A rank thread has one stream (r4.5 is its first channel's dword): all eight of r19 hold its
// factor. A gate thread's stream moves on every four steps: r19.0..3 hold the four, shifted down then.
(W)     add (1|M0) a0.12<1>:uw r4.10<0;1,0>:uw 384:uw {A@1}
(W)     mov (8|M0) r19.0<1>:f r[a0.12]<0;1,0>:f {A@1}
(W&f1.0) mov (4|M0) r19.0<1>:f r12.0<1;1,0>:f {A@1}
Lstep:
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
(W)     mul (8|M0) r200.0<1>:f r200.0<1;1,0>:f r19.0<0;1,0>:f {A@1}
(W)     mul (8|M0) r201.0<1>:f r201.0<1;1,0>:f r19.0<0;1,0>:f {F@7}
(W)     mul (8|M0) r202.0<1>:f r202.0<1;1,0>:f r19.0<0;1,0>:f {F@7}
(W)     mul (8|M0) r203.0<1>:f r203.0<1;1,0>:f r19.0<0;1,0>:f {F@7}
(W)     mul (8|M0) r204.0<1>:f r204.0<1;1,0>:f r19.0<0;1,0>:f {F@7}
(W)     mul (8|M0) r205.0<1>:f r205.0<1;1,0>:f r19.0<0;1,0>:f {F@7}
(W)     mul (8|M0) r206.0<1>:f r206.0<1;1,0>:f r19.0<0;1,0>:f {F@7}
(W)     mul (8|M0) r207.0<1>:f r207.0<1;1,0>:f r19.0<0;1,0>:f {F@7}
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
(W&f0.0) send.ugm (8|M0) r216 r188 null:0 a0.2 0x22844500 {ExBSO,A@1,$5}
(W&f0.0) send.ugm (8|M0) r224 r189 null:0 a0.2 0x22844500 {ExBSO,A@1,$6}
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
(W&f0.0) send.ugm (8|M0) r100 r192 null:0 a0.2 0x22844500 {ExBSO,A@1,$11}
(W&f0.0) send.ugm (8|M0) r108 r193 null:0 a0.2 0x22844500 {ExBSO,A@1,$12}
Lcopied:
// A step's eight blocks, one level for all of them at a time, so that nothing waits.
(W)     mov (8|M0) r122.0<2>:uw r152.1<2;1,0>:uw {A@1}
(W)     mov (8|M0) r122.1<2>:uw r156.1<2;1,0>:uw
(W)     mov (8|M0) r152.1<2>:uw r156.0<2;1,0>:uw
(W)     mov (8|M0) r126.0<2>:uw r153.1<2;1,0>:uw
(W)     mov (8|M0) r126.1<2>:uw r157.1<2;1,0>:uw
(W)     mov (8|M0) r153.1<2>:uw r157.0<2;1,0>:uw
(W)     mov (8|M0) r130.0<2>:uw r154.1<2;1,0>:uw
(W)     mov (8|M0) r130.1<2>:uw r158.1<2;1,0>:uw
(W)     mov (8|M0) r154.1<2>:uw r158.0<2;1,0>:uw
(W)     mov (8|M0) r134.0<2>:uw r155.1<2;1,0>:uw
(W)     mov (8|M0) r134.1<2>:uw r159.1<2;1,0>:uw
(W)     mov (8|M0) r155.1<2>:uw r159.0<2;1,0>:uw
(W)     mov (8|M0) r138.0<2>:uw r160.1<2;1,0>:uw
(W)     mov (8|M0) r138.1<2>:uw r164.1<2;1,0>:uw
(W)     mov (8|M0) r160.1<2>:uw r164.0<2;1,0>:uw
(W)     mov (8|M0) r26.0<2>:uw r161.1<2;1,0>:uw
(W)     mov (8|M0) r26.1<2>:uw r165.1<2;1,0>:uw
(W)     mov (8|M0) r161.1<2>:uw r165.0<2;1,0>:uw
(W)     mov (8|M0) r146.0<2>:uw r162.1<2;1,0>:uw
(W)     mov (8|M0) r146.1<2>:uw r166.1<2;1,0>:uw
(W)     mov (8|M0) r162.1<2>:uw r166.0<2;1,0>:uw
(W)     mov (8|M0) r150.0<2>:uw r163.1<2;1,0>:uw
(W)     mov (8|M0) r150.1<2>:uw r167.1<2;1,0>:uw
(W)     mov (8|M0) r163.1<2>:uw r167.0<2;1,0>:uw
(W)     shr (8|M0) r123.0<1>:ud r122.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r121.0<1>:ud r152.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r127.0<1>:ud r126.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r125.0<1>:ud r153.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r131.0<1>:ud r130.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r129.0<1>:ud r154.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r135.0<1>:ud r134.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r133.0<1>:ud r155.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r139.0<1>:ud r138.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r137.0<1>:ud r160.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r27.0<1>:ud r26.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r141.0<1>:ud r161.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r147.0<1>:ud r146.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r145.0<1>:ud r162.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r151.0<1>:ud r150.0<1;1,0>:ud 8:uw
(W)     shr (8|M0) r149.0<1>:ud r163.0<1;1,0>:ud 8:uw
(W)     bfn.0x78 (8|M0) r120.0<1>:ud r152.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r121.0<1>:ud r121.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r122.0<1>:ud r122.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r123.0<1>:ud r123.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r124.0<1>:ud r153.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r125.0<1>:ud r125.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r126.0<1>:ud r126.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r127.0<1>:ud r127.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r128.0<1>:ud r154.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r129.0<1>:ud r129.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r130.0<1>:ud r130.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r131.0<1>:ud r131.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r132.0<1>:ud r155.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r133.0<1>:ud r133.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r134.0<1>:ud r134.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r135.0<1>:ud r135.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r136.0<1>:ud r160.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r137.0<1>:ud r137.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r138.0<1>:ud r138.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r139.0<1>:ud r139.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r140.0<1>:ud r161.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r141.0<1>:ud r141.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r142.0<1>:ud r26.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r143.0<1>:ud r27.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r144.0<1>:ud r162.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r145.0<1>:ud r145.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r146.0<1>:ud r146.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r147.0<1>:ud r147.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r148.0<1>:ud r163.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r149.0<1>:ud r149.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r150.0<1>:ud r150.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     bfn.0x78 (8|M0) r151.0<1>:ud r151.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud
(W)     add (16|M0) r120.0<1>:hf r120.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r121.0<1>:hf r121.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r122.0<1>:hf r122.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r123.0<1>:hf r123.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r124.0<1>:hf r124.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r125.0<1>:hf r125.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r126.0<1>:hf r126.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r127.0<1>:hf r127.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r128.0<1>:hf r128.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r129.0<1>:hf r129.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r130.0<1>:hf r130.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r131.0<1>:hf r131.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r132.0<1>:hf r132.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r133.0<1>:hf r133.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r134.0<1>:hf r134.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r135.0<1>:hf r135.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r136.0<1>:hf r136.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r137.0<1>:hf r137.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r138.0<1>:hf r138.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r139.0<1>:hf r139.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r140.0<1>:hf r140.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r141.0<1>:hf r141.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r142.0<1>:hf r142.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r143.0<1>:hf r143.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r144.0<1>:hf r144.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r145.0<1>:hf r145.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r146.0<1>:hf r146.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r147.0<1>:hf r147.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r148.0<1>:hf r148.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r149.0<1>:hf r149.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r150.0<1>:hf r150.0<1;1,0>:hf -1664.0:hf
(W)     add (16|M0) r151.0<1>:hf r151.0<1;1,0>:hf -1664.0:hf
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
(W)     mov (8|M0) r237.0<1>:f r232.0<2;1,0>:hf {A@1}
(W)     mov (8|M0) r235.0<1>:f r233.0<2;1,0>:hf
        sync.nop null {$9.dst}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r96.0<1;0>:f r237.0<1>:f {F@2}
        sync.nop null {$10.dst}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r97.0<1;0>:f r235.0<1>:f {F@1}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r8.3<0;1,0>:ud
(W)     mov (8|M0) r186.0<1>:ud r7.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r187.0<1>:ud r7.0<1;1,0>:ud r8.2<0;1,0>:ud {I@2}
(W&f0.0) send.ugm (8|M0) r232 r186 null:0 a0.3 0x22100B00 {ExBSO,A@1,$7}
(W&f0.0) send.ugm (8|M0) r233 r187 null:0 a0.3 0x22100B00 {ExBSO,A@1,$8}
(W)     add (1|M0) r4.3<1>:ud r4.3<0;1,0>:ud 1:uw
// Every fourth step the next stream's factor moves into r19.0. The move must be an integer one: a float mov reads the
// aligned lanes and ignores the offset. So the first multiply by r19.0 waits for every pipe.
(W)     and (8|M0) (eq)f0.1 null<1>:ud r4.3<0;1,0>:ud 3:uw {I@1}
(W&f0.1) mov (4|M0) r19.0<1>:ud r19.1<1;1,0>:ud {I@1}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r4.3<0;1,0>:ud 16:uw {I@1}
(W&f0.1) jmpi Lstep
// The thread's sums, then threads 0 and 1 add the eight.
(W)     shl (1|M0) r38.0<1>:ud r4.0<0;1,0>:ud 5:w
(W)     add (1|M0) r38.0<1>:ud r38.0<0;1,0>:ud 256:uw {I@1}
(W)     send.slm (1|M0) null r38 r16:1 0x0 0x0200C504 {A@1,$1}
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
(W)     mov (8|M0) r61.0<1>:ud r241.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r60.0<1>:f r240.0<1;1,0>:f r61.0<1;1,0>:f {I@1}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r242.0<1;1,0>:f {F@1}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r243.0<1;1,0>:f {F@1}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r244.0<1;1,0>:f {F@1}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r245.0<1;1,0>:f {F@1}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r246.0<1;1,0>:f {F@1}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r247.0<1;1,0>:f {F@1}
(W)     mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f 0x3C000000:f {F@1}
(W)     mul (8|M0) acc0.0<1>:f r60.0<1;1,0>:f -1.442695e+00:f {A@1}
(W)     mov (1|M0) r66.6<1>:f 0xBF317200:f {I@2}
(W)     rndz (8|M0) r59.0<1>:f acc0.0<1;1,0>:f {F@1}
(W)     cmp (8|M0) (gt)f0.1 null<1>:f r60.0<1;1,0>:f 105.0:f
(W)     mad (8|M0) acc0.0<1>:f -r60.0<1;0>:f r59.0<1;0>:f r66.6<0>:f {F@2}
(W)     mov (1|M0) r66.6<1>:f 0xB5BFBE8E:f
(W)     cmp (8|M0) (lt)f0.0 null<1>:f r60.0<1;1,0>:f -105.0:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r59.0<1;0>:f r66.6<0>:f {F@2}
        sync.nop null {F@1}
(W)     math.exp (8|M0) r61.0<1>:f r59.0<1;1,0>:f {$9}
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
(W)     add (8|M0) r62.0<1>:f r242.0<1;1,0>:f r246.0<1;1,0>:f
(W)     add (8|M0) r64.0<1>:f r241.0<1;1,0>:f r245.0<1;1,0>:f
(W)     add (8|M0) r66.0<1>:f r243.0<1;1,0>:f r247.0<1;1,0>:f
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r62.0<1;1,0>:f {F@3}
(W)     add (8|M0) r64.0<1>:f r64.0<1;1,0>:f r66.0<1;1,0>:f {F@2}
(W)     add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r64.0<1;1,0>:f {F@1}
(W)     mul (8|M0) r68.0<1>:f r60.0<1;1,0>:f 0x3C000000:f {F@1}
(W)     mov (1|M0) r39.0<1>:ud 1024:uw
(W)     send.ugm (1|M0) null r39 r68:1 a0.4 0x2200B504 {ExBSO,A@1,$2}
Ldone:
        sync.allrd null
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
