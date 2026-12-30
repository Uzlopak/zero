// The 16 best entries of a range of one row of `vocab` logits, best first, equal scores by the lower id first. Grid
// (groups, rows), group 16: one SIMD16 thread a group. Group g takes the ids [g * chunk, min(vocab, (g + 1) * chunk)),
// chunk = ceil(vocab / groups). Out: 16 ids and 16 scores at [row][g] of cand_ids / cand_scores; a range with fewer
// than 16 entries above -inf leaves -inf with id 0xffffffff. A NaN is never taken. vocab is at least 64.
//
// The thread reads 64 logits a step into two buffers in turn, so that each is asked for a step before it is looked at. A
// step's block starts at min(position, vocab - 64), so that none passes the row's end; its lanes before the position or
// past the range's end are masked. The thread keeps its 16 entries sorted, and only the values above the last of
// them are taken one by one, lowest id first: the lanes whose score is below the value take it or their left neighbour's
// entry, so an equal score stays ahead of it. That part runs under goto / while with every instruction in it masked:
// threads of a fused pair hold different data, and the one with nothing to do only rides along. Loop counts are the same
// in every thread.
//
// Inline data: r4.0 logits, r4.2 cand_ids, r4.4 cand_scores (64 bits each), r4.6 vocab, r4.7 groups. r0.1 g, r0.6 row.
// r5.0 chunk, r5.1 g * chunk, r5.2 end, r5.3 vocab - 64, r5.5 steps left (of 128 ids). r6.0 position, r6.1 / r6.2 the first
// id in buffer A / B, r6.5 that of the block asked for next. r7.0 the row's address. r9 the block's candidate lanes (64
// bits). r16, r18 the output addresses. r24-27 the numbers 0..63. Kept: r44-45 scores, r46-47 ids; r64-67 the same
// moved up by one lane (r43.7 before them is never taken). Buffers: A r48-55, B r56-63.
L0:
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {I@1}
// chunk = (vocab + groups - 1) / groups: the reciprocal's quotient, then one step down or up where it is off (too high if
// quotient * groups passes the dividend, too low if one group more still fits: both asked at once). Between its steps:
// the row's address, the output addresses, the constants and the first two blocks' ids and addresses, side by side.
(W)     add (1|M0)               r5.6<1>:ud    r4.6<0;1,0>:ud    r4.7<0;1,0>:ud        {I@2}
(W)     mov (1|M0)               r5.7<1>:f     r4.7<0;1,0>:ud                          {I@3}
(W)     math.inv (1|M0)          r5.7<1>:f     r5.7<0;1,0>:f                           {@1,$10}
(W)     mul (1|M0)               r5.4<1>:ud    r4.6<0;1,0>:ud    r0.12<0;1,0>:uw       {I@3}
(W)     add (1|M0)               r5.6<1>:ud    r5.6<0;1,0>:ud    -1:w                  {I@2}
(W)     mov (1|M0)               r6.0<1>:f     r5.6<0;1,0>:ud                          {I@1}
(W)     mul (1|M0)               r15.0<1>:ud   r0.12<0;1,0>:uw   r4.14<0;1,0>:uw       {I@5}
(W)     shl (1|M0)               r5.4<1>:ud    r5.4<0;1,0>:ud    2:uw                  {I@3}
(W)     add (1|M0)               r5.3<1>:d     r4.6<0;1,0>:d     -64:w                 {I@7}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mul (1|M0)               r6.0<1>:f     r6.0<0;1,0>:f     r5.7<0;1,0>:f         {A@1}
(W)     add (1|M0)               r15.0<1>:ud   r15.0<0;1,0>:ud   r0.2<0;1,0>:uw        {I@3}
(W)     addc (1|M0)              r7.0<1>:ud    r4.0<0;1,0>:ud    r5.4<0;1,0>:ud        {AccWrEn,I@3}
(W)     mov (1|M0)               r5.0<1>:ud    r6.0<0;1,0>:f                           {A@1}
(W)     shl (1|M0)               r15.0<1>:ud   r15.0<0;1,0>:ud   6:uw                  {I@2}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                        {I@2}
(W)     mul (1|M0)               r5.7<1>:ud    r5.0<0;1,0>:ud    r4.14<0;1,0>:uw       {A@1}
(W)     addc (1|M0)              r16.0<1>:ud   r4.2<0;1,0>:ud    r15.0<0;1,0>:ud       {AccWrEn,I@3}
(W)     add (1|M0)               r7.1<1>:ud    r4.1<0;1,0>:ud    r20.0<0;1,0>:ud       {I@3}
(W)     add (1|M0)               r8.0<1>:ud    r5.7<0;1,0>:ud    r4.7<0;1,0>:ud        {I@3}
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r5.7<0;1,0>:ud    r5.6<0;1,0>:ud        {I@4}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                        {I@4}
(W)     cmp (1|M0)    (le)f0.1   null<1>:ud    r8.0<0;1,0>:ud    r5.6<0;1,0>:ud        {I@3}
(W&f0.0) add (1|M0)              r5.0<1>:ud    r5.0<0;1,0>:ud    -1:w                  {I@3}
(W)     addc (1|M0)              r18.0<1>:ud   r4.4<0;1,0>:ud    r15.0<0;1,0>:ud       {AccWrEn,I@7}
(W)     add (1|M0)               r16.1<1>:ud   r4.3<0;1,0>:ud    r21.0<0;1,0>:ud       {I@4}
(W&f0.1) add (1|M0)              r5.0<1>:ud    r5.0<0;1,0>:ud    1:uw                  {I@3}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                        {I@3}
(W)     mov (8|M0)               r24.0<1>:uw   0x76543210:uv
(W)     mul (1|M0)               r5.1<1>:ud    r5.0<0;1,0>:ud    r0.2<0;1,0>:uw        {I@3}
(W)     add (1|M0)               r18.1<1>:ud   r4.5<0;1,0>:ud    r21.0<0;1,0>:ud       {I@3}
(W)     sel (1|M0)    (lt)f0.0   r6.1<1>:ud    r5.1<0;1,0>:ud    r5.3<0;1,0>:ud        {I@2}
(W)     add (1|M0)               r6.6<1>:ud    r5.1<0;1,0>:ud    64:uw                 {I@3}
(W)     shl (1|M0)               r6.3<1>:ud    r6.1<0;1,0>:ud    2:uw                  {I@2}
(W)     sel (1|M0)    (lt)f0.0   r6.2<1>:ud    r6.6<0;1,0>:ud    r5.3<0;1,0>:ud        {I@2}
(W)     addc (1|M0)              r12.0<1>:ud   r7.0<0;1,0>:ud    r6.3<0;1,0>:ud        {AccWrEn,I@2}
(W)     shl (1|M0)               r6.4<1>:ud    r6.2<0;1,0>:ud    2:uw                  {I@2}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                        {I@2}
(W)     sel (1|M0)    (lt)f0.0   r6.0<1>:ud    r5.1<0;1,0>:ud    r4.6<0;1,0>:ud        {I@7}
(W)     addc (1|M0)              r14.0<1>:ud   r7.0<0;1,0>:ud    r6.4<0;1,0>:ud        {AccWrEn,I@3}
(W)     add (8|M0)               r24.8<1>:uw   r24.0<1;1,0>:uw   8:uw                  {I@7}
(W)     add (1|M0)               r5.5<1>:ud    r5.0<0;1,0>:ud    127:uw                {I@7}
(W)     add (1|M0)               r5.2<1>:ud    r6.0<0;1,0>:ud    r5.0<0;1,0>:ud        {I@4}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                        {I@4}
(W)     mov (16|M0)              r44.0<1>:f    -inf:f
(W)     mov (16|M0)              r46.0<1>:ud   0xFFFFFFFF:ud
(W)     mov (8|M0)               r43.0<1>:ud   0x0:ud
(W)     add (16|M0)              r25.0<1>:uw   r24.0<1;1,0>:uw   16:uw                 {I@6}
(W)     add (16|M0)              r26.0<1>:uw   r24.0<1;1,0>:uw   32:uw                 {I@7}
(W)     add (16|M0)              r27.0<1>:uw   r24.0<1;1,0>:uw   48:uw                 {I@7}
(W)     shr (1|M0)               r5.5<1>:ud    r5.5<0;1,0>:ud    7:uw                  {I@7}
(W)     add (1|M0)               r12.1<1>:ud   r7.1<0;1,0>:ud    r20.0<0;1,0>:ud       {I@7}
(W)     add (1|M0)               r14.1<1>:ud   r7.1<0;1,0>:ud    r21.0<0;1,0>:ud       {I@7}
(W)     sel (1|M0)    (lt)f0.0   r5.2<1>:ud    r5.2<0;1,0>:ud    r4.6<0;1,0>:ud        {I@7}
(W)     send.ugm (1|M0)          r48      r12     null:0  0x0            0x0288F580           {A@1,$4} // load.ugm.d32x64t.a64.ca.ca
(W)     send.ugm (1|M0)          r56      r14     null:0  0x0            0x0288F580           {A@1,$5} // load.ugm.d32x64t.a64.ca.ca
LStep:
// ---- buffer A. lo = position - first, hi = end - first; meanwhile the next block of A: its first id in r6.5, address r12.
        sync.nop                             null                             {Compacted,$4.dst}
