// Attention of heads of 128 over the text prefix's keys and then the image's, and the result packed as INT16 for the
// output projection. FP16 operands, FP32 sums. Args: q, prefix, image, words, m, prefix_count, image_count, heads, causal.
// A thread: one head, 8 queries. 64 threads a group: 512 queries of one head, so a core loads each key and value once.
// Grid (query tiles / 64, heads). Threads 2n and 2n + 1 share keys and values: each loads half of the rows (dpasw).
// causal: image is a list instead, how many keys each query may see: [m rounded up to 16] uint32; image_count is 0.
// Jumps depend on the counts, causal and the group of keys, which are the same in both.
//
// q[head][query tile of 8, their number rounded up to even][8 dim groups of 16]: 8 registers, dword i * 8 + l = dims 2i, 2i + 1
//   of query l.
// prefix, image [head][group of 16 keys][half]: 4096 bytes in the order they are used. Half 0 has rows 0-3, half 1 rows 4-7:
//   for each dim group g, for key tiles 0 and 1: 4 keys (32 bytes each: 16 dims); then for 16 channel tiles: 4 channels
//   (32 bytes each: the 16 keys).
// words: see dit_proj_q4k. A thread writes half of a tile of 16 tokens for four blocks of 32 channels.
//
// The softmax runs along the keys 16 at a time: a new maximum rescales what has been summed.
// Many threads that miss the same line in L1 at once each fetch it from L2. So the 64 threads load every line of a key group
// once, two lines each, four groups before it is used. A prefetch message has no effect here.
// r1.0 r1.1 the two lines, r1.7 128 * thread; r2.0 address of the next piece (512 bytes), r2.1 key groups left, r2.2 first key, r2.3 keys, r2.5 query tile, r2.6 output;
// r3 highest score, r4 sum of the weights, r5 rescaling, r6 temporary, r7 what the line loads bring, unused; r8..15 weights;
// r16..23 r24..31 scores of key tiles 0 and 1; r32..47 r48..63 pieces; r64 + 8c + i the sums of channel 8c + i (lane = query);
// r192 + 8g the queries. $0 $1 scores, $2 $3 pieces, $4-$7 sums, $8-$13 $15 math, $14 lines.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {$0.dst}
(W)     mov (1|M0) a0.1<1>:ud r1.5<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.0<1>:ud r1.6<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.2<1>:ud r1.7<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.3<1>:ud r2.0<0;1,0>:ud {A@1}
// r2.5 query tile, r6.0 query tiles rounded up to even
(W)     and (1|M0) r6.1<1>:ud r0.2<0;1,0>:ud 0xFF:ud {A@1}
(W)     shl (1|M0) r2.5<1>:ud r0.1<0;1,0>:ud 6:w {A@1}
(W)     add (1|M0) r2.5<1>:ud r2.5<0;1,0>:ud r6.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r6.0<1>:ud r1.0<0;1,0>:ud 7:uw {A@1}
(W)     shr (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 3:w {A@1}
(W)     and (1|M0) r6.2<1>:ud r2.5<0;1,0>:ud 0xFFFFFFFE:ud {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r6.2<0;1,0>:ud r6.0<0;1,0>:ud {A@1}
(W&f0.0) jmpi LEnd
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 1:uw {A@1}
(W)     and (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 0xFFFFFFFE:ud {A@1}
// the queries
(W)     mul (1|M0) r2.0<1>:ud r6.0<0;1,0>:ud r0.12<0;1,0>:uw {A@1}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud r2.5<0;1,0>:ud {A@1}
(W)     shl (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 11:w {A@1}
(W)     add (1|M0) r8.0<1>:ud r2.0<0;1,0>:ud 512:uw {A@1}
(W)     add (1|M0) r9.0<1>:ud r2.0<0;1,0>:ud 1024:uw {A@1}
(W)     add (1|M0) r10.0<1>:ud r2.0<0;1,0>:ud 1536:uw {A@1}
(W)     send.ugm (1|M0) r192 r2 null:0 a0.1 0x2300F700 {ExBSO,A@1,$8}
(W)     send.ugm (1|M0) r208 r8 null:0 a0.1 0x2300F700 {ExBSO,A@1,$9}
(W)     send.ugm (1|M0) r224 r9 null:0 a0.1 0x2300F700 {ExBSO,A@1,$10}
(W)     send.ugm (1|M0) r240 r10 null:0 a0.1 0x2300F700 {ExBSO,A@1,$11}
// r2.6 output: (tile of 16 tokens * heads + head) * 4 blocks * 1152 bytes
(W)     shr (1|M0) r6.3<1>:ud r2.5<0;1,0>:ud 1:w {A@1}
(W)     mul (1|M0) r6.3<1>:ud r6.3<0;1,0>:ud r1.6<0;1,0>:uw {A@1}
(W)     add (1|M0) r6.3<1>:ud r6.3<0;1,0>:ud r0.6<0;1,0>:ud {A@1}
(W)     mul (1|M0) r2.6<1>:ud r6.3<0;1,0>:ud 4608:uw {A@1}
// r1.3 half, r1.5 r1.6 -ln 2 in two parts, r2.7 source
(W)     and (1|M0) r1.3<1>:ud r6.1<0;1,0>:ud 1:uw {A@1}
(W)     shl (1|M0) r1.7<1>:ud r6.1<0;1,0>:ud 7:w {A@1}
(W)     mov (1|M0) r1.5<1>:ud 0xBF317200:ud {A@1}
(W)     mov (1|M0) r1.6<1>:ud 0xB5BFBE8E:ud {A@1}
(W)     mov (1|M0) r2.7<1>:ud 0x0:ud {A@1}
(W)     mov (1|M0) r2.3<1>:ud r1.1<0;1,0>:ud {A@1}
        mov (8|M0) r3.0<1>:f -1e+30:f
        mov (8|M0) r4.0<1>:ud 0x0:ud {A@1}
(W)     mov (1|M0) a0.8<1>:uw 2048:uw {A@1}
LZero:
(W)     mov (16|M0) r[a0.8]<1>:ud 0x0:ud {A@1}
(W)     mov (16|M0) r[a0.8,64]<1>:ud 0x0:ud
(W)     mov (16|M0) r[a0.8,128]<1>:ud 0x0:ud
(W)     mov (16|M0) r[a0.8,192]<1>:ud 0x0:ud
(W)     add (1|M0) a0.8<1>:uw a0.8<0;1,0>:uw 256:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.8<0;1,0>:uw 6144:uw {A@1}
(W&f0.0) jmpi LZero
        sync.allwr null
        sync.allrd null

// One source: r2.3 keys.
LSource:
(W)     add (1|M0) r2.1<1>:ud r2.3<0;1,0>:ud 15:uw {A@1}
(W)     shr (1|M0) r2.1<1>:ud r2.1<0;1,0>:ud 4:w {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.1<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LNext
(W)     mul (1|M0) r2.0<1>:ud r2.1<0;1,0>:ud r0.12<0;1,0>:uw {A@1}
(W)     shl (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 13:w {A@1}
// r1.0 r1.1: this thread's two lines of a key group. The first four groups at once, then in LGroup the one four ahead.
(W)     add (1|M0) r1.0<1>:ud r2.0<0;1,0>:ud r1.7<0;1,0>:ud {A@1}
(W)     mov (8|M0) r6.0<1>:uw 0x33221100:uv {A@1}
// The last group's line loads of the source before may still be on their way into r7.
        sync.nop null {$14.dst}
(W)     mov (8|M0) r7.0<1>:uw 0x10101010:uv {A@1}
(W)     shl (8|M0) r6.0<1>:ud r6.0<1;1,0>:uw 13:w {A@1}
(W)     shl (8|M0) r7.0<1>:ud r7.0<1;1,0>:uw 6:w {A@1}
(W)     add3 (8|M0) r6.0<1>:ud r6.0<1;0>:ud r7.0<1;0>:ud r1.0<0>:ud {A@1}
(W)     send.ugm (8|M0) r7 r6 null:0 a0.0 0x22100500 {ExBSO,A@1,$14}
(W)     add (1|M0) r1.0<1>:ud r1.0<0;1,0>:ud 32768:d {A@1}
(W)     add (1|M0) r1.1<1>:ud r1.0<0;1,0>:ud 64:uw {A@1}
        sync.nop null {$14.dst}
(W)     shl (1|M0) r6.0<1>:ud r1.3<0;1,0>:ud 12:w {A@1}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud r6.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r2.2<1>:ud 0x0:ud {A@1}
(W)     send.ugm (1|M0) r32 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$2}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$2.src}
(W)     send.ugm (1|M0) r48 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$3}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$3.src}

// 16 keys. f1.1: another group follows.
LGroup:
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r2.1<0;1,0>:ud 1:uw {A@1}
(W)     send.ugm (2|M0) r7 r1 null:0 a0.0 0x22100500 {ExBSO,A@1,$14}
(W)     add (2|M0) r1.0<1>:ud r1.0<1;1,0>:ud 8192:uw {$14.src}
        sync.nop null {$2.dst}
// Each pair of the score dpasw is a macro: one src1, no result of the first read by the second (PRM vol. 2a). Only the
// second has a token, so $0 and $1 take turns from pair to pair.
        dpasw.8x8 (8|M0) r16:f null:f r192:hf r32.0:hf {Atomic}
        dpasw.8x8 (8|M0) r24:f null:f r192:hf r36.0:hf {$0}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r16:f r16:f r200:hf r40.0:hf {Atomic}
        dpasw.8x8 (8|M0) r24:f r24:f r200:hf r44.0:hf {$1}
        sync.allrd ($0,$1)
(W)     send.ugm (1|M0) r32 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$2}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$2.src}
        sync.nop null {$3.dst}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r16:f r16:f r208:hf r48.0:hf {Atomic}
        dpasw.8x8 (8|M0) r24:f r24:f r208:hf r52.0:hf {$0}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r16:f r16:f r216:hf r56.0:hf {Atomic}
        dpasw.8x8 (8|M0) r24:f r24:f r216:hf r60.0:hf {$1}
        sync.allrd ($0,$1)
