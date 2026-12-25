// greedy, one thread a tile of 1,024 logits (group size 8). mode 0: the tile's best (id, bits) to partials[row][tile]; mode 1: the row's
// choice to result[row * 16]. tiles is always ceil(vocab / 1024), so it is worked out from vocab and the arguments past byte 31 are not loaded.
// Two chains of 16 lanes, strictly greater wins, so a lane keeps its lowest id; the lanes are ordered by integer keys at the end.
// f1.0 and f1.1 stay set while every value is <= FLT_MAX: a NaN or +inf clears its lane for good.
// Neighbouring groups run as a pair, so every jump depends only on vocab and mode. A block past the tile's end reads block 0 again instead:
// equal values never win, so it changes nothing.
// r1 logits.0-1 partials.2-3 result.4-5 vocab.6 mode.7. r2 tile.0 row.1 tiles.2. r50-53 best, r54-57 ids, r16-47 data.
L0:
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    r0.1<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r2.1<1>:ud    r0.6<0;1,0>:ud
(W)     add (1|M0)               r2.2<1>:ud    r1.6<0;1,0>:ud    1023:uw
(W)     shr (1|M0)               r2.2<1>:ud    r2.2<0;1,0>:ud    10:uw                 {I@1}
(W)     mov (1|M0)               r3.0<1>:ud    0x7F7FFFFF:ud
(W)     mov (8|M0)               r4.0<1>:uw    0x76543210:uv
(W)     add (8|M0)               r4.8<1>:uw    r4.0<1;1,0>:uw    8:uw                  {I@1,Compacted}
(W)     mov (16|M0)              r50.0<1>:ud   0xFF800000:ud
(W)     mov (16|M0)              r52.0<1>:ud   0xFF800000:ud
(W)     mov (16|M0)              r54.0<1>:ud   0xFFFFFFFF:ud
(W)     mov (16|M0)              r56.0<1>:ud   0xFFFFFFFF:ud
(W)     mov (1|M0)               f1.0<1>:ud    0xFFFFFFFF:ud
(W)     mov (4|M0)               r6.0<1>:uw    0x3210:uv
(W)     shl (4|M0)               r6.0<1>:ud    r6.0<4;4,1>:uw    8:uw                  {I@1}
// r6.0-3: byte offsets of the next four blocks.
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r1.7<0;1,0>:ud    0:uw
(W&f0.0) jmpi                                LMerge

