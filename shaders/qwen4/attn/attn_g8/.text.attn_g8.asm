// attn_g8, hand-written: the key loop runs part by part for four keys at once, so the query is loaded once per four keys and
// the key rows of a part are asked for half a part ahead; value rows are asked for a quad ahead; the eight head sums of a
// key are reduced together and stored by one d32x8t; the eight heads' peaks and totals leave by one store.
// Same bits as the compiled kernel: every dot product, sum, softmax and value sum keeps its operand order.
// Subgroup g = r0.2 & 0xFF (16 threads). Lane l of subgroup g owns channels 16g+l and 16g+8+l of every head (value block
// reads); keys g, g+16, g+32, g+48 of a 64-key chunk; subgroups 0-7 run the softmax of head g.
// SLM: query at 0 as [part 8][head 8][component 4][lane 8] f32 (a part's four heads are one 512-byte load); scores and then
// weights at 8192 as [key 64][head 8]; peak 10240, total 10272, keep 10304.
// Cross-thread data from byte 32: r2.0-1 step, r2.2 kv_heads, r2.3-5 group count (r2.5 = runs), r2.6 q, r2.7 partials,
// r3.0 keys, r3.1 values, r3.2 step (surface states). No per-thread local ids are loaded.
// r7: .0 head base G = (token*kv_heads+kv)*8, .1 partial bytes of head 0, .2 bytes between heads, .3 value row stride,
// .4 next value row, .5 loop counter, .6 value quads, .7 g. r1: .0 count, .1 chunks, .3 begin, .4 end, .5 chunk, .6 here,
// .7 first key of the chunk. r6 = lane 0..7.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // oword block read x4: r2, r3
(W)     mov (8|M0)               r1.0<1>:uw    0x76543210:uv
(W)     mov (8|M0)               r6.0<1>:ud    r1.0<1;1,0>:uw                   {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {A@1}
(W)     and (1|M0)               r7.7<1>:ud    r0.2<0;1,0>:ud    0xFF:uw              {A@1}
(W)     shl (1|M0)               r1.0<1>:ud    r0.6<0;1,0>:ud    4:w
        sync.nop                             null                             {$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:ud                   {A@1}
(W)     send.ugm (1|M0)          r4       r1      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // load.ugm.d32x1t.a32.bss step
(W)     mul (1|M0)               r7.0<1>:ud    r0.6<0;1,0>:ud    r2.4<0;1,0>:uw       {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r7.0<0;1,0>:ud    r0.1<0;1,0>:ud       {I@1}
(W)     shl (1|M0)               r7.0<1>:ud    r7.0<0;1,0>:ud    3:w                  {I@1}
// count = step + 1, chunks, runs = group count z, per = ceil(chunks / runs) by a float quotient corrected both ways.
(W)     add (1|M0)               r1.0<1>:ud    r4.0<0;1,0>:ud    0x1:uw               {$1.dst}
(W)     add (1|M0)               r1.1<1>:ud    r1.0<0;1,0>:ud    0x3F:uw              {I@1}
(W)     shr (1|M0)               r1.1<1>:ud    r1.1<0;1,0>:ud    6:w                  {I@1}
(W)     add3 (1|M0)              r4.6<1>:d     r1.1<0;0>:d       r2.5<0;0>:d       -1:w   {I@1}
(W)     mov (1|M0)               r4.1<1>:f     r2.5<0;1,0>:ud                   {A@1}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.1<0;1,0>:f                     {@1,$2}
(W)     mov (1|M0)               r4.3<1>:f     r4.6<0;1,0>:ud                   {A@1}
        sync.nop                             null                             {$2.dst}
(W)     mul (1|M0)               r4.4<1>:f     r4.3<0;1,0>:f     r4.2<0;1,0>:f        {A@1}
(W)     mov (1|M0)               r4.5<1>:ud    r4.4<0;1,0>:f                      {A@1}
(W)     mul (1|M0)               r4.7<1>:ud    r4.5<0;1,0>:ud    r2.10<0;1,0>:uw      {A@1}
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r4.7<0;1,0>:ud    r4.6<0;1,0>:ud       {A@1}
(W&f0.0) add (1|M0)              r4.5<1>:ud    r4.5<0;1,0>:ud    -1:w                 {A@1}
(W)     add (1|M0)               r4.4<1>:ud    r4.5<0;1,0>:ud    0x1:uw               {A@1}
(W)     mul (1|M0)               r4.7<1>:ud    r4.4<0;1,0>:ud    r2.10<0;1,0>:uw      {A@1}
(W)     cmp (1|M0)    (le)f0.0   null<1>:ud    r4.7<0;1,0>:ud    r4.6<0;1,0>:ud       {A@1}
(W&f0.0) add (1|M0)              r4.5<1>:ud    r4.5<0;1,0>:ud    0x1:uw               {A@1}
// begin = segment * per, end = min(chunks, begin + per).
(W)     mov (1|M0)               r1.2<1>:ud    r4.5<0;1,0>:ud                    {A@1}
(W)     mul (1|M0)               r1.3<1>:ud    r0.7<0;1,0>:ud    r1.4<0;1,0>:uw       {A@1}
(W)     add (1|M0)               r1.4<1>:ud    r1.3<0;1,0>:ud    r1.2<0;1,0>:ud       {A@1}
(W)     sel (1|M0)    (lt)f0.0   r1.4<1>:ud    r1.4<0;1,0>:ud    r1.1<0;1,0>:ud       {A@1}
// Partials: head h of the run is at ((G + h) * runs + segment) * 1032 bytes.
(W)     mul (1|M0)               r7.1<1>:ud    r7.0<0;1,0>:ud    r2.10<0;1,0>:uw      {A@1}
(W)     add (1|M0)               r7.1<1>:ud    r7.1<0;1,0>:ud    r0.7<0;1,0>:ud       {A@1}
(W)     mul (1|M0)               r7.1<1>:ud    r7.1<0;1,0>:ud    1032:uw              {A@1}
(W)     mul (1|M0)               r7.2<1>:ud    r2.5<0;1,0>:ud    1032:uw              {A@1}
(W)     shl (1|M0)               r7.3<1>:ud    r2.2<0;1,0>:ud    10:w
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r1.3<0;1,0>:ud    r1.4<0;1,0>:ud       {A@1}
(W&~f0.0) jmpi                                 LRUN
        mul (8|M0)               r20.0<1>:ud   r7.2<0;1,0>:ud    r6.0<2;1,0>:uw       {A@1}
        add (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r7.1<0;1,0>:ud       {I@1}
        add (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   1024:uw              {I@1}
(W)     mov (8|M0)               r18.0<1>:f    -inf:f
(W)     mov (8|M0)               r19.0<1>:f    0.0:f
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:ud                   {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:ud    r7.7<0;1,0>:ud    0x0:uw
(f0.0)  send.ugm (8|M0)          null     r20     r18:2   a0.0        0x22001504           {ExBSO,A@1,$10}
        sync.allrd
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                    {A@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1}
LRUN:
// The query as [part][head][component][lane]: subgroup g takes the column blocks g, g+16, g+32, g+48 (block b = 8h + p).
(W)     shl (1|M0)               r4.0<1>:ud    r7.0<0;1,0>:ud    10:w                 {A@1}
(W)     shl (1|M0)               r4.1<1>:ud    r7.7<0;1,0>:ud    7:w
(W)     add (1|M0)               r4.0<1>:ud    r4.0<0;1,0>:ud    r4.1<0;1,0>:ud       {I@1}
        shl (8|M0)               r8.0<1>:ud    r6.0<1;1,0>:ud    4:w
        add (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    r4.0<0;1,0>:ud       {A@1}
        add (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    2048:uw              {I@1}
        add (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:ud    4096:uw              {I@2}
        add (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    6144:uw              {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:ud                   {A@1}
        send.ugm (8|M0)          r16      r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$0} // load.ugm.d32x4.a32.bss q
        send.ugm (8|M0)          r20      r9      null:0  a0.0        0x22403500           {ExBSO,A@1,$1}
        send.ugm (8|M0)          r24      r10     null:0  a0.0        0x22403500           {ExBSO,A@1,$2}
        send.ugm (8|M0)          r28      r11     null:0  a0.0        0x22403500           {ExBSO,A@1,$3}
(W)     and (1|M0)               r4.2<1>:ud    r7.7<0;1,0>:ud    0x7:uw
(W)     shr (1|M0)               r4.3<1>:ud    r7.7<0;1,0>:ud    3:w
(W)     shl (1|M0)               r4.2<1>:ud    r4.2<0;1,0>:ud    10:w                 {I@2}
(W)     shl (1|M0)               r4.3<1>:ud    r4.3<0;1,0>:ud    7:w                  {I@2}
(W)     add (1|M0)               r12.0<1>:ud   r4.2<0;1,0>:ud    r4.3<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r13.0<1>:ud   r12.0<0;1,0>:ud   256:w                {I@1}
(W)     add (1|M0)               r14.0<1>:ud   r12.0<0;1,0>:ud   512:w                {I@2}
(W)     add (1|M0)               r15.0<1>:ud   r12.0<0;1,0>:ud   768:w                {I@3}
        sync.allwr                           ($0,$1,$2,$3)
(W)     send.slm (1|M0)          null     r12     r16:4   0x0            0x0200E504           {A@1,$4} // store.slm.d32x32t.a32
(W)     send.slm (1|M0)          null     r13     r20:4   0x0            0x0200E504           {A@1,$5}
(W)     send.slm (1|M0)          null     r14     r24:4   0x0            0x0200E504           {A@1,$6}
(W)     send.slm (1|M0)          null     r15     r28:4   0x0            0x0200E504           {A@1,$7}
// Value sums start at zero; subgroup 0 sets peak = -inf, total = 0.
(W)     mov (16|M0)              r80.0<1>:f    0.0:f
(W)     mov (16|M0)              r82.0<1>:f    0.0:f
(W)     mov (16|M0)              r84.0<1>:f    0.0:f
(W)     mov (16|M0)              r86.0<1>:f    0.0:f
(W)     mov (16|M0)              r88.0<1>:f    0.0:f
(W)     mov (16|M0)              r90.0<1>:f    0.0:f
(W)     mov (16|M0)              r92.0<1>:f    0.0:f
(W)     mov (16|M0)              r94.0<1>:f    0.0:f
(W)     mov (8|M0)               r32.0<1>:f    -inf:f
(W)     mov (8|M0)               r33.0<1>:f    0.0:f
(W)     mov (1|M0)               r35.0<1>:ud   0x2800:uw
(W)     mov (1|M0)               r36.0<1>:ud   0x2820:uw
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r7.7<0;1,0>:ud    0x0:uw
(W&f0.0) send.slm (1|M0)         null     r35     r32:1   0x0            0x0200C504           {A@1,$8} // store.slm.d32x8t.a32
(W&f0.0) send.slm (1|M0)         null     r36     r33:1   0x0            0x0200C504           {A@1,$9}
        sync.allrd
(W)     send.slm (1|M0)          r15      r0      null:0  0x0            0x0210001F           {A@1,$10} // fence.slm.none.group
(W)     mov (8|M0)               r5.0<1>:ud    0x0:ud
(W)     mov (2|M0)               r5.10<1>:ub   r0.11<0;1,0>:ub                 {I@1}
(W)     mov (8|M0)               null<1>:ud    r15.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r5      null:0  0x0            0x02000004           {A@2,$15} // signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r1.5<1>:ud    r1.3<0;1,0>:ud
LCHUNK:
(W)     shl (1|M0)               r1.7<1>:ud    r1.5<0;1,0>:ud    6:w                  {A@1}
(W)     add (1|M0)               r1.6<1>:d     r1.0<0;1,0>:d     -r1.7<0;1,0>:d       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r1.6<1>:d     r1.6<0;1,0>:d     64:w                 {I@1}
// r7.4 = the thread's first value bytes: ((first * kv_heads + kv) << 10) + 64 g.
(W)     mul (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    r2.4<0;1,0>:uw       {I@2}
(W)     add (1|M0)               r4.0<1>:ud    r4.0<0;1,0>:ud    r0.1<0;1,0>:ud       {I@1}
(W)     shl (1|M0)               r4.0<1>:ud    r4.0<0;1,0>:ud    10:w                 {I@1}
(W)     shl (1|M0)               r4.1<1>:ud    r7.7<0;1,0>:ud    6:w
(W)     add (1|M0)               r7.4<1>:ud    r4.0<0;1,0>:ud    r4.1<0;1,0>:ud       {I@1}
// A fused pair whose first thread has no key of this chunk skips the key loop (both threads alike).
(W)     and (1|M0)               r4.2<1>:ud    r7.7<0;1,0>:ud    0xFE:uw
(W)     cmp (1|M0)    (ge)f0.0   null<1>:d     r4.2<0;1,0>:d     r1.6<0;1,0>:d        {A@1}
(W&f0.0) jmpi                                  LKEYSDONE
// Keys g + 16k; one past the chunk's keys reads the chunk's first row instead (its score is never used).
(W)     mov (1|M0)               r4.0<1>:d     r7.7<0;1,0>:d
(W)     add (1|M0)               r4.1<1>:d     r7.7<0;1,0>:d     16:w
(W)     add (1|M0)               r4.2<1>:d     r7.7<0;1,0>:d     32:w
(W)     add (1|M0)               r4.3<1>:d     r7.7<0;1,0>:d     48:w
(W)     cmp (4|M0)    (lt)f0.0   r4.4<1>:d     r4.0<1;1,0>:d     r1.6<0;1,0>:d        {A@1}
(W)     and (4|M0)               r4.0<1>:d     r4.0<1;1,0>:d     r4.4<1;1,0>:d        {I@1}
(W)     add (4|M0)               r4.0<1>:d     r4.0<1;1,0>:d     r1.7<0;1,0>:d        {I@1}
(W)     mul (4|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    r2.4<0;1,0>:uw       {I@1}
(W)     add (4|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    r0.1<0;1,0>:ud       {I@1}
(W)     shl (4|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    10:w                 {I@1}
        shl (8|M0)               r8.0<1>:ud    r6.0<1;1,0>:ud    4:w
        add (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    r4.1<0;1,0>:ud       {A@1}
        add (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:ud    r4.2<0;1,0>:ud       {A@1}
        add (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r4.3<0;1,0>:ud       {A@1}
        add (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    r4.0<0;1,0>:ud       {A@1}
// Scores S[k][h]: keys 0, 1 in r32-r47, keys 2, 3 in r112-r127.
(W)     mov (16|M0)              r32.0<1>:f    0.0:f
(W)     mov (16|M0)              r34.0<1>:f    0.0:f
(W)     mov (16|M0)              r36.0<1>:f    0.0:f
(W)     mov (16|M0)              r38.0<1>:f    0.0:f
(W)     mov (16|M0)              r40.0<1>:f    0.0:f
(W)     mov (16|M0)              r42.0<1>:f    0.0:f
(W)     mov (16|M0)              r44.0<1>:f    0.0:f
(W)     mov (16|M0)              r46.0<1>:f    0.0:f
(W)     mov (16|M0)              r112.0<1>:f   0.0:f
(W)     mov (16|M0)              r114.0<1>:f   0.0:f
(W)     mov (16|M0)              r116.0<1>:f   0.0:f
(W)     mov (16|M0)              r118.0<1>:f   0.0:f
(W)     mov (16|M0)              r120.0<1>:f   0.0:f
(W)     mov (16|M0)              r122.0<1>:f   0.0:f
(W)     mov (16|M0)              r124.0<1>:f   0.0:f
(W)     mov (16|M0)              r126.0<1>:f   0.0:f
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:ud                   {A@1}
        send.ugm (8|M0)          r16      r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$0} // keys part 0
        send.ugm (8|M0)          r20      r9      null:0  a0.0        0x22403500           {ExBSO,A@1,$1}
        send.ugm (8|M0)          r24      r10     null:0  a0.0        0x22403500           {ExBSO,A@1,$2}
        send.ugm (8|M0)          r28      r11     null:0  a0.0        0x22403500           {ExBSO,A@1,$3}
(W)     mov (1|M0)               r12.0<1>:ud   0x0:uw
(W)     mov (1|M0)               r13.0<1>:ud   0x100:uw
(W)     mov (1|M0)               r14.0<1>:ud   0x200:uw
(W)     mov (1|M0)               r15.0<1>:ud   0x300:uw
(W)     send.slm (1|M0)          r64      r12     null:0  0x0            0x0280F500           {A@1,$8}  // load.slm.d32x64t: query part 0, heads 0, 1
(W)     send.slm (1|M0)          r72      r13     null:0  0x0            0x0280F500           {A@1,$9}  // heads 2, 3
(W)     send.slm (1|M0)          r96      r14     null:0  0x0            0x0280F500           {A@1,$10} // heads 4, 5
(W)     send.slm (1|M0)          r104     r15     null:0  0x0            0x0280F500           {A@1,$11} // heads 6, 7
(W)     mov (1|M0)               r7.5<1>:ud    0x0:ud
// Four turns of two parts: keys of part p in r16-r31, of part p+1 in r48-r63; query heads 0-3 in r64-r79, 4-7 in r96-r111.
// The last turn asks for part 7 again (the addresses stay), so that no load reads past the row.
LPART:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r7.5<0;1,0>:ud    0x3:uw               {A@1}
        sync.allrd                           ($0,$1,$2,$3)
        add (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    128:uw               {A@1}
        add (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    128:uw
        add (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   128:uw
        add (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   128:uw
        send.ugm (8|M0)          r48      r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$4}
        send.ugm (8|M0)          r52      r9      null:0  a0.0        0x22403500           {ExBSO,A@1,$5}
        send.ugm (8|M0)          r56      r10     null:0  a0.0        0x22403500           {ExBSO,A@1,$6}
        send.ugm (8|M0)          r60      r11     null:0  a0.0        0x22403500           {ExBSO,A@1,$7}
        sync.allwr                           ($0,$1,$2,$3,$8,$9)
// part p, heads 0-3
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r67.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r67.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r67.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r31.0<1;1,0>:f    r67.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r18.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r22.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r26.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r30.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r17.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r65.0<1;0>:f      r21.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r25.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r29.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r16.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r64.0<1;0>:f      r20.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r24.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r64.0<1;0>:f      r28.0<1>:f       {F@4}
        add (8|M0)               r32.0<1>:f    r32.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r112.0<1>:f   r112.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r120.0<1>:f   r120.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r71.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r71.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r71.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r31.0<1;1,0>:f    r71.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r18.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r22.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r26.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r70.0<1;0>:f      r30.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:f      r17.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r69.0<1;0>:f      r21.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r69.0<1;0>:f      r25.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r69.0<1;0>:f      r29.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r16.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r68.0<1;0>:f      r20.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r24.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r68.0<1;0>:f      r28.0<1>:f       {F@4}
        add (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r113.0<1>:f   r113.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r121.0<1>:f   r121.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r75.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r75.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r75.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r31.0<1;1,0>:f    r75.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r18.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r22.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r26.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r74.0<1;0>:f      r30.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r17.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r73.0<1;0>:f      r21.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r73.0<1;0>:f      r25.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r73.0<1;0>:f      r29.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r16.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r72.0<1;0>:f      r20.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r24.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r72.0<1;0>:f      r28.0<1>:f       {F@4}
        add (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r42.0<1>:f    r42.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r122.0<1>:f   r122.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r79.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r79.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r79.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r31.0<1;1,0>:f    r79.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r18.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r22.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r26.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r78.0<1;0>:f      r30.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r77.0<1;0>:f      r17.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r77.0<1;0>:f      r21.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r77.0<1;0>:f      r25.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r77.0<1;0>:f      r29.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r16.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:f      r20.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r76.0<1;0>:f      r24.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r76.0<1;0>:f      r28.0<1>:f       {F@4}
        add (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r123.0<1>:f   r123.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
// query part p+1, heads 0-3, into the registers just read
(W)     add (1|M0)               r12.0<1>:ud   r12.0<0;1,0>:ud   0x400:uw             {A@1}
(W)     add (1|M0)               r13.0<1>:ud   r13.0<0;1,0>:ud   0x400:uw
(W)     send.slm (1|M0)          r64      r12     null:0  0x0            0x0280F500           {A@1,$8}
(W)     send.slm (1|M0)          r72      r13     null:0  0x0            0x0280F500           {A@1,$9}
        sync.allwr                           ($10,$11)
// part p, heads 4-7
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r99.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r99.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r99.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r31.0<1;1,0>:f    r99.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r18.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r22.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r98.0<1;0>:f      r26.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r98.0<1;0>:f      r30.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.0<1;0>:f      r17.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r97.0<1;0>:f      r21.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r97.0<1;0>:f      r25.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r97.0<1;0>:f      r29.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:f      r16.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r96.0<1;0>:f      r20.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r96.0<1;0>:f      r24.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r96.0<1;0>:f      r28.0<1>:f       {F@4}
        add (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r124.0<1>:f   r124.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r103.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r103.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r103.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r31.0<1;1,0>:f    r103.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r18.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r102.0<1;0>:f     r22.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r102.0<1;0>:f     r26.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r102.0<1;0>:f     r30.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:f     r17.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r101.0<1;0>:f     r21.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r101.0<1;0>:f     r25.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r101.0<1;0>:f     r29.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r16.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r100.0<1;0>:f     r20.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r100.0<1;0>:f     r24.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r100.0<1;0>:f     r28.0<1>:f       {F@4}
        add (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r45.0<1>:f    r45.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r125.0<1>:f   r125.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r107.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r107.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r107.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r31.0<1;1,0>:f    r107.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r18.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r106.0<1;0>:f     r22.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r26.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r106.0<1;0>:f     r30.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.0<1;0>:f     r17.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r105.0<1;0>:f     r21.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r105.0<1;0>:f     r25.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r105.0<1;0>:f     r29.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r16.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r104.0<1;0>:f     r20.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r104.0<1;0>:f     r24.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r104.0<1;0>:f     r28.0<1>:f       {F@4}
        add (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r46.0<1>:f    r46.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r118.0<1>:f   r118.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r126.0<1>:f   r126.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r111.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r111.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r111.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r31.0<1;1,0>:f    r111.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:f     r18.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r110.0<1;0>:f     r22.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r26.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r110.0<1;0>:f     r30.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.0<1;0>:f     r17.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r109.0<1;0>:f     r21.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r109.0<1;0>:f     r25.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r109.0<1;0>:f     r29.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.0<1;0>:f     r16.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r108.0<1;0>:f     r20.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r24.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r108.0<1;0>:f     r28.0<1>:f       {F@4}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r47.0<1>:f    r47.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r119.0<1>:f   r119.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r127.0<1>:f   r127.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
// query part p+1, heads 4-7
(W)     add (1|M0)               r14.0<1>:ud   r14.0<0;1,0>:ud   0x400:uw             {A@1}
(W)     add (1|M0)               r15.0<1>:ud   r15.0<0;1,0>:ud   0x400:uw
(W)     send.slm (1|M0)          r96      r14     null:0  0x0            0x0280F500           {A@1,$10}
(W)     send.slm (1|M0)          r104     r15     null:0  0x0            0x0280F500           {A@1,$11}
// keys of part p+2 (part 7 again in the last turn)
        sync.allrd                           ($4,$5,$6,$7)
(f1.0)  add (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    128:uw               {A@1}
(f1.0)  add (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    128:uw
(f1.0)  add (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   128:uw
(f1.0)  add (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   128:uw
        send.ugm (8|M0)          r16      r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$0}
        send.ugm (8|M0)          r20      r9      null:0  a0.0        0x22403500           {ExBSO,A@1,$1}
        send.ugm (8|M0)          r24      r10     null:0  a0.0        0x22403500           {ExBSO,A@1,$2}
        send.ugm (8|M0)          r28      r11     null:0  a0.0        0x22403500           {ExBSO,A@1,$3}
        sync.allwr                           ($4,$5,$6,$7,$8,$9)
// part p+1, heads 0-3
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r67.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r67.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r67.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r67.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r50.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r54.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r58.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r62.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r49.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r65.0<1;0>:f      r53.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r57.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r61.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r48.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r64.0<1;0>:f      r52.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r56.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r64.0<1;0>:f      r60.0<1>:f       {F@4}
        add (8|M0)               r32.0<1>:f    r32.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r112.0<1>:f   r112.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r120.0<1>:f   r120.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r71.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r71.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r71.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r71.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r50.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r54.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r58.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r70.0<1;0>:f      r62.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:f      r49.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r69.0<1;0>:f      r53.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r69.0<1;0>:f      r57.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r69.0<1;0>:f      r61.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r48.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r68.0<1;0>:f      r52.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r56.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r68.0<1;0>:f      r60.0<1>:f       {F@4}
        add (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r113.0<1>:f   r113.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r121.0<1>:f   r121.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r75.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r75.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r75.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r75.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r50.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r54.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r58.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r74.0<1;0>:f      r62.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r49.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r73.0<1;0>:f      r53.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r73.0<1;0>:f      r57.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r73.0<1;0>:f      r61.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r48.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r72.0<1;0>:f      r52.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r56.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r72.0<1;0>:f      r60.0<1>:f       {F@4}
        add (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r42.0<1>:f    r42.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r122.0<1>:f   r122.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r79.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r79.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r79.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r79.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r50.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r54.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r58.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r78.0<1;0>:f      r62.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r77.0<1;0>:f      r49.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r77.0<1;0>:f      r53.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r77.0<1;0>:f      r57.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r77.0<1;0>:f      r61.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r48.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:f      r52.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r76.0<1;0>:f      r56.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r76.0<1;0>:f      r60.0<1>:f       {F@4}
        add (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r123.0<1>:f   r123.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
// query part p+2, heads 0-3 (part 7 again in the last turn)
(W&f1.0) add (1|M0)              r12.0<1>:ud   r12.0<0;1,0>:ud   0x400:uw             {A@1}
(W&f1.0) add (1|M0)              r13.0<1>:ud   r13.0<0;1,0>:ud   0x400:uw
(W)     send.slm (1|M0)          r64      r12     null:0  0x0            0x0280F500           {A@1,$8}
(W)     send.slm (1|M0)          r72      r13     null:0  0x0            0x0280F500           {A@1,$9}
        sync.allwr                           ($10,$11)
// part p+1, heads 4-7
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r99.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r99.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r99.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r99.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r50.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r54.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r98.0<1;0>:f      r58.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r98.0<1;0>:f      r62.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.0<1;0>:f      r49.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r97.0<1;0>:f      r53.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r97.0<1;0>:f      r57.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r97.0<1;0>:f      r61.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:f      r48.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r96.0<1;0>:f      r52.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r96.0<1;0>:f      r56.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r96.0<1;0>:f      r60.0<1>:f       {F@4}
        add (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r124.0<1>:f   r124.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r103.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r103.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r103.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r103.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r50.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r102.0<1;0>:f     r54.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r102.0<1;0>:f     r58.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r102.0<1;0>:f     r62.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:f     r49.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r101.0<1;0>:f     r53.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r101.0<1;0>:f     r57.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r101.0<1;0>:f     r61.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r48.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r100.0<1;0>:f     r52.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r100.0<1;0>:f     r56.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r100.0<1;0>:f     r60.0<1>:f       {F@4}
        add (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r45.0<1>:f    r45.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r125.0<1>:f   r125.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r107.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r107.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r107.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r107.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r50.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r106.0<1;0>:f     r54.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r58.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r106.0<1;0>:f     r62.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.0<1;0>:f     r49.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r105.0<1;0>:f     r53.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r105.0<1;0>:f     r57.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r105.0<1;0>:f     r61.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r48.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r104.0<1;0>:f     r52.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r104.0<1;0>:f     r56.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r104.0<1;0>:f     r60.0<1>:f       {F@4}
        add (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r46.0<1>:f    r46.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r118.0<1>:f   r118.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r126.0<1>:f   r126.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r111.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r111.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r111.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r111.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:f     r50.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r110.0<1;0>:f     r54.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r58.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r110.0<1;0>:f     r62.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.0<1;0>:f     r49.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r109.0<1;0>:f     r53.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r109.0<1;0>:f     r57.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r109.0<1;0>:f     r61.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.0<1;0>:f     r48.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r108.0<1;0>:f     r52.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r56.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r108.0<1;0>:f     r60.0<1>:f       {F@4}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    acc0.0<1;1,0>:f                    {F@4}
        add (8|M0)               r47.0<1>:f    r47.0<1;1,0>:f    acc1.0<1;1,0>:f                    {F@4}
        add (8|M0)               r119.0<1>:f   r119.0<1;1,0>:f   acc2.0<1;1,0>:f                    {F@4}
        add (8|M0)               r127.0<1>:f   r127.0<1;1,0>:f   acc3.0<1;1,0>:f                    {F@4}
// query part p+2, heads 4-7
(W&f1.0) add (1|M0)              r14.0<1>:ud   r14.0<0;1,0>:ud   0x400:uw             {A@1}
(W&f1.0) add (1|M0)              r15.0<1>:ud   r15.0<0;1,0>:ud   0x400:uw
(W)     send.slm (1|M0)          r96      r14     null:0  0x0            0x0280F500           {A@1,$10}
(W)     send.slm (1|M0)          r104     r15     null:0  0x0            0x0280F500           {A@1,$11}
(W)     add (1|M0)               r7.5<1>:ud    r7.5<0;1,0>:ud    0x1:uw               {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r7.5<0;1,0>:ud    0x4:uw               {I@1}
(W&f0.0) jmpi                                  LPART
LKEYSDONE:
        sync.allwr                           null
// The first four value rows are asked for before the reductions and the softmax.
(W)     shr (1|M0)               r7.6<1>:ud    r1.6<0;1,0>:ud    2:w                  {A@1}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r7.6<0;1,0>:ud    0x0:uw               {I@1}
(W&f0.0) jmpi                                  LNOQUAD0
(W)     mov (1|M0)               r12.0<1>:ud   r7.4<0;1,0>:ud                    {A@1}
(W)     add (1|M0)               r13.0<1>:ud   r12.0<0;1,0>:ud   r7.3<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r14.0<1>:ud   r13.0<0;1,0>:ud   r7.3<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r15.0<1>:ud   r14.0<0;1,0>:ud   r7.3<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r7.4<1>:ud    r15.0<0;1,0>:ud   r7.3<0;1,0>:ud       {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:ud                   {A@1}
(W)     send.ugm (1|M0)          r49      r12     null:0  a0.0        0x2220D500           {ExBSO,A@1,$0} // load.ugm.d32x16t.a32.bss values
(W)     send.ugm (1|M0)          r51      r13     null:0  a0.0        0x2220D500           {ExBSO,A@1,$1}
(W)     send.ugm (1|M0)          r53      r14     null:0  a0.0        0x2220D500           {ExBSO,A@1,$2}
(W)     send.ugm (1|M0)          r55      r15     null:0  a0.0        0x2220D500           {ExBSO,A@1,$3}
LNOQUAD0:
(W)     and (1|M0)               r4.2<1>:ud    r7.7<0;1,0>:ud    0xFE:uw              {A@1}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:d     r4.2<0;1,0>:d     r1.6<0;1,0>:d        {A@1}
(W&f0.0) jmpi                                  LSCORED
// The eight head sums of a key, reduced as sub_group_reduce_add does ((0+4)+(2+6))+((1+5)+(3+7)), all heads together.
(W)     shl (1|M0)               r8.0<1>:ud    r7.7<0;1,0>:ud    5:w                  {A@1}
(W)     add (1|M0)               r8.0<1>:ud    r8.0<0;1,0>:ud    0x2000:uw            {I@1}
(W)     add (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:ud    0x200:uw             {I@1}
(W)     add (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    0x400:uw             {I@2}
(W)     add (1|M0)               r11.0<1>:ud   r8.0<0;1,0>:ud    0x600:uw             {I@3}
// key 0
(W)     mov (8|M0)               r16.0<1>:ud   r32.0<8;4,1>:ud                   {A@1}
(W)     mov (8|M0)               r17.0<1>:ud   r32.4<8;4,1>:ud
(W)     mov (8|M0)               r18.0<1>:ud   r34.0<8;4,1>:ud
(W)     mov (8|M0)               r19.0<1>:ud   r34.4<8;4,1>:ud
(W)     mov (8|M0)               r20.0<1>:ud   r36.0<8;4,1>:ud
(W)     mov (8|M0)               r21.0<1>:ud   r36.4<8;4,1>:ud
(W)     mov (8|M0)               r22.0<1>:ud   r38.0<8;4,1>:ud
(W)     mov (8|M0)               r23.0<1>:ud   r38.4<8;4,1>:ud
(W)     add (8|M0)               r24.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r25.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r26.0<1>:f    r20.0<1;1,0>:f    r21.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r27.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f       {I@1}
(W)     mov (8|M0)               r16.0<1>:ud   r24.0<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r17.0<1>:ud   r24.2<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r18.0<1>:ud   r26.0<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r19.0<1>:ud   r26.2<4;2,1>:ud                   {F@1}
(W)     add (8|M0)               r20.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r21.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f       {I@1}
(W)     mov (8|M0)               r22.0<1>:ud   r20.0<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r23.0<1>:ud   r20.1<2;1,0>:ud                   {F@1}
(W)     add (8|M0)               r28.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f       {I@1}
(W)     mul (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    0.0625:f             {F@1}
(W)     send.slm (1|M0)          null     r8      r28:1   0x0            0x0200C504           {A@1,$10} // store.slm.d32x8t.a32 coeff[g]
// key 1
(W)     mov (8|M0)               r16.0<1>:ud   r40.0<8;4,1>:ud                   {A@1}
(W)     mov (8|M0)               r17.0<1>:ud   r40.4<8;4,1>:ud
(W)     mov (8|M0)               r18.0<1>:ud   r42.0<8;4,1>:ud
(W)     mov (8|M0)               r19.0<1>:ud   r42.4<8;4,1>:ud
(W)     mov (8|M0)               r20.0<1>:ud   r44.0<8;4,1>:ud
(W)     mov (8|M0)               r21.0<1>:ud   r44.4<8;4,1>:ud
(W)     mov (8|M0)               r22.0<1>:ud   r46.0<8;4,1>:ud
(W)     mov (8|M0)               r23.0<1>:ud   r46.4<8;4,1>:ud
(W)     add (8|M0)               r24.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r25.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r26.0<1>:f    r20.0<1;1,0>:f    r21.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r27.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f       {I@1}
(W)     mov (8|M0)               r16.0<1>:ud   r24.0<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r17.0<1>:ud   r24.2<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r18.0<1>:ud   r26.0<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r19.0<1>:ud   r26.2<4;2,1>:ud                   {F@1}
(W)     add (8|M0)               r20.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r21.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f       {I@1}
(W)     mov (8|M0)               r22.0<1>:ud   r20.0<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r23.0<1>:ud   r20.1<2;1,0>:ud                   {F@1}
(W)     add (8|M0)               r29.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f       {I@1}
(W)     mul (8|M0)               r29.0<1>:f    r29.0<1;1,0>:f    0.0625:f             {F@1}
(W)     send.slm (1|M0)          null     r9      r29:1   0x0            0x0200C504           {A@1,$11}
// key 2
(W)     mov (8|M0)               r16.0<1>:ud   r112.0<8;4,1>:ud                  {A@1}
(W)     mov (8|M0)               r17.0<1>:ud   r112.4<8;4,1>:ud
(W)     mov (8|M0)               r18.0<1>:ud   r114.0<8;4,1>:ud
(W)     mov (8|M0)               r19.0<1>:ud   r114.4<8;4,1>:ud
(W)     mov (8|M0)               r20.0<1>:ud   r116.0<8;4,1>:ud
(W)     mov (8|M0)               r21.0<1>:ud   r116.4<8;4,1>:ud
(W)     mov (8|M0)               r22.0<1>:ud   r118.0<8;4,1>:ud
(W)     mov (8|M0)               r23.0<1>:ud   r118.4<8;4,1>:ud
(W)     add (8|M0)               r24.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r25.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r26.0<1>:f    r20.0<1;1,0>:f    r21.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r27.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f       {I@1}
(W)     mov (8|M0)               r16.0<1>:ud   r24.0<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r17.0<1>:ud   r24.2<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r18.0<1>:ud   r26.0<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r19.0<1>:ud   r26.2<4;2,1>:ud                   {F@1}
(W)     add (8|M0)               r20.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r21.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f       {I@1}
(W)     mov (8|M0)               r22.0<1>:ud   r20.0<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r23.0<1>:ud   r20.1<2;1,0>:ud                   {F@1}
(W)     add (8|M0)               r30.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f       {I@1}
(W)     mul (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    0.0625:f             {F@1}
(W)     send.slm (1|M0)          null     r10     r30:1   0x0            0x0200C504           {A@1,$12}
// key 3
(W)     mov (8|M0)               r16.0<1>:ud   r120.0<8;4,1>:ud                  {A@1}
(W)     mov (8|M0)               r17.0<1>:ud   r120.4<8;4,1>:ud
(W)     mov (8|M0)               r18.0<1>:ud   r122.0<8;4,1>:ud
(W)     mov (8|M0)               r19.0<1>:ud   r122.4<8;4,1>:ud
(W)     mov (8|M0)               r20.0<1>:ud   r124.0<8;4,1>:ud
(W)     mov (8|M0)               r21.0<1>:ud   r124.4<8;4,1>:ud
(W)     mov (8|M0)               r22.0<1>:ud   r126.0<8;4,1>:ud
(W)     mov (8|M0)               r23.0<1>:ud   r126.4<8;4,1>:ud
(W)     add (8|M0)               r24.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r25.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r26.0<1>:f    r20.0<1;1,0>:f    r21.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r27.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f       {I@1}
(W)     mov (8|M0)               r16.0<1>:ud   r24.0<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r17.0<1>:ud   r24.2<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r18.0<1>:ud   r26.0<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r19.0<1>:ud   r26.2<4;2,1>:ud                   {F@1}
(W)     add (8|M0)               r20.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f       {I@1}
(W)     add (8|M0)               r21.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f       {I@1}
(W)     mov (8|M0)               r22.0<1>:ud   r20.0<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r23.0<1>:ud   r20.1<2;1,0>:ud                   {F@1}
(W)     add (8|M0)               r31.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f       {I@1}
(W)     mul (8|M0)               r31.0<1>:f    r31.0<1;1,0>:f    0.0625:f             {F@1}
(W)     send.slm (1|M0)          null     r11     r31:1   0x0            0x0200C504           {A@1,$13}
LSCORED:
        sync.allrd
(W)     send.slm (1|M0)          r15      r0      null:0  0x0            0x0210001F           {A@1,$14}
(W)     mov (8|M0)               null<1>:ud    r15.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r5      null:0  0x0            0x02000004           {A@2,$15}
(W)     sync.bar                             null
// Softmax: subgroup g < 8 takes head g. Weights of lane l of register j belong to key 8j + l.
(W)     and (1|M0)               r4.2<1>:ud    r7.7<0;1,0>:ud    0xFE:uw
(W)     cmp (1|M0)    (ge)f0.0   null<1>:d     r4.2<0;1,0>:d     0x8:w                {A@1}
(W&f0.0) jmpi                                  LSOFTDONE
(W)     shl (1|M0)               r4.0<1>:ud    r7.7<0;1,0>:ud    2:w
(W)     add (1|M0)               r4.0<1>:ud    r4.0<0;1,0>:ud    0x2000:uw            {I@1}
        shl (8|M0)               r64.0<1>:ud   r6.0<1;1,0>:ud    5:w
        add (8|M0)               r64.0<1>:ud   r64.0<1;1,0>:ud   r4.0<0;1,0>:ud       {A@1}
        add (8|M0)               r65.0<1>:ud   r64.0<1;1,0>:ud   0x100:uw             {I@1}
        add (8|M0)               r66.0<1>:ud   r64.0<1;1,0>:ud   0x200:uw             {I@2}
        add (8|M0)               r67.0<1>:ud   r64.0<1;1,0>:ud   0x300:uw             {I@3}
        add (8|M0)               r68.0<1>:ud   r64.0<1;1,0>:ud   0x400:uw             {I@4}
        add (8|M0)               r69.0<1>:ud   r64.0<1;1,0>:ud   0x500:uw             {I@5}
        add (8|M0)               r70.0<1>:ud   r64.0<1;1,0>:ud   0x600:uw             {I@6}
        add (8|M0)               r71.0<1>:ud   r64.0<1;1,0>:ud   0x700:uw             {I@7}
        send.slm (8|M0)          r72      r64     null:0  0x0            0x02100500           {A@1,$4} // load.slm.d32.a32
        send.slm (8|M0)          r73      r65     null:0  0x0            0x02100500           {A@1,$5}
        send.slm (8|M0)          r74      r66     null:0  0x0            0x02100500           {A@1,$6}
        send.slm (8|M0)          r75      r67     null:0  0x0            0x02100500           {A@1,$7}
        send.slm (8|M0)          r76      r68     null:0  0x0            0x02100500           {A@1,$8}
        send.slm (8|M0)          r77      r69     null:0  0x0            0x02100500           {A@1,$9}
        send.slm (8|M0)          r78      r70     null:0  0x0            0x02100500           {A@1,$10}
        send.slm (8|M0)          r79      r71     null:0  0x0            0x02100500           {A@1,$11}
// r112 peak, r113 total
(W)     shl (1|M0)               r4.0<1>:ud    r7.7<0;1,0>:ud    2:w                  {A@1}
(W)     add (1|M0)               r4.1<1>:ud    r4.0<0;1,0>:ud    0x2800:uw            {I@1}
(W)     add (1|M0)               r4.3<1>:ud    r4.0<0;1,0>:ud    0x2820:uw            {I@2}
(W)     add (1|M0)               r4.4<1>:ud    r4.0<0;1,0>:ud    0x2840:uw            {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    r4.1<0;1,0>:ud                    {I@3}
(W)     mov (1|M0)               r9.0<1>:ud    r4.3<0;1,0>:ud                    {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   r4.4<0;1,0>:ud                    {I@3}
(W)     send.slm (1|M0)          r112     r8      null:0  0x0            0x02108500           {A@1,$12} // load.slm.d32x1t.a32 peak
(W)     send.slm (1|M0)          r113     r9      null:0  0x0            0x02108500           {A@1,$13} // total
// r96+j: the key of each lane; keys at or past the chunk's count score -inf.
(W)     mov (8|M0)               r96.0<1>:ud   r6.0<1;1,0>:ud
(W)     add (8|M0)               r97.0<1>:ud   r6.0<1;1,0>:ud    8:uw
(W)     add (8|M0)               r98.0<1>:ud   r6.0<1;1,0>:ud    16:uw
(W)     add (8|M0)               r99.0<1>:ud   r6.0<1;1,0>:ud    24:uw
(W)     add (8|M0)               r100.0<1>:ud  r6.0<1;1,0>:ud    32:uw
(W)     add (8|M0)               r101.0<1>:ud  r6.0<1;1,0>:ud    40:uw
(W)     add (8|M0)               r102.0<1>:ud  r6.0<1;1,0>:ud    48:uw
(W)     add (8|M0)               r103.0<1>:ud  r6.0<1;1,0>:ud    56:uw
        sync.allwr                           ($4,$5,$6,$7,$8,$9,$10,$11)
        cmp (8|M0)    (lt)f0.0   null<1>:d     r96.0<1;1,0>:d    r1.6<0;1,0>:d        {A@1}
(~f0.0) mov (8|M0)               r72.0<1>:f    -inf:f                              {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r97.0<1;1,0>:d    r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r73.0<1>:f    -inf:f                              {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r98.0<1;1,0>:d    r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r74.0<1>:f    -inf:f                              {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r99.0<1;1,0>:d    r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r75.0<1>:f    -inf:f                              {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r100.0<1;1,0>:d   r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r76.0<1>:f    -inf:f                              {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r101.0<1;1,0>:d   r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r77.0<1>:f    -inf:f                              {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r102.0<1;1,0>:d   r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r78.0<1>:f    -inf:f                              {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r103.0<1;1,0>:d   r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r79.0<1>:f    -inf:f                              {A@1}
// local max per lane in key order, then the sum tree of sub_group_reduce_max
(W)     mov (8|M0)               r114.0<1>:f   -inf:f                              {A@1}
        sel (8|M0)    (ge)f0.0   r114.0<1>:f   r114.0<1;1,0>:f   r72.0<1;1,0>:f       {A@1}
        sel (8|M0)    (ge)f0.0   r114.0<1>:f   r114.0<1;1,0>:f   r73.0<1;1,0>:f       {F@1}
        sel (8|M0)    (ge)f0.0   r114.0<1>:f   r114.0<1;1,0>:f   r74.0<1;1,0>:f       {F@1}
        sel (8|M0)    (ge)f0.0   r114.0<1>:f   r114.0<1;1,0>:f   r75.0<1;1,0>:f       {F@1}
        sel (8|M0)    (ge)f0.0   r114.0<1>:f   r114.0<1;1,0>:f   r76.0<1;1,0>:f       {F@1}
        sel (8|M0)    (ge)f0.0   r114.0<1>:f   r114.0<1;1,0>:f   r77.0<1;1,0>:f       {F@1}
        sel (8|M0)    (ge)f0.0   r114.0<1>:f   r114.0<1;1,0>:f   r78.0<1;1,0>:f       {F@1}
        sel (8|M0)    (ge)f0.0   r114.0<1>:f   r114.0<1;1,0>:f   r79.0<1;1,0>:f       {F@1}
(W)     mov (4|M0)               r115.0<1>:ud  r114.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r116.0<1>:f   r114.0<1;1,0>:f   r115.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r117.0<1>:ud  r116.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r118.0<1>:f   r116.0<1;1,0>:f   r117.0<1;1,0>:f      {A@1}
(W)     sel (1|M0)    (ge)f0.0   r119.0<1>:f   r118.0<0;1,0>:f   r118.1<0;1,0>:f      {F@1}
        sync.allwr                           ($12,$13)
// next peak = max(peak, reduced); weight = exp2((score - next) * log2 e), in place; then masked keys weigh 0.
(W)     sel (1|M0)    (ge)f0.0   r120.0<1>:f   r112.0<0;1,0>:f   r119.0<0;1,0>:f      {A@1}
        add (8|M0)               r72.0<1>:f    r72.0<1;1,0>:f    -r120.0<0;1,0>:f     {A@1}
        add (8|M0)               r73.0<1>:f    r73.0<1;1,0>:f    -r120.0<0;1,0>:f
        add (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    -r120.0<0;1,0>:f
        add (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    -r120.0<0;1,0>:f
        add (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    -r120.0<0;1,0>:f
        add (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    -r120.0<0;1,0>:f
        add (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    -r120.0<0;1,0>:f
        add (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    -r120.0<0;1,0>:f
        mul (8|M0)               r72.0<1>:f    r72.0<1;1,0>:f    1.442695e+00:f       {F@7}
        mul (8|M0)               r73.0<1>:f    r73.0<1;1,0>:f    1.442695e+00:f       {F@7}
        mul (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    1.442695e+00:f       {F@7}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    1.442695e+00:f       {F@7}
        mul (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    1.442695e+00:f       {F@7}
        mul (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    1.442695e+00:f       {F@7}
        mul (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    1.442695e+00:f       {F@7}
        mul (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    1.442695e+00:f       {F@7}
        sync.nop                             null                             {A@1}
        math.exp (8|M0)          r104.0<1>:f   r72.0<1;1,0>:f                    {$4}
        math.exp (8|M0)          r105.0<1>:f   r73.0<1;1,0>:f                    {$5}
        math.exp (8|M0)          r106.0<1>:f   r74.0<1;1,0>:f                    {$6}
        math.exp (8|M0)          r107.0<1>:f   r75.0<1;1,0>:f                    {$7}
        math.exp (8|M0)          r108.0<1>:f   r76.0<1;1,0>:f                    {$8}
        math.exp (8|M0)          r109.0<1>:f   r77.0<1;1,0>:f                    {$9}
        math.exp (8|M0)          r110.0<1>:f   r78.0<1;1,0>:f                    {$10}
        math.exp (8|M0)          r111.0<1>:f   r79.0<1;1,0>:f                    {$11}
        sync.allwr                           ($4,$5,$6,$7,$8,$9,$10,$11)
        cmp (8|M0)    (lt)f0.0   null<1>:d     r96.0<1;1,0>:d    r1.6<0;1,0>:d
(~f0.0) mov (8|M0)               r104.0<1>:f   0.0:f                               {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r97.0<1;1,0>:d    r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r105.0<1>:f   0.0:f                               {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r98.0<1;1,0>:d    r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r106.0<1>:f   0.0:f                               {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r99.0<1;1,0>:d    r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r107.0<1>:f   0.0:f                               {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r100.0<1;1,0>:d   r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r108.0<1>:f   0.0:f                               {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r101.0<1;1,0>:d   r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r109.0<1>:f   0.0:f                               {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r102.0<1;1,0>:d   r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r110.0<1>:f   0.0:f                               {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r103.0<1;1,0>:d   r1.6<0;1,0>:d        {F@1}
(~f0.0) mov (8|M0)               r111.0<1>:f   0.0:f                               {A@1}
// the weights go back to coeff [key][head]; then their sum per lane in key order and the tree of sub_group_reduce_add
        send.slm (8|M0)          null     r64     r104:1  0x0            0x02000504           {A@1,$4} // store.slm.d32.a32
        send.slm (8|M0)          null     r65     r105:1  0x0            0x02000504           {A@1,$5}
        send.slm (8|M0)          null     r66     r106:1  0x0            0x02000504           {A@1,$6}
        send.slm (8|M0)          null     r67     r107:1  0x0            0x02000504           {A@1,$7}
        send.slm (8|M0)          null     r68     r108:1  0x0            0x02000504           {A@1,$8}
        send.slm (8|M0)          null     r69     r109:1  0x0            0x02000504           {A@1,$9}
        send.slm (8|M0)          null     r70     r110:1  0x0            0x02000504           {A@1,$10}
        send.slm (8|M0)          null     r71     r111:1  0x0            0x02000504           {A@1,$11}
(W)     mov (8|M0)               r114.0<1>:f   0.0:f
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   r104.0<1;1,0>:f      {A@1}
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   r105.0<1;1,0>:f      {F@1}
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   r106.0<1;1,0>:f      {F@1}
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   r107.0<1;1,0>:f      {F@1}
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   r108.0<1;1,0>:f      {F@1}
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   r109.0<1;1,0>:f      {F@1}
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   r110.0<1;1,0>:f      {F@1}
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   r111.0<1;1,0>:f      {F@1}
(W)     mov (4|M0)               r115.0<1>:ud  r114.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r116.0<1>:f   r114.0<1;1,0>:f   r115.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r117.0<1>:ud  r116.2<1;1,0>:ud                  {F@1}
(W)     add (2|M0)               r118.0<1>:f   r116.0<1;1,0>:f   r117.0<1;1,0>:f      {A@1}
(W)     add (1|M0)               r119.0<1>:f   r118.0<0;1,0>:f   r118.1<0;1,0>:f      {F@1}
// decay = exp2((peak - next) * log2 e); total = total * decay + sum
(W)     add (1|M0)               r121.0<1>:f   r112.0<0;1,0>:f   -r120.0<0;1,0>:f
(W)     mul (1|M0)               r121.0<1>:f   r121.0<0;1,0>:f   1.442695e+00:f       {F@1}
(W)     math.exp (1|M0)          r122.0<1>:f   r121.0<0;1,0>:f                    {@1,$14}
        sync.nop                             null                             {$14.dst}
(W)     mad (1|M0)               r123.0<1>:f   r119.0<0;0>:f     r122.0<0;0>:f     r113.0<0>:f       {A@1}
(W)     send.slm (1|M0)          null     r10     r122:1  0x0            0x02008504           {A@1,$14} // keep
(W)     send.slm (1|M0)          null     r9      r123:1  0x0            0x02008504           {A@1,$12} // total
(W)     send.slm (1|M0)          null     r8      r120:1  0x0            0x02008504           {A@1,$13} // peak
LSOFTDONE:
        sync.allrd
(W)     send.slm (1|M0)          r15      r0      null:0  0x0            0x0210001F           {A@1,$14}
(W)     mov (8|M0)               null<1>:ud    r15.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r5      null:0  0x0            0x02000004           {A@2,$15}
(W)     sync.bar                             null
// Value sums: acc[h] = acc[h] * keep[h], then += value * weight key by key. acc[h] is r80+2h (channels 16g+0..7) and
// r81+2h (16g+8..15). Four value rows are asked for while the four before them are summed: A into r49-r56 with weights
// in r32-r35, B into r57-r64 with weights in r36-r39. A row starts at an odd register: its channels 0..7 are then odd
// where their sum is even, so no `mad` reads three registers of one parity.
(W)     mov (1|M0)               r8.0<1>:ud    0x2840:uw
(W)     send.slm (1|M0)          r114     r8      null:0  0x0            0x0210C500           {A@1,$8} // load.slm.d32x8t.a32 keep
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r7.6<0;1,0>:ud    0x0:uw
(W)     mov (1|M0)               r112.0<1>:ud  0x2000:uw
(W)     mov (1|M0)               r7.5<1>:ud    0x0:ud
        sync.nop                             null                             {$8.dst}
(W)     mul (16|M0)              r80.0<1>:f    r80.0<1;1,0>:f    r114.0<0;1,0>:f      {A@1}
(W)     mul (16|M0)              r82.0<1>:f    r82.0<1;1,0>:f    r114.1<0;1,0>:f
(W)     mul (16|M0)              r84.0<1>:f    r84.0<1;1,0>:f    r114.2<0;1,0>:f
(W)     mul (16|M0)              r86.0<1>:f    r86.0<1;1,0>:f    r114.3<0;1,0>:f
(W)     mul (16|M0)              r88.0<1>:f    r88.0<1;1,0>:f    r114.4<0;1,0>:f
(W)     mul (16|M0)              r90.0<1>:f    r90.0<1;1,0>:f    r114.5<0;1,0>:f
(W)     mul (16|M0)              r92.0<1>:f    r92.0<1;1,0>:f    r114.6<0;1,0>:f
(W)     mul (16|M0)              r94.0<1>:f    r94.0<1;1,0>:f    r114.7<0;1,0>:f
(W&f0.0) jmpi                                  LTAIL
(W)     send.slm (1|M0)          r32      r112    null:0  0x0            0x0240E500           {A@1,$8} // load.slm.d32x32t.a32 weights A
LQUADA:
(W)     add (1|M0)               r4.0<1>:ud    r7.5<0;1,0>:ud    0x1:uw               {A@1}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r4.0<0;1,0>:ud    r7.6<0;1,0>:ud       {I@1}
(W&f0.0) jmpi                                  LNOB
(W)     mov (1|M0)               r8.0<1>:ud    r7.4<0;1,0>:ud                    {A@1}
(W)     add (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:ud    r7.3<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    r7.3<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:ud   r7.3<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r7.4<1>:ud    r11.0<0;1,0>:ud   r7.3<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r57      r8      null:0  a0.0        0x2220D500           {ExBSO,A@1,$4}
(W)     send.ugm (1|M0)          r59      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$5}
(W)     send.ugm (1|M0)          r61      r10     null:0  a0.0        0x2220D500           {ExBSO,A@1,$6}
(W)     send.ugm (1|M0)          r63      r11     null:0  a0.0        0x2220D500           {ExBSO,A@1,$7}
(W)     add (1|M0)               r113.0<1>:ud  r112.0<0;1,0>:ud  0x80:uw              {A@1}
(W)     send.slm (1|M0)          r36      r113    null:0  0x0            0x0240E500           {A@1,$9} // weights B
LNOB:
        sync.allwr                           ($0,$1,$2,$3,$8)
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r49.0<1;0>:f      r32.0<0>:f       {F@1}
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r50.0<1;0>:f      r32.0<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r49.0<1;0>:f      r32.1<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r50.0<1;0>:f      r32.1<0>:f
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r49.0<1;0>:f      r32.2<0>:f
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r50.0<1;0>:f      r32.2<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r49.0<1;0>:f      r32.3<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r50.0<1;0>:f      r32.3<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r49.0<1;0>:f      r32.4<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r50.0<1;0>:f      r32.4<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r49.0<1;0>:f      r32.5<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r50.0<1;0>:f      r32.5<0>:f
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r49.0<1;0>:f      r32.6<0>:f
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r50.0<1;0>:f      r32.6<0>:f
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      r49.0<1;0>:f      r32.7<0>:f
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      r50.0<1;0>:f      r32.7<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r51.0<1;0>:f      r33.0<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r52.0<1;0>:f      r33.0<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r51.0<1;0>:f      r33.1<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r52.0<1;0>:f      r33.1<0>:f
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r51.0<1;0>:f      r33.2<0>:f
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r52.0<1;0>:f      r33.2<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r51.0<1;0>:f      r33.3<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r52.0<1;0>:f      r33.3<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r51.0<1;0>:f      r33.4<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r52.0<1;0>:f      r33.4<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r51.0<1;0>:f      r33.5<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r52.0<1;0>:f      r33.5<0>:f
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r51.0<1;0>:f      r33.6<0>:f
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r52.0<1;0>:f      r33.6<0>:f
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      r51.0<1;0>:f      r33.7<0>:f
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      r52.0<1;0>:f      r33.7<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r53.0<1;0>:f      r34.0<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r54.0<1;0>:f      r34.0<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r53.0<1;0>:f      r34.1<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r54.0<1;0>:f      r34.1<0>:f
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r53.0<1;0>:f      r34.2<0>:f
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r54.0<1;0>:f      r34.2<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r53.0<1;0>:f      r34.3<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r54.0<1;0>:f      r34.3<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r53.0<1;0>:f      r34.4<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r54.0<1;0>:f      r34.4<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r53.0<1;0>:f      r34.5<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r54.0<1;0>:f      r34.5<0>:f
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r53.0<1;0>:f      r34.6<0>:f
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r54.0<1;0>:f      r34.6<0>:f
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      r53.0<1;0>:f      r34.7<0>:f
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      r54.0<1;0>:f      r34.7<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r55.0<1;0>:f      r35.0<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r56.0<1;0>:f      r35.0<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r55.0<1;0>:f      r35.1<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r56.0<1;0>:f      r35.1<0>:f
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r55.0<1;0>:f      r35.2<0>:f
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r56.0<1;0>:f      r35.2<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r55.0<1;0>:f      r35.3<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r56.0<1;0>:f      r35.3<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r55.0<1;0>:f      r35.4<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r56.0<1;0>:f      r35.4<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r55.0<1;0>:f      r35.5<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r56.0<1;0>:f      r35.5<0>:f
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r55.0<1;0>:f      r35.6<0>:f
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r56.0<1;0>:f      r35.6<0>:f
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      r55.0<1;0>:f      r35.7<0>:f
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      r56.0<1;0>:f      r35.7<0>:f
(W)     add (1|M0)               r7.5<1>:ud    r7.5<0;1,0>:ud    0x1:uw               {A@1}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r7.5<0;1,0>:ud    r7.6<0;1,0>:ud       {I@1}
(W&f0.0) jmpi                                  LTAIL
(W)     add (1|M0)               r4.0<1>:ud    r7.5<0;1,0>:ud    0x1:uw
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r4.0<0;1,0>:ud    r7.6<0;1,0>:ud       {I@1}
(W&f0.0) jmpi                                  LNOA
(W)     mov (1|M0)               r12.0<1>:ud   r7.4<0;1,0>:ud                    {A@1}
(W)     add (1|M0)               r13.0<1>:ud   r12.0<0;1,0>:ud   r7.3<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r14.0<1>:ud   r13.0<0;1,0>:ud   r7.3<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r15.0<1>:ud   r14.0<0;1,0>:ud   r7.3<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r7.4<1>:ud    r15.0<0;1,0>:ud   r7.3<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r49      r12     null:0  a0.0        0x2220D500           {ExBSO,A@1,$0}
(W)     send.ugm (1|M0)          r51      r13     null:0  a0.0        0x2220D500           {ExBSO,A@1,$1}
(W)     send.ugm (1|M0)          r53      r14     null:0  a0.0        0x2220D500           {ExBSO,A@1,$2}
(W)     send.ugm (1|M0)          r55      r15     null:0  a0.0        0x2220D500           {ExBSO,A@1,$3}
(W)     add (1|M0)               r112.0<1>:ud  r113.0<0;1,0>:ud  0x80:uw              {A@1}
(W)     send.slm (1|M0)          r32      r112    null:0  0x0            0x0240E500           {A@1,$8}
LNOA:
        sync.allwr                           ($4,$5,$6,$7,$9)
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r57.0<1;0>:f      r36.0<0>:f       {F@1}
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r58.0<1;0>:f      r36.0<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r57.0<1;0>:f      r36.1<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r58.0<1;0>:f      r36.1<0>:f
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r57.0<1;0>:f      r36.2<0>:f
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r58.0<1;0>:f      r36.2<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r57.0<1;0>:f      r36.3<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r58.0<1;0>:f      r36.3<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r57.0<1;0>:f      r36.4<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r58.0<1;0>:f      r36.4<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r57.0<1;0>:f      r36.5<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r58.0<1;0>:f      r36.5<0>:f
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r57.0<1;0>:f      r36.6<0>:f
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r58.0<1;0>:f      r36.6<0>:f
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      r57.0<1;0>:f      r36.7<0>:f
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      r58.0<1;0>:f      r36.7<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r59.0<1;0>:f      r37.0<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r60.0<1;0>:f      r37.0<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r59.0<1;0>:f      r37.1<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r60.0<1;0>:f      r37.1<0>:f
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r59.0<1;0>:f      r37.2<0>:f
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r60.0<1;0>:f      r37.2<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r59.0<1;0>:f      r37.3<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r60.0<1;0>:f      r37.3<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r59.0<1;0>:f      r37.4<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r60.0<1;0>:f      r37.4<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r59.0<1;0>:f      r37.5<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r60.0<1;0>:f      r37.5<0>:f
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r59.0<1;0>:f      r37.6<0>:f
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r60.0<1;0>:f      r37.6<0>:f
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      r59.0<1;0>:f      r37.7<0>:f
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      r60.0<1;0>:f      r37.7<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r61.0<1;0>:f      r38.0<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r62.0<1;0>:f      r38.0<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r61.0<1;0>:f      r38.1<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r62.0<1;0>:f      r38.1<0>:f
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r61.0<1;0>:f      r38.2<0>:f
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r62.0<1;0>:f      r38.2<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r61.0<1;0>:f      r38.3<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r62.0<1;0>:f      r38.3<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r61.0<1;0>:f      r38.4<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r62.0<1;0>:f      r38.4<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r61.0<1;0>:f      r38.5<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r62.0<1;0>:f      r38.5<0>:f
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r61.0<1;0>:f      r38.6<0>:f
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r62.0<1;0>:f      r38.6<0>:f
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      r61.0<1;0>:f      r38.7<0>:f
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      r62.0<1;0>:f      r38.7<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r63.0<1;0>:f      r39.0<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r64.0<1;0>:f      r39.0<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r63.0<1;0>:f      r39.1<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r64.0<1;0>:f      r39.1<0>:f
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r63.0<1;0>:f      r39.2<0>:f
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r64.0<1;0>:f      r39.2<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r63.0<1;0>:f      r39.3<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r64.0<1;0>:f      r39.3<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r63.0<1;0>:f      r39.4<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r64.0<1;0>:f      r39.4<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r63.0<1;0>:f      r39.5<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r64.0<1;0>:f      r39.5<0>:f
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r63.0<1;0>:f      r39.6<0>:f
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r64.0<1;0>:f      r39.6<0>:f
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      r63.0<1;0>:f      r39.7<0>:f
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      r64.0<1;0>:f      r39.7<0>:f
(W)     add (1|M0)               r7.5<1>:ud    r7.5<0;1,0>:ud    0x1:uw               {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r7.5<0;1,0>:ud    r7.6<0;1,0>:ud       {I@1}
(W&f0.0) jmpi                                  LQUADA
// The keys past the last whole four, one row at a time.
LTAIL:
(W)     shl (1|M0)               r7.5<1>:ud    r7.6<0;1,0>:ud    2:w                  {A@1}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r7.5<0;1,0>:ud    r1.6<0;1,0>:ud       {I@1}
(W&f0.0) jmpi                                  LCHUNKEND
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:ud                   {A@1}
LSINGLE:
(W)     mov (1|M0)               r12.0<1>:ud   r7.4<0;1,0>:ud                    {A@1}
(W)     add (1|M0)               r7.4<1>:ud    r7.4<0;1,0>:ud    r7.3<0;1,0>:ud       {I@1}
(W)     shl (1|M0)               r112.0<1>:ud  r7.5<0;1,0>:ud    5:w
(W)     add (1|M0)               r112.0<1>:ud  r112.0<0;1,0>:ud  0x2000:uw            {I@1}
(W)     send.ugm (1|M0)          r49      r12     null:0  a0.0        0x2220D500           {ExBSO,A@1,$0}
(W)     send.slm (1|M0)          r32      r112    null:0  0x0            0x0210C500           {A@1,$8} // load.slm.d32x8t.a32 weights
        sync.allwr                           ($0,$8)
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r49.0<1;0>:f      r32.0<0>:f       {F@1}
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r50.0<1;0>:f      r32.0<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r49.0<1;0>:f      r32.1<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r50.0<1;0>:f      r32.1<0>:f
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r49.0<1;0>:f      r32.2<0>:f
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r50.0<1;0>:f      r32.2<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r49.0<1;0>:f      r32.3<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r50.0<1;0>:f      r32.3<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r49.0<1;0>:f      r32.4<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r50.0<1;0>:f      r32.4<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r49.0<1;0>:f      r32.5<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r50.0<1;0>:f      r32.5<0>:f
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r49.0<1;0>:f      r32.6<0>:f
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r50.0<1;0>:f      r32.6<0>:f
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      r49.0<1;0>:f      r32.7<0>:f
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      r50.0<1;0>:f      r32.7<0>:f
(W)     add (1|M0)               r7.5<1>:ud    r7.5<0;1,0>:ud    0x1:uw               {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r7.5<0;1,0>:ud    r1.6<0;1,0>:ud       {I@1}
(W&f0.0) jmpi                                  LSINGLE
LCHUNKEND:
(W)     add (1|M0)               r1.5<1>:ud    r1.5<0;1,0>:ud    0x1:uw               {A@1}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r1.5<0;1,0>:ud    r1.4<0;1,0>:ud       {I@1}
(W&f0.0) jmpi                                  LSTORE
// The next chunk rewrites the weights: every thread has read them first.
        sync.allrd
(W)     send.slm (1|M0)          r15      r0      null:0  0x0            0x0210001F           {A@1,$14}
(W)     mov (8|M0)               null<1>:ud    r15.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r5      null:0  0x0            0x02000004           {A@2,$15}
(W)     sync.bar                             null
(W)     jmpi                                   LCHUNK
// The threads' 16 sums of each head pass through SLM (the query's 8 KB, read no more) as [head][256], so that every
// thread stores whole 64-byte lines: head h's partial starts off = 0, 8, .., 56 bytes into a line, and thread j (1-15)
// stores floats [16j - off/4, 16j + 16 - off/4). Thread g < 8 stores the two pieces at the ends of head g's partial.
// Thread 0 stores line 1 again (the same values) and every head's peak and total.
// By the token count (group count y): one token stores directly, as the extra barrier costs it 10 %; from 32 tokens
// (17 MB of partials, twice the L2) the lines go past the L3 (cache setting 5), below that through it.
LSTORE:
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r2.4<0;1,0>:ud    0x2:uw               {A@1}
(W&f0.0) jmpi                                  LDIRECT
(W)     shl (1|M0)               r8.0<1>:ud    r7.7<0;1,0>:ud    6:w                  {A@1}
(W)     add (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:ud    0x400:uw             {I@1}
(W)     add (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    0x800:uw             {I@2}
(W)     add (1|M0)               r11.0<1>:ud   r8.0<0;1,0>:ud    0xC00:uw             {I@3}
(W)     add (1|M0)               r12.0<1>:ud   r8.0<0;1,0>:ud    0x1000:uw            {I@4}
(W)     add (1|M0)               r13.0<1>:ud   r8.0<0;1,0>:ud    0x1400:uw            {I@5}
(W)     add (1|M0)               r14.0<1>:ud   r8.0<0;1,0>:ud    0x1800:uw            {I@6}
(W)     add (1|M0)               r15.0<1>:ud   r8.0<0;1,0>:ud    0x1C00:uw            {I@7}
(W)     send.slm (1|M0)          null     r8      r80:2   0x0            0x0200D504           {A@1,$0} // store.slm.d32x16t.a32
(W)     send.slm (1|M0)          null     r9      r82:2   0x0            0x0200D504           {A@1,$1}
(W)     send.slm (1|M0)          null     r10     r84:2   0x0            0x0200D504           {A@1,$2}
(W)     send.slm (1|M0)          null     r11     r86:2   0x0            0x0200D504           {A@1,$3}
(W)     send.slm (1|M0)          null     r12     r88:2   0x0            0x0200D504           {A@1,$4}
(W)     send.slm (1|M0)          null     r13     r90:2   0x0            0x0200D504           {A@1,$5}
(W)     send.slm (1|M0)          null     r14     r92:2   0x0            0x0200D504           {A@1,$6}
(W)     send.slm (1|M0)          null     r15     r94:2   0x0            0x0200D504           {A@1,$7}
        sync.allrd
(W)     send.slm (1|M0)          r16      r0      null:0  0x0            0x0210001F           {A@1,$14}
(W)     mov (8|M0)               null<1>:ud    r16.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r5      null:0  0x0            0x02000004           {A@2,$15}
(W)     sync.bar                             null
// r20: head h's partial bytes; r22: its SLM source for line j; r23: where line j goes. j = max(g, 1).
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:ud    r7.7<0;1,0>:ud    0x1:uw               {A@1}
(W)     shl (1|M0)               r4.1<1>:ud    r4.1<0;1,0>:ud    6:w                  {I@1}
        mul (8|M0)               r20.0<1>:ud   r7.2<0;1,0>:ud    r6.0<2;1,0>:uw
        add (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r7.1<0;1,0>:ud       {I@1}
        and (8|M0)               r21.0<1>:ud   r20.0<1;1,0>:ud   0x3F:uw              {I@1}
        shl (8|M0)               r22.0<1>:ud   r6.0<1;1,0>:ud    10:w
        add (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    r4.1<0;1,0>:d        {I@1}
        add (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    -r21.0<1;1,0>:d      {I@1}
        add (8|M0)               r23.0<1>:d    r20.0<1;1,0>:d    -r21.0<1;1,0>:d      {I@4}
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    r4.1<0;1,0>:d        {I@1}
(W)     mov (1|M0)               r8.0<1>:ud    r22.0<0;1,0>:ud                   {I@1}
(W)     mov (1|M0)               r9.0<1>:ud    r22.1<0;1,0>:ud
(W)     mov (1|M0)               r10.0<1>:ud   r22.2<0;1,0>:ud
(W)     mov (1|M0)               r11.0<1>:ud   r22.3<0;1,0>:ud
(W)     mov (1|M0)               r12.0<1>:ud   r22.4<0;1,0>:ud
(W)     mov (1|M0)               r13.0<1>:ud   r22.5<0;1,0>:ud
(W)     mov (1|M0)               r14.0<1>:ud   r22.6<0;1,0>:ud
(W)     mov (1|M0)               r15.0<1>:ud   r22.7<0;1,0>:ud
(W)     mov (1|M0)               r24.0<1>:ud   r23.0<0;1,0>:ud
(W)     mov (1|M0)               r25.0<1>:ud   r23.1<0;1,0>:ud
(W)     mov (1|M0)               r26.0<1>:ud   r23.2<0;1,0>:ud
(W)     mov (1|M0)               r27.0<1>:ud   r23.3<0;1,0>:ud
(W)     mov (1|M0)               r28.0<1>:ud   r23.4<0;1,0>:ud
(W)     mov (1|M0)               r29.0<1>:ud   r23.5<0;1,0>:ud
(W)     mov (1|M0)               r30.0<1>:ud   r23.6<0;1,0>:ud
(W)     mov (1|M0)               r31.0<1>:ud   r23.7<0;1,0>:ud
(W)     send.slm (1|M0)          r32      r8      null:0  0x0            0x0220D500           {A@1,$0} // load.slm.d32x16t.a32
(W)     send.slm (1|M0)          r34      r9      null:0  0x0            0x0220D500           {A@1,$1}
(W)     send.slm (1|M0)          r36      r10     null:0  0x0            0x0220D500           {A@1,$2}
(W)     send.slm (1|M0)          r38      r11     null:0  0x0            0x0220D500           {A@1,$3}
(W)     send.slm (1|M0)          r40      r12     null:0  0x0            0x0220D500           {A@1,$4}
(W)     send.slm (1|M0)          r42      r13     null:0  0x0            0x0220D500           {A@1,$5}
(W)     send.slm (1|M0)          r44      r14     null:0  0x0            0x0220D500           {A@1,$6}
(W)     send.slm (1|M0)          r46      r15     null:0  0x0            0x0220D500           {A@1,$7}
// The end pieces of head e = g & 7: floats [0, 16) in r48-r49 and [240, 256) in r50-r51.
(W)     and (1|M0)               r4.2<1>:ud    r7.7<0;1,0>:ud    0x7:uw
(W)     shl (1|M0)               r17.0<1>:ud   r4.2<0;1,0>:ud    10:w                 {I@1}
(W)     add (1|M0)               r18.0<1>:ud   r17.0<0;1,0>:ud   0x3C0:uw             {I@1}
(W)     send.slm (1|M0)          r48      r17     null:0  0x0            0x0220D500           {A@1,$8}
(W)     send.slm (1|M0)          r50      r18     null:0  0x0            0x0220D500           {A@1,$9}
// r4.3 = that partial's bytes, r4.5 = 16 - off/4; r4.6 = 256 for g >= 8, which store neither piece.
(W)     mul (1|M0)               r4.3<1>:ud    r4.2<0;1,0>:ud    r7.4<0;1,0>:uw       {A@1}
(W)     add (1|M0)               r4.3<1>:ud    r4.3<0;1,0>:ud    r7.1<0;1,0>:ud       {I@1}
(W)     and (1|M0)               r4.4<1>:ud    r4.3<0;1,0>:ud    0x3F:uw              {I@1}
(W)     shr (1|M0)               r4.4<1>:ud    r4.4<0;1,0>:ud    2:w                  {I@1}
(W)     add (1|M0)               r4.5<1>:d     -r4.4<0;1,0>:d    16:w                 {I@1}
(W)     and (1|M0)               r4.6<1>:ud    r7.7<0;1,0>:ud    0x8:uw
(W)     shl (1|M0)               r4.6<1>:ud    r4.6<0;1,0>:ud    5:w                  {I@1}
        add (8|M0)               r52.0<1>:d    r6.0<1;1,0>:d     r4.6<0;1,0>:d        {I@1}
        add (8|M0)               r53.0<1>:d    r52.0<1;1,0>:d    8:w                  {I@1}
        add (8|M0)               r54.0<1>:d    r6.0<1;1,0>:d     -r4.6<0;1,0>:d
        add (8|M0)               r55.0<1>:d    r54.0<1;1,0>:d    8:w                  {I@1}
        shl (8|M0)               r56.0<1>:ud   r6.0<1;1,0>:ud    2:w
        add (8|M0)               r56.0<1>:ud   r56.0<1;1,0>:ud   r4.3<0;1,0>:ud       {I@1}
        add (8|M0)               r57.0<1>:ud   r56.0<1;1,0>:ud   32:w                 {I@1}
        add (8|M0)               r58.0<1>:ud   r56.0<1;1,0>:ud   960:w                {I@2}
        add (8|M0)               r59.0<1>:ud   r56.0<1;1,0>:ud   992:w                {I@3}
(W)     mov (1|M0)               r62.0<1>:ud   0x2800:uw
(W)     mov (1|M0)               r63.0<1>:ud   0x2820:uw
(W)     send.slm (1|M0)          r60      r62     null:0  0x0            0x0210C500           {A@1,$12} // load.slm.d32x8t.a32 peak
(W)     send.slm (1|M0)          r61      r63     null:0  0x0            0x0210C500           {A@1,$13} // total
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:ud                   {A@1}
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$6,$7)
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r2.4<0;1,0>:ud    0x20:uw              {A@1}
(W&f0.0) jmpi                                  LUNCACHED
(W)     send.ugm (1|M0)          null     r24     r32:2   a0.0        0x2200C704           {ExBSO,A@1,$0} // store.ugm.d64x8t.a32.bss
(W)     send.ugm (1|M0)          null     r25     r34:2   a0.0        0x2200C704           {ExBSO,A@1,$1}
(W)     send.ugm (1|M0)          null     r26     r36:2   a0.0        0x2200C704           {ExBSO,A@1,$2}
(W)     send.ugm (1|M0)          null     r27     r38:2   a0.0        0x2200C704           {ExBSO,A@1,$3}
(W)     send.ugm (1|M0)          null     r28     r40:2   a0.0        0x2200C704           {ExBSO,A@1,$4}
(W)     send.ugm (1|M0)          null     r29     r42:2   a0.0        0x2200C704           {ExBSO,A@1,$5}
(W)     send.ugm (1|M0)          null     r30     r44:2   a0.0        0x2200C704           {ExBSO,A@1,$6}
(W)     send.ugm (1|M0)          null     r31     r46:2   a0.0        0x2200C704           {ExBSO,A@1,$7}
(W)     jmpi                                   LSTORED
LUNCACHED:
(W)     send.ugm (1|M0)          null     r24     r32:2   a0.0        0x220AC704           {ExBSO,A@1,$0} // store.ugm.d64x8t.a32.bss, L3 uncached
(W)     send.ugm (1|M0)          null     r25     r34:2   a0.0        0x220AC704           {ExBSO,A@1,$1}
(W)     send.ugm (1|M0)          null     r26     r36:2   a0.0        0x220AC704           {ExBSO,A@1,$2}
(W)     send.ugm (1|M0)          null     r27     r38:2   a0.0        0x220AC704           {ExBSO,A@1,$3}
(W)     send.ugm (1|M0)          null     r28     r40:2   a0.0        0x220AC704           {ExBSO,A@1,$4}
(W)     send.ugm (1|M0)          null     r29     r42:2   a0.0        0x220AC704           {ExBSO,A@1,$5}
(W)     send.ugm (1|M0)          null     r30     r44:2   a0.0        0x220AC704           {ExBSO,A@1,$6}
(W)     send.ugm (1|M0)          null     r31     r46:2   a0.0        0x220AC704           {ExBSO,A@1,$7}
LSTORED:
        add (8|M0)               r64.0<1>:ud   r20.0<1;1,0>:ud   1024:uw              {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:ud    r7.7<0;1,0>:ud    0x0:uw
        sync.allwr                           ($12,$13)
(f0.0)  send.ugm (8|M0)          null     r64     r60:2   a0.0        0x22001504           {ExBSO,A@1,$14} // store.ugm.d32x2.a32.bss
        cmp (8|M0)    (lt)f0.0   null<1>:d     r52.0<1;1,0>:d    r4.5<0;1,0>:d        {A@1}
        cmp (8|M0)    (lt)f0.1   null<1>:d     r53.0<1;1,0>:d    r4.5<0;1,0>:d
        cmp (8|M0)    (ge)f1.0   null<1>:d     r54.0<1;1,0>:d    r4.5<0;1,0>:d
        cmp (8|M0)    (ge)f1.1   null<1>:d     r55.0<1;1,0>:d    r4.5<0;1,0>:d
        sync.allwr                           ($8,$9)
(f0.0)  send.ugm (8|M0)          null     r56     r48:1   a0.0        0x22000504           {ExBSO,A@1,$8} // store.ugm.d32.a32.bss
(f0.1)  send.ugm (8|M0)          null     r57     r49:1   a0.0        0x22000504           {ExBSO,A@1,$9}
(f1.0)  send.ugm (8|M0)          null     r58     r50:1   a0.0        0x22000504           {ExBSO,A@1,$10}
(f1.1)  send.ugm (8|M0)          null     r59     r51:1   a0.0        0x22000504           {ExBSO,A@1,$11}
(W)     jmpi                                   LEND
// One token: every thread's 16 sums of each head straight to the partials, then subgroup 0 the peaks and totals.
LDIRECT:
(W)     shl (1|M0)               r4.0<1>:ud    r7.7<0;1,0>:ud    6:w                  {A@1}
(W)     add (1|M0)               r8.0<1>:ud    r7.1<0;1,0>:ud    r4.0<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:ud    r7.2<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    r7.2<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:ud   r7.2<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r12.0<1>:ud   r11.0<0;1,0>:ud   r7.2<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r13.0<1>:ud   r12.0<0;1,0>:ud   r7.2<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r14.0<1>:ud   r13.0<0;1,0>:ud   r7.2<0;1,0>:ud       {I@1}
(W)     add (1|M0)               r15.0<1>:ud   r14.0<0;1,0>:ud   r7.2<0;1,0>:ud       {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:ud                   {A@1}
(W)     send.ugm (1|M0)          null     r8      r80:2   a0.0        0x2200C704           {ExBSO,A@1,$0} // store.ugm.d64x8t.a32.bss
(W)     send.ugm (1|M0)          null     r9      r82:2   a0.0        0x2200C704           {ExBSO,A@1,$1}
(W)     send.ugm (1|M0)          null     r10     r84:2   a0.0        0x2200C704           {ExBSO,A@1,$2}
(W)     send.ugm (1|M0)          null     r11     r86:2   a0.0        0x2200C704           {ExBSO,A@1,$3}
(W)     send.ugm (1|M0)          null     r12     r88:2   a0.0        0x2200C704           {ExBSO,A@1,$4}
(W)     send.ugm (1|M0)          null     r13     r90:2   a0.0        0x2200C704           {ExBSO,A@1,$5}
(W)     send.ugm (1|M0)          null     r14     r92:2   a0.0        0x2200C704           {ExBSO,A@1,$6}
(W)     send.ugm (1|M0)          null     r15     r94:2   a0.0        0x2200C704           {ExBSO,A@1,$7}
(W)     mov (1|M0)               r16.0<1>:ud   0x2800:uw
(W)     mov (1|M0)               r17.0<1>:ud   0x2820:uw
(W)     send.slm (1|M0)          r18      r16     null:0  0x0            0x0210C500           {A@1,$8} // load.slm.d32x8t.a32 peak
(W)     send.slm (1|M0)          r19      r17     null:0  0x0            0x0210C500           {A@1,$9} // total
        mul (8|M0)               r20.0<1>:ud   r7.2<0;1,0>:ud    r6.0<2;1,0>:uw       {A@1}
        add (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r7.1<0;1,0>:ud       {I@1}
        add (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   1024:uw              {I@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:ud    r7.7<0;1,0>:ud    0x0:uw
        sync.allwr                           ($8,$9)
(f0.0)  send.ugm (8|M0)          null     r20     r18:2   a0.0        0x22001504           {ExBSO,A@1,$10} // store.ugm.d32x2.a32.bss
(W)     jmpi                                   LEND
LEND:
        sync.allrd
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                    {A@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1}
(W)     mov (16|M0)              null<1>:ud    0x31E8DA03:ud
(W)     mov (16|M0)              null<1>:ud    0x9B503006:ud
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