(W)     send.ugm (1|M0) r48 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$3}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$3.src}
        sync.nop null {$2.dst}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r16:f r16:f r224:hf r32.0:hf {Atomic}
        dpasw.8x8 (8|M0) r24:f r24:f r224:hf r36.0:hf {$0}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r16:f r16:f r232:hf r40.0:hf {Atomic}
        dpasw.8x8 (8|M0) r24:f r24:f r232:hf r44.0:hf {$1}
        sync.allrd ($0,$1)
(W)     send.ugm (1|M0) r32 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$2}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$2.src}
        sync.nop null {$3.dst}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r16:f r16:f r240:hf r48.0:hf {Atomic}
        dpasw.8x8 (8|M0) r24:f r24:f r240:hf r52.0:hf {$0}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r16:f r16:f r248:hf r56.0:hf {Atomic}
        dpasw.8x8 (8|M0) r24:f r24:f r248:hf r60.0:hf {$1}
        sync.allrd ($0,$1)
(W)     send.ugm (1|M0) r48 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$3}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$3.src}
// Keys past the end, or past a causal query, get no weight.
(W)     add (1|M0) r2.4<1>:ud r2.2<0;1,0>:ud 16:uw {A@1}
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r2.4<0;1,0>:ud r2.3<0;1,0>:ud {A@1}
        sync.nop null {$1.dst}
        mul (8|M0) r16.0<1>:f r16.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r17.0<1>:f r17.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r18.0<1>:f r18.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r19.0<1>:f r19.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r20.0<1>:f r20.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r21.0<1>:f r21.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r22.0<1>:f r22.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r23.0<1>:f r23.0<1;1,0>:f 0x3DB504F3:f
        sync.nop null {$1.dst}
        mul (8|M0) r24.0<1>:f r24.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r25.0<1>:f r25.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r26.0<1>:f r26.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r27.0<1>:f r27.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r28.0<1>:f r28.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r29.0<1>:f r29.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r30.0<1>:f r30.0<1;1,0>:f 0x3DB504F3:f
        mul (8|M0) r31.0<1>:f r31.0<1;1,0>:f 0x3DB504F3:f
