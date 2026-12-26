// Qwen4 HC down on the matrix unit. One group of 32 SIMD8 threads computes all 260 rows for up to 32 tokens; thread i has the
// rows 8i..8i+7, one a lane, and the four gate rows are spread over the 16 thread pairs. Weights and scales as
// pack_q8_interleaved gives them.
//
// The channels go by in 32 chunks of 256, eight blocks of 32 with one scale each. Two buffers of 32 KiB in shared local memory
// alternate: all threads compute from one while the next chunk goes into the other, and one barrier a chunk separates them.
//
// The input is the residual itself and the norm weights w: no packed copy of x*w is written for this kernel. A quarter is 64 adjacent
// channels (two blocks) and register m of it holds the channels 8m..8m+7. The kernel multiplies by w and assembles the rows of the
// blocks in registers. The matrix weights of a step are unpacked between asking for w and converting, so that w has arrived by then.
//
// Thread t reads token t, 256 bytes with every pair of blocks: it converts and stores a quarter of the next chunk, which it asked for a
// whole chunk earlier, and asks for the same quarter of the chunk after. The thread pairs take turns with asking, a quarter of them with
// every tile. All at once the reads from RAM fill the load queue (some 64-90 cache lines a core), and the loads from local memory
// behind them wait until RAM has delivered (0.89 ms against 0.41 + 0.53).
// Converting: multiply by the stream's norm times 32 (|x| * norm * 32 stays far below the FP16 limit), then split the FP32 value into an
// FP16 value and its FP16 rounding error.
// Local memory, in 32-byte rows of eight dwords: [block / 2][tile][half][block % 2][errors 0-7, errors 8-15, values 0-7, values 8-15]
// [token % 4]. Dword d of a row holds the channels 32 * block + j and 32 * block + 16 + j, j = d or 8 + d. The weights are
// paired the same way.
// dpasw: thread 2n loads the tokens 0-3 of a tile, 2n + 1 the tokens 4-7, and both compute with all eight.
//
// r4, r5, r3 scalars       r6, r7 rows of weights and scales      r8, r9 the same for the gate rows    r10, r11 store addresses
// r16..47 sums [tile][token]    r48..55 gate sums    r56..87 and r88..119 activations    r120..151 FP16 weights [block][j]
// r152..167 Q8 weights    r168..175 rows of a quarter    r176..183 norm weights, then temporaries and store addresses
// r200..231 the next chunk's FP32 values    r232..243 scales    r244..251 gate weights
L0:
(W)     mov (8|M0) r31.0<1>:ud 0x0:ud
(W)     and (1|M0) r31.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r31.2<1>:ud r31.2<0;1,0>:ud 0x0:ud {A@1}
(W)     send.dc0 (8|M0) r2 r31 null:0 0x0 0x022843FD {A@1,$0}
(W)     mov (8|M0) r255.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (8|M0) r1.0<1>:uw 0x76543210:v
(W)     mov (1|M0) r4.0<1>:ud r0.8<0;1,0>:ub
(W)     shl (1|M0) r4.7<1>:ud r0.6<0;1,0>:ud 5:w
        sync.nop null {$0.dst}