// Scan. r5.0 first id of the tile, r5.1 logits in it, r5.2 bytes of its whole blocks.
(W)     shl (1|M0)               r5.0<1>:ud    r2.0<0;1,0>:ud    10:uw                 {A@1}
(W)     add (1|M0)               r5.1<1>:d     r1.6<0;1,0>:d     -r5.0<0;1,0>:d        {I@1}
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r5.1<0;1,0>:ud    1024:uw               {I@1}
(W)     shr (1|M0)               r5.2<1>:ud    r5.1<0;1,0>:ud    6:uw                  {I@1}
(W)     shl (1|M0)               r5.2<1>:ud    r5.2<0;1,0>:ud    8:uw                  {I@1}
// r10: the row's first logit; r9: the tile's.
(W)     mul (1|M0)               r5.4<1>:ud    r1.6<0;1,0>:ud    r2.2<0;1,0>:uw        {I@6}
(W)     shl (1|M0)               r5.5<1>:ud    r5.4<0;1,0>:ud    2:uw                  {I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r5.4<0;1,0>:ud    30:uw                 {I@2}
(W)     addc (1|M0)              r10.0<1>:ud   r1.0<0;1,0>:ud    r5.5<0;1,0>:ud        {AccWrEn,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                        {I@1,Compacted}
(W)     add3 (1|M0)              r10.1<1>:ud   r11.0<0;0>:ud     r5.6<0;0>:ud     r1.1<0>:ud  {I@1}
(W)     shl (1|M0)               r5.5<1>:ud    r5.0<0;1,0>:ud    2:uw                  {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r10.0<0;1,0>:ud   r5.5<0;1,0>:ud        {AccWrEn,I@1}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                        {I@1,Compacted}
(W)     add (1|M0)               r9.1<1>:ud    r11.0<0;1,0>:ud   r10.1<0;1,0>:ud       {I@1}
(W)     mov (1|M0)               r5.3<1>:ud    r5.0<0;1,0>:ud
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r1.6<0;1,0>:ud    64:uw
(W&f0.0) jmpi                                LTail
// A tile without a whole block reads the row's first block, which exists, and forgets it after the loop.
(W)     cmp (2|M0)    (eq)f0.0   null<1>:ud    r5.2<0;1,0>:ud    0:uw
(W&f0.0) sel (2|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r9.0<1;1,0>:ud        {A@1}
(W)     mov (8|M0)               r14.0<1>:uw   0x76543210:uv
(W)     shl (8|M0)               r14.0<1>:uw   r14.0<1;1,0>:uw   5:uw                  {I@1,Compacted}
// Four blocks a turn, four turns. r5.3: id of the turn's first logit; r13.j: id of its step j.
LScan:
(W)     cmp (4|M0)    (lt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    r5.2<0;1,0>:ud        {A@1}
(W&f0.0) sel (4|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    0:uw                  {A@1}
(W)     addc (4|M0)              r7.0<1>:ud    r7.0<1;1,0>:ud    r12.0<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (4|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                        {I@1}
(W)     add (4|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    r12.1<0;1,0>:ud       {I@1}
(W)     mov (1|M0)               r58.0<1>:ud   r7.0<0;1,0>:ud
(W)     mov (1|M0)               r59.0<1>:ud   r7.1<0;1,0>:ud
(W)     mov (1|M0)               r60.0<1>:ud   r7.2<0;1,0>:ud
(W)     mov (1|M0)               r61.0<1>:ud   r7.3<0;1,0>:ud
(W)     mov (1|M0)               r58.1<1>:ud   r8.0<0;1,0>:ud                          {I@5}
(W)     mov (1|M0)               r59.1<1>:ud   r8.1<0;1,0>:ud
(W)     mov (1|M0)               r60.1<1>:ud   r8.2<0;1,0>:ud
(W)     mov (1|M0)               r61.1<1>:ud   r8.3<0;1,0>:ud
(W)     send.ugm (1|M0)          r16      r58     null:0  0x0            0x0280F580           {A@1,$1} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0)          r24      r59     null:0  0x0            0x0280F580           {A@1,$2}
(W)     send.ugm (1|M0)          r32      r60     null:0  0x0            0x0280F580           {A@1,$3}
(W)     send.ugm (1|M0)          r40      r61     null:0  0x0            0x0280F580           {A@1,$4}
(W)     add (8|M0)               r13.0<1>:ud   r5.3<0;1,0>:ud    r14.0<1;1,0>:uw       {A@1}
        sync.nop                             null                             {$1.dst,Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r16.0<1;1,0>:f    r50.0<1;1,0>:f        {A@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r18.0<1;1,0>:f    r52.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r50.0<1>:f    r16.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r13.0<0;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r18.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r13.0<0;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r16.0<1;1,0>:f    r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r18.0<1;1,0>:f    r3.0<0;1,0>:f
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r20.0<1;1,0>:f    r50.0<1;1,0>:f        {F@6}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r22.0<1;1,0>:f    r52.0<1;1,0>:f        {F@5}
(W&f0.0) mov (16|M0)             r50.0<1>:f    r20.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r13.1<0;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r22.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r13.1<0;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r20.0<1;1,0>:f    r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r22.0<1;1,0>:f    r3.0<0;1,0>:f
        sync.nop                             null                             {$2.dst,Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r24.0<1;1,0>:f    r50.0<1;1,0>:f        {F@6}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r26.0<1;1,0>:f    r52.0<1;1,0>:f        {F@5}
(W&f0.0) mov (16|M0)             r50.0<1>:f    r24.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r13.2<0;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r26.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r13.2<0;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r24.0<1;1,0>:f    r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r26.0<1;1,0>:f    r3.0<0;1,0>:f
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r28.0<1;1,0>:f    r50.0<1;1,0>:f        {F@6}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r30.0<1;1,0>:f    r52.0<1;1,0>:f        {F@5}
(W&f0.0) mov (16|M0)             r50.0<1>:f    r28.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r13.3<0;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r30.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r13.3<0;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r28.0<1;1,0>:f    r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r30.0<1;1,0>:f    r3.0<0;1,0>:f
        sync.nop                             null                             {$3.dst,Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r32.0<1;1,0>:f    r50.0<1;1,0>:f        {F@6}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r34.0<1;1,0>:f    r52.0<1;1,0>:f        {F@5}
(W&f0.0) mov (16|M0)             r50.0<1>:f    r32.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r13.4<0;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r34.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r13.4<0;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r32.0<1;1,0>:f    r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r34.0<1;1,0>:f    r3.0<0;1,0>:f
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r36.0<1;1,0>:f    r50.0<1;1,0>:f        {F@6}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r38.0<1;1,0>:f    r52.0<1;1,0>:f        {F@5}
(W&f0.0) mov (16|M0)             r50.0<1>:f    r36.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r13.5<0;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r38.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r13.5<0;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r36.0<1;1,0>:f    r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r38.0<1;1,0>:f    r3.0<0;1,0>:f
        sync.nop                             null                             {$4.dst,Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r40.0<1;1,0>:f    r50.0<1;1,0>:f        {F@6}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r42.0<1;1,0>:f    r52.0<1;1,0>:f        {F@5}
(W&f0.0) mov (16|M0)             r50.0<1>:f    r40.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r13.6<0;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r42.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r13.6<0;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r40.0<1;1,0>:f    r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r42.0<1;1,0>:f    r3.0<0;1,0>:f
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r44.0<1;1,0>:f    r50.0<1;1,0>:f        {F@6}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r46.0<1;1,0>:f    r52.0<1;1,0>:f        {F@5}
(W&f0.0) mov (16|M0)             r50.0<1>:f    r44.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r13.7<0;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r46.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r13.7<0;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r44.0<1;1,0>:f    r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r46.0<1;1,0>:f    r3.0<0;1,0>:f
(W)     add (1|M0)               r5.3<1>:ud    r5.3<0;1,0>:ud    256:uw                {A@1}
(W)     add (4|M0)               r6.0<1>:ud    r6.0<1;1,0>:ud    1024:uw
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r6.0<0;1,0>:ud    4096:uw               {A@1}
(W&f0.0) jmpi                                LScan
// A tile without a whole block starts over.
(W)     cmp (16|M0)   (eq)f0.0   null<1>:ud    r5.2<0;1,0>:ud    0:uw                  {A@1}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:ud    r5.2<0;1,0>:ud    0:uw
(W&f0.0) mov (16|M0)             r50.0<1>:ud   0xFF800000:ud                           {A@1}
(W&f0.1) mov (16|M0)             r52.0<1>:ud   0xFF800000:ud
(W&f0.0) mov (16|M0)             r54.0<1>:ud   0xFFFFFFFF:ud
(W&f0.1) mov (16|M0)             r56.0<1>:ud   0xFFFFFFFF:ud
(W&f0.0) mov (1|M0)              f1.0<1>:ud    0xFFFFFFFF:ud                           {A@1}
LTail:
// The last vocab % 64 logits, eight at a time. Lanes past the tile's end hold -inf; so do all lanes of the other tiles.
(W)     and (1|M0)               r5.7<1>:ud    r1.6<0;1,0>:ud    63:uw                 {A@1}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r5.7<0;1,0>:ud    0:uw                  {A@1}
(W&f0.0) jmpi                                LLanes
(W)     shr (1|M0)               r5.3<1>:ud    r5.2<0;1,0>:ud    2:uw                  {A@1}
LTailLoop:
(W)     add (8|M0)               r15.0<1>:ud   r5.3<0;1,0>:ud    r4.0<1;1,0>:uw        {A@1}
(W)     shl (8|M0)               r16.0<1>:ud   r15.0<1;1,0>:ud   2:uw                  {A@1}
(W)     addc (8|M0)              r17.0<1>:ud   r16.0<1;1,0>:ud   r9.0<0;1,0>:ud        {AccWrEn,A@1}
(W)     mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                        {A@1,Compacted}
(W)     add (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   r9.1<0;1,0>:ud        {A@1,Compacted}
(W)     mov (8|M0)               r20.0<2>:ud   r17.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r20.1<2>:ud   r18.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r19.0<1>:ud   0xFF800000:ud
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r15.0<1;1,0>:ud   r5.1<0;1,0>:ud        {A@1}
(W&f0.0) send.ugm (8|M0)         r19      r20     null:0  0x0            0x04100580           {A@1,$5} // load.ugm.d32.a64
        sync.nop                             null                             {$5.dst,Compacted}
(W)     add (1|M0)               r5.4<1>:ud    r5.0<0;1,0>:ud    r5.3<0;1,0>:ud        {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r19.0<1;1,0>:f    r50.0<1;1,0>:f        {A@1}
(W&f0.0) mov (8|M0)              r50.0<1>:f    r19.0<1;1,0>:f                          {A@1}
(W&f0.0) mov (8|M0)              r54.0<1>:f    r5.4<0;1,0>:f
(W&f1.0) cmp (8|M0)   (le)f1.0   null<1>:f     r19.0<1;1,0>:f    r3.0<0;1,0>:f
(W)     add (1|M0)               r5.3<1>:ud    r5.3<0;1,0>:ud    8:uw                  {A@1}
(W)     add (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     -8:w
(W)     cmp (1|M0)    (gt)f0.0   null<1>:d     r5.7<0;1,0>:d     0:w                   {A@1}
(W&f0.0) jmpi                                LTailLoop
LLanes:
// Add the lane to every id that was set.
(W)     cmp (16|M0)   (ne)f0.0   null<1>:d     r54.0<1;1,0>:d    -1:w                  {A@1}
(W)     cmp (16|M0)   (ne)f0.1   null<1>:d     r56.0<1;1,0>:d    -1:w
(W)     add (16|M0)              r5.0<1>:uw    r4.0<1;1,0>:uw    16:uw                 {A@1,Compacted}
(W&f0.0) add (16|M0)             r54.0<1>:ud   r54.0<1;1,0>:ud   r4.0<1;1,0>:uw        {A@1}
(W&f0.1) add (16|M0)             r56.0<1>:ud   r56.0<1;1,0>:ud   r5.0<1;1,0>:uw
(W)     jmpi                                 LReduce

LMerge:
// The row's partials: r9 their address, r5.2 bytes of whole blocks (32 pairs), r5.1 pairs.
(W)     mul (1|M0)               r5.4<1>:ud    r2.2<0;1,0>:ud    r2.2<0;1,0>:uw        {A@1}
(W)     shl (1|M0)               r5.5<1>:ud    r5.4<0;1,0>:ud    3:uw                  {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r1.2<0;1,0>:ud    r5.5<0;1,0>:ud        {AccWrEn,I@1}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                        {I@1,Compacted}
(W)     add (1|M0)               r9.1<1>:ud    r11.0<0;1,0>:ud   r1.3<0;1,0>:ud        {I@1}
(W)     shr (1|M0)               r5.2<1>:ud    r2.2<0;1,0>:ud    5:uw
(W)     shl (1|M0)               r5.2<1>:ud    r5.2<0;1,0>:ud    8:uw                  {I@1}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r5.2<0;1,0>:ud    0:uw                  {I@1}
(W&f0.0) jmpi                                LPairs
LMergeLoop:
(W)     cmp (4|M0)    (lt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    r5.2<0;1,0>:ud        {A@1}
(W&f0.0) sel (4|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    0:uw                  {A@1}
(W)     addc (4|M0)              r7.0<1>:ud    r7.0<1;1,0>:ud    r9.0<0;1,0>:ud        {AccWrEn,A@1}
(W)     mov (4|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                        {I@1}
(W)     add (4|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    r9.1<0;1,0>:ud        {I@1}
(W)     mov (1|M0)               r58.0<1>:ud   r7.0<0;1,0>:ud
(W)     mov (1|M0)               r59.0<1>:ud   r7.1<0;1,0>:ud
(W)     mov (1|M0)               r60.0<1>:ud   r7.2<0;1,0>:ud
(W)     mov (1|M0)               r61.0<1>:ud   r7.3<0;1,0>:ud
(W)     mov (1|M0)               r58.1<1>:ud   r8.0<0;1,0>:ud                          {I@5}
(W)     mov (1|M0)               r59.1<1>:ud   r8.1<0;1,0>:ud
(W)     mov (1|M0)               r60.1<1>:ud   r8.2<0;1,0>:ud
(W)     mov (1|M0)               r61.1<1>:ud   r8.3<0;1,0>:ud
(W)     send.ugm (1|M0)          r16      r58     null:0  0x0            0x0280F580           {A@1,$1}
(W)     send.ugm (1|M0)          r24      r59     null:0  0x0            0x0280F580           {A@1,$2}
(W)     send.ugm (1|M0)          r32      r60     null:0  0x0            0x0280F580           {A@1,$3}
(W)     send.ugm (1|M0)          r40      r61     null:0  0x0            0x0280F580           {A@1,$4}
        sync.nop                             null                             {$1.dst,Compacted}
(W)     mov (8|M0)               r80.0<1>:ud   r16.0<2;1,0>:ud
(W)     mov (8|M0)               r81.0<1>:ud   r18.0<2;1,0>:ud
(W)     mov (8|M0)               r82.0<1>:ud   r20.0<2;1,0>:ud
(W)     mov (8|M0)               r83.0<1>:ud   r22.0<2;1,0>:ud
(W)     mov (8|M0)               r84.0<1>:ud   r16.1<2;1,0>:ud
(W)     mov (8|M0)               r85.0<1>:ud   r18.1<2;1,0>:ud
(W)     mov (8|M0)               r86.0<1>:ud   r20.1<2;1,0>:ud
(W)     mov (8|M0)               r87.0<1>:ud   r22.1<2;1,0>:ud
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r84.0<1;1,0>:f    r50.0<1;1,0>:f        {A@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r86.0<1;1,0>:f    r52.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r50.0<1>:f    r84.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r80.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r86.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r82.0<1;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r84.0<1;1,0>:f    r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r86.0<1;1,0>:f    r3.0<0;1,0>:f
        sync.nop                             null                             {$2.dst,Compacted}
(W)     mov (8|M0)               r80.0<1>:ud   r24.0<2;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r81.0<1>:ud   r26.0<2;1,0>:ud
(W)     mov (8|M0)               r82.0<1>:ud   r28.0<2;1,0>:ud
(W)     mov (8|M0)               r83.0<1>:ud   r30.0<2;1,0>:ud
(W)     mov (8|M0)               r84.0<1>:ud   r24.1<2;1,0>:ud
(W)     mov (8|M0)               r85.0<1>:ud   r26.1<2;1,0>:ud
(W)     mov (8|M0)               r86.0<1>:ud   r28.1<2;1,0>:ud
(W)     mov (8|M0)               r87.0<1>:ud   r30.1<2;1,0>:ud
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r84.0<1;1,0>:f    r50.0<1;1,0>:f        {A@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r86.0<1;1,0>:f    r52.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r50.0<1>:f    r84.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r80.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r86.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r82.0<1;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r84.0<1;1,0>:f    r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r86.0<1;1,0>:f    r3.0<0;1,0>:f
        sync.nop                             null                             {$3.dst,Compacted}
(W)     mov (8|M0)               r80.0<1>:ud   r32.0<2;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r81.0<1>:ud   r34.0<2;1,0>:ud
(W)     mov (8|M0)               r82.0<1>:ud   r36.0<2;1,0>:ud
(W)     mov (8|M0)               r83.0<1>:ud   r38.0<2;1,0>:ud
(W)     mov (8|M0)               r84.0<1>:ud   r32.1<2;1,0>:ud
(W)     mov (8|M0)               r85.0<1>:ud   r34.1<2;1,0>:ud
(W)     mov (8|M0)               r86.0<1>:ud   r36.1<2;1,0>:ud
(W)     mov (8|M0)               r87.0<1>:ud   r38.1<2;1,0>:ud
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r84.0<1;1,0>:f    r50.0<1;1,0>:f        {A@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r86.0<1;1,0>:f    r52.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r50.0<1>:f    r84.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r80.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r86.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r82.0<1;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r84.0<1;1,0>:f    r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r86.0<1;1,0>:f    r3.0<0;1,0>:f
        sync.nop                             null                             {$4.dst,Compacted}
(W)     mov (8|M0)               r80.0<1>:ud   r40.0<2;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r81.0<1>:ud   r42.0<2;1,0>:ud
(W)     mov (8|M0)               r82.0<1>:ud   r44.0<2;1,0>:ud
(W)     mov (8|M0)               r83.0<1>:ud   r46.0<2;1,0>:ud
(W)     mov (8|M0)               r84.0<1>:ud   r40.1<2;1,0>:ud
(W)     mov (8|M0)               r85.0<1>:ud   r42.1<2;1,0>:ud
(W)     mov (8|M0)               r86.0<1>:ud   r44.1<2;1,0>:ud
(W)     mov (8|M0)               r87.0<1>:ud   r46.1<2;1,0>:ud
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r84.0<1;1,0>:f    r50.0<1;1,0>:f        {A@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r86.0<1;1,0>:f    r52.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r50.0<1>:f    r84.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r80.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r86.0<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r82.0<1;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r84.0<1;1,0>:f    r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r86.0<1;1,0>:f    r3.0<0;1,0>:f
(W)     add (4|M0)               r6.0<1>:ud    r6.0<1;1,0>:ud    1024:uw               {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r6.0<0;1,0>:ud    r5.2<0;1,0>:ud        {A@1}
(W&f0.0) jmpi                                LMergeLoop
LPairs:
// The last tiles % 32 pairs, eight at a time, the loads together. Lanes past the end hold (-1, -inf).
(W)     and (1|M0)               r5.7<1>:ud    r2.2<0;1,0>:ud    31:uw                 {A@1}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r5.7<0;1,0>:ud    0:uw                  {A@1}
(W&f0.0) jmpi                                LReduce
(W)     addc (1|M0)              r10.0<1>:ud   r9.0<0;1,0>:ud    r5.2<0;1,0>:ud        {AccWrEn,A@1}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                        {A@1,Compacted}
(W)     add (1|M0)               r10.1<1>:ud   r11.0<0;1,0>:ud   r9.1<0;1,0>:ud        {A@1}
(W)     shl (16|M0)              r60.0<1>:ud   r4.0<1;1,0>:uw    3:uw                  {A@1}
(W)     add (16|M0)              r62.0<1>:ud   r60.0<1;1,0>:ud   128:uw                {A@1}
(W)     addc (8|M0)              r64.0<1>:ud   r60.0<1;1,0>:ud   r10.0<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (8|M0)               r68.0<1>:ud   acc0.0<1;1,0>:ud                        {A@1,Compacted}
(W)     addc (8|M0)              r65.0<1>:ud   r61.0<1;1,0>:ud   r10.0<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (8|M0)               r69.0<1>:ud   acc0.0<1;1,0>:ud                        {A@1,Compacted}
(W)     addc (8|M0)              r66.0<1>:ud   r62.0<1;1,0>:ud   r10.0<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (8|M0)               r70.0<1>:ud   acc0.0<1;1,0>:ud                        {A@1,Compacted}
(W)     addc (8|M0)              r67.0<1>:ud   r63.0<1;1,0>:ud   r10.0<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (8|M0)               r71.0<1>:ud   acc0.0<1;1,0>:ud                        {A@1,Compacted}
(W)     add (16|M0)              r68.0<1>:ud   r68.0<1;1,0>:ud   r10.1<0;1,0>:ud       {A@1,Compacted}
(W)     add (16|M0)              r70.0<1>:ud   r70.0<1;1,0>:ud   r10.1<0;1,0>:ud       {A@1,Compacted}
(W)     mov (8|M0)               r72.0<2>:ud   r64.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r72.1<2>:ud   r68.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r74.0<2>:ud   r65.0<1;1,0>:ud
(W)     mov (8|M0)               r74.1<2>:ud   r69.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r76.0<2>:ud   r66.0<1;1,0>:ud
(W)     mov (8|M0)               r76.1<2>:ud   r70.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r78.0<2>:ud   r67.0<1;1,0>:ud
(W)     mov (8|M0)               r78.1<2>:ud   r71.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r80.0<1>:ud   0xFFFFFFFF:ud
(W)     mov (8|M0)               r81.0<1>:ud   0xFF800000:ud
(W)     mov (8|M0)               r82.0<1>:ud   0xFFFFFFFF:ud
(W)     mov (8|M0)               r83.0<1>:ud   0xFF800000:ud
(W)     mov (8|M0)               r84.0<1>:ud   0xFFFFFFFF:ud
(W)     mov (8|M0)               r85.0<1>:ud   0xFF800000:ud
(W)     mov (8|M0)               r86.0<1>:ud   0xFFFFFFFF:ud
(W)     mov (8|M0)               r87.0<1>:ud   0xFF800000:ud
(W)     shl (1|M0)               r5.7<1>:ud    r5.7<0;1,0>:ud    3:uw
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r60.0<1;1,0>:ud   r5.7<0;1,0>:ud        {A@1}
(W&f0.0) send.ugm (8|M0)         r80      r72     null:0  0x0            0x04201580           {A@1,$5} // load.ugm.d32x2.a64
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r61.0<1;1,0>:ud   r5.7<0;1,0>:ud        {A@1}
(W&f0.0) send.ugm (8|M0)         r82      r74     null:0  0x0            0x04201580           {A@1,$6}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r62.0<1;1,0>:ud   r5.7<0;1,0>:ud        {A@1}
(W&f0.0) send.ugm (8|M0)         r84      r76     null:0  0x0            0x04201580           {A@1,$7}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r63.0<1;1,0>:ud   r5.7<0;1,0>:ud        {A@1}
(W&f0.0) send.ugm (8|M0)         r86      r78     null:0  0x0            0x04201580           {A@1,$8}
        sync.nop                             null                             {$5.dst,Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r81.0<1;1,0>:f    r50.0<1;1,0>:f        {A@1}
(W&f0.0) mov (8|M0)              r50.0<1>:f    r81.0<1;1,0>:f
(W&f0.0) mov (8|M0)              r54.0<1>:f    r80.0<1;1,0>:f
(W&f1.0) cmp (8|M0)   (le)f1.0   null<1>:f     r81.0<1;1,0>:f    r3.0<0;1,0>:f
        sync.nop                             null                             {$6.dst,Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r83.0<1;1,0>:f    r50.0<1;1,0>:f        {F@3}
(W&f0.0) mov (8|M0)              r50.0<1>:f    r83.0<1;1,0>:f
(W&f0.0) mov (8|M0)              r54.0<1>:f    r82.0<1;1,0>:f
(W&f1.0) cmp (8|M0)   (le)f1.0   null<1>:f     r83.0<1;1,0>:f    r3.0<0;1,0>:f
        sync.nop                             null                             {$7.dst,Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r85.0<1;1,0>:f    r50.0<1;1,0>:f        {F@3}
(W&f0.0) mov (8|M0)              r50.0<1>:f    r85.0<1;1,0>:f
(W&f0.0) mov (8|M0)              r54.0<1>:f    r84.0<1;1,0>:f
(W&f1.0) cmp (8|M0)   (le)f1.0   null<1>:f     r85.0<1;1,0>:f    r3.0<0;1,0>:f
        sync.nop                             null                             {$8.dst,Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r87.0<1;1,0>:f    r50.0<1;1,0>:f        {F@3}
(W&f0.0) mov (8|M0)              r50.0<1>:f    r87.0<1;1,0>:f
(W&f0.0) mov (8|M0)              r54.0<1>:f    r86.0<1;1,0>:f
(W&f1.0) cmp (8|M0)   (le)f1.0   null<1>:f     r87.0<1;1,0>:f    r3.0<0;1,0>:f

LReduce:
// Keys r60-63: ordered like the floats, both zeros equal. Then the highest key, its lowest id (r69.0) and that id's bits (r69.1).
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r50.0<1;1,0>:d    0:w                   {A@1,Compacted}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r52.0<1;1,0>:d    0:w
(W)     or (16|M0)               r60.0<1>:ud   r50.0<1;1,0>:ud   0x80000000:ud
(W)     or (16|M0)               r62.0<1>:ud   r52.0<1;1,0>:ud   0x80000000:ud
(W&f0.0) mov (16|M0)             r60.0<1>:d    -r50.0<1;1,0>:d                         {A@1}
(W&f0.1) mov (16|M0)             r62.0<1>:d    -r52.0<1;1,0>:d                         {A@1}
(W)     sel (16|M0)   (ge)f0.0   r64.0<1>:ud   r60.0<1;1,0>:ud   r62.0<1;1,0>:ud       {A@1,Compacted}
(W)     sel (8|M0)    (ge)f0.0   r66.0<1>:ud   r64.0<1;1,0>:ud   r65.0<1;1,0>:ud       {I@1}
(W)     sel (4|M0)    (ge)f0.0   r66.0<1>:ud   r66.0<1;1,0>:ud   r66.4<1;1,0>:ud       {I@1}
(W)     sel (2|M0)    (ge)f0.0   r66.0<1>:ud   r66.0<1;1,0>:ud   r66.2<1;1,0>:ud       {I@1}
(W)     sel (1|M0)    (ge)f0.0   r66.0<1>:ud   r66.0<0;1,0>:ud   r66.1<0;1,0>:ud       {I@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:ud    r60.0<1;1,0>:ud   r66.0<0;1,0>:ud       {I@1}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:ud    r62.0<1;1,0>:ud   r66.0<0;1,0>:ud
(W&~f0.0) mov (16|M0)            r54.0<1>:ud   0xFFFFFFFF:ud
(W&~f0.1) mov (16|M0)            r56.0<1>:ud   0xFFFFFFFF:ud
(W)     sel (16|M0)   (lt)f0.0   r64.0<1>:ud   r54.0<1;1,0>:ud   r56.0<1;1,0>:ud       {I@1,Compacted}
(W)     sel (8|M0)    (lt)f0.0   r67.0<1>:ud   r64.0<1;1,0>:ud   r65.0<1;1,0>:ud       {I@1}
(W)     sel (4|M0)    (lt)f0.0   r67.0<1>:ud   r67.0<1;1,0>:ud   r67.4<1;1,0>:ud       {I@1}
(W)     sel (2|M0)    (lt)f0.0   r67.0<1>:ud   r67.0<1;1,0>:ud   r67.2<1;1,0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r69.0<1>:ud   r67.0<0;1,0>:ud   r67.1<0;1,0>:ud       {I@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:ud    r54.0<1;1,0>:ud   r69.0<0;1,0>:ud       {I@1}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:ud    r56.0<1;1,0>:ud   r69.0<0;1,0>:ud
(W&~f0.0) mov (16|M0)            r50.0<1>:ud   0:uw
(W&~f0.1) mov (16|M0)            r52.0<1>:ud   0:uw
(W)     sel (16|M0)   (ge)f0.0   r64.0<1>:ud   r50.0<1;1,0>:ud   r52.0<1;1,0>:ud       {I@1,Compacted}
(W)     sel (8|M0)    (ge)f0.0   r67.0<1>:ud   r64.0<1;1,0>:ud   r65.0<1;1,0>:ud       {I@1}
(W)     sel (4|M0)    (ge)f0.0   r67.0<1>:ud   r67.0<1;1,0>:ud   r67.4<1;1,0>:ud       {I@1}
(W)     sel (2|M0)    (ge)f0.0   r67.0<1>:ud   r67.0<1;1,0>:ud   r67.2<1;1,0>:ud       {I@1}
(W)     sel (1|M0)    (ge)f0.0   r69.1<1>:ud   r67.0<0;1,0>:ud   r67.1<0;1,0>:ud       {I@1}
// A bad logit outranks everything: (-1, +inf).
(W)     mov (1|M0)               r68.0<1>:ud   f1.0<0;1,0>:ud                          {A@1,Compacted}
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r68.0<0;1,0>:ud   0xFFFFFFFF:ud         {A@1}
(W&f0.0) mov (1|M0)              r69.0<1>:ud   0xFFFFFFFF:ud                           {A@1}
(W&f0.0) mov (1|M0)              r69.1<1>:ud   0x7F800000:ud
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r1.7<0;1,0>:ud    0:uw                  {A@1}
(W&f0.0) jmpi                                LChoice
// partials[row * tiles + tile] = (id, bits)
(W)     mul (1|M0)               r5.4<1>:ud    r2.2<0;1,0>:ud    r2.2<0;1,0>:uw        {A@1}
(W)     add (1|M0)               r5.4<1>:ud    r5.4<0;1,0>:ud    r2.0<0;1,0>:ud        {I@1}
(W)     shl (1|M0)               r5.5<1>:ud    r5.4<0;1,0>:ud    3:uw                  {I@1}
(W)     addc (1|M0)              r70.0<1>:ud   r1.2<0;1,0>:ud    r5.5<0;1,0>:ud        {AccWrEn,I@1}
(W)     mov (1|M0)               r71.0<1>:ud   acc0.0<0;1,0>:ud                        {I@1,Compacted}
(W)     add (1|M0)               r70.1<1>:ud   r71.0<0;1,0>:ud   r1.3<0;1,0>:ud        {I@1}
(W)     send.ugm (1|M0)          null     r70     r69:1   0x0            0x02009584           {A@1,$9} // store.ugm.d32x2t.a64
(W)     jmpi                                 LEnd
LChoice:
// result[row * 16] = id
(W)     shl (1|M0)               r5.5<1>:ud    r2.1<0;1,0>:ud    6:uw                  {A@1}
(W)     addc (1|M0)              r70.0<1>:ud   r1.4<0;1,0>:ud    r5.5<0;1,0>:ud        {AccWrEn,I@1}
(W)     mov (1|M0)               r71.0<1>:ud   acc0.0<0;1,0>:ud                        {I@1,Compacted}
(W)     add (1|M0)               r70.1<1>:ud   r71.0<0;1,0>:ud   r1.5<0;1,0>:ud        {I@1}
(W)     send.ugm (1|M0)          null     r70     r69:1   0x0            0x02008584           {A@1,$9} // store.ugm.d32x1t.a64
LEnd:
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                          {A@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1}
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