(W&f0.0) cmp (1|M0) (eq)f0.0 null<1>:ud r1.4<0;1,0>:ud 0x0:ud {I@1}
(W&f0.0) jmpi LAll
// r6: how many keys of this source the lane's query may see: all of them, or with causal as many as the list says
        mov (8|M0) r6.0<1>:d r2.3<0;1,0>:d {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r1.4<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LLimit
(W)     shl (1|M0) r5.0<1>:ud r2.5<0;1,0>:ud 5:w {A@1}
(W)     send.ugm (1|M0) r6 r5 null:0 a0.2 0x2210C500 {ExBSO,A@1,$8}
        sync.nop null {$8.dst}
        sync.nop null {$8.src}
LLimit:
        sel (8|M0) (lt)f0.0 r6.0<1>:d r6.0<1;1,0>:d r2.3<0;1,0>:d {A@1}
(W)     mov (1|M0) r2.4<1>:ud r2.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.8<1>:uw 512:uw {A@1}
LMask:
        cmp (8|M0) (le)f0.0 null<1>:d r6.0<1;1,0>:d r2.4<0;1,0>:d {A@1}
(f0.0)  mov (8|M0) r[a0.8]<1>:f -1e+30:f {A@1}
(W)     add (1|M0) r2.4<1>:ud r2.4<0;1,0>:ud 1:uw {A@1}
(W)     add (1|M0) a0.8<1>:uw a0.8<0;1,0>:uw 32:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.8<0;1,0>:uw 1024:uw {A@1}
(W&f0.0) jmpi LMask
        sync.nop null {A@1}
LAll:
        sel (8|M0) (ge)f0.0 acc0.0<1>:f r16.0<1;1,0>:f r20.0<1;1,0>:f {F@1}
        sel (8|M0) (ge)f0.0 acc1.0<1>:f r17.0<1;1,0>:f r21.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc2.0<1>:f r18.0<1;1,0>:f r22.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc3.0<1>:f r19.0<1;1,0>:f r23.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc4.0<1>:f r24.0<1;1,0>:f r28.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc5.0<1>:f r25.0<1;1,0>:f r29.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc6.0<1>:f r26.0<1;1,0>:f r30.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc7.0<1>:f r27.0<1;1,0>:f r31.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc0.0<1>:f acc0.0<1;1,0>:f acc2.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc4.0<1>:f acc4.0<1;1,0>:f acc6.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc0.0<1>:f acc0.0<1;1,0>:f acc4.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 r6.0<1>:f r3.0<1;1,0>:f acc0.0<1;1,0>:f
// r5 = exp(old highest - new), r3 the new one
        add (8|M0) acc0.0<1>:f r3.0<1;1,0>:f -r6.0<1;1,0>:f {F@1}
        mov (8|M0) r3.0<1>:f r6.0<1;1,0>:f
        mul (8|M0) r5.0<1>:f acc0.0<1;1,0>:f 0x3FB8AA3B:f
        rndz (8|M0) r5.0<1>:f r5.0<1;1,0>:f {F@1}
        cmp (8|M0) (lt)f0.0 null<1>:f acc0.0<1;1,0>:f -105.0:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r5.0<1;0>:f r1.5<0>:f {F@2}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r5.0<1;0>:f r1.6<0>:f
        mul (8|M0) r6.0<1>:f acc0.0<1;1,0>:f 0x3FB8AA3B:f
// the 16 weights exp(score - highest)
        add (8|M0) acc0.0<1>:f r16.0<1;1,0>:f -r3.0<1;1,0>:f {F@7}
        add (8|M0) acc1.0<1>:f r17.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc2.0<1>:f r18.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc3.0<1>:f r19.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc4.0<1>:f r20.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc5.0<1>:f r21.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc6.0<1>:f r22.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc7.0<1>:f r23.0<1;1,0>:f -r3.0<1;1,0>:f
        mul (8|M0) r16.0<1>:f acc0.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r17.0<1>:f acc1.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r18.0<1>:f acc2.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r19.0<1>:f acc3.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r20.0<1>:f acc4.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r21.0<1>:f acc5.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r22.0<1>:f acc6.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r23.0<1>:f acc7.0<1;1,0>:f 0x3FB8AA3B:f
        sync.nop null {F@1}
        math.exp (8|M0) r5.0<1>:f r5.0<1;1,0>:f {$8}
        math.exp (8|M0) r6.0<1>:f r6.0<1;1,0>:f {$9}
        math.exp (8|M0) r16.0<1>:f r16.0<1;1,0>:f {$10}
        math.exp (8|M0) r17.0<1>:f r17.0<1;1,0>:f {$11}
        math.exp (8|M0) r18.0<1>:f r18.0<1;1,0>:f {$12}
        math.exp (8|M0) r19.0<1>:f r19.0<1;1,0>:f {$13}
        math.exp (8|M0) r20.0<1>:f r20.0<1;1,0>:f {$15}
        math.exp (8|M0) r21.0<1>:f r21.0<1;1,0>:f {$8}
        add (8|M0) acc0.0<1>:f r24.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc1.0<1>:f r25.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc2.0<1>:f r26.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc3.0<1>:f r27.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc4.0<1>:f r28.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc5.0<1>:f r29.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc6.0<1>:f r30.0<1;1,0>:f -r3.0<1;1,0>:f
        add (8|M0) acc7.0<1>:f r31.0<1;1,0>:f -r3.0<1;1,0>:f
        mul (8|M0) r24.0<1>:f acc0.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r25.0<1>:f acc1.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r26.0<1>:f acc2.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r27.0<1>:f acc3.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r28.0<1>:f acc4.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r29.0<1>:f acc5.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r30.0<1>:f acc6.0<1;1,0>:f 0x3FB8AA3B:f
        mul (8|M0) r31.0<1>:f acc7.0<1;1,0>:f 0x3FB8AA3B:f
        sync.nop null {$8.dst}
        mul (8|M0) r5.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {$9.dst}
        sync.nop null {F@2}
        math.exp (8|M0) r22.0<1>:f r22.0<1;1,0>:f {$8}
        math.exp (8|M0) r23.0<1>:f r23.0<1;1,0>:f {$9}
        math.exp (8|M0) r24.0<1>:f r24.0<1;1,0>:f {$10}
        math.exp (8|M0) r25.0<1>:f r25.0<1;1,0>:f {$11}
        math.exp (8|M0) r26.0<1>:f r26.0<1;1,0>:f {$12}
        math.exp (8|M0) r27.0<1>:f r27.0<1;1,0>:f {$13}
        math.exp (8|M0) r28.0<1>:f r28.0<1;1,0>:f {$15}
        math.exp (8|M0) r29.0<1>:f r29.0<1;1,0>:f {$8}
(f0.0)  mov (8|M0) r5.0<1>:f 0.0:f
        math.exp (8|M0) r30.0<1>:f r30.0<1;1,0>:f {$9}
        math.exp (8|M0) r31.0<1>:f r31.0<1;1,0>:f {$10}
        sync.allwr ($8,$9,$10,$11,$12,$13,$15)
// r4: the sum of the weights so far
        add (8|M0) acc0.0<1>:f r16.0<1;1,0>:f r24.0<1;1,0>:f
        add (8|M0) acc1.0<1>:f r20.0<1;1,0>:f r28.0<1;1,0>:f
        add (8|M0) acc2.0<1>:f r17.0<1;1,0>:f r25.0<1;1,0>:f
        add (8|M0) acc3.0<1>:f r21.0<1;1,0>:f r29.0<1;1,0>:f
        add (8|M0) acc4.0<1>:f r18.0<1;1,0>:f r26.0<1;1,0>:f
        add (8|M0) acc5.0<1>:f r22.0<1;1,0>:f r30.0<1;1,0>:f
        add (8|M0) acc6.0<1>:f r19.0<1;1,0>:f r27.0<1;1,0>:f
        add (8|M0) acc7.0<1>:f r23.0<1;1,0>:f r31.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r5.0<1;0>:f r4.0<1>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r4.0<1>:f acc0.0<1;1,0>:f acc6.0<1;1,0>:f
// r8..15: the weights as FP16, two keys a dword
        mov (8|M0) r8.0<2>:hf r16.0<1;1,0>:f
        mov (8|M0) r9.0<2>:hf r18.0<1;1,0>:f
        mov (8|M0) r10.0<2>:hf r20.0<1;1,0>:f
        mov (8|M0) r11.0<2>:hf r22.0<1;1,0>:f
        mov (8|M0) r12.0<2>:hf r24.0<1;1,0>:f
        mov (8|M0) r13.0<2>:hf r26.0<1;1,0>:f
        mov (8|M0) r14.0<2>:hf r28.0<1;1,0>:f
        mov (8|M0) r15.0<2>:hf r30.0<1;1,0>:f
        mov (8|M0) r17.0<2>:hf r17.0<1;1,0>:f
        mov (8|M0) r19.0<2>:hf r19.0<1;1,0>:f
        mov (8|M0) r21.0<2>:hf r21.0<1;1,0>:f
        mov (8|M0) r23.0<2>:hf r23.0<1;1,0>:f
        mov (8|M0) r25.0<2>:hf r25.0<1;1,0>:f
        mov (8|M0) r27.0<2>:hf r27.0<1;1,0>:f
        mov (8|M0) r29.0<2>:hf r29.0<1;1,0>:f
        mov (8|M0) r31.0<2>:hf r31.0<1;1,0>:f
        sync.nop null {F@1}
        mov (8|M0) r8.1<2>:uw r17.0<2;1,0>:uw
        mov (8|M0) r9.1<2>:uw r19.0<2;1,0>:uw
        mov (8|M0) r10.1<2>:uw r21.0<2;1,0>:uw
        mov (8|M0) r11.1<2>:uw r23.0<2;1,0>:uw
        mov (8|M0) r12.1<2>:uw r25.0<2;1,0>:uw
        mov (8|M0) r13.1<2>:uw r27.0<2;1,0>:uw
        mov (8|M0) r14.1<2>:uw r29.0<2;1,0>:uw
        mov (8|M0) r15.1<2>:uw r31.0<2;1,0>:uw
// The values, channels 8c..8c + 7 at a time: sums * r5 + values * weights.
        sync.allwr ($4,$5,$6,$7)
        mul (8|M0) r64.0<1>:f r64.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r65.0<1>:f r65.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r66.0<1>:f r66.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r67.0<1>:f r67.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r68.0<1>:f r68.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r69.0<1>:f r69.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r70.0<1>:f r70.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r71.0<1>:f r71.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {$2.dst}
        sync.nop null {I@1}
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r64:f r64:f r8:hf r32.0:hf {$4}
        mul (8|M0) r72.0<1>:f r72.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r73.0<1>:f r73.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r74.0<1>:f r74.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r75.0<1>:f r75.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r76.0<1>:f r76.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r77.0<1>:f r77.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r78.0<1>:f r78.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r79.0<1>:f r79.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r72:f r72:f r8:hf r36.0:hf {$5}
        mul (8|M0) r80.0<1>:f r80.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r82.0<1>:f r82.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r83.0<1>:f r83.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r84.0<1>:f r84.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r85.0<1>:f r85.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r86.0<1>:f r86.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r87.0<1>:f r87.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r80:f r80:f r8:hf r40.0:hf {$6}
        mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r88:f r88:f r8:hf r44.0:hf {$7}
        mul (8|M0) r96.0<1>:f r96.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r97.0<1>:f r97.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r98.0<1>:f r98.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r99.0<1>:f r99.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r100.0<1>:f r100.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r101.0<1>:f r101.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r102.0<1>:f r102.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r103.0<1>:f r103.0<1;1,0>:f r5.0<1;1,0>:f
        sync.allrd ($4,$5,$6,$7)
(W)     send.ugm (1|M0) r32 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$2}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$2.src}
        sync.nop null {$3.dst}
        dpasw.8x8 (8|M0) r96:f r96:f r8:hf r48.0:hf {$4}
        mul (8|M0) r104.0<1>:f r104.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r105.0<1>:f r105.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r106.0<1>:f r106.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r107.0<1>:f r107.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r108.0<1>:f r108.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r109.0<1>:f r109.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r110.0<1>:f r110.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r111.0<1>:f r111.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r104:f r104:f r8:hf r52.0:hf {$5}
        mul (8|M0) r112.0<1>:f r112.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r113.0<1>:f r113.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r114.0<1>:f r114.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r115.0<1>:f r115.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r116.0<1>:f r116.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r117.0<1>:f r117.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r118.0<1>:f r118.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r119.0<1>:f r119.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r112:f r112:f r8:hf r56.0:hf {$6}
        mul (8|M0) r120.0<1>:f r120.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r121.0<1>:f r121.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r122.0<1>:f r122.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r123.0<1>:f r123.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r124.0<1>:f r124.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r125.0<1>:f r125.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r126.0<1>:f r126.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r127.0<1>:f r127.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r120:f r120:f r8:hf r60.0:hf {$7}
        mul (8|M0) r128.0<1>:f r128.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r129.0<1>:f r129.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r130.0<1>:f r130.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r131.0<1>:f r131.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r132.0<1>:f r132.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r133.0<1>:f r133.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r134.0<1>:f r134.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r135.0<1>:f r135.0<1;1,0>:f r5.0<1;1,0>:f
        sync.allrd ($4,$5,$6,$7)