// Probe: the last block of tokens first.
(W)     add (1|M0) r4.7<1>:d r2.2<0;1,0>:d 31:w {A@1}
(W)     shr (1|M0) r4.7<1>:ud r4.7<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) r4.7<1>:d r4.7<0;1,0>:d -r0.6<0;1,0>:d {A@1}
(W)     add (1|M0) r4.7<1>:d r4.7<0;1,0>:d -1:w {A@1}
(W)     shl (1|M0) r4.7<1>:ud r4.7<0;1,0>:ud 5:w {A@1}
(W)     mov (4|M0) a0.0<1>:ud r2.3<1;1,0>:ud
(W)     mov (1|M0) a0.4<1>:ud r2.7<0;1,0>:ud
(W)     mov (1|M0) a0.5<1>:ud r3.3<0;1,0>:ud
// a0.0 is x (the residual), a0.7 the norm weights.
(W)     mov (1|M0) a0.7<1>:ud r3.6<0;1,0>:ud
// r4: thread, live tokens, live tiles, chunk, buffer to read, buffer to fill, bytes of a block pair, first token.
(W)     add (1|M0) r4.1<1>:d r2.2<0;1,0>:d -r4.7<0;1,0>:d {A@1}
(W)     cmp (1|M0) (le)f0.0 null<1>:d r4.1<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi Ldone
(W)     sel (1|M0) (lt)f0.0 r4.1<1>:ud r4.1<0;1,0>:ud 32:uw {A@1}
(W)     add (1|M0) r4.2<1>:ud r4.1<0;1,0>:ud 7:uw {A@1}
(W)     shr (1|M0) r4.2<1>:ud r4.2<0;1,0>:ud 3:w {A@1}
(W)     shl (1|M0) r4.6<1>:ud r4.2<0;1,0>:ud 11:w {A@1}
(W)     mov (1|M0) r4.3<1>:d -1:w
(W)     mov (1|M0) r4.5<1>:ud 0:ud
// Rows of this thread: 8192 bytes of weights and 512 bytes of scales each.
(W)     shl (1|M0) r14.0<1>:ud r4.0<0;1,0>:ud 16:w
(W)     shl (8|M0) r6.0<1>:ud r1.0<1;1,0>:uw 13:w
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r14.0<0;1,0>:ud {A@1}
(W)     shr (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 4:w {A@1}
// Words in interleaved order (scales as before): rows 8t..8t+7 take turns every 32 bytes, so a row's channel c lies at
// t * 65536 + c * 8 + lane * 32. The gate rows 256..259 take turns too, at 32 * 65536 + c * 4 + (lane & 3) * 32.
(W)     shl (8|M0) r6.0<1>:ud r1.0<1;1,0>:uw 5:w {A@1}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r14.0<0;1,0>:ud {A@1}
// Gate rows 256..259 in the lanes 0-3, repeated in 4-7. Pair p takes block p % 8 of every chunk for the tiles 2 * (p / 8) and the next.
(W)     shr (1|M0) r14.1<1>:ud r4.0<0;1,0>:ud 1:w
(W)     and (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 7:uw {A@1}
(W)     and (8|M0) r8.0<1>:ud r1.0<1;1,0>:uw 3:uw
(W)     add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 256:uw {A@1}
(W)     shl (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud 9:w {A@1}
(W)     and (8|M0) r8.0<1>:ud r1.0<1;1,0>:uw 3:uw {A@1}
(W)     shl (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 5:w {A@1}
(W)     add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 0x200000:ud {A@1}
(W)     shl (1|M0) r14.2<1>:ud r14.1<0;1,0>:ud 7:w {A@1}
(W)     shr (1|M0) r14.3<1>:ud r14.1<0;1,0>:ud 1:w {A@1}
(W)     and (1|M0) r14.4<1>:ud r14.1<0;1,0>:ud 1:uw {A@1}
(W)     add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud r14.2<0;1,0>:ud {A@1}
(W)     shl (1|M0) r14.5<1>:ud r14.3<0;1,0>:ud 2:w {A@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r14.5<0;1,0>:ud {A@1}
(W)     shl (1|M0) r14.7<1>:ud r14.4<0;1,0>:ud 4:w {A@1}
(W)     shr (1|M0) r14.6<1>:ud r4.0<0;1,0>:ud 4:w {A@1}
(W)     shl (1|M0) r14.6<1>:ud r14.6<0;1,0>:ud 1:w {A@1}
(W)     cmp (8|M0) (lt)f1.1 null<1>:ud r14.6<0;1,0>:ud r4.2<0;1,0>:ud {A@1}
(W)     mul (1|M0) r5.7<1>:ud r14.3<0;1,0>:ud r4.12<0;1,0>:uw {A@1}
(W)     shl (1|M0) r14.6<1>:ud r14.6<0;1,0>:ud 11:w {A@1}
(W)     shl (1|M0) r14.4<1>:ud r14.4<0;1,0>:ud 9:w {A@1}
(W)     add3 (1|M0) r5.7<1>:d r5.7<0;0>:d r14.6<0;0>:d r14.4<0>:d {A@1}
// f1.0: the thread pair has a live token. Both threads of a pair must jump alike, so a second one without a token repeats its partner's.
(W)     and (1|M0) r184.1<1>:ud r4.0<0;1,0>:ud 0xFFFFFFFE:ud {A@1}
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r184.1<0;1,0>:ud r4.1<0;1,0>:ud {A@1}
// r3: distance from a tile to the next one that uses the same registers, after the tiles 0, 1, 2 and 3. r3.2 is the tiled flag.
(W)     mov (1|M0) r3.6<1>:ud r14.7<0;1,0>:ud {A@1}
(W)     mov (1|M0) r3.4<1>:ud r4.6<0;1,0>:ud {A@1}
(W)     add (1|M0) r3.5<1>:ud r4.6<0;1,0>:ud 2048:uw {A@1}
(W)     mov (1|M0) r3.0<1>:ud r3.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) r3.1<1>:ud r3.5<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r4.2<0;1,0>:ud 2:uw {A@1}
(W&f0.0) mov (1|M0) r3.0<1>:ud 4096:uw {A@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r4.2<0;1,0>:ud 3:uw {A@1}
(W&f0.0) mov (1|M0) r3.1<1>:ud 6144:uw {A@1}
(W)     and (1|M0) r3.7<1>:ud r4.0<0;1,0>:ud 1:uw {A@1}
(W)     shl (1|M0) r3.7<1>:ud r3.7<0;1,0>:ud 10:w {A@1}
// Store addresses of token i: r10 and r11 are the rows of its first block's errors 0-7 and 8-15, one dword a lane. The other rows
// lie 256 (values), 512 (odd block) and r4.6 (next pair of blocks) behind them.
(W)     shr (1|M0) r14.0<1>:ud r4.0<0;1,0>:ud 2:w
(W)     and (1|M0) r14.1<1>:ud r4.0<0;1,0>:ud 3:uw
(W)     shl (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 10:w {A@1}
(W)     shl (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W)     shl (8|M0) r10.0<1>:ud r1.0<1;1,0>:uw 2:w {A@1}
(W)     add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r14.0<0;1,0>:ud {A@1}
(W)     add (8|M0) r11.0<1>:ud r10.0<1;1,0>:ud 128:uw {A@1}
// r5: offsets of the next loads (activations, weights, scales, gate weights, gate scales), block pair, tile 0, gate activations.
(W)     add (1|M0) r5.0<1>:d r4.1<0;1,0>:d -1:w {A@1}
(W)     sel (1|M0) (lt)f0.0 r5.0<1>:ud r5.0<0;1,0>:ud r4.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r5.0<1>:ud r4.7<0;1,0>:ud r5.0<0;1,0>:ud {A@1}
(W)     shl (1|M0) r184.0<1>:ud r5.0<0;1,0>:ud 4:w {A@1}
(W)     shl (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 15:w {A@1}
(W)     mov (1|M0) r5.1<1>:ud 64:uw
(W)     mov (1|M0) r5.2<1>:ud 16:uw
(W)     mov (1|M0) r5.3<1>:ud 256:uw
(W)     mov (1|M0) r5.4<1>:ud 16:uw
// Unpacking: byte pairs with 0x80 flipped in the mantissa of 1536 read 1664 + weight.
(W)     mov (1|M0) r15.0<1>:ud 0x00FF00FF:ud
(W)     mov (1|M0) r15.1<1>:ud 0x66806680:ud
// r15.3: the tile whose section asks RAM for this thread's next quarter, the same for both threads of a pair.
(W)     shr (1|M0) r15.3<1>:ud r4.0<0;1,0>:ud 1:w
(W)     add (1|M0) r15.4<1>:d r4.2<0;1,0>:d -1:w
(W)     and (1|M0) r15.3<1>:ud r15.3<0;1,0>:ud 3:uw {I@2}
(W)     and (1|M0) r15.3<1>:ud r15.3<0;1,0>:ud r15.4<0;1,0>:ud {I@1}
// r3.3: where this thread keeps its partial rank sums, 1040 bytes * first token, up to the next cache line, + 256 * live tiles * thread.
(W)     mul (1|M0) r14.0<1>:ud r4.0<0;1,0>:ud r4.12<0;1,0>:uw {A@1}
(W)     shr (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 3:w {A@1}
(W)     mul (1|M0) r14.1<1>:ud r4.7<0;1,0>:ud 1040:uw {A@1}
(W)     add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 63:uw {A@1}
(W)     and (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 0xFFFFFFC0:ud {A@1}
(W)     add (1|M0) r3.3<1>:ud r14.0<0;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) r254.2<1>:ud 0:ud
(W)     mov (2|M0) r254.10<1>:ub r0.11<0;1,0>:ub {A@1}
(W)     mov (16|M0) r16.0<1>:f 0.0:f
(W)     mov (16|M0) r18.0<1>:f 0.0:f
(W)     mov (16|M0) r20.0<1>:f 0.0:f
(W)     mov (16|M0) r22.0<1>:f 0.0:f
(W)     mov (16|M0) r24.0<1>:f 0.0:f
(W)     mov (16|M0) r26.0<1>:f 0.0:f
(W)     mov (16|M0) r28.0<1>:f 0.0:f
(W)     mov (16|M0) r30.0<1>:f 0.0:f {A@1}
(W)     mov (16|M0) r32.0<1>:f 0.0:f
(W)     mov (16|M0) r34.0<1>:f 0.0:f
(W)     mov (16|M0) r36.0<1>:f 0.0:f
(W)     mov (16|M0) r38.0<1>:f 0.0:f
(W)     mov (16|M0) r40.0<1>:f 0.0:f
(W)     mov (16|M0) r42.0<1>:f 0.0:f
(W)     mov (16|M0) r44.0<1>:f 0.0:f
(W)     mov (16|M0) r46.0<1>:f 0.0:f
(W)     mov (16|M0) r48.0<1>:f 0.0:f
(W)     mov (16|M0) r50.0<1>:f 0.0:f
(W)     mov (16|M0) r52.0<1>:f 0.0:f
(W)     mov (16|M0) r54.0<1>:f 0.0:f
// First loads: norms, chunk 0 of this thread's token in quarters, weights and scales of the first blocks.
(W&f1.0) send.ugm (1|M0) r252 r184 null:0 a0.1 0x2210B500 {ExBSO,A@1,$13}
(W)     mov (1|M0) r1.0<1>:ud r5.0<0;1,0>:ud
(W)     add (1|M0) r2.0<1>:ud r5.0<0;1,0>:ud 256:uw
(W)     add (1|M0) r198.0<1>:ud r5.0<0;1,0>:ud 512:uw
(W)     add (1|M0) r199.0<1>:ud r5.0<0;1,0>:ud 768:uw
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 1024:uw
(W&f1.0) send.ugm (1|M0) r200 r1 null:0 a0.0 0x2284F500 {ExBSO,A@1,$7}
(W&f1.0) send.ugm (1|M0) r208 r2 null:0 a0.0 0x2284F500 {ExBSO,A@1,$8}
(W&f1.0) send.ugm (1|M0) r216 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$14}
(W&f1.0) send.ugm (1|M0) r224 r199 null:0 a0.0 0x2284F500 {ExBSO,A@1,$15}
(W)     mov (8|M0) r188.0<1>:ud r6.0<1;1,0>:ud
(W)     add (8|M0) r189.0<1>:ud r6.0<1;1,0>:ud 256:uw
(W)     mov (8|M0) r187.0<1>:ud r7.0<1;1,0>:ud
(W)     mov (8|M0) r186.0<1>:ud r8.0<1;1,0>:ud
(W)     mov (8|M0) r185.0<1>:ud r9.0<1;1,0>:ud
(W)     send.ugm (8|M0) r152 r188 null:0 a0.2 0x22804500 {ExBSO,A@1,$4}
(W)     send.ugm (8|M0) r160 r189 null:0 a0.2 0x22804500 {ExBSO,A@1,$5}
(W)     send.ugm (8|M0) r232 r187 null:0 a0.3 0x22403500 {ExBSO,A@1,$6}
(W)     send.ugm (8|M0) r244 r186 null:0 a0.2 0x22804500 {ExBSO,A@1,$11}
(W)     send.ugm (8|M0) r253 r185 null:0 a0.3 0x22100500 {ExBSO,A@1,$12}
(W&f1.0) mul (4|M0) r252.0<1>:f r252.0<1;1,0>:f 32.0:f {$13.dst}
(W)     jmpi Lstart
Lchunk:
// One scale a row for each of the eight blocks, FP16 pairs in r232..235.
        sync.nop null {$6.dst}
(W)     shr (8|M0) r168.0<1>:ud r232.0<1;1,0>:ud 16:uw
(W)     shr (8|M0) r169.0<1>:ud r233.0<1;1,0>:ud 16:uw
(W)     shr (8|M0) r170.0<1>:ud r234.0<1;1,0>:ud 16:uw
(W)     shr (8|M0) r171.0<1>:ud r235.0<1;1,0>:ud 16:uw
(W)     mov (8|M0) r236.0<1>:f r232.0<2;1,0>:hf
(W)     mov (8|M0) r238.0<1>:f r233.0<2;1,0>:hf
(W)     mov (8|M0) r240.0<1>:f r234.0<2;1,0>:hf
(W)     mov (8|M0) r242.0<1>:f r235.0<2;1,0>:hf
(W)     mov (8|M0) r237.0<1>:f r168.0<2;1,0>:hf {I@4}
(W)     mov (8|M0) r239.0<1>:f r169.0<2;1,0>:hf {I@3}
(W)     mov (8|M0) r241.0<1>:f r170.0<2;1,0>:hf {I@2}
(W)     mov (8|M0) r243.0<1>:f r171.0<2;1,0>:hf {I@1}
(W)     cmp (8|M0) (lt)f0.0 null<1>:d r4.3<0;1,0>:d 31:w
(W)     add (8|M0) r187.0<1>:ud r7.0<1;1,0>:ud r5.2<0;1,0>:ud
(W)     add (1|M0) r5.2<1>:ud r5.2<0;1,0>:ud 16:uw
(W&f0.0) send.ugm (8|M0) r232 r187 null:0 a0.3 0x22403500 {ExBSO,A@1,$6}
// Activations of the tiles 0 and 1 for the first two blocks. With one live tile the second load reads data nobody uses.
(W)     mov (1|M0) r5.6<1>:ud r4.4<0;1,0>:ud
(W)     mov (1|M0) r190.0<1>:ud r4.4<0;1,0>:ud
(W)     add (1|M0) r191.0<1>:ud r4.4<0;1,0>:ud 512:uw
(W)     add (1|M0) r192.0<1>:ud r4.4<0;1,0>:ud 2048:uw
(W)     add (1|M0) r193.0<1>:ud r4.4<0;1,0>:ud 2560:uw
(W)     send.slm (1|M0) r56 r190 null:0 0x0 0x0300F700 {A@1,$0}
(W)     send.slm (1|M0) r72 r191 null:0 0x0 0x0300F700 {A@1,$1}
(W)     send.slm (1|M0) r88 r192 null:0 0x0 0x0300F700 {A@1,$2}
(W)     send.slm (1|M0) r104 r193 null:0 0x0 0x0300F700 {A@1,$3}
Lstart:
// The norm of the next chunk's stream. Chunk -1 has no arithmetic: it only fills the first buffer.
(W)     add (1|M0) r14.0<1>:ud r4.3<0;1,0>:ud 1:uw
(W)     shr (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 3:w {I@1}
(W)     shl (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 2:w {I@1}
(W)     add (1|M0) a0.12<1>:uw r14.0<0;1,0>:uw 8064:uw {I@1}
(W)     mov (1|M0) r14.1<1>:f r[a0.12]<0;1,0>:f {A@1}
(W)     mov (1|M0) r5.5<1>:ud 0:uw
Lpair:
// A quarter of the next chunk, unless this is the last chunk or the thread has no token.
(W)     mov (1|M0) r15.2<1>:ud 8:uw
// r14.4: this thread converts a quarter, after it has unpacked the weights.
(W)     mov (1|M0) r14.4<1>:ud 0:uw
(W&~f1.0) jmpi Lcompute
(W)     cmp (1|M0) (lt)f0.0 null<1>:d r4.3<0;1,0>:d 31:w
(W&~f0.0) jmpi Lcompute
(W)     cmp (1|M0) (lt)f0.1 null<1>:d r4.3<0;1,0>:d 30:w
(W&f0.1) mov (1|M0) r15.2<1>:ud r15.3<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (lt)f0.1 null<1>:d r4.3<0;1,0>:d 0:w
        sync.allrd ($4,$7,$8,$9,$10,$13,$14,$15)
(W)     mov (1|M0) r198.0<1>:ud r5.0<0;1,0>:ud
// The norm weights of the quarter converted now, one chunk back: the same 64 channels in the same order, into r176..183.
(W)     add (1|M0) r197.0<1>:d r198.0<0;1,0>:d -1024:w {I@1}
(W)     and (1|M0) r197.0<1>:ud r197.0<0;1,0>:ud 0x7FFF:uw {I@1}
        sync.nop null {$13.dst}
(W)     send.ugm (1|M0) r176 r197 null:0 a0.7 0x2288F500 {ExBSO,A@1,$13}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 256:uw
// The norm weights arrive while the matrix weights are unpacked.
(W)     mov (1|M0) r14.4<1>:ud 1:uw
(W)     jmpi Lcompute
Lconvert:
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 1:uw {A@1}
(W&f0.0) jmpi Lquarter1
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 2:uw
(W&f0.0) jmpi Lquarter2
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 3:uw
(W&f0.0) jmpi Lquarter3
// Quarter 0: channels 0-63 of the chunk, register m = channels 8m..8m+7. A, B, C, D are a block's channels 0-7, 8-15, 16-23 and
// 24-31. A row's dword d holds the channels d and 16 + d of the block: the low word from A (or B), the high word from C (or D).
// Rows r168..171 (first block) and r172..175: errors 0-7, errors 8-15, values 0-7, values 8-15. Temporaries r176..181.
        sync.nop null {$7.dst}
        sync.nop null {$13.dst}
(W)     mul (8|M0) r200.0<1>:f r200.0<1;1,0>:f r176.0<1;1,0>:f {F@1}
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
(W&f0.1) send.ugm (1|M0) r200 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$7}
(W)     mov (1|M0) r14.2<1>:ud r4.5<0;1,0>:ud
(W)     jmpi Lstore
Lquarter1:
// Quarter 1: channels 64-127.
        sync.nop null {$8.dst}
        sync.nop null {$13.dst}
(W)     mul (8|M0) r208.0<1>:f r208.0<1;1,0>:f r176.0<1;1,0>:f {F@1}
(W)     mul (8|M0) r209.0<1>:f r209.0<1;1,0>:f r177.0<1;1,0>:f
(W)     mul (8|M0) r210.0<1>:f r210.0<1;1,0>:f r178.0<1;1,0>:f
(W)     mul (8|M0) r211.0<1>:f r211.0<1;1,0>:f r179.0<1;1,0>:f
(W)     mul (8|M0) r212.0<1>:f r212.0<1;1,0>:f r180.0<1;1,0>:f
(W)     mul (8|M0) r213.0<1>:f r213.0<1;1,0>:f r181.0<1;1,0>:f
(W)     mul (8|M0) r214.0<1>:f r214.0<1;1,0>:f r182.0<1;1,0>:f
(W)     mul (8|M0) r215.0<1>:f r215.0<1;1,0>:f r183.0<1;1,0>:f
(W)     mul (8|M0) r208.0<1>:f r208.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r209.0<1>:f r209.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r210.0<1>:f r210.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r211.0<1>:f r211.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r212.0<1>:f r212.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r213.0<1>:f r213.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r214.0<1>:f r214.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r215.0<1>:f r215.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mov (8|M0) r170.0<2>:hf r208.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r171.0<2>:hf r209.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r176.0<2>:hf r210.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r177.0<2>:hf r211.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r178.0<1>:f r170.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r179.0<1>:f r171.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r180.0<1>:f r176.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r181.0<1>:f r177.0<2;1,0>:hf {F@4}
(W)     add (8|M0) r208.0<1>:f r208.0<1;1,0>:f -r178.0<1;1,0>:f {F@4}
(W)     add (8|M0) r209.0<1>:f r209.0<1;1,0>:f -r179.0<1;1,0>:f {F@4}
(W)     add (8|M0) r210.0<1>:f r210.0<1;1,0>:f -r180.0<1;1,0>:f {F@4}
(W)     add (8|M0) r211.0<1>:f r211.0<1;1,0>:f -r181.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r170.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r171.1<2>:uw r177.0<2;1,0>:uw
(W)     mov (8|M0) r168.0<2>:hf r208.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r169.0<2>:hf r209.0<1;1,0>:f
(W)     mov (8|M0) r176.0<2>:hf r210.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r177.0<2>:hf r211.0<1;1,0>:f
(W)     mov (8|M0) r168.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r169.1<2>:uw r177.0<2;1,0>:uw
(W)     mov (8|M0) r174.0<2>:hf r212.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r175.0<2>:hf r213.0<1;1,0>:f
(W)     mov (8|M0) r176.0<2>:hf r214.0<1;1,0>:f
(W)     mov (8|M0) r177.0<2>:hf r215.0<1;1,0>:f
(W)     mov (8|M0) r178.0<1>:f r174.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r179.0<1>:f r175.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r180.0<1>:f r176.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r181.0<1>:f r177.0<2;1,0>:hf {F@4}
(W)     add (8|M0) r212.0<1>:f r212.0<1;1,0>:f -r178.0<1;1,0>:f {F@4}
(W)     add (8|M0) r213.0<1>:f r213.0<1;1,0>:f -r179.0<1;1,0>:f {F@4}
(W)     add (8|M0) r214.0<1>:f r214.0<1;1,0>:f -r180.0<1;1,0>:f {F@4}
(W)     add (8|M0) r215.0<1>:f r215.0<1;1,0>:f -r181.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r174.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r175.1<2>:uw r177.0<2;1,0>:uw
(W)     mov (8|M0) r172.0<2>:hf r212.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r173.0<2>:hf r213.0<1;1,0>:f
(W)     mov (8|M0) r176.0<2>:hf r214.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r177.0<2>:hf r215.0<1;1,0>:f
(W)     mov (8|M0) r172.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r173.1<2>:uw r177.0<2;1,0>:uw
(W&f0.1) send.ugm (1|M0) r208 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$8}
(W)     add (1|M0) r14.2<1>:ud r4.5<0;1,0>:ud r4.6<0;1,0>:ud
(W)     jmpi Lstore
Lquarter2:
// Quarter 2: channels 128-191.
        sync.nop null {$14.dst}
        sync.nop null {$13.dst}
(W)     mul (8|M0) r216.0<1>:f r216.0<1;1,0>:f r176.0<1;1,0>:f {F@1}
(W)     mul (8|M0) r217.0<1>:f r217.0<1;1,0>:f r177.0<1;1,0>:f
(W)     mul (8|M0) r218.0<1>:f r218.0<1;1,0>:f r178.0<1;1,0>:f
(W)     mul (8|M0) r219.0<1>:f r219.0<1;1,0>:f r179.0<1;1,0>:f
(W)     mul (8|M0) r220.0<1>:f r220.0<1;1,0>:f r180.0<1;1,0>:f
(W)     mul (8|M0) r221.0<1>:f r221.0<1;1,0>:f r181.0<1;1,0>:f
(W)     mul (8|M0) r222.0<1>:f r222.0<1;1,0>:f r182.0<1;1,0>:f
(W)     mul (8|M0) r223.0<1>:f r223.0<1;1,0>:f r183.0<1;1,0>:f
(W)     mul (8|M0) r216.0<1>:f r216.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r217.0<1>:f r217.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r218.0<1>:f r218.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r219.0<1>:f r219.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r220.0<1>:f r220.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r221.0<1>:f r221.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r222.0<1>:f r222.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r223.0<1>:f r223.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mov (8|M0) r170.0<2>:hf r216.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r171.0<2>:hf r217.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r176.0<2>:hf r218.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r177.0<2>:hf r219.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r178.0<1>:f r170.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r179.0<1>:f r171.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r180.0<1>:f r176.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r181.0<1>:f r177.0<2;1,0>:hf {F@4}
(W)     add (8|M0) r216.0<1>:f r216.0<1;1,0>:f -r178.0<1;1,0>:f {F@4}
(W)     add (8|M0) r217.0<1>:f r217.0<1;1,0>:f -r179.0<1;1,0>:f {F@4}
(W)     add (8|M0) r218.0<1>:f r218.0<1;1,0>:f -r180.0<1;1,0>:f {F@4}
(W)     add (8|M0) r219.0<1>:f r219.0<1;1,0>:f -r181.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r170.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r171.1<2>:uw r177.0<2;1,0>:uw
(W)     mov (8|M0) r168.0<2>:hf r216.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r169.0<2>:hf r217.0<1;1,0>:f
(W)     mov (8|M0) r176.0<2>:hf r218.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r177.0<2>:hf r219.0<1;1,0>:f
(W)     mov (8|M0) r168.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r169.1<2>:uw r177.0<2;1,0>:uw
(W)     mov (8|M0) r174.0<2>:hf r220.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r175.0<2>:hf r221.0<1;1,0>:f
(W)     mov (8|M0) r176.0<2>:hf r222.0<1;1,0>:f
(W)     mov (8|M0) r177.0<2>:hf r223.0<1;1,0>:f
(W)     mov (8|M0) r178.0<1>:f r174.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r179.0<1>:f r175.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r180.0<1>:f r176.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r181.0<1>:f r177.0<2;1,0>:hf {F@4}
(W)     add (8|M0) r220.0<1>:f r220.0<1;1,0>:f -r178.0<1;1,0>:f {F@4}
(W)     add (8|M0) r221.0<1>:f r221.0<1;1,0>:f -r179.0<1;1,0>:f {F@4}
(W)     add (8|M0) r222.0<1>:f r222.0<1;1,0>:f -r180.0<1;1,0>:f {F@4}
(W)     add (8|M0) r223.0<1>:f r223.0<1;1,0>:f -r181.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r174.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r175.1<2>:uw r177.0<2;1,0>:uw
(W)     mov (8|M0) r172.0<2>:hf r220.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r173.0<2>:hf r221.0<1;1,0>:f
(W)     mov (8|M0) r176.0<2>:hf r222.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r177.0<2>:hf r223.0<1;1,0>:f
(W)     mov (8|M0) r172.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r173.1<2>:uw r177.0<2;1,0>:uw
(W&f0.1) send.ugm (1|M0) r216 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$14}
(W)     shl (1|M0) r14.3<1>:ud r4.6<0;1,0>:ud 1:w
(W)     add (1|M0) r14.2<1>:ud r4.5<0;1,0>:ud r14.3<0;1,0>:ud {I@1}
(W)     jmpi Lstore
Lquarter3:
// Quarter 3: channels 192-255.
        sync.nop null {$15.dst}
        sync.nop null {$13.dst}
(W)     mul (8|M0) r224.0<1>:f r224.0<1;1,0>:f r176.0<1;1,0>:f {F@1}
(W)     mul (8|M0) r225.0<1>:f r225.0<1;1,0>:f r177.0<1;1,0>:f
(W)     mul (8|M0) r226.0<1>:f r226.0<1;1,0>:f r178.0<1;1,0>:f
(W)     mul (8|M0) r227.0<1>:f r227.0<1;1,0>:f r179.0<1;1,0>:f
(W)     mul (8|M0) r228.0<1>:f r228.0<1;1,0>:f r180.0<1;1,0>:f
(W)     mul (8|M0) r229.0<1>:f r229.0<1;1,0>:f r181.0<1;1,0>:f
(W)     mul (8|M0) r230.0<1>:f r230.0<1;1,0>:f r182.0<1;1,0>:f
(W)     mul (8|M0) r231.0<1>:f r231.0<1;1,0>:f r183.0<1;1,0>:f
(W)     mul (8|M0) r224.0<1>:f r224.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r225.0<1>:f r225.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r226.0<1>:f r226.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r227.0<1>:f r227.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r228.0<1>:f r228.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r229.0<1>:f r229.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r230.0<1>:f r230.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mul (8|M0) r231.0<1>:f r231.0<1;1,0>:f r14.1<0;1,0>:f {F@7}
(W)     mov (8|M0) r170.0<2>:hf r224.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r171.0<2>:hf r225.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r176.0<2>:hf r226.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r177.0<2>:hf r227.0<1;1,0>:f {F@7}
(W)     mov (8|M0) r178.0<1>:f r170.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r179.0<1>:f r171.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r180.0<1>:f r176.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r181.0<1>:f r177.0<2;1,0>:hf {F@4}
(W)     add (8|M0) r224.0<1>:f r224.0<1;1,0>:f -r178.0<1;1,0>:f {F@4}
(W)     add (8|M0) r225.0<1>:f r225.0<1;1,0>:f -r179.0<1;1,0>:f {F@4}
(W)     add (8|M0) r226.0<1>:f r226.0<1;1,0>:f -r180.0<1;1,0>:f {F@4}
(W)     add (8|M0) r227.0<1>:f r227.0<1;1,0>:f -r181.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r170.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r171.1<2>:uw r177.0<2;1,0>:uw
(W)     mov (8|M0) r168.0<2>:hf r224.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r169.0<2>:hf r225.0<1;1,0>:f
(W)     mov (8|M0) r176.0<2>:hf r226.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r177.0<2>:hf r227.0<1;1,0>:f
(W)     mov (8|M0) r168.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r169.1<2>:uw r177.0<2;1,0>:uw
(W)     mov (8|M0) r174.0<2>:hf r228.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r175.0<2>:hf r229.0<1;1,0>:f
(W)     mov (8|M0) r176.0<2>:hf r230.0<1;1,0>:f
(W)     mov (8|M0) r177.0<2>:hf r231.0<1;1,0>:f
(W)     mov (8|M0) r178.0<1>:f r174.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r179.0<1>:f r175.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r180.0<1>:f r176.0<2;1,0>:hf {F@4}
(W)     mov (8|M0) r181.0<1>:f r177.0<2;1,0>:hf {F@4}
(W)     add (8|M0) r228.0<1>:f r228.0<1;1,0>:f -r178.0<1;1,0>:f {F@4}
(W)     add (8|M0) r229.0<1>:f r229.0<1;1,0>:f -r179.0<1;1,0>:f {F@4}
(W)     add (8|M0) r230.0<1>:f r230.0<1;1,0>:f -r180.0<1;1,0>:f {F@4}
(W)     add (8|M0) r231.0<1>:f r231.0<1;1,0>:f -r181.0<1;1,0>:f {F@4}
(W)     mov (8|M0) r174.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r175.1<2>:uw r177.0<2;1,0>:uw
(W)     mov (8|M0) r172.0<2>:hf r228.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r173.0<2>:hf r229.0<1;1,0>:f
(W)     mov (8|M0) r176.0<2>:hf r230.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r177.0<2>:hf r231.0<1;1,0>:f
(W)     mov (8|M0) r172.1<2>:uw r176.0<2;1,0>:uw {A@1}
(W)     mov (8|M0) r173.1<2>:uw r177.0<2;1,0>:uw
(W&f0.1) send.ugm (1|M0) r224 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$15}
(W)     shl (1|M0) r14.3<1>:ud r4.6<0;1,0>:ud 1:w
(W)     add (1|M0) r14.3<1>:ud r14.3<0;1,0>:ud r4.6<0;1,0>:ud {I@1}
(W)     add (1|M0) r14.2<1>:ud r4.5<0;1,0>:ud r14.3<0;1,0>:ud {I@1}
// The rows into the buffer to fill, two a message: lanes 0-7 one row, lanes 8-15 the next. r14.2: the buffer and this quarter's
// pair of blocks. Errors of the first block, its values 256 bytes on, the second block 512 bytes on.
Lstore:
(W)     add (16|M0) r176.0<1>:ud r10.0<1;1,0>:ud r14.2<0;1,0>:ud {A@1}
(W)     add (16|M0) r178.0<1>:ud r176.0<1;1,0>:ud 256:uw {A@1}
(W)     add (16|M0) r180.0<1>:ud r176.0<1;1,0>:ud 512:uw {A@1}
(W)     add (16|M0) r182.0<1>:ud r176.0<1;1,0>:ud 768:uw {A@1}
(W)     send.slm (16|M0) null r176 r168:2 0x0 0x04000504 {A@1,$9}
(W)     send.slm (16|M0) null r178 r170:2 0x0 0x04000504 {A@1,$10}
(W)     send.slm (16|M0) null r180 r172:2 0x0 0x04000504 {A@1,$13}
(W)     send.slm (16|M0) null r182 r174:2 0x0 0x04000504 {A@1,$4}
(W)     jmpi Lweights
Lcompute:
(W)     cmp (1|M0) (lt)f0.0 null<1>:d r4.3<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi Lunpacked
// Unpack two blocks of Q8 weights to exact FP16. Dword w of a row holds the channels 4w..4w+3 of its block; a word pair of w and w + 4
// gives the channels j and 16 + j that share a dword of the activations.
        sync.allwr ($4,$5)
(W)     mov (8|M0) r122.0<2>:uw r152.1<2;1,0>:uw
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
Lunpacked:
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r14.4<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi Lconvert
Lweights:
(W)     cmp (1|M0) (lt)f0.0 null<1>:d r4.3<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi Lstep
// Weights of the next two blocks, unless these were the last.
(W)     cmp (8|M0) (lt)f0.0 null<1>:ud r5.1<0;1,0>:ud 8192:uw
(W)     shl (8|M0) r189.0<1>:ud r5.1<0;1,0>:ud 3:w
(W)     add (8|M0) r188.0<1>:ud r6.0<1;1,0>:ud r189.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r189.0<1>:ud r188.0<1;1,0>:ud 256:uw {I@1}
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud 64:uw
(W&f0.0) send.ugm (8|M0) r152 r188 null:0 a0.2 0x22804500 {ExBSO,A@1,$4}
(W&f0.0) send.ugm (8|M0) r160 r189 null:0 a0.2 0x22804500 {ExBSO,A@1,$5}
// Tile 0. The rounding errors go first: they are small, so they cost the sum no bits. Two chains, one a block, take turns.
        sync.allwr ($0,$1)
        sync.allrd ($4,$9,$10,$13)
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r168:f null:f r120:hf r56.0:hf {$9}
        dpasw.8x8 (8|M0) r176:f null:f r136:hf r72.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r168:f r168:f r128:hf r60.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r176:f r176:f r144:hf r76.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r168:f r168:f r120:hf r64.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r176:f r176:f r136:hf r80.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r168:f r168:f r128:hf r68.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r176:f r176:f r144:hf r84.0:hf {$10}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r4.2<0;1,0>:ud 2:uw
(W&~f0.0) cmp (1|M0) (lt)f0.0 null<1>:ud r5.5<0;1,0>:ud 3:uw {A@1}
(W)     add (1|M0) r190.0<1>:ud r5.6<0;1,0>:ud r3.0<0;1,0>:ud
(W)     add (1|M0) r191.0<1>:ud r190.0<0;1,0>:ud 512:uw {I@1}
        sync.allrd ($9,$10)
(W&f0.0) send.slm (1|M0) r56 r190 null:0 0x0 0x0300F700 {A@1,$0}
(W&f0.0) send.slm (1|M0) r72 r191 null:0 0x0 0x0300F700 {A@1,$1}
// This thread's turn to ask RAM for its quarter: a quarter of the threads a tile, so that the load queue never fills.
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r15.2<0;1,0>:ud 0:uw
(W&f0.0) jmpi Lasked0
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 0:uw
(W&f0.0) jmpi Lask00
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 1:uw
(W&f0.0) jmpi Lask01
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 2:uw
(W&f0.0) jmpi Lask02
(W)     send.ugm (1|M0) r224 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$15}
(W)     jmpi Lasked0
Lask02:
(W)     send.ugm (1|M0) r216 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$14}
(W)     jmpi Lasked0
Lask01:
(W)     send.ugm (1|M0) r208 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$8}
(W)     jmpi Lasked0
Lask00:
(W)     send.ugm (1|M0) r200 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$7}
Lasked0:
        sync.nop null {$9.dst}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r168.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r169.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r170.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r171.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r172.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r173.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r174.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r175.0<1;0>:f r236.0<1>:f
        sync.nop null {$10.dst}
(W)     mad (8|M0) r16.0<1>:f r16.0<1;0>:f r176.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r17.0<1>:f r17.0<1;0>:f r177.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r18.0<1>:f r18.0<1;0>:f r178.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r19.0<1>:f r19.0<1;0>:f r179.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r20.0<1>:f r20.0<1;0>:f r180.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r21.0<1>:f r21.0<1;0>:f r181.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r22.0<1>:f r22.0<1;0>:f r182.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r23.0<1>:f r23.0<1;0>:f r183.0<1;0>:f r237.0<1>:f {F@7}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r4.2<0;1,0>:ud 1:uw
(W&~f0.1) jmpi Lnext
// Tile 1.
        sync.allwr ($2,$3)
        dpasw.8x8 (8|M0) r168:f null:f r120:hf r88.0:hf {$9}
        dpasw.8x8 (8|M0) r176:f null:f r136:hf r104.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r168:f r168:f r128:hf r92.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r176:f r176:f r144:hf r108.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r168:f r168:f r120:hf r96.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r176:f r176:f r136:hf r112.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r168:f r168:f r128:hf r100.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r176:f r176:f r144:hf r116.0:hf {$10}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r4.2<0;1,0>:ud 3:uw
(W&~f0.0) cmp (1|M0) (lt)f0.0 null<1>:ud r5.5<0;1,0>:ud 3:uw {A@1}
(W)     add (1|M0) r192.0<1>:ud r5.6<0;1,0>:ud r3.1<0;1,0>:ud
(W)     add (1|M0) r193.0<1>:ud r192.0<0;1,0>:ud 512:uw {I@1}
        sync.allrd ($9,$10)
(W&f0.0) send.slm (1|M0) r88 r192 null:0 0x0 0x0300F700 {A@1,$2}
(W&f0.0) send.slm (1|M0) r104 r193 null:0 0x0 0x0300F700 {A@1,$3}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r15.2<0;1,0>:ud 1:uw
(W&f0.0) jmpi Lasked1
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 0:uw
(W&f0.0) jmpi Lask10
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 1:uw
(W&f0.0) jmpi Lask11
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 2:uw
(W&f0.0) jmpi Lask12
(W)     send.ugm (1|M0) r224 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$15}
(W)     jmpi Lasked1
Lask12:
(W)     send.ugm (1|M0) r216 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$14}
(W)     jmpi Lasked1
Lask11:
(W)     send.ugm (1|M0) r208 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$8}
(W)     jmpi Lasked1
Lask10:
(W)     send.ugm (1|M0) r200 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$7}
Lasked1:
        sync.nop null {$9.dst}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r168.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r169.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r170.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r27.0<1>:f r27.0<1;0>:f r171.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r28.0<1>:f r28.0<1;0>:f r172.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r29.0<1>:f r29.0<1;0>:f r173.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r174.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r31.0<1>:f r31.0<1;0>:f r175.0<1;0>:f r236.0<1>:f
        sync.nop null {$10.dst}
