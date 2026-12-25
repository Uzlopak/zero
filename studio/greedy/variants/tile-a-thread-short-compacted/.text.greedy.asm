// greedy, one thread a tile of 1,024 logits (group size 8). mode 0: the tile's best (id, bits) to partials[row][tile]; mode 1: the row's
// choice to result[row * 16]. tiles is always ceil(vocab / 1024), so it is worked out from vocab and the arguments past byte 31 are not loaded.
// Two chains of 16 lanes, strictly greater wins, so a lane keeps its lowest id; the lanes are ordered by integer keys at the end.
// f1.0 and f1.1 stay set while every value is <= FLT_MAX: a NaN or +inf clears its lane for good.
// Neighbouring groups run as a pair, so every jump depends only on vocab and mode. A block past the tile's end reads block 0 again instead:
// equal values never win, so it changes nothing. Kept short: a thread waits for code it runs for the first time.
// r1 logits.0-1 partials.2-3 result.4-5 vocab.6 mode.7. r2 tile.0 row.1 tiles.2. r50-53 best, r54-57 ids, r60-123 data.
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
(W)     shl (4|M0)               r6.0<1>:ud    r6.0<4;4,1>:uw    9:uw                  {I@1}
// r6.0-3: byte offsets of the next four blocks of 512 bytes.
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r1.7<0;1,0>:ud    0:uw
(W&f0.0) jmpi                                LMerge