(W)     send.ugm (1|M0) r48 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$3}
// past the partner's half
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 4608:uw {$3.src}
        sync.nop null {$2.dst}
        dpasw.8x8 (8|M0) r128:f r128:f r8:hf r32.0:hf {$4}
        mul (8|M0) r136.0<1>:f r136.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r137.0<1>:f r137.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r138.0<1>:f r138.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r139.0<1>:f r139.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r140.0<1>:f r140.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r141.0<1>:f r141.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r142.0<1>:f r142.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r143.0<1>:f r143.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r136:f r136:f r8:hf r36.0:hf {$5}
        mul (8|M0) r144.0<1>:f r144.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r145.0<1>:f r145.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r146.0<1>:f r146.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r147.0<1>:f r147.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r148.0<1>:f r148.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r149.0<1>:f r149.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r150.0<1>:f r150.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r151.0<1>:f r151.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r144:f r144:f r8:hf r40.0:hf {$6}
        mul (8|M0) r152.0<1>:f r152.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r153.0<1>:f r153.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r154.0<1>:f r154.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r155.0<1>:f r155.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r156.0<1>:f r156.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r157.0<1>:f r157.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r158.0<1>:f r158.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r159.0<1>:f r159.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r152:f r152:f r8:hf r44.0:hf {$7}
        mul (8|M0) r160.0<1>:f r160.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r161.0<1>:f r161.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r162.0<1>:f r162.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r163.0<1>:f r163.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r164.0<1>:f r164.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r165.0<1>:f r165.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r166.0<1>:f r166.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r167.0<1>:f r167.0<1;1,0>:f r5.0<1;1,0>:f
        sync.allrd ($4,$5,$6,$7)
