// The projections to q, k and v, and what follows them, in one kernel: RMS norm and RoPE of q and k, FP16, stored in the order
// dit_attn reads. Weights Q4_K: the k rows of q, then of k, then of v (heads of 128 rows), tiled as for dit_gemm.
// Args: words, weights, q, keys, rope, norms, m, k, n, first. n rows of weights that start at row `first` of the 3k.
// A thread: 64 rows (half a head), 16 tokens. 64 threads a group: thread & 15 picks the rows, thread >> 4 the tokens.
// Grid (min(8, ceil(m / 64)), n / 1024, ceil(m / 512)), as in dit_gemm. n and first are multiples of 128.
// Jumps depend on the tokens, the pair's rows and the step only. Every thread of a group that has tokens meets the barrier once.
//
// words and weights: see dit_gemm. rope: see dit_rope. norms: 128 weights for q, 128 for k.
// q[head][query tile of 8, an even number][8 dim groups of 16][8 pairs of dims][8 queries], FP16
// keys[head][16 keys][keys 0-3 8-11, then 4-7 12-15][k: 8 dim groups * 8 keys * 16 dims; v: 128 channels * 16 keys: channel tile
//   of 8 (its first or second half) * 4 channels * 16 keys], FP16
//
// The loop, row tile c = 0..7, token tile t = 0, 1:
// r12..19 r20..27 high and low products of t = 0, r28..35 r36..43 of t = 1; r44..51 weights of even c, r52..59 of odd c;
// r60 + 4c nibbles; r92 + 2c step, r93 + 2c -minimum; r108 r109 scales, r110 r111 sums; r112..127 activations;
// r128 + 16c + token: the sums, lane = row. r1..r6 addresses of the next step, r7 lines loaded ahead, r9.5 steps left.
// $0 activations, $1 scales, $2 $3 nibbles, $4 $5 steps, $6 $7 products of t = 0, $8 $9 of t = 1, $10 lines loaded ahead.
// Kept for the end: r1.6 m, r1.7 k, r9.0 thread, r9.3 token tile of 16, r9.7 first token, r11.4 64 rows of the 3k.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {$0.dst}
(W)     mov (1|M0) a0.0<1>:ud r1.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.1<1>:ud r1.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.2<1>:ud r1.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.3<1>:ud r1.3<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.4<1>:ud r1.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.5<1>:ud r1.5<0;1,0>:ud {A@1}
// r9.3 token tile of 16, r9.4 64 rows, r9.5 steps, r9.6 rows / 64, r9.7 first token
(W)     and (1|M0) r9.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud
(W)     and (1|M0) r9.1<1>:ud r9.0<0;1,0>:ud 15:uw {A@1}
(W)     shr (1|M0) r9.2<1>:ud r9.0<0;1,0>:ud 4:w {A@1}
(W)     shl (1|M0) r9.3<1>:ud r0.7<0;1,0>:ud 3:w {A@1}
(W)     add (1|M0) r9.3<1>:ud r9.3<0;1,0>:ud r0.1<0;1,0>:ud {A@1}
(W)     shl (1|M0) r9.3<1>:ud r9.3<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r9.3<1>:ud r9.3<0;1,0>:ud r9.2<0;1,0>:ud {A@1}
(W)     shl (1|M0) r9.4<1>:ud r0.6<0;1,0>:ud 4:w {A@1}
(W)     add (1|M0) r9.4<1>:ud r9.4<0;1,0>:ud r9.1<0;1,0>:ud {A@1}
(W)     shr (1|M0) r9.5<1>:ud r1.7<0;1,0>:ud 5:w {A@1}
(W)     shr (1|M0) r9.6<1>:ud r2.0<0;1,0>:ud 6:w {A@1}
(W)     shl (1|M0) r9.7<1>:ud r9.3<0;1,0>:ud 4:w {A@1}
(W)     shr (1|M0) r11.4<1>:ud r2.1<0;1,0>:ud 6:w {A@1}
(W)     add (1|M0) r11.4<1>:ud r11.4<0;1,0>:ud r9.4<0;1,0>:ud {A@1}
// A group without tokens ends at once; in others a thread without tokens or rows still meets the barrier.
(W)     and (1|M0) r9.1<1>:ud r9.7<0;1,0>:ud 0xFFFFFFC0:ud {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r9.1<0;1,0>:ud r1.6<0;1,0>:ud {A@1}
(W&f0.0) jmpi LEnd
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r9.7<0;1,0>:ud r1.6<0;1,0>:ud {A@1}
(W&f0.0) jmpi LMeet
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r9.4<0;1,0>:ud r9.6<0;1,0>:ud {A@1}
(W&f0.0) jmpi LMeet
(W)     mul (1|M0) r10.0<1>:ud r9.3<0;1,0>:ud r9.10<0;1,0>:uw {A@1}
(W)     mul (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 1152:uw {A@1}
(W)     mul (1|M0) r10.1<1>:ud r9.4<0;1,0>:ud r9.10<0;1,0>:uw {A@1}
(W)     mul (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud 1536:uw {A@1}
(W)     and (1|M0) r9.1<1>:ud r9.0<0;1,0>:ud 1:uw {A@1}
(W)     shl (1|M0) r9.1<1>:ud r9.1<0;1,0>:ud 9:w {A@1}
(W)     add (1|M0) r1.0<1>:ud r10.0<0;1,0>:ud r9.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r1.0<1>:ud r1.0<0;1,0>:ud 128:uw {A@1}
(W)     mov (1|M0) r2.0<1>:ud r10.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r3.0<1>:ud r10.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r4.0<1>:ud r10.1<0;1,0>:ud 512:uw {A@1}
(W)     add (1|M0) r5.0<1>:ud r10.1<0;1,0>:ud 1024:uw {A@1}
(W)     add (1|M0) r6.0<1>:ud r10.1<0;1,0>:ud 1280:uw {A@1}
// Many threads that miss the same line in L1 at once each fetch it from L2. So the 16 threads that share their tokens load
// every line of the activations once (18 lines a step), four steps before it is used. r7.0 r7.1 this thread's lines (one
// twice for threads 2-15), r8 what comes back, unused ($10).
(W)     and (1|M0) r8.0<1>:ud r9.0<0;1,0>:ud 15:uw {A@1}
(W)     shl (1|M0) r8.1<1>:ud r8.0<0;1,0>:ud 6:w {A@1}
(W)     add (1|M0) r7.0<1>:ud r10.0<0;1,0>:ud r8.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) r7.1<1>:ud r7.0<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r8.0<0;1,0>:ud 2:uw {A@1}
(W&f0.0) add (1|M0) r7.1<1>:ud r7.0<0;1,0>:ud 1024:uw {A@1}
(W)     mov (8|M0) r8.0<1>:uw 0x33221100:uv {A@1}
(W)     mul (8|M0) r8.0<1>:ud r8.0<1;1,0>:uw 1152:uw {A@1}
(W)     add (4|M0) r8.0<2>:ud r8.0<2;1,0>:ud r7.0<0;1,0>:ud {A@1}
(W)     add (4|M0) r8.1<2>:ud r8.1<2;1,0>:ud r7.1<0;1,0>:ud {A@1}
(W)     send.ugm (8|M0) r8 r8 null:0 a0.0 0x22100500 {ExBSO,A@1,$10}
        sync.nop null {$10.dst}
(W)     add (2|M0) r7.0<1>:ud r7.0<1;1,0>:ud 4608:uw {A@1}
// step 0
(W)     send.ugm (1|M0) r60 r3 null:0 a0.1 0x2300F700 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) r76 r4 null:0 a0.1 0x2300F700 {ExBSO,A@1,$3}
(W)     send.ugm (1|M0) r92 r5 null:0 a0.1 0x2280F500 {ExBSO,A@1,$4}
(W)     send.ugm (1|M0) r100 r6 null:0 a0.1 0x2280F500 {ExBSO,A@1,$5}
(W)     send.ugm (1|M0) r108 r2 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) r112 r1 null:0 a0.0 0x2300F700 {ExBSO,A@1,$0}
// sums = 0
(W)     mov (1|M0) a0.15<1>:uw 4096:uw {A@1}
LZero:
(W)     mov (16|M0) r[a0.15]<1>:ud 0x0:ud {A@1}
(W)     mov (16|M0) r[a0.15,64]<1>:ud 0x0:ud
(W)     mov (16|M0) r[a0.15,128]<1>:ud 0x0:ud
(W)     mov (16|M0) r[a0.15,192]<1>:ud 0x0:ud
(W)     add (1|M0) a0.15<1>:uw a0.15<0;1,0>:uw 256:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.15<0;1,0>:uw 8192:uw {A@1}
(W&f0.0) jmpi LZero
// A step: 32 columns. f1.1: another one follows.
LStep:
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r9.5<0;1,0>:ud 1:uw {A@1}
(W)     add (1|M0) r1.0<1>:ud r1.0<0;1,0>:ud 1152:uw {$0.src}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 1152:uw {$1.src}
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 1536:uw {$2.src}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 1536:uw {$3.src}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 1536:uw {$4.src}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 1536:uw {$5.src}
(W)     add (1|M0) r9.5<1>:ud r9.5<0;1,0>:ud -1:w
(W)     send.ugm (2|M0) r8 r7 null:0 a0.0 0x22100500 {ExBSO,A@1,$10}
(W)     add (2|M0) r7.0<1>:ud r7.0<1;1,0>:ud 1152:uw {$10.src}
        sync.nop null {$2.dst}
        and (8|M0) r44.0<1>:ud r60.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r45.0<1>:ud r60.0<1;1,0>:ud 4:w
        and (8|M0) r46.0<1>:ud r61.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r47.0<1>:ud r61.0<1;1,0>:ud 4:w
        and (8|M0) r48.0<1>:ud r62.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r49.0<1>:ud r62.0<1;1,0>:ud 4:w
        and (8|M0) r50.0<1>:ud r63.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r51.0<1>:ud r63.0<1;1,0>:ud 4:w
        and (8|M0) r45.0<1>:ud r45.0<1;1,0>:ud 0x0F0F0F0F:ud {I@7}
        and (8|M0) r47.0<1>:ud r47.0<1;1,0>:ud 0x0F0F0F0F:ud {I@6}
        and (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 0x0F0F0F0F:ud {I@5}
        and (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 0x0F0F0F0F:ud {I@4}
        sync.nop null {$0.dst}
        sync.nop null {I@1}
        dpasw.8x8 (8|M0) r12:d null:d r44:b r112.0:b {$6}
        dpasw.8x8 (8|M0) r20:d null:d r44:b r116.0:ub {$7}
        dpasw.8x8 (8|M0) r28:d null:d r44:b r120.0:b {$8}
        dpasw.8x8 (8|M0) r36:d null:d r44:b r124.0:ub {$9}
        and (8|M0) r52.0<1>:ud r64.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r53.0<1>:ud r64.0<1;1,0>:ud 4:w
        and (8|M0) r54.0<1>:ud r65.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r55.0<1>:ud r65.0<1;1,0>:ud 4:w
        and (8|M0) r56.0<1>:ud r66.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r57.0<1>:ud r66.0<1;1,0>:ud 4:w
        and (8|M0) r58.0<1>:ud r67.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r59.0<1>:ud r67.0<1;1,0>:ud 4:w
        and (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud 0x0F0F0F0F:ud {I@7}
        and (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 0x0F0F0F0F:ud {I@6}
        and (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 0x0F0F0F0F:ud {I@5}
        and (8|M0) r59.0<1>:ud r59.0<1;1,0>:ud 0x0F0F0F0F:ud {I@4}
        sync.nop null {$1.dst}
        sync.nop null {$4.dst}
// c = 0
        sync.nop null {$6.dst}
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w {$7.dst}
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mad (8|M0) r22.0<1>:d r22.0<1;0>:d r14.0<1;0>:d 256:w
        mad (8|M0) r23.0<1>:d r23.0<1;0>:d r15.0<1;0>:d 256:w
        mad (8|M0) r24.0<1>:d r24.0<1;0>:d r16.0<1;0>:d 256:w
        mad (8|M0) r25.0<1>:d r25.0<1;0>:d r17.0<1;0>:d 256:w
        mad (8|M0) r26.0<1>:d r26.0<1;0>:d r18.0<1;0>:d 256:w
        mad (8|M0) r27.0<1>:d r27.0<1;0>:d r19.0<1;0>:d 256:w
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r22.0<1>:f r22.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r23.0<1>:f r23.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r24.0<1>:f r24.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r25.0<1>:f r25.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r26.0<1>:f r26.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r27.0<1>:f r27.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r110.0<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r110.1<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r110.2<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r110.3<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r110.4<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r110.5<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r110.6<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r110.7<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r20.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r21.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r92.0<1;0>:f r22.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r92.0<1;0>:f r23.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r92.0<1;0>:f r24.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r92.0<1;0>:f r25.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r92.0<1;0>:f r26.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r92.0<1;0>:f r27.0<1>:f
        mad (8|M0) r128.0<1>:f r128.0<1;0>:f acc0.0<1;0>:f r108.0<0>:f {Compacted}
        mad (8|M0) r129.0<1>:f r129.0<1;0>:f acc1.0<1;0>:f r108.1<0>:f {Compacted}
        mad (8|M0) r130.0<1>:f r130.0<1;0>:f acc2.0<1;0>:f r108.2<0>:f {Compacted}
        mad (8|M0) r131.0<1>:f r131.0<1;0>:f acc3.0<1;0>:f r108.3<0>:f {Compacted}
        mad (8|M0) r132.0<1>:f r132.0<1;0>:f acc4.0<1;0>:f r108.4<0>:f {Compacted}
        mad (8|M0) r133.0<1>:f r133.0<1;0>:f acc5.0<1;0>:f r108.5<0>:f {Compacted}
        mad (8|M0) r134.0<1>:f r134.0<1;0>:f acc6.0<1;0>:f r108.6<0>:f {Compacted}
        mad (8|M0) r135.0<1>:f r135.0<1;0>:f acc7.0<1;0>:f r108.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r12:d null:d r52:b r112.0:b {$6}
        dpasw.8x8 (8|M0) r20:d null:d r52:b r116.0:ub {$7}
        sync.nop null {$8.dst}
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w {$9.dst}
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mad (8|M0) r38.0<1>:d r38.0<1;0>:d r30.0<1;0>:d 256:w
        mad (8|M0) r39.0<1>:d r39.0<1;0>:d r31.0<1;0>:d 256:w
        mad (8|M0) r40.0<1>:d r40.0<1;0>:d r32.0<1;0>:d 256:w
        mad (8|M0) r41.0<1>:d r41.0<1;0>:d r33.0<1;0>:d 256:w
        mad (8|M0) r42.0<1>:d r42.0<1;0>:d r34.0<1;0>:d 256:w
        mad (8|M0) r43.0<1>:d r43.0<1;0>:d r35.0<1;0>:d 256:w
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r38.0<1>:f r38.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r39.0<1>:f r39.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r40.0<1>:f r40.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r41.0<1>:f r41.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r42.0<1>:f r42.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r43.0<1>:f r43.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r111.0<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r111.1<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r111.2<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r111.3<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r111.4<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r111.5<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r111.6<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r111.7<0;1,0>:f r93.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r92.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r92.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r92.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r92.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r92.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r92.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r92.0<1;0>:f r43.0<1>:f
        mad (8|M0) r136.0<1>:f r136.0<1;0>:f acc0.0<1;0>:f r109.0<0>:f {Compacted}
        mad (8|M0) r137.0<1>:f r137.0<1;0>:f acc1.0<1;0>:f r109.1<0>:f {Compacted}
        mad (8|M0) r138.0<1>:f r138.0<1;0>:f acc2.0<1;0>:f r109.2<0>:f {Compacted}
        mad (8|M0) r139.0<1>:f r139.0<1;0>:f acc3.0<1;0>:f r109.3<0>:f {Compacted}
        mad (8|M0) r140.0<1>:f r140.0<1;0>:f acc4.0<1;0>:f r109.4<0>:f {Compacted}
        mad (8|M0) r141.0<1>:f r141.0<1;0>:f acc5.0<1;0>:f r109.5<0>:f {Compacted}
        mad (8|M0) r142.0<1>:f r142.0<1;0>:f acc6.0<1;0>:f r109.6<0>:f {Compacted}
        mad (8|M0) r143.0<1>:f r143.0<1;0>:f acc7.0<1;0>:f r109.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r28:d null:d r52:b r120.0:b {$8}
        dpasw.8x8 (8|M0) r36:d null:d r52:b r124.0:ub {$9}
        and (8|M0) r44.0<1>:ud r68.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r45.0<1>:ud r68.0<1;1,0>:ud 4:w
        and (8|M0) r46.0<1>:ud r69.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r47.0<1>:ud r69.0<1;1,0>:ud 4:w
        and (8|M0) r48.0<1>:ud r70.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r49.0<1>:ud r70.0<1;1,0>:ud 4:w
        and (8|M0) r50.0<1>:ud r71.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r51.0<1>:ud r71.0<1;1,0>:ud 4:w
        and (8|M0) r45.0<1>:ud r45.0<1;1,0>:ud 0x0F0F0F0F:ud {I@7}
        and (8|M0) r47.0<1>:ud r47.0<1;1,0>:ud 0x0F0F0F0F:ud {I@6}
        and (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 0x0F0F0F0F:ud {I@5}
        and (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 0x0F0F0F0F:ud {I@4}
// c = 1
        sync.nop null {$6.dst}
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w {$7.dst}
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mad (8|M0) r22.0<1>:d r22.0<1;0>:d r14.0<1;0>:d 256:w
        mad (8|M0) r23.0<1>:d r23.0<1;0>:d r15.0<1;0>:d 256:w
        mad (8|M0) r24.0<1>:d r24.0<1;0>:d r16.0<1;0>:d 256:w
        mad (8|M0) r25.0<1>:d r25.0<1;0>:d r17.0<1;0>:d 256:w
        mad (8|M0) r26.0<1>:d r26.0<1;0>:d r18.0<1;0>:d 256:w
        mad (8|M0) r27.0<1>:d r27.0<1;0>:d r19.0<1;0>:d 256:w
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r22.0<1>:f r22.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r23.0<1>:f r23.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r24.0<1>:f r24.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r25.0<1>:f r25.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r26.0<1>:f r26.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r27.0<1>:f r27.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r110.0<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r110.1<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r110.2<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r110.3<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r110.4<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r110.5<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r110.6<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r110.7<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r20.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r94.0<1;0>:f r21.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r94.0<1;0>:f r22.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r94.0<1;0>:f r23.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r94.0<1;0>:f r24.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r94.0<1;0>:f r25.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r94.0<1;0>:f r26.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r94.0<1;0>:f r27.0<1>:f
        mad (8|M0) r144.0<1>:f r144.0<1;0>:f acc0.0<1;0>:f r108.0<0>:f {Compacted}
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f acc1.0<1;0>:f r108.1<0>:f {Compacted}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f acc2.0<1;0>:f r108.2<0>:f {Compacted}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f acc3.0<1;0>:f r108.3<0>:f {Compacted}
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f acc4.0<1;0>:f r108.4<0>:f {Compacted}
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f acc5.0<1;0>:f r108.5<0>:f {Compacted}
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f acc6.0<1;0>:f r108.6<0>:f {Compacted}
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f acc7.0<1;0>:f r108.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r12:d null:d r44:b r112.0:b {$6}
        dpasw.8x8 (8|M0) r20:d null:d r44:b r116.0:ub {$7}
        sync.nop null {$8.dst}
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w {$9.dst}
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mad (8|M0) r38.0<1>:d r38.0<1;0>:d r30.0<1;0>:d 256:w
        mad (8|M0) r39.0<1>:d r39.0<1;0>:d r31.0<1;0>:d 256:w
        mad (8|M0) r40.0<1>:d r40.0<1;0>:d r32.0<1;0>:d 256:w
        mad (8|M0) r41.0<1>:d r41.0<1;0>:d r33.0<1;0>:d 256:w
        mad (8|M0) r42.0<1>:d r42.0<1;0>:d r34.0<1;0>:d 256:w
        mad (8|M0) r43.0<1>:d r43.0<1;0>:d r35.0<1;0>:d 256:w
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r38.0<1>:f r38.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r39.0<1>:f r39.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r40.0<1>:f r40.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r41.0<1>:f r41.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r42.0<1>:f r42.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r43.0<1>:f r43.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r111.0<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r111.1<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r111.2<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r111.3<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r111.4<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r111.5<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r111.6<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r111.7<0;1,0>:f r95.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r94.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r94.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r94.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r94.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r94.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r94.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r94.0<1;0>:f r43.0<1>:f
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f acc0.0<1;0>:f r109.0<0>:f {Compacted}
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f acc1.0<1;0>:f r109.1<0>:f {Compacted}
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f acc2.0<1;0>:f r109.2<0>:f {Compacted}
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f acc3.0<1;0>:f r109.3<0>:f {Compacted}
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f acc4.0<1;0>:f r109.4<0>:f {Compacted}
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f acc5.0<1;0>:f r109.5<0>:f {Compacted}
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f acc6.0<1;0>:f r109.6<0>:f {Compacted}
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f acc7.0<1;0>:f r109.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r28:d null:d r44:b r120.0:b {$8}
        dpasw.8x8 (8|M0) r36:d null:d r44:b r124.0:ub {$9}
        and (8|M0) r52.0<1>:ud r72.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r53.0<1>:ud r72.0<1;1,0>:ud 4:w
        and (8|M0) r54.0<1>:ud r73.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r55.0<1>:ud r73.0<1;1,0>:ud 4:w
        and (8|M0) r56.0<1>:ud r74.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r57.0<1>:ud r74.0<1;1,0>:ud 4:w
        and (8|M0) r58.0<1>:ud r75.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r59.0<1>:ud r75.0<1;1,0>:ud 4:w
        and (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud 0x0F0F0F0F:ud {I@7}
        and (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 0x0F0F0F0F:ud {I@6}
        and (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 0x0F0F0F0F:ud {I@5}
        and (8|M0) r59.0<1>:ud r59.0<1;1,0>:ud 0x0F0F0F0F:ud {I@4}
        sync.nop null {I@1}
(W&f1.1) send.ugm (1|M0) r60 r3 null:0 a0.1 0x2300F700 {ExBSO,$2}
// c = 2
        sync.nop null {$6.dst}
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w {$7.dst}
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mad (8|M0) r22.0<1>:d r22.0<1;0>:d r14.0<1;0>:d 256:w
        mad (8|M0) r23.0<1>:d r23.0<1;0>:d r15.0<1;0>:d 256:w
        mad (8|M0) r24.0<1>:d r24.0<1;0>:d r16.0<1;0>:d 256:w
        mad (8|M0) r25.0<1>:d r25.0<1;0>:d r17.0<1;0>:d 256:w
        mad (8|M0) r26.0<1>:d r26.0<1;0>:d r18.0<1;0>:d 256:w
        mad (8|M0) r27.0<1>:d r27.0<1;0>:d r19.0<1;0>:d 256:w
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r22.0<1>:f r22.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r23.0<1>:f r23.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r24.0<1>:f r24.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r25.0<1>:f r25.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r26.0<1>:f r26.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r27.0<1>:f r27.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r110.0<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r110.1<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r110.2<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r110.3<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r110.4<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r110.5<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r110.6<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r110.7<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r20.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r21.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r96.0<1;0>:f r22.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r96.0<1;0>:f r23.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r96.0<1;0>:f r24.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r96.0<1;0>:f r25.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r96.0<1;0>:f r26.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r96.0<1;0>:f r27.0<1>:f
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f acc0.0<1;0>:f r108.0<0>:f {Compacted}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f acc1.0<1;0>:f r108.1<0>:f {Compacted}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f acc2.0<1;0>:f r108.2<0>:f {Compacted}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f acc3.0<1;0>:f r108.3<0>:f {Compacted}
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f acc4.0<1;0>:f r108.4<0>:f {Compacted}
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f acc5.0<1;0>:f r108.5<0>:f {Compacted}
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f acc6.0<1;0>:f r108.6<0>:f {Compacted}
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f acc7.0<1;0>:f r108.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r12:d null:d r52:b r112.0:b {$6}
        dpasw.8x8 (8|M0) r20:d null:d r52:b r116.0:ub {$7}
        sync.nop null {$8.dst}
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w {$9.dst}
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mad (8|M0) r38.0<1>:d r38.0<1;0>:d r30.0<1;0>:d 256:w
        mad (8|M0) r39.0<1>:d r39.0<1;0>:d r31.0<1;0>:d 256:w
        mad (8|M0) r40.0<1>:d r40.0<1;0>:d r32.0<1;0>:d 256:w
        mad (8|M0) r41.0<1>:d r41.0<1;0>:d r33.0<1;0>:d 256:w
        mad (8|M0) r42.0<1>:d r42.0<1;0>:d r34.0<1;0>:d 256:w
        mad (8|M0) r43.0<1>:d r43.0<1;0>:d r35.0<1;0>:d 256:w
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r38.0<1>:f r38.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r39.0<1>:f r39.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r40.0<1>:f r40.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r41.0<1>:f r41.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r42.0<1>:f r42.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r43.0<1>:f r43.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r111.0<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r111.1<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r111.2<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r111.3<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r111.4<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r111.5<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r111.6<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r111.7<0;1,0>:f r97.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r96.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r96.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r96.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r96.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r96.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r96.0<1;0>:f r43.0<1>:f
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f acc0.0<1;0>:f r109.0<0>:f {Compacted}
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f acc1.0<1;0>:f r109.1<0>:f {Compacted}
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f acc2.0<1;0>:f r109.2<0>:f {Compacted}
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f acc3.0<1;0>:f r109.3<0>:f {Compacted}
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f acc4.0<1;0>:f r109.4<0>:f {Compacted}
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f acc5.0<1;0>:f r109.5<0>:f {Compacted}
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f acc6.0<1;0>:f r109.6<0>:f {Compacted}
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f acc7.0<1;0>:f r109.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r28:d null:d r52:b r120.0:b {$8}
        dpasw.8x8 (8|M0) r36:d null:d r52:b r124.0:ub {$9}
        sync.nop null {$3.dst}
        and (8|M0) r44.0<1>:ud r76.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r45.0<1>:ud r76.0<1;1,0>:ud 4:w
        and (8|M0) r46.0<1>:ud r77.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r47.0<1>:ud r77.0<1;1,0>:ud 4:w
        and (8|M0) r48.0<1>:ud r78.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r49.0<1>:ud r78.0<1;1,0>:ud 4:w
        and (8|M0) r50.0<1>:ud r79.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r51.0<1>:ud r79.0<1;1,0>:ud 4:w
        and (8|M0) r45.0<1>:ud r45.0<1;1,0>:ud 0x0F0F0F0F:ud {I@7}
        and (8|M0) r47.0<1>:ud r47.0<1;1,0>:ud 0x0F0F0F0F:ud {I@6}
        and (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 0x0F0F0F0F:ud {I@5}
        and (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 0x0F0F0F0F:ud {I@4}
// c = 3
        sync.nop null {$6.dst}
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w {$7.dst}
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mad (8|M0) r22.0<1>:d r22.0<1;0>:d r14.0<1;0>:d 256:w
        mad (8|M0) r23.0<1>:d r23.0<1;0>:d r15.0<1;0>:d 256:w
        mad (8|M0) r24.0<1>:d r24.0<1;0>:d r16.0<1;0>:d 256:w
        mad (8|M0) r25.0<1>:d r25.0<1;0>:d r17.0<1;0>:d 256:w
        mad (8|M0) r26.0<1>:d r26.0<1;0>:d r18.0<1;0>:d 256:w
        mad (8|M0) r27.0<1>:d r27.0<1;0>:d r19.0<1;0>:d 256:w
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r22.0<1>:f r22.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r23.0<1>:f r23.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r24.0<1>:f r24.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r25.0<1>:f r25.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r26.0<1>:f r26.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r27.0<1>:f r27.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r110.0<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r110.1<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r110.2<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r110.3<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r110.4<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r110.5<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r110.6<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r110.7<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r20.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r21.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r22.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r98.0<1;0>:f r23.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r98.0<1;0>:f r24.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r98.0<1;0>:f r25.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r98.0<1;0>:f r26.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r98.0<1;0>:f r27.0<1>:f
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f acc0.0<1;0>:f r108.0<0>:f {Compacted}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f acc1.0<1;0>:f r108.1<0>:f {Compacted}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f acc2.0<1;0>:f r108.2<0>:f {Compacted}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f acc3.0<1;0>:f r108.3<0>:f {Compacted}
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f acc4.0<1;0>:f r108.4<0>:f {Compacted}
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f acc5.0<1;0>:f r108.5<0>:f {Compacted}
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f acc6.0<1;0>:f r108.6<0>:f {Compacted}
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f acc7.0<1;0>:f r108.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r12:d null:d r44:b r112.0:b {$6}
        dpasw.8x8 (8|M0) r20:d null:d r44:b r116.0:ub {$7}
        sync.nop null {$8.dst}
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w {$9.dst}
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mad (8|M0) r38.0<1>:d r38.0<1;0>:d r30.0<1;0>:d 256:w
        mad (8|M0) r39.0<1>:d r39.0<1;0>:d r31.0<1;0>:d 256:w
        mad (8|M0) r40.0<1>:d r40.0<1;0>:d r32.0<1;0>:d 256:w
        mad (8|M0) r41.0<1>:d r41.0<1;0>:d r33.0<1;0>:d 256:w
        mad (8|M0) r42.0<1>:d r42.0<1;0>:d r34.0<1;0>:d 256:w
        mad (8|M0) r43.0<1>:d r43.0<1;0>:d r35.0<1;0>:d 256:w
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r38.0<1>:f r38.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r39.0<1>:f r39.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r40.0<1>:f r40.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r41.0<1>:f r41.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r42.0<1>:f r42.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r43.0<1>:f r43.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r111.0<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r111.1<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r111.2<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r111.3<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r111.4<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r111.5<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r111.6<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r111.7<0;1,0>:f r99.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r98.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r98.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r98.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r98.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r98.0<1;0>:f r43.0<1>:f
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f acc0.0<1;0>:f r109.0<0>:f {Compacted}
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f acc1.0<1;0>:f r109.1<0>:f {Compacted}
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f acc2.0<1;0>:f r109.2<0>:f {Compacted}
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f acc3.0<1;0>:f r109.3<0>:f {Compacted}
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f acc4.0<1;0>:f r109.4<0>:f {Compacted}
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f acc5.0<1;0>:f r109.5<0>:f {Compacted}
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f acc6.0<1;0>:f r109.6<0>:f {Compacted}
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f acc7.0<1;0>:f r109.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r28:d null:d r44:b r120.0:b {$8}
        dpasw.8x8 (8|M0) r36:d null:d r44:b r124.0:ub {$9}
(W&f1.1) send.ugm (1|M0) r92 r5 null:0 a0.1 0x2280F500 {ExBSO,$4}
        and (8|M0) r52.0<1>:ud r80.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r53.0<1>:ud r80.0<1;1,0>:ud 4:w
        and (8|M0) r54.0<1>:ud r81.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r55.0<1>:ud r81.0<1;1,0>:ud 4:w
        and (8|M0) r56.0<1>:ud r82.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r57.0<1>:ud r82.0<1;1,0>:ud 4:w
        and (8|M0) r58.0<1>:ud r83.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r59.0<1>:ud r83.0<1;1,0>:ud 4:w
        and (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud 0x0F0F0F0F:ud {I@7}
        and (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 0x0F0F0F0F:ud {I@6}
        and (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 0x0F0F0F0F:ud {I@5}
        and (8|M0) r59.0<1>:ud r59.0<1;1,0>:ud 0x0F0F0F0F:ud {I@4}
        sync.nop null {$5.dst}
// c = 4
        sync.nop null {$6.dst}
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w {$7.dst}
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mad (8|M0) r22.0<1>:d r22.0<1;0>:d r14.0<1;0>:d 256:w
        mad (8|M0) r23.0<1>:d r23.0<1;0>:d r15.0<1;0>:d 256:w
        mad (8|M0) r24.0<1>:d r24.0<1;0>:d r16.0<1;0>:d 256:w
        mad (8|M0) r25.0<1>:d r25.0<1;0>:d r17.0<1;0>:d 256:w
        mad (8|M0) r26.0<1>:d r26.0<1;0>:d r18.0<1;0>:d 256:w
        mad (8|M0) r27.0<1>:d r27.0<1;0>:d r19.0<1;0>:d 256:w
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r22.0<1>:f r22.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r23.0<1>:f r23.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r24.0<1>:f r24.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r25.0<1>:f r25.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r26.0<1>:f r26.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r27.0<1>:f r27.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r110.0<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r110.1<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r110.2<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r110.3<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r110.4<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r110.5<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r110.6<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r110.7<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r20.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r21.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r100.0<1;0>:f r22.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r100.0<1;0>:f r23.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r100.0<1;0>:f r24.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r100.0<1;0>:f r25.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r100.0<1;0>:f r26.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r100.0<1;0>:f r27.0<1>:f
        mad (8|M0) r192.0<1>:f r192.0<1;0>:f acc0.0<1;0>:f r108.0<0>:f {Compacted}
        mad (8|M0) r193.0<1>:f r193.0<1;0>:f acc1.0<1;0>:f r108.1<0>:f {Compacted}
        mad (8|M0) r194.0<1>:f r194.0<1;0>:f acc2.0<1;0>:f r108.2<0>:f {Compacted}
        mad (8|M0) r195.0<1>:f r195.0<1;0>:f acc3.0<1;0>:f r108.3<0>:f {Compacted}
        mad (8|M0) r196.0<1>:f r196.0<1;0>:f acc4.0<1;0>:f r108.4<0>:f {Compacted}
        mad (8|M0) r197.0<1>:f r197.0<1;0>:f acc5.0<1;0>:f r108.5<0>:f {Compacted}
        mad (8|M0) r198.0<1>:f r198.0<1;0>:f acc6.0<1;0>:f r108.6<0>:f {Compacted}
        mad (8|M0) r199.0<1>:f r199.0<1;0>:f acc7.0<1;0>:f r108.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r12:d null:d r52:b r112.0:b {$6}
        dpasw.8x8 (8|M0) r20:d null:d r52:b r116.0:ub {$7}
        sync.nop null {$8.dst}
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w {$9.dst}
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mad (8|M0) r38.0<1>:d r38.0<1;0>:d r30.0<1;0>:d 256:w
        mad (8|M0) r39.0<1>:d r39.0<1;0>:d r31.0<1;0>:d 256:w
        mad (8|M0) r40.0<1>:d r40.0<1;0>:d r32.0<1;0>:d 256:w
        mad (8|M0) r41.0<1>:d r41.0<1;0>:d r33.0<1;0>:d 256:w
        mad (8|M0) r42.0<1>:d r42.0<1;0>:d r34.0<1;0>:d 256:w
        mad (8|M0) r43.0<1>:d r43.0<1;0>:d r35.0<1;0>:d 256:w
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r38.0<1>:f r38.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r39.0<1>:f r39.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r40.0<1>:f r40.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r41.0<1>:f r41.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r42.0<1>:f r42.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r43.0<1>:f r43.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r111.0<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r111.1<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r111.2<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r111.3<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r111.4<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r111.5<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r111.6<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r111.7<0;1,0>:f r101.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r100.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r100.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r100.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r100.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r100.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r100.0<1;0>:f r43.0<1>:f
        mad (8|M0) r200.0<1>:f r200.0<1;0>:f acc0.0<1;0>:f r109.0<0>:f {Compacted}
        mad (8|M0) r201.0<1>:f r201.0<1;0>:f acc1.0<1;0>:f r109.1<0>:f {Compacted}
        mad (8|M0) r202.0<1>:f r202.0<1;0>:f acc2.0<1;0>:f r109.2<0>:f {Compacted}
        mad (8|M0) r203.0<1>:f r203.0<1;0>:f acc3.0<1;0>:f r109.3<0>:f {Compacted}
        mad (8|M0) r204.0<1>:f r204.0<1;0>:f acc4.0<1;0>:f r109.4<0>:f {Compacted}
        mad (8|M0) r205.0<1>:f r205.0<1;0>:f acc5.0<1;0>:f r109.5<0>:f {Compacted}
        mad (8|M0) r206.0<1>:f r206.0<1;0>:f acc6.0<1;0>:f r109.6<0>:f {Compacted}
        mad (8|M0) r207.0<1>:f r207.0<1;0>:f acc7.0<1;0>:f r109.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r28:d null:d r52:b r120.0:b {$8}
        dpasw.8x8 (8|M0) r36:d null:d r52:b r124.0:ub {$9}
        and (8|M0) r44.0<1>:ud r84.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r45.0<1>:ud r84.0<1;1,0>:ud 4:w
        and (8|M0) r46.0<1>:ud r85.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r47.0<1>:ud r85.0<1;1,0>:ud 4:w
        and (8|M0) r48.0<1>:ud r86.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r49.0<1>:ud r86.0<1;1,0>:ud 4:w
        and (8|M0) r50.0<1>:ud r87.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r51.0<1>:ud r87.0<1;1,0>:ud 4:w
        and (8|M0) r45.0<1>:ud r45.0<1;1,0>:ud 0x0F0F0F0F:ud {I@7}
        and (8|M0) r47.0<1>:ud r47.0<1;1,0>:ud 0x0F0F0F0F:ud {I@6}
        and (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 0x0F0F0F0F:ud {I@5}
        and (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 0x0F0F0F0F:ud {I@4}
// c = 5
        sync.nop null {$6.dst}
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w {$7.dst}
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mad (8|M0) r22.0<1>:d r22.0<1;0>:d r14.0<1;0>:d 256:w
        mad (8|M0) r23.0<1>:d r23.0<1;0>:d r15.0<1;0>:d 256:w
        mad (8|M0) r24.0<1>:d r24.0<1;0>:d r16.0<1;0>:d 256:w
        mad (8|M0) r25.0<1>:d r25.0<1;0>:d r17.0<1;0>:d 256:w
        mad (8|M0) r26.0<1>:d r26.0<1;0>:d r18.0<1;0>:d 256:w
        mad (8|M0) r27.0<1>:d r27.0<1;0>:d r19.0<1;0>:d 256:w
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r22.0<1>:f r22.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r23.0<1>:f r23.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r24.0<1>:f r24.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r25.0<1>:f r25.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r26.0<1>:f r26.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r27.0<1>:f r27.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r110.0<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r110.1<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r110.2<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r110.3<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r110.4<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r110.5<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r110.6<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r110.7<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r20.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r21.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r22.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r102.0<1;0>:f r23.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r102.0<1;0>:f r24.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r102.0<1;0>:f r25.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r102.0<1;0>:f r26.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r102.0<1;0>:f r27.0<1>:f
        mad (8|M0) r208.0<1>:f r208.0<1;0>:f acc0.0<1;0>:f r108.0<0>:f {Compacted}
        mad (8|M0) r209.0<1>:f r209.0<1;0>:f acc1.0<1;0>:f r108.1<0>:f {Compacted}
        mad (8|M0) r210.0<1>:f r210.0<1;0>:f acc2.0<1;0>:f r108.2<0>:f {Compacted}
        mad (8|M0) r211.0<1>:f r211.0<1;0>:f acc3.0<1;0>:f r108.3<0>:f {Compacted}
        mad (8|M0) r212.0<1>:f r212.0<1;0>:f acc4.0<1;0>:f r108.4<0>:f {Compacted}
        mad (8|M0) r213.0<1>:f r213.0<1;0>:f acc5.0<1;0>:f r108.5<0>:f {Compacted}
        mad (8|M0) r214.0<1>:f r214.0<1;0>:f acc6.0<1;0>:f r108.6<0>:f {Compacted}
        mad (8|M0) r215.0<1>:f r215.0<1;0>:f acc7.0<1;0>:f r108.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r12:d null:d r44:b r112.0:b {$6}
        dpasw.8x8 (8|M0) r20:d null:d r44:b r116.0:ub {$7}
        sync.nop null {$8.dst}
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w {$9.dst}
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mad (8|M0) r38.0<1>:d r38.0<1;0>:d r30.0<1;0>:d 256:w
        mad (8|M0) r39.0<1>:d r39.0<1;0>:d r31.0<1;0>:d 256:w
        mad (8|M0) r40.0<1>:d r40.0<1;0>:d r32.0<1;0>:d 256:w
        mad (8|M0) r41.0<1>:d r41.0<1;0>:d r33.0<1;0>:d 256:w
        mad (8|M0) r42.0<1>:d r42.0<1;0>:d r34.0<1;0>:d 256:w
        mad (8|M0) r43.0<1>:d r43.0<1;0>:d r35.0<1;0>:d 256:w
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r38.0<1>:f r38.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r39.0<1>:f r39.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r40.0<1>:f r40.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r41.0<1>:f r41.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r42.0<1>:f r42.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r43.0<1>:f r43.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r111.0<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r111.1<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r111.2<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r111.3<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r111.4<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r111.5<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r111.6<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r111.7<0;1,0>:f r103.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r102.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r102.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r102.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r102.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r102.0<1;0>:f r43.0<1>:f
        mad (8|M0) r216.0<1>:f r216.0<1;0>:f acc0.0<1;0>:f r109.0<0>:f {Compacted}
        mad (8|M0) r217.0<1>:f r217.0<1;0>:f acc1.0<1;0>:f r109.1<0>:f {Compacted}
        mad (8|M0) r218.0<1>:f r218.0<1;0>:f acc2.0<1;0>:f r109.2<0>:f {Compacted}
        mad (8|M0) r219.0<1>:f r219.0<1;0>:f acc3.0<1;0>:f r109.3<0>:f {Compacted}
        mad (8|M0) r220.0<1>:f r220.0<1;0>:f acc4.0<1;0>:f r109.4<0>:f {Compacted}
        mad (8|M0) r221.0<1>:f r221.0<1;0>:f acc5.0<1;0>:f r109.5<0>:f {Compacted}
        mad (8|M0) r222.0<1>:f r222.0<1;0>:f acc6.0<1;0>:f r109.6<0>:f {Compacted}
        mad (8|M0) r223.0<1>:f r223.0<1;0>:f acc7.0<1;0>:f r109.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r28:d null:d r44:b r120.0:b {$8}
        dpasw.8x8 (8|M0) r36:d null:d r44:b r124.0:ub {$9}
        and (8|M0) r52.0<1>:ud r88.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r53.0<1>:ud r88.0<1;1,0>:ud 4:w
        and (8|M0) r54.0<1>:ud r89.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r55.0<1>:ud r89.0<1;1,0>:ud 4:w
        and (8|M0) r56.0<1>:ud r90.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r57.0<1>:ud r90.0<1;1,0>:ud 4:w
        and (8|M0) r58.0<1>:ud r91.0<1;1,0>:ud 0x0F0F0F0F:ud
        shr (8|M0) r59.0<1>:ud r91.0<1;1,0>:ud 4:w
        and (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud 0x0F0F0F0F:ud {I@7}
        and (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 0x0F0F0F0F:ud {I@6}
        and (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 0x0F0F0F0F:ud {I@5}
        and (8|M0) r59.0<1>:ud r59.0<1;1,0>:ud 0x0F0F0F0F:ud {I@4}
        sync.nop null {I@1}
(W&f1.1) send.ugm (1|M0) r76 r4 null:0 a0.1 0x2300F700 {ExBSO,$3}
// c = 6
        sync.nop null {$6.dst}
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w {$7.dst}
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mad (8|M0) r22.0<1>:d r22.0<1;0>:d r14.0<1;0>:d 256:w
        mad (8|M0) r23.0<1>:d r23.0<1;0>:d r15.0<1;0>:d 256:w
        mad (8|M0) r24.0<1>:d r24.0<1;0>:d r16.0<1;0>:d 256:w
        mad (8|M0) r25.0<1>:d r25.0<1;0>:d r17.0<1;0>:d 256:w
        mad (8|M0) r26.0<1>:d r26.0<1;0>:d r18.0<1;0>:d 256:w
        mad (8|M0) r27.0<1>:d r27.0<1;0>:d r19.0<1;0>:d 256:w
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r22.0<1>:f r22.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r23.0<1>:f r23.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r24.0<1>:f r24.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r25.0<1>:f r25.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r26.0<1>:f r26.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r27.0<1>:f r27.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r110.0<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r110.1<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r110.2<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r110.3<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r110.4<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r110.5<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r110.6<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r110.7<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r20.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r21.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r104.0<1;0>:f r22.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r104.0<1;0>:f r23.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r104.0<1;0>:f r24.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r104.0<1;0>:f r25.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r104.0<1;0>:f r26.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r104.0<1;0>:f r27.0<1>:f
        mad (8|M0) r224.0<1>:f r224.0<1;0>:f acc0.0<1;0>:f r108.0<0>:f {Compacted}
        mad (8|M0) r225.0<1>:f r225.0<1;0>:f acc1.0<1;0>:f r108.1<0>:f {Compacted}
        mad (8|M0) r226.0<1>:f r226.0<1;0>:f acc2.0<1;0>:f r108.2<0>:f {Compacted}
        mad (8|M0) r227.0<1>:f r227.0<1;0>:f acc3.0<1;0>:f r108.3<0>:f {Compacted}
        mad (8|M0) r228.0<1>:f r228.0<1;0>:f acc4.0<1;0>:f r108.4<0>:f {Compacted}
        mad (8|M0) r229.0<1>:f r229.0<1;0>:f acc5.0<1;0>:f r108.5<0>:f {Compacted}
        mad (8|M0) r230.0<1>:f r230.0<1;0>:f acc6.0<1;0>:f r108.6<0>:f {Compacted}
        mad (8|M0) r231.0<1>:f r231.0<1;0>:f acc7.0<1;0>:f r108.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r12:d null:d r52:b r112.0:b {$6}
        dpasw.8x8 (8|M0) r20:d null:d r52:b r116.0:ub {$7}
        sync.nop null {$8.dst}
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w {$9.dst}
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mad (8|M0) r38.0<1>:d r38.0<1;0>:d r30.0<1;0>:d 256:w
        mad (8|M0) r39.0<1>:d r39.0<1;0>:d r31.0<1;0>:d 256:w
        mad (8|M0) r40.0<1>:d r40.0<1;0>:d r32.0<1;0>:d 256:w
        mad (8|M0) r41.0<1>:d r41.0<1;0>:d r33.0<1;0>:d 256:w
        mad (8|M0) r42.0<1>:d r42.0<1;0>:d r34.0<1;0>:d 256:w
        mad (8|M0) r43.0<1>:d r43.0<1;0>:d r35.0<1;0>:d 256:w
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r38.0<1>:f r38.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r39.0<1>:f r39.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r40.0<1>:f r40.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r41.0<1>:f r41.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r42.0<1>:f r42.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r43.0<1>:f r43.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r111.0<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r111.1<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r111.2<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r111.3<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r111.4<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r111.5<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r111.6<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r111.7<0;1,0>:f r105.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r104.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r104.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r104.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r104.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r104.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r104.0<1;0>:f r43.0<1>:f
        mad (8|M0) r232.0<1>:f r232.0<1;0>:f acc0.0<1;0>:f r109.0<0>:f {Compacted}
        mad (8|M0) r233.0<1>:f r233.0<1;0>:f acc1.0<1;0>:f r109.1<0>:f {Compacted}
        mad (8|M0) r234.0<1>:f r234.0<1;0>:f acc2.0<1;0>:f r109.2<0>:f {Compacted}
        mad (8|M0) r235.0<1>:f r235.0<1;0>:f acc3.0<1;0>:f r109.3<0>:f {Compacted}
        mad (8|M0) r236.0<1>:f r236.0<1;0>:f acc4.0<1;0>:f r109.4<0>:f {Compacted}
        mad (8|M0) r237.0<1>:f r237.0<1;0>:f acc5.0<1;0>:f r109.5<0>:f {Compacted}
        mad (8|M0) r238.0<1>:f r238.0<1;0>:f acc6.0<1;0>:f r109.6<0>:f {Compacted}
        mad (8|M0) r239.0<1>:f r239.0<1;0>:f acc7.0<1;0>:f r109.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r28:d null:d r52:b r120.0:b {$8}
        dpasw.8x8 (8|M0) r36:d null:d r52:b r124.0:ub {$9}
// c = 7
        sync.nop null {$6.dst}
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w {$7.dst}
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mad (8|M0) r22.0<1>:d r22.0<1;0>:d r14.0<1;0>:d 256:w
        mad (8|M0) r23.0<1>:d r23.0<1;0>:d r15.0<1;0>:d 256:w
        mad (8|M0) r24.0<1>:d r24.0<1;0>:d r16.0<1;0>:d 256:w
        mad (8|M0) r25.0<1>:d r25.0<1;0>:d r17.0<1;0>:d 256:w
        mad (8|M0) r26.0<1>:d r26.0<1;0>:d r18.0<1;0>:d 256:w
        mad (8|M0) r27.0<1>:d r27.0<1;0>:d r19.0<1;0>:d 256:w
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r22.0<1>:f r22.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r23.0<1>:f r23.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r24.0<1>:f r24.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r25.0<1>:f r25.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r26.0<1>:f r26.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r27.0<1>:f r27.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r110.0<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r110.1<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r110.2<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r110.3<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r110.4<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r110.5<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r110.6<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r110.7<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r106.0<1;0>:f r20.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r21.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r22.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r106.0<1;0>:f r23.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r106.0<1;0>:f r24.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r106.0<1;0>:f r25.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r106.0<1;0>:f r26.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r106.0<1;0>:f r27.0<1>:f
        mad (8|M0) r240.0<1>:f r240.0<1;0>:f acc0.0<1;0>:f r108.0<0>:f {Compacted}
        mad (8|M0) r241.0<1>:f r241.0<1;0>:f acc1.0<1;0>:f r108.1<0>:f {Compacted}
        mad (8|M0) r242.0<1>:f r242.0<1;0>:f acc2.0<1;0>:f r108.2<0>:f {Compacted}
        mad (8|M0) r243.0<1>:f r243.0<1;0>:f acc3.0<1;0>:f r108.3<0>:f {Compacted}
        mad (8|M0) r244.0<1>:f r244.0<1;0>:f acc4.0<1;0>:f r108.4<0>:f {Compacted}
        mad (8|M0) r245.0<1>:f r245.0<1;0>:f acc5.0<1;0>:f r108.5<0>:f {Compacted}
        mad (8|M0) r246.0<1>:f r246.0<1;0>:f acc6.0<1;0>:f r108.6<0>:f {Compacted}
        mad (8|M0) r247.0<1>:f r247.0<1;0>:f acc7.0<1;0>:f r108.7<0>:f {Compacted}
        sync.nop null {$8.dst}
        sync.nop null {$9.dst}
(W&f1.1) send.ugm (1|M0) r112 r1 null:0 a0.0 0x2300F700 {ExBSO,$0}
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mad (8|M0) r38.0<1>:d r38.0<1;0>:d r30.0<1;0>:d 256:w
        mad (8|M0) r39.0<1>:d r39.0<1;0>:d r31.0<1;0>:d 256:w
        mad (8|M0) r40.0<1>:d r40.0<1;0>:d r32.0<1;0>:d 256:w
        mad (8|M0) r41.0<1>:d r41.0<1;0>:d r33.0<1;0>:d 256:w
        mad (8|M0) r42.0<1>:d r42.0<1;0>:d r34.0<1;0>:d 256:w
        mad (8|M0) r43.0<1>:d r43.0<1;0>:d r35.0<1;0>:d 256:w
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r38.0<1>:f r38.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r39.0<1>:f r39.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r40.0<1>:f r40.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r41.0<1>:f r41.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r42.0<1>:f r42.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r43.0<1>:f r43.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r111.0<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r111.1<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r111.2<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r111.3<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r111.4<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r111.5<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r111.6<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r111.7<0;1,0>:f r107.0<1;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r106.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r106.0<1;0>:f r39.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r106.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r106.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r106.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r106.0<1;0>:f r43.0<1>:f
        mad (8|M0) r248.0<1>:f r248.0<1;0>:f acc0.0<1;0>:f r109.0<0>:f {Compacted}
        mad (8|M0) r249.0<1>:f r249.0<1;0>:f acc1.0<1;0>:f r109.1<0>:f {Compacted}
        mad (8|M0) r250.0<1>:f r250.0<1;0>:f acc2.0<1;0>:f r109.2<0>:f {Compacted}
        mad (8|M0) r251.0<1>:f r251.0<1;0>:f acc3.0<1;0>:f r109.3<0>:f {Compacted}
        mad (8|M0) r252.0<1>:f r252.0<1;0>:f acc4.0<1;0>:f r109.4<0>:f {Compacted}
        mad (8|M0) r253.0<1>:f r253.0<1;0>:f acc5.0<1;0>:f r109.5<0>:f {Compacted}
        mad (8|M0) r254.0<1>:f r254.0<1;0>:f acc6.0<1;0>:f r109.6<0>:f {Compacted}
        mad (8|M0) r255.0<1>:f r255.0<1;0>:f acc7.0<1;0>:f r109.7<0>:f {Compacted}
        sync.nop null {F@1}
(W&f1.1) send.ugm (1|M0) r100 r6 null:0 a0.1 0x2280F500 {ExBSO,$5}
(W&f1.1) send.ugm (1|M0) r108 r2 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W&f1.1) jmpi LStep

// The end. f1.0: keys or values, f1.1: values. r10.0 half of the head, r10.1 head, r10.2 head * ceil(m / 16) + token tile.
        sync.allwr null
        sync.allrd null
(W)     shr (1|M0) r11.5<1>:ud r1.7<0;1,0>:ud 6:w {A@1}
(W)     shl (1|M0) r11.6<1>:ud r11.5<0;1,0>:ud 1:w {A@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:ud r11.4<0;1,0>:ud r11.5<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (ge)f1.1 null<1>:ud r11.4<0;1,0>:ud r11.6<0;1,0>:ud {A@1}
(W&f1.0) add (1|M0) r11.4<1>:d r11.4<0;1,0>:d -r11.5<0;1,0>:d {A@1}
(W&f1.1) add (1|M0) r11.4<1>:d r11.4<0;1,0>:d -r11.5<0;1,0>:d {A@1}
(W)     and (1|M0) r10.0<1>:ud r11.4<0;1,0>:ud 1:uw {A@1}
(W)     shr (1|M0) r10.1<1>:ud r11.4<0;1,0>:ud 1:w {A@1}
(W)     add (1|M0) r10.2<1>:ud r1.6<0;1,0>:ud 15:uw {A@1}
(W)     shr (1|M0) r10.2<1>:ud r10.2<0;1,0>:ud 4:w {A@1}
(W)     mul (1|M0) r10.2<1>:ud r10.1<0;1,0>:ud r10.4<0;1,0>:uw {A@1}
(W)     add (1|M0) r10.2<1>:ud r10.2<0;1,0>:ud r9.3<0;1,0>:ud {A@1}
(W)     shl (1|M0) r10.3<1>:ud r10.0<0;1,0>:ud 10:w {A@1}
// Tokens m and later are zero: the attention multiplies missing keys by 0, which must not meet inf.
(W)     add (1|M0) r8.0<1>:d r1.6<0;1,0>:d -r9.7<0;1,0>:d {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:d r8.0<0;1,0>:d 16:w {A@1}
(W&f0.0) jmpi LWhole
LTail:
(W)     shl (1|M0) r8.1<1>:ud r8.0<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) r8.1<1>:ud r8.1<0;1,0>:ud 4096:uw {A@1}
(W)     mov (1|M0) a0.15<1>:uw r8.2<0;1,0>:uw {A@1}
LTailRows:
(W)     mov (8|M0) r[a0.15]<1>:ud 0x0:ud {A@1}
(W)     add (1|M0) a0.15<1>:uw a0.15<0;1,0>:uw 512:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.15<0;1,0>:uw 8192:uw {A@1}
(W&f0.0) jmpi LTailRows
(W)     add (1|M0) r8.0<1>:d r8.0<0;1,0>:d 1:w {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:d r8.0<0;1,0>:d 16:w {A@1}
(W&f0.0) jmpi LTail
LWhole:
(W&f1.1) jmpi LValues

// The sums of squares of 16 dims at a time, d = 0..3, in dit_qkv's order: over the lanes of [0-7] + [8-15], then [0-3] + [4-7],
// then x + y + z + w. r96 + 2d: tokens 0-7, r97 + 2d: tokens 8-15. a0.15 the dims of token 0, a0.14 the result.
(W)     mov (1|M0) a0.15<1>:uw 4608:uw {A@1}
(W)     mov (1|M0) a0.14<1>:uw 3072:uw {A@1}
LSquares:
        mov (8|M0) r12.0<1>:ud r[a0.15,-512]<1;1,0>:ud {A@1}
        mov (8|M0) r13.0<1>:ud r[a0.15,-480]<1;1,0>:ud
        mov (8|M0) r14.0<1>:ud r[a0.15,-448]<1;1,0>:ud
        mov (8|M0) r15.0<1>:ud r[a0.15,-416]<1;1,0>:ud
        mov (8|M0) r16.0<1>:ud r[a0.15,-384]<1;1,0>:ud
        mov (8|M0) r17.0<1>:ud r[a0.15,-352]<1;1,0>:ud
        mov (8|M0) r18.0<1>:ud r[a0.15,-320]<1;1,0>:ud
        mov (8|M0) r19.0<1>:ud r[a0.15,-288]<1;1,0>:ud
        mov (8|M0) r28.0<1>:ud r[a0.15,0]<1;1,0>:ud
        mov (8|M0) r29.0<1>:ud r[a0.15,32]<1;1,0>:ud
        mov (8|M0) r30.0<1>:ud r[a0.15,64]<1;1,0>:ud
        mov (8|M0) r31.0<1>:ud r[a0.15,96]<1;1,0>:ud
        mov (8|M0) r32.0<1>:ud r[a0.15,128]<1;1,0>:ud
        mov (8|M0) r33.0<1>:ud r[a0.15,160]<1;1,0>:ud
        mov (8|M0) r34.0<1>:ud r[a0.15,192]<1;1,0>:ud
        mov (8|M0) r35.0<1>:ud r[a0.15,224]<1;1,0>:ud
        sync.nop null {I@1}
        mul (8|M0) acc0.0<1>:f r12.0<1;1,0>:f r12.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r13.0<1;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r14.0<1;1,0>:f r14.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r15.0<1;1,0>:f r15.0<1;1,0>:f
        mul (8|M0) acc4.0<1>:f r16.0<1;1,0>:f r16.0<1;1,0>:f
        mul (8|M0) acc5.0<1>:f r17.0<1;1,0>:f r17.0<1;1,0>:f
        mul (8|M0) acc6.0<1>:f r18.0<1;1,0>:f r18.0<1;1,0>:f
        mul (8|M0) acc7.0<1>:f r19.0<1;1,0>:f r19.0<1;1,0>:f
        mov (8|M0) r20.0<1>:ud r[a0.15,-256]<1;1,0>:ud
        mov (8|M0) r21.0<1>:ud r[a0.15,-224]<1;1,0>:ud
        mov (8|M0) r22.0<1>:ud r[a0.15,-192]<1;1,0>:ud
        mov (8|M0) r23.0<1>:ud r[a0.15,-160]<1;1,0>:ud
        mov (8|M0) r24.0<1>:ud r[a0.15,-128]<1;1,0>:ud
        mov (8|M0) r25.0<1>:ud r[a0.15,-96]<1;1,0>:ud
        mov (8|M0) r26.0<1>:ud r[a0.15,-64]<1;1,0>:ud
        mov (8|M0) r27.0<1>:ud r[a0.15,-32]<1;1,0>:ud
        mul (8|M0) r28.0<1>:f r28.0<1;1,0>:f r28.0<1;1,0>:f
        mul (8|M0) r29.0<1>:f r29.0<1;1,0>:f r29.0<1;1,0>:f
        mul (8|M0) r30.0<1>:f r30.0<1;1,0>:f r30.0<1;1,0>:f
        mul (8|M0) r31.0<1>:f r31.0<1;1,0>:f r31.0<1;1,0>:f
        mul (8|M0) r32.0<1>:f r32.0<1;1,0>:f r32.0<1;1,0>:f
        mul (8|M0) r33.0<1>:f r33.0<1;1,0>:f r33.0<1;1,0>:f
        mul (8|M0) r34.0<1>:f r34.0<1;1,0>:f r34.0<1;1,0>:f
        mul (8|M0) r35.0<1>:f r35.0<1;1,0>:f r35.0<1;1,0>:f
        mov (8|M0) r36.0<1>:ud r[a0.15,256]<1;1,0>:ud
        mov (8|M0) r37.0<1>:ud r[a0.15,288]<1;1,0>:ud
        mov (8|M0) r38.0<1>:ud r[a0.15,320]<1;1,0>:ud
        mov (8|M0) r39.0<1>:ud r[a0.15,352]<1;1,0>:ud
        mov (8|M0) r40.0<1>:ud r[a0.15,384]<1;1,0>:ud
        mov (8|M0) r41.0<1>:ud r[a0.15,416]<1;1,0>:ud
        mov (8|M0) r42.0<1>:ud r[a0.15,448]<1;1,0>:ud
        mov (8|M0) r43.0<1>:ud r[a0.15,480]<1;1,0>:ud
        sync.nop null {F@1}
        add (8|M0) r12.0<1>:f acc0.0<1;1,0>:f r28.0<1;1,0>:f
        add (8|M0) r13.0<1>:f acc1.0<1;1,0>:f r29.0<1;1,0>:f
        add (8|M0) r14.0<1>:f acc2.0<1;1,0>:f r30.0<1;1,0>:f
        add (8|M0) r15.0<1>:f acc3.0<1;1,0>:f r31.0<1;1,0>:f
        add (8|M0) r16.0<1>:f acc4.0<1;1,0>:f r32.0<1;1,0>:f
        add (8|M0) r17.0<1>:f acc5.0<1;1,0>:f r33.0<1;1,0>:f
        add (8|M0) r18.0<1>:f acc6.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r19.0<1>:f acc7.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {I@1}
        mul (8|M0) acc0.0<1>:f r20.0<1;1,0>:f r20.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r21.0<1;1,0>:f r21.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r22.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r23.0<1;1,0>:f r23.0<1;1,0>:f
        mul (8|M0) acc4.0<1>:f r24.0<1;1,0>:f r24.0<1;1,0>:f
        mul (8|M0) acc5.0<1>:f r25.0<1;1,0>:f r25.0<1;1,0>:f
        mul (8|M0) acc6.0<1>:f r26.0<1;1,0>:f r26.0<1;1,0>:f
        mul (8|M0) acc7.0<1>:f r27.0<1;1,0>:f r27.0<1;1,0>:f
        mul (8|M0) r36.0<1>:f r36.0<1;1,0>:f r36.0<1;1,0>:f
        mul (8|M0) r37.0<1>:f r37.0<1;1,0>:f r37.0<1;1,0>:f
        mul (8|M0) r38.0<1>:f r38.0<1;1,0>:f r38.0<1;1,0>:f
        mul (8|M0) r39.0<1>:f r39.0<1;1,0>:f r39.0<1;1,0>:f
        mul (8|M0) r40.0<1>:f r40.0<1;1,0>:f r40.0<1;1,0>:f
        mul (8|M0) r41.0<1>:f r41.0<1;1,0>:f r41.0<1;1,0>:f
        mul (8|M0) r42.0<1>:f r42.0<1;1,0>:f r42.0<1;1,0>:f
        mul (8|M0) r43.0<1>:f r43.0<1;1,0>:f r43.0<1;1,0>:f
        sync.nop null {F@1}
        add (8|M0) r20.0<1>:f acc0.0<1;1,0>:f r36.0<1;1,0>:f
        add (8|M0) r21.0<1>:f acc1.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r22.0<1>:f acc2.0<1;1,0>:f r38.0<1;1,0>:f
        add (8|M0) r23.0<1>:f acc3.0<1;1,0>:f r39.0<1;1,0>:f
        add (8|M0) r24.0<1>:f acc4.0<1;1,0>:f r40.0<1;1,0>:f
        add (8|M0) r25.0<1>:f acc5.0<1;1,0>:f r41.0<1;1,0>:f
        add (8|M0) r26.0<1>:f acc6.0<1;1,0>:f r42.0<1;1,0>:f
        add (8|M0) r27.0<1>:f acc7.0<1;1,0>:f r43.0<1;1,0>:f
        sync.nop null {F@1}
// r28..35: lanes 4-7 of two tokens; r12, r14, .. r26: lanes 0-3 of the same two
(W)     mov (4|M0) r28.0<1>:ud r12.4<1;1,0>:ud
(W)     mov (4|M0) r28.4<1>:ud r13.4<1;1,0>:ud
(W)     mov (4|M0) r29.0<1>:ud r14.4<1;1,0>:ud
(W)     mov (4|M0) r29.4<1>:ud r15.4<1;1,0>:ud
(W)     mov (4|M0) r30.0<1>:ud r16.4<1;1,0>:ud
(W)     mov (4|M0) r30.4<1>:ud r17.4<1;1,0>:ud
(W)     mov (4|M0) r31.0<1>:ud r18.4<1;1,0>:ud
(W)     mov (4|M0) r31.4<1>:ud r19.4<1;1,0>:ud
(W)     mov (4|M0) r32.0<1>:ud r20.4<1;1,0>:ud
(W)     mov (4|M0) r32.4<1>:ud r21.4<1;1,0>:ud
(W)     mov (4|M0) r33.0<1>:ud r22.4<1;1,0>:ud
(W)     mov (4|M0) r33.4<1>:ud r23.4<1;1,0>:ud
(W)     mov (4|M0) r34.0<1>:ud r24.4<1;1,0>:ud
(W)     mov (4|M0) r34.4<1>:ud r25.4<1;1,0>:ud
(W)     mov (4|M0) r35.0<1>:ud r26.4<1;1,0>:ud
(W)     mov (4|M0) r35.4<1>:ud r27.4<1;1,0>:ud
(W)     mov (4|M0) r12.4<1>:ud r13.0<1;1,0>:ud
(W)     mov (4|M0) r14.4<1>:ud r15.0<1;1,0>:ud
(W)     mov (4|M0) r16.4<1>:ud r17.0<1;1,0>:ud
(W)     mov (4|M0) r18.4<1>:ud r19.0<1;1,0>:ud
(W)     mov (4|M0) r20.4<1>:ud r21.0<1;1,0>:ud
(W)     mov (4|M0) r22.4<1>:ud r23.0<1;1,0>:ud
(W)     mov (4|M0) r24.4<1>:ud r25.0<1;1,0>:ud
(W)     mov (4|M0) r26.4<1>:ud r27.0<1;1,0>:ud
        sync.nop null {I@1}
        add (8|M0) r36.0<1>:f r12.0<1;1,0>:f r28.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r14.0<1;1,0>:f r29.0<1;1,0>:f
        add (8|M0) r38.0<1>:f r16.0<1;1,0>:f r30.0<1;1,0>:f
        add (8|M0) r39.0<1>:f r18.0<1;1,0>:f r31.0<1;1,0>:f
        add (8|M0) r40.0<1>:f r20.0<1;1,0>:f r32.0<1;1,0>:f
        add (8|M0) r41.0<1>:f r22.0<1;1,0>:f r33.0<1;1,0>:f
        add (8|M0) r42.0<1>:f r24.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r43.0<1>:f r26.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {F@1}
// r44..47 x y z w of tokens 0-7, r48..51 of tokens 8-15
(W)     mov (4|M0) r44.0<1>:ud r36.0<4;1,0>:ud
(W)     mov (4|M0) r44.4<1>:ud r38.0<4;1,0>:ud
(W)     mov (4|M0) r45.0<1>:ud r36.1<4;1,0>:ud
(W)     mov (4|M0) r45.4<1>:ud r38.1<4;1,0>:ud
(W)     mov (4|M0) r46.0<1>:ud r36.2<4;1,0>:ud
(W)     mov (4|M0) r46.4<1>:ud r38.2<4;1,0>:ud
(W)     mov (4|M0) r47.0<1>:ud r36.3<4;1,0>:ud
(W)     mov (4|M0) r47.4<1>:ud r38.3<4;1,0>:ud
(W)     mov (4|M0) r48.0<1>:ud r40.0<4;1,0>:ud
(W)     mov (4|M0) r48.4<1>:ud r42.0<4;1,0>:ud
(W)     mov (4|M0) r49.0<1>:ud r40.1<4;1,0>:ud
(W)     mov (4|M0) r49.4<1>:ud r42.1<4;1,0>:ud
(W)     mov (4|M0) r50.0<1>:ud r40.2<4;1,0>:ud
(W)     mov (4|M0) r50.4<1>:ud r42.2<4;1,0>:ud
(W)     mov (4|M0) r51.0<1>:ud r40.3<4;1,0>:ud
(W)     mov (4|M0) r51.4<1>:ud r42.3<4;1,0>:ud
        sync.nop null {I@1}
        add (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r45.0<1;1,0>:f
        add (8|M0) acc1.0<1>:f r48.0<1;1,0>:f r49.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r46.0<1;1,0>:f
        add (8|M0) acc1.0<1>:f acc1.0<1;1,0>:f r50.0<1;1,0>:f
        add (8|M0) r[a0.14]<1>:f acc0.0<1;1,0>:f r47.0<1;1,0>:f
        add (8|M0) r[a0.14,32]<1>:f acc1.0<1;1,0>:f r51.0<1;1,0>:f
(W)     add (1|M0) a0.14<1>:uw a0.14<0;1,0>:uw 64:uw {A@1}
(W)     add (1|M0) a0.15<1>:uw a0.15<0;1,0>:uw 1024:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.15<0;1,0>:uw 8192:uw {A@1}
(W&f0.0) jmpi LSquares

// Under way meanwhile: r12..75 the first quarter of the angles, r112..119 the norm's weights.
        sync.nop null {A@1}
(W)     shl (1|M0) r1.0<1>:ud r9.3<0;1,0>:ud 14:w {A@1}
(W)     shl (1|M0) r5.0<1>:ud r10.0<0;1,0>:ud 13:w {A@1}
(W)     add (1|M0) r1.0<1>:ud r1.0<0;1,0>:ud r5.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r2.0<1>:ud r1.0<0;1,0>:ud 512:uw {A@1}
(W)     add (1|M0) r3.0<1>:ud r1.0<0;1,0>:ud 1024:uw {A@1}
(W)     add (1|M0) r4.0<1>:ud r1.0<0;1,0>:ud 1536:uw {A@1}
(W)     shl (1|M0) r5.0<1>:ud r10.0<0;1,0>:ud 8:w {A@1}
(W&f1.0) add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 512:uw {A@1}
(W)     send.ugm (1|M0) r12 r1 null:0 a0.4 0x2300F700 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r28 r2 null:0 a0.4 0x2300F700 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) r44 r3 null:0 a0.4 0x2300F700 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) r60 r4 null:0 a0.4 0x2300F700 {ExBSO,A@1,$3}
(W)     send.ugm (1|M0) r112 r5 null:0 a0.5 0x2280F500 {ExBSO,A@1,$4}
// The other half of the head is in the pair's other thread: r104..111 its sums, through local memory.
(W)     shl (1|M0) r7.0<1>:ud r9.0<0;1,0>:ud 8:w {A@1}
(W)     xor (1|M0) r6.0<1>:ud r7.0<0;1,0>:ud 256:uw {A@1}
(W)     send.slm (1|M0) null r7 r96:8 0x0 0x0200F504 {A@1,$5}
(W)     send.slm (1|M0) r8 r0 null:0 0x0 0x0210001F {A@1,$6}
(W)     mov (8|M0) null<1>:ud r8.0<1;1,0>:ud {$6.dst}
(W)     mov (8|M0) r8.0<1>:ud 0x0:ud {A@1}
(W)     mov (2|M0) r8.10<1>:ub r0.11<0;1,0>:ub {A@1}
(W)     send.gtwy (1|M0) null r8 null:0 0x0 0x02000004 {A@1,$7}
(W)     sync.bar null
(W)     send.slm (1|M0) r104 r6 null:0 0x0 0x0280F500 {A@1,$8}
        sync.nop null {$8.dst}
// r120 r121: 1 / sqrt(sum / 128 + 1e-6), the eight sums added as ((0+4) + (2+6)) + ((1+5) + (3+7))
        add (8|M0) acc0.0<1>:f r96.0<1;1,0>:f r104.0<1;1,0>:f
        add (8|M0) acc1.0<1>:f r100.0<1;1,0>:f r108.0<1;1,0>:f
        add (8|M0) acc2.0<1>:f r98.0<1;1,0>:f r106.0<1;1,0>:f
        add (8|M0) acc3.0<1>:f r102.0<1;1,0>:f r110.0<1;1,0>:f
        add (8|M0) acc4.0<1>:f r97.0<1;1,0>:f r105.0<1;1,0>:f
        add (8|M0) acc5.0<1>:f r101.0<1;1,0>:f r109.0<1;1,0>:f
        add (8|M0) acc6.0<1>:f r99.0<1;1,0>:f r107.0<1;1,0>:f
        add (8|M0) acc7.0<1>:f r103.0<1;1,0>:f r111.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
        add (8|M0) r120.0<1>:f acc0.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r121.0<1>:f acc4.0<1;1,0>:f acc6.0<1;1,0>:f
        sync.nop null {F@1}
        mul (8|M0) r120.0<1>:f r120.0<1;1,0>:f 0.0078125:f
        mul (8|M0) r121.0<1>:f r121.0<1;1,0>:f 0.0078125:f
        sync.nop null {F@1}
        add (8|M0) r120.0<1>:f r120.0<1;1,0>:f 1e-06:f
        add (8|M0) r121.0<1>:f r121.0<1;1,0>:f 1e-06:f
        sync.nop null {F@1}
        math.rsqt (8|M0) r120.0<1>:f r120.0<1;1,0>:f {$9}
        math.rsqt (8|M0) r121.0<1>:f r121.0<1;1,0>:f {$8}
// r6 r7: where the results go. Queries: a lane a pair of dims, r7 the second query tile. Keys: one address, r7 keys 4-7 12-15.
(W&f1.0) jmpi LKeyPlace
(W)     mov (8|M0) r8.0<1>:uw 0x76543210:uv {A@1}
(W)     shl (8|M0) r8.0<1>:ud r8.0<1;1,0>:uw 5:w {A@1}
(W)     shl (1|M0) r10.4<1>:ud r10.2<0;1,0>:ud 12:w {A@1}
(W)     add (1|M0) r10.4<1>:ud r10.4<0;1,0>:ud r10.3<0;1,0>:ud {A@1}
        add (8|M0) r6.0<1>:ud r8.0<1;1,0>:ud r10.4<0;1,0>:ud {A@1}
        add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 2048:uw {A@1}
(W)     jmpi LTurnStart
LKeyPlace:
(W)     shl (1|M0) r10.4<1>:ud r10.2<0;1,0>:ud 13:w {A@1}
(W)     add (1|M0) r10.4<1>:ud r10.4<0;1,0>:ud r10.3<0;1,0>:ud {A@1}
        mov (8|M0) r6.0<1>:ud r10.4<0;1,0>:ud {A@1}
        add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 4096:uw {A@1}
LTurnStart:
(W)     mov (1|M0) a0.15<1>:uw 4608:uw {A@1}
(W)     mov (1|M0) a0.14<1>:uw 3584:uw {A@1}
        sync.allwr ($4,$8,$9)
        sync.nop null {$5.src}

// 16 dims of 16 tokens a round. x, y a pair after the norm: x' = cos x - sin y, y' = sin x + cos y, with the first product
// fused and the second rounded: ([-sin cos] * [y y]) + [x x] * [cos sin]. r122 r123 the norm's weights, r80..87 four tokens,
// r88..95 [x x], r96..103 [y y], r104..111 the results; r12..27 the 16 tokens in FP16.
LTurn:
        mov (8|M0) r122.0<1>:ud r[a0.14]<1;1,0>:ud {A@1}
        mov (8|M0) r123.0<1>:ud r[a0.14,32]<1;1,0>:ud
        sync.nop null {$0.dst}
        sync.nop null {I@1}
// tokens 0-3
        mul (8|M0) acc0.0<1>:f r122.0<1;1,0>:f r120.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r123.0<1;1,0>:f r120.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r122.0<1;1,0>:f r120.1<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r120.1<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r122.0<1;1,0>:f r120.2<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r123.0<1;1,0>:f r120.2<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r122.0<1;1,0>:f r120.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r123.0<1;1,0>:f r120.3<0;1,0>:f
        mul (8|M0) r80.0<1>:f r[a0.15,-512]<1;1,0>:f acc0.0<1;1,0>:f
        mul (8|M0) r81.0<1>:f r[a0.15,0]<1;1,0>:f acc1.0<1;1,0>:f
        mul (8|M0) r82.0<1>:f r[a0.15,-480]<1;1,0>:f acc2.0<1;1,0>:f
        mul (8|M0) r83.0<1>:f r[a0.15,32]<1;1,0>:f acc3.0<1;1,0>:f
        mul (8|M0) r84.0<1>:f r[a0.15,-448]<1;1,0>:f acc4.0<1;1,0>:f
        mul (8|M0) r85.0<1>:f r[a0.15,64]<1;1,0>:f acc5.0<1;1,0>:f
        mul (8|M0) r86.0<1>:f r[a0.15,-416]<1;1,0>:f acc6.0<1;1,0>:f
        mul (8|M0) r87.0<1>:f r[a0.15,96]<1;1,0>:f acc7.0<1;1,0>:f
        sync.nop null {F@1}
        mov (8|M0) r88.0<1>:ud r80.0<2;2,0>:ud
        mov (8|M0) r89.0<1>:ud r81.0<2;2,0>:ud
        mov (8|M0) r90.0<1>:ud r82.0<2;2,0>:ud
        mov (8|M0) r91.0<1>:ud r83.0<2;2,0>:ud
        mov (8|M0) r92.0<1>:ud r84.0<2;2,0>:ud
        mov (8|M0) r93.0<1>:ud r85.0<2;2,0>:ud
        mov (8|M0) r94.0<1>:ud r86.0<2;2,0>:ud
        mov (8|M0) r95.0<1>:ud r87.0<2;2,0>:ud
        mov (8|M0) r96.0<1>:ud r80.1<2;2,0>:ud
        mov (8|M0) r97.0<1>:ud r81.1<2;2,0>:ud
        mov (8|M0) r98.0<1>:ud r82.1<2;2,0>:ud
        mov (8|M0) r99.0<1>:ud r83.1<2;2,0>:ud
        mov (8|M0) r100.0<1>:ud r84.1<2;2,0>:ud
        mov (8|M0) r101.0<1>:ud r85.1<2;2,0>:ud
        mov (8|M0) r102.0<1>:ud r86.1<2;2,0>:ud
        mov (8|M0) r103.0<1>:ud r87.1<2;2,0>:ud
        sync.nop null {I@1}
        mul (8|M0) acc0.0<1>:f r96.0<1;1,0>:f r12.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r97.0<1;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r98.0<1;1,0>:f r16.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r99.0<1;1,0>:f r17.0<1;1,0>:f
        mul (8|M0) acc4.0<1>:f r100.0<1;1,0>:f r20.0<1;1,0>:f
        mul (8|M0) acc5.0<1>:f r101.0<1;1,0>:f r21.0<1;1,0>:f
        mul (8|M0) acc6.0<1>:f r102.0<1;1,0>:f r24.0<1;1,0>:f
        mul (8|M0) acc7.0<1>:f r103.0<1;1,0>:f r25.0<1;1,0>:f
        mad (8|M0) r104.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r14.0<1>:f
        mad (8|M0) r105.0<1>:f acc1.0<1;0>:f r89.0<1;0>:f r15.0<1>:f
        mad (8|M0) r106.0<1>:f acc2.0<1;0>:f r90.0<1;0>:f r18.0<1>:f
        mad (8|M0) r107.0<1>:f acc3.0<1;0>:f r91.0<1;0>:f r19.0<1>:f
        mad (8|M0) r108.0<1>:f acc4.0<1;0>:f r92.0<1;0>:f r22.0<1>:f
        mad (8|M0) r109.0<1>:f acc5.0<1;0>:f r93.0<1;0>:f r23.0<1>:f
        mad (8|M0) r110.0<1>:f acc6.0<1;0>:f r94.0<1;0>:f r26.0<1>:f
        mad (8|M0) r111.0<1>:f acc7.0<1;0>:f r95.0<1;0>:f r27.0<1>:f
        sync.nop null {F@1}
        mov (8|M0) r12.0<1>:hf r104.0<1;1,0>:f
        mov (8|M0) r13.0<1>:hf r106.0<1;1,0>:f
        mov (8|M0) r14.0<1>:hf r108.0<1;1,0>:f
        mov (8|M0) r15.0<1>:hf r110.0<1;1,0>:f
        mov (8|M0) r76.0<1>:hf r105.0<1;1,0>:f
        mov (8|M0) r77.0<1>:hf r107.0<1;1,0>:f
        mov (8|M0) r78.0<1>:hf r109.0<1;1,0>:f
        mov (8|M0) r79.0<1>:hf r111.0<1;1,0>:f
        sync.nop null {F@1}
        mov (8|M0) r12.8<1>:uw r76.0<1;1,0>:uw
        mov (8|M0) r13.8<1>:uw r77.0<1;1,0>:uw
        mov (8|M0) r14.8<1>:uw r78.0<1;1,0>:uw
        mov (8|M0) r15.8<1>:uw r79.0<1;1,0>:uw
        sync.nop null {$1.dst}
        sync.nop null {I@1}
// tokens 4-7
        mul (8|M0) acc0.0<1>:f r122.0<1;1,0>:f r120.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r123.0<1;1,0>:f r120.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r122.0<1;1,0>:f r120.5<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r120.5<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r122.0<1;1,0>:f r120.6<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r123.0<1;1,0>:f r120.6<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r122.0<1;1,0>:f r120.7<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r123.0<1;1,0>:f r120.7<0;1,0>:f
        mul (8|M0) r80.0<1>:f r[a0.15,-384]<1;1,0>:f acc0.0<1;1,0>:f
        mul (8|M0) r81.0<1>:f r[a0.15,128]<1;1,0>:f acc1.0<1;1,0>:f
        mul (8|M0) r82.0<1>:f r[a0.15,-352]<1;1,0>:f acc2.0<1;1,0>:f
        mul (8|M0) r83.0<1>:f r[a0.15,160]<1;1,0>:f acc3.0<1;1,0>:f
        mul (8|M0) r84.0<1>:f r[a0.15,-320]<1;1,0>:f acc4.0<1;1,0>:f
        mul (8|M0) r85.0<1>:f r[a0.15,192]<1;1,0>:f acc5.0<1;1,0>:f
        mul (8|M0) r86.0<1>:f r[a0.15,-288]<1;1,0>:f acc6.0<1;1,0>:f
        mul (8|M0) r87.0<1>:f r[a0.15,224]<1;1,0>:f acc7.0<1;1,0>:f
        sync.nop null {F@1}
        mov (8|M0) r88.0<1>:ud r80.0<2;2,0>:ud
        mov (8|M0) r89.0<1>:ud r81.0<2;2,0>:ud
        mov (8|M0) r90.0<1>:ud r82.0<2;2,0>:ud
        mov (8|M0) r91.0<1>:ud r83.0<2;2,0>:ud
        mov (8|M0) r92.0<1>:ud r84.0<2;2,0>:ud
        mov (8|M0) r93.0<1>:ud r85.0<2;2,0>:ud
        mov (8|M0) r94.0<1>:ud r86.0<2;2,0>:ud
        mov (8|M0) r95.0<1>:ud r87.0<2;2,0>:ud
        mov (8|M0) r96.0<1>:ud r80.1<2;2,0>:ud
        mov (8|M0) r97.0<1>:ud r81.1<2;2,0>:ud
        mov (8|M0) r98.0<1>:ud r82.1<2;2,0>:ud
        mov (8|M0) r99.0<1>:ud r83.1<2;2,0>:ud
        mov (8|M0) r100.0<1>:ud r84.1<2;2,0>:ud
        mov (8|M0) r101.0<1>:ud r85.1<2;2,0>:ud
        mov (8|M0) r102.0<1>:ud r86.1<2;2,0>:ud
        mov (8|M0) r103.0<1>:ud r87.1<2;2,0>:ud
        sync.nop null {I@1}
        mul (8|M0) acc0.0<1>:f r96.0<1;1,0>:f r28.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r97.0<1;1,0>:f r29.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r98.0<1;1,0>:f r32.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r99.0<1;1,0>:f r33.0<1;1,0>:f
        mul (8|M0) acc4.0<1>:f r100.0<1;1,0>:f r36.0<1;1,0>:f
        mul (8|M0) acc5.0<1>:f r101.0<1;1,0>:f r37.0<1;1,0>:f
        mul (8|M0) acc6.0<1>:f r102.0<1;1,0>:f r40.0<1;1,0>:f
        mul (8|M0) acc7.0<1>:f r103.0<1;1,0>:f r41.0<1;1,0>:f
        mad (8|M0) r104.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r30.0<1>:f
        mad (8|M0) r105.0<1>:f acc1.0<1;0>:f r89.0<1;0>:f r31.0<1>:f
        mad (8|M0) r106.0<1>:f acc2.0<1;0>:f r90.0<1;0>:f r34.0<1>:f
        mad (8|M0) r107.0<1>:f acc3.0<1;0>:f r91.0<1;0>:f r35.0<1>:f
        mad (8|M0) r108.0<1>:f acc4.0<1;0>:f r92.0<1;0>:f r38.0<1>:f
        mad (8|M0) r109.0<1>:f acc5.0<1;0>:f r93.0<1;0>:f r39.0<1>:f
        mad (8|M0) r110.0<1>:f acc6.0<1;0>:f r94.0<1;0>:f r42.0<1>:f
        mad (8|M0) r111.0<1>:f acc7.0<1;0>:f r95.0<1;0>:f r43.0<1>:f
        sync.nop null {F@1}
        mov (8|M0) r16.0<1>:hf r104.0<1;1,0>:f
        mov (8|M0) r17.0<1>:hf r106.0<1;1,0>:f
        mov (8|M0) r18.0<1>:hf r108.0<1;1,0>:f
        mov (8|M0) r19.0<1>:hf r110.0<1;1,0>:f
        mov (8|M0) r76.0<1>:hf r105.0<1;1,0>:f
        mov (8|M0) r77.0<1>:hf r107.0<1;1,0>:f
        mov (8|M0) r78.0<1>:hf r109.0<1;1,0>:f
        mov (8|M0) r79.0<1>:hf r111.0<1;1,0>:f
        sync.nop null {F@1}
        mov (8|M0) r16.8<1>:uw r76.0<1;1,0>:uw
        mov (8|M0) r17.8<1>:uw r77.0<1;1,0>:uw
        mov (8|M0) r18.8<1>:uw r78.0<1;1,0>:uw
        mov (8|M0) r19.8<1>:uw r79.0<1;1,0>:uw
        sync.nop null {$2.dst}
        sync.nop null {I@1}
// tokens 8-11
        mul (8|M0) acc0.0<1>:f r122.0<1;1,0>:f r121.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r123.0<1;1,0>:f r121.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r122.0<1;1,0>:f r121.1<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r121.1<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r122.0<1;1,0>:f r121.2<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r123.0<1;1,0>:f r121.2<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r122.0<1;1,0>:f r121.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r123.0<1;1,0>:f r121.3<0;1,0>:f
        mul (8|M0) r80.0<1>:f r[a0.15,-256]<1;1,0>:f acc0.0<1;1,0>:f
        mul (8|M0) r81.0<1>:f r[a0.15,256]<1;1,0>:f acc1.0<1;1,0>:f
        mul (8|M0) r82.0<1>:f r[a0.15,-224]<1;1,0>:f acc2.0<1;1,0>:f
        mul (8|M0) r83.0<1>:f r[a0.15,288]<1;1,0>:f acc3.0<1;1,0>:f
        mul (8|M0) r84.0<1>:f r[a0.15,-192]<1;1,0>:f acc4.0<1;1,0>:f
        mul (8|M0) r85.0<1>:f r[a0.15,320]<1;1,0>:f acc5.0<1;1,0>:f
        mul (8|M0) r86.0<1>:f r[a0.15,-160]<1;1,0>:f acc6.0<1;1,0>:f
        mul (8|M0) r87.0<1>:f r[a0.15,352]<1;1,0>:f acc7.0<1;1,0>:f
        sync.nop null {F@1}
        mov (8|M0) r88.0<1>:ud r80.0<2;2,0>:ud
        mov (8|M0) r89.0<1>:ud r81.0<2;2,0>:ud
        mov (8|M0) r90.0<1>:ud r82.0<2;2,0>:ud
        mov (8|M0) r91.0<1>:ud r83.0<2;2,0>:ud
        mov (8|M0) r92.0<1>:ud r84.0<2;2,0>:ud
        mov (8|M0) r93.0<1>:ud r85.0<2;2,0>:ud
        mov (8|M0) r94.0<1>:ud r86.0<2;2,0>:ud
        mov (8|M0) r95.0<1>:ud r87.0<2;2,0>:ud
        mov (8|M0) r96.0<1>:ud r80.1<2;2,0>:ud
        mov (8|M0) r97.0<1>:ud r81.1<2;2,0>:ud
        mov (8|M0) r98.0<1>:ud r82.1<2;2,0>:ud
        mov (8|M0) r99.0<1>:ud r83.1<2;2,0>:ud
        mov (8|M0) r100.0<1>:ud r84.1<2;2,0>:ud
        mov (8|M0) r101.0<1>:ud r85.1<2;2,0>:ud
        mov (8|M0) r102.0<1>:ud r86.1<2;2,0>:ud
        mov (8|M0) r103.0<1>:ud r87.1<2;2,0>:ud
        sync.nop null {I@1}
        mul (8|M0) acc0.0<1>:f r96.0<1;1,0>:f r44.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r97.0<1;1,0>:f r45.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r98.0<1;1,0>:f r48.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r99.0<1;1,0>:f r49.0<1;1,0>:f
        mul (8|M0) acc4.0<1>:f r100.0<1;1,0>:f r52.0<1;1,0>:f
        mul (8|M0) acc5.0<1>:f r101.0<1;1,0>:f r53.0<1;1,0>:f
        mul (8|M0) acc6.0<1>:f r102.0<1;1,0>:f r56.0<1;1,0>:f
        mul (8|M0) acc7.0<1>:f r103.0<1;1,0>:f r57.0<1;1,0>:f
        mad (8|M0) r104.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r46.0<1>:f
        mad (8|M0) r105.0<1>:f acc1.0<1;0>:f r89.0<1;0>:f r47.0<1>:f
        mad (8|M0) r106.0<1>:f acc2.0<1;0>:f r90.0<1;0>:f r50.0<1>:f
        mad (8|M0) r107.0<1>:f acc3.0<1;0>:f r91.0<1;0>:f r51.0<1>:f
        mad (8|M0) r108.0<1>:f acc4.0<1;0>:f r92.0<1;0>:f r54.0<1>:f
        mad (8|M0) r109.0<1>:f acc5.0<1;0>:f r93.0<1;0>:f r55.0<1>:f
        mad (8|M0) r110.0<1>:f acc6.0<1;0>:f r94.0<1;0>:f r58.0<1>:f
        mad (8|M0) r111.0<1>:f acc7.0<1;0>:f r95.0<1;0>:f r59.0<1>:f
        sync.nop null {F@1}
        mov (8|M0) r20.0<1>:hf r104.0<1;1,0>:f
        mov (8|M0) r21.0<1>:hf r106.0<1;1,0>:f
        mov (8|M0) r22.0<1>:hf r108.0<1;1,0>:f
        mov (8|M0) r23.0<1>:hf r110.0<1;1,0>:f
        mov (8|M0) r76.0<1>:hf r105.0<1;1,0>:f
        mov (8|M0) r77.0<1>:hf r107.0<1;1,0>:f
        mov (8|M0) r78.0<1>:hf r109.0<1;1,0>:f
        mov (8|M0) r79.0<1>:hf r111.0<1;1,0>:f
        sync.nop null {F@1}
        mov (8|M0) r20.8<1>:uw r76.0<1;1,0>:uw
        mov (8|M0) r21.8<1>:uw r77.0<1;1,0>:uw
        mov (8|M0) r22.8<1>:uw r78.0<1;1,0>:uw
        mov (8|M0) r23.8<1>:uw r79.0<1;1,0>:uw
        sync.nop null {$3.dst}
        sync.nop null {I@1}
// tokens 12-15
        mul (8|M0) acc0.0<1>:f r122.0<1;1,0>:f r121.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r123.0<1;1,0>:f r121.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r122.0<1;1,0>:f r121.5<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r121.5<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r122.0<1;1,0>:f r121.6<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r123.0<1;1,0>:f r121.6<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r122.0<1;1,0>:f r121.7<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r123.0<1;1,0>:f r121.7<0;1,0>:f
        mul (8|M0) r80.0<1>:f r[a0.15,-128]<1;1,0>:f acc0.0<1;1,0>:f
        mul (8|M0) r81.0<1>:f r[a0.15,384]<1;1,0>:f acc1.0<1;1,0>:f
        mul (8|M0) r82.0<1>:f r[a0.15,-96]<1;1,0>:f acc2.0<1;1,0>:f
        mul (8|M0) r83.0<1>:f r[a0.15,416]<1;1,0>:f acc3.0<1;1,0>:f
        mul (8|M0) r84.0<1>:f r[a0.15,-64]<1;1,0>:f acc4.0<1;1,0>:f
        mul (8|M0) r85.0<1>:f r[a0.15,448]<1;1,0>:f acc5.0<1;1,0>:f
        mul (8|M0) r86.0<1>:f r[a0.15,-32]<1;1,0>:f acc6.0<1;1,0>:f
        mul (8|M0) r87.0<1>:f r[a0.15,480]<1;1,0>:f acc7.0<1;1,0>:f
        sync.nop null {F@1}
        mov (8|M0) r88.0<1>:ud r80.0<2;2,0>:ud
        mov (8|M0) r89.0<1>:ud r81.0<2;2,0>:ud
        mov (8|M0) r90.0<1>:ud r82.0<2;2,0>:ud
        mov (8|M0) r91.0<1>:ud r83.0<2;2,0>:ud
        mov (8|M0) r92.0<1>:ud r84.0<2;2,0>:ud
        mov (8|M0) r93.0<1>:ud r85.0<2;2,0>:ud
        mov (8|M0) r94.0<1>:ud r86.0<2;2,0>:ud
        mov (8|M0) r95.0<1>:ud r87.0<2;2,0>:ud
        mov (8|M0) r96.0<1>:ud r80.1<2;2,0>:ud
        mov (8|M0) r97.0<1>:ud r81.1<2;2,0>:ud
        mov (8|M0) r98.0<1>:ud r82.1<2;2,0>:ud
        mov (8|M0) r99.0<1>:ud r83.1<2;2,0>:ud
        mov (8|M0) r100.0<1>:ud r84.1<2;2,0>:ud
        mov (8|M0) r101.0<1>:ud r85.1<2;2,0>:ud
        mov (8|M0) r102.0<1>:ud r86.1<2;2,0>:ud
        mov (8|M0) r103.0<1>:ud r87.1<2;2,0>:ud
        sync.nop null {I@1}
        mul (8|M0) acc0.0<1>:f r96.0<1;1,0>:f r60.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r97.0<1;1,0>:f r61.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r98.0<1;1,0>:f r64.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r99.0<1;1,0>:f r65.0<1;1,0>:f
        mul (8|M0) acc4.0<1>:f r100.0<1;1,0>:f r68.0<1;1,0>:f
        mul (8|M0) acc5.0<1>:f r101.0<1;1,0>:f r69.0<1;1,0>:f
        mul (8|M0) acc6.0<1>:f r102.0<1;1,0>:f r72.0<1;1,0>:f
        mul (8|M0) acc7.0<1>:f r103.0<1;1,0>:f r73.0<1;1,0>:f
        mad (8|M0) r104.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r62.0<1>:f
        mad (8|M0) r105.0<1>:f acc1.0<1;0>:f r89.0<1;0>:f r63.0<1>:f
        mad (8|M0) r106.0<1>:f acc2.0<1;0>:f r90.0<1;0>:f r66.0<1>:f
        mad (8|M0) r107.0<1>:f acc3.0<1;0>:f r91.0<1;0>:f r67.0<1>:f
        mad (8|M0) r108.0<1>:f acc4.0<1;0>:f r92.0<1;0>:f r70.0<1>:f
        mad (8|M0) r109.0<1>:f acc5.0<1;0>:f r93.0<1;0>:f r71.0<1>:f
        mad (8|M0) r110.0<1>:f acc6.0<1;0>:f r94.0<1;0>:f r74.0<1>:f
        mad (8|M0) r111.0<1>:f acc7.0<1;0>:f r95.0<1;0>:f r75.0<1>:f
        sync.nop null {F@1}
        mov (8|M0) r24.0<1>:hf r104.0<1;1,0>:f
        mov (8|M0) r25.0<1>:hf r106.0<1;1,0>:f
        mov (8|M0) r26.0<1>:hf r108.0<1;1,0>:f
        mov (8|M0) r27.0<1>:hf r110.0<1;1,0>:f
        mov (8|M0) r76.0<1>:hf r105.0<1;1,0>:f
        mov (8|M0) r77.0<1>:hf r107.0<1;1,0>:f
        mov (8|M0) r78.0<1>:hf r109.0<1;1,0>:f
        mov (8|M0) r79.0<1>:hf r111.0<1;1,0>:f
        sync.nop null {F@1}
        mov (8|M0) r24.8<1>:uw r76.0<1;1,0>:uw
        mov (8|M0) r25.8<1>:uw r77.0<1;1,0>:uw
        mov (8|M0) r26.8<1>:uw r78.0<1;1,0>:uw
        mov (8|M0) r27.8<1>:uw r79.0<1;1,0>:uw
        sync.nop null {A@1}
(W&f1.0) jmpi LTurnKeys
        send.ugm (8|M0) null r6 r12:8 a0.2 0x22004504 {ExBSO,A@1,$11}
        send.ugm (8|M0) null r7 r20:8 a0.2 0x22004504 {ExBSO,A@1,$12}
(W)     jmpi LTurnNext
LTurnKeys:
// tokens 4-7 and 8-11 change places
        mov (8|M0) r76.0<1>:ud r16.0<1;1,0>:ud
        mov (8|M0) r77.0<1>:ud r17.0<1;1,0>:ud
        mov (8|M0) r78.0<1>:ud r18.0<1;1,0>:ud
        mov (8|M0) r79.0<1>:ud r19.0<1;1,0>:ud
        mov (8|M0) r16.0<1>:ud r20.0<1;1,0>:ud
        mov (8|M0) r17.0<1>:ud r21.0<1;1,0>:ud
        mov (8|M0) r18.0<1>:ud r22.0<1;1,0>:ud
        mov (8|M0) r19.0<1>:ud r23.0<1;1,0>:ud
        sync.nop null {I@1}
        mov (8|M0) r20.0<1>:ud r76.0<1;1,0>:ud
        mov (8|M0) r21.0<1>:ud r77.0<1;1,0>:ud
        mov (8|M0) r22.0<1>:ud r78.0<1;1,0>:ud
        mov (8|M0) r23.0<1>:ud r79.0<1;1,0>:ud
        sync.nop null {I@1}
(W)     send.ugm (1|M0) null r6 r12:8 a0.3 0x2200F504 {ExBSO,A@1,$11}
(W)     send.ugm (1|M0) null r7 r20:8 a0.3 0x2200F504 {ExBSO,A@1,$12}
LTurnNext:
        sync.allrd null
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 256:uw {A@1}
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 256:uw
(W)     add (1|M0) a0.14<1>:uw a0.14<0;1,0>:uw 64:uw
(W)     add (1|M0) a0.15<1>:uw a0.15<0;1,0>:uw 1024:uw
(W)     cmp (1|M0) (ge)f0.0 null<1>:uw a0.15<0;1,0>:uw 8192:uw {A@1}
(W&f0.0) jmpi LEnd
(W)     add (1|M0) r1.0<1>:ud r1.0<0;1,0>:ud 2048:uw {A@1}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 2048:uw
(W)     send.ugm (1|M0) r12 r1 null:0 a0.4 0x2300F700 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r28 r2 null:0 a0.4 0x2300F700 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) r44 r3 null:0 a0.4 0x2300F700 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) r60 r4 null:0 a0.4 0x2300F700 {ExBSO,A@1,$3}
(W)     jmpi LTurn

// Values: 8 channels a round, lane = channel, a register two tokens. r6: head and tile, channel tile (its half), channel.
LValues:
(W)     mov (8|M0) r8.0<1>:uw 0x32103210:uv {A@1}
(W)     mov (8|M0) r8.8<1>:uw 0x11110000:uv {A@1}
(W)     shl (8|M0) r7.0<1>:ud r8.0<1;1,0>:uw 5:w {A@1}
(W)     shl (8|M0) r6.0<1>:ud r8.8<1;1,0>:uw 12:w {A@1}
(W)     shl (1|M0) r10.4<1>:ud r10.2<0;1,0>:ud 13:w {A@1}
(W)     add (1|M0) r10.4<1>:ud r10.4<0;1,0>:ud r10.3<0;1,0>:ud {A@1}
(W)     add (1|M0) r10.4<1>:ud r10.4<0;1,0>:ud 2048:uw {A@1}
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r7.0<1;1,0>:ud {A@1}
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r10.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.15<1>:uw 4096:uw {A@1}
LValueTile:
        mov (8|M0) r12.0<2>:hf r[a0.15,0]<1;1,0>:f {A@1}
        mov (8|M0) r13.0<2>:hf r[a0.15,64]<1;1,0>:f
        mov (8|M0) r14.0<2>:hf r[a0.15,128]<1;1,0>:f
        mov (8|M0) r15.0<2>:hf r[a0.15,192]<1;1,0>:f
        mov (8|M0) r16.0<2>:hf r[a0.15,256]<1;1,0>:f
        mov (8|M0) r17.0<2>:hf r[a0.15,320]<1;1,0>:f
        mov (8|M0) r18.0<2>:hf r[a0.15,384]<1;1,0>:f
        mov (8|M0) r19.0<2>:hf r[a0.15,448]<1;1,0>:f
        mov (8|M0) r20.0<2>:hf r[a0.15,32]<1;1,0>:f
        mov (8|M0) r21.0<2>:hf r[a0.15,96]<1;1,0>:f
        mov (8|M0) r22.0<2>:hf r[a0.15,160]<1;1,0>:f
        mov (8|M0) r23.0<2>:hf r[a0.15,224]<1;1,0>:f
        mov (8|M0) r24.0<2>:hf r[a0.15,288]<1;1,0>:f
        mov (8|M0) r25.0<2>:hf r[a0.15,352]<1;1,0>:f
        mov (8|M0) r26.0<2>:hf r[a0.15,416]<1;1,0>:f
        mov (8|M0) r27.0<2>:hf r[a0.15,480]<1;1,0>:f
        sync.nop null {F@1}
        mov (8|M0) r12.1<2>:uw r20.0<2;1,0>:uw
        mov (8|M0) r13.1<2>:uw r21.0<2;1,0>:uw
        mov (8|M0) r14.1<2>:uw r22.0<2;1,0>:uw
        mov (8|M0) r15.1<2>:uw r23.0<2;1,0>:uw
        mov (8|M0) r16.1<2>:uw r24.0<2;1,0>:uw
        mov (8|M0) r17.1<2>:uw r25.0<2;1,0>:uw
        mov (8|M0) r18.1<2>:uw r26.0<2;1,0>:uw
        mov (8|M0) r19.1<2>:uw r27.0<2;1,0>:uw
        sync.nop null {I@1}
        send.ugm (8|M0) null r6 r12:8 a0.3 0x22004504 {ExBSO,A@1,$11}
        sync.nop null {$11.src}
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 128:uw {A@1}
(W)     add (1|M0) a0.15<1>:uw a0.15<0;1,0>:uw 512:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.15<0;1,0>:uw 8192:uw {A@1}
(W&f0.0) jmpi LValueTile
// Threads with nothing to exchange.
LMeet:
        sync.allrd null
(W)     mov (8|M0) r8.0<1>:ud 0x0:ud {A@1}
(W)     mov (2|M0) r8.10<1>:ub r0.11<0;1,0>:ub {A@1}
(W)     send.gtwy (1|M0) null r8 null:0 0x0 0x02000004 {A@1,$7}
(W)     sync.bar null
LEnd:
        sync.allrd null
(W)     mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud {A@1}
(W)     send.gtwy (1|M0) null r240 null:0 0x0 0x02000010 {EOT,A@1}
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