(W)     mad (8|M0) r24.0<1>:f r24.0<1;0>:f r176.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r25.0<1>:f r25.0<1;0>:f r177.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r26.0<1>:f r26.0<1;0>:f r178.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r27.0<1>:f r27.0<1;0>:f r179.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r28.0<1>:f r28.0<1;0>:f r180.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r29.0<1>:f r29.0<1;0>:f r181.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r30.0<1>:f r30.0<1;0>:f r182.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r31.0<1>:f r31.0<1;0>:f r183.0<1;0>:f r237.0<1>:f {F@7}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r4.2<0;1,0>:ud 2:uw
(W&~f0.1) jmpi Lnext
// Tile 2.
        sync.allwr ($0,$1)
        dpasw.8x8 (8|M0) r168:f null:f r120:hf r56.0:hf {$9}
        dpasw.8x8 (8|M0) r176:f null:f r136:hf r72.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r168:f r168:f r128:hf r60.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r176:f r176:f r144:hf r76.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r168:f r168:f r120:hf r64.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r176:f r176:f r136:hf r80.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r168:f r168:f r128:hf r68.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r176:f r176:f r144:hf r84.0:hf {$10}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r5.5<0;1,0>:ud 3:uw
(W)     add (1|M0) r190.0<1>:ud r5.6<0;1,0>:ud r3.4<0;1,0>:ud
(W)     add (1|M0) r191.0<1>:ud r190.0<0;1,0>:ud 512:uw {I@1}
        sync.allrd ($9,$10)