(W&f1.1) send.ugm (1|M0) r32 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$2}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$2.src}
        sync.nop null {$3.dst}
        dpasw.8x8 (8|M0) r160:f r160:f r8:hf r48.0:hf {$4}
        mul (8|M0) r168.0<1>:f r168.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r169.0<1>:f r169.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r170.0<1>:f r170.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r171.0<1>:f r171.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r172.0<1>:f r172.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r173.0<1>:f r173.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r174.0<1>:f r174.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r175.0<1>:f r175.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r168:f r168:f r8:hf r52.0:hf {$5}
        mul (8|M0) r176.0<1>:f r176.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r177.0<1>:f r177.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r178.0<1>:f r178.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r179.0<1>:f r179.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r180.0<1>:f r180.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r181.0<1>:f r181.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r182.0<1>:f r182.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r183.0<1>:f r183.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r176:f r176:f r8:hf r56.0:hf {$6}
        mul (8|M0) r184.0<1>:f r184.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r185.0<1>:f r185.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r186.0<1>:f r186.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r187.0<1>:f r187.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r188.0<1>:f r188.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r189.0<1>:f r189.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r190.0<1>:f r190.0<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r191.0<1>:f r191.0<1;1,0>:f r5.0<1;1,0>:f
        sync.nop null {F@1}
        dpasw.8x8 (8|M0) r184:f r184:f r8:hf r60.0:hf {$7}
(W)     add (1|M0) r2.1<1>:ud r2.1<0;1,0>:ud -1:w
(W)     add (1|M0) r2.2<1>:ud r2.2<0;1,0>:ud 16:uw
        sync.allrd ($4,$5,$6,$7)
(W&f1.1) send.ugm (1|M0) r48 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$3}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$3.src}
(W&f1.1) jmpi LGroup

LNext:
(W)     add (1|M0) r2.7<1>:ud r2.7<0;1,0>:ud 1:uw {A@1}
(W)     mov (1|M0) a0.0<1>:ud a0.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) r2.3<1>:ud r1.2<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r2.7<0;1,0>:ud 2:uw {A@1}
(W&f0.0) jmpi LSource

