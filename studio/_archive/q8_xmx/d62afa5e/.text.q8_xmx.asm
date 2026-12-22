// q8_xmx: int8 matmul on the matrix engine, y[token][row] = sum over 32-byte blocks of int8_dot * (token scale * weight scale),
// accumulated in float with fma (the Vulkan kernel's arithmetic, so results are bit-identical).
// Hand-written, software pipelined: every block's dpas are issued first, the next block's operands are requested right after,
// and the float epilogue of the current block runs while those loads are in flight.
//
// One thread (SIMD8, lane = output column) owns 16 weight rows (column tiles c0, c1) and 16 tokens (token tiles t0, t1):
// tile j = c * 2 + t. Activations come packed in tile order: scales [block][token] as float, then per 8-token tile and block
// 8 words x 8 tokens (word w of token i at w * 8 + i), so one lane loads its 32 bytes of the tile's token column.
// step = {position, tokens, epsilon, rope_base}; grid (token tiles of 16, n / 128), 64 work-items (8 threads) per group.
//
// Register map
//   r0   thread header (copied to r1 for the end of thread)      r1   header copy
//   r2.2 m   r2.3 k   r2.4 n   r2.5 words surface   r2.6 weights surface   r2.7 scales surface   r3.0 y surface   r3.1 step surface
//   r2.0 token-scale stride in bytes (m * 4)   r2.1 first block of the current trip   r3.2 scratch   r3.4 first row of this thread
//   r3.5 blocks (k / 32)   r3.6 first token of this thread   r3.7 live tokens = min(m, step[1])
//   r4..r35   dpas results D, tile j at r4 + 8 j (row i of the 8 tokens in register i, lane = column)
//   r36..r67  float sums, tile j at r36 + 8 j
//   r68..r83  activation tiles t0, t1 (8 registers each)    r84..r99 weight tiles c0, c1
//   r100..r103 token scales of the current and the next block (r100 + 2 parity + t)   r104..r107 raw weight scale pairs c0, c1 (2 registers each)
//   r108,r109 activation addresses t0,t1   r110,r111 weight addresses c0,c1   r112,r113 scale addresses c0,c1   r114,r115 token scale addresses t0,t1
//   r116,r117 weight scales of the block as floats c0,c1   r118 half scratch   r119..r126 per-row products scale * weight   r255 end-of-thread payload
// a0.0 words surface, a0.1 weights surface, a0.2 scales surface, a0.3 y surface.
// Scoreboard tokens: $0..$3 activation and weight tile loads, $4..$7 token scales (parity 0: $4 $5, parity 1: $6 $7),
// $8,$9 weight scale loads, $10..$13 dpas of tile j, $14 result store.
L0:
// Fetch the cross-thread constants (arguments) into r2..r3.
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x022843FD           {A@1,$0}
(W)     mov (8|M0)               r1.0<1>:ud    r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// Thread position: first token = group x * 16, first row = group y * 128 + thread * 16.
(W)     shl (1|M0)               r3.2<1>:d     r1.8<0;1,0>:ub    4:w     {I@4}
(W)     shl (1|M0)               r3.3<1>:d     r1.6<0;1,0>:d     7:w
(W)     shl (1|M0)               r3.6<1>:d     r1.1<0;1,0>:d     4:w
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d
(W)     mov (1|M0)               r116.0<1>:ud  4:w
(W)     add (1|M0)               r3.4<1>:d     r3.3<0;1,0>:d     r3.2<0;1,0>:d       {I@3}
// live = min(m, step[1]) (step word 1 = byte 4); a thread without work ends at once.
(W)     send.ugm (1|M0)          r117     r116    null:0  a0.0        0x22108500           {ExBSO,A@2,$1}
(W)     sel (1|M0)    (lt)f0.0   r3.7<1>:ud    r2.2<0;1,0>:ud    r117.0<0;1,0>:ud    {$1.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.6<0;1,0>:ud    r3.7<0;1,0>:ud      {I@1}
(W&f1.0) cmp (8|M0)   (lt)f1.0   null<1>:ud    r3.4<0;1,0>:ud    r2.4<0;1,0>:ud
(W&~f1.0) jmpi                   Lend
// Surfaces for the loads and the stores.
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d
(W)     mov (1|M0)               a0.1<1>:ud    r2.6<0;1,0>:d
(W)     mov (1|M0)               a0.2<1>:ud    r2.7<0;1,0>:d
(W)     mov (1|M0)               a0.3<1>:ud    r3.0<0;1,0>:d
// Scalars: blocks = k / 32, token-scale stride m * 4 bytes, m * blocks * 4 (byte offset of the activation tiles), token * k and 8 * k bytes.
(W)     shr (1|M0)               r3.5<1>:ud    r2.3<0;1,0>:ud    5:w
(W)     shl (1|M0)               r2.0<1>:d     r2.2<0;1,0>:d     2:w
(W)     mul (8|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r3.10<0;1,0>:uw     {I@2}
        mach (8|M0)              r68.0<1>:d    r2.2<0;1,0>:d     r3.5<0;1,0>:d
(W)     shl (1|M0)               r68.0<1>:d    r68.0<0;1,0>:d    2:w                 {I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r2.6<0;1,0>:uw     {I@1}
        mach (8|M0)              r74.0<1>:d    r3.6<0;1,0>:d     r2.3<0;1,0>:d
(W)     shl (1|M0)               r68.2<1>:d    r2.3<0;1,0>:d     3:w
// Lane ids 0..7 and the two rows of this lane, clamped to n - 1.
        mov (8|M0)               r70.0<1>:w    0x76543210:v
(W)     add (1|M0)               r72.0<1>:d    r2.4<0;1,0>:d     -1:w
        mov (8|M0)               r69.0<1>:d    r70.0<1;1,0>:w                       {I@2}
        add (8|M0)               r71.0<1>:d    r69.0<1;1,0>:d    r3.4<0;1,0>:d       {I@1}
        add (8|M0)               r73.0<1>:d    r71.0<1;1,0>:d    8:w                 {I@1}
        sel (8|M0)    (lt)f0.0   r71.0<1>:ud   r71.0<1;1,0>:ud   r72.0<0;1,0>:ud     {I@1}
        sel (8|M0)    (lt)f0.0   r73.0<1>:ud   r73.0<1;1,0>:ud   r72.0<0;1,0>:ud     {I@2}
// Weight addresses row * k (bytes), scale addresses row * k / 16 (row * blocks halves).
(W)     mul (8|M0)               acc0.0<1>:d   r71.0<1;1,0>:d   r2.6<0;1,0>:uw      {I@2}
        mach (8|M0)              r110.0<1>:d   r71.0<1;1,0>:d   r2.3<0;1,0>:d
(W)     mul (8|M0)               acc0.0<1>:d   r73.0<1;1,0>:d   r2.6<0;1,0>:uw     {I@1}
        mach (8|M0)              r111.0<1>:d   r73.0<1;1,0>:d   r2.3<0;1,0>:d
        shr (8|M0)               r112.0<1>:ud  r110.0<1;1,0>:ud 4:w                 {I@3}
        shr (8|M0)               r113.0<1>:ud  r111.0<1;1,0>:ud 4:w                 {I@2}
// First and second 8-row panels. Clamp the speculative second read for an eight-row tail.
(W)     shl (1|M0) r108.0<1>:d r74.0<0;1,0>:d 1:w {I@1}
(W)     add (1|M0) r109.0<1>:d r3.6<0;1,0>:d 8:w
(W)     add (1|M0) r108.0<1>:d r108.0<0;1,0>:d r68.0<0;1,0>:d {I@2}
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r109.0<0;1,0>:ud r2.2<0;1,0>:ud {I@2}
(W)     shl (1|M0) r109.0<1>:d r68.2<0;1,0>:d 1:w
(W&~f1.0) mov (1|M0) r109.0<1>:d 0:w {I@1}
(W)     add (1|M0) r109.0<1>:d r108.0<0;1,0>:d r109.0<0;1,0>:d {I@1}
(W)     add (1|M0) r144.0<1>:d r108.0<0;1,0>:d 256:w
(W)     add (1|M0) r145.0<1>:d r109.0<0;1,0>:d 256:w {I@2}
// Token scale addresses: (token + 8 t) * 4 (the block stride is added per block).
(W)     shl (1|M0)               r114.0<1>:d   r3.6<0;1,0>:d     2:w
(W)     add (1|M0)               r115.0<1>:d   r114.0<0;1,0>:d   32:w                {I@1}
(W)     mov (1|M0)               r2.1<1>:d     0:w
// Zero the float sums.
        mov (8|M0)               r36.0<1>:f    0.0:f
        mov (8|M0)               r37.0<1>:f    0.0:f
        mov (8|M0)               r38.0<1>:f    0.0:f
        mov (8|M0)               r39.0<1>:f    0.0:f
        mov (8|M0)               r40.0<1>:f    0.0:f
        mov (8|M0)               r41.0<1>:f    0.0:f
        mov (8|M0)               r42.0<1>:f    0.0:f
        mov (8|M0)               r43.0<1>:f    0.0:f
        mov (8|M0)               r44.0<1>:f    0.0:f
        mov (8|M0)               r45.0<1>:f    0.0:f
        mov (8|M0)               r46.0<1>:f    0.0:f
        mov (8|M0)               r47.0<1>:f    0.0:f
        mov (8|M0)               r48.0<1>:f    0.0:f
        mov (8|M0)               r49.0<1>:f    0.0:f
        mov (8|M0)               r50.0<1>:f    0.0:f
        mov (8|M0)               r51.0<1>:f    0.0:f
        mov (8|M0)               r52.0<1>:f    0.0:f
        mov (8|M0)               r53.0<1>:f    0.0:f
        mov (8|M0)               r54.0<1>:f    0.0:f
        mov (8|M0)               r55.0<1>:f    0.0:f
        mov (8|M0)               r56.0<1>:f    0.0:f
        mov (8|M0)               r57.0<1>:f    0.0:f
        mov (8|M0)               r58.0<1>:f    0.0:f
        mov (8|M0)               r59.0<1>:f    0.0:f
        mov (8|M0)               r60.0<1>:f    0.0:f
        mov (8|M0)               r61.0<1>:f    0.0:f
        mov (8|M0)               r62.0<1>:f    0.0:f
        mov (8|M0)               r63.0<1>:f    0.0:f
        mov (8|M0)               r64.0<1>:f    0.0:f
        mov (8|M0)               r65.0<1>:f    0.0:f
        mov (8|M0)               r66.0<1>:f    0.0:f
        mov (8|M0)               r67.0<1>:f    0.0:f
// Block 0: activation tiles, weight tiles, token scales and the weight scale pairs of the first four blocks.
        sync.nop                             null                             {Compacted,A@1}
(W) send.ugm (1|M0) r68 r108 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W) send.ugm (1|M0) r128 r144 null:0 a0.0 0x2280F500 {ExBSO,A@1,$14}
(W) send.ugm (1|M0) r76 r109 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
(W) send.ugm (1|M0) r136 r145 null:0 a0.0 0x2280F500 {ExBSO,A@1,$15}
        send.ugm (8|M0)          r84      r110    null:0  a0.1        0x22804500           {ExBSO,$2}      // weight tile c0
        send.ugm (8|M0)          r92      r111    null:0  a0.1        0x22804500           {ExBSO,$3}      // weight tile c1
(W)     send.ugm (1|M0)          r100     r114    null:0  a0.0        0x2210C500           {ExBSO,$4}      // token scales of tile t0
(W)     send.ugm (1|M0)          r101     r115    null:0  a0.0        0x2210C500           {ExBSO,$5}      // token scales of tile t1
        send.ugm (8|M0)          r104     r112    null:0  a0.2        0x22201500           {ExBSO,$8}      // weight scale pairs c0
        send.ugm (8|M0)          r106     r113    null:0  a0.2        0x22201500           {ExBSO,$9}      // weight scale pairs c1
Lloop:
// Is there a trip after this one? (flag for the address advance of the last block's prefetch)
(W)     add (1|M0)               r3.2<1>:d     r2.1<0;1,0>:d     4:w
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.2<0;1,0>:ud    r3.5<0;1,0>:ud      {I@1}
        sync.allwr
// ---- block 0 of the trip ----
        sync.nop                             null                             {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
// Four 8x8x32 int8 products, C[token][column] = sum over 32 bytes, exact in integers.
        sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r4:d         null:d            r84:b             r68.0:b          {$10}
        dpas.8x8 (8|M0)          r12:d         null:d            r84:b             r76.0:b          {$11}
        dpas.8x8 (8|M0)          r20:d         null:d            r92:b             r68.0:b          {$12}
        dpas.8x8 (8|M0)          r28:d         null:d            r92:b             r76.0:b          {$13}
        sync.nop null {$14.dst}
        sync.nop null {$15.dst}
        sync.allwr
        sync.nop null {I@1}
(W)     shl (16|M0) r4.0<1>:d r4.0<1;1,0>:d 8:w {$10.dst}
(W)     shl (16|M0) r6.0<1>:d r6.0<1;1,0>:d 8:w
(W)     shl (16|M0) r8.0<1>:d r8.0<1;1,0>:d 8:w
(W)     shl (16|M0) r10.0<1>:d r10.0<1;1,0>:d 8:w
(W)     shl (16|M0) r12.0<1>:d r12.0<1;1,0>:d 8:w {$11.dst}
(W)     shl (16|M0) r14.0<1>:d r14.0<1;1,0>:d 8:w
(W)     shl (16|M0) r16.0<1>:d r16.0<1;1,0>:d 8:w
(W)     shl (16|M0) r18.0<1>:d r18.0<1;1,0>:d 8:w
(W)     shl (16|M0) r20.0<1>:d r20.0<1;1,0>:d 8:w {$12.dst}
(W)     shl (16|M0) r22.0<1>:d r22.0<1;1,0>:d 8:w
(W)     shl (16|M0) r24.0<1>:d r24.0<1;1,0>:d 8:w
(W)     shl (16|M0) r26.0<1>:d r26.0<1;1,0>:d 8:w
(W)     shl (16|M0) r28.0<1>:d r28.0<1;1,0>:d 8:w {$13.dst}
(W)     shl (16|M0) r30.0<1>:d r30.0<1;1,0>:d 8:w
(W)     shl (16|M0) r32.0<1>:d r32.0<1;1,0>:d 8:w
(W)     shl (16|M0) r34.0<1>:d r34.0<1;1,0>:d 8:w
        sync.nop null {I@1}
        dpas.8x8 (8|M0) r4:d r4:d r84:b r128.0:ub {$10}
        dpas.8x8 (8|M0) r12:d r12:d r84:b r136.0:ub {$11}
        dpas.8x8 (8|M0) r20:d r20:d r92:b r128.0:ub {$12}
        dpas.8x8 (8|M0) r28:d r28:d r92:b r136.0:ub {$13}
        sync.allwr
// Prefetch the next block (the first block of the next trip after block 3) into the tile registers the dpas have just read.
        sync.allrd                           ($10,$11,$12,$13)
(W) add (1|M0) r108.0<1>:d r108.0<0;1,0>:d 512:w {$0.src}
(W) add (1|M0) r144.0<1>:d r144.0<0;1,0>:d 512:w {$14.src}
(W) send.ugm (1|M0) r68 r108 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W) send.ugm (1|M0) r128 r144 null:0 a0.0 0x2280F500 {ExBSO,A@1,$14}
(W) add (1|M0) r109.0<1>:d r109.0<0;1,0>:d 512:w {$1.src}
(W) add (1|M0) r145.0<1>:d r145.0<0;1,0>:d 512:w {$15.src}
(W) send.ugm (1|M0) r76 r109 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
(W) send.ugm (1|M0) r136 r145 null:0 a0.0 0x2280F500 {ExBSO,A@1,$15}
            add (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   32:w                {$2.src}
        send.ugm (8|M0)          r84      r110    null:0  a0.1        0x22804500           {ExBSO,A@1,$2}
            add (8|M0)               r111.0<1>:d   r111.0<1;1,0>:d   32:w                {$3.src}
        send.ugm (8|M0)          r92      r111    null:0  a0.1        0x22804500           {ExBSO,A@1,$3}
(W)         add (1|M0)               r114.0<1>:d   r114.0<0;1,0>:d   r2.0<0;1,0>:d       {$4.src}
(W)     send.ugm (1|M0)          r102     r114    null:0  a0.0        0x2210C500           {ExBSO,A@1,$6}
(W)         add (1|M0)               r115.0<1>:d   r115.0<0;1,0>:d   r2.0<0;1,0>:d       {$5.src}
(W)     send.ugm (1|M0)          r103     r115    null:0  a0.0        0x2210C500           {ExBSO,A@1,$7}
// Weight scales of this block: half (block & 1) of dword (block >> 1) of each lane's pair row, widened to float.
        sync.nop                             null                             {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r118.0<1>:uw  r104.0<2;1,0>:uw
        mov (8|M0)               r116.0<1>:f   r118.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r118.0<1>:uw  r106.0<2;1,0>:uw  {F@1}
        mov (8|M0)               r117.0<1>:f   r118.0<1;1,0>:hf                  {I@1}
// Epilogue: sum[row i] = fma(float(dot[i]), token scale[i] * weight scale, sum[row i]) for each tile.
        sync.nop                             null                             {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$5.dst}
// tile 0 (token tile 0, column tile 0): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r100.0<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r100.1<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r100.2<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r100.3<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r100.4<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r100.5<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r100.6<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r100.7<0;1,0>:f   r116.0<1;1,0>:f
        sync.nop null {$10.dst}
        mov (8|M0)               r164.0<1>:f r4.0<1;1,0>:d                   
        mov (8|M0)               r165.0<1>:f r5.0<1;1,0>:d                   
        mov (8|M0)               r166.0<1>:f r6.0<1;1,0>:d                   
        mov (8|M0)               r167.0<1>:f r7.0<1;1,0>:d                   
        mov (8|M0)               r168.0<1>:f r8.0<1;1,0>:d                   
        mov (8|M0)               r169.0<1>:f r9.0<1;1,0>:d                   
        mov (8|M0)               r170.0<1>:f r10.0<1;1,0>:d                   
        mov (8|M0)               r171.0<1>:f r11.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f    r119.0<1;0>:f    r164.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f    r120.0<1;0>:f    r165.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f    r121.0<1;0>:f    r166.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f    r122.0<1;0>:f    r167.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f    r123.0<1;0>:f    r168.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f    r124.0<1;0>:f    r169.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f    r125.0<1;0>:f    r170.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f    r126.0<1;0>:f    r171.0<1>:f
// tile 1 (token tile 1, column tile 0): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r101.0<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r101.1<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r101.2<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r101.3<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r101.4<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r101.5<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r101.6<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r101.7<0;1,0>:f   r116.0<1;1,0>:f
        sync.nop null {$11.dst}
        mov (8|M0)               r172.0<1>:f r12.0<1;1,0>:d                   
        mov (8|M0)               r173.0<1>:f r13.0<1;1,0>:d                   
        mov (8|M0)               r174.0<1>:f r14.0<1;1,0>:d                   
        mov (8|M0)               r175.0<1>:f r15.0<1;1,0>:d                   
        mov (8|M0)               r176.0<1>:f r16.0<1;1,0>:d                   
        mov (8|M0)               r177.0<1>:f r17.0<1;1,0>:d                   
        mov (8|M0)               r178.0<1>:f r18.0<1;1,0>:d                   
        mov (8|M0)               r179.0<1>:f r19.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f    r119.0<1;0>:f    r172.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f    r120.0<1;0>:f    r173.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f    r121.0<1;0>:f    r174.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f    r122.0<1;0>:f    r175.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f    r123.0<1;0>:f    r176.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f    r124.0<1;0>:f    r177.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f    r125.0<1;0>:f    r178.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f    r126.0<1;0>:f    r179.0<1>:f
// tile 2 (token tile 0, column tile 1): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r100.0<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r100.1<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r100.2<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r100.3<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r100.4<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r100.5<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r100.6<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r100.7<0;1,0>:f   r117.0<1;1,0>:f
        sync.nop null {$12.dst}
        mov (8|M0)               r180.0<1>:f r20.0<1;1,0>:d                   
        mov (8|M0)               r181.0<1>:f r21.0<1;1,0>:d                   
        mov (8|M0)               r182.0<1>:f r22.0<1;1,0>:d                   
        mov (8|M0)               r183.0<1>:f r23.0<1;1,0>:d                   
        mov (8|M0)               r184.0<1>:f r24.0<1;1,0>:d                   
        mov (8|M0)               r185.0<1>:f r25.0<1;1,0>:d                   
        mov (8|M0)               r186.0<1>:f r26.0<1;1,0>:d                   
        mov (8|M0)               r187.0<1>:f r27.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r52.0<1>:f    r52.0<1;0>:f    r119.0<1;0>:f    r180.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r53.0<1>:f    r53.0<1;0>:f    r120.0<1;0>:f    r181.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r54.0<1>:f    r54.0<1;0>:f    r121.0<1;0>:f    r182.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r55.0<1>:f    r55.0<1;0>:f    r122.0<1;0>:f    r183.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r56.0<1>:f    r56.0<1;0>:f    r123.0<1;0>:f    r184.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f    r124.0<1;0>:f    r185.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r58.0<1>:f    r58.0<1;0>:f    r125.0<1;0>:f    r186.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f    r126.0<1;0>:f    r187.0<1>:f
// tile 3 (token tile 1, column tile 1): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r101.0<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r101.1<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r101.2<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r101.3<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r101.4<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r101.5<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r101.6<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r101.7<0;1,0>:f   r117.0<1;1,0>:f
        sync.nop null {$13.dst}
        mov (8|M0)               r188.0<1>:f r28.0<1;1,0>:d                   
        mov (8|M0)               r189.0<1>:f r29.0<1;1,0>:d                   
        mov (8|M0)               r190.0<1>:f r30.0<1;1,0>:d                   
        mov (8|M0)               r191.0<1>:f r31.0<1;1,0>:d                   
        mov (8|M0)               r192.0<1>:f r32.0<1;1,0>:d                   
        mov (8|M0)               r193.0<1>:f r33.0<1;1,0>:d                   
        mov (8|M0)               r194.0<1>:f r34.0<1;1,0>:d                   
        mov (8|M0)               r195.0<1>:f r35.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r60.0<1>:f    r60.0<1;0>:f    r119.0<1;0>:f    r188.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f    r120.0<1;0>:f    r189.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r62.0<1>:f    r62.0<1;0>:f    r121.0<1;0>:f    r190.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f    r122.0<1;0>:f    r191.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r64.0<1>:f    r64.0<1;0>:f    r123.0<1;0>:f    r192.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f    r124.0<1;0>:f    r193.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f    r125.0<1;0>:f    r194.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f    r126.0<1;0>:f    r195.0<1>:f
        sync.allwr
// ---- block 1 of the trip ----
        sync.nop                             null                             {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
// Four 8x8x32 int8 products, C[token][column] = sum over 32 bytes, exact in integers.
        sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r4:d         null:d            r84:b             r68.0:b          {$10}
        dpas.8x8 (8|M0)          r12:d         null:d            r84:b             r76.0:b          {$11}
        dpas.8x8 (8|M0)          r20:d         null:d            r92:b             r68.0:b          {$12}
        dpas.8x8 (8|M0)          r28:d         null:d            r92:b             r76.0:b          {$13}
        sync.nop null {$14.dst}
        sync.nop null {$15.dst}
        sync.allwr
        sync.nop null {I@1}
(W)     shl (16|M0) r4.0<1>:d r4.0<1;1,0>:d 8:w {$10.dst}
(W)     shl (16|M0) r6.0<1>:d r6.0<1;1,0>:d 8:w
(W)     shl (16|M0) r8.0<1>:d r8.0<1;1,0>:d 8:w
(W)     shl (16|M0) r10.0<1>:d r10.0<1;1,0>:d 8:w
(W)     shl (16|M0) r12.0<1>:d r12.0<1;1,0>:d 8:w {$11.dst}
(W)     shl (16|M0) r14.0<1>:d r14.0<1;1,0>:d 8:w
(W)     shl (16|M0) r16.0<1>:d r16.0<1;1,0>:d 8:w
(W)     shl (16|M0) r18.0<1>:d r18.0<1;1,0>:d 8:w
(W)     shl (16|M0) r20.0<1>:d r20.0<1;1,0>:d 8:w {$12.dst}
(W)     shl (16|M0) r22.0<1>:d r22.0<1;1,0>:d 8:w
(W)     shl (16|M0) r24.0<1>:d r24.0<1;1,0>:d 8:w
(W)     shl (16|M0) r26.0<1>:d r26.0<1;1,0>:d 8:w
(W)     shl (16|M0) r28.0<1>:d r28.0<1;1,0>:d 8:w {$13.dst}
(W)     shl (16|M0) r30.0<1>:d r30.0<1;1,0>:d 8:w
(W)     shl (16|M0) r32.0<1>:d r32.0<1;1,0>:d 8:w
(W)     shl (16|M0) r34.0<1>:d r34.0<1;1,0>:d 8:w
        sync.nop null {I@1}
        dpas.8x8 (8|M0) r4:d r4:d r84:b r128.0:ub {$10}
        dpas.8x8 (8|M0) r12:d r12:d r84:b r136.0:ub {$11}
        dpas.8x8 (8|M0) r20:d r20:d r92:b r128.0:ub {$12}
        dpas.8x8 (8|M0) r28:d r28:d r92:b r136.0:ub {$13}
        sync.allwr
// Prefetch the next block (the first block of the next trip after block 3) into the tile registers the dpas have just read.
        sync.allrd                           ($10,$11,$12,$13)
(W) add (1|M0) r108.0<1>:d r108.0<0;1,0>:d 512:w {$0.src}
(W) add (1|M0) r144.0<1>:d r144.0<0;1,0>:d 512:w {$14.src}
(W) send.ugm (1|M0) r68 r108 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W) send.ugm (1|M0) r128 r144 null:0 a0.0 0x2280F500 {ExBSO,A@1,$14}
(W) add (1|M0) r109.0<1>:d r109.0<0;1,0>:d 512:w {$1.src}
(W) add (1|M0) r145.0<1>:d r145.0<0;1,0>:d 512:w {$15.src}
(W) send.ugm (1|M0) r76 r109 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
(W) send.ugm (1|M0) r136 r145 null:0 a0.0 0x2280F500 {ExBSO,A@1,$15}
            add (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   32:w                {$2.src}
        send.ugm (8|M0)          r84      r110    null:0  a0.1        0x22804500           {ExBSO,A@1,$2}
            add (8|M0)               r111.0<1>:d   r111.0<1;1,0>:d   32:w                {$3.src}
        send.ugm (8|M0)          r92      r111    null:0  a0.1        0x22804500           {ExBSO,A@1,$3}
(W)         add (1|M0)               r114.0<1>:d   r114.0<0;1,0>:d   r2.0<0;1,0>:d       {$6.src}
(W)     send.ugm (1|M0)          r100     r114    null:0  a0.0        0x2210C500           {ExBSO,A@1,$4}
(W)         add (1|M0)               r115.0<1>:d   r115.0<0;1,0>:d   r2.0<0;1,0>:d       {$7.src}
(W)     send.ugm (1|M0)          r101     r115    null:0  a0.0        0x2210C500           {ExBSO,A@1,$5}
// Weight scales of this block: half (block & 1) of dword (block >> 1) of each lane's pair row, widened to float.
        mov (8|M0)               r118.0<1>:uw  r104.1<2;1,0>:uw
        mov (8|M0)               r116.0<1>:f   r118.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r118.0<1>:uw  r106.1<2;1,0>:uw  {F@1}
        mov (8|M0)               r117.0<1>:f   r118.0<1;1,0>:hf                  {I@1}
// Epilogue: sum[row i] = fma(float(dot[i]), token scale[i] * weight scale, sum[row i]) for each tile.
        sync.nop                             null                             {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$7.dst}
// tile 0 (token tile 0, column tile 0): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r102.0<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r102.1<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r102.2<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r102.3<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r102.4<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r102.5<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r102.6<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r102.7<0;1,0>:f   r116.0<1;1,0>:f
        sync.nop null {$10.dst}
        mov (8|M0)               r164.0<1>:f r4.0<1;1,0>:d                   
        mov (8|M0)               r165.0<1>:f r5.0<1;1,0>:d                   
        mov (8|M0)               r166.0<1>:f r6.0<1;1,0>:d                   
        mov (8|M0)               r167.0<1>:f r7.0<1;1,0>:d                   
        mov (8|M0)               r168.0<1>:f r8.0<1;1,0>:d                   
        mov (8|M0)               r169.0<1>:f r9.0<1;1,0>:d                   
        mov (8|M0)               r170.0<1>:f r10.0<1;1,0>:d                   
        mov (8|M0)               r171.0<1>:f r11.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f    r119.0<1;0>:f    r164.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f    r120.0<1;0>:f    r165.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f    r121.0<1;0>:f    r166.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f    r122.0<1;0>:f    r167.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f    r123.0<1;0>:f    r168.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f    r124.0<1;0>:f    r169.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f    r125.0<1;0>:f    r170.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f    r126.0<1;0>:f    r171.0<1>:f
// tile 1 (token tile 1, column tile 0): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r103.0<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r103.1<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r103.2<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r103.3<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r103.4<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r103.5<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r103.6<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r103.7<0;1,0>:f   r116.0<1;1,0>:f
        sync.nop null {$11.dst}
        mov (8|M0)               r172.0<1>:f r12.0<1;1,0>:d                   
        mov (8|M0)               r173.0<1>:f r13.0<1;1,0>:d                   
        mov (8|M0)               r174.0<1>:f r14.0<1;1,0>:d                   
        mov (8|M0)               r175.0<1>:f r15.0<1;1,0>:d                   
        mov (8|M0)               r176.0<1>:f r16.0<1;1,0>:d                   
        mov (8|M0)               r177.0<1>:f r17.0<1;1,0>:d                   
        mov (8|M0)               r178.0<1>:f r18.0<1;1,0>:d                   
        mov (8|M0)               r179.0<1>:f r19.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f    r119.0<1;0>:f    r172.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f    r120.0<1;0>:f    r173.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f    r121.0<1;0>:f    r174.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f    r122.0<1;0>:f    r175.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f    r123.0<1;0>:f    r176.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f    r124.0<1;0>:f    r177.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f    r125.0<1;0>:f    r178.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f    r126.0<1;0>:f    r179.0<1>:f
// tile 2 (token tile 0, column tile 1): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r102.0<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r102.1<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r102.2<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r102.3<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r102.4<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r102.5<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r102.6<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r102.7<0;1,0>:f   r117.0<1;1,0>:f
        sync.nop null {$12.dst}
        mov (8|M0)               r180.0<1>:f r20.0<1;1,0>:d                   
        mov (8|M0)               r181.0<1>:f r21.0<1;1,0>:d                   
        mov (8|M0)               r182.0<1>:f r22.0<1;1,0>:d                   
        mov (8|M0)               r183.0<1>:f r23.0<1;1,0>:d                   
        mov (8|M0)               r184.0<1>:f r24.0<1;1,0>:d                   
        mov (8|M0)               r185.0<1>:f r25.0<1;1,0>:d                   
        mov (8|M0)               r186.0<1>:f r26.0<1;1,0>:d                   
        mov (8|M0)               r187.0<1>:f r27.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r52.0<1>:f    r52.0<1;0>:f    r119.0<1;0>:f    r180.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r53.0<1>:f    r53.0<1;0>:f    r120.0<1;0>:f    r181.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r54.0<1>:f    r54.0<1;0>:f    r121.0<1;0>:f    r182.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r55.0<1>:f    r55.0<1;0>:f    r122.0<1;0>:f    r183.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r56.0<1>:f    r56.0<1;0>:f    r123.0<1;0>:f    r184.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f    r124.0<1;0>:f    r185.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r58.0<1>:f    r58.0<1;0>:f    r125.0<1;0>:f    r186.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f    r126.0<1;0>:f    r187.0<1>:f
// tile 3 (token tile 1, column tile 1): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r103.0<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r103.1<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r103.2<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r103.3<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r103.4<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r103.5<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r103.6<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r103.7<0;1,0>:f   r117.0<1;1,0>:f
        sync.nop null {$13.dst}
        mov (8|M0)               r188.0<1>:f r28.0<1;1,0>:d                   
        mov (8|M0)               r189.0<1>:f r29.0<1;1,0>:d                   
        mov (8|M0)               r190.0<1>:f r30.0<1;1,0>:d                   
        mov (8|M0)               r191.0<1>:f r31.0<1;1,0>:d                   
        mov (8|M0)               r192.0<1>:f r32.0<1;1,0>:d                   
        mov (8|M0)               r193.0<1>:f r33.0<1;1,0>:d                   
        mov (8|M0)               r194.0<1>:f r34.0<1;1,0>:d                   
        mov (8|M0)               r195.0<1>:f r35.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r60.0<1>:f    r60.0<1;0>:f    r119.0<1;0>:f    r188.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f    r120.0<1;0>:f    r189.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r62.0<1>:f    r62.0<1;0>:f    r121.0<1;0>:f    r190.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f    r122.0<1;0>:f    r191.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r64.0<1>:f    r64.0<1;0>:f    r123.0<1;0>:f    r192.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f    r124.0<1;0>:f    r193.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f    r125.0<1;0>:f    r194.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f    r126.0<1;0>:f    r195.0<1>:f
        sync.allwr
// ---- block 2 of the trip ----
        sync.nop                             null                             {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
// Four 8x8x32 int8 products, C[token][column] = sum over 32 bytes, exact in integers.
        sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r4:d         null:d            r84:b             r68.0:b          {$10}
        dpas.8x8 (8|M0)          r12:d         null:d            r84:b             r76.0:b          {$11}
        dpas.8x8 (8|M0)          r20:d         null:d            r92:b             r68.0:b          {$12}
        dpas.8x8 (8|M0)          r28:d         null:d            r92:b             r76.0:b          {$13}
        sync.nop null {$14.dst}
        sync.nop null {$15.dst}
        sync.allwr
        sync.nop null {I@1}
(W)     shl (16|M0) r4.0<1>:d r4.0<1;1,0>:d 8:w {$10.dst}
(W)     shl (16|M0) r6.0<1>:d r6.0<1;1,0>:d 8:w
(W)     shl (16|M0) r8.0<1>:d r8.0<1;1,0>:d 8:w
(W)     shl (16|M0) r10.0<1>:d r10.0<1;1,0>:d 8:w
(W)     shl (16|M0) r12.0<1>:d r12.0<1;1,0>:d 8:w {$11.dst}
(W)     shl (16|M0) r14.0<1>:d r14.0<1;1,0>:d 8:w
(W)     shl (16|M0) r16.0<1>:d r16.0<1;1,0>:d 8:w
(W)     shl (16|M0) r18.0<1>:d r18.0<1;1,0>:d 8:w
(W)     shl (16|M0) r20.0<1>:d r20.0<1;1,0>:d 8:w {$12.dst}
(W)     shl (16|M0) r22.0<1>:d r22.0<1;1,0>:d 8:w
(W)     shl (16|M0) r24.0<1>:d r24.0<1;1,0>:d 8:w
(W)     shl (16|M0) r26.0<1>:d r26.0<1;1,0>:d 8:w
(W)     shl (16|M0) r28.0<1>:d r28.0<1;1,0>:d 8:w {$13.dst}
(W)     shl (16|M0) r30.0<1>:d r30.0<1;1,0>:d 8:w
(W)     shl (16|M0) r32.0<1>:d r32.0<1;1,0>:d 8:w
(W)     shl (16|M0) r34.0<1>:d r34.0<1;1,0>:d 8:w
        sync.nop null {I@1}
        dpas.8x8 (8|M0) r4:d r4:d r84:b r128.0:ub {$10}
        dpas.8x8 (8|M0) r12:d r12:d r84:b r136.0:ub {$11}
        dpas.8x8 (8|M0) r20:d r20:d r92:b r128.0:ub {$12}
        dpas.8x8 (8|M0) r28:d r28:d r92:b r136.0:ub {$13}
        sync.allwr
// Prefetch the next block (the first block of the next trip after block 3) into the tile registers the dpas have just read.
        sync.allrd                           ($10,$11,$12,$13)
(W) add (1|M0) r108.0<1>:d r108.0<0;1,0>:d 512:w {$0.src}
(W) add (1|M0) r144.0<1>:d r144.0<0;1,0>:d 512:w {$14.src}
(W) send.ugm (1|M0) r68 r108 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W) send.ugm (1|M0) r128 r144 null:0 a0.0 0x2280F500 {ExBSO,A@1,$14}
(W) add (1|M0) r109.0<1>:d r109.0<0;1,0>:d 512:w {$1.src}
(W) add (1|M0) r145.0<1>:d r145.0<0;1,0>:d 512:w {$15.src}
(W) send.ugm (1|M0) r76 r109 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
(W) send.ugm (1|M0) r136 r145 null:0 a0.0 0x2280F500 {ExBSO,A@1,$15}
            add (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   32:w                {$2.src}
        send.ugm (8|M0)          r84      r110    null:0  a0.1        0x22804500           {ExBSO,A@1,$2}
            add (8|M0)               r111.0<1>:d   r111.0<1;1,0>:d   32:w                {$3.src}
        send.ugm (8|M0)          r92      r111    null:0  a0.1        0x22804500           {ExBSO,A@1,$3}
(W)         add (1|M0)               r114.0<1>:d   r114.0<0;1,0>:d   r2.0<0;1,0>:d       {$4.src}
(W)     send.ugm (1|M0)          r102     r114    null:0  a0.0        0x2210C500           {ExBSO,A@1,$6}
(W)         add (1|M0)               r115.0<1>:d   r115.0<0;1,0>:d   r2.0<0;1,0>:d       {$5.src}
(W)     send.ugm (1|M0)          r103     r115    null:0  a0.0        0x2210C500           {ExBSO,A@1,$7}
// Weight scales of this block: half (block & 1) of dword (block >> 1) of each lane's pair row, widened to float.
        mov (8|M0)               r118.0<1>:uw  r105.0<2;1,0>:uw
        mov (8|M0)               r116.0<1>:f   r118.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r118.0<1>:uw  r107.0<2;1,0>:uw  {F@1}
        mov (8|M0)               r117.0<1>:f   r118.0<1;1,0>:hf                  {I@1}
// Epilogue: sum[row i] = fma(float(dot[i]), token scale[i] * weight scale, sum[row i]) for each tile.
        sync.nop                             null                             {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$5.dst}
// tile 0 (token tile 0, column tile 0): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r100.0<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r100.1<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r100.2<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r100.3<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r100.4<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r100.5<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r100.6<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r100.7<0;1,0>:f   r116.0<1;1,0>:f
        sync.nop null {$10.dst}
        mov (8|M0)               r164.0<1>:f r4.0<1;1,0>:d                   
        mov (8|M0)               r165.0<1>:f r5.0<1;1,0>:d                   
        mov (8|M0)               r166.0<1>:f r6.0<1;1,0>:d                   
        mov (8|M0)               r167.0<1>:f r7.0<1;1,0>:d                   
        mov (8|M0)               r168.0<1>:f r8.0<1;1,0>:d                   
        mov (8|M0)               r169.0<1>:f r9.0<1;1,0>:d                   
        mov (8|M0)               r170.0<1>:f r10.0<1;1,0>:d                   
        mov (8|M0)               r171.0<1>:f r11.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f    r119.0<1;0>:f    r164.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f    r120.0<1;0>:f    r165.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f    r121.0<1;0>:f    r166.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f    r122.0<1;0>:f    r167.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f    r123.0<1;0>:f    r168.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f    r124.0<1;0>:f    r169.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f    r125.0<1;0>:f    r170.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f    r126.0<1;0>:f    r171.0<1>:f
// tile 1 (token tile 1, column tile 0): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r101.0<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r101.1<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r101.2<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r101.3<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r101.4<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r101.5<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r101.6<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r101.7<0;1,0>:f   r116.0<1;1,0>:f
        sync.nop null {$11.dst}
        mov (8|M0)               r172.0<1>:f r12.0<1;1,0>:d                   
        mov (8|M0)               r173.0<1>:f r13.0<1;1,0>:d                   
        mov (8|M0)               r174.0<1>:f r14.0<1;1,0>:d                   
        mov (8|M0)               r175.0<1>:f r15.0<1;1,0>:d                   
        mov (8|M0)               r176.0<1>:f r16.0<1;1,0>:d                   
        mov (8|M0)               r177.0<1>:f r17.0<1;1,0>:d                   
        mov (8|M0)               r178.0<1>:f r18.0<1;1,0>:d                   
        mov (8|M0)               r179.0<1>:f r19.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f    r119.0<1;0>:f    r172.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f    r120.0<1;0>:f    r173.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f    r121.0<1;0>:f    r174.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f    r122.0<1;0>:f    r175.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f    r123.0<1;0>:f    r176.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f    r124.0<1;0>:f    r177.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f    r125.0<1;0>:f    r178.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f    r126.0<1;0>:f    r179.0<1>:f
// tile 2 (token tile 0, column tile 1): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r100.0<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r100.1<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r100.2<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r100.3<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r100.4<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r100.5<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r100.6<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r100.7<0;1,0>:f   r117.0<1;1,0>:f
        sync.nop null {$12.dst}
        mov (8|M0)               r180.0<1>:f r20.0<1;1,0>:d                   
        mov (8|M0)               r181.0<1>:f r21.0<1;1,0>:d                   
        mov (8|M0)               r182.0<1>:f r22.0<1;1,0>:d                   
        mov (8|M0)               r183.0<1>:f r23.0<1;1,0>:d                   
        mov (8|M0)               r184.0<1>:f r24.0<1;1,0>:d                   
        mov (8|M0)               r185.0<1>:f r25.0<1;1,0>:d                   
        mov (8|M0)               r186.0<1>:f r26.0<1;1,0>:d                   
        mov (8|M0)               r187.0<1>:f r27.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r52.0<1>:f    r52.0<1;0>:f    r119.0<1;0>:f    r180.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r53.0<1>:f    r53.0<1;0>:f    r120.0<1;0>:f    r181.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r54.0<1>:f    r54.0<1;0>:f    r121.0<1;0>:f    r182.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r55.0<1>:f    r55.0<1;0>:f    r122.0<1;0>:f    r183.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r56.0<1>:f    r56.0<1;0>:f    r123.0<1;0>:f    r184.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f    r124.0<1;0>:f    r185.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r58.0<1>:f    r58.0<1;0>:f    r125.0<1;0>:f    r186.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f    r126.0<1;0>:f    r187.0<1>:f
// tile 3 (token tile 1, column tile 1): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r101.0<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r101.1<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r101.2<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r101.3<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r101.4<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r101.5<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r101.6<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r101.7<0;1,0>:f   r117.0<1;1,0>:f
        sync.nop null {$13.dst}
        mov (8|M0)               r188.0<1>:f r28.0<1;1,0>:d                   
        mov (8|M0)               r189.0<1>:f r29.0<1;1,0>:d                   
        mov (8|M0)               r190.0<1>:f r30.0<1;1,0>:d                   
        mov (8|M0)               r191.0<1>:f r31.0<1;1,0>:d                   
        mov (8|M0)               r192.0<1>:f r32.0<1;1,0>:d                   
        mov (8|M0)               r193.0<1>:f r33.0<1;1,0>:d                   
        mov (8|M0)               r194.0<1>:f r34.0<1;1,0>:d                   
        mov (8|M0)               r195.0<1>:f r35.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r60.0<1>:f    r60.0<1;0>:f    r119.0<1;0>:f    r188.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f    r120.0<1;0>:f    r189.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r62.0<1>:f    r62.0<1;0>:f    r121.0<1;0>:f    r190.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f    r122.0<1;0>:f    r191.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r64.0<1>:f    r64.0<1;0>:f    r123.0<1;0>:f    r192.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f    r124.0<1;0>:f    r193.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f    r125.0<1;0>:f    r194.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f    r126.0<1;0>:f    r195.0<1>:f
        sync.allwr
// ---- block 3 of the trip ----
        sync.nop                             null                             {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
// Four 8x8x32 int8 products, C[token][column] = sum over 32 bytes, exact in integers.
        sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r4:d         null:d            r84:b             r68.0:b          {$10}
        dpas.8x8 (8|M0)          r12:d         null:d            r84:b             r76.0:b          {$11}
        dpas.8x8 (8|M0)          r20:d         null:d            r92:b             r68.0:b          {$12}
        dpas.8x8 (8|M0)          r28:d         null:d            r92:b             r76.0:b          {$13}
        sync.nop null {$14.dst}
        sync.nop null {$15.dst}
        sync.allwr
        sync.nop null {I@1}
(W)     shl (16|M0) r4.0<1>:d r4.0<1;1,0>:d 8:w {$10.dst}
(W)     shl (16|M0) r6.0<1>:d r6.0<1;1,0>:d 8:w
(W)     shl (16|M0) r8.0<1>:d r8.0<1;1,0>:d 8:w
(W)     shl (16|M0) r10.0<1>:d r10.0<1;1,0>:d 8:w
(W)     shl (16|M0) r12.0<1>:d r12.0<1;1,0>:d 8:w {$11.dst}
(W)     shl (16|M0) r14.0<1>:d r14.0<1;1,0>:d 8:w
(W)     shl (16|M0) r16.0<1>:d r16.0<1;1,0>:d 8:w
(W)     shl (16|M0) r18.0<1>:d r18.0<1;1,0>:d 8:w
(W)     shl (16|M0) r20.0<1>:d r20.0<1;1,0>:d 8:w {$12.dst}
(W)     shl (16|M0) r22.0<1>:d r22.0<1;1,0>:d 8:w
(W)     shl (16|M0) r24.0<1>:d r24.0<1;1,0>:d 8:w
(W)     shl (16|M0) r26.0<1>:d r26.0<1;1,0>:d 8:w
(W)     shl (16|M0) r28.0<1>:d r28.0<1;1,0>:d 8:w {$13.dst}
(W)     shl (16|M0) r30.0<1>:d r30.0<1;1,0>:d 8:w
(W)     shl (16|M0) r32.0<1>:d r32.0<1;1,0>:d 8:w
(W)     shl (16|M0) r34.0<1>:d r34.0<1;1,0>:d 8:w
        sync.nop null {I@1}
        dpas.8x8 (8|M0) r4:d r4:d r84:b r128.0:ub {$10}
        dpas.8x8 (8|M0) r12:d r12:d r84:b r136.0:ub {$11}
        dpas.8x8 (8|M0) r20:d r20:d r92:b r128.0:ub {$12}
        dpas.8x8 (8|M0) r28:d r28:d r92:b r136.0:ub {$13}
        sync.allwr
// Prefetch the next block (the first block of the next trip after block 3) into the tile registers the dpas have just read.
        sync.allrd                           ($10,$11,$12,$13)
(W&f0.1) add (1|M0) r108.0<1>:d r108.0<0;1,0>:d 512:w {$0.src}
(W&f0.1) add (1|M0) r144.0<1>:d r144.0<0;1,0>:d 512:w {$14.src}
(W) send.ugm (1|M0) r68 r108 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W) send.ugm (1|M0) r128 r144 null:0 a0.0 0x2280F500 {ExBSO,A@1,$14}
(W&f0.1) add (1|M0) r109.0<1>:d r109.0<0;1,0>:d 512:w {$1.src}
(W&f0.1) add (1|M0) r145.0<1>:d r145.0<0;1,0>:d 512:w {$15.src}
(W) send.ugm (1|M0) r76 r109 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
(W) send.ugm (1|M0) r136 r145 null:0 a0.0 0x2280F500 {ExBSO,A@1,$15}
(f0.1)     add (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   32:w                {$2.src}
        send.ugm (8|M0)          r84      r110    null:0  a0.1        0x22804500           {ExBSO,A@1,$2}
(f0.1)     add (8|M0)               r111.0<1>:d   r111.0<1;1,0>:d   32:w                {$3.src}
        send.ugm (8|M0)          r92      r111    null:0  a0.1        0x22804500           {ExBSO,A@1,$3}
(W&f0.1)    add (1|M0)               r114.0<1>:d   r114.0<0;1,0>:d   r2.0<0;1,0>:d       {$6.src}
(W)     send.ugm (1|M0)          r100     r114    null:0  a0.0        0x2210C500           {ExBSO,A@1,$4}
(W&f0.1)    add (1|M0)               r115.0<1>:d   r115.0<0;1,0>:d   r2.0<0;1,0>:d       {$7.src}
(W)     send.ugm (1|M0)          r101     r115    null:0  a0.0        0x2210C500           {ExBSO,A@1,$5}
// Weight scales of this block: half (block & 1) of dword (block >> 1) of each lane's pair row, widened to float.
        mov (8|M0)               r118.0<1>:uw  r105.1<2;1,0>:uw
        mov (8|M0)               r116.0<1>:f   r118.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r118.0<1>:uw  r107.1<2;1,0>:uw  {F@1}
        mov (8|M0)               r117.0<1>:f   r118.0<1;1,0>:hf                  {I@1}
// Weight scale pairs of the next four blocks (only if there is a next trip).
(f0.1)  add (8|M0)               r112.0<1>:d   r112.0<1;1,0>:d   8:w                 {$8.src}
        send.ugm (8|M0)          r104     r112    null:0  a0.2        0x22201500           {ExBSO,A@1,$8}
(f0.1)  add (8|M0)               r113.0<1>:d   r113.0<1;1,0>:d   8:w                 {$9.src}
        send.ugm (8|M0)          r106     r113    null:0  a0.2        0x22201500           {ExBSO,A@1,$9}
// Epilogue: sum[row i] = fma(float(dot[i]), token scale[i] * weight scale, sum[row i]) for each tile.
        sync.nop                             null                             {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$7.dst}
// tile 0 (token tile 0, column tile 0): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r102.0<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r102.1<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r102.2<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r102.3<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r102.4<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r102.5<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r102.6<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r102.7<0;1,0>:f   r116.0<1;1,0>:f
        sync.nop null {$10.dst}
        mov (8|M0)               r164.0<1>:f r4.0<1;1,0>:d                   
        mov (8|M0)               r165.0<1>:f r5.0<1;1,0>:d                   
        mov (8|M0)               r166.0<1>:f r6.0<1;1,0>:d                   
        mov (8|M0)               r167.0<1>:f r7.0<1;1,0>:d                   
        mov (8|M0)               r168.0<1>:f r8.0<1;1,0>:d                   
        mov (8|M0)               r169.0<1>:f r9.0<1;1,0>:d                   
        mov (8|M0)               r170.0<1>:f r10.0<1;1,0>:d                   
        mov (8|M0)               r171.0<1>:f r11.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f    r119.0<1;0>:f    r164.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f    r120.0<1;0>:f    r165.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f    r121.0<1;0>:f    r166.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f    r122.0<1;0>:f    r167.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f    r123.0<1;0>:f    r168.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f    r124.0<1;0>:f    r169.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f    r125.0<1;0>:f    r170.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f    r126.0<1;0>:f    r171.0<1>:f
// tile 1 (token tile 1, column tile 0): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r103.0<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r103.1<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r103.2<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r103.3<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r103.4<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r103.5<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r103.6<0;1,0>:f   r116.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r103.7<0;1,0>:f   r116.0<1;1,0>:f
        sync.nop null {$11.dst}
        mov (8|M0)               r172.0<1>:f r12.0<1;1,0>:d                   
        mov (8|M0)               r173.0<1>:f r13.0<1;1,0>:d                   
        mov (8|M0)               r174.0<1>:f r14.0<1;1,0>:d                   
        mov (8|M0)               r175.0<1>:f r15.0<1;1,0>:d                   
        mov (8|M0)               r176.0<1>:f r16.0<1;1,0>:d                   
        mov (8|M0)               r177.0<1>:f r17.0<1;1,0>:d                   
        mov (8|M0)               r178.0<1>:f r18.0<1;1,0>:d                   
        mov (8|M0)               r179.0<1>:f r19.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f    r119.0<1;0>:f    r172.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f    r120.0<1;0>:f    r173.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f    r121.0<1;0>:f    r174.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f    r122.0<1;0>:f    r175.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f    r123.0<1;0>:f    r176.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f    r124.0<1;0>:f    r177.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f    r125.0<1;0>:f    r178.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f    r126.0<1;0>:f    r179.0<1>:f
// tile 2 (token tile 0, column tile 1): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r102.0<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r102.1<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r102.2<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r102.3<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r102.4<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r102.5<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r102.6<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r102.7<0;1,0>:f   r117.0<1;1,0>:f
        sync.nop null {$12.dst}
        mov (8|M0)               r180.0<1>:f r20.0<1;1,0>:d                   
        mov (8|M0)               r181.0<1>:f r21.0<1;1,0>:d                   
        mov (8|M0)               r182.0<1>:f r22.0<1;1,0>:d                   
        mov (8|M0)               r183.0<1>:f r23.0<1;1,0>:d                   
        mov (8|M0)               r184.0<1>:f r24.0<1;1,0>:d                   
        mov (8|M0)               r185.0<1>:f r25.0<1;1,0>:d                   
        mov (8|M0)               r186.0<1>:f r26.0<1;1,0>:d                   
        mov (8|M0)               r187.0<1>:f r27.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r52.0<1>:f    r52.0<1;0>:f    r119.0<1;0>:f    r180.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r53.0<1>:f    r53.0<1;0>:f    r120.0<1;0>:f    r181.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r54.0<1>:f    r54.0<1;0>:f    r121.0<1;0>:f    r182.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r55.0<1>:f    r55.0<1;0>:f    r122.0<1;0>:f    r183.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r56.0<1>:f    r56.0<1;0>:f    r123.0<1;0>:f    r184.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f    r124.0<1;0>:f    r185.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r58.0<1>:f    r58.0<1;0>:f    r125.0<1;0>:f    r186.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f    r126.0<1;0>:f    r187.0<1>:f
// tile 3 (token tile 1, column tile 1): integer dot to float in place, products scale * weight, fused add
        sync.nop null {A@1}
        mul (8|M0) r119.0<1>:f   r103.0<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r120.0<1>:f   r103.1<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r121.0<1>:f   r103.2<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r122.0<1>:f   r103.3<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r123.0<1>:f   r103.4<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r124.0<1>:f   r103.5<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r125.0<1>:f   r103.6<0;1,0>:f   r117.0<1;1,0>:f
        mul (8|M0)               r126.0<1>:f   r103.7<0;1,0>:f   r117.0<1;1,0>:f
        sync.nop null {$13.dst}
        mov (8|M0)               r188.0<1>:f r28.0<1;1,0>:d                   
        mov (8|M0)               r189.0<1>:f r29.0<1;1,0>:d                   
        mov (8|M0)               r190.0<1>:f r30.0<1;1,0>:d                   
        mov (8|M0)               r191.0<1>:f r31.0<1;1,0>:d                   
        mov (8|M0)               r192.0<1>:f r32.0<1;1,0>:d                   
        mov (8|M0)               r193.0<1>:f r33.0<1;1,0>:d                   
        mov (8|M0)               r194.0<1>:f r34.0<1;1,0>:d                   
        mov (8|M0)               r195.0<1>:f r35.0<1;1,0>:d                   
        sync.nop null {A@1}
        mad (8|M0)               r60.0<1>:f    r60.0<1;0>:f    r119.0<1;0>:f    r188.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f    r120.0<1;0>:f    r189.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r62.0<1>:f    r62.0<1;0>:f    r121.0<1;0>:f    r190.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f    r122.0<1;0>:f    r191.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r64.0<1>:f    r64.0<1;0>:f    r123.0<1;0>:f    r192.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f    r124.0<1;0>:f    r193.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f    r125.0<1;0>:f    r194.0<1>:f
        sync.nop null {A@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f    r126.0<1;0>:f    r195.0<1>:f
// Next trip while blocks remain.
(W)     add (1|M0)               r2.1<1>:d     r2.1<0;1,0>:d     4:w
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.1<0;1,0>:ud    r3.5<0;1,0>:ud      {I@1}
(W&f0.0) jmpi                    Lloop
// Results. The last trip's prefetch only re-read the final block; wait for it before reusing its registers.
        sync.allwr
// Store address of row 0, column 0: (token * n + first + lane) * 4; n4 = n * 4 is the row stride.
(W)     mul (8|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r2.8<0;1,0>:uw
        mach (8|M0)              r72.0<1>:d    r3.6<0;1,0>:d     r2.4<0;1,0>:d
        mov (8|M0)               r70.0<1>:w    0x76543210:v
(W)     shl (1|M0)               r3.2<1>:d     r2.4<0;1,0>:d     2:w
        mov (8|M0)               r69.0<1>:d    r70.0<1;1,0>:w                       {I@2}
        add (8|M0)               r68.0<1>:d    r69.0<1;1,0>:d    r72.0<0;1,0>:d      {I@1}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.4<0;1,0>:d       {I@1}
        shl (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    2:w                 {I@1}
// r2.0 = rows this thread may store (live - token); r2.1 the same for the second column tile, 0 if it lies past n.
(W)     add (1|M0)               r2.0<1>:d     r3.7<0;1,0>:d     -r3.6<0;1,0>:d
(W)     add (1|M0)               r3.3<1>:d     r3.4<0;1,0>:d     8:w
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.3<0;1,0>:ud    r2.4<0;1,0>:ud      {I@1}
(W&f0.0) sel (1|M0)              r2.1<1>:d     r2.0<0;1,0>:d     0:w                 {I@1}
// tile 0: rows 0.. of column tile 0, one store per row (skipped past the live tokens)
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w
(f1.0)  send.ugm (8|M0)          null     r68     r36:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     1:w
(f1.0)  send.ugm (8|M0)          null     r68     r37:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     2:w
(f1.0)  send.ugm (8|M0)          null     r68     r38:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     3:w
(f1.0)  send.ugm (8|M0)          null     r68     r39:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     4:w
(f1.0)  send.ugm (8|M0)          null     r68     r40:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     5:w
(f1.0)  send.ugm (8|M0)          null     r68     r41:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     6:w
(f1.0)  send.ugm (8|M0)          null     r68     r42:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     7:w
(f1.0)  send.ugm (8|M0)          null     r68     r43:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
// tile 1: rows 8.. of column tile 0, one store per row (skipped past the live tokens)
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     8:w
(f1.0)  send.ugm (8|M0)          null     r68     r44:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     9:w
(f1.0)  send.ugm (8|M0)          null     r68     r45:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     10:w
(f1.0)  send.ugm (8|M0)          null     r68     r46:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     11:w
(f1.0)  send.ugm (8|M0)          null     r68     r47:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     12:w
(f1.0)  send.ugm (8|M0)          null     r68     r48:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     13:w
(f1.0)  send.ugm (8|M0)          null     r68     r49:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     14:w
(f1.0)  send.ugm (8|M0)          null     r68     r50:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     15:w
(f1.0)  send.ugm (8|M0)          null     r68     r51:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     shl (1|M0)               r3.3<1>:d     r3.2<0;1,0>:d     4:w
(W)     add (1|M0)               r3.3<1>:d     r3.3<0;1,0>:d     -32:w               {I@1}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    -r3.3<0;1,0>:d      {I@1}
// tile 2: rows 0.. of column tile 1, one store per row (skipped past the live tokens)
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     0:w
(f1.0)  send.ugm (8|M0)          null     r68     r52:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     1:w
(f1.0)  send.ugm (8|M0)          null     r68     r53:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     2:w
(f1.0)  send.ugm (8|M0)          null     r68     r54:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     3:w
(f1.0)  send.ugm (8|M0)          null     r68     r55:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     4:w
(f1.0)  send.ugm (8|M0)          null     r68     r56:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     5:w
(f1.0)  send.ugm (8|M0)          null     r68     r57:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     6:w
(f1.0)  send.ugm (8|M0)          null     r68     r58:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     7:w
(f1.0)  send.ugm (8|M0)          null     r68     r59:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
// tile 3: rows 8.. of column tile 1, one store per row (skipped past the live tokens)
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     8:w
(f1.0)  send.ugm (8|M0)          null     r68     r60:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     9:w
(f1.0)  send.ugm (8|M0)          null     r68     r61:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     10:w
(f1.0)  send.ugm (8|M0)          null     r68     r62:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     11:w
(f1.0)  send.ugm (8|M0)          null     r68     r63:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     12:w
(f1.0)  send.ugm (8|M0)          null     r68     r64:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     13:w
(f1.0)  send.ugm (8|M0)          null     r68     r65:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     14:w
(f1.0)  send.ugm (8|M0)          null     r68     r66:1   a0.3        0x22000504           {ExBSO,A@1,$14}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    r3.2<0;1,0>:d       {$14.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r2.1<0;1,0>:d     15:w
(f1.0)  send.ugm (8|M0)          null     r68     r67:1   a0.3        0x22000504           {ExBSO,A@1,$14}
Lend:
(W)     mov (8|M0)               r255.0<1>:f   r1.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1}