(W&f0.0) send.slm (1|M0) r56 r190 null:0 0x0 0x0300F700 {A@1,$0}
(W&f0.0) send.slm (1|M0) r72 r191 null:0 0x0 0x0300F700 {A@1,$1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r15.2<0;1,0>:ud 2:uw
(W&f0.0) jmpi Lasked2
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 0:uw
(W&f0.0) jmpi Lask20
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 1:uw
(W&f0.0) jmpi Lask21
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 2:uw
(W&f0.0) jmpi Lask22
(W)     send.ugm (1|M0) r224 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$15}
(W)     jmpi Lasked2
Lask22:
(W)     send.ugm (1|M0) r216 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$14}
(W)     jmpi Lasked2
Lask21:
(W)     send.ugm (1|M0) r208 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$8}
(W)     jmpi Lasked2
Lask20:
(W)     send.ugm (1|M0) r200 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$7}
Lasked2:
        sync.nop null {$9.dst}
(W)     mad (8|M0) r32.0<1>:f r32.0<1;0>:f r168.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r169.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r34.0<1>:f r34.0<1;0>:f r170.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r35.0<1>:f r35.0<1;0>:f r171.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r36.0<1>:f r36.0<1;0>:f r172.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r37.0<1>:f r37.0<1;0>:f r173.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r38.0<1>:f r38.0<1;0>:f r174.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r39.0<1>:f r39.0<1;0>:f r175.0<1;0>:f r236.0<1>:f
        sync.nop null {$10.dst}