// The result, sums / r4, as INT16: per 32 channels the largest value and the sum of the integers of each query.
        sync.allwr null
        sync.allrd null
        sync.nop null {A@1}
        math.inv (8|M0) r5.0<1>:f r4.0<1;1,0>:f {$0}
(W)     and (1|M0) r2.4<1>:ud r2.5<0;1,0>:ud 1:uw {A@1}
// r7: each query's place in the high bytes; r3.0, r8.0 the scales and sums
(W)     mov (8|M0) r6.0<1>:uw 0x32103210:uv {A@1}
(W)     mov (8|M0) r6.8<1>:uw 0x11110000:uv {A@1}
        shl (8|M0) r7.0<1>:ud r6.0<1;1,0>:uw 5:w {A@1}
        shl (8|M0) r6.0<1>:ud r6.8<1;1,0>:uw 9:w {A@1}
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r6.0<1;1,0>:ud {A@1}
(W)     shl (1|M0) r2.1<1>:ud r2.4<0;1,0>:ud 8:w {A@1}
(W)     add (1|M0) r2.1<1>:ud r2.1<0;1,0>:ud 128:uw {A@1}
(W)     add (1|M0) r2.1<1>:ud r2.1<0;1,0>:ud r2.6<0;1,0>:ud {A@1}
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r2.1<0;1,0>:ud {A@1}
(W)     shl (1|M0) r2.4<1>:ud r2.4<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) r3.0<1>:ud r2.6<0;1,0>:ud r2.4<0;1,0>:ud {A@1}
(W)     add (1|M0) r8.0<1>:ud r3.0<0;1,0>:ud 64:uw {A@1}
(W)     mov (1|M0) r2.1<1>:ud 4:uw {A@1}
(W)     mov (1|M0) r2.2<1>:ud 0x4F800000:ud {A@1}
(W)     mov (1|M0) r2.3<1>:ud 0x00FF00FF:ud {A@1}
(W)     mov (1|M0) a0.8<1>:uw 2048:uw {A@1}
(W)     mov (1|M0) a0.9<1>:uw 2560:uw {A@1}
        sync.nop null {$0.dst}
LPack:
        sync.nop null {A@1}
        mul (8|M0) r16.0<1>:f r[a0.8]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r17.0<1>:f r[a0.8,32]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r18.0<1>:f r[a0.8,64]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r19.0<1>:f r[a0.8,96]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r20.0<1>:f r[a0.8,128]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r21.0<1>:f r[a0.8,160]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r22.0<1>:f r[a0.8,192]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r[a0.8,224]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r24.0<1>:f r[a0.8,256]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r25.0<1>:f r[a0.8,288]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r26.0<1>:f r[a0.8,320]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r27.0<1>:f r[a0.8,352]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r28.0<1>:f r[a0.8,384]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r29.0<1>:f r[a0.8,416]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r30.0<1>:f r[a0.8,448]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r31.0<1>:f r[a0.8,480]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r32.0<1>:f r[a0.9]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r33.0<1>:f r[a0.9,32]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r34.0<1>:f r[a0.9,64]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r35.0<1>:f r[a0.9,96]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r36.0<1>:f r[a0.9,128]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r37.0<1>:f r[a0.9,160]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r38.0<1>:f r[a0.9,192]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r39.0<1>:f r[a0.9,224]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r40.0<1>:f r[a0.9,256]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r41.0<1>:f r[a0.9,288]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r42.0<1>:f r[a0.9,320]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r43.0<1>:f r[a0.9,352]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r44.0<1>:f r[a0.9,384]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r45.0<1>:f r[a0.9,416]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r46.0<1>:f r[a0.9,448]<1;1,0>:f r5.0<1;1,0>:f
        mul (8|M0) r47.0<1>:f r[a0.9,480]<1;1,0>:f r5.0<1;1,0>:f
// r9: the largest |value| of each query
        sel (8|M0) (ge)f0.0 acc0.0<1>:f (abs)r16.0<1;1,0>:f (abs)r24.0<1;1,0>:f {F@1}
        sel (8|M0) (ge)f0.0 acc1.0<1>:f (abs)r17.0<1;1,0>:f (abs)r25.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc2.0<1>:f (abs)r18.0<1;1,0>:f (abs)r26.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc3.0<1>:f (abs)r19.0<1;1,0>:f (abs)r27.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc4.0<1>:f (abs)r20.0<1;1,0>:f (abs)r28.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc5.0<1>:f (abs)r21.0<1;1,0>:f (abs)r29.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc6.0<1>:f (abs)r22.0<1;1,0>:f (abs)r30.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc7.0<1>:f (abs)r23.0<1;1,0>:f (abs)r31.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc0.0<1>:f acc0.0<1;1,0>:f (abs)r32.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc1.0<1>:f acc1.0<1;1,0>:f (abs)r33.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc2.0<1>:f acc2.0<1;1,0>:f (abs)r34.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc3.0<1>:f acc3.0<1;1,0>:f (abs)r35.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc4.0<1>:f acc4.0<1;1,0>:f (abs)r36.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc5.0<1>:f acc5.0<1;1,0>:f (abs)r37.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc6.0<1>:f acc6.0<1;1,0>:f (abs)r38.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc7.0<1>:f acc7.0<1;1,0>:f (abs)r39.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc0.0<1>:f acc0.0<1;1,0>:f (abs)r40.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc1.0<1>:f acc1.0<1;1,0>:f (abs)r41.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc2.0<1>:f acc2.0<1;1,0>:f (abs)r42.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc3.0<1>:f acc3.0<1;1,0>:f (abs)r43.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc4.0<1>:f acc4.0<1;1,0>:f (abs)r44.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc5.0<1>:f acc5.0<1;1,0>:f (abs)r45.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc6.0<1>:f acc6.0<1;1,0>:f (abs)r46.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc7.0<1>:f acc7.0<1;1,0>:f (abs)r47.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc0.0<1>:f acc0.0<1;1,0>:f acc2.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 acc4.0<1>:f acc4.0<1;1,0>:f acc6.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 r9.0<1>:f acc0.0<1;1,0>:f acc4.0<1;1,0>:f