(W)     add (1|M0)               r6.3<1>:d     r6.0<0;1,0>:d     -r6.1<0;1,0>:d        {A@1}
(W)     add (1|M0)               r6.5<1>:ud    r6.0<0;1,0>:ud    128:uw
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r48.0<1;1,0>:f    r45.7<0;1,0>:f        {A@1}
(W)     add (1|M0)               r6.4<1>:d     r5.2<0;1,0>:d     -r6.1<0;1,0>:d
(W)     add (1|M0)               r6.7<1>:ud    r6.0<0;1,0>:ud    64:uw
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r50.0<1;1,0>:f    r45.7<0;1,0>:f
(W)     sel (1|M0)    (lt)f1.1   r6.5<1>:ud    r6.5<0;1,0>:ud    r5.3<0;1,0>:ud        {I@2}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:f     r52.0<1;1,0>:f    r45.7<0;1,0>:f
(W)     shl (1|M0)               r6.6<1>:ud    r6.5<0;1,0>:ud    2:uw                  {I@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:f     r54.0<1;1,0>:f    r45.7<0;1,0>:f
(W)     addc (1|M0)              r12.0<1>:ud   r7.0<0;1,0>:ud    r6.6<0;1,0>:ud        {AccWrEn,I@1}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                        {I@1}
(W&f0.0) cmp (16|M0)  (ge)f0.0   null<1>:d     r24.0<1;1,0>:uw   r6.3<0;1,0>:d         {A@1}
(W)     add (1|M0)               r12.1<1>:ud   r7.1<0;1,0>:ud    r20.0<0;1,0>:ud       {I@2}
(W&f0.1) cmp (16|M0)  (ge)f0.1   null<1>:d     r25.0<1;1,0>:uw   r6.3<0;1,0>:d         {A@1}
(W&f1.0) cmp (16|M0)  (ge)f1.0   null<1>:d     r26.0<1;1,0>:uw   r6.3<0;1,0>:d         {A@1}
(W&f1.1) cmp (16|M0)  (ge)f1.1   null<1>:d     r27.0<1;1,0>:uw   r6.3<0;1,0>:d         {A@1}
(W&f0.0) cmp (16|M0)  (lt)f0.0   null<1>:d     r24.0<1;1,0>:uw   r6.4<0;1,0>:d         {A@1}
(W&f0.1) cmp (16|M0)  (lt)f0.1   null<1>:d     r25.0<1;1,0>:uw   r6.4<0;1,0>:d         {A@1}
(W&f1.0) cmp (16|M0)  (lt)f1.0   null<1>:d     r26.0<1;1,0>:uw   r6.4<0;1,0>:d         {A@1}
(W&f1.1) cmp (16|M0)  (lt)f1.1   null<1>:d     r27.0<1;1,0>:uw   r6.4<0;1,0>:d         {A@1}
// r9.0 lanes 0-31, r9.1 lanes 32-63 (the words r9.2 and r9.3).
(W)     mov (1|M0)               r9.0<1>:uw    f0.0<0;1,0>:uw                          {A@1}
(W)     mov (1|M0)               r9.1<1>:uw    f0.1<0;1,0>:uw
(W)     mov (1|M0)               r9.2<1>:uw    f1.0<0;1,0>:uw
(W)     mov (1|M0)               r9.3<1>:uw    f1.1<0;1,0>:uw
(W)     or (1|M0)                r9.2<1>:ud    r9.0<0;1,0>:ud    r9.1<0;1,0>:ud        {I@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:ud    r9.2<0;1,0>:ud    0:uw                  {I@1}
(f0.0)  goto (16|M0)                         LSkipA              LSkipA
LCandA:
// The lowest lane left, as one bit of r10.0 (lanes 0-31) or r10.1 (32-63), taken out of r9.
        mov (1|M0)               r10.0<1>:d    -r9.0<0;1,0>:d                          {A@1}
        mov (1|M0)               r10.1<1>:d    -r9.1<0;1,0>:d
        cmp (1|M0)    (eq)f0.0   null<1>:ud    r9.0<0;1,0>:ud    0:uw
        and (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    r10.0<0;1,0>:ud       {I@3}
        and (1|M0)               r10.1<1>:ud   r9.1<0;1,0>:ud    r10.1<0;1,0>:ud       {I@3}
(~f0.0) mov (1|M0)               r10.1<1>:ud   0x0:ud                                  {I@1}
        fbl (1|M0)               r11.2<1>:ud   r10.0<0;1,0>:ud                         {I@3}
        xor (1|M0)               r9.0<1>:ud    r9.0<0;1,0>:ud    r10.0<0;1,0>:ud       {I@4}
        fbl (1|M0)               r11.3<1>:ud   r10.1<0;1,0>:ud                         {I@3}
        xor (1|M0)               r9.1<1>:ud    r9.1<0;1,0>:ud    r10.1<0;1,0>:ud       {I@4}
        add (1|M0)               r11.3<1>:ud   r11.3<0;1,0>:ud   32:uw                 {I@2}
(f0.0)  mov (1|M0)               r11.2<1>:ud   r11.3<0;1,0>:ud                         {I@1}
// The value, by an OR over the lanes with all others zero. :uw counts words: r10.2 is the low half of r10.1.
        mov (1|M0)               f0.0<1>:uw    r10.0<0;1,0>:uw                         {I@7}
        mov (1|M0)               f0.1<1>:uw    r10.1<0;1,0>:uw                         {I@7}
        mov (1|M0)               f1.0<1>:uw    r10.2<0;1,0>:uw
        mov (1|M0)               f1.1<1>:uw    r10.3<0;1,0>:uw
        add (1|M0)               r11.1<1>:ud   r11.2<0;1,0>:ud   r6.1<0;1,0>:ud        {I@5}
        mov (16|M0)              r30.0<1>:ud   0x0:ud
(f0.0)  mov (16|M0)              r30.0<1>:ud   r48.0<1;1,0>:ud                         {I@1}
(f0.1)  mov (16|M0)              r30.0<1>:ud   r50.0<1;1,0>:ud                         {I@1}
(f1.0)  mov (16|M0)              r30.0<1>:ud   r52.0<1;1,0>:ud                         {I@1}
(f1.1)  mov (16|M0)              r30.0<1>:ud   r54.0<1;1,0>:ud                         {I@1}
// The list moved up by one lane, while the OR runs and the loop's own condition is worked out.
        mov (8|M0)               r64.0<1>:ud   r43.7<1;1,0>:ud
        mov (8|M0)               r65.0<1>:ud   r44.7<1;1,0>:ud
        mov (8|M0)               r33.0<1>:ud   r31.0<1;1,0>:ud                         {I@3}
        mov (8|M0)               r66.0<1>:ud   r45.7<1;1,0>:ud
        mov (8|M0)               r67.0<1>:ud   r46.7<1;1,0>:ud
        or (8|M0)                r32.0<1>:ud   r30.0<1;1,0>:ud   r33.0<1;1,0>:ud       {I@3}
        or (1|M0)                r9.2<1>:ud    r9.0<0;1,0>:ud    r9.1<0;1,0>:ud
        or (4|M0)                r34.0<1>:ud   r32.0<1;1,0>:ud   r32.4<1;1,0>:ud       {I@2}
(W)     cmp (16|M0)   (ne)f0.0   null<1>:ud    r9.2<0;1,0>:ud    0:uw                  {I@2}
        or (2|M0)                r35.0<1>:ud   r34.0<1;1,0>:ud   r34.2<1;1,0>:ud       {I@2}
        or (1|M0)                r11.0<1>:ud   r35.0<0;1,0>:ud   r35.1<0;1,0>:ud       {I@1}
// The lanes below the value (sorted: the last ones) take it; those whose left neighbour is below too take that one.
        cmp (16|M0)   (lt)f1.0   null<1>:f     r44.0<1;1,0>:f    r11.0<0;1,0>:f        {I@1}
        shl (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw    1:uw                  {F@1}
(f1.0)  mov (16|M0)              r44.0<1>:ud   r11.0<0;1,0>:ud                         {A@1}
(f1.0)  mov (16|M0)              r46.0<1>:ud   r11.1<0;1,0>:ud                         {A@1}
(f1.1)  mov (16|M0)              r44.0<1>:ud   r64.0<1;1,0>:ud                         {I@1}
(f1.1)  mov (16|M0)              r46.0<1>:ud   r66.0<1;1,0>:ud                         {I@1}
(f0.0)  while (16|M0)                        LCandA
LSkipA:
        join (16|M0)                         LLoadA
LLoadA:
(W)     mov (1|M0)               r6.1<1>:ud    r6.5<0;1,0>:ud                          {A@1}
(W)     send.ugm (1|M0)          r48      r12     null:0  0x0            0x0288F580           {A@1,$4} // load.ugm.d32x64t.a64.ca.ca
// ---- buffer B, the ids 64 on.
        sync.nop                             null                             {Compacted,$5.dst}
(W)     add (1|M0)               r6.3<1>:d     r6.7<0;1,0>:d     -r6.2<0;1,0>:d        {A@1}
(W)     add (1|M0)               r6.5<1>:ud    r6.0<0;1,0>:ud    192:uw
(W)     cmp (16|M0)   (gt)f0.0   null<1>:f     r56.0<1;1,0>:f    r45.7<0;1,0>:f        {A@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r58.0<1;1,0>:f    r45.7<0;1,0>:f
(W)     cmp (16|M0)   (gt)f1.0   null<1>:f     r60.0<1;1,0>:f    r45.7<0;1,0>:f
(W)     cmp (16|M0)   (gt)f1.1   null<1>:f     r62.0<1;1,0>:f    r45.7<0;1,0>:f
(W)     add (1|M0)               r6.4<1>:d     r5.2<0;1,0>:d     -r6.2<0;1,0>:d
(W)     sel (1|M0)    (lt)f1.1   r6.5<1>:ud    r6.5<0;1,0>:ud    r5.3<0;1,0>:ud        {I@2}
(W&f0.0) cmp (16|M0)  (ge)f0.0   null<1>:d     r24.0<1;1,0>:uw   r6.3<0;1,0>:d         {A@1}
(W&f0.1) cmp (16|M0)  (ge)f0.1   null<1>:d     r25.0<1;1,0>:uw   r6.3<0;1,0>:d         {A@1}
(W&f1.0) cmp (16|M0)  (ge)f1.0   null<1>:d     r26.0<1;1,0>:uw   r6.3<0;1,0>:d         {A@1}
(W&f1.1) cmp (16|M0)  (ge)f1.1   null<1>:d     r27.0<1;1,0>:uw   r6.3<0;1,0>:d         {A@1}
(W)     shl (1|M0)               r6.6<1>:ud    r6.5<0;1,0>:ud    2:uw                  {I@5}
(W&f0.0) cmp (16|M0)  (lt)f0.0   null<1>:d     r24.0<1;1,0>:uw   r6.4<0;1,0>:d         {I@5}
(W&f0.1) cmp (16|M0)  (lt)f0.1   null<1>:d     r25.0<1;1,0>:uw   r6.4<0;1,0>:d         {I@5}
(W&f1.0) cmp (16|M0)  (lt)f1.0   null<1>:d     r26.0<1;1,0>:uw   r6.4<0;1,0>:d         {I@5}
(W&f1.1) cmp (16|M0)  (lt)f1.1   null<1>:d     r27.0<1;1,0>:uw   r6.4<0;1,0>:d         {I@5}
(W)     addc (1|M0)              r14.0<1>:ud   r7.0<0;1,0>:ud    r6.6<0;1,0>:ud        {AccWrEn,I@5}
(W)     mov (1|M0)               r9.0<1>:uw    f0.0<0;1,0>:uw                          {I@5}
(W)     mov (1|M0)               r9.1<1>:uw    f0.1<0;1,0>:uw                          {I@5}
(W)     mov (1|M0)               r9.2<1>:uw    f1.0<0;1,0>:uw                          {I@5}
(W)     mov (1|M0)               r9.3<1>:uw    f1.1<0;1,0>:uw                          {I@5}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                        {I@5}
(W)     add (1|M0)               r6.0<1>:ud    r6.0<0;1,0>:ud    128:uw
(W)     or (1|M0)                r9.2<1>:ud    r9.0<0;1,0>:ud    r9.1<0;1,0>:ud        {I@3}
(W)     add (1|M0)               r5.5<1>:ud    r5.5<0;1,0>:ud    -1:w
(W)     add (1|M0)               r14.1<1>:ud   r7.1<0;1,0>:ud    r20.0<0;1,0>:ud       {I@4}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:ud    r9.2<0;1,0>:ud    0:uw                  {I@3}
(f0.0)  goto (16|M0)                         LSkipB              LSkipB
LCandB:
        mov (1|M0)               r10.0<1>:d    -r9.0<0;1,0>:d                          {A@1}
        mov (1|M0)               r10.1<1>:d    -r9.1<0;1,0>:d
        cmp (1|M0)    (eq)f0.0   null<1>:ud    r9.0<0;1,0>:ud    0:uw
        and (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    r10.0<0;1,0>:ud       {I@3}
        and (1|M0)               r10.1<1>:ud   r9.1<0;1,0>:ud    r10.1<0;1,0>:ud       {I@3}
(~f0.0) mov (1|M0)               r10.1<1>:ud   0x0:ud                                  {I@1}
        fbl (1|M0)               r11.2<1>:ud   r10.0<0;1,0>:ud                         {I@3}
        xor (1|M0)               r9.0<1>:ud    r9.0<0;1,0>:ud    r10.0<0;1,0>:ud       {I@4}
        fbl (1|M0)               r11.3<1>:ud   r10.1<0;1,0>:ud                         {I@3}
        xor (1|M0)               r9.1<1>:ud    r9.1<0;1,0>:ud    r10.1<0;1,0>:ud       {I@4}
        add (1|M0)               r11.3<1>:ud   r11.3<0;1,0>:ud   32:uw                 {I@2}
(f0.0)  mov (1|M0)               r11.2<1>:ud   r11.3<0;1,0>:ud                         {I@1}
        mov (1|M0)               f0.0<1>:uw    r10.0<0;1,0>:uw                         {I@7}
        mov (1|M0)               f0.1<1>:uw    r10.1<0;1,0>:uw                         {I@7}
        mov (1|M0)               f1.0<1>:uw    r10.2<0;1,0>:uw
        mov (1|M0)               f1.1<1>:uw    r10.3<0;1,0>:uw
        add (1|M0)               r11.1<1>:ud   r11.2<0;1,0>:ud   r6.2<0;1,0>:ud        {I@5}
        mov (16|M0)              r30.0<1>:ud   0x0:ud
(f0.0)  mov (16|M0)              r30.0<1>:ud   r56.0<1;1,0>:ud                         {I@1}
(f0.1)  mov (16|M0)              r30.0<1>:ud   r58.0<1;1,0>:ud                         {I@1}
(f1.0)  mov (16|M0)              r30.0<1>:ud   r60.0<1;1,0>:ud                         {I@1}
(f1.1)  mov (16|M0)              r30.0<1>:ud   r62.0<1;1,0>:ud                         {I@1}
        mov (8|M0)               r64.0<1>:ud   r43.7<1;1,0>:ud
        mov (8|M0)               r65.0<1>:ud   r44.7<1;1,0>:ud
        mov (8|M0)               r33.0<1>:ud   r31.0<1;1,0>:ud                         {I@3}
        mov (8|M0)               r66.0<1>:ud   r45.7<1;1,0>:ud
        mov (8|M0)               r67.0<1>:ud   r46.7<1;1,0>:ud
        or (8|M0)                r32.0<1>:ud   r30.0<1;1,0>:ud   r33.0<1;1,0>:ud       {I@3}
        or (1|M0)                r9.2<1>:ud    r9.0<0;1,0>:ud    r9.1<0;1,0>:ud
        or (4|M0)                r34.0<1>:ud   r32.0<1;1,0>:ud   r32.4<1;1,0>:ud       {I@2}
(W)     cmp (16|M0)   (ne)f0.0   null<1>:ud    r9.2<0;1,0>:ud    0:uw                  {I@2}
        or (2|M0)                r35.0<1>:ud   r34.0<1;1,0>:ud   r34.2<1;1,0>:ud       {I@2}
        or (1|M0)                r11.0<1>:ud   r35.0<0;1,0>:ud   r35.1<0;1,0>:ud       {I@1}
        cmp (16|M0)   (lt)f1.0   null<1>:f     r44.0<1;1,0>:f    r11.0<0;1,0>:f        {I@1}
        shl (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw    1:uw                  {F@1}
(f1.0)  mov (16|M0)              r44.0<1>:ud   r11.0<0;1,0>:ud                         {A@1}
(f1.0)  mov (16|M0)              r46.0<1>:ud   r11.1<0;1,0>:ud                         {A@1}
(f1.1)  mov (16|M0)              r44.0<1>:ud   r64.0<1;1,0>:ud                         {I@1}
(f1.1)  mov (16|M0)              r46.0<1>:ud   r66.0<1;1,0>:ud                         {I@1}
(f0.0)  while (16|M0)                        LCandB
LSkipB:
        join (16|M0)                         LLoadB
LLoadB:
(W)     mov (1|M0)               r6.2<1>:ud    r6.5<0;1,0>:ud                          {A@1}
(W)     send.ugm (1|M0)          r56      r14     null:0  0x0            0x0288F580           {A@1,$5} // load.ugm.d32x64t.a64.ca.ca
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r5.5<0;1,0>:ud    0:uw                  {A@1}
(W&f0.0) jmpi                                 LStep
// The loads nobody looks at end here. The list is the output: 64 bytes of ids and of scores.
        sync.allwr                           ($4,$5)
(W)     send.ugm (1|M0)          null     r16     r46:2   0x0            0x020ED584           {A@1,$8} // store.ugm.d32x16t.a64.wb.wb
(W)     send.ugm (1|M0)          null     r18     r44:2   0x0            0x020ED584           {$9} // store.ugm.d32x16t.a64.wb.wb
        sync.allwr                           ($8,$9)
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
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
        illegal