(W)     mad (8|M0) r32.0<1>:f r32.0<1;0>:f r176.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r33.0<1>:f r33.0<1;0>:f r177.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r34.0<1>:f r34.0<1;0>:f r178.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r35.0<1>:f r35.0<1;0>:f r179.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r36.0<1>:f r36.0<1;0>:f r180.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r37.0<1>:f r37.0<1;0>:f r181.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r38.0<1>:f r38.0<1;0>:f r182.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r39.0<1>:f r39.0<1;0>:f r183.0<1;0>:f r237.0<1>:f {F@7}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r4.2<0;1,0>:ud 3:uw
(W&~f0.1) jmpi Lnext
// Tile 3.
        sync.allwr ($2,$3)
        dpasw.8x8 (8|M0) r168:f null:f r120:hf r88.0:hf {$9}
        dpasw.8x8 (8|M0) r176:f null:f r136:hf r104.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r168:f r168:f r128:hf r92.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r176:f r176:f r144:hf r108.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r168:f r168:f r120:hf r96.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r176:f r176:f r136:hf r112.0:hf {$10}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r168:f r168:f r128:hf r100.0:hf {$9}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r176:f r176:f r144:hf r116.0:hf {$10}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r5.5<0;1,0>:ud 3:uw
(W)     add (1|M0) r192.0<1>:ud r5.6<0;1,0>:ud r3.5<0;1,0>:ud
(W)     add (1|M0) r193.0<1>:ud r192.0<0;1,0>:ud 512:uw {I@1}
        sync.allrd ($9,$10)
