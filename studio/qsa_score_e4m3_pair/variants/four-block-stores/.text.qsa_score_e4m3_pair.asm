// qsa_score_e4m3_pair, rewritten by hand with the same additions in the same order as the shipped kernel: two query rows
// share each pooled-key block. The query gathers go eight at a time (the two rows are contiguous in q), the upper halves are
// packed to BF16 by two 16-word movs a gather, the E4M3 keys are decoded by shifts, one NaN test covers a block, the eight
// head sums are reduced transposed, the next key block is loaded ahead. A thread takes four consecutive blocks at a time and
// stores each row's four scores with one message (r52 r53 the scores, r54 r55 their addresses, r57 their blocks, r58 the
// limits of this store).
// Queries: E4M3 values, whose FP32 low halves are zero, so packing the upper halves is lossless; mul/mad read them directly
// and add in FP32. Key word mapping: hardware SIMD8 lane l reads words l, l+8, l+16, l+24 of the block.
// Registers: blocks r2.0, stride r2.1 (words r2.2 low, r2.3 high), tokens r2.2:d, groups r2.3:d; r15 thread payload;
// r4: .0 z, .1 token A, .2 token B, .3 visible A, .4 visible B (0: does not select), .5 the larger, .6 b, .7 b step;
// r5: .0 step offset of A, .1 .2 scratch, .3 store step, .4 key step, .5 b + step. r6 r7 score of A and B; r8 r9 their
// store offsets; r10 key offset; r11..r14 raw key dwords (column c); r16..r31 decoded key (column c, byte k at
// r(16 + 4 c + k)); r32..r39 head sums (A heads 0..3, B heads 0..3); r40..r43 NaN test; r40..r51 reductions;
// r64..r95 query A, r96..r127 query B as BF16: float4 column i = h * 4 + c (head h) has x | y in r(64 + 2 i) and z | w in
// r(65 + 2 i), lanes .0..7 and .8..15. During the setup r16..r47 hold eight gathers and r48..r55 their addresses.
// Flags: f0.0 B selects; f0.1 b < visible A; f1.0 b < visible B, or the next key block exists; f1.1 NaN lanes.
// Threads 2n and 2n + 1 run fused: one that has no block left runs on with its lanes off, so after the last jump every send
// is either sent per lane or predicated by a flag of its own thread.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: cross-thread payload, the arguments, into r2-r3.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r15.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// The token pair of this group: A = 2 z, B = 2 z + 1.
(W)     mov (1|M0)               r4.0<1>:d     r15.7<0;1,0>:d                   {A@1}
(W)     sync.nop                             null                             {$0.dst}
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     1:w                 {A@1}
(W)     add (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     1:w                 {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
// Both step entries at once: the position is dword 0 of each token's 16 bytes. B only if it exists.
(W)     shl (1|M0)               r5.0<1>:d     r4.1<0;1,0>:d     4:w                 {I@2}
(W)     shl (1|M0)               r6.0<1>:d     r4.2<0;1,0>:d     4:w                 {I@2}
(W)     send.ugm (1|M0)          r7       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$8} // load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r4.2<0;1,0>:ud    r2.2<0;1,0>:ud
(W&f0.0) send.ugm (1|M0)         r8       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$9}
(W)     sync.nop                             null                             {$8.dst}
(W)     sync.nop                             null                             {$9.dst}
// visible = (position + 1) / 4; a row that sees no more than `blocks` blocks (or does not exist) counts as 0.
(W)     add (1|M0)               r4.3<1>:d     r7.0<0;1,0>:d     1:w                 {A@1}
(W)     add (1|M0)               r4.4<1>:d     r8.0<0;1,0>:d     1:w
(W)     shr (1|M0)               r4.3<1>:ud    r4.3<0;1,0>:ud    2:w                 {I@2}
(W)     shr (1|M0)               r4.4<1>:ud    r4.4<0;1,0>:ud    2:w                 {I@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.3<0;1,0>:ud    r2.0<0;1,0>:ud      {I@2}
(W&f0.1) sel (1|M0)              r4.3<1>:ud    r4.3<0;1,0>:ud    0x0:ud              {I@1}
(W&f0.0) cmp (8|M0)   (gt)f0.0   null<1>:ud    r4.4<0;1,0>:ud    r2.0<0;1,0>:ud      {I@2}
(W&f0.0) sel (1|M0)              r4.4<1>:ud    r4.4<0;1,0>:ud    0x0:ud              {I@1}
(W)     sel (1|M0)    (ge)f1.0   r4.5<1>:ud    r4.3<0;1,0>:ud    r4.4<0;1,0>:ud      {I@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:ud    r4.5<0;1,0>:ud    0x0:ud              {I@1}
(f0.1)  goto (8|M0)                          Lexit                 Lexit
// Active groups: larger visible / 2048, within 1..8 and the grid; b = group x * 16 + subgroup.
L544:
(W)     shr (1|M0)               r5.1<1>:ud    r4.5<0;1,0>:ud    0xB:ud              {A@1}
(W)     sel (1|M0)    (ge)f1.0   r5.1<1>:ud    r5.1<0;1,0>:ud    0x1:ud              {I@1}
(W)     sel (1|M0)    (le)f1.0   r5.1<1>:ud    r5.1<0;1,0>:ud    0x8:ud              {I@1}
(W)     sel (1|M0)    (le)f1.0   r5.1<1>:ud    r5.1<0;1,0>:ud    r2.3<0;1,0>:ud      {I@1}
(W)     cmp (8|M0)    (ge)f0.1   null<1>:ud    r15.1<0;1,0>:ud   r5.1<0;1,0>:ud      {I@1}
(f0.1)  goto (8|M0)                          Lexit                 Lexit
L848:
(W)     shl (1|M0)               r4.7<1>:d     r5.1<0;1,0>:d     6:w                 {A@1}
(W)     shl (1|M0)               r4.6<1>:d     r15.1<0;1,0>:d    4:w
(W)     add (1|M0)               r4.6<1>:d     r15.8<0;1,0>:ub   r4.6<0;1,0>:d       {I@1}
(W)     shl (1|M0)               r4.6<1>:d     r4.6<0;1,0>:d     2:w                 {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r4.6<0;1,0>:ud    r4.5<0;1,0>:ud      {I@1}
(~f0.1) goto (8|M0)                          Lexit                 Lexit
// Store offsets (token * stride + b) * 4 of both rows at the first chunk, the chunk step; the key offset b * 128.
L1008:
(W)     mul (1|M0)               r8.0<1>:d     r4.1<0;1,0>:d     r2.2<0;1,0>:uw      {A@1}
(W)     mul (1|M0)               r9.0<1>:d     r4.2<0;1,0>:d     r2.2<0;1,0>:uw
(W)     mul (1|M0)               r5.1<1>:d     r4.1<0;1,0>:d     r2.3<0;1,0>:uw
(W)     mul (1|M0)               r5.2<1>:d     r4.2<0;1,0>:d     r2.3<0;1,0>:uw
(W)     shl (1|M0)               r5.1<1>:d     r5.1<0;1,0>:d     16:w                {I@2}
(W)     shl (1|M0)               r5.2<1>:d     r5.2<0;1,0>:d     16:w                {I@2}
(W)     add (1|M0)               r8.0<1>:d     r8.0<0;1,0>:d     r5.1<0;1,0>:d       {I@2}
(W)     add (1|M0)               r9.0<1>:d     r9.0<0;1,0>:d     r5.2<0;1,0>:d       {I@2}
(W)     add (1|M0)               r8.0<1>:d     r8.0<0;1,0>:d     r4.6<0;1,0>:d       {I@2}
(W)     add (1|M0)               r9.0<1>:d     r9.0<0;1,0>:d     r4.6<0;1,0>:d       {I@2}
(W)     shl (1|M0)               r8.0<1>:d     r8.0<0;1,0>:d     2:w                 {I@2}
(W)     shl (1|M0)               r9.0<1>:d     r9.0<0;1,0>:d     2:w                 {I@2}
(W)     shl (1|M0)               r5.3<1>:d     r4.7<0;1,0>:d     2:w
(W)     shl (1|M0)               r10.0<1>:d    r4.6<0;1,0>:d     7:w                 {A@1}
// The first key block, ahead of the query.
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W&f0.1) send.ugm (1|M0)         r11      r10     null:0  a0.0        0x2240E500           {ExBSO,A@1,$15} // load.ugm.d32x32t.a32.bss[a0.0]
// Query gathers: float4 column i of row A at (token A * 128 + i * 8 + lane) * 16, row B's column i is column 16 + i of that.
// Eight in flight; each one is packed as soon as it arrives and its registers take the gather eight columns on.
        mov (8|M0)               r56.0<1>:w    0x76543210:v
(W)     shl (1|M0)               r57.0<1>:d    r4.1<0;1,0>:d     11:w
        shl (8|M0)               r56.0<1>:w    r56.0<1;1,0>:w    4:w                 {I@2}
        add (8|M0)               r48.0<1>:d    r57.0<0;1,0>:d    r56.0<1;1,0>:uw     {I@1}
        add (8|M0)               r49.0<1>:d    r48.0<1;1,0>:d    128:w               {I@1}
        add (8|M0)               r50.0<1>:d    r48.0<1;1,0>:d    256:w               {I@2}
        add (8|M0)               r51.0<1>:d    r48.0<1;1,0>:d    384:w               {I@3}
        add (8|M0)               r52.0<1>:d    r48.0<1;1,0>:d    512:w               {I@4}
        add (8|M0)               r53.0<1>:d    r48.0<1;1,0>:d    640:w               {I@5}
        add (8|M0)               r54.0<1>:d    r48.0<1;1,0>:d    768:w               {I@6}
        add (8|M0)               r55.0<1>:d    r48.0<1;1,0>:d    896:w               {I@7}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r16      r48     null:0  a0.0        0x22403500           {ExBSO,A@1,$0} // load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r20      r49     null:0  a0.0        0x22403500           {ExBSO,A@1,$1}
        send.ugm (8|M0)          r24      r50     null:0  a0.0        0x22403500           {ExBSO,A@1,$2}
        send.ugm (8|M0)          r28      r51     null:0  a0.0        0x22403500           {ExBSO,A@1,$3}
        send.ugm (8|M0)          r32      r52     null:0  a0.0        0x22403500           {ExBSO,A@1,$4}
        send.ugm (8|M0)          r36      r53     null:0  a0.0        0x22403500           {ExBSO,A@1,$5}
        send.ugm (8|M0)          r40      r54     null:0  a0.0        0x22403500           {ExBSO,A@1,$6}
        send.ugm (8|M0)          r44      r55     null:0  a0.0        0x22403500           {ExBSO,A@1,$7}
// Row A, columns 0..7: pack, then ask for columns 8..15.
(W)     sync.nop                             null                             {$0.dst}
(W)     mov (16|M0)              r64.0<1>:uw   r16.1<2;1,0>:uw
(W)     mov (16|M0)              r65.0<1>:uw   r18.1<2;1,0>:uw
        add (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    1024:w
        send.ugm (8|M0)          r16      r48     null:0  a0.0        0x22403500           {ExBSO,A@1,$0}
(W)     sync.nop                             null                             {$1.dst}
(W)     mov (16|M0)              r66.0<1>:uw   r20.1<2;1,0>:uw
(W)     mov (16|M0)              r67.0<1>:uw   r22.1<2;1,0>:uw
        add (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    1024:w
        send.ugm (8|M0)          r20      r49     null:0  a0.0        0x22403500           {ExBSO,A@1,$1}
(W)     sync.nop                             null                             {$2.dst}
(W)     mov (16|M0)              r68.0<1>:uw   r24.1<2;1,0>:uw
(W)     mov (16|M0)              r69.0<1>:uw   r26.1<2;1,0>:uw
        add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    1024:w
        send.ugm (8|M0)          r24      r50     null:0  a0.0        0x22403500           {ExBSO,A@1,$2}
(W)     sync.nop                             null                             {$3.dst}
(W)     mov (16|M0)              r70.0<1>:uw   r28.1<2;1,0>:uw
(W)     mov (16|M0)              r71.0<1>:uw   r30.1<2;1,0>:uw
        add (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    1024:w
        send.ugm (8|M0)          r28      r51     null:0  a0.0        0x22403500           {ExBSO,A@1,$3}
(W)     sync.nop                             null                             {$4.dst}
(W)     mov (16|M0)              r72.0<1>:uw   r32.1<2;1,0>:uw
(W)     mov (16|M0)              r73.0<1>:uw   r34.1<2;1,0>:uw
        add (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    1024:w
        send.ugm (8|M0)          r32      r52     null:0  a0.0        0x22403500           {ExBSO,A@1,$4}
(W)     sync.nop                             null                             {$5.dst}
(W)     mov (16|M0)              r74.0<1>:uw   r36.1<2;1,0>:uw
(W)     mov (16|M0)              r75.0<1>:uw   r38.1<2;1,0>:uw
        add (8|M0)               r53.0<1>:d    r53.0<1;1,0>:d    1024:w
        send.ugm (8|M0)          r36      r53     null:0  a0.0        0x22403500           {ExBSO,A@1,$5}
(W)     sync.nop                             null                             {$6.dst}
(W)     mov (16|M0)              r76.0<1>:uw   r40.1<2;1,0>:uw
(W)     mov (16|M0)              r77.0<1>:uw   r42.1<2;1,0>:uw
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    1024:w
        send.ugm (8|M0)          r40      r54     null:0  a0.0        0x22403500           {ExBSO,A@1,$6}
(W)     sync.nop                             null                             {$7.dst}
(W)     mov (16|M0)              r78.0<1>:uw   r44.1<2;1,0>:uw
(W)     mov (16|M0)              r79.0<1>:uw   r46.1<2;1,0>:uw
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    1024:w
        send.ugm (8|M0)          r44      r55     null:0  a0.0        0x22403500           {ExBSO,A@1,$7}
// Row A, columns 8..15: pack, then ask for row B's columns 0..7 (only where B selects).
(W)     sync.nop                             null                             {$0.dst}
(W)     mov (16|M0)              r80.0<1>:uw   r16.1<2;1,0>:uw
(W)     mov (16|M0)              r81.0<1>:uw   r18.1<2;1,0>:uw
        add (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r16      r48     null:0  a0.0        0x22403500           {ExBSO,A@1,$0}
(W)     sync.nop                             null                             {$1.dst}
(W)     mov (16|M0)              r82.0<1>:uw   r20.1<2;1,0>:uw
(W)     mov (16|M0)              r83.0<1>:uw   r22.1<2;1,0>:uw
        add (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r20      r49     null:0  a0.0        0x22403500           {ExBSO,A@1,$1}
(W)     sync.nop                             null                             {$2.dst}
(W)     mov (16|M0)              r84.0<1>:uw   r24.1<2;1,0>:uw
(W)     mov (16|M0)              r85.0<1>:uw   r26.1<2;1,0>:uw
        add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r24      r50     null:0  a0.0        0x22403500           {ExBSO,A@1,$2}
(W)     sync.nop                             null                             {$3.dst}
(W)     mov (16|M0)              r86.0<1>:uw   r28.1<2;1,0>:uw
(W)     mov (16|M0)              r87.0<1>:uw   r30.1<2;1,0>:uw
        add (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r28      r51     null:0  a0.0        0x22403500           {ExBSO,A@1,$3}
(W)     sync.nop                             null                             {$4.dst}
(W)     mov (16|M0)              r88.0<1>:uw   r32.1<2;1,0>:uw
(W)     mov (16|M0)              r89.0<1>:uw   r34.1<2;1,0>:uw
        add (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r32      r52     null:0  a0.0        0x22403500           {ExBSO,A@1,$4}
(W)     sync.nop                             null                             {$5.dst}
(W)     mov (16|M0)              r90.0<1>:uw   r36.1<2;1,0>:uw
(W)     mov (16|M0)              r91.0<1>:uw   r38.1<2;1,0>:uw
        add (8|M0)               r53.0<1>:d    r53.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r36      r53     null:0  a0.0        0x22403500           {ExBSO,A@1,$5}
(W)     sync.nop                             null                             {$6.dst}
(W)     mov (16|M0)              r92.0<1>:uw   r40.1<2;1,0>:uw
(W)     mov (16|M0)              r93.0<1>:uw   r42.1<2;1,0>:uw
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r40      r54     null:0  a0.0        0x22403500           {ExBSO,A@1,$6}
(W)     sync.nop                             null                             {$7.dst}
(W)     mov (16|M0)              r94.0<1>:uw   r44.1<2;1,0>:uw
(W)     mov (16|M0)              r95.0<1>:uw   r46.1<2;1,0>:uw
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r44      r55     null:0  a0.0        0x22403500           {ExBSO,A@1,$7}
// Row B, columns 0..7: pack, then ask for columns 8..15. Where B does not select nothing was sent and what is packed is
// never stored.
(W)     sync.nop                             null                             {$0.dst}
(W)     mov (16|M0)              r96.0<1>:uw   r16.1<2;1,0>:uw
(W)     mov (16|M0)              r97.0<1>:uw   r18.1<2;1,0>:uw
        add (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r16      r48     null:0  a0.0        0x22403500           {ExBSO,A@1,$0}
(W)     sync.nop                             null                             {$1.dst}
(W)     mov (16|M0)              r98.0<1>:uw   r20.1<2;1,0>:uw
(W)     mov (16|M0)              r99.0<1>:uw   r22.1<2;1,0>:uw
        add (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r20      r49     null:0  a0.0        0x22403500           {ExBSO,A@1,$1}
(W)     sync.nop                             null                             {$2.dst}
(W)     mov (16|M0)              r100.0<1>:uw  r24.1<2;1,0>:uw
(W)     mov (16|M0)              r101.0<1>:uw  r26.1<2;1,0>:uw
        add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r24      r50     null:0  a0.0        0x22403500           {ExBSO,A@1,$2}
(W)     sync.nop                             null                             {$3.dst}
(W)     mov (16|M0)              r102.0<1>:uw  r28.1<2;1,0>:uw
(W)     mov (16|M0)              r103.0<1>:uw  r30.1<2;1,0>:uw
        add (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r28      r51     null:0  a0.0        0x22403500           {ExBSO,A@1,$3}
(W)     sync.nop                             null                             {$4.dst}
(W)     mov (16|M0)              r104.0<1>:uw  r32.1<2;1,0>:uw
(W)     mov (16|M0)              r105.0<1>:uw  r34.1<2;1,0>:uw
        add (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r32      r52     null:0  a0.0        0x22403500           {ExBSO,A@1,$4}
(W)     sync.nop                             null                             {$5.dst}
(W)     mov (16|M0)              r106.0<1>:uw  r36.1<2;1,0>:uw
(W)     mov (16|M0)              r107.0<1>:uw  r38.1<2;1,0>:uw
        add (8|M0)               r53.0<1>:d    r53.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r36      r53     null:0  a0.0        0x22403500           {ExBSO,A@1,$5}
(W)     sync.nop                             null                             {$6.dst}
(W)     mov (16|M0)              r108.0<1>:uw  r40.1<2;1,0>:uw
(W)     mov (16|M0)              r109.0<1>:uw  r42.1<2;1,0>:uw
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r40      r54     null:0  a0.0        0x22403500           {ExBSO,A@1,$6}
(W)     sync.nop                             null                             {$7.dst}
(W)     mov (16|M0)              r110.0<1>:uw  r44.1<2;1,0>:uw
(W)     mov (16|M0)              r111.0<1>:uw  r46.1<2;1,0>:uw
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    1024:w
(f0.0)  send.ugm (8|M0)          r44      r55     null:0  a0.0        0x22403500           {ExBSO,A@1,$7}
// Row B, columns 8..15.
(W)     sync.nop                             null                             {$0.dst}
(W)     mov (16|M0)              r112.0<1>:uw  r16.1<2;1,0>:uw
(W)     mov (16|M0)              r113.0<1>:uw  r18.1<2;1,0>:uw
(W)     sync.nop                             null                             {$1.dst}
(W)     mov (16|M0)              r114.0<1>:uw  r20.1<2;1,0>:uw
(W)     mov (16|M0)              r115.0<1>:uw  r22.1<2;1,0>:uw
(W)     sync.nop                             null                             {$2.dst}
(W)     mov (16|M0)              r116.0<1>:uw  r24.1<2;1,0>:uw
(W)     mov (16|M0)              r117.0<1>:uw  r26.1<2;1,0>:uw
(W)     sync.nop                             null                             {$3.dst}
(W)     mov (16|M0)              r118.0<1>:uw  r28.1<2;1,0>:uw
(W)     mov (16|M0)              r119.0<1>:uw  r30.1<2;1,0>:uw
(W)     sync.nop                             null                             {$4.dst}
(W)     mov (16|M0)              r120.0<1>:uw  r32.1<2;1,0>:uw
(W)     mov (16|M0)              r121.0<1>:uw  r34.1<2;1,0>:uw
(W)     sync.nop                             null                             {$5.dst}
(W)     mov (16|M0)              r122.0<1>:uw  r36.1<2;1,0>:uw
(W)     mov (16|M0)              r123.0<1>:uw  r38.1<2;1,0>:uw
(W)     sync.nop                             null                             {$6.dst}
(W)     mov (16|M0)              r124.0<1>:uw  r40.1<2;1,0>:uw
(W)     mov (16|M0)              r125.0<1>:uw  r42.1<2;1,0>:uw
(W)     sync.nop                             null                             {$7.dst}
(W)     mov (16|M0)              r126.0<1>:uw  r44.1<2;1,0>:uw
(W)     mov (16|M0)              r127.0<1>:uw  r46.1<2;1,0>:uw
// Per lane of the two stores: the block (r57, lanes 4..7 above any count) and the two rows' score addresses (r54, r55).
(W)     mov (8|M0)               r56.0<1>:uw   0x76543210:v                          {A@1}
(W)     add (8|M0)               r57.0<1>:d    r56.0<1;1,0>:uw   r4.6<0;1,0>:d       {A@1}
(W)     shl (8|M0)               r54.0<1>:d    r56.0<1;1,0>:uw   2:w                 {A@1}
(W)     add (8|M0)               r55.0<1>:d    r54.0<1;1,0>:d    r9.0<0;1,0>:d       {A@1}
(W)     add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    r8.0<0;1,0>:d       {A@1}
(W)     mov (4|M0)               r57.4<1>:ud   0x40000000:ud                         {A@1}
// Loop over this thread's blocks, four consecutive ones a chunk: b = r4.6, chunks active groups * 16 * 4 blocks apart,
// until b >= the larger visible.
Lloop:
(W)     sync.nop                             null                             {A@1}
(W)     sync.nop                             null                             {$15.dst}
// NaN test of the whole key block: a byte is 0x7F or 0xFF iff (byte & 0x7F) + 1 sets bit 7.
        and (8|M0)               r40.0<1>:ud   r11.0<1;1,0>:ud   0x7F7F7F7F:ud
        and (8|M0)               r41.0<1>:ud   r12.0<1;1,0>:ud   0x7F7F7F7F:ud
        and (8|M0)               r42.0<1>:ud   r13.0<1;1,0>:ud   0x7F7F7F7F:ud
        and (8|M0)               r43.0<1>:ud   r14.0<1;1,0>:ud   0x7F7F7F7F:ud
        add (8|M0)               r40.0<1>:ud   r40.0<1;1,0>:ud   0x01010101:ud       {I@4}
        add (8|M0)               r41.0<1>:ud   r41.0<1;1,0>:ud   0x01010101:ud       {I@4}
        add (8|M0)               r42.0<1>:ud   r42.0<1;1,0>:ud   0x01010101:ud       {I@4}
        add (8|M0)               r43.0<1>:ud   r43.0<1;1,0>:ud   0x01010101:ud       {I@4}
        bfn.0xFE (8|M0)          r40.0<1>:ud   r40.0<1;0>:ud     r41.0<1;0>:ud     r42.0<1>:ud     {I@2}
        bfn.0xFE (8|M0)          r40.0<1>:ud   r40.0<1;0>:ud     r43.0<1;0>:ud     r43.0<1>:ud     {I@1}
        and (8|M0)    (ne)f1.1   null<1>:ud    r40.0<1;1,0>:ud   0x80808080:ud       {I@1}
// Decode the four columns: each byte to bits 24..31, shifted back by 4 so that its sign lands in bit 31 and exponent and
// mantissa in bits 20..26, masked, times 2^120.
        shl (8|M0)               r16.0<1>:d    r11.0<1;1,0>:d    24:w
        shl (8|M0)               r17.0<1>:d    r11.0<1;1,0>:d    16:w
        shl (8|M0)               r18.0<1>:d    r11.0<1;1,0>:d    8:w
        asr (8|M0)               r19.0<1>:d    r11.0<1;1,0>:d    4:w
        asr (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    4:w                 {I@4}
        asr (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    4:w                 {I@4}
        asr (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    4:w                 {I@4}
        and (8|M0)               r19.0<1>:ud   r19.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        and (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        and (8|M0)               r17.0<1>:ud   r17.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        and (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        mul (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    1.329228e+36:f      {I@4}
        mul (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    1.329228e+36:f      {I@3}
        mul (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    1.329228e+36:f      {I@2}
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    1.329228e+36:f      {I@1}
        shl (8|M0)               r20.0<1>:d    r12.0<1;1,0>:d    24:w
        shl (8|M0)               r21.0<1>:d    r12.0<1;1,0>:d    16:w
        shl (8|M0)               r22.0<1>:d    r12.0<1;1,0>:d    8:w
        asr (8|M0)               r23.0<1>:d    r12.0<1;1,0>:d    4:w
        asr (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    4:w                 {I@4}
        asr (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    4:w                 {I@4}
        asr (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    4:w                 {I@4}
        and (8|M0)               r23.0<1>:ud   r23.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        and (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        and (8|M0)               r21.0<1>:ud   r21.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        and (8|M0)               r22.0<1>:ud   r22.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        mul (8|M0)               r23.0<1>:f    r23.0<1;1,0>:f    1.329228e+36:f      {I@4}
        mul (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.329228e+36:f      {I@3}
        mul (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.329228e+36:f      {I@2}
        mul (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.329228e+36:f      {I@1}
        shl (8|M0)               r24.0<1>:d    r13.0<1;1,0>:d    24:w
        shl (8|M0)               r25.0<1>:d    r13.0<1;1,0>:d    16:w
        shl (8|M0)               r26.0<1>:d    r13.0<1;1,0>:d    8:w
        asr (8|M0)               r27.0<1>:d    r13.0<1;1,0>:d    4:w
        asr (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    4:w                 {I@4}
        asr (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    4:w                 {I@4}
        asr (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    4:w                 {I@4}
        and (8|M0)               r27.0<1>:ud   r27.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        and (8|M0)               r24.0<1>:ud   r24.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        and (8|M0)               r25.0<1>:ud   r25.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        and (8|M0)               r26.0<1>:ud   r26.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        mul (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    1.329228e+36:f      {I@4}
        mul (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    1.329228e+36:f      {I@3}
        mul (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    1.329228e+36:f      {I@2}
        mul (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    1.329228e+36:f      {I@1}
        shl (8|M0)               r28.0<1>:d    r14.0<1;1,0>:d    24:w
        shl (8|M0)               r29.0<1>:d    r14.0<1;1,0>:d    16:w
        shl (8|M0)               r30.0<1>:d    r14.0<1;1,0>:d    8:w
        asr (8|M0)               r31.0<1>:d    r14.0<1;1,0>:d    4:w
        asr (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    4:w                 {I@4}
        asr (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    4:w                 {I@4}
        asr (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    4:w                 {I@4}
        and (8|M0)               r31.0<1>:ud   r31.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        and (8|M0)               r28.0<1>:ud   r28.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        and (8|M0)               r29.0<1>:ud   r29.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        and (8|M0)               r30.0<1>:ud   r30.0<1;1,0>:ud   0x87F00000:ud       {I@4}
        mul (8|M0)               r31.0<1>:f    r31.0<1;1,0>:f    1.329228e+36:f      {I@4}
        mul (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    1.329228e+36:f      {I@3}
        mul (8|M0)               r29.0<1>:f    r29.0<1;1,0>:f    1.329228e+36:f      {I@2}
        mul (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    1.329228e+36:f      {I@1}
// A NaN byte anywhere in the block makes every head's dot NaN, which counts as 0: put one NaN into the lane that saw it.
(f1.1)  mov (8|M0)               r16.0<1>:f    qnan(0x3FFFFF):f                    {A@1}
// The next block (r5.5): b + 1 inside this thread's chunk of 4, else the first block of its next chunk. Its key is loaded
// now, if it has one; r11..r14 have been read.
(W)     add (1|M0)               r5.5<1>:d     r4.6<0;1,0>:d     1:w                 {A@1}
(W)     and (1|M0)               r5.6<1>:ud    r4.6<0;1,0>:ud    0x3:ud              {A@1}
(W)     and (1|M0)               r5.7<1>:ud    r4.6<0;1,0>:ud    0xFFFFFFFC:ud       {A@1}
(W)     add (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     r4.7<0;1,0>:d       {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.5<0;1,0>:ud    r4.5<0;1,0>:ud      {A@1}
(W&f1.0) cmp (8|M0)   (lt)f1.0   null<1>:ud    r5.6<0;1,0>:ud    0x3:ud              {A@1}
(W&f1.0) sel (1|M0)              r5.5<1>:d     r5.5<0;1,0>:d     r5.7<0;1,0>:d       {A@1}
(W)     shl (1|M0)               r10.0<1>:d    r5.5<0;1,0>:d     7:w                 {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.5<0;1,0>:ud    r4.5<0;1,0>:ud      {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                         {A@1}
(W&f1.0) send.ugm (1|M0)         r11      r10     null:0  a0.0        0x2240E500           {ExBSO,A@1,$15} // load.ugm.d32x32t.a32.bss[a0.0]
// Column 0, row A then row B: per head a chain z, w, y, x, the four heads in acc0..3.
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:bf   r18.0<1;1,0>:f      {F@1}
        mul (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:bf   r18.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r81.0<1;1,0>:bf   r18.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r89.0<1;1,0>:bf   r18.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.8<1;0>:bf     r19.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r73.8<1;0>:bf     r19.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r81.8<1;0>:bf     r19.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r89.8<1;0>:bf     r19.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.8<1;0>:bf     r17.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r72.8<1;0>:bf     r17.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r80.8<1;0>:bf     r17.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r88.8<1;0>:bf     r17.0<1>:f       {F@4}
        mad (8|M0)               r32.0<1>:f    acc0.0<1;0>:f     r64.0<1;0>:bf     r16.0<1>:f       {F@4}
        mad (8|M0)               r33.0<1>:f    acc1.0<1;0>:f     r72.0<1;0>:bf     r16.0<1>:f       {F@4}
        mad (8|M0)               r34.0<1>:f    acc2.0<1;0>:f     r80.0<1;0>:bf     r16.0<1>:f       {F@4}
        mad (8|M0)               r35.0<1>:f    acc3.0<1;0>:f     r88.0<1;0>:bf     r16.0<1>:f       {F@4}
        mul (8|M0)               acc0.0<1>:f   r97.0<1;1,0>:bf   r18.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r105.0<1;1,0>:bf  r18.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r113.0<1;1,0>:bf  r18.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r121.0<1;1,0>:bf  r18.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.8<1;0>:bf     r19.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r105.8<1;0>:bf    r19.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r113.8<1;0>:bf    r19.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r121.8<1;0>:bf    r19.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.8<1;0>:bf     r17.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r104.8<1;0>:bf    r17.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r112.8<1;0>:bf    r17.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r120.8<1;0>:bf    r17.0<1>:f       {F@4}
        mad (8|M0)               r36.0<1>:f    acc0.0<1;0>:f     r96.0<1;0>:bf     r16.0<1>:f       {F@4}
        mad (8|M0)               r37.0<1>:f    acc1.0<1;0>:f     r104.0<1;0>:bf    r16.0<1>:f       {F@4}
        mad (8|M0)               r38.0<1>:f    acc2.0<1;0>:f     r112.0<1;0>:bf    r16.0<1>:f       {F@4}
        mad (8|M0)               r39.0<1>:f    acc3.0<1;0>:f     r120.0<1;0>:bf    r16.0<1>:f       {F@4}
// Column 1, row A then row B, each added to its head sums.
        mul (8|M0)               acc0.0<1>:f   r67.0<1;1,0>:bf   r22.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r75.0<1;1,0>:bf   r22.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r83.0<1;1,0>:bf   r22.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r91.0<1;1,0>:bf   r22.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r67.8<1;0>:bf     r23.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r75.8<1;0>:bf     r23.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r83.8<1;0>:bf     r23.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r91.8<1;0>:bf     r23.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.8<1;0>:bf     r21.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.8<1;0>:bf     r21.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r82.8<1;0>:bf     r21.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r90.8<1;0>:bf     r21.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:bf     r20.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:bf     r20.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:bf     r20.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r90.0<1;0>:bf     r20.0<1>:f       {F@4}
        add (8|M0)               r32.0<1>:f    r32.0<1;1,0>:f    acc0.0<1;1,0>:f     {F@4}
        add (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    acc1.0<1;1,0>:f     {F@4}
        add (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    acc2.0<1;1,0>:f     {F@4}
        add (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    acc3.0<1;1,0>:f     {F@4}
        mul (8|M0)               acc0.0<1>:f   r99.0<1;1,0>:bf   r22.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r107.0<1;1,0>:bf  r22.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r115.0<1;1,0>:bf  r22.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r123.0<1;1,0>:bf  r22.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r99.8<1;0>:bf     r23.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r107.8<1;0>:bf    r23.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r115.8<1;0>:bf    r23.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r123.8<1;0>:bf    r23.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.8<1;0>:bf     r21.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r106.8<1;0>:bf    r21.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r114.8<1;0>:bf    r21.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r122.8<1;0>:bf    r21.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:bf     r20.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r106.0<1;0>:bf    r20.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r114.0<1;0>:bf    r20.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r122.0<1;0>:bf    r20.0<1>:f       {F@4}
        add (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    acc0.0<1;1,0>:f     {F@4}
        add (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    acc1.0<1;1,0>:f     {F@4}
        add (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    acc2.0<1;1,0>:f     {F@4}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    acc3.0<1;1,0>:f     {F@4}
// Column 2.
        mul (8|M0)               acc0.0<1>:f   r69.0<1;1,0>:bf   r26.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r77.0<1;1,0>:bf   r26.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r85.0<1;1,0>:bf   r26.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r93.0<1;1,0>:bf   r26.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.8<1;0>:bf     r27.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r77.8<1;0>:bf     r27.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r85.8<1;0>:bf     r27.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r93.8<1;0>:bf     r27.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.8<1;0>:bf     r25.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.8<1;0>:bf     r25.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r84.8<1;0>:bf     r25.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r92.8<1;0>:bf     r25.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:bf     r24.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:bf     r24.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r84.0<1;0>:bf     r24.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r92.0<1;0>:bf     r24.0<1>:f       {F@4}
        add (8|M0)               r32.0<1>:f    r32.0<1;1,0>:f    acc0.0<1;1,0>:f     {F@4}
        add (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    acc1.0<1;1,0>:f     {F@4}
        add (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    acc2.0<1;1,0>:f     {F@4}
        add (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    acc3.0<1;1,0>:f     {F@4}
        mul (8|M0)               acc0.0<1>:f   r101.0<1;1,0>:bf  r26.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r109.0<1;1,0>:bf  r26.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r117.0<1;1,0>:bf  r26.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r125.0<1;1,0>:bf  r26.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.8<1;0>:bf    r27.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r109.8<1;0>:bf    r27.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r117.8<1;0>:bf    r27.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r125.8<1;0>:bf    r27.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.8<1;0>:bf    r25.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r108.8<1;0>:bf    r25.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r116.8<1;0>:bf    r25.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r124.8<1;0>:bf    r25.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:bf    r24.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r108.0<1;0>:bf    r24.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r116.0<1;0>:bf    r24.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r124.0<1;0>:bf    r24.0<1>:f       {F@4}
        add (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    acc0.0<1;1,0>:f     {F@4}
        add (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    acc1.0<1;1,0>:f     {F@4}
        add (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    acc2.0<1;1,0>:f     {F@4}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    acc3.0<1;1,0>:f     {F@4}
// Column 3.
        mul (8|M0)               acc0.0<1>:f   r71.0<1;1,0>:bf   r30.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r79.0<1;1,0>:bf   r30.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r87.0<1;1,0>:bf   r30.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r95.0<1;1,0>:bf   r30.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.8<1;0>:bf     r31.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r79.8<1;0>:bf     r31.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r87.8<1;0>:bf     r31.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r95.8<1;0>:bf     r31.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.8<1;0>:bf     r29.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.8<1;0>:bf     r29.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r86.8<1;0>:bf     r29.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r94.8<1;0>:bf     r29.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:bf     r28.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:bf     r28.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:bf     r28.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r94.0<1;0>:bf     r28.0<1>:f       {F@4}
        add (8|M0)               r32.0<1>:f    r32.0<1;1,0>:f    acc0.0<1;1,0>:f     {F@4}
        add (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    acc1.0<1;1,0>:f     {F@4}
        add (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    acc2.0<1;1,0>:f     {F@4}
        add (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    acc3.0<1;1,0>:f     {F@4}
        mul (8|M0)               acc0.0<1>:f   r103.0<1;1,0>:bf  r30.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r111.0<1;1,0>:bf  r30.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r119.0<1;1,0>:bf  r30.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r127.0<1;1,0>:bf  r30.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.8<1;0>:bf    r31.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r111.8<1;0>:bf    r31.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r119.8<1;0>:bf    r31.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r127.8<1;0>:bf    r31.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.8<1;0>:bf    r29.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r110.8<1;0>:bf    r29.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r118.8<1;0>:bf    r29.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r126.8<1;0>:bf    r29.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:bf    r28.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r110.0<1;0>:bf    r28.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r118.0<1;0>:bf    r28.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r126.0<1;0>:bf    r28.0<1>:f       {F@4}
        add (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    acc0.0<1;1,0>:f     {F@4}
        add (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    acc1.0<1;1,0>:f     {F@4}
        add (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    acc2.0<1;1,0>:f     {F@4}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    acc3.0<1;1,0>:f     {F@4}
// Each head's subgroup sum, ((l0 + l4) + (l2 + l6)) + ((l1 + l5) + (l3 + l7)), the eight transposed: r50 lane j = sum j.
(W)     mov (8|M0)               r40.0<1>:ud   r32.0<8;4,1>:ud                     {F@1}
(W)     mov (8|M0)               r41.0<1>:ud   r32.4<8;4,1>:ud                     {F@1}
(W)     mov (8|M0)               r42.0<1>:ud   r34.0<8;4,1>:ud                     {F@1}
(W)     mov (8|M0)               r43.0<1>:ud   r34.4<8;4,1>:ud                     {F@1}
(W)     mov (8|M0)               r44.0<1>:ud   r36.0<8;4,1>:ud                     {F@1}
(W)     mov (8|M0)               r45.0<1>:ud   r36.4<8;4,1>:ud                     {F@1}
(W)     mov (8|M0)               r46.0<1>:ud   r38.0<8;4,1>:ud                     {F@1}
(W)     mov (8|M0)               r47.0<1>:ud   r38.4<8;4,1>:ud                     {F@1}
(W)     add (8|M0)               r48.0<1>:f    r40.0<1;1,0>:f    r41.0<1;1,0>:f      {I@7}
(W)     add (8|M0)               r49.0<1>:f    r42.0<1;1,0>:f    r43.0<1;1,0>:f      {I@5}
(W)     add (8|M0)               r50.0<1>:f    r44.0<1;1,0>:f    r45.0<1;1,0>:f      {I@3}
(W)     add (8|M0)               r51.0<1>:f    r46.0<1;1,0>:f    r47.0<1;1,0>:f      {I@1}
(W)     mov (8|M0)               r40.0<1>:ud   r48.0<4;2,1>:ud                     {F@3}
(W)     mov (8|M0)               r41.0<1>:ud   r48.2<4;2,1>:ud                     {F@3}
(W)     mov (8|M0)               r42.0<1>:ud   r50.0<4;2,1>:ud                     {F@1}
(W)     mov (8|M0)               r43.0<1>:ud   r50.2<4;2,1>:ud                     {F@1}
(W)     add (8|M0)               r44.0<1>:f    r40.0<1;1,0>:f    r41.0<1;1,0>:f      {I@3}
(W)     add (8|M0)               r45.0<1>:f    r42.0<1;1,0>:f    r43.0<1;1,0>:f      {I@1}
(W)     mov (8|M0)               r46.0<1>:ud   r44.0<2;1,0>:ud                     {F@1}
(W)     mov (8|M0)               r47.0<1>:ud   r44.1<2;1,0>:ud                     {F@1}
(W)     add (8|M0)               r50.0<1>:f    r46.0<1;1,0>:f    r47.0<1;1,0>:f      {I@1}
// score = max(h0, 0) + max(h1, 0) + max(h2, 0) + max(h3, 0) + 0.0 (the last 0.0 gives +0 where every head is -0).
(W)     sel (8|M0)    (ge)f1.0   r51.0<1>:f    r50.0<1;1,0>:f    0.0:f              {F@1}
(W)     add (1|M0)               r6.0<1>:f     r51.0<0;1,0>:f    r51.1<0;1,0>:f     {F@1}
(W)     add (1|M0)               r7.0<1>:f     r51.4<0;1,0>:f    r51.5<0;1,0>:f     {F@2}
(W)     add (1|M0)               r6.0<1>:f     r6.0<0;1,0>:f     r51.2<0;1,0>:f     {F@2}
(W)     add (1|M0)               r7.0<1>:f     r7.0<0;1,0>:f     r51.6<0;1,0>:f     {F@2}
(W)     add (1|M0)               r6.0<1>:f     r6.0<0;1,0>:f     r51.3<0;1,0>:f     {F@2}
(W)     add (1|M0)               r7.0<1>:f     r7.0<0;1,0>:f     r51.7<0;1,0>:f     {F@2}
(W)     add (1|M0)               r6.0<1>:f     r6.0<0;1,0>:f     0.0:f              {F@2}
(W)     add (1|M0)               r7.0<1>:f     r7.0<0;1,0>:f     0.0:f              {F@2}
// The two scores into lane b & 3 of the row's four.
(W)     shl (1|M0)               r5.6<1>:d     r5.6<0;1,0>:d     2:w                 {A@1}
(W)     add (1|M0)               a0.2<1>:uw    r5.12<0;1,0>:uw   1664:uw             {A@1}
(W)     add (1|M0)               a0.3<1>:uw    r5.12<0;1,0>:uw   1696:uw             {A@1}
(W)     mov (1|M0)               r[a0.2]<1>:f  r6.0<0;1,0>:f                         {A@1}
(W)     mov (1|M0)               r[a0.3]<1>:f  r7.0<0;1,0>:f                         {A@1}
// b + 1 is not next: this was the chunk's last block, so its scores go out, each lane whose block its row sees.
(W)     add (1|M0)               r5.6<1>:d     r4.6<0;1,0>:d     1:w                 {A@1}
(W)     cmp (8|M0)    (ne)f1.1   null<1>:ud    r5.5<0;1,0>:ud    r5.6<0;1,0>:ud      {A@1}
(W&f1.1) sel (1|M0)              r58.0<1>:ud   r4.3<0;1,0>:ud    0x0:ud              {A@1}
(W&f1.1) sel (1|M0)              r58.1<1>:ud   r4.4<0;1,0>:ud    0x0:ud              {A@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r57.0<1;1,0>:ud   r58.0<0;1,0>:ud     {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r57.0<1;1,0>:ud   r58.1<0;1,0>:ud     {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                         {A@1}
(W&f0.1) send.ugm (8|M0)         null     r54     r52:1   a0.0        0x22000504           {ExBSO,A@1,$10} // store.ugm.d32.a32.bss[a0.0]
(W&f1.0) send.ugm (8|M0)         null     r55     r53:1   a0.0        0x22000504           {ExBSO,A@1,$11}
(W)     sync.nop                             null                             {$10.src}
(W)     sync.nop                             null                             {$11.src}
// The chunk is done: the next one's addresses and lane blocks.
(W&f1.1) add (8|M0)              r54.0<1>:d    r54.0<1;1,0>:d    r5.3<0;1,0>:d       {A@1}
(W&f1.1) add (8|M0)              r55.0<1>:d    r55.0<1;1,0>:d    r5.3<0;1,0>:d       {A@1}
(W&f1.1) add (8|M0)              r57.0<1>:d    r57.0<1;1,0>:d    r4.7<0;1,0>:d       {A@1}
// b = the next block; loop while it is below the larger visible.
(W)     mov (1|M0)               r4.6<1>:d     r5.5<0;1,0>:d                         {A@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r4.6<0;1,0>:ud    r4.5<0;1,0>:ud      {I@1}
(f0.1)  goto.b (8|M0)                        Lexit                 Lloop
Lexit:
        join (8|M0)                          Lend
Lend:
(W)     mov (8|M0)               r127.0<1>:ud  r15.0<1;1,0>:ud                    {A@1}
(W)     sync.nop                             null                             {A@1}
// send: end of thread (EOT).
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Padding after the end of the kernel: never executed.
L16272:
(W)     mov (16|M0)              null<1>:ud    0xCE555898:ud
(W)     mov (16|M0)              null<1>:ud    0xD204B7F:ud
(W)     mov (16|M0)              null<1>:ud    0x0:ud
(W)     mov (16|M0)              null<1>:ud    0x1:ud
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
        illegal
