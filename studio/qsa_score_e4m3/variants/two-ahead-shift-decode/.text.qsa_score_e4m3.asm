// qsa_score_e4m3: load-ahead-shift-decode with the loop unrolled twice and two key buffers, so that each key block is asked for
// two trips ahead: A in r101..r104 ($2), B in r29..r32 ($1). Everything else as there, with the same additions in the same order.
// Registers: blocks r2.0, stride r2.1 (words r2.2 low, r2.3 high), num_groups r2.2:d; r35 thread payload; token r36.0, visible
// r36.1, b r36.2, b step r36.3; score offset step r21.1, key offset step r21.3, b + 2 steps r21.4, 2 steps r21.6; key byte
// offset of the last load r26, score byte offset r27, score r28; query r37..r100 (float4 column i = h * 4 + c in
// r(37 + 4 i)..r(40 + 4 i), x y z w); raw key dwords A r101..r104, B r29..r32 (column c in the c-th); decoded key r106..r121
// (column c, component k in r(106 + 4 c + k)); head sums r8..r11; reductions r12..r25; NaN test r122..r125.
// Flags: f0.1 b < visible (store), f1.0 the block two trips on exists (load), f1.1 NaN lanes.
L0:
// r127 = address of the payload (the thread payload's base, 64-byte aligned).
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: cross-thread payload, the arguments (blocks, stride, num_groups and the surface offsets), into r2-r3.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r35.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r36.0<1>:d    r35.7<0;1,0>:d                   {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// The token's step entry: steps + token * 16 bytes, surface offset in a0.0.
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:ud    r36.0<0;1,0>:d    4:w               {I@2}
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
// visible = (position + 1) / 4; a token that sees no more than `blocks` blocks does not select.
(W)     add (1|M0)               r3.1<1>:d     r5.0<0;1,0>:d     1:w               {Compacted,$1.dst}
(W)     shr (1|M0)               r36.1<1>:ud   r3.1<0;1,0>:ud    2:w               {I@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r36.1<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          Lexit                 Lexit
// b = group x * 16 + subgroup; no block for this subgroup (b >= visible): end of thread.
L224:
(W)     shl (1|M0)               r3.1<1>:d     r35.1<0;1,0>:d    4:w               {Compacted}
(W)     add (1|M0)               r36.2<1>:d    r35.8<0;1,0>:ub   r3.1<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r36.2<0;1,0>:ud   r36.1<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          Lexit                 Lexit
// The sixteen query byte offsets, as before: (token * 128 + i * 8 + lane) * 16.
L280:
(W)     shl (1|M0)               r3.1<1>:d     r36.0<0;1,0>:d    7:w               {Compacted}
        mov (8|M0)               r4.0<1>:w     0x76543210:v
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        or (8|M0)                r5.0<1>:d     r3.1<0;1,0>:d     r4.0<1;1,0>:w    {I@2}
        shl (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@1}
(W)     shl (1|M0)               r36.3<1>:d    r2.2<0;1,0>:d     4:w
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     128:w               {Compacted,I@2}
        add (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     256:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     384:w               {Compacted}
        or (8|M0)                r10.0<1>:d    r6.0<1;1,0>:d     512:w               {Compacted}
        add (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     640:w               {Compacted}
        add (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     768:w               {Compacted}
        add (8|M0)               r13.0<1>:d    r6.0<1;1,0>:d     896:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r6.0<1;1,0>:d     1024:w               {Compacted}
        add (8|M0)               r15.0<1>:d    r6.0<1;1,0>:d     1152:w               {Compacted}
        add (8|M0)               r16.0<1>:d    r6.0<1;1,0>:d     1280:w               {Compacted}
        add (8|M0)               r17.0<1>:d    r6.0<1;1,0>:d     1408:w               {Compacted}
        or (8|M0)                r5.0<1>:d     r6.0<1;1,0>:d     1536:w               {Compacted}
        add (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     1664:w               {Compacted}
        add (8|M0)               r19.0<1>:d    r6.0<1;1,0>:d     1792:w               {Compacted}
        add (8|M0)               r20.0<1>:d    r6.0<1;1,0>:d     1920:w               {Compacted}
// Loop state: score byte offset (token * stride + b) * 4 in r27 and its step, key byte offset b * 128 in r26 and its step.
(W)     mul (1|M0)               r27.0<1>:d    r36.0<0;1,0>:d    r2.2<0;1,0>:uw
(W)     mul (1|M0)               r21.5<1>:d    r36.0<0;1,0>:d    r2.3<0;1,0>:uw
(W)     shl (1|M0)               r21.1<1>:d    r36.3<0;1,0>:d    2:w                 {A@1}
(W)     shl (1|M0)               r21.3<1>:d    r36.3<0;1,0>:d    7:w
(W)     shl (1|M0)               r21.5<1>:d    r21.5<0;1,0>:d    16:w                {I@3}
(W)     shl (1|M0)               r26.0<1>:d    r36.2<0;1,0>:d    7:w
(W)     add (1|M0)               r27.0<1>:d    r27.0<0;1,0>:d    r21.5<0;1,0>:d      {I@2}
(W)     add (1|M0)               r27.0<1>:d    r27.0<0;1,0>:d    r36.2<0;1,0>:d      {I@1}
(W)     shl (1|M0)               r27.0<1>:d    r27.0<0;1,0>:d    2:w                 {I@1}
(W)     shl (1|M0)               r21.6<1>:d    r36.3<0;1,0>:d    1:w                 {A@1}
// The first key block, ahead of the query.
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r36.2<0;1,0>:ud   r36.1<0;1,0>:ud
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W&f0.1) send.ugm (1|M0)         r101     r26     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r37      r6      null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r41      r7      null:0  a0.0        0x22403500           {ExBSO,$4}
        send.ugm (8|M0)          r45      r8      null:0  a0.0        0x22403500           {ExBSO,$5}
        send.ugm (8|M0)          r49      r9      null:0  a0.0        0x22403500           {ExBSO,$6}
        send.ugm (8|M0)          r53      r10     null:0  a0.0        0x22403500           {ExBSO,$7}
        send.ugm (8|M0)          r57      r11     null:0  a0.0        0x22403500           {ExBSO,$8}
        send.ugm (8|M0)          r61      r12     null:0  a0.0        0x22403500           {ExBSO,$9}
        send.ugm (8|M0)          r65      r13     null:0  a0.0        0x22403500           {ExBSO,$10}
        send.ugm (8|M0)          r69      r14     null:0  a0.0        0x22403500           {ExBSO,$11}
        send.ugm (8|M0)          r73      r15     null:0  a0.0        0x22403500           {ExBSO,$12}
        send.ugm (8|M0)          r77      r16     null:0  a0.0        0x22403500           {ExBSO,$13}
        send.ugm (8|M0)          r81      r17     null:0  a0.0        0x22403500           {ExBSO,$14}
        send.ugm (8|M0)          r85      r5      null:0  a0.0        0x22403500           {ExBSO,$15}
        send.ugm (8|M0)          r89      r18     null:0  a0.0        0x22403500           {ExBSO,$0}
        send.ugm (8|M0)          r93      r19     null:0  a0.0        0x22403500           {ExBSO,$1}
        send.ugm (8|M0)          r97      r20     null:0  a0.0        0x22403500           {ExBSO,$2}
(W)     sync.allwr                           null
// The second key block, if this thread has one: b + step.
(W)     add (1|M0)               r26.0<1>:d    r26.0<0;1,0>:d    r21.3<0;1,0>:d      {A@1}
(W)     add (1|M0)               r21.4<1>:d    r36.2<0;1,0>:d    r36.3<0;1,0>:d
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r21.4<0;1,0>:ud   r36.1<0;1,0>:ud  {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W&f1.0) send.ugm (1|M0)         r29      r26     null:0  a0.0        0x2240E500           {ExBSO,A@1,$1} // load.ugm.d32x32t.a32.bss[a0.0]
// Loop over this subgroup's blocks, two a round: b = r36.2 (b += num_groups * 16 per block, until b >= visible).
Lloop:
// ---- Block b from buffer A.
(W)     sync.nop                             null                             {A@1}
(W)     sync.nop                             null                             {$2.dst}
// NaN test of the whole key block: a byte is 0x7F or 0xFF iff (byte & 0x7F) + 1 sets bit 7.
        and (8|M0)               r122.0<1>:ud  r101.0<1;1,0>:ud  0x7F7F7F7F:ud
        and (8|M0)               r123.0<1>:ud  r102.0<1;1,0>:ud  0x7F7F7F7F:ud
        and (8|M0)               r124.0<1>:ud  r103.0<1;1,0>:ud  0x7F7F7F7F:ud
        and (8|M0)               r125.0<1>:ud  r104.0<1;1,0>:ud  0x7F7F7F7F:ud
        add (8|M0)               r122.0<1>:ud  r122.0<1;1,0>:ud  0x01010101:ud  {I@4}
        add (8|M0)               r123.0<1>:ud  r123.0<1;1,0>:ud  0x01010101:ud  {I@4}
        add (8|M0)               r124.0<1>:ud  r124.0<1;1,0>:ud  0x01010101:ud  {I@4}
        add (8|M0)               r125.0<1>:ud  r125.0<1;1,0>:ud  0x01010101:ud  {I@4}
        bfn.0xFE (8|M0)          r122.0<1>:ud  r122.0<1;0>:ud    r123.0<1;0>:ud    r124.0<1>:ud   {I@2}
        bfn.0xFE (8|M0)          r122.0<1>:ud  r122.0<1;0>:ud    r125.0<1;0>:ud    r125.0<1>:ud   {I@1}
        and (8|M0)    (ne)f1.1   null<1>:ud    r122.0<1;1,0>:ud  0x80808080:ud  {I@1}
// Decode the four columns: each byte to bits 24..31, shifted back by 4 so that its sign lands in bit 31 and exponent and
// mantissa in bits 20..26, masked, times 2^120.
        shl (8|M0)               r106.0<1>:d   r101.0<1;1,0>:d   24:w
        shl (8|M0)               r107.0<1>:d   r101.0<1;1,0>:d   16:w
        shl (8|M0)               r108.0<1>:d   r101.0<1;1,0>:d   8:w
        asr (8|M0)               r109.0<1>:d   r101.0<1;1,0>:d   4:w
        asr (8|M0)               r106.0<1>:d   r106.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r107.0<1>:d   r107.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   4:w                 {I@4}
        and (8|M0)               r109.0<1>:ud  r109.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r106.0<1>:ud  r106.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r107.0<1>:ud  r107.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r108.0<1>:ud  r108.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        mul (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   1.329228e+36:f      {I@4}
        mul (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   1.329228e+36:f      {I@3}
        mul (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   1.329228e+36:f      {I@2}
        mul (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   1.329228e+36:f      {I@1}
        shl (8|M0)               r110.0<1>:d   r102.0<1;1,0>:d   24:w
        shl (8|M0)               r111.0<1>:d   r102.0<1;1,0>:d   16:w
        shl (8|M0)               r112.0<1>:d   r102.0<1;1,0>:d   8:w
        asr (8|M0)               r113.0<1>:d   r102.0<1;1,0>:d   4:w
        asr (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r111.0<1>:d   r111.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r112.0<1>:d   r112.0<1;1,0>:d   4:w                 {I@4}
        and (8|M0)               r113.0<1>:ud  r113.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r110.0<1>:ud  r110.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r111.0<1>:ud  r111.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r112.0<1>:ud  r112.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        mul (8|M0)               r113.0<1>:f   r113.0<1;1,0>:f   1.329228e+36:f      {I@4}
        mul (8|M0)               r110.0<1>:f   r110.0<1;1,0>:f   1.329228e+36:f      {I@3}
        mul (8|M0)               r111.0<1>:f   r111.0<1;1,0>:f   1.329228e+36:f      {I@2}
        mul (8|M0)               r112.0<1>:f   r112.0<1;1,0>:f   1.329228e+36:f      {I@1}
        shl (8|M0)               r114.0<1>:d   r103.0<1;1,0>:d   24:w
        shl (8|M0)               r115.0<1>:d   r103.0<1;1,0>:d   16:w
        shl (8|M0)               r116.0<1>:d   r103.0<1;1,0>:d   8:w
        asr (8|M0)               r117.0<1>:d   r103.0<1;1,0>:d   4:w
        asr (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   4:w                 {I@4}
        and (8|M0)               r117.0<1>:ud  r117.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r114.0<1>:ud  r114.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r115.0<1>:ud  r115.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   1.329228e+36:f      {I@4}
        mul (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   1.329228e+36:f      {I@3}
        mul (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   1.329228e+36:f      {I@2}
        mul (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   1.329228e+36:f      {I@1}
        shl (8|M0)               r118.0<1>:d   r104.0<1;1,0>:d   24:w
        shl (8|M0)               r119.0<1>:d   r104.0<1;1,0>:d   16:w
        shl (8|M0)               r120.0<1>:d   r104.0<1;1,0>:d   8:w
        asr (8|M0)               r121.0<1>:d   r104.0<1;1,0>:d   4:w
        asr (8|M0)               r118.0<1>:d   r118.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r119.0<1>:d   r119.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r120.0<1>:d   r120.0<1;1,0>:d   4:w                 {I@4}
        and (8|M0)               r121.0<1>:ud  r121.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r118.0<1>:ud  r118.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r119.0<1>:ud  r119.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r120.0<1>:ud  r120.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        mul (8|M0)               r121.0<1>:f   r121.0<1;1,0>:f   1.329228e+36:f      {I@4}
        mul (8|M0)               r118.0<1>:f   r118.0<1;1,0>:f   1.329228e+36:f      {I@3}
        mul (8|M0)               r119.0<1>:f   r119.0<1;1,0>:f   1.329228e+36:f      {I@2}
        mul (8|M0)               r120.0<1>:f   r120.0<1;1,0>:f   1.329228e+36:f      {I@1}
// A NaN byte anywhere in the block makes every head's dot NaN, which counts as 0: put one NaN into the lane that saw it.
(f1.1)  mov (8|M0)               r106.0<1>:f   qnan(0x3FFFFF):f                    {A@1}
// The block two trips on, into the buffer just read. r26 is shared by both buffers' loads: wait until the other one's send has
// read it.
(W)     add (1|M0)               r21.4<1>:d    r36.2<0;1,0>:d    r21.6<0;1,0>:d
(W)     sync.nop                             null                             {$1.src}
(W)     add (1|M0)               r26.0<1>:d    r26.0<0;1,0>:d    r21.3<0;1,0>:d
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r21.4<0;1,0>:ud   r36.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W&f1.0) send.ugm (1|M0)         r101     r26     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // load.ugm.d32x32t.a32.bss[a0.0]
// Column 0: per head a chain w, z, y, x, the four heads in acc0..3; the last mad writes the head's sum.
        mul (8|M0)               acc0.0<1>:f   r109.0<1;1,0>:f   r40.0<1;1,0>:f      {F@7}
        mul (8|M0)               acc1.0<1>:f   r109.0<1;1,0>:f   r56.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r109.0<1;1,0>:f   r72.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r109.0<1;1,0>:f   r88.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.0<1;0>:f     r39.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r108.0<1;0>:f     r55.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r71.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r108.0<1;0>:f     r87.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r107.0<1;0>:f     r38.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r107.0<1;0>:f     r54.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r107.0<1;0>:f     r70.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r107.0<1;0>:f     r86.0<1>:f       {F@4}
        mad (8|M0)               r8.0<1>:f     acc0.0<1;0>:f     r106.0<1;0>:f     r37.0<1>:f       {F@4}
        mad (8|M0)               r9.0<1>:f     acc1.0<1;0>:f     r106.0<1;0>:f     r53.0<1>:f       {F@4}
        mad (8|M0)               r10.0<1>:f    acc2.0<1;0>:f     r106.0<1;0>:f     r69.0<1>:f       {F@4}
        mad (8|M0)               r11.0<1>:f    acc3.0<1;0>:f     r106.0<1;0>:f     r85.0<1>:f       {F@4}
// Column 1, then added to the head sums.
        mul (8|M0)               acc0.0<1>:f   r113.0<1;1,0>:f   r44.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r113.0<1;1,0>:f   r60.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r113.0<1;1,0>:f   r76.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r113.0<1;1,0>:f   r92.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r112.0<1;0>:f     r43.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r112.0<1;0>:f     r59.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r112.0<1;0>:f     r75.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r112.0<1;0>:f     r91.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:f     r42.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r111.0<1;0>:f     r58.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r111.0<1;0>:f     r74.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r111.0<1;0>:f     r90.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:f     r41.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r110.0<1;0>:f     r57.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r73.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r110.0<1;0>:f     r89.0<1>:f       {F@4}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f     {F@4}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     acc1.0<1;1,0>:f     {F@4}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    acc2.0<1;1,0>:f     {F@4}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    acc3.0<1;1,0>:f     {F@4}
// Column 2.
        mul (8|M0)               acc0.0<1>:f   r117.0<1;1,0>:f   r48.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r117.0<1;1,0>:f   r64.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r117.0<1;1,0>:f   r80.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r117.0<1;1,0>:f   r96.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:f     r47.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r116.0<1;0>:f     r63.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r116.0<1;0>:f     r79.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r116.0<1;0>:f     r95.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r115.0<1;0>:f     r46.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r115.0<1;0>:f     r62.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r115.0<1;0>:f     r78.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r115.0<1;0>:f     r94.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r114.0<1;0>:f     r45.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.0<1;0>:f     r61.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r114.0<1;0>:f     r77.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r114.0<1;0>:f     r93.0<1>:f       {F@4}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f     {F@4}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     acc1.0<1;1,0>:f     {F@4}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    acc2.0<1;1,0>:f     {F@4}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    acc3.0<1;1,0>:f     {F@4}
// Column 3.
        mul (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:f   r52.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r121.0<1;1,0>:f   r68.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r121.0<1;1,0>:f   r84.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r121.0<1;1,0>:f   r100.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r120.0<1;0>:f     r51.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r120.0<1;0>:f     r67.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r120.0<1;0>:f     r83.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r120.0<1;0>:f     r99.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r119.0<1;0>:f     r50.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r119.0<1;0>:f     r66.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r119.0<1;0>:f     r82.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r119.0<1;0>:f     r98.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r118.0<1;0>:f     r49.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r118.0<1;0>:f     r65.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r118.0<1;0>:f     r81.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r118.0<1;0>:f     r97.0<1>:f       {F@4}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f     {F@4}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     acc1.0<1;1,0>:f     {F@4}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    acc2.0<1;1,0>:f     {F@4}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    acc3.0<1;1,0>:f     {F@4}
// Each head's subgroup sum, ((l0 + l4) + (l2 + l6)) + ((l1 + l5) + (l3 + l7)), the four transposed: r24 lane h = head h.
(W)     mov (8|M0)               r12.0<1>:ud   r8.0<8;4,1>:ud                      {F@1}
(W)     mov (8|M0)               r13.0<1>:ud   r8.4<8;4,1>:ud                      {F@1}
(W)     mov (8|M0)               r14.0<1>:ud   r10.0<8;4,1>:ud                     {F@1}
(W)     mov (8|M0)               r15.0<1>:ud   r10.4<8;4,1>:ud                     {F@1}
(W)     add (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f    r13.0<1;1,0>:f     {I@3}
(W)     add (8|M0)               r17.0<1>:f    r14.0<1;1,0>:f    r15.0<1;1,0>:f     {I@1}
(W)     mov (8|M0)               r18.0<1>:ud   r16.0<4;2,1>:ud                     {F@1}
(W)     mov (8|M0)               r19.0<1>:ud   r16.2<4;2,1>:ud                     {F@1}
(W)     add (8|M0)               r20.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f     {I@1}
(W)     mov (4|M0)               r22.0<1>:ud   r20.0<2;1,0>:ud                     {F@1}
(W)     mov (4|M0)               r23.0<1>:ud   r20.1<2;1,0>:ud                     {F@1}
(W)     add (4|M0)               r24.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f     {I@1}
// score = max(h0, 0) + max(h1, 0) + max(h2, 0) + max(h3, 0) + 0.0 (the last 0.0 gives +0 where every head is -0).
(W)     sel (4|M0)    (ge)f0.0   r25.0<1>:f    r24.0<1;1,0>:f    0.0:f              {F@1}
(W)     sync.nop                             null                             {$3.src}
(W)     add (1|M0)               r28.0<1>:f    r25.0<0;1,0>:f    r25.1<0;1,0>:f     {F@1}
(W)     add (1|M0)               r28.0<1>:f    r28.0<0;1,0>:f    r25.2<0;1,0>:f     {F@1}
(W)     add (1|M0)               r28.0<1>:f    r28.0<0;1,0>:f    r25.3<0;1,0>:f     {F@1}
(W)     add (1|M0)               r28.0<1>:f    r28.0<0;1,0>:f    0.0:f              {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W&f0.1) send.ugm (1|M0)         null     r27     r28:1   a0.0        0x22008504           {ExBSO,A@1,$3} // store.ugm.d32x1t.a32.bss[a0.0]
// b += num_groups * 16; on to buffer B while b < visible.
(W)     add (1|M0)               r36.2<1>:d    r36.3<0;1,0>:d    r36.2<0;1,0>:d
(W)     sync.nop                             null                             {$3.src}
(W)     add (1|M0)               r27.0<1>:d    r27.0<0;1,0>:d    r21.1<0;1,0>:d
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r36.2<0;1,0>:ud   r36.1<0;1,0>:ud  {I@2}
(~f0.1) goto (8|M0)                          Lexit                 Lexit
// ---- Block b from buffer B.
(W)     sync.nop                             null                             {A@1}
(W)     sync.nop                             null                             {$1.dst}
        and (8|M0)               r122.0<1>:ud  r29.0<1;1,0>:ud   0x7F7F7F7F:ud
        and (8|M0)               r123.0<1>:ud  r30.0<1;1,0>:ud   0x7F7F7F7F:ud
        and (8|M0)               r124.0<1>:ud  r31.0<1;1,0>:ud   0x7F7F7F7F:ud
        and (8|M0)               r125.0<1>:ud  r32.0<1;1,0>:ud   0x7F7F7F7F:ud
        add (8|M0)               r122.0<1>:ud  r122.0<1;1,0>:ud  0x01010101:ud  {I@4}
        add (8|M0)               r123.0<1>:ud  r123.0<1;1,0>:ud  0x01010101:ud  {I@4}
        add (8|M0)               r124.0<1>:ud  r124.0<1;1,0>:ud  0x01010101:ud  {I@4}
        add (8|M0)               r125.0<1>:ud  r125.0<1;1,0>:ud  0x01010101:ud  {I@4}
        bfn.0xFE (8|M0)          r122.0<1>:ud  r122.0<1;0>:ud    r123.0<1;0>:ud    r124.0<1>:ud   {I@2}
        bfn.0xFE (8|M0)          r122.0<1>:ud  r122.0<1;0>:ud    r125.0<1;0>:ud    r125.0<1>:ud   {I@1}
        and (8|M0)    (ne)f1.1   null<1>:ud    r122.0<1;1,0>:ud  0x80808080:ud  {I@1}
        shl (8|M0)               r106.0<1>:d   r29.0<1;1,0>:d    24:w
        shl (8|M0)               r107.0<1>:d   r29.0<1;1,0>:d    16:w
        shl (8|M0)               r108.0<1>:d   r29.0<1;1,0>:d    8:w
        asr (8|M0)               r109.0<1>:d   r29.0<1;1,0>:d    4:w
        asr (8|M0)               r106.0<1>:d   r106.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r107.0<1>:d   r107.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   4:w                 {I@4}
        and (8|M0)               r109.0<1>:ud  r109.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r106.0<1>:ud  r106.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r107.0<1>:ud  r107.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r108.0<1>:ud  r108.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        mul (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   1.329228e+36:f      {I@4}
        mul (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   1.329228e+36:f      {I@3}
        mul (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   1.329228e+36:f      {I@2}
        mul (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   1.329228e+36:f      {I@1}
        shl (8|M0)               r110.0<1>:d   r30.0<1;1,0>:d    24:w
        shl (8|M0)               r111.0<1>:d   r30.0<1;1,0>:d    16:w
        shl (8|M0)               r112.0<1>:d   r30.0<1;1,0>:d    8:w
        asr (8|M0)               r113.0<1>:d   r30.0<1;1,0>:d    4:w
        asr (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r111.0<1>:d   r111.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r112.0<1>:d   r112.0<1;1,0>:d   4:w                 {I@4}
        and (8|M0)               r113.0<1>:ud  r113.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r110.0<1>:ud  r110.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r111.0<1>:ud  r111.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r112.0<1>:ud  r112.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        mul (8|M0)               r113.0<1>:f   r113.0<1;1,0>:f   1.329228e+36:f      {I@4}
        mul (8|M0)               r110.0<1>:f   r110.0<1;1,0>:f   1.329228e+36:f      {I@3}
        mul (8|M0)               r111.0<1>:f   r111.0<1;1,0>:f   1.329228e+36:f      {I@2}
        mul (8|M0)               r112.0<1>:f   r112.0<1;1,0>:f   1.329228e+36:f      {I@1}
        shl (8|M0)               r114.0<1>:d   r31.0<1;1,0>:d    24:w
        shl (8|M0)               r115.0<1>:d   r31.0<1;1,0>:d    16:w
        shl (8|M0)               r116.0<1>:d   r31.0<1;1,0>:d    8:w
        asr (8|M0)               r117.0<1>:d   r31.0<1;1,0>:d    4:w
        asr (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   4:w                 {I@4}
        and (8|M0)               r117.0<1>:ud  r117.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r114.0<1>:ud  r114.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r115.0<1>:ud  r115.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   1.329228e+36:f      {I@4}
        mul (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   1.329228e+36:f      {I@3}
        mul (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   1.329228e+36:f      {I@2}
        mul (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   1.329228e+36:f      {I@1}
        shl (8|M0)               r118.0<1>:d   r32.0<1;1,0>:d    24:w
        shl (8|M0)               r119.0<1>:d   r32.0<1;1,0>:d    16:w
        shl (8|M0)               r120.0<1>:d   r32.0<1;1,0>:d    8:w
        asr (8|M0)               r121.0<1>:d   r32.0<1;1,0>:d    4:w
        asr (8|M0)               r118.0<1>:d   r118.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r119.0<1>:d   r119.0<1;1,0>:d   4:w                 {I@4}
        asr (8|M0)               r120.0<1>:d   r120.0<1;1,0>:d   4:w                 {I@4}
        and (8|M0)               r121.0<1>:ud  r121.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r118.0<1>:ud  r118.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r119.0<1>:ud  r119.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        and (8|M0)               r120.0<1>:ud  r120.0<1;1,0>:ud  0x87F00000:ud       {I@4}
        mul (8|M0)               r121.0<1>:f   r121.0<1;1,0>:f   1.329228e+36:f      {I@4}
        mul (8|M0)               r118.0<1>:f   r118.0<1;1,0>:f   1.329228e+36:f      {I@3}
        mul (8|M0)               r119.0<1>:f   r119.0<1;1,0>:f   1.329228e+36:f      {I@2}
        mul (8|M0)               r120.0<1>:f   r120.0<1;1,0>:f   1.329228e+36:f      {I@1}
(f1.1)  mov (8|M0)               r106.0<1>:f   qnan(0x3FFFFF):f                    {A@1}
(W)     add (1|M0)               r21.4<1>:d    r36.2<0;1,0>:d    r21.6<0;1,0>:d
(W)     sync.nop                             null                             {$2.src}
(W)     add (1|M0)               r26.0<1>:d    r26.0<0;1,0>:d    r21.3<0;1,0>:d
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r21.4<0;1,0>:ud   r36.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W&f1.0) send.ugm (1|M0)         r29      r26     null:0  a0.0        0x2240E500           {ExBSO,A@1,$1} // load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r109.0<1;1,0>:f   r40.0<1;1,0>:f      {F@7}
        mul (8|M0)               acc1.0<1>:f   r109.0<1;1,0>:f   r56.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r109.0<1;1,0>:f   r72.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r109.0<1;1,0>:f   r88.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.0<1;0>:f     r39.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r108.0<1;0>:f     r55.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r71.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r108.0<1;0>:f     r87.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r107.0<1;0>:f     r38.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r107.0<1;0>:f     r54.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r107.0<1;0>:f     r70.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r107.0<1;0>:f     r86.0<1>:f       {F@4}
        mad (8|M0)               r8.0<1>:f     acc0.0<1;0>:f     r106.0<1;0>:f     r37.0<1>:f       {F@4}
        mad (8|M0)               r9.0<1>:f     acc1.0<1;0>:f     r106.0<1;0>:f     r53.0<1>:f       {F@4}
        mad (8|M0)               r10.0<1>:f    acc2.0<1;0>:f     r106.0<1;0>:f     r69.0<1>:f       {F@4}
        mad (8|M0)               r11.0<1>:f    acc3.0<1;0>:f     r106.0<1;0>:f     r85.0<1>:f       {F@4}
        mul (8|M0)               acc0.0<1>:f   r113.0<1;1,0>:f   r44.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r113.0<1;1,0>:f   r60.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r113.0<1;1,0>:f   r76.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r113.0<1;1,0>:f   r92.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r112.0<1;0>:f     r43.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r112.0<1;0>:f     r59.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r112.0<1;0>:f     r75.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r112.0<1;0>:f     r91.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:f     r42.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r111.0<1;0>:f     r58.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r111.0<1;0>:f     r74.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r111.0<1;0>:f     r90.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:f     r41.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r110.0<1;0>:f     r57.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r73.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r110.0<1;0>:f     r89.0<1>:f       {F@4}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f     {F@4}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     acc1.0<1;1,0>:f     {F@4}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    acc2.0<1;1,0>:f     {F@4}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    acc3.0<1;1,0>:f     {F@4}
        mul (8|M0)               acc0.0<1>:f   r117.0<1;1,0>:f   r48.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r117.0<1;1,0>:f   r64.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r117.0<1;1,0>:f   r80.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r117.0<1;1,0>:f   r96.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:f     r47.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r116.0<1;0>:f     r63.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r116.0<1;0>:f     r79.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r116.0<1;0>:f     r95.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r115.0<1;0>:f     r46.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r115.0<1;0>:f     r62.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r115.0<1;0>:f     r78.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r115.0<1;0>:f     r94.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r114.0<1;0>:f     r45.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.0<1;0>:f     r61.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r114.0<1;0>:f     r77.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r114.0<1;0>:f     r93.0<1>:f       {F@4}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f     {F@4}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     acc1.0<1;1,0>:f     {F@4}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    acc2.0<1;1,0>:f     {F@4}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    acc3.0<1;1,0>:f     {F@4}
        mul (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:f   r52.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r121.0<1;1,0>:f   r68.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r121.0<1;1,0>:f   r84.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r121.0<1;1,0>:f   r100.0<1;1,0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r120.0<1;0>:f     r51.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r120.0<1;0>:f     r67.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r120.0<1;0>:f     r83.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r120.0<1;0>:f     r99.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r119.0<1;0>:f     r50.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r119.0<1;0>:f     r66.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r119.0<1;0>:f     r82.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r119.0<1;0>:f     r98.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r118.0<1;0>:f     r49.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r118.0<1;0>:f     r65.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r118.0<1;0>:f     r81.0<1>:f       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r118.0<1;0>:f     r97.0<1>:f       {F@4}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f     {F@4}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     acc1.0<1;1,0>:f     {F@4}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    acc2.0<1;1,0>:f     {F@4}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    acc3.0<1;1,0>:f     {F@4}
(W)     mov (8|M0)               r12.0<1>:ud   r8.0<8;4,1>:ud                      {F@1}
(W)     mov (8|M0)               r13.0<1>:ud   r8.4<8;4,1>:ud                      {F@1}
(W)     mov (8|M0)               r14.0<1>:ud   r10.0<8;4,1>:ud                     {F@1}
(W)     mov (8|M0)               r15.0<1>:ud   r10.4<8;4,1>:ud                     {F@1}
(W)     add (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f    r13.0<1;1,0>:f     {I@3}
(W)     add (8|M0)               r17.0<1>:f    r14.0<1;1,0>:f    r15.0<1;1,0>:f     {I@1}
(W)     mov (8|M0)               r18.0<1>:ud   r16.0<4;2,1>:ud                     {F@1}
(W)     mov (8|M0)               r19.0<1>:ud   r16.2<4;2,1>:ud                     {F@1}
(W)     add (8|M0)               r20.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f     {I@1}
(W)     mov (4|M0)               r22.0<1>:ud   r20.0<2;1,0>:ud                     {F@1}
(W)     mov (4|M0)               r23.0<1>:ud   r20.1<2;1,0>:ud                     {F@1}
(W)     add (4|M0)               r24.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f     {I@1}
(W)     sel (4|M0)    (ge)f0.0   r25.0<1>:f    r24.0<1;1,0>:f    0.0:f              {F@1}
(W)     sync.nop                             null                             {$3.src}
(W)     add (1|M0)               r28.0<1>:f    r25.0<0;1,0>:f    r25.1<0;1,0>:f     {F@1}
(W)     add (1|M0)               r28.0<1>:f    r28.0<0;1,0>:f    r25.2<0;1,0>:f     {F@1}
(W)     add (1|M0)               r28.0<1>:f    r28.0<0;1,0>:f    r25.3<0;1,0>:f     {F@1}
(W)     add (1|M0)               r28.0<1>:f    r28.0<0;1,0>:f    0.0:f              {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W&f0.1) send.ugm (1|M0)         null     r27     r28:1   a0.0        0x22008504           {ExBSO,A@1,$3} // store.ugm.d32x1t.a32.bss[a0.0]
// b += num_groups * 16; round again while b < visible.
(W)     add (1|M0)               r36.2<1>:d    r36.3<0;1,0>:d    r36.2<0;1,0>:d
(W)     sync.nop                             null                             {$3.src}
(W)     add (1|M0)               r27.0<1>:d    r27.0<0;1,0>:d    r21.1<0;1,0>:d
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r36.2<0;1,0>:ud   r36.1<0;1,0>:ud  {I@2}
(f0.1)  goto.b (8|M0)                        Lexit                  Lloop
Lexit:
        join (8|M0)                          Lend
Lend:
(W)     mov (8|M0)               r127.0<1>:f   r35.0<1;1,0>:f                   {Compacted}
// send: end of thread (EOT).
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Padding after the end of the kernel: never executed.
L4048:
(W)     mov (16|M0)              null<1>:ud    0xA8A5E083:ud
(W)     mov (16|M0)              null<1>:ud    0x6E591E5E:ud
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