(W&f0.0) send.slm (1|M0) r88 r192 null:0 0x0 0x0300F700 {A@1,$2}
(W&f0.0) send.slm (1|M0) r104 r193 null:0 0x0 0x0300F700 {A@1,$3}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r15.2<0;1,0>:ud 3:uw
(W&f0.0) jmpi Lasked3
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 0:uw
(W&f0.0) jmpi Lask30
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 1:uw
(W&f0.0) jmpi Lask31
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.5<0;1,0>:ud 2:uw
(W&f0.0) jmpi Lask32
(W)     send.ugm (1|M0) r224 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$15}
(W)     jmpi Lasked3
Lask32:
(W)     send.ugm (1|M0) r216 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$14}
(W)     jmpi Lasked3
Lask31:
(W)     send.ugm (1|M0) r208 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$8}
(W)     jmpi Lasked3
Lask30:
(W)     send.ugm (1|M0) r200 r198 null:0 a0.0 0x2284F500 {ExBSO,A@1,$7}
Lasked3:
        sync.nop null {$9.dst}
(W)     mad (8|M0) r40.0<1>:f r40.0<1;0>:f r168.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r41.0<1>:f r41.0<1;0>:f r169.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r42.0<1>:f r42.0<1;0>:f r170.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r43.0<1>:f r43.0<1;0>:f r171.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r44.0<1>:f r44.0<1;0>:f r172.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r45.0<1>:f r45.0<1;0>:f r173.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r46.0<1>:f r46.0<1;0>:f r174.0<1;0>:f r236.0<1>:f
(W)     mad (8|M0) r47.0<1>:f r47.0<1;0>:f r175.0<1;0>:f r236.0<1>:f
        sync.nop null {$10.dst}
(W)     mad (8|M0) r40.0<1>:f r40.0<1;0>:f r176.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r41.0<1>:f r41.0<1;0>:f r177.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r42.0<1>:f r42.0<1;0>:f r178.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r43.0<1>:f r43.0<1;0>:f r179.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r44.0<1>:f r44.0<1;0>:f r180.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r45.0<1>:f r45.0<1;0>:f r181.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r46.0<1>:f r46.0<1;0>:f r182.0<1;0>:f r237.0<1>:f {F@7}
(W)     mad (8|M0) r47.0<1>:f r47.0<1;0>:f r183.0<1;0>:f r237.0<1>:f {F@7}
Lnext:
// The scales of the next two blocks move to r236 and r237.
(W)     mov (16|M0) r236.0<1>:f r238.0<1;1,0>:f
(W)     mov (16|M0) r238.0<1>:f r240.0<1;1,0>:f
(W)     mov (16|M0) r240.0<1>:f r242.0<1;1,0>:f
(W)     add (1|M0) r5.6<1>:ud r5.6<0;1,0>:ud r4.6<0;1,0>:ud
Lstep:
(W)     add (1|M0) r5.5<1>:ud r5.5<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r5.5<0;1,0>:ud 4:uw {I@1}
(W&f0.0) jmpi Lpair
(W)     cmp (1|M0) (lt)f0.0 null<1>:d r4.3<0;1,0>:d 0:w
(W&f0.0) jmpi Lshare
// Gate rows: one block of the chunk, with this thread's own four tokens of two tiles. dpas.8x4, so the pair splits the work.
(W&~f1.1) jmpi Lflush
        sync.allwr ($2,$3)
(W)     add (1|M0) r190.0<1>:ud r4.4<0;1,0>:ud r5.7<0;1,0>:ud
(W)     add (1|M0) r192.0<1>:ud r190.0<0;1,0>:ud 2048:uw {I@1}
(W)     send.slm (1|M0) r56 r190 null:0 0x0 0x0300F700 {A@1,$0}
(W)     send.slm (1|M0) r88 r192 null:0 0x0 0x0300F700 {A@1,$2}
        sync.allwr ($11,$12)
(W)     mov (8|M0) r122.0<2>:uw r244.1<2;1,0>:uw
(W)     mov (8|M0) r122.1<2>:uw r248.1<2;1,0>:uw
(W)     mov (8|M0) r244.1<2>:uw r248.0<2;1,0>:uw
(W)     shr (8|M0) r123.0<1>:ud r122.0<1;1,0>:ud 8:uw {I@2}
(W)     shr (8|M0) r121.0<1>:ud r244.0<1;1,0>:ud 8:uw {I@2}
(W)     bfn.0x78 (8|M0) r120.0<1>:ud r244.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@3}
(W)     bfn.0x78 (8|M0) r121.0<1>:ud r121.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@2}
(W)     bfn.0x78 (8|M0) r122.0<1>:ud r122.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@6}
(W)     bfn.0x78 (8|M0) r123.0<1>:ud r123.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@5}
(W)     add (16|M0) r120.0<1>:hf r120.0<1;1,0>:hf -1664.0:hf {I@4}
(W)     add (16|M0) r121.0<1>:hf r121.0<1;1,0>:hf -1664.0:hf {I@3}
(W)     add (16|M0) r122.0<1>:hf r122.0<1;1,0>:hf -1664.0:hf {I@2}
(W)     add (16|M0) r123.0<1>:hf r123.0<1;1,0>:hf -1664.0:hf {I@1}
(W)     mov (8|M0) r126.0<2>:uw r245.1<2;1,0>:uw
(W)     mov (8|M0) r126.1<2>:uw r249.1<2;1,0>:uw
(W)     mov (8|M0) r245.1<2>:uw r249.0<2;1,0>:uw
(W)     shr (8|M0) r127.0<1>:ud r126.0<1;1,0>:ud 8:uw {I@2}
(W)     shr (8|M0) r125.0<1>:ud r245.0<1;1,0>:ud 8:uw {I@2}
(W)     bfn.0x78 (8|M0) r124.0<1>:ud r245.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@3}
(W)     bfn.0x78 (8|M0) r125.0<1>:ud r125.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@2}
(W)     bfn.0x78 (8|M0) r126.0<1>:ud r126.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@6}
(W)     bfn.0x78 (8|M0) r127.0<1>:ud r127.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@5}
(W)     add (16|M0) r124.0<1>:hf r124.0<1;1,0>:hf -1664.0:hf {I@4}
(W)     add (16|M0) r125.0<1>:hf r125.0<1;1,0>:hf -1664.0:hf {I@3}
(W)     add (16|M0) r126.0<1>:hf r126.0<1;1,0>:hf -1664.0:hf {I@2}
(W)     add (16|M0) r127.0<1>:hf r127.0<1;1,0>:hf -1664.0:hf {I@1}
(W)     mov (8|M0) r130.0<2>:uw r246.1<2;1,0>:uw
(W)     mov (8|M0) r130.1<2>:uw r250.1<2;1,0>:uw
(W)     mov (8|M0) r246.1<2>:uw r250.0<2;1,0>:uw
(W)     shr (8|M0) r131.0<1>:ud r130.0<1;1,0>:ud 8:uw {I@2}
(W)     shr (8|M0) r129.0<1>:ud r246.0<1;1,0>:ud 8:uw {I@2}
(W)     bfn.0x78 (8|M0) r128.0<1>:ud r246.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@3}
(W)     bfn.0x78 (8|M0) r129.0<1>:ud r129.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@2}
(W)     bfn.0x78 (8|M0) r130.0<1>:ud r130.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@6}
(W)     bfn.0x78 (8|M0) r131.0<1>:ud r131.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@5}
(W)     add (16|M0) r128.0<1>:hf r128.0<1;1,0>:hf -1664.0:hf {I@4}
(W)     add (16|M0) r129.0<1>:hf r129.0<1;1,0>:hf -1664.0:hf {I@3}
(W)     add (16|M0) r130.0<1>:hf r130.0<1;1,0>:hf -1664.0:hf {I@2}
(W)     add (16|M0) r131.0<1>:hf r131.0<1;1,0>:hf -1664.0:hf {I@1}
(W)     mov (8|M0) r134.0<2>:uw r247.1<2;1,0>:uw
(W)     mov (8|M0) r134.1<2>:uw r251.1<2;1,0>:uw
(W)     mov (8|M0) r247.1<2>:uw r251.0<2;1,0>:uw
(W)     shr (8|M0) r135.0<1>:ud r134.0<1;1,0>:ud 8:uw {I@2}
(W)     shr (8|M0) r133.0<1>:ud r247.0<1;1,0>:ud 8:uw {I@2}
(W)     bfn.0x78 (8|M0) r132.0<1>:ud r247.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@3}
(W)     bfn.0x78 (8|M0) r133.0<1>:ud r133.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@2}
(W)     bfn.0x78 (8|M0) r134.0<1>:ud r134.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@6}
(W)     bfn.0x78 (8|M0) r135.0<1>:ud r135.0<1;0>:ud r15.0<0;0>:ud r15.1<0>:ud {I@5}
(W)     add (16|M0) r132.0<1>:hf r132.0<1;1,0>:hf -1664.0:hf {I@4}
(W)     add (16|M0) r133.0<1>:hf r133.0<1;1,0>:hf -1664.0:hf {I@3}
(W)     add (16|M0) r134.0<1>:hf r134.0<1;1,0>:hf -1664.0:hf {I@2}
(W)     add (16|M0) r135.0<1>:hf r135.0<1;1,0>:hf -1664.0:hf {I@1}
// The dword holds the scales of two blocks: r3.6 is 16 for an odd block.
(W)     shr (8|M0) r168.0<1>:ud r253.0<1;1,0>:ud r3.6<0;1,0>:ud
(W)     mov (8|M0) r169.0<1>:f r168.0<2;1,0>:hf {I@1}
(W)     cmp (8|M0) (lt)f0.0 null<1>:d r4.3<0;1,0>:d 31:w
(W)     shl (8|M0) r186.0<1>:ud r5.3<0;1,0>:ud 2:w
(W)     add (8|M0) r186.0<1>:ud r186.0<1;1,0>:ud r8.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r185.0<1>:ud r9.0<1;1,0>:ud r5.4<0;1,0>:ud
(W)     add (1|M0) r5.3<1>:ud r5.3<0;1,0>:ud 256:uw
(W)     add (1|M0) r5.4<1>:ud r5.4<0;1,0>:ud 16:uw
(W&f0.0) send.ugm (8|M0) r244 r186 null:0 a0.2 0x22804500 {ExBSO,A@1,$11}
(W&f0.0) send.ugm (8|M0) r253 r185 null:0 a0.3 0x22100500 {ExBSO,A@1,$12}
        sync.allwr ($0,$2)
        sync.nop null {F@1}
        dpas.8x4 (8|M0) r172:f null:f r120:hf r56.0:hf {$9}
        dpas.8x4 (8|M0) r176:f null:f r120:hf r88.0:hf {$10}
        sync.nop null {$9.dst}
        dpas.8x4 (8|M0) r172:f r172:f r128:hf r60.0:hf {$9}
        sync.nop null {$10.dst}
        dpas.8x4 (8|M0) r176:f r176:f r128:hf r92.0:hf {$10}
        sync.nop null {$9.dst}
        dpas.8x4 (8|M0) r172:f r172:f r120:hf r64.0:hf {$9}
        sync.nop null {$10.dst}
        dpas.8x4 (8|M0) r176:f r176:f r120:hf r96.0:hf {$10}
        sync.nop null {$9.dst}
        dpas.8x4 (8|M0) r172:f r172:f r128:hf r68.0:hf {$9}
        sync.nop null {$10.dst}
        dpas.8x4 (8|M0) r176:f r176:f r128:hf r100.0:hf {$10}
        sync.nop null {$9.dst}