// r11: 32767 / r9 as the reciprocal of a scaled r9, 1 for 32767, 0 for 0. r12: the scale, r9 / 32767.
        and (8|M0) r10.0<1>:ud r9.0<1;1,0>:ud 0x7F800000:ud {A@1}
        cmp (8|M0) (eq)f0.0 null<1>:ud r10.0<1;1,0>:ud 0x0:ud {A@1}
        cmp (8|M0) (ge)f0.1 null<1>:ud r10.0<1;1,0>:ud 0x64000000:ud {A@1}
(f0.0)  sel (8|M0) r10.0<1>:f r2.2<0;1,0>:f 1.0:f {A@1}
(~f0.1) sel (8|M0) r10.0<1>:f r10.0<1;1,0>:f 0x2F800000:f {A@1}
        mul (8|M0) r11.0<1>:f r9.0<1;1,0>:f r10.0<1;1,0>:f {A@1}
        sync.nop null {A@1}
        math.inv (8|M0) r11.0<1>:f r11.0<1;1,0>:f {$1}
        mul (8|M0) r11.0<1>:f r11.0<1;1,0>:f 32767.0:f {$1.dst}
        mul (8|M0) r11.0<1>:f r11.0<1;1,0>:f r10.0<1;1,0>:f {A@1}
        cmp (8|M0) (eq)f0.0 null<1>:f r9.0<1;1,0>:f 32767.0:f {A@1}
(~f0.0) sel (8|M0) r11.0<1>:f r11.0<1;1,0>:f 1.0:f {A@1}
        cmp (8|M0) (gt)f0.0 null<1>:f r9.0<1;1,0>:f 0.0:f {A@1}
(f0.0)  sel (8|M0) r11.0<1>:f r11.0<1;1,0>:f 0.0:f {A@1}
        sync.nop null {$2.src}
        mul (8|M0) r12.0<1>:f r9.0<1;1,0>:f 0x38000100:f {A@1}
(W)     mov (1|M0) a0.10<1>:uw 512:uw {A@1}
LRound:
        mul (8|M0) acc0.0<1>:f r[a0.10]<1;1,0>:f r11.0<1;1,0>:f {A@1}
        mul (8|M0) acc1.0<1>:f r[a0.10,32]<1;1,0>:f r11.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r[a0.10,64]<1;1,0>:f r11.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r[a0.10,96]<1;1,0>:f r11.0<1;1,0>:f
        rnde (8|M0) r48.0<1>:f acc0.0<1;1,0>:f
        rnde (8|M0) r49.0<1>:f acc1.0<1;1,0>:f
        rnde (8|M0) r50.0<1>:f acc2.0<1;1,0>:f
        rnde (8|M0) r51.0<1>:f acc3.0<1;1,0>:f
        mov (8|M0) r52.0<1>:d r48.0<1;1,0>:f {F@4}
        mov (8|M0) r53.0<1>:d r49.0<1;1,0>:f {F@3}
        mov (8|M0) r54.0<1>:d r50.0<1;1,0>:f {F@2}
        mov (8|M0) r55.0<1>:d r51.0<1;1,0>:f {F@1}
        sync.nop null {A@1}
        mov (8|M0) r[a0.10]<1>:d r52.0<1;1,0>:d
        mov (8|M0) r[a0.10,32]<1>:d r53.0<1;1,0>:d
        mov (8|M0) r[a0.10,64]<1>:d r54.0<1;1,0>:d
        mov (8|M0) r[a0.10,96]<1>:d r55.0<1;1,0>:d
