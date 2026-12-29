// hc_down_verify(x, w, words, scales, y, norms, width, n, rank, scale, epsilon, m): the MTP check's m <= 8 tokens on the
// matrix unit, adding in hc_down_prefill_long's order, so that each token's row has long's bits. x: m residuals of
// [4][width]; y: m rows of n; norms: m rows of 4. Fixed shape: width 2048, rank 256, n 260 or 256, scale 0.25. Words and
// scales are as pack_q8_interleaved gives them.
//
// Grid 20 groups of 16 SIMD8 threads (16 without the gate rows). Group g < 16 has the rank rows 16g..16g+15, group g >= 16 the
// one gate row 256 + (g - 16), all eight lanes alike. Threads 2p and 2p+1 take the channels 1024p..1024p+1023, which is long's
// partial sum p of each row, with eight rows each, one a lane: 8 (2g + (t & 1)) + lane. In a gate group both have the gate row
// and fold block p of every chunk of 256 channels, as long does. A group a gate row, so that the gate rows' bytes are read
// by four Xe cores and not by the one that a 17th group would give them to.
//
// dpasw: a row of its result is a token. Thread 2p converts the tokens 0, 2, 4, 6 (result rows 0-3), thread 2p+1 the tokens
// 1, 3, 5, 7 (rows 4-7), a token past m reading the last one again; both multiply all eight with their own weights. A step
// is two blocks of 32 channels. At the end thread t adds the eight parts of token min(t >> 1, m - 1) for its own rows.
//
// The norms first, token by token: thread t squares stream t >> 2, its 128-channel chunks 4 (t & 3) .. + 3, lane l the values
// 16l..16l+15, in hc_down_decode's order; the sixteen partials of a stream meet in shared local memory and are added in order.
//
// Shared local memory: 0..2047 norm partials [token][chunk][stream], 2048..6143 the sums [result row][t & 1][p][lane].
//
// r4 thread, group, t & 1, step, stream mask, stream base, loop   r5 offsets into x   r6, r7 rows of weights and scales
// r8 steps   r11 token offsets, m - 1, loops over the tokens   r12, r13 one token's norm * 32 and norm per stream
// r14 the step's factor per token   r16..19 norm * 32 [stream][token]   r24..31 sums per result row
// r32..63 FP16 activations, four registers each: values h0, values h1, errors h0, errors h1 of block A (r32..47), then of
// block B (r48..63)   r96..111 dpasw   r120..151 FP16 weights   r152..167 Q8 weights   r168..175 temporaries   r176..183 w
// r200..207 one token's x, r208..215 the next one's   r216..231, r236..251 weights under way. a0.12 norm pointer, a0.13 and
// a0.14 the activations of blocks A and B, a0.15 the token's factor.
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
// a0.0 x, a0.1 w, a0.2 words, a0.3 scales, a0.4 y, a0.5 norms. f1.0: a gate group.
(W)     mov (4|M0) a0.0<1>:ud r2.0<1;1,0>:ud
(W)     mov (2|M0) a0.4<1>:ud r2.4<1;1,0>:ud
(W)     cmp (8|M0) (ge)f1.0 null<1>:ud r4.1<0;1,0>:ud 16:uw {A@1}
(W)     and (1|M0) r4.2<1>:ud r4.0<0;1,0>:ud 1:uw
(W)     add (1|M0) r11.2<1>:ud r3.3<0;1,0>:ud -1:w
(W)     add (1|M0) r11.3<1>:ud r3.3<0;1,0>:ud 1:uw
(W)     shr (1|M0) r11.3<1>:ud r11.3<0;1,0>:ud 1:w {I@1}
// Squares, token by token. r185: the lanes' byte offsets within a token; r186, r187: the first and second eight values of a
// chunk of this token, whose residual starts 32768 bytes after the one before.
(W)     shr (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 2:w
(W)     and (1|M0) r5.1<1>:ud r4.0<0;1,0>:ud 3:uw
(W)     shl (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 13:w {A@1}
(W)     shl (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud 11:w {A@1}
(W)     shl (8|M0) r185.0<1>:ud r1.0<1;1,0>:uw 6:w {A@1}
(W)     add3 (8|M0) r185.0<1>:d r185.0<1;0>:d r5.0<0;0>:d r5.1<0>:d {A@1}
(W)     mov (1|M0) r4.6<1>:ud 0:ud
// A token's four chunks are loaded at once, two messages a chunk: the first and the second eight values, chunk k's into
// r40 + 16k .. r55 + 16k (buffer A, even tokens, $1..$8) or r104 + 16k .. r119 + 16k (buffer B, odd tokens, $9..$15 and $0).
// The next token's are asked for before this one is computed. A chunk's partial goes to r37.k. The sums are in r30, r24,
// r26 and r33, none in the bank of a register their mads read. Token 0's loads first:
(W)     mov (8|M0) r168.0<1>:ud r185.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r169.0<1>:ud r168.0<1;1,0>:ud 32:uw {I@1}
(W)     add (8|M0) r170.0<1>:ud r168.0<1;1,0>:ud 512:uw {I@2}
(W)     add (8|M0) r171.0<1>:ud r169.0<1;1,0>:ud 512:uw {I@2}
(W)     add (8|M0) r172.0<1>:ud r168.0<1;1,0>:ud 1024:uw
(W)     add (8|M0) r173.0<1>:ud r169.0<1;1,0>:ud 1024:uw
(W)     add (8|M0) r174.0<1>:ud r168.0<1;1,0>:ud 1536:uw
(W)     add (8|M0) r175.0<1>:ud r169.0<1;1,0>:ud 1536:uw
(W)     send.ugm (8|M0) r40 r168 null:0 a0.0 0x22804500 {ExBSO,A@1,$1}
(W)     send.ugm (8|M0) r48 r169 null:0 a0.0 0x22804500 {ExBSO,A@1,$2}
(W)     send.ugm (8|M0) r56 r170 null:0 a0.0 0x22804500 {ExBSO,A@1,$3}
(W)     send.ugm (8|M0) r64 r171 null:0 a0.0 0x22804500 {ExBSO,A@1,$4}
(W)     send.ugm (8|M0) r72 r172 null:0 a0.0 0x22804500 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) r80 r173 null:0 a0.0 0x22804500 {ExBSO,A@1,$6}
(W)     send.ugm (8|M0) r88 r174 null:0 a0.0 0x22804500 {ExBSO,A@1,$7}
(W)     send.ugm (8|M0) r96 r175 null:0 a0.0 0x22804500 {ExBSO,A@1,$8}
Ltnorm:
// Token r4.6 is in buffer A. Ask for the next one's, if there is one, into B.
(W)     add (1|M0) r11.6<1>:ud r4.6<0;1,0>:ud 1:uw {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r11.6<0;1,0>:ud r3.3<0;1,0>:ud {I@1}
(W)     shl (1|M0) r11.1<1>:ud r11.6<0;1,0>:ud 15:w
(W)     add (8|M0) r176.0<1>:ud r185.0<1;1,0>:ud r11.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r177.0<1>:ud r176.0<1;1,0>:ud 32:uw {I@1}
(W)     add (8|M0) r178.0<1>:ud r176.0<1;1,0>:ud 512:uw {I@2}
(W)     add (8|M0) r179.0<1>:ud r177.0<1;1,0>:ud 512:uw {I@2}
(W)     add (8|M0) r180.0<1>:ud r176.0<1;1,0>:ud 1024:uw
(W)     add (8|M0) r181.0<1>:ud r177.0<1;1,0>:ud 1024:uw
(W)     add (8|M0) r182.0<1>:ud r176.0<1;1,0>:ud 1536:uw
(W)     add (8|M0) r183.0<1>:ud r177.0<1;1,0>:ud 1536:uw
(W&f0.1) send.ugm (8|M0) r104 r176 null:0 a0.0 0x22804500 {ExBSO,A@1,$9}
(W&f0.1) send.ugm (8|M0) r112 r177 null:0 a0.0 0x22804500 {ExBSO,A@1,$10}
(W&f0.1) send.ugm (8|M0) r120 r178 null:0 a0.0 0x22804500 {ExBSO,A@1,$11}
(W&f0.1) send.ugm (8|M0) r128 r179 null:0 a0.0 0x22804500 {ExBSO,A@1,$12}
(W&f0.1) send.ugm (8|M0) r136 r180 null:0 a0.0 0x22804500 {ExBSO,A@1,$13}
(W&f0.1) send.ugm (8|M0) r144 r181 null:0 a0.0 0x22804500 {ExBSO,A@1,$14}
(W&f0.1) send.ugm (8|M0) r152 r182 null:0 a0.0 0x22804500 {ExBSO,A@1,$15}
(W&f0.1) send.ugm (8|M0) r160 r183 null:0 a0.0 0x22804500 {ExBSO,A@1,$0}
(W)     send.ugm (8|M0) r48 r169 null:0 a0.0 0x22804500 {ExBSO,A@1,$2}
(W)     send.ugm (8|M0) r56 r170 null:0 a0.0 0x22804500 {ExBSO,A@1,$3}
(W)     send.ugm (8|M0) r64 r171 null:0 a0.0 0x22804500 {ExBSO,A@1,$4}
(W)     send.ugm (8|M0) r72 r172 null:0 a0.0 0x22804500 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) r80 r173 null:0 a0.0 0x22804500 {ExBSO,A@1,$6}
(W)     send.ugm (8|M0) r88 r174 null:0 a0.0 0x22804500 {ExBSO,A@1,$7}
(W)     send.ugm (8|M0) r96 r175 null:0 a0.0 0x22804500 {ExBSO,A@1,$8}
// A float4 dot a quarter of the lane's sixteen: the product of component 3, then 2, 1, 0 fused in.
        sync.allwr ($1,$2)
(W)     mul (8|M0) r30.0<1>:f r43.0<1;1,0>:f r43.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r24.0<1>:f r47.0<1;1,0>:f r47.0<1;1,0>:f
(W)     mul (8|M0) r26.0<1>:f r51.0<1;1,0>:f r51.0<1;1,0>:f
(W)     mul (8|M0) r33.0<1>:f r55.0<1;1,0>:f r55.0<1;1,0>:f
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r42.0<1;0>:f r42.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r46.0<1;0>:f r46.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r50.0<1;0>:f r50.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r54.0<1;0>:f r54.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r41.0<1;0>:f r41.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r45.0<1;0>:f r45.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r49.0<1;0>:f r49.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r53.0<1;0>:f r53.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r40.0<1;0>:f r40.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r44.0<1;0>:f r44.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r48.0<1;0>:f r48.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r52.0<1;0>:f r52.0<1>:f {F@4}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r24.0<1;1,0>:f {F@3}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r26.0<1;1,0>:f {F@1}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r33.0<1;1,0>:f {F@1}
// The eight lanes: a_i = l_i + l_(i+4), then (a0 + a2) + (a1 + a3).
(W)     mov (4|M0) r35.0<1>:ud r30.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r34.0<1>:f r30.0<1;1,0>:f r35.0<1;1,0>:f {I@1}
(W)     mov (2|M0) r36.0<1>:ud r34.2<1;1,0>:ud {F@1}
(W)     add (2|M0) r36.0<1>:f r34.0<1;1,0>:f r36.0<1;1,0>:f {I@1}
(W)     add (1|M0) r37.0<1>:f r36.0<0;1,0>:f r36.1<0;1,0>:f {F@1}
        sync.allwr ($3,$4)
(W)     mul (8|M0) r30.0<1>:f r59.0<1;1,0>:f r59.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r24.0<1>:f r63.0<1;1,0>:f r63.0<1;1,0>:f
(W)     mul (8|M0) r26.0<1>:f r67.0<1;1,0>:f r67.0<1;1,0>:f
(W)     mul (8|M0) r33.0<1>:f r71.0<1;1,0>:f r71.0<1;1,0>:f
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r58.0<1;0>:f r58.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r62.0<1;0>:f r62.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r66.0<1;0>:f r66.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r70.0<1;0>:f r70.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r57.0<1;0>:f r57.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r61.0<1;0>:f r61.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r65.0<1;0>:f r65.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r69.0<1;0>:f r69.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r56.0<1;0>:f r56.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r60.0<1;0>:f r60.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r64.0<1;0>:f r64.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r68.0<1;0>:f r68.0<1>:f {F@4}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r24.0<1;1,0>:f {F@3}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r26.0<1;1,0>:f {F@1}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r33.0<1;1,0>:f {F@1}
(W)     mov (4|M0) r35.0<1>:ud r30.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r34.0<1>:f r30.0<1;1,0>:f r35.0<1;1,0>:f {I@1}
(W)     mov (2|M0) r36.0<1>:ud r34.2<1;1,0>:ud {F@1}
(W)     add (2|M0) r36.0<1>:f r34.0<1;1,0>:f r36.0<1;1,0>:f {I@1}
(W)     add (1|M0) r37.1<1>:f r36.0<0;1,0>:f r36.1<0;1,0>:f {F@1}
        sync.allwr ($5,$6)
(W)     mul (8|M0) r30.0<1>:f r75.0<1;1,0>:f r75.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r24.0<1>:f r79.0<1;1,0>:f r79.0<1;1,0>:f
(W)     mul (8|M0) r26.0<1>:f r83.0<1;1,0>:f r83.0<1;1,0>:f
(W)     mul (8|M0) r33.0<1>:f r87.0<1;1,0>:f r87.0<1;1,0>:f
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r74.0<1;0>:f r74.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r78.0<1;0>:f r78.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r82.0<1;0>:f r82.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r86.0<1;0>:f r86.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r73.0<1;0>:f r73.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r77.0<1;0>:f r77.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r81.0<1;0>:f r81.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r85.0<1;0>:f r85.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r72.0<1;0>:f r72.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r76.0<1;0>:f r76.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r80.0<1;0>:f r80.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r84.0<1;0>:f r84.0<1>:f {F@4}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r24.0<1;1,0>:f {F@3}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r26.0<1;1,0>:f {F@1}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r33.0<1;1,0>:f {F@1}
(W)     mov (4|M0) r35.0<1>:ud r30.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r34.0<1>:f r30.0<1;1,0>:f r35.0<1;1,0>:f {I@1}
(W)     mov (2|M0) r36.0<1>:ud r34.2<1;1,0>:ud {F@1}
(W)     add (2|M0) r36.0<1>:f r34.0<1;1,0>:f r36.0<1;1,0>:f {I@1}
(W)     add (1|M0) r37.2<1>:f r36.0<0;1,0>:f r36.1<0;1,0>:f {F@1}
        sync.allwr ($7,$8)
(W)     mul (8|M0) r30.0<1>:f r91.0<1;1,0>:f r91.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r24.0<1>:f r95.0<1;1,0>:f r95.0<1;1,0>:f
(W)     mul (8|M0) r26.0<1>:f r99.0<1;1,0>:f r99.0<1;1,0>:f
(W)     mul (8|M0) r33.0<1>:f r103.0<1;1,0>:f r103.0<1;1,0>:f
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r90.0<1;0>:f r90.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r94.0<1;0>:f r94.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r98.0<1;0>:f r98.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r102.0<1;0>:f r102.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r89.0<1;0>:f r89.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r93.0<1;0>:f r93.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r97.0<1;0>:f r97.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r101.0<1;0>:f r101.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r88.0<1;0>:f r88.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r92.0<1;0>:f r92.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r96.0<1;0>:f r96.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r100.0<1;0>:f r100.0<1>:f {F@4}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r24.0<1;1,0>:f {F@3}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r26.0<1;1,0>:f {F@1}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r33.0<1;1,0>:f {F@1}
(W)     mov (4|M0) r35.0<1>:ud r30.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r34.0<1>:f r30.0<1;1,0>:f r35.0<1;1,0>:f {I@1}
(W)     mov (2|M0) r36.0<1>:ud r34.2<1;1,0>:ud {F@1}
(W)     add (2|M0) r36.0<1>:f r34.0<1;1,0>:f r36.0<1;1,0>:f {I@1}
(W)     add (1|M0) r37.3<1>:f r36.0<0;1,0>:f r36.1<0;1,0>:f {F@1}
// r37's lanes 0-3 hold the partials of the chunks 4 (t & 3) + lane, at (token * 64 + chunk * 4 + stream) dwords.
(W)     shr (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 2:w
(W)     and (1|M0) r5.1<1>:ud r4.0<0;1,0>:ud 3:uw
(W)     shl (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 2:w {A@1}
(W)     shl (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud 6:w {A@1}
(W)     shl (1|M0) r11.1<1>:ud r4.6<0;1,0>:ud 8:w
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r11.1<0;1,0>:ud {A@1}
(W)     shl (8|M0) r38.0<1>:ud r1.0<1;1,0>:uw 4:w {A@1}
(W)     add3 (8|M0) r38.0<1>:d r38.0<1;0>:d r5.0<0;0>:d r5.1<0>:d {A@1}
(W)     cmp (8|M0) (lt)f0.0 null<1>:uw r1.0<1;1,0>:uw 4:uw
(W&f0.0) send.slm (8|M0) null r38 r37:1 0x0 0x02000504 {A@1,$1}
        sync.allrd ($1)
(W)     add (1|M0) r4.6<1>:ud r4.6<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r4.6<0;1,0>:ud r3.3<0;1,0>:ud {I@1}
(W&~f0.0) jmpi Ltnormdone
// Token r4.6 is in buffer B. Ask for the next one's, if there is one, into A.
(W)     add (1|M0) r11.6<1>:ud r4.6<0;1,0>:ud 1:uw {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r11.6<0;1,0>:ud r3.3<0;1,0>:ud {I@1}
(W)     shl (1|M0) r11.1<1>:ud r11.6<0;1,0>:ud 15:w
(W)     add (8|M0) r168.0<1>:ud r185.0<1;1,0>:ud r11.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r169.0<1>:ud r168.0<1;1,0>:ud 32:uw {I@1}
(W)     add (8|M0) r170.0<1>:ud r168.0<1;1,0>:ud 512:uw {I@2}
(W)     add (8|M0) r171.0<1>:ud r169.0<1;1,0>:ud 512:uw {I@2}
(W)     add (8|M0) r172.0<1>:ud r168.0<1;1,0>:ud 1024:uw
(W)     add (8|M0) r173.0<1>:ud r169.0<1;1,0>:ud 1024:uw
(W)     add (8|M0) r174.0<1>:ud r168.0<1;1,0>:ud 1536:uw
(W)     add (8|M0) r175.0<1>:ud r169.0<1;1,0>:ud 1536:uw
(W&f0.1) send.ugm (8|M0) r40 r168 null:0 a0.0 0x22804500 {ExBSO,A@1,$1}
(W&f0.1) send.ugm (8|M0) r48 r169 null:0 a0.0 0x22804500 {ExBSO,A@1,$2}
(W&f0.1) send.ugm (8|M0) r56 r170 null:0 a0.0 0x22804500 {ExBSO,A@1,$3}
(W&f0.1) send.ugm (8|M0) r64 r171 null:0 a0.0 0x22804500 {ExBSO,A@1,$4}
(W&f0.1) send.ugm (8|M0) r72 r172 null:0 a0.0 0x22804500 {ExBSO,A@1,$5}
(W&f0.1) send.ugm (8|M0) r80 r173 null:0 a0.0 0x22804500 {ExBSO,A@1,$6}
(W&f0.1) send.ugm (8|M0) r88 r174 null:0 a0.0 0x22804500 {ExBSO,A@1,$7}
(W&f0.1) send.ugm (8|M0) r96 r175 null:0 a0.0 0x22804500 {ExBSO,A@1,$8}
        sync.allwr ($9,$10)
(W)     mul (8|M0) r30.0<1>:f r107.0<1;1,0>:f r107.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r24.0<1>:f r111.0<1;1,0>:f r111.0<1;1,0>:f
(W)     mul (8|M0) r26.0<1>:f r115.0<1;1,0>:f r115.0<1;1,0>:f
(W)     mul (8|M0) r33.0<1>:f r119.0<1;1,0>:f r119.0<1;1,0>:f
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r106.0<1;0>:f r106.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r110.0<1;0>:f r110.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r114.0<1;0>:f r114.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r118.0<1;0>:f r118.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r105.0<1;0>:f r105.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r109.0<1;0>:f r109.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r113.0<1;0>:f r113.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r117.0<1;0>:f r117.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r104.0<1;0>:f r104.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r108.0<1;0>:f r108.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r112.0<1;0>:f r112.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r116.0<1;0>:f r116.0<1>:f {F@4}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r24.0<1;1,0>:f {F@3}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r26.0<1;1,0>:f {F@1}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r33.0<1;1,0>:f {F@1}
(W)     mov (4|M0) r35.0<1>:ud r30.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r34.0<1>:f r30.0<1;1,0>:f r35.0<1;1,0>:f {I@1}
(W)     mov (2|M0) r36.0<1>:ud r34.2<1;1,0>:ud {F@1}
(W)     add (2|M0) r36.0<1>:f r34.0<1;1,0>:f r36.0<1;1,0>:f {I@1}
(W)     add (1|M0) r37.0<1>:f r36.0<0;1,0>:f r36.1<0;1,0>:f {F@1}
        sync.allwr ($11,$12)
(W)     mul (8|M0) r30.0<1>:f r123.0<1;1,0>:f r123.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r24.0<1>:f r127.0<1;1,0>:f r127.0<1;1,0>:f
(W)     mul (8|M0) r26.0<1>:f r131.0<1;1,0>:f r131.0<1;1,0>:f
(W)     mul (8|M0) r33.0<1>:f r135.0<1;1,0>:f r135.0<1;1,0>:f
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r122.0<1;0>:f r122.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r126.0<1;0>:f r126.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r130.0<1;0>:f r130.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r134.0<1;0>:f r134.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r121.0<1;0>:f r121.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r125.0<1;0>:f r125.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r129.0<1;0>:f r129.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r133.0<1;0>:f r133.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r120.0<1;0>:f r120.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r124.0<1;0>:f r124.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r128.0<1;0>:f r128.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r132.0<1;0>:f r132.0<1>:f {F@4}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r24.0<1;1,0>:f {F@3}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r26.0<1;1,0>:f {F@1}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r33.0<1;1,0>:f {F@1}
(W)     mov (4|M0) r35.0<1>:ud r30.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r34.0<1>:f r30.0<1;1,0>:f r35.0<1;1,0>:f {I@1}
(W)     mov (2|M0) r36.0<1>:ud r34.2<1;1,0>:ud {F@1}
(W)     add (2|M0) r36.0<1>:f r34.0<1;1,0>:f r36.0<1;1,0>:f {I@1}
(W)     add (1|M0) r37.1<1>:f r36.0<0;1,0>:f r36.1<0;1,0>:f {F@1}
        sync.allwr ($13,$14)
(W)     mul (8|M0) r30.0<1>:f r139.0<1;1,0>:f r139.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r24.0<1>:f r143.0<1;1,0>:f r143.0<1;1,0>:f
(W)     mul (8|M0) r26.0<1>:f r147.0<1;1,0>:f r147.0<1;1,0>:f
(W)     mul (8|M0) r33.0<1>:f r151.0<1;1,0>:f r151.0<1;1,0>:f
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r138.0<1;0>:f r138.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r142.0<1;0>:f r142.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r146.0<1;0>:f r146.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r150.0<1;0>:f r150.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r137.0<1;0>:f r137.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r141.0<1;0>:f r141.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r145.0<1;0>:f r145.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r149.0<1;0>:f r149.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r136.0<1;0>:f r136.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r140.0<1;0>:f r140.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r144.0<1;0>:f r144.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r148.0<1;0>:f r148.0<1>:f {F@4}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r24.0<1;1,0>:f {F@3}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r26.0<1;1,0>:f {F@1}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r33.0<1;1,0>:f {F@1}
(W)     mov (4|M0) r35.0<1>:ud r30.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r34.0<1>:f r30.0<1;1,0>:f r35.0<1;1,0>:f {I@1}
(W)     mov (2|M0) r36.0<1>:ud r34.2<1;1,0>:ud {F@1}
(W)     add (2|M0) r36.0<1>:f r34.0<1;1,0>:f r36.0<1;1,0>:f {I@1}
(W)     add (1|M0) r37.2<1>:f r36.0<0;1,0>:f r36.1<0;1,0>:f {F@1}
        sync.allwr ($15,$0)
(W)     mul (8|M0) r30.0<1>:f r155.0<1;1,0>:f r155.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r24.0<1>:f r159.0<1;1,0>:f r159.0<1;1,0>:f
(W)     mul (8|M0) r26.0<1>:f r163.0<1;1,0>:f r163.0<1;1,0>:f
(W)     mul (8|M0) r33.0<1>:f r167.0<1;1,0>:f r167.0<1;1,0>:f
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r154.0<1;0>:f r154.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r158.0<1;0>:f r158.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r162.0<1;0>:f r162.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r166.0<1;0>:f r166.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r153.0<1;0>:f r153.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r157.0<1;0>:f r157.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r161.0<1;0>:f r161.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r165.0<1;0>:f r165.0<1>:f {F@4}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r152.0<1;0>:f r152.0<1>:f {F@4}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r156.0<1;0>:f r156.0<1>:f {F@4}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r160.0<1;0>:f r160.0<1>:f {F@4}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r164.0<1;0>:f r164.0<1>:f {F@4}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r24.0<1;1,0>:f {F@3}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r26.0<1;1,0>:f {F@1}
(W)     add (8|M0) r30.0<1>:f r30.0<1;1,0>:f r33.0<1;1,0>:f {F@1}
(W)     mov (4|M0) r35.0<1>:ud r30.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r34.0<1>:f r30.0<1;1,0>:f r35.0<1;1,0>:f {I@1}
(W)     mov (2|M0) r36.0<1>:ud r34.2<1;1,0>:ud {F@1}
(W)     add (2|M0) r36.0<1>:f r34.0<1;1,0>:f r36.0<1;1,0>:f {I@1}
(W)     add (1|M0) r37.3<1>:f r36.0<0;1,0>:f r36.1<0;1,0>:f {F@1}
(W)     shr (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 2:w
(W)     and (1|M0) r5.1<1>:ud r4.0<0;1,0>:ud 3:uw
(W)     shl (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 2:w {A@1}
(W)     shl (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud 6:w {A@1}
(W)     shl (1|M0) r11.1<1>:ud r4.6<0;1,0>:ud 8:w
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r11.1<0;1,0>:ud {A@1}
(W)     shl (8|M0) r38.0<1>:ud r1.0<1;1,0>:uw 4:w {A@1}
(W)     add3 (8|M0) r38.0<1>:d r38.0<1;0>:d r5.0<0;0>:d r5.1<0>:d {A@1}
(W)     cmp (8|M0) (lt)f0.0 null<1>:uw r1.0<1;1,0>:uw 4:uw
(W&f0.0) send.slm (8|M0) null r38 r37:1 0x0 0x02000504 {A@1,$9}
        sync.allrd ($9)
(W)     add (1|M0) r4.6<1>:ud r4.6<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r4.6<0;1,0>:ud r3.3<0;1,0>:ud {I@1}
(W&f0.0) jmpi Ltnorm
Ltnormdone:
// No load is left open: a next token's loads are sent only when that token is computed too, and each is waited for there.
        sync.allwr null
(W)     send.slm (1|M0) r184 r255 null:0 0x0 0x0210001F {A@1,$13}
(W)     mov (8|M0) null<1>:ud r184.0<1;1,0>:ud {$13.dst}
(W)     send.gtwy (1|M0) null r254 null:0 0x0 0x02000004 {A@1,$14}
(W)     sync.bar null
// Per token all 64 partials, each stream's sixteen added in chunk order, four streams side by side. f0.1: group 0's first
// pair, which stores the norms.
(W)     cmp (1|M0) (eq)f0.1 null<1>:ud r4.1<0;1,0>:ud 0:uw
(W&f0.1) cmp (1|M0) (lt)f0.1 null<1>:ud r4.0<0;1,0>:ud 2:uw {A@1}
(W)     mov (1|M0) r4.6<1>:ud 0:ud
Ltsum:
(W)     shl (1|M0) r40.0<1>:ud r4.6<0;1,0>:ud 8:w {A@1}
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
(W)     mul (4|M0) r12.0<1>:f r13.0<1;1,0>:f 32.0:f {A@1}
// k = 32 r goes to r16 + stream, this token's element.
(W)     shl (1|M0) r11.1<1>:ud r4.6<0;1,0>:ud 2:w
(W)     add (1|M0) a0.12<1>:uw r11.2<0;1,0>:uw 512:uw {I@1}
(W)     mov (1|M0) r[a0.12]<1>:f r12.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r[a0.12,32]<1>:f r12.1<0;1,0>:f
(W)     mov (1|M0) r[a0.12,64]<1>:f r12.2<0;1,0>:f
(W)     mov (1|M0) r[a0.12,96]<1>:f r12.3<0;1,0>:f
(W)     shl (1|M0) r39.0<1>:ud r4.6<0;1,0>:ud 4:w {A@1}
(W&f0.1) send.ugm (1|M0) null r39 r13:1 a0.5 0x2200B504 {ExBSO,A@1,$2}
        sync.allrd ($2)
(W)     add (1|M0) r4.6<1>:ud r4.6<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r4.6<0;1,0>:ud r3.3<0;1,0>:ud {I@1}
(W&f0.0) jmpi Ltsum
// The step's channels, p = t >> 1: block A from r10.0, block B r8.0 channels further, the next step r8.1 further.
// Rank: A = 1024p + 64i, B = A + 32. Gate: A = 512i + 32p, B = A + 256. The stream is ((i & mask) + base) >> 2.
(W)     mov (1|M0) r4.3<1>:ud 0:ud
(W)     mov (1|M0) r4.4<1>:ud 0:ud
(W)     and (1|M0) r4.5<1>:ud r4.0<0;1,0>:ud 0xC:uw
(W&f1.0) mov (1|M0) r4.4<1>:ud 15:uw {A@1}
(W&f1.0) mov (1|M0) r4.5<1>:ud 0:ud
(W)     shr (1|M0) r10.5<1>:ud r4.0<0;1,0>:ud 1:w
(W)     shl (1|M0) r10.0<1>:ud r10.5<0;1,0>:ud 10:w {I@1}
(W&f1.0) shl (1|M0) r10.0<1>:ud r10.5<0;1,0>:ud 5:w {A@1}
// r8.0, r8.1 are channels. r8.2, r8.3: the same two distances in the scales; r8.4, r8.5: in the weights.
(W)     mov (1|M0) r8.0<1>:ud 32:uw
(W)     mov (1|M0) r8.1<1>:ud 64:uw
(W)     mov (1|M0) r8.2<1>:ud 2:uw
(W)     mov (1|M0) r8.3<1>:ud 4:uw
(W)     mov (1|M0) r8.4<1>:ud 256:uw
(W)     mov (1|M0) r8.5<1>:ud 512:uw
(W&f1.0) mov (1|M0) r8.0<1>:ud 256:uw {A@1}
(W&f1.0) mov (1|M0) r8.1<1>:ud 512:uw
(W&f1.0) mov (1|M0) r8.2<1>:ud 16:uw
(W&f1.0) mov (1|M0) r8.3<1>:ud 32:uw
(W&f1.0) mov (1|M0) r8.4<1>:ud 1024:uw
(W&f1.0) mov (1|M0) r8.5<1>:ud 2048:uw
(W)     shl (1|M0) r5.0<1>:ud r10.0<0;1,0>:ud 2:w {A@1}
(W)     shl (1|M0) r5.1<1>:ud r8.0<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r5.0<0;1,0>:ud {A@1}
(W)     shl (1|M0) r5.2<1>:ud r8.1<0;1,0>:ud 2:w {A@1}
// Interleaved weights: rows 8h..8h+7 take turns every 32 bytes (the gate rows 256..259 every 128); the scales lie as before,
// 512 bytes a row. Lane l's row is 8h + l with h = 2g + (t & 1), or gate row g & 3 with h = 32 (g & 3 for the lane).
// r6 = h * 65536 + channel * 8 + lane * 32 (gate: channel * 4), r7 = h * 4096 + lane * 512 + channel / 16.
(W)     add (1|M0) r10.5<1>:ud r4.1<0;1,0>:ud r4.1<0;1,0>:ud
(W)     add (1|M0) r10.5<1>:ud r10.5<0;1,0>:ud r4.2<0;1,0>:ud {I@1}
(W&f1.0) mov (1|M0) r10.5<1>:ud 32:uw {A@1}
(W)     mov (8|M0) r9.0<1>:ud r1.0<1;1,0>:uw {A@1}
(W&f1.0) and (8|M0) r9.0<1>:ud r4.1<0;1,0>:ud 3:uw {A@1}
(W)     shl (1|M0) r10.1<1>:ud r10.5<0;1,0>:ud 16:w {A@1}
(W)     shl (1|M0) r10.2<1>:ud r10.0<0;1,0>:ud 3:w
(W&f1.0) shl (1|M0) r10.2<1>:ud r10.0<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r10.2<0;1,0>:ud {A@1}
(W)     shl (8|M0) r6.0<1>:ud r9.0<1;1,0>:ud 5:w {A@1}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r10.1<0;1,0>:ud {A@1}
(W)     shl (1|M0) r10.1<1>:ud r10.5<0;1,0>:ud 12:w
(W)     shr (1|M0) r10.2<1>:ud r10.0<0;1,0>:ud 4:w
(W)     add (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r10.2<0;1,0>:ud {A@1}
(W)     shl (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 9:w {A@1}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r10.1<0;1,0>:ud {A@1}
// Unpacking: byte pairs with 0x80 flipped in the mantissa of 1536 read 1664 + weight.
(W)     mov (1|M0) r15.0<1>:ud 0x00FF00FF:ud
(W)     mov (1|M0) r15.1<1>:ud 0x66806680:ud
(W)     mov (16|M0) r24.0<1>:f 0.0:f
(W)     mov (16|M0) r26.0<1>:f 0.0:f
(W)     mov (16|M0) r28.0<1>:f 0.0:f
(W)     mov (16|M0) r30.0<1>:f 0.0:f
// First loads: w, the first token's x, weights and scales of both blocks.
(W)     mov (8|M0) r186.0<1>:ud r7.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r187.0<1>:ud r7.0<1;1,0>:ud r8.2<0;1,0>:ud
(W)     mov (8|M0) r188.0<1>:ud r6.0<1;1,0>:ud
(W)     add (8|M0) r189.0<1>:ud r6.0<1;1,0>:ud r8.4<0;1,0>:ud
(W)     mov (1|M0) r190.0<1>:ud r5.0<0;1,0>:ud
(W)     mov (1|M0) r191.0<1>:ud r5.1<0;1,0>:ud
// r11.4: the byte offset of this thread's first token, min(t & 1, m - 1).
(W)     sel (1|M0) (lt)f0.0 r11.4<1>:ud r4.2<0;1,0>:ud r11.2<0;1,0>:ud {A@1}
(W)     shl (1|M0) r11.4<1>:ud r11.4<0;1,0>:ud 15:w {I@1}
(W)     add (1|M0) r194.0<1>:ud r190.0<0;1,0>:ud r11.4<0;1,0>:ud {I@1}
(W)     add (1|M0) r195.0<1>:ud r191.0<0;1,0>:ud r11.4<0;1,0>:ud {I@2}
(W)     send.ugm (1|M0) r208 r194 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) r212 r195 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) r176 r190 null:0 a0.1 0x2240E500 {ExBSO,A@1,$3}
(W)     send.ugm (1|M0) r180 r191 null:0 a0.1 0x2240E500 {ExBSO,A@1,$4}
(W)     send.ugm (8|M0) r216 r188 null:0 a0.2 0x22804500 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) r224 r189 null:0 a0.2 0x22804500 {ExBSO,A@1,$6}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r8.5<0;1,0>:ud
(W)     mov (8|M0) r192.0<1>:ud r6.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r193.0<1>:ud r6.0<1;1,0>:ud r8.4<0;1,0>:ud {I@2}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r8.5<0;1,0>:ud
(W)     send.ugm (8|M0) r236 r192 null:0 a0.2 0x22804500 {ExBSO,A@1,$11}
(W)     send.ugm (8|M0) r244 r193 null:0 a0.2 0x22804500 {ExBSO,A@1,$12}
(W)     send.ugm (8|M0) r232 r186 null:0 a0.3 0x22100B00 {ExBSO,A@1,$7}
(W)     send.ugm (8|M0) r233 r187 null:0 a0.3 0x22100B00 {ExBSO,A@1,$8}
Lstep:
// The factor of this step's stream for each token: r14 = r16 + stream.
(W)     and (1|M0) r10.3<1>:ud r4.3<0;1,0>:ud r4.4<0;1,0>:ud
(W)     add (1|M0) r10.3<1>:ud r10.3<0;1,0>:ud r4.5<0;1,0>:ud {I@1}
(W)     shr (1|M0) r10.3<1>:ud r10.3<0;1,0>:ud 2:w {I@1}
(W)     shl (1|M0) r10.3<1>:ud r10.3<0;1,0>:ud 5:w {I@1}
(W)     add (1|M0) a0.12<1>:uw r10.6<0;1,0>:uw 512:uw {I@1}
(W)     mov (8|M0) r14.0<1>:f r[a0.12]<1;1,0>:f {A@1}
// r5.6, r5.7: where the first token's x of the next step lies; after the last step, of this one, which is in range.
(W)     add (1|M0) r5.6<1>:ud r5.0<0;1,0>:ud r11.4<0;1,0>:ud
(W)     add (1|M0) r5.7<1>:ud r5.1<0;1,0>:ud r11.4<0;1,0>:ud
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r4.3<0;1,0>:ud 15:uw
(W&f0.1) add (1|M0) r5.6<1>:ud r5.6<0;1,0>:ud r5.2<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r5.7<1>:ud r5.7<0;1,0>:ud r5.2<0;1,0>:ud
        sync.allwr ($1,$2,$3,$4)
// a = (x * w) * factor, its FP16 value and FP16 rounding error, as long converts: a round converts both blocks of one of the
// thread's tokens. A, B, C, D are a block's channels 0-7, 8-15, 16-23 and 24-31; a dword d of a dpas row holds the channels
// d and 16 + d. A token's four registers go to four register sets, 128 bytes apart around a0.13 (block A) and a0.14 (B):
// values h0 (A, C), values h1 (B, D), errors h0, errors h1.
(W)     mov (1|M0) r4.6<1>:ud 0:ud
(W)     mov (1|M0) a0.13<1>:uw 1280:uw
(W)     mov (1|M0) a0.14<1>:uw 1792:uw
Ltoken:
        sync.allwr ($1,$2)
(W)     mov (16|M0) r200.0<1>:ud r208.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r202.0<1>:ud r210.0<1;1,0>:ud
(W)     mov (16|M0) r204.0<1>:ud r212.0<1;1,0>:ud
(W)     mov (16|M0) r206.0<1>:ud r214.0<1;1,0>:ud
// This round's token is min(2i + (t & 1), m - 1): ask for the next one's x and point at this one's factor.
(W)     add (1|M0) r11.0<1>:ud r4.6<0;1,0>:ud r4.6<0;1,0>:ud
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r4.2<0;1,0>:ud {I@1}
(W)     add (1|M0) r11.5<1>:ud r11.0<0;1,0>:ud 2:uw {I@1}
(W)     sel (1|M0) (lt)f0.0 r11.0<1>:ud r11.0<0;1,0>:ud r11.2<0;1,0>:ud {I@2}
(W)     sel (1|M0) (lt)f0.0 r11.5<1>:ud r11.5<0;1,0>:ud r11.2<0;1,0>:ud {I@2}
(W)     shl (1|M0) r11.1<1>:ud r11.0<0;1,0>:ud 2:w {I@2}
(W)     shl (1|M0) r11.5<1>:ud r11.5<0;1,0>:ud 15:w {I@2}
(W)     add (1|M0) a0.15<1>:uw r11.2<0;1,0>:uw 448:uw {I@2}
(W)     add (1|M0) r194.0<1>:ud r5.0<0;1,0>:ud r11.5<0;1,0>:ud {I@2}
(W)     add (1|M0) r195.0<1>:ud r5.1<0;1,0>:ud r11.5<0;1,0>:ud {I@3}
// After the last round comes the first token of the next step.
(W)     add (1|M0) r11.6<1>:ud r4.6<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r11.6<0;1,0>:ud r11.3<0;1,0>:ud {I@1}
(W&~f0.1) mov (1|M0) r194.0<1>:ud r5.6<0;1,0>:ud {I@1}
(W&~f0.1) mov (1|M0) r195.0<1>:ud r5.7<0;1,0>:ud
(W)     send.ugm (1|M0) r208 r194 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) r212 r195 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
// Block A.
(W)     mul (8|M0) r200.0<1>:f r200.0<1;1,0>:f r176.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r201.0<1>:f r201.0<1;1,0>:f r177.0<1;1,0>:f
(W)     mul (8|M0) r202.0<1>:f r202.0<1;1,0>:f r178.0<1;1,0>:f
(W)     mul (8|M0) r203.0<1>:f r203.0<1;1,0>:f r179.0<1;1,0>:f
(W)     mul (8|M0) r200.0<1>:f r200.0<1;1,0>:f r[a0.15]<0;1,0>:f {A@1}
(W)     mul (8|M0) r201.0<1>:f r201.0<1;1,0>:f r[a0.15]<0;1,0>:f
(W)     mul (8|M0) r202.0<1>:f r202.0<1;1,0>:f r[a0.15]<0;1,0>:f
(W)     mul (8|M0) r203.0<1>:f r203.0<1;1,0>:f r[a0.15]<0;1,0>:f
(W)     mov (8|M0) r168.0<2>:hf r200.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r169.0<2>:hf r201.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r170.0<2>:hf r202.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r171.0<2>:hf r203.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r172.0<1>:f r168.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r173.0<1>:f r169.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r174.0<1>:f r170.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r175.0<1>:f r171.0<2;1,0>:hf {F@4}
(W)     add (8|M0) r200.0<1>:f r200.0<1;1,0>:f -r172.0<1;1,0>:f {F@4}
(W)     add (8|M0) r201.0<1>:f r201.0<1;1,0>:f -r173.0<1;1,0>:f {F@4}
(W)     add (8|M0) r202.0<1>:f r202.0<1;1,0>:f -r174.0<1;1,0>:f {F@4}
(W)     add (8|M0) r203.0<1>:f r203.0<1;1,0>:f -r175.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r[a0.13,-256]<2>:uw r168.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r[a0.13,-254]<2>:uw r170.0<2;1,0>:uw
(W)     mov (8|M0) r[a0.13,-128]<2>:uw r169.0<2;1,0>:uw
(W)     mov (8|M0) r[a0.13,-126]<2>:uw r171.0<2;1,0>:uw
(W)     mov (8|M0) r168.0<2>:hf r200.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r169.0<2>:hf r201.0<1;1,0>:f
(W)     mov (8|M0) r170.0<2>:hf r202.0<1;1,0>:f
(W)     mov (8|M0) r171.0<2>:hf r203.0<1;1,0>:f
(W)     mov (8|M0) r[a0.13]<2>:uw r168.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r[a0.13,2]<2>:uw r170.0<2;1,0>:uw
(W)     mov (8|M0) r[a0.13,128]<2>:uw r169.0<2;1,0>:uw
(W)     mov (8|M0) r[a0.13,130]<2>:uw r171.0<2;1,0>:uw
// Block B.
(W)     mul (8|M0) r204.0<1>:f r204.0<1;1,0>:f r180.0<1;1,0>:f {A@1}
(W)     mul (8|M0) r205.0<1>:f r205.0<1;1,0>:f r181.0<1;1,0>:f
(W)     mul (8|M0) r206.0<1>:f r206.0<1;1,0>:f r182.0<1;1,0>:f
(W)     mul (8|M0) r207.0<1>:f r207.0<1;1,0>:f r183.0<1;1,0>:f
(W)     mul (8|M0) r204.0<1>:f r204.0<1;1,0>:f r[a0.15]<0;1,0>:f {F@4}
(W)     mul (8|M0) r205.0<1>:f r205.0<1;1,0>:f r[a0.15]<0;1,0>:f {F@4}
(W)     mul (8|M0) r206.0<1>:f r206.0<1;1,0>:f r[a0.15]<0;1,0>:f {F@4}
(W)     mul (8|M0) r207.0<1>:f r207.0<1;1,0>:f r[a0.15]<0;1,0>:f {F@4}
(W)     mov (8|M0) r168.0<2>:hf r204.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r169.0<2>:hf r205.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r170.0<2>:hf r206.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r171.0<2>:hf r207.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r174.0<1>:f r168.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r175.0<1>:f r169.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r172.0<1>:f r170.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r173.0<1>:f r171.0<2;1,0>:hf {F@4}
(W)     add (8|M0) r204.0<1>:f r204.0<1;1,0>:f -r174.0<1;1,0>:f {F@4}
(W)     add (8|M0) r205.0<1>:f r205.0<1;1,0>:f -r175.0<1;1,0>:f {F@4}
(W)     add (8|M0) r206.0<1>:f r206.0<1;1,0>:f -r172.0<1;1,0>:f {F@4}
(W)     add (8|M0) r207.0<1>:f r207.0<1;1,0>:f -r173.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r[a0.14,-256]<2>:uw r168.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r[a0.14,-254]<2>:uw r170.0<2;1,0>:uw
(W)     mov (8|M0) r[a0.14,-128]<2>:uw r169.0<2;1,0>:uw
(W)     mov (8|M0) r[a0.14,-126]<2>:uw r171.0<2;1,0>:uw
(W)     mov (8|M0) r168.0<2>:hf r204.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r169.0<2>:hf r205.0<1;1,0>:f
(W)     mov (8|M0) r170.0<2>:hf r206.0<1;1,0>:f
(W)     mov (8|M0) r171.0<2>:hf r207.0<1;1,0>:f
(W)     mov (8|M0) r[a0.14]<2>:uw r168.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r[a0.14,2]<2>:uw r170.0<2;1,0>:uw
(W)     mov (8|M0) r[a0.14,128]<2>:uw r169.0<2;1,0>:uw
(W)     mov (8|M0) r[a0.14,130]<2>:uw r171.0<2;1,0>:uw
(W)     add (1|M0) a0.13<1>:uw a0.13<0;1,0>:uw 32:uw {A@1}
(W)     add (1|M0) a0.14<1>:uw a0.14<0;1,0>:uw 32:uw
(W)     add (1|M0) r4.6<1>:ud r4.6<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r4.6<0;1,0>:ud r11.3<0;1,0>:ud {I@1}
(W&f0.0) jmpi Ltoken
// This step's weights have been waiting in r216 (even steps) or r236 (odd steps). Copy them to r152 and ask for the weights two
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
(W)     mov (16|M0) r152.0<1>:ud r236.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r154.0<1>:ud r238.0<1;1,0>:ud
(W)     mov (16|M0) r156.0<1>:ud r240.0<1;1,0>:ud
(W)     mov (16|M0) r158.0<1>:ud r242.0<1;1,0>:ud
(W)     mov (16|M0) r160.0<1>:ud r244.0<1;1,0>:ud
(W)     mov (16|M0) r162.0<1>:ud r246.0<1;1,0>:ud
(W)     mov (16|M0) r164.0<1>:ud r248.0<1;1,0>:ud
(W)     mov (16|M0) r166.0<1>:ud r250.0<1;1,0>:ud
(W)     mov (8|M0) r192.0<1>:ud r6.0<1;1,0>:ud
(W)     add (8|M0) r193.0<1>:ud r6.0<1;1,0>:ud r8.4<0;1,0>:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r8.5<0;1,0>:ud
(W&f0.0) send.ugm (8|M0) r236 r192 null:0 a0.2 0x22804500 {ExBSO,A@1,$11}
(W&f0.0) send.ugm (8|M0) r244 r193 null:0 a0.2 0x22804500 {ExBSO,A@1,$12}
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
// The next step's w, unless this is the last: its registers are free now.
(W)     cmp (8|M0) (lt)f0.0 null<1>:ud r4.3<0;1,0>:ud 15:uw
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.2<0;1,0>:ud
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r5.2<0;1,0>:ud
(W)     mov (1|M0) r190.0<1>:ud r5.0<0;1,0>:ud {I@2}
(W)     mov (1|M0) r191.0<1>:ud r5.1<0;1,0>:ud {I@2}
(W&f0.0) send.ugm (1|M0) r176 r190 null:0 a0.1 0x2240E500 {ExBSO,A@1,$3}
(W&f0.0) send.ugm (1|M0) r180 r191 null:0 a0.1 0x2240E500 {ExBSO,A@1,$4}
// The rounding errors go first, as in long. Two chains, one a block, take turns.
        sync.nop null {A@1}
        dpasw.8x8 (8|M0) r96:f null:f r120:hf r40.0:hf {$9}
        dpasw.8x8 (8|M0) r104:f null:f r136:hf r56.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r96:f r96:f r128:hf r44.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r104:f r104:f r144:hf r60.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r96:f r96:f r120:hf r32.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r104:f r104:f r136:hf r48.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r96:f r96:f r128:hf r36.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r104:f r104:f r144:hf r52.0:hf {$10}
// A block's factor lies in an even and an odd register of its own bank (A: r112, r113, B: r114, r115). A mad takes the one
// of the other parity than its sum and its dpas row, so that its three registers are never of one parity.
        sync.allwr ($7,$8)
(W)     mov (8|M0) r112.0<1>:f r232.0<2;1,0>:hf {A@1}
(W)     mov (8|M0) r113.0<1>:f r232.0<2;1,0>:hf
(W)     mov (8|M0) r114.0<1>:f r233.0<2;1,0>:hf
(W)     mov (8|M0) r115.0<1>:f r233.0<2;1,0>:hf
        sync.nop null {$9.dst}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r96.0<1;0>:f r113.0<1>:f {F@1}
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r97.0<1;0>:f r112.0<1>:f
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r98.0<1;0>:f r113.0<1>:f
(W)     mad (8|M0) r27.0<1>:f r27.0<1;0>:f r99.0<1;0>:f r112.0<1>:f
(W)     mad (8|M0) r28.0<1>:f r28.0<1;0>:f r100.0<1;0>:f r113.0<1>:f
(W)     mad (8|M0) r29.0<1>:f r29.0<1;0>:f r101.0<1;0>:f r112.0<1>:f
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r102.0<1;0>:f r113.0<1>:f
(W)     mad (8|M0) r31.0<1>:f r31.0<1;0>:f r103.0<1;0>:f r112.0<1>:f
        sync.nop null {$10.dst}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r104.0<1;0>:f r115.0<1>:f {F@1}
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r105.0<1;0>:f r114.0<1>:f
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r106.0<1;0>:f r115.0<1>:f
(W)     mad (8|M0) r27.0<1>:f r27.0<1;0>:f r107.0<1;0>:f r114.0<1>:f
(W)     mad (8|M0) r28.0<1>:f r28.0<1;0>:f r108.0<1;0>:f r115.0<1>:f
(W)     mad (8|M0) r29.0<1>:f r29.0<1;0>:f r109.0<1;0>:f r114.0<1>:f
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r110.0<1;0>:f r115.0<1>:f
(W)     mad (8|M0) r31.0<1>:f r31.0<1;0>:f r111.0<1;0>:f r114.0<1>:f
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r8.3<0;1,0>:ud
(W)     mov (8|M0) r186.0<1>:ud r7.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r187.0<1>:ud r7.0<1;1,0>:ud r8.2<0;1,0>:ud {I@2}
(W&f0.0) send.ugm (8|M0) r232 r186 null:0 a0.3 0x22100B00 {ExBSO,A@1,$7}
(W&f0.0) send.ugm (8|M0) r233 r187 null:0 a0.3 0x22100B00 {ExBSO,A@1,$8}
(W)     add (1|M0) r4.3<1>:ud r4.3<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r4.3<0;1,0>:ud 16:uw {I@1}
(W&f0.1) jmpi Lstep
// The thread's sums, a result row a message: [row][t & 1][p][lane] from 2048.
        sync.allwr ($1,$2)
(W)     shr (1|M0) r10.4<1>:ud r4.0<0;1,0>:ud 1:w
(W)     shl (1|M0) r10.4<1>:ud r10.4<0;1,0>:ud 5:w {I@1}
(W)     shl (1|M0) r10.5<1>:ud r4.2<0;1,0>:ud 8:w
(W)     add (1|M0) r10.4<1>:ud r10.4<0;1,0>:ud r10.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r10.4<1>:ud r10.4<0;1,0>:ud 2048:uw {I@1}
(W)     shl (8|M0) r32.0<1>:ud r1.0<1;1,0>:uw 2:w
(W)     add (8|M0) r32.0<1>:ud r32.0<1;1,0>:ud r10.4<0;1,0>:ud {I@1}
(W)     add (8|M0) r33.0<1>:ud r32.0<1;1,0>:ud 512:uw {I@1}
(W)     add (8|M0) r34.0<1>:ud r33.0<1;1,0>:ud 512:uw {I@1}
(W)     add (8|M0) r35.0<1>:ud r34.0<1;1,0>:ud 512:uw {I@1}
(W)     add (8|M0) r36.0<1>:ud r35.0<1;1,0>:ud 512:uw {I@1}
(W)     add (8|M0) r37.0<1>:ud r36.0<1;1,0>:ud 512:uw {I@1}
(W)     add (8|M0) r38.0<1>:ud r37.0<1;1,0>:ud 512:uw {I@1}
(W)     add (8|M0) r39.0<1>:ud r38.0<1;1,0>:ud 512:uw {I@1}
(W)     send.slm (8|M0) null r32 r24:1 0x0 0x02000504 {A@1,$1}
(W)     send.slm (8|M0) null r33 r25:1 0x0 0x02000504 {A@1,$2}
(W)     send.slm (8|M0) null r34 r26:1 0x0 0x02000504 {A@1,$3}
(W)     send.slm (8|M0) null r35 r27:1 0x0 0x02000504 {A@1,$4}
(W)     send.slm (8|M0) null r36 r28:1 0x0 0x02000504 {A@1,$5}
(W)     send.slm (8|M0) null r37 r29:1 0x0 0x02000504 {A@1,$6}
(W)     send.slm (8|M0) null r38 r30:1 0x0 0x02000504 {A@1,$7}
(W)     send.slm (8|M0) null r39 r31:1 0x0 0x02000504 {A@1,$8}
        sync.allrd null
(W)     send.slm (1|M0) r184 r255 null:0 0x0 0x0210001F {A@1,$13}
(W)     mov (8|M0) null<1>:ud r184.0<1;1,0>:ud {$13.dst}
(W)     send.gtwy (1|M0) null r254 null:0 0x0 0x02000004 {A@1,$14}
(W)     sync.bar null
// Thread t: token tau = min(t >> 1, m - 1) is result row k = 4 (tau & 1) + (tau >> 1); the eight parts of the thread's own
// weight rows, p = 0..7, lie together. r41: the token's row in y, tau * n * 4.
(W)     shr (1|M0) r11.0<1>:ud r4.0<0;1,0>:ud 1:w
(W)     sel (1|M0) (lt)f0.0 r11.0<1>:ud r11.0<0;1,0>:ud r11.2<0;1,0>:ud {I@1}
(W)     and (1|M0) r40.0<1>:ud r11.0<0;1,0>:ud 1:uw {I@1}
(W)     shr (1|M0) r11.1<1>:ud r11.0<0;1,0>:ud 1:w {I@2}
(W)     shl (1|M0) r40.0<1>:ud r40.0<0;1,0>:ud 2:w {I@2}
(W)     add (1|M0) r40.0<1>:ud r40.0<0;1,0>:ud r11.1<0;1,0>:ud {I@1}
(W)     shl (1|M0) r40.0<1>:ud r40.0<0;1,0>:ud 9:w {I@1}
(W)     shl (1|M0) r11.1<1>:ud r4.2<0;1,0>:ud 8:w
(W)     add (1|M0) r40.0<1>:ud r40.0<0;1,0>:ud r11.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r40.0<1>:ud r40.0<0;1,0>:ud 2048:uw {I@1}
(W)     send.slm (1|M0) r240 r40 null:0 0x0 0x0280F500 {A@1,$1}
(W)     mul (1|M0) r41.0<1>:ud r11.0<0;1,0>:uw r2.14<0;1,0>:uw {A@1}
(W)     shl (1|M0) r41.0<1>:ud r41.0<0;1,0>:ud 2:w {A@1}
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
// Rows 16g + 8 (t & 1) + lane: y[(tau * n + first row) * 4].
(W)     shl (1|M0) r39.0<1>:ud r4.1<0;1,0>:ud 6:w
(W)     shl (1|M0) r42.0<1>:ud r4.2<0;1,0>:ud 5:w
(W)     add (1|M0) r39.0<1>:ud r39.0<0;1,0>:ud r42.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r39.0<1>:ud r39.0<0;1,0>:ud r41.0<0;1,0>:ud {I@1}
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
// The row's sum is in every lane: one value goes to y[tau * n + 256 + (g & 3)], 4g + 960 bytes past the token's row.
(W)     shl (1|M0) r39.0<1>:ud r4.1<0;1,0>:ud 2:w
(W)     add (1|M0) r39.0<1>:ud r39.0<0;1,0>:ud r41.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r39.0<1>:ud r39.0<0;1,0>:ud 960:uw {I@1}
(W)     send.ugm (1|M0) null r39 r68:1 a0.4 0x22008504 {ExBSO,A@1,$2}
Ldone:
        sync.allrd null
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