(W)     mad (8|M0) r48.0<1>:f r48.0<1;0>:f r172.0<1;0>:f r169.0<1>:f
(W)     mad (8|M0) r49.0<1>:f r49.0<1;0>:f r173.0<1;0>:f r169.0<1>:f
(W)     mad (8|M0) r50.0<1>:f r50.0<1;0>:f r174.0<1;0>:f r169.0<1>:f
(W)     mad (8|M0) r51.0<1>:f r51.0<1;0>:f r175.0<1;0>:f r169.0<1>:f
        sync.nop null {$10.dst}
(W)     mad (8|M0) r52.0<1>:f r52.0<1;0>:f r176.0<1;0>:f r169.0<1>:f
(W)     mad (8|M0) r53.0<1>:f r53.0<1;0>:f r177.0<1;0>:f r169.0<1>:f
(W)     mad (8|M0) r54.0<1>:f r54.0<1;0>:f r178.0<1;0>:f r169.0<1>:f
(W)     mad (8|M0) r55.0<1>:f r55.0<1;0>:f r179.0<1;0>:f r169.0<1>:f
Lflush:
// Rank sums of four chunks (32 blocks) at a time: 256 additions in a row would triple the rounding error. The total so far waits in this
// group's part of the output, which gets its real values only behind the last barrier: thread i has 256 bytes a live tile from r3.3 on.
// Only for whole tiles; with a partial one the area could reach past the end.
(W)     and (1|M0) (ne)f0.0 null<1>:ud r4.1<0;1,0>:ud 7:uw
(W&f0.0) jmpi Lshare
(W)     and (1|M0) r14.0<1>:ud r4.3<0;1,0>:ud 3:uw
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r14.0<0;1,0>:ud 3:uw {I@1}
(W&f0.0) jmpi Lshare
        sync.allwr ($0,$1,$2,$3)
