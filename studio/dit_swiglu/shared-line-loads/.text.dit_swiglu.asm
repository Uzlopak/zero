// The MLP's gate and up projections, SiLU(gate) * up, and the result packed as INT16 for the down projection.
// Weights Q4_K, activations INT16 (signed high bytes, unsigned low bytes). Args: words, weights, out, m, k, n = 2 * channels.
// A thread: 32 gate rows, the 32 up rows of the same channels, 16 tokens. 64 threads a group: thread & 15 picks the channels
// (32 each), thread >> 4 the tokens (16 each). Grid (8, channels / 512, ceil(m / 512)): group (x, y, z) has tokens from
// (x + 8z) * 64, so eight groups side by side share their rows and the next eight reuse the tokens from the L2 cache.
// Threads 2n and 2n + 1 share the activations: the even one loads tokens 0-3 and 8-11, the odd one 4-7 and 12-15 (dpasw).
// Jumps depend on the tokens, the pair's rows (channels are a multiple of 64) and the step only.
//
// words and out, per 16 tokens and 32 channels, 1152 bytes: 16 scales, 16 sums (floats), then for tokens 0-3, 8-11, 4-7,
// 12-15 in the order [high 0-3][low 0-3][high 8-11][low 8-11][high 4-7][low 4-7][high 12-15][low 12-15], 32 bytes a token.
// weights, per 64 rows (32 gate, 32 up) and 32 columns, 1536 bytes: per 8 rows 4 registers of nibbles (register q, dword l:
// row l, low nibbles = columns 8q..8q+3, high ones 8q+4..8q+7), then per 8 rows step[8] and -minimum[8] as floats.
//
// Row tile c = 0..7 (0-3 gate, 4-7 up), token tile t = 0, 1:
// r12..19 r20..27 high and low products of t = 0, r28..35 r36..43 of t = 1; r44..51 weights of even c, r52..59 of odd c;
// r60 + 4c nibbles; r92 + 2c step, r93 + 2c -minimum; r108 r109 scales, r110 r111 sums; r112..127 activations;
// r128 + 16c + token: the sums, lane = row. r1..r6 addresses of the next step, r9.5 steps left, r10.2 output.
// $0 activations, $1 scales, $2 $3 nibbles, $4 $5 steps, $6 $7 products of t = 0, $8 $9 of t = 1.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {$0.dst}
(W)     mov (1|M0) a0.0<1>:ud r2.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.1<1>:ud r2.3<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.2<1>:ud r2.4<0;1,0>:ud {A@1}
// r9.3 token tile of 16, r9.4 32 channels, r9.5 steps, r9.6 channels / 32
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
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r9.7<0;1,0>:ud r1.6<0;1,0>:ud {A@1}
(W&f0.0) jmpi LEnd
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r9.4<0;1,0>:ud r9.6<0;1,0>:ud {A@1}
(W&f0.0) jmpi LEnd
(W)     mul (1|M0) r10.0<1>:ud r9.3<0;1,0>:ud r9.10<0;1,0>:uw {A@1}
(W)     mul (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 1152:uw {A@1}
(W)     mul (1|M0) r10.1<1>:ud r9.4<0;1,0>:ud r9.10<0;1,0>:uw {A@1}
(W)     mul (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud 1536:uw {A@1}
(W)     mul (1|M0) r10.2<1>:ud r9.3<0;1,0>:ud r9.12<0;1,0>:uw {A@1}
(W)     add (1|M0) r10.2<1>:ud r10.2<0;1,0>:ud r9.4<0;1,0>:ud {A@1}
(W)     mul (1|M0) r10.2<1>:ud r10.2<0;1,0>:ud 1152:uw {A@1}
(W)     add (1|M0) r10.2<1>:ud r10.2<0;1,0>:ud r2.1<0;1,0>:ud {A@1}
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
(W)     mov (1|M0) a0.8<1>:uw 4096:uw {A@1}
LZero:
(W)     mov (16|M0) r[a0.8]<1>:ud 0x0:ud {A@1}
(W)     mov (16|M0) r[a0.8,64]<1>:ud 0x0:ud
(W)     mov (16|M0) r[a0.8,128]<1>:ud 0x0:ud
(W)     mov (16|M0) r[a0.8,192]<1>:ud 0x0:ud
(W)     add (1|M0) a0.8<1>:uw a0.8<0;1,0>:uw 256:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.8<0;1,0>:uw 8192:uw {A@1}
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

// v = gate / (1 + exp(-gate)) * up, token by token, into r44..107; the largest |v| into r108, r109.
        sync.allwr null
        sync.allrd null
(W)     mov (1|M0) a0.8<1>:uw 4096:uw {A@1}
(W)     mov (1|M0) a0.9<1>:uw 4608:uw
(W)     mov (1|M0) a0.10<1>:uw 5120:uw
(W)     mov (1|M0) a0.11<1>:uw 5632:uw
(W)     mov (1|M0) a0.12<1>:uw 6144:uw
(W)     mov (1|M0) a0.13<1>:uw 6656:uw
(W)     mov (1|M0) a0.14<1>:uw 7168:uw
(W)     mov (1|M0) a0.15<1>:uw 7680:uw
(W)     mov (1|M0) a0.6<1>:uw 1408:uw
(W)     mov (1|M0) a0.7<1>:uw 3456:uw
(W)     mov (1|M0) r9.5<1>:ud 16:uw
LSilu:
        mov (8|M0) r20.0<1>:ud r[a0.8]<1;1,0>:ud {A@1}
        mov (8|M0) r21.0<1>:ud r[a0.9]<1;1,0>:ud
        mov (8|M0) r22.0<1>:ud r[a0.10]<1;1,0>:ud
        mov (8|M0) r23.0<1>:ud r[a0.11]<1;1,0>:ud
        mov (8|M0) r24.0<1>:ud r[a0.12]<1;1,0>:ud
        mov (8|M0) r25.0<1>:ud r[a0.13]<1;1,0>:ud
        mov (8|M0) r26.0<1>:ud r[a0.14]<1;1,0>:ud
        mov (8|M0) r27.0<1>:ud r[a0.15]<1;1,0>:ud
        mul (8|M0) r28.0<1>:f r20.0<1;1,0>:f 0xBFB8AA3B:f {I@1}
        mul (8|M0) r29.0<1>:f r21.0<1;1,0>:f 0xBFB8AA3B:f
        mul (8|M0) r30.0<1>:f r22.0<1;1,0>:f 0xBFB8AA3B:f
        mul (8|M0) r31.0<1>:f r23.0<1;1,0>:f 0xBFB8AA3B:f
        sync.nop null {F@1}
        math.exp (8|M0) r32.0<1>:f r28.0<1;1,0>:f {$0}
        math.exp (8|M0) r33.0<1>:f r29.0<1;1,0>:f {$1}
        math.exp (8|M0) r34.0<1>:f r30.0<1;1,0>:f {$2}
        math.exp (8|M0) r35.0<1>:f r31.0<1;1,0>:f {$3}
        add (8|M0) r32.0<1>:f r32.0<1;1,0>:f 1.0:f {$0.dst}
        add (8|M0) r33.0<1>:f r33.0<1;1,0>:f 1.0:f {$1.dst}
        add (8|M0) r34.0<1>:f r34.0<1;1,0>:f 1.0:f {$2.dst}
        add (8|M0) r35.0<1>:f r35.0<1;1,0>:f 1.0:f {$3.dst}
        sync.nop null {F@1}
        math.inv (8|M0) r28.0<1>:f r32.0<1;1,0>:f {$4}
        math.inv (8|M0) r29.0<1>:f r33.0<1;1,0>:f {$5}
        math.inv (8|M0) r30.0<1>:f r34.0<1;1,0>:f {$6}
        math.inv (8|M0) r31.0<1>:f r35.0<1;1,0>:f {$7}
        mul (8|M0) acc0.0<1>:f r20.0<1;1,0>:f r28.0<1;1,0>:f {$4.dst}
        mul (8|M0) acc1.0<1>:f r21.0<1;1,0>:f r29.0<1;1,0>:f {$5.dst}
        mul (8|M0) acc2.0<1>:f r22.0<1;1,0>:f r30.0<1;1,0>:f {$6.dst}
        mul (8|M0) acc3.0<1>:f r23.0<1;1,0>:f r31.0<1;1,0>:f {$7.dst}
        mul (8|M0) r20.0<1>:f acc0.0<1;1,0>:f r24.0<1;1,0>:f
        mul (8|M0) r21.0<1>:f acc1.0<1;1,0>:f r25.0<1;1,0>:f
        mul (8|M0) r22.0<1>:f acc2.0<1;1,0>:f r26.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f acc3.0<1;1,0>:f r27.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 r36.0<1>:f (abs)r20.0<1;1,0>:f (abs)r21.0<1;1,0>:f {F@3}
        sel (8|M0) (ge)f0.0 r37.0<1>:f (abs)r22.0<1;1,0>:f (abs)r23.0<1;1,0>:f {F@2}
        sel (8|M0) (ge)f0.0 r36.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f {F@1}
        mov (8|M0) r[a0.6]<1>:ud r20.0<1;1,0>:ud {F@1}
        mov (8|M0) r[a0.6,32]<1>:ud r21.0<1;1,0>:ud
        mov (8|M0) r[a0.6,64]<1>:ud r22.0<1;1,0>:ud
        mov (8|M0) r[a0.6,96]<1>:ud r23.0<1;1,0>:ud
(W)     mov (4|M0) r37.0<1>:ud r36.4<1;1,0>:ud
(W)     sel (4|M0) (ge)f0.0 r36.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f {I@1}
(W)     mov (2|M0) r37.0<1>:ud r36.2<1;1,0>:ud {F@1}
(W)     sel (2|M0) (ge)f0.0 r36.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f {I@1}
(W)     mov (1|M0) r37.0<1>:ud r36.1<0;1,0>:ud {F@1}
(W)     sel (1|M0) (ge)f0.0 r36.0<1>:f r36.0<0;1,0>:f r37.0<0;1,0>:f {I@1}
(W)     mov (1|M0) r[a0.7]<1>:ud r36.0<0;1,0>:ud {F@1}
(W)     add (1|M0) a0.8<1>:uw a0.8<0;1,0>:uw 32:uw {A@1}
(W)     add (1|M0) a0.9<1>:uw a0.9<0;1,0>:uw 32:uw
(W)     add (1|M0) a0.10<1>:uw a0.10<0;1,0>:uw 32:uw
(W)     add (1|M0) a0.11<1>:uw a0.11<0;1,0>:uw 32:uw
(W)     add (1|M0) a0.12<1>:uw a0.12<0;1,0>:uw 32:uw
(W)     add (1|M0) a0.13<1>:uw a0.13<0;1,0>:uw 32:uw
(W)     add (1|M0) a0.14<1>:uw a0.14<0;1,0>:uw 32:uw
(W)     add (1|M0) a0.15<1>:uw a0.15<0;1,0>:uw 32:uw
(W)     add (1|M0) a0.6<1>:uw a0.6<0;1,0>:uw 128:uw
(W)     add (1|M0) a0.7<1>:uw a0.7<0;1,0>:uw 4:uw
(W)     add (1|M0) r9.5<1>:d r9.5<0;1,0>:d -1:w
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r9.5<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi LSilu
// Lane = token. r110, r111: 32767 / peak as the reciprocal of a scaled peak, 1 for a peak of 32767, 0 for 0.
// r124, r125: the output scales, peak / 32767.
(W)     mov (1|M0) r15.0<1>:ud 0x4F800000:ud
        and (8|M0) r12.0<1>:ud r108.0<1;1,0>:ud 0x7F800000:ud {A@1}
        and (8|M0) r13.0<1>:ud r109.0<1;1,0>:ud 0x7F800000:ud
        cmp (8|M0) (eq)f0.0 null<1>:ud r12.0<1;1,0>:ud 0x0:ud {A@1}
        cmp (8|M0) (ge)f0.1 null<1>:ud r12.0<1;1,0>:ud 0x64000000:ud {A@1}
(f0.0)  sel (8|M0) r16.0<1>:f r15.0<0;1,0>:f 1.0:f {A@1}
(~f0.1) sel (8|M0) r16.0<1>:f r16.0<1;1,0>:f 0x2F800000:f {A@1}
        cmp (8|M0) (eq)f0.0 null<1>:ud r13.0<1;1,0>:ud 0x0:ud {A@1}
        cmp (8|M0) (ge)f0.1 null<1>:ud r13.0<1;1,0>:ud 0x64000000:ud {A@1}
(f0.0)  sel (8|M0) r17.0<1>:f r15.0<0;1,0>:f 1.0:f {A@1}
(~f0.1) sel (8|M0) r17.0<1>:f r17.0<1;1,0>:f 0x2F800000:f {A@1}
        mul (8|M0) r18.0<1>:f r108.0<1;1,0>:f r16.0<1;1,0>:f {A@1}
        mul (8|M0) r19.0<1>:f r109.0<1;1,0>:f r17.0<1;1,0>:f {A@1}
        sync.nop null {A@1}
        math.inv (8|M0) r18.0<1>:f r18.0<1;1,0>:f {$0}
        math.inv (8|M0) r19.0<1>:f r19.0<1;1,0>:f {$1}
        mul (8|M0) r18.0<1>:f r18.0<1;1,0>:f 32767.0:f {$0.dst}
        mul (8|M0) r19.0<1>:f r19.0<1;1,0>:f 32767.0:f {$1.dst}
        mul (8|M0) r18.0<1>:f r18.0<1;1,0>:f r16.0<1;1,0>:f {A@1}
        mul (8|M0) r19.0<1>:f r19.0<1;1,0>:f r17.0<1;1,0>:f {A@1}
        cmp (8|M0) (eq)f0.0 null<1>:f r108.0<1;1,0>:f 32767.0:f {A@1}
(~f0.0) sel (8|M0) r18.0<1>:f r18.0<1;1,0>:f 1.0:f {A@1}
        cmp (8|M0) (gt)f0.0 null<1>:f r108.0<1;1,0>:f 0.0:f {A@1}
(f0.0)  sel (8|M0) r110.0<1>:f r18.0<1;1,0>:f 0.0:f {A@1}
        cmp (8|M0) (eq)f0.0 null<1>:f r109.0<1;1,0>:f 32767.0:f {A@1}
(~f0.0) sel (8|M0) r19.0<1>:f r19.0<1;1,0>:f 1.0:f {A@1}
        cmp (8|M0) (gt)f0.0 null<1>:f r109.0<1;1,0>:f 0.0:f {A@1}
(f0.0)  sel (8|M0) r111.0<1>:f r19.0<1;1,0>:f 0.0:f {A@1}
        mul (8|M0) r124.0<1>:f r108.0<1;1,0>:f 0x38000100:f {A@1}
        mul (8|M0) r125.0<1>:f r109.0<1;1,0>:f 0x38000100:f {A@1}
// The integers: r126, r127 their sums as floats, r128..159 the bytes in the order of the output.
(W)     mov (1|M0) r9.5<1>:ud 0:uw {A@1}
(W)     mov (1|M0) a0.6<1>:uw 1408:uw {A@1}
(W)     mov (1|M0) a0.7<1>:uw 3520:uw {A@1}
(W)     mov (1|M0) a0.10<1>:uw 4032:uw {A@1}
LQuantize:
(W)     and (1|M0) r12.0<1>:ud r9.5<0;1,0>:ud 3:uw {A@1}
(W)     and (1|M0) r12.1<1>:ud r9.5<0;1,0>:ud 4:uw {A@1}
(W)     shl (1|M0) r12.1<1>:ud r12.1<0;1,0>:ud 2:w {A@1}
(W)     and (1|M0) r12.2<1>:ud r9.5<0;1,0>:ud 8:uw {A@1}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud r12.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud r12.2<0;1,0>:ud {A@1}
(W)     shl (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) a0.8<1>:uw r12.0<0;1,0>:uw 4096:uw {A@1}
(W)     add (1|M0) a0.9<1>:uw r12.0<0;1,0>:uw 4224:uw {A@1}
        mov (8|M0) r20.0<1>:ud r[a0.6]<1;1,0>:ud {A@1}
        mov (8|M0) r21.0<1>:ud r[a0.6,32]<1;1,0>:ud
        mov (8|M0) r22.0<1>:ud r[a0.6,64]<1;1,0>:ud
        mov (8|M0) r23.0<1>:ud r[a0.6,96]<1;1,0>:ud
(W)     mov (1|M0) r19.0<1>:ud r[a0.7]<0;1,0>:ud
        mul (8|M0) acc0.0<1>:f r20.0<1;1,0>:f r19.0<0;1,0>:f {I@1}
        mul (8|M0) acc1.0<1>:f r21.0<1;1,0>:f r19.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r22.0<1;1,0>:f r19.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r23.0<1;1,0>:f r19.0<0;1,0>:f
        rnde (8|M0) r20.0<1>:f acc0.0<1;1,0>:f
        rnde (8|M0) r21.0<1>:f acc1.0<1;1,0>:f
        rnde (8|M0) r22.0<1>:f acc2.0<1;1,0>:f
        rnde (8|M0) r23.0<1>:f acc3.0<1;1,0>:f
        mov (8|M0) r24.0<1>:d r20.0<1;1,0>:f {F@4}
        mov (8|M0) r25.0<1>:d r21.0<1;1,0>:f {F@3}
        mov (8|M0) r26.0<1>:d r22.0<1;1,0>:f {F@2}
        mov (8|M0) r27.0<1>:d r23.0<1;1,0>:f {F@1}
        sync.nop null {A@1}
        add (8|M0) r28.0<1>:d r24.0<1;1,0>:d r25.0<1;1,0>:d
        add (8|M0) r29.0<1>:d r26.0<1;1,0>:d r27.0<1;1,0>:d
        add (8|M0) r28.0<1>:d r28.0<1;1,0>:d r29.0<1;1,0>:d {A@1}
(W)     add (4|M0) r28.0<1>:d r28.0<1;1,0>:d r28.4<1;1,0>:d {A@1}
(W)     add (2|M0) r28.0<1>:d r28.0<1;1,0>:d r28.2<1;1,0>:d {A@1}
(W)     add (1|M0) r28.0<1>:d r28.0<0;1,0>:d r28.1<0;1,0>:d {A@1}
(W)     mov (1|M0) r29.0<1>:f r28.0<0;1,0>:d {A@1}
(W)     mov (1|M0) r[a0.10]<1>:ud r29.0<0;1,0>:ud {A@1}
(W)     mov (16|M0) r30.0<1>:ub r24.1<4;1,0>:ub {A@1}
(W)     mov (16|M0) r31.0<1>:ub r26.1<4;1,0>:ub
(W)     mov (16|M0) r32.0<1>:ub r24.0<4;1,0>:ub
(W)     mov (16|M0) r33.0<1>:ub r26.0<4;1,0>:ub
(W)     mov (4|M0) r30.4<1>:ud r31.0<1;1,0>:ud {A@1}
(W)     mov (4|M0) r32.4<1>:ud r33.0<1;1,0>:ud
        mov (8|M0) r[a0.8]<1>:ud r30.0<1;1,0>:ud {A@1}
        mov (8|M0) r[a0.9]<1>:ud r32.0<1;1,0>:ud
(W)     add (1|M0) a0.6<1>:uw a0.6<0;1,0>:uw 128:uw {A@1}
(W)     add (1|M0) a0.7<1>:uw a0.7<0;1,0>:uw 4:uw {A@1}
(W)     add (1|M0) a0.10<1>:uw a0.10<0;1,0>:uw 4:uw {A@1}
(W)     add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:d r9.5<0;1,0>:d 16:w {A@1}
(W&f0.0) jmpi LQuantize
(W)     mov (1|M0) r1.0<1>:ud r10.2<0;1,0>:ud {A@1}
(W)     add (1|M0) r2.0<1>:ud r10.2<0;1,0>:ud 128:uw {A@1}
(W)     add (1|M0) r3.0<1>:ud r10.2<0;1,0>:ud 640:uw {A@1}
(W)     send.ugm (1|M0) null r1 r124:4 a0.2 0x2200E504 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) null r2 r128:16 a0.2 0x2200F704 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) null r3 r144:16 a0.2 0x2200F704 {ExBSO,A@1,$2}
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