(W)     add (1|M0) a0.10<1>:uw a0.10<0;1,0>:uw 128:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.10<0;1,0>:uw 1536:uw {A@1}
(W&f0.0) jmpi LRound
// r13: the sums of the integers
        add3 (8|M0) r13.0<1>:d r16.0<1;0>:d r17.0<1;0>:d r18.0<1>:d {A@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r19.0<1;0>:d r20.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r21.0<1;0>:d r22.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r23.0<1;0>:d r24.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r25.0<1;0>:d r26.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r27.0<1;0>:d r28.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r29.0<1;0>:d r30.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r31.0<1;0>:d r32.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r33.0<1;0>:d r34.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r35.0<1;0>:d r36.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r37.0<1;0>:d r38.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r39.0<1;0>:d r40.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r41.0<1;0>:d r42.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r43.0<1;0>:d r44.0<1>:d {I@1}
        add3 (8|M0) r13.0<1>:d r13.0<1;0>:d r45.0<1;0>:d r46.0<1>:d {I@1}
        add (8|M0) r13.0<1>:d r13.0<1;1,0>:d r47.0<1;1,0>:d {I@1}
        mov (8|M0) r13.0<1>:f r13.0<1;1,0>:d {I@1}
// Channels 4g..4g + 3 as words: 4g and 4g + 2 in one register, 4g + 1 and 4g + 3 in the next; then r48 + g their high
// bytes, r56 + g the low ones.
        mov (8|M0) r16.1<2>:uw r18.0<2;1,0>:uw
        mov (8|M0) r17.1<2>:uw r19.0<2;1,0>:uw
        mov (8|M0) r20.1<2>:uw r22.0<2;1,0>:uw
        mov (8|M0) r21.1<2>:uw r23.0<2;1,0>:uw
        mov (8|M0) r24.1<2>:uw r26.0<2;1,0>:uw
        mov (8|M0) r25.1<2>:uw r27.0<2;1,0>:uw
        mov (8|M0) r28.1<2>:uw r30.0<2;1,0>:uw
        mov (8|M0) r29.1<2>:uw r31.0<2;1,0>:uw
        mov (8|M0) r32.1<2>:uw r34.0<2;1,0>:uw
        mov (8|M0) r33.1<2>:uw r35.0<2;1,0>:uw
        mov (8|M0) r36.1<2>:uw r38.0<2;1,0>:uw
        mov (8|M0) r37.1<2>:uw r39.0<2;1,0>:uw
        mov (8|M0) r40.1<2>:uw r42.0<2;1,0>:uw
        mov (8|M0) r41.1<2>:uw r43.0<2;1,0>:uw
        mov (8|M0) r44.1<2>:uw r46.0<2;1,0>:uw
        mov (8|M0) r45.1<2>:uw r47.0<2;1,0>:uw
        sync.nop null {I@1}
        shr (8|M0) r48.0<1>:ud r16.0<1;1,0>:ud 8:w
        shr (8|M0) r49.0<1>:ud r20.0<1;1,0>:ud 8:w
        shr (8|M0) r50.0<1>:ud r24.0<1;1,0>:ud 8:w
        shr (8|M0) r51.0<1>:ud r28.0<1;1,0>:ud 8:w
        shr (8|M0) r52.0<1>:ud r32.0<1;1,0>:ud 8:w
        shr (8|M0) r53.0<1>:ud r36.0<1;1,0>:ud 8:w
        shr (8|M0) r54.0<1>:ud r40.0<1;1,0>:ud 8:w
        shr (8|M0) r55.0<1>:ud r44.0<1;1,0>:ud 8:w
        shl (8|M0) r56.0<1>:ud r17.0<1;1,0>:ud 8:w
        shl (8|M0) r57.0<1>:ud r21.0<1;1,0>:ud 8:w
        shl (8|M0) r58.0<1>:ud r25.0<1;1,0>:ud 8:w
        shl (8|M0) r59.0<1>:ud r29.0<1;1,0>:ud 8:w
        shl (8|M0) r60.0<1>:ud r33.0<1;1,0>:ud 8:w
        shl (8|M0) r61.0<1>:ud r37.0<1;1,0>:ud 8:w
        shl (8|M0) r62.0<1>:ud r41.0<1;1,0>:ud 8:w
        shl (8|M0) r63.0<1>:ud r45.0<1;1,0>:ud 8:w
        sync.nop null {I@1}
        bfn.0xB8 (8|M0) r48.0<1>:ud r48.0<1;0>:ud r2.3<0;0>:ud r17.0<1>:ud
        bfn.0xB8 (8|M0) r49.0<1>:ud r49.0<1;0>:ud r2.3<0;0>:ud r21.0<1>:ud
        bfn.0xB8 (8|M0) r50.0<1>:ud r50.0<1;0>:ud r2.3<0;0>:ud r25.0<1>:ud
        bfn.0xB8 (8|M0) r51.0<1>:ud r51.0<1;0>:ud r2.3<0;0>:ud r29.0<1>:ud
        bfn.0xB8 (8|M0) r52.0<1>:ud r52.0<1;0>:ud r2.3<0;0>:ud r33.0<1>:ud
        bfn.0xB8 (8|M0) r53.0<1>:ud r53.0<1;0>:ud r2.3<0;0>:ud r37.0<1>:ud
        bfn.0xB8 (8|M0) r54.0<1>:ud r54.0<1;0>:ud r2.3<0;0>:ud r41.0<1>:ud
        bfn.0xB8 (8|M0) r55.0<1>:ud r55.0<1;0>:ud r2.3<0;0>:ud r45.0<1>:ud
        bfn.0xB8 (8|M0) r56.0<1>:ud r16.0<1;0>:ud r2.3<0;0>:ud r56.0<1>:ud
        bfn.0xB8 (8|M0) r57.0<1>:ud r20.0<1;0>:ud r2.3<0;0>:ud r57.0<1>:ud
        bfn.0xB8 (8|M0) r58.0<1>:ud r24.0<1;0>:ud r2.3<0;0>:ud r58.0<1>:ud
        bfn.0xB8 (8|M0) r59.0<1>:ud r28.0<1;0>:ud r2.3<0;0>:ud r59.0<1>:ud
        bfn.0xB8 (8|M0) r60.0<1>:ud r32.0<1;0>:ud r2.3<0;0>:ud r60.0<1>:ud
        bfn.0xB8 (8|M0) r61.0<1>:ud r36.0<1;0>:ud r2.3<0;0>:ud r61.0<1>:ud
        bfn.0xB8 (8|M0) r62.0<1>:ud r40.0<1;0>:ud r2.3<0;0>:ud r62.0<1>:ud
        bfn.0xB8 (8|M0) r63.0<1>:ud r44.0<1;0>:ud r2.3<0;0>:ud r63.0<1>:ud
        add (8|M0) r14.0<1>:ud r7.0<1;1,0>:ud 128:uw
(W)     send.ugm (1|M0) null r3 r12:1 a0.3 0x2200B704 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) null r8 r13:1 a0.3 0x2200B704 {ExBSO,A@1,$3}
        send.ugm (8|M0) null r7 r48:8 a0.3 0x22004504 {ExBSO,A@1,$4}
        send.ugm (8|M0) null r14 r56:8 a0.3 0x22004504 {ExBSO,A@1,$5}
        sync.allrd ($2,$3,$4,$5)
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 1152:uw {A@1}
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 1152:uw {A@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 1152:uw {A@1}
(W)     add (1|M0) a0.8<1>:uw a0.8<0;1,0>:uw 1024:uw {A@1}
(W)     add (1|M0) a0.9<1>:uw a0.9<0;1,0>:uw 1024:uw {A@1}
(W)     add (1|M0) r2.1<1>:ud r2.1<0;1,0>:ud -1:w {A@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r2.1<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LPack
LEnd:
        sync.allrd null
(W)     mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud {A@1}
(W)     send.gtwy (1|M0)         null     r240    null:0  0x0            0x02000010           {EOT,A@1}
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