(W)     mov (1|M0) r190.0<1>:ud r3.3<0;1,0>:ud {A@1}
(W)     add (1|M0) r191.0<1>:ud r3.3<0;1,0>:ud 256:uw
(W)     add (1|M0) r192.0<1>:ud r3.3<0;1,0>:ud 512:uw
(W)     add (1|M0) r193.0<1>:ud r3.3<0;1,0>:ud 768:uw
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r4.3<0;1,0>:d 3:w
(W&f0.0) jmpi Lkeep
(W)     send.ugm (1|M0) r56 r190 null:0 a0.4 0x2280F500 {ExBSO,A@1,$0}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r4.2<0;1,0>:ud 1:uw
(W&f0.0) send.ugm (1|M0) r64 r191 null:0 a0.4 0x2280F500 {ExBSO,A@1,$1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r4.2<0;1,0>:ud 2:uw
(W&f0.0) send.ugm (1|M0) r72 r192 null:0 a0.4 0x2280F500 {ExBSO,A@1,$2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r4.2<0;1,0>:ud 3:uw
(W&f0.0) send.ugm (1|M0) r80 r193 null:0 a0.4 0x2280F500 {ExBSO,A@1,$3}
        sync.allwr ($0,$1,$2,$3)
(W)     add (16|M0) r16.0<1>:f r16.0<1;1,0>:f r56.0<1;1,0>:f {F@1}
(W)     add (16|M0) r18.0<1>:f r18.0<1;1,0>:f r58.0<1;1,0>:f
(W)     add (16|M0) r20.0<1>:f r20.0<1;1,0>:f r60.0<1;1,0>:f
(W)     add (16|M0) r22.0<1>:f r22.0<1;1,0>:f r62.0<1;1,0>:f
(W)     add (16|M0) r24.0<1>:f r24.0<1;1,0>:f r64.0<1;1,0>:f
(W)     add (16|M0) r26.0<1>:f r26.0<1;1,0>:f r66.0<1;1,0>:f
(W)     add (16|M0) r28.0<1>:f r28.0<1;1,0>:f r68.0<1;1,0>:f
(W)     add (16|M0) r30.0<1>:f r30.0<1;1,0>:f r70.0<1;1,0>:f
(W)     add (16|M0) r32.0<1>:f r32.0<1;1,0>:f r72.0<1;1,0>:f
(W)     add (16|M0) r34.0<1>:f r34.0<1;1,0>:f r74.0<1;1,0>:f
(W)     add (16|M0) r36.0<1>:f r36.0<1;1,0>:f r76.0<1;1,0>:f
(W)     add (16|M0) r38.0<1>:f r38.0<1;1,0>:f r78.0<1;1,0>:f
(W)     add (16|M0) r40.0<1>:f r40.0<1;1,0>:f r80.0<1;1,0>:f
(W)     add (16|M0) r42.0<1>:f r42.0<1;1,0>:f r82.0<1;1,0>:f
(W)     add (16|M0) r44.0<1>:f r44.0<1;1,0>:f r84.0<1;1,0>:f
(W)     add (16|M0) r46.0<1>:f r46.0<1;1,0>:f r86.0<1;1,0>:f
(W)     cmp (1|M0) (ge)f0.0 null<1>:d r4.3<0;1,0>:d 31:w
(W&f0.0) jmpi Lshare
Lkeep:
(W)     send.ugm (1|M0) null r190 r16:8 a0.4 0x2200F504 {ExBSO,A@1,$0}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r4.2<0;1,0>:ud 1:uw
(W&f0.0) send.ugm (1|M0) null r191 r24:8 a0.4 0x2200F504 {ExBSO,A@1,$1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r4.2<0;1,0>:ud 2:uw
(W&f0.0) send.ugm (1|M0) null r192 r32:8 a0.4 0x2200F504 {ExBSO,A@1,$2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r4.2<0;1,0>:ud 3:uw
(W&f0.0) send.ugm (1|M0) null r193 r40:8 a0.4 0x2200F504 {ExBSO,A@1,$3}
        sync.allrd ($0,$1,$2,$3)
(W)     mov (16|M0) r16.0<1>:f 0.0:f
(W)     mov (16|M0) r18.0<1>:f 0.0:f
(W)     mov (16|M0) r20.0<1>:f 0.0:f
(W)     mov (16|M0) r22.0<1>:f 0.0:f
(W)     mov (16|M0) r24.0<1>:f 0.0:f
(W)     mov (16|M0) r26.0<1>:f 0.0:f
(W)     mov (16|M0) r28.0<1>:f 0.0:f
(W)     mov (16|M0) r30.0<1>:f 0.0:f
(W)     mov (16|M0) r32.0<1>:f 0.0:f
(W)     mov (16|M0) r34.0<1>:f 0.0:f
(W)     mov (16|M0) r36.0<1>:f 0.0:f
(W)     mov (16|M0) r38.0<1>:f 0.0:f
(W)     mov (16|M0) r40.0<1>:f 0.0:f
(W)     mov (16|M0) r42.0<1>:f 0.0:f
(W)     mov (16|M0) r44.0<1>:f 0.0:f
(W)     mov (16|M0) r46.0<1>:f 0.0:f
        sync.nop null {A@1}
Lshare:
(W)     cmp (1|M0) (ge)f0.0 null<1>:d r4.3<0;1,0>:d 31:w
(W&f0.0) jmpi Lsums
(W)     add (1|M0) r4.3<1>:d r4.3<0;1,0>:d 1:w
(W)     send.slm (1|M0) r184 r255 null:0 0x0 0x0210001F {$13}
(W)     add (1|M0) r4.4<1>:ud r4.5<0;1,0>:ud r3.7<0;1,0>:ud
(W)     xor (1|M0) r4.5<1>:ud r4.5<0;1,0>:ud 0x8000:uw
(W)     mov (8|M0) null<1>:ud r184.0<1;1,0>:ud {$13.dst}
(W)     send.gtwy (1|M0) null r254 null:0 0x0 0x02000004 {A@1,$13}
(W)     sync.bar null
(W)     jmpi Lchunk
Lsums:
// Every pair has a part of two tiles' gate sums. They go to the first buffer, which nobody reads any more:
// [block][pair of tiles][half][tile][token % 4][row].
(W&~f1.1) jmpi Lgathered
(W)     shr (1|M0) r14.0<1>:ud r4.0<0;1,0>:ud 1:w
(W)     and (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 7:uw {A@1}
(W)     shl (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 10:w {A@1}
(W)     shr (1|M0) r14.1<1>:ud r4.0<0;1,0>:ud 4:w
(W)     shl (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 9:w {A@1}
(W)     and (1|M0) r14.2<1>:ud r4.0<0;1,0>:ud 1:uw
(W)     shl (1|M0) r14.2<1>:ud r14.2<0;1,0>:ud 8:w {A@1}
(W)     add3 (1|M0) r190.0<1>:d r14.0<0;0>:d r14.1<0;0>:d r14.2<0>:d {A@1}
(W)     send.slm (1|M0) null r190 r48:8 0x0 0x0200E704 {A@1,$0}
Lgathered:
        sync.allrd null
(W)     send.slm (1|M0) r184 r255 null:0 0x0 0x0210001F {$13}
(W)     mov (8|M0) null<1>:ud r184.0<1;1,0>:ud {$13.dst}
(W)     send.gtwy (1|M0) null r254 null:0 0x0 0x02000004 {A@1,$14}
(W)     sync.bar null
(W&~f1.0) jmpi Lrows
// Thread t adds the eight parts of token t. Lane = block, one register a gate.
(W)     mov (8|M0) r1.0<1>:uw 0x76543210:v
(W)     shl (8|M0) r191.0<1>:ud r1.0<1;1,0>:uw 10:w {A@1}
(W)     shr (1|M0) r14.0<1>:ud r4.0<0;1,0>:ud 4:w
(W)     shl (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 9:w {A@1}
(W)     shr (1|M0) r14.1<1>:ud r4.0<0;1,0>:ud 2:w
(W)     and (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:uw {A@1}
(W)     shl (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 8:w {A@1}
(W)     shr (1|M0) r14.2<1>:ud r4.0<0;1,0>:ud 3:w
(W)     and (1|M0) r14.2<1>:ud r14.2<0;1,0>:ud 1:uw {A@1}
(W)     shl (1|M0) r14.2<1>:ud r14.2<0;1,0>:ud 7:w {A@1}
(W)     and (1|M0) r14.3<1>:ud r4.0<0;1,0>:ud 3:uw
(W)     shl (1|M0) r14.3<1>:ud r14.3<0;1,0>:ud 5:w {A@1}
(W)     add3 (1|M0) r14.0<1>:d r14.0<0;0>:d r14.1<0;0>:d r14.2<0>:d {A@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r14.3<0;1,0>:ud {A@1}
(W)     add (8|M0) r191.0<1>:ud r191.0<1;1,0>:ud r14.0<0;1,0>:ud {A@1}
(W)     send.slm (8|M0) r56 r191 null:0 0x0 0x02403500 {A@1,$0}
        sync.nop null {$0.dst}
(W)     mov (4|M0) r60.0<1>:ud r56.4<1;1,0>:ud
(W)     mov (4|M0) r61.0<1>:ud r57.4<1;1,0>:ud
(W)     mov (4|M0) r62.0<1>:ud r58.4<1;1,0>:ud
(W)     mov (4|M0) r63.0<1>:ud r59.4<1;1,0>:ud
(W)     add (4|M0) r56.0<1>:f r56.0<1;1,0>:f r60.0<1;1,0>:f {A@1}
(W)     add (4|M0) r57.0<1>:f r57.0<1;1,0>:f r61.0<1;1,0>:f {A@1}
(W)     add (4|M0) r58.0<1>:f r58.0<1;1,0>:f r62.0<1;1,0>:f {A@1}
(W)     add (4|M0) r59.0<1>:f r59.0<1;1,0>:f r63.0<1;1,0>:f {A@1}
(W)     mov (2|M0) r60.0<1>:ud r56.2<1;1,0>:ud {A@1}
(W)     mov (2|M0) r61.0<1>:ud r57.2<1;1,0>:ud {A@1}
(W)     mov (2|M0) r62.0<1>:ud r58.2<1;1,0>:ud {A@1}
(W)     mov (2|M0) r63.0<1>:ud r59.2<1;1,0>:ud {A@1}
(W)     add (2|M0) r56.0<1>:f r56.0<1;1,0>:f r60.0<1;1,0>:f {A@1}
(W)     add (2|M0) r57.0<1>:f r57.0<1;1,0>:f r61.0<1;1,0>:f {A@1}
(W)     add (2|M0) r58.0<1>:f r58.0<1;1,0>:f r62.0<1;1,0>:f {A@1}
(W)     add (2|M0) r59.0<1>:f r59.0<1;1,0>:f r63.0<1;1,0>:f {A@1}
(W)     add (1|M0) r64.0<1>:f r56.0<0;1,0>:f r56.1<0;1,0>:f {A@1}
(W)     add (1|M0) r64.1<1>:f r57.0<0;1,0>:f r57.1<0;1,0>:f {A@1}
(W)     add (1|M0) r64.2<1>:f r58.0<0;1,0>:f r58.1<0;1,0>:f {A@1}
(W)     add (1|M0) r64.3<1>:f r59.0<0;1,0>:f r59.1<0;1,0>:f {A@1}
(W)     mul (4|M0) r64.0<1>:f r64.0<1;1,0>:f 0x3C000000:f {A@1}
(W)     add (1|M0) r14.0<1>:ud r4.7<0;1,0>:ud r4.0<0;1,0>:ud
(W)     mul (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 1040:uw {A@1}
(W)     add (1|M0) r192.0<1>:ud r14.0<0;1,0>:ud 1024:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r4.0<0;1,0>:ud r4.1<0;1,0>:ud
(W&f0.0) send.ugm (1|M0) null r192 r64:1 a0.4 0x2200B504 {ExBSO,A@1,$3}
Lrows:
// Rank rows: undo the 32 and take the quarter (2^-7), then SiLU with the same split exponential and scaled reciprocal as decode.
        sync.allrd null
(W)     mov (8|M0) r1.0<1>:uw 0x76543210:v {A@1}
(W)     mov (1|M0) r5.0<1>:ud 0:ud
(W)     mov (1|M0) a0.12<1>:uw 512:uw
(W)     mul (1|M0) r5.1<1>:ud r4.7<0;1,0>:ud 1040:uw
(W)     shl (1|M0) r5.2<1>:ud r4.0<0;1,0>:ud 5:w
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r5.2<0;1,0>:ud {A@1}
(W)     shl (1|M0) r5.3<1>:ud r4.7<0;1,0>:ud 10:w
(W)     shl (1|M0) r5.4<1>:ud r4.0<0;1,0>:ud 8:w
(W)     shl (8|M0) r67.0<1>:ud r1.0<1;1,0>:uw 5:w {A@1}
(W)     add3 (8|M0) r67.0<1>:d r67.0<1;0>:d r5.3<0;0>:d r5.4<0>:d {A@1}
Lout:
(W)     mul (8|M0) r60.0<1>:f r[a0.12]<1;1,0>:f 0x3C000000:f {A@1}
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
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.2<0;1,0>:ud 0:uw
(W&f0.0) jmpi Ltiles
(W)     mov (1|M0) r69.0<1>:ud r5.1<0;1,0>:ud
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud 1040:uw
(W)     send.ugm (1|M0) null r69 r68:1 a0.4 0x2200C504 {ExBSO,A@1,$2}
(W)     jmpi Lstored
Ltiles:
// Value r of eight adjacent tokens side by side, for hc_up_mix_gdn: byte (t / 8) * 8192 + r * 32 + t % 8 * 4.
(W)     and (1|M0) r5.5<1>:ud r5.0<0;1,0>:ud 0xFFFFFFF8:ud
(W)     and (1|M0) r5.6<1>:ud r5.0<0;1,0>:ud 7:ud
(W)     shl (1|M0) r5.5<1>:ud r5.5<0;1,0>:ud 10:w {I@2}
(W)     shl (1|M0) r5.6<1>:ud r5.6<0;1,0>:ud 2:w {I@2}
(W)     add3 (8|M0) r69.0<1>:d r67.0<1;0>:d r5.5<0;0>:d r5.6<0>:d {I@1}
(W)     send.ugm (8|M0) null r69 r68:1 a0.5 0x22000504 {ExBSO,A@1,$2}
Lstored:
        sync.allrd ($2)
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 1:uw
(W)     add (1|M0) a0.12<1>:uw a0.12<0;1,0>:uw 32:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r5.0<0;1,0>:ud r4.1<0;1,0>:ud {I@2}
(W&f0.0) jmpi Lout
Ldone:
        sync.allrd null
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