// Scan. r5.0 first id of the tile, r5.1 logits in it, r5.2 bytes of its whole blocks.
(W)     shl (1|M0)               r5.0<1>:ud    r2.0<0;1,0>:ud    10:uw                 {A@1}
(W)     add (1|M0)               r5.1<1>:d     r1.6<0;1,0>:d     -r5.0<0;1,0>:d        {I@1}
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r5.1<0;1,0>:ud    1024:uw               {I@1}
(W)     shr (1|M0)               r5.2<1>:ud    r5.1<0;1,0>:ud    7:uw                  {I@1}
(W)     shl (1|M0)               r5.2<1>:ud    r5.2<0;1,0>:ud    9:uw                  {I@1}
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
(W)     add (2|M0)               r13.0<1>:ud   r5.0<0;1,0>:ud    0:uw
(W)     add (1|M0)               r13.1<1>:ud   r13.1<0;1,0>:ud   32:uw                 {I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r1.6<0;1,0>:ud    128:uw
(W&f0.0) jmpi                                LTail
// A tile without a whole block reads the row's first block, which exists, and forgets it after the loop.
(W)     cmp (2|M0)    (eq)f0.0   null<1>:ud    r5.2<0;1,0>:ud    0:uw
(W&f0.0) sel (2|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r9.0<1;1,0>:ud        {A@1}
// Four blocks a turn, two turns. r13.0-1: ids of the first logits of the next two steps of 32.
LScan:
(W)     cmp (4|M0)    (lt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    r5.2<0;1,0>:ud        {A@1}
(W&f0.0) sel (4|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    0:uw                  {A@1}
(W)     addc (4|M0)              r7.0<1>:ud    r7.0<1;1,0>:ud    r12.0<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (4|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                        {I@1}
(W)     add (4|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    r12.1<0;1,0>:ud       {I@1}
(W)     mov (1|M0)               r20.0<1>:ud   r7.0<0;1,0>:ud
(W)     mov (1|M0)               r21.0<1>:ud   r7.1<0;1,0>:ud
(W)     mov (1|M0)               r22.0<1>:ud   r7.2<0;1,0>:ud
(W)     mov (1|M0)               r23.0<1>:ud   r7.3<0;1,0>:ud
(W)     mov (1|M0)               r20.1<1>:ud   r8.0<0;1,0>:ud                          {I@5}
(W)     mov (1|M0)               r21.1<1>:ud   r8.1<0;1,0>:ud
(W)     mov (1|M0)               r22.1<1>:ud   r8.2<0;1,0>:ud
(W)     mov (1|M0)               r23.1<1>:ud   r8.3<0;1,0>:ud
(W)     send.ugm (1|M0)          r60      r20     null:0  0x0            0x0300F780           {A@1,$1} // load.ugm.d64x64t.a64
(W)     send.ugm (1|M0)          r76      r21     null:0  0x0            0x0300F780           {A@1,$2}
(W)     send.ugm (1|M0)          r92      r22     null:0  0x0            0x0300F780           {A@1,$3}
(W)     send.ugm (1|M0)          r108     r23     null:0  0x0            0x0300F780           {A@1,$4}
(W)     mov (1|M0)               a0.0<1>:uw    1920:uw
        sync.nop                             null                             {$1.dst,Compacted}
        sync.nop                             null                             {$2.dst,Compacted}
        sync.nop                             null                             {$3.dst,Compacted}
        sync.nop                             null                             {$4.dst,Compacted}
// a0.0: the next 64 logits.
LStep:
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r[a0.0]<1;1,0>:f      r50.0<1;1,0>:f    {A@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r[a0.0,64]<1;1,0>:f   r52.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r50.0<1>:f    r[a0.0]<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r13.0<0;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r[a0.0,64]<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r13.0<0;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r[a0.0]<1;1,0>:f      r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r[a0.0,64]<1;1,0>:f   r3.0<0;1,0>:f
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r[a0.0,128]<1;1,0>:f  r50.0<1;1,0>:f    {F@6}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r[a0.0,192]<1;1,0>:f  r52.0<1;1,0>:f    {F@5}
(W&f0.0) mov (16|M0)             r50.0<1>:f    r[a0.0,128]<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r13.1<0;1,0>:f
(W&f0.1) mov (16|M0)             r52.0<1>:f    r[a0.0,192]<1;1,0>:f
(W&f0.1) mov (16|M0)             r56.0<1>:f    r13.1<0;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r[a0.0,128]<1;1,0>:f  r3.0<0;1,0>:f
(W&f1.1) cmp (16|M0)  (le)f1.1   null<1>:f     r[a0.0,192]<1;1,0>:f  r3.0<0;1,0>:f
(W)     add (1|M0)               a0.0<1>:uw    a0.0<0;1,0>:uw    256:uw                {A@1}
(W)     add (2|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   64:uw                 {F@3}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:uw    a0.0<0;1,0>:uw    3968:uw               {A@1}
(W&f0.0) jmpi                                LStep
(W)     add (4|M0)               r6.0<1>:ud    r6.0<1;1,0>:ud    2048:uw               {A@1}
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
// The last vocab % 128 logits, eight at a time. Lanes past the tile's end hold -inf; so do all lanes of the other tiles.
(W)     and (1|M0)               r5.7<1>:ud    r1.6<0;1,0>:ud    127:uw                {A@1}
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
// The row's partials: r9 their address, r5.1 pairs.
(W)     mul (1|M0)               r5.4<1>:ud    r2.2<0;1,0>:ud    r2.2<0;1,0>:uw        {A@1}
(W)     shl (1|M0)               r5.5<1>:ud    r5.4<0;1,0>:ud    3:uw                  {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r1.2<0;1,0>:ud    r5.5<0;1,0>:ud        {AccWrEn,I@1}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                        {I@1,Compacted}
(W)     add (1|M0)               r9.1<1>:ud    r11.0<0;1,0>:ud   r1.3<0;1,0>:ud        {I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r2.2<0;1,0>:ud    64:uw
(W&f0.0) jmpi                                LPairs
// 64 pairs a block. The last one ends with the row and may overlap the one before: a pair seen twice changes nothing.
(W)     add (1|M0)               r5.2<1>:d     r2.2<0;1,0>:d     -64:w                 {A@1}
(W)     shl (1|M0)               r5.2<1>:ud    r5.2<0;1,0>:ud    3:uw                  {I@1}
(W)     shl (1|M0)               r5.3<1>:ud    r2.2<0;1,0>:ud    3:uw
LMergeLoop:
(W)     sel (4|M0)    (lt)f0.0   r7.0<1>:ud    r6.0<1;1,0>:ud    r5.2<0;1,0>:ud        {A@1}
(W)     addc (4|M0)              r7.0<1>:ud    r7.0<1;1,0>:ud    r9.0<0;1,0>:ud        {AccWrEn,A@1}
(W)     mov (4|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                        {I@1}
(W)     add (4|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    r9.1<0;1,0>:ud        {I@1}
(W)     mov (1|M0)               r20.0<1>:ud   r7.0<0;1,0>:ud
(W)     mov (1|M0)               r21.0<1>:ud   r7.1<0;1,0>:ud
(W)     mov (1|M0)               r22.0<1>:ud   r7.2<0;1,0>:ud
(W)     mov (1|M0)               r23.0<1>:ud   r7.3<0;1,0>:ud
(W)     mov (1|M0)               r20.1<1>:ud   r8.0<0;1,0>:ud                          {I@5}
(W)     mov (1|M0)               r21.1<1>:ud   r8.1<0;1,0>:ud
(W)     mov (1|M0)               r22.1<1>:ud   r8.2<0;1,0>:ud
(W)     mov (1|M0)               r23.1<1>:ud   r8.3<0;1,0>:ud
(W)     send.ugm (1|M0)          r60      r20     null:0  0x0            0x0300F780           {A@1,$1} // load.ugm.d64x64t.a64
(W)     send.ugm (1|M0)          r76      r21     null:0  0x0            0x0300F780           {A@1,$2}
(W)     send.ugm (1|M0)          r92      r22     null:0  0x0            0x0300F780           {A@1,$3}
(W)     send.ugm (1|M0)          r108     r23     null:0  0x0            0x0300F780           {A@1,$4}
(W)     mov (1|M0)               a0.0<1>:uw    1920:uw
        sync.nop                             null                             {$1.dst,Compacted}
        sync.nop                             null                             {$2.dst,Compacted}
        sync.nop                             null                             {$3.dst,Compacted}
        sync.nop                             null                             {$4.dst,Compacted}
// a0.0: the next 16 pairs. r16-17 their ids, r18-19 their bits.
LPairStep:
(W)     mov (8|M0)               r16.0<1>:ud   r[a0.0]<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r17.0<1>:ud   r[a0.0,64]<2;1,0>:ud
(W)     mov (8|M0)               r18.0<1>:ud   r[a0.0,4]<2;1,0>:ud
(W)     mov (8|M0)               r19.0<1>:ud   r[a0.0,68]<2;1,0>:ud
(W)     add (1|M0)               a0.0<1>:uw    a0.0<0;1,0>:uw    128:uw                {A@1}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r18.0<1;1,0>:f    r50.0<1;1,0>:f        {A@1}
(W&f0.0) mov (16|M0)             r50.0<1>:f    r18.0<1;1,0>:f
(W&f0.0) mov (16|M0)             r54.0<1>:f    r16.0<1;1,0>:f
(W&f1.0) cmp (16|M0)  (le)f1.0   null<1>:f     r18.0<1;1,0>:f    r3.0<0;1,0>:f
(W)     cmp (1|M0)    (lt)f0.1   null<1>:uw    a0.0<0;1,0>:uw    3968:uw               {A@1}
(W&f0.1) jmpi                                LPairStep
(W)     add (4|M0)               r6.0<1>:ud    r6.0<1;1,0>:ud    2048:uw               {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r6.0<0;1,0>:ud    r5.3<0;1,0>:ud        {A@1}
(W&f0.0) jmpi                                LMergeLoop
(W)     jmpi                                 LReduce
LPairs:
// Fewer than 64 pairs, eight at a time. Lanes past the end hold (-1, -inf). r5.3: index of the next pair.
(W)     mov (1|M0)               r5.3<1>:ud    0:uw                                    {A@1}
LPairLoop:
(W)     add (8|M0)               r15.0<1>:ud   r5.3<0;1,0>:ud    r4.0<1;1,0>:uw        {A@1}
(W)     shl (8|M0)               r16.0<1>:ud   r15.0<1;1,0>:ud   3:uw                  {A@1}
(W)     addc (8|M0)              r17.0<1>:ud   r16.0<1;1,0>:ud   r9.0<0;1,0>:ud        {AccWrEn,A@1}
(W)     mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                        {A@1,Compacted}
(W)     add (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   r9.1<0;1,0>:ud        {A@1,Compacted}
(W)     mov (8|M0)               r20.0<2>:ud   r17.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r20.1<2>:ud   r18.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r24.0<1>:ud   0xFFFFFFFF:ud
(W)     mov (8|M0)               r25.0<1>:ud   0xFF800000:ud
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r15.0<1;1,0>:ud   r2.2<0;1,0>:ud        {A@1}
(W&f0.0) send.ugm (8|M0)         r24      r20     null:0  0x0            0x04201580           {A@1,$5} // load.ugm.d32x2.a64
        sync.nop                             null                             {$5.dst,Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r25.0<1;1,0>:f    r50.0<1;1,0>:f        {A@1}
(W&f0.0) mov (8|M0)              r50.0<1>:f    r25.0<1;1,0>:f
(W&f0.0) mov (8|M0)              r54.0<1>:f    r24.0<1;1,0>:f
(W&f1.0) cmp (8|M0)   (le)f1.0   null<1>:f     r25.0<1;1,0>:f    r3.0<0;1,0>:f
(W)     add (1|M0)               r5.3<1>:ud    r5.3<0;1,0>:ud    8:uw                  {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r5.3<0;1,0>:ud    r2.2<0;1,0>:ud        {A@1}
(W&f0.0) jmpi                                LPairLoop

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
