// moe_iq4xs_joint reading the tokens' own FP16 rows instead of token/slot tiles. Argument 0 is one row a token, and
// argument 9 (payload offset 92) is the route list: entry = token * 8 + slot, order[expert * capacity + index].
// The setup turns a thread's 8 entries of each pair of tiles into row offsets in r3, r4, r7 and r111 (the last entry
// repeats past the list's end); one d64 SIMD16 gather then brings 32 channels of the four rows of a tile.
// Joint ABI: argument 3 is up weights. Its arena view offset occupies r5.6;
// the gate offset stays in r5.7. List capacity is carried at payload offset 88.
// r5.0 keeps the padded entry origin for the packed output after starts is read.
// Scalar bookkeeping stays in r6.6 (expert) and r1.0..7:
// count-base+7, K/32, tile start, header offset, subgroup panel adjustment,
// second, third and fourth tile offsets. Each subgroup covers up to 64 entries.
// Setup copies need explicit fixed-pipe waits: removing the spill sends changes
// instruction distances, including the predicates that guard partial tiles.
// Sums of tile t: gate r112+16t, up r120+16t. Gate scales r56, up scales r52. No mad reads two registers of one bank
// pair or three of one parity; keep that when moving a register.
LLean:
(W)     mov (8|M0)               r96.0<1>:ud  0x0:ud
(W)     and (1|M0)               r96.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r96.2<1>:ud  r96.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r96    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud
        sync.nop                             null                             {Compacted,$2.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:d     r2.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r96.2<1>:d   r2.1<0;1,0>:d     6:w
// A zero capacity selects one live token. Z indexes a route slot and
// argument 2 supplies the selected expert ID instead of a list length.
(W)     cmp (8|M0) (eq)f1.0 null<1>:ud r6.6<0;1,0>:ud 0:ud {A@1}
// Kept before r6 is reused: the list capacity (r1.6) and order's surface (r1.7).
(W)     mov (1|M0) r1.6<1>:ud r6.6<0;1,0>:ud
(W)     mov (1|M0) r1.7<1>:ud r6.7<0;1,0>:ud
(W)     mov (1|M0)               r6.6<1>:ud    r4.0<0;1,0>:ud
(W)     shl (1|M0)               r6.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r7.0<1>:ud    r6.7<0;1,0>:d                    {I@1}
(W)     send.ugm (1|M0)          r96     r7      null:0  a0.0        0x22108500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r96.4<1>:d   r96.0<0;1,0>:d                  {$4.dst}
(W&f1.0) or (1|M0) r6.6<1>:ud r96.4<0;1,0>:ud 0x80000000:ud {A@1}
(W&f1.0) mov (1|M0) r96.4<1>:ud 1:ud {A@1}
// With a pool's slots the upper half of a length is the slot's distance from its expert's number (expert_lists).
(W)     asr (1|M0)               r120.0<1>:d   r96.4<0;1,0>:d    16:w              {I@1}
(W)     and (1|M0)               r96.4<1>:ud   r96.4<0;1,0>:ud   0xFFFF:ud         {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r96.2<0;1,0>:ud  r96.4<0;1,0>:ud {I@1}
(~f0.0) goto (8|M0)                          L17032                  L17032
// r8 holds the exact FP16 IQ4_XS codebook in nibble order. The table maps an index byte to its two values:
// thread t builds the rows of high nibbles 4t..4t+3, with low nibbles 0..15 in r12 and r13.
(W)     mov (1|M0) r8.0<1>:ud 0xd680d7f0:ud
(W)     mov (1|M0) r8.1<1>:ud 0xd410d530:ud
(W)     mov (1|M0) r8.2<1>:ud 0xd060d220:ud
(W)     mov (1|M0) r8.3<1>:ud 0xc900cd80:ud
(W)     mov (1|M0) r8.4<1>:ud 0x4a803c00:ud
(W)     mov (1|M0) r8.5<1>:ud 0x50c04e40:ud
(W)     mov (1|M0) r8.6<1>:ud 0x545052a0:ud
(W)     mov (1|M0) r8.7<1>:ud 0x57105590:ud
(W)     shl (1|M0) r9.0<1>:ud r2.8<0;1,0>:ub 3:w
// Eight copies of the table, entry b of copy c at byte b*32 + 4c (8 KB). Lane l of a gather reads copy l & 7, so
// its 16 lanes, two per copy, never put more than two requests on one local memory bank. r249 holds the lanes' 4c.
// Each thread stores the 64 entries of its quarter: 16 lanes, one entry each, four copies a scatter.
(W)     add (1|M0) a0.0<1>:uw r9.0<0;1,0>:uw 256:uw {A@1}
        sync.nop null {A@1}
(W)     mov (4|M0) r11.0<1>:uw r[a0.0]<1;1,0>:uw {A@1}
        mov (8|M0) r12.0<1>:ud r8.0<1;1,0>:uw
        mov (8|M0) r13.0<1>:ud r8.8<1;1,0>:uw
(W)     mov (8|M0) r52.0<1>:uw 0x76543210:v
(W)     shl (1|M0) r53.0<1>:ud r2.8<0;1,0>:ub 11:w
(W)     shl (8|M0) r249.0<1>:ud r52.0<1;1,0>:uw 2:w {A@1}
(W)     shl (8|M0) r48.0<1>:ud r52.0<1;1,0>:uw 5:w
(W)     add (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud r53.0<0;1,0>:ud {A@1}
(W)     add (8|M0) r49.0<1>:ud r48.0<1;1,0>:ud 256:w {A@1}
(W)     shl (1|M0) r14.0<1>:ud r11.0<0;1,0>:uw 16:w {A@1}
        or (8|M0) r16.0<1>:ud r12.0<1;1,0>:ud r14.0<0;1,0>:ud {A@1}
        or (8|M0) r17.0<1>:ud r13.0<1;1,0>:ud r14.0<0;1,0>:ud {I@2}
(W)     mov (16|M0) r32.0<1>:ud r16.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r34.0<1>:ud r16.0<1;1,0>:ud
(W)     mov (16|M0) r36.0<1>:ud r16.0<1;1,0>:ud
(W)     mov (16|M0) r38.0<1>:ud r16.0<1;1,0>:ud
(W)     send.slm (16|M0) null r48 r32:8 0x0 0x04003504 {A@1,$0}
        sync.allrd ($0)
(W)     add (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 16:w {A@1}
(W)     add (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 16:w {A@1}
(W)     send.slm (16|M0) null r48 r32:8 0x0 0x04003504 {A@1,$1}
        sync.allrd ($1)
(W)     add (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 496:w {A@1}
(W)     add (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 496:w {A@1}
(W)     shl (1|M0) r14.0<1>:ud r11.1<0;1,0>:uw 16:w {A@1}
        or (8|M0) r18.0<1>:ud r12.0<1;1,0>:ud r14.0<0;1,0>:ud {A@1}
        or (8|M0) r19.0<1>:ud r13.0<1;1,0>:ud r14.0<0;1,0>:ud {I@2}
(W)     mov (16|M0) r32.0<1>:ud r18.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r34.0<1>:ud r18.0<1;1,0>:ud
(W)     mov (16|M0) r36.0<1>:ud r18.0<1;1,0>:ud
(W)     mov (16|M0) r38.0<1>:ud r18.0<1;1,0>:ud
(W)     send.slm (16|M0) null r48 r32:8 0x0 0x04003504 {A@1,$0}
        sync.allrd ($0)
(W)     add (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 16:w {A@1}
(W)     add (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 16:w {A@1}
(W)     send.slm (16|M0) null r48 r32:8 0x0 0x04003504 {A@1,$1}
        sync.allrd ($1)
(W)     add (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 496:w {A@1}
(W)     add (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 496:w {A@1}
(W)     shl (1|M0) r14.0<1>:ud r11.2<0;1,0>:uw 16:w {A@1}
        or (8|M0) r20.0<1>:ud r12.0<1;1,0>:ud r14.0<0;1,0>:ud {A@1}
        or (8|M0) r21.0<1>:ud r13.0<1;1,0>:ud r14.0<0;1,0>:ud {I@2}
(W)     mov (16|M0) r32.0<1>:ud r20.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r34.0<1>:ud r20.0<1;1,0>:ud
(W)     mov (16|M0) r36.0<1>:ud r20.0<1;1,0>:ud
(W)     mov (16|M0) r38.0<1>:ud r20.0<1;1,0>:ud
(W)     send.slm (16|M0) null r48 r32:8 0x0 0x04003504 {A@1,$0}
        sync.allrd ($0)
(W)     add (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 16:w {A@1}
(W)     add (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 16:w {A@1}
(W)     send.slm (16|M0) null r48 r32:8 0x0 0x04003504 {A@1,$1}
        sync.allrd ($1)
(W)     add (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 496:w {A@1}
(W)     add (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 496:w {A@1}
(W)     shl (1|M0) r14.0<1>:ud r11.3<0;1,0>:uw 16:w {A@1}
        or (8|M0) r22.0<1>:ud r12.0<1;1,0>:ud r14.0<0;1,0>:ud {A@1}
        or (8|M0) r23.0<1>:ud r13.0<1;1,0>:ud r14.0<0;1,0>:ud {I@2}
(W)     mov (16|M0) r32.0<1>:ud r22.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r34.0<1>:ud r22.0<1;1,0>:ud
(W)     mov (16|M0) r36.0<1>:ud r22.0<1;1,0>:ud
(W)     mov (16|M0) r38.0<1>:ud r22.0<1;1,0>:ud
(W)     send.slm (16|M0) null r48 r32:8 0x0 0x04003504 {A@1,$0}
        sync.allrd ($0)
(W)     add (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 16:w {A@1}
(W)     add (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 16:w {A@1}
(W)     send.slm (16|M0) null r48 r32:8 0x0 0x04003504 {A@1,$1}
        sync.allrd ($1)
(W)     send.slm (1|M0)          r88      r2      null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r87.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r87.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r88.0<1;1,0>:ud                  {$9.dst}
(W)     send.gtwy (1|M0)         null     r87     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     shr (1|M0)               r9.0<1>:ud    r5.4<0;1,0>:ud    5:w
(W)     add3 (1|M0)              r8.0<1>:d     r96.4<0;0>:d     -r96.2<0;0>:d    7:w
(W)     mov (8|M0)               r93.0<1>:f   r9.0<1;1,0>:f                    {Compacted,I@2}
(W)     shl (1|M0)               r96.0<1>:d   r2.6<0;1,0>:d     5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r93.0<0;1,0>:d   0:w               {F@1}
(W)     shl (1|M0)               r6.2<1>:d     r2.8<0;1,0>:ub    3:w
(W)     mov (1|M0)               r1.0<1>:ud    r8.0<0;1,0>:ud                   {A@4}
(W)     mov (1|M0)               r1.1<1>:ud    r9.0<0;1,0>:ud
(W)     add (1|M0)               r96.3<1>:d   r96.4<0;1,0>:d   -r96.2<0;1,0>:d
(W)     add (1|M0)               r6.7<1>:d     r96.0<0;1,0>:d   r6.2<0;1,0>:d    {I@2}
(~f0.0) goto (8|M0)                          L2824                  L2824
L1784:
        mov (8|M0) r176.0<1>:ud 0:ud
        mov (8|M0) r177.0<1>:ud 0:ud
        mov (8|M0) r178.0<1>:ud 0:ud
        mov (8|M0) r179.0<1>:ud 0:ud
        mov (8|M0) r180.0<1>:ud 0:ud
        mov (8|M0) r181.0<1>:ud 0:ud
        mov (8|M0) r182.0<1>:ud 0:ud
        mov (8|M0) r183.0<1>:ud 0:ud
        mov (8|M0) r184.0<1>:ud 0:ud
        mov (8|M0) r185.0<1>:ud 0:ud
        mov (8|M0) r186.0<1>:ud 0:ud
        mov (8|M0) r187.0<1>:ud 0:ud
        mov (8|M0) r188.0<1>:ud 0:ud
        mov (8|M0) r189.0<1>:ud 0:ud
        mov (8|M0) r190.0<1>:ud 0:ud
        mov (8|M0) r191.0<1>:ud 0:ud
        mov (8|M0) r192.0<1>:ud 0:ud
        mov (8|M0) r193.0<1>:ud 0:ud
        mov (8|M0) r194.0<1>:ud 0:ud
        mov (8|M0) r195.0<1>:ud 0:ud
        mov (8|M0) r196.0<1>:ud 0:ud
        mov (8|M0) r197.0<1>:ud 0:ud
        mov (8|M0) r198.0<1>:ud 0:ud
        mov (8|M0) r199.0<1>:ud 0:ud
        mov (8|M0) r200.0<1>:ud 0:ud
        mov (8|M0) r201.0<1>:ud 0:ud
        mov (8|M0) r202.0<1>:ud 0:ud
        mov (8|M0) r203.0<1>:ud 0:ud
        mov (8|M0) r204.0<1>:ud 0:ud
        mov (8|M0) r205.0<1>:ud 0:ud
        mov (8|M0) r206.0<1>:ud 0:ud
        mov (8|M0) r207.0<1>:ud 0:ud
        mov (8|M0) r208.0<1>:ud 0:ud
        mov (8|M0) r209.0<1>:ud 0:ud
        mov (8|M0) r210.0<1>:ud 0:ud
        mov (8|M0) r211.0<1>:ud 0:ud
        mov (8|M0) r212.0<1>:ud 0:ud
        mov (8|M0) r213.0<1>:ud 0:ud
        mov (8|M0) r214.0<1>:ud 0:ud
        mov (8|M0) r215.0<1>:ud 0:ud
        mov (8|M0) r216.0<1>:ud 0:ud
        mov (8|M0) r217.0<1>:ud 0:ud
        mov (8|M0) r218.0<1>:ud 0:ud
        mov (8|M0) r219.0<1>:ud 0:ud
        mov (8|M0) r220.0<1>:ud 0:ud
        mov (8|M0) r221.0<1>:ud 0:ud
        mov (8|M0) r222.0<1>:ud 0:ud
        mov (8|M0) r223.0<1>:ud 0:ud
        mov (8|M0) r224.0<1>:ud 0:ud
        mov (8|M0) r225.0<1>:ud 0:ud
        mov (8|M0) r226.0<1>:ud 0:ud
        mov (8|M0) r227.0<1>:ud 0:ud
        mov (8|M0) r228.0<1>:ud 0:ud
        mov (8|M0) r229.0<1>:ud 0:ud
        mov (8|M0) r230.0<1>:ud 0:ud
        mov (8|M0) r231.0<1>:ud 0:ud
        mov (8|M0) r232.0<1>:ud 0:ud
        mov (8|M0) r233.0<1>:ud 0:ud
        mov (8|M0) r234.0<1>:ud 0:ud
        mov (8|M0) r235.0<1>:ud 0:ud
        mov (8|M0) r236.0<1>:ud 0:ud
        mov (8|M0) r237.0<1>:ud 0:ud
        mov (8|M0) r238.0<1>:ud 0:ud
        mov (8|M0) r239.0<1>:ud 0:ud
        mov (8|M0)               r120.0<1>:d   0:w
        mov (8|M0)               r121.0<1>:d   0:w
        mov (8|M0)               r122.0<1>:d   0:w
        mov (8|M0)               r123.0<1>:d   0:w
        mov (8|M0)               r124.0<1>:d   0:w
        mov (8|M0)               r125.0<1>:d   0:w
        mov (8|M0)               r126.0<1>:d   0:w
        mov (8|M0)               r127.0<1>:d   0:w
        mov (8|M0)               r112.0<1>:d   0:w
        mov (8|M0)               r113.0<1>:d   0:w
        mov (8|M0)               r114.0<1>:d   0:w
        mov (8|M0)               r115.0<1>:d   0:w
        mov (8|M0)               r116.0<1>:d   0:w
        mov (8|M0)               r117.0<1>:d   0:w
        mov (8|M0)               r118.0<1>:d   0:w
        mov (8|M0)               r119.0<1>:d   0:w
        mov (8|M0)               r128.0<1>:d   0:w
        mov (8|M0)               r129.0<1>:d   0:w
        mov (8|M0)               r130.0<1>:d   0:w
        mov (8|M0)               r131.0<1>:d   0:w
        mov (8|M0)               r132.0<1>:d   0:w
        mov (8|M0)               r133.0<1>:d   0:w
        mov (8|M0)               r134.0<1>:d   0:w
        mov (8|M0)               r135.0<1>:d   0:w
        mov (8|M0)               r136.0<1>:d   0:w                               {$7.src}
        mov (8|M0)               r137.0<1>:d   0:w                               {$11.src}
        mov (8|M0)               r138.0<1>:d   0:w
        mov (8|M0)               r139.0<1>:d   0:w                               {$5.src}
        mov (8|M0)               r140.0<1>:d   0:w
        mov (8|M0)               r141.0<1>:d   0:w
        mov (8|M0)               r142.0<1>:d   0:w
        mov (8|M0)               r143.0<1>:d   0:w
        mov (8|M0)               r144.0<1>:d   0:w
        mov (8|M0)               r145.0<1>:d   0:w
        mov (8|M0)               r146.0<1>:d   0:w
        mov (8|M0)               r147.0<1>:d   0:w
        mov (8|M0)               r148.0<1>:d   0:w
        mov (8|M0)               r149.0<1>:d   0:w
        mov (8|M0)               r150.0<1>:d   0:w
        mov (8|M0)               r151.0<1>:d   0:w
        mov (8|M0)               r152.0<1>:d   0:w
        mov (8|M0)               r153.0<1>:d   0:w
        mov (8|M0)               r154.0<1>:d   0:w
        mov (8|M0)               r155.0<1>:d   0:w
        mov (8|M0)               r156.0<1>:d   0:w
        mov (8|M0)               r157.0<1>:d   0:w
        mov (8|M0)               r158.0<1>:d   0:w
        mov (8|M0)               r159.0<1>:d   0:w
        mov (8|M0)               r160.0<1>:d   0:w
        mov (8|M0)               r161.0<1>:d   0:w
        mov (8|M0)               r162.0<1>:d   0:w
        mov (8|M0)               r163.0<1>:d   0:w
        mov (8|M0)               r164.0<1>:d   0:w
        mov (8|M0)               r165.0<1>:d   0:w
        mov (8|M0)               r166.0<1>:d   0:w
        mov (8|M0)               r167.0<1>:d   0:w
        mov (8|M0)               r168.0<1>:d   0:w
        mov (8|M0)               r169.0<1>:d   0:w
        mov (8|M0)               r170.0<1>:d   0:w
        mov (8|M0)               r171.0<1>:d   0:w
        mov (8|M0)               r172.0<1>:d   0:w
        mov (8|M0)               r173.0<1>:d   0:w
        mov (8|M0)               r174.0<1>:d   0:w
        mov (8|M0)               r175.0<1>:d   0:w
        // Width 0 has no output rows: end here. The epilogue reads r0, which only the loop's start sets.
(W)     jmpi                                 L17032
L2824:
        join (8|M0)                          L8600
L2840:
        sync.nop                             null                             {A@1}
(W)     and (1|M0) r3.0<1>:ud r6.6<0;1,0>:ud 0x7FFFFFFF:ud
(W)     mov (1|M0)               r4.0<1>:ud    r1.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r74.0<1>:d    r5.4<0;1,0>:d     4:w               {Compacted}
(W)     mov (1|M0)               r6.2<1>:d     252645135:d
(W)     mov (1|M0)               r96.7<1>:d   15:w
(W)     shl (1|M0)               r96.0<1>:d   r3.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r71.0<1>:ud   r96.0<0;1,0>:d                  {I@1}
// The list and its tiles are found by the expert's number, the weights further down by its slot.
(W)     mul (1|M0) r1.5<1>:ud r3.0<0;1,0>:ud r1.12<0;1,0>:uw {A@1}
(W)     add (1|M0)               r3.0<1>:d     r3.0<0;1,0>:d     r120.0<0;1,0>:d
        sync.nop                             null                             {Compacted,I@1}
// A direct slot reads the shared activation tile at zero. Bit 31 of
// the saved expert distinguishes this layout throughout the setup.
(W)     cmp (8|M0) (lt)f1.0 null<1>:d r6.6<0;1,0>:d 0:w {A@1}
(W&f1.0) mov (1|M0) r96.0<1>:ud 0:ud
(W&f1.0) jmpi LinputReady
(W)     send.ugm (1|M0)          r96     r71     null:0  a0.0        0x22108500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
LinputReady:
// Clear only live gate/up tiles. r1.0 is the remaining entry count plus seven.
        mov (8|M0) r112.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r113.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r114.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r115.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r116.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r117.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r118.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r119.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r120.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r121.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r122.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r123.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r124.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r125.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r126.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r127.0<1>:f 0.0:f {Compacted}
(W)     cmp (1|M0) (le)f1.0 null<1>:ud r1.0<0;1,0>:ud 15:ud
(W&f1.0) jmpi LSumsReady
        mov (8|M0) r128.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r129.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r130.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r131.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r132.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r133.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r134.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r135.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r136.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r137.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r138.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r139.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r140.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r141.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r142.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r143.0<1>:f 0.0:f {Compacted}
(W)     cmp (1|M0) (le)f1.0 null<1>:ud r1.0<0;1,0>:ud 23:ud
(W&f1.0) jmpi LSumsReady
        mov (8|M0) r144.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r145.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r146.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r147.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r148.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r149.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r150.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r151.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r152.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r153.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r154.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r155.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r156.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r157.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r158.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r159.0<1>:f 0.0:f {Compacted}
(W)     cmp (1|M0) (le)f1.0 null<1>:ud r1.0<0;1,0>:ud 31:ud
(W&f1.0) jmpi LSumsReady
        mov (8|M0) r160.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r161.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r162.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r163.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r164.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r165.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r166.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r167.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r168.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r169.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r170.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r171.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r172.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r173.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r174.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r175.0<1>:f 0.0:f {Compacted}
(W)     cmp (1|M0) (le)f1.0 null<1>:ud r1.0<0;1,0>:ud 39:ud
(W&f1.0) jmpi LSumsReady
        mov (8|M0) r176.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r177.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r178.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r179.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r180.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r181.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r182.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r183.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r184.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r185.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r186.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r187.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r188.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r189.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r190.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r191.0<1>:f 0.0:f {Compacted}
(W)     cmp (1|M0) (le)f1.0 null<1>:ud r1.0<0;1,0>:ud 47:ud
(W&f1.0) jmpi LSumsReady
        mov (8|M0) r192.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r193.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r194.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r195.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r196.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r197.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r198.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r199.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r200.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r201.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r202.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r203.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r204.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r205.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r206.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r207.0<1>:f 0.0:f {Compacted}
(W)     cmp (1|M0) (le)f1.0 null<1>:ud r1.0<0;1,0>:ud 55:ud
(W&f1.0) jmpi LSumsReady
        mov (8|M0) r208.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r209.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r210.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r211.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r212.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r213.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r214.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r215.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r216.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r217.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r218.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r219.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r220.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r221.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r222.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r223.0<1>:f 0.0:f {Compacted}
(W)     cmp (1|M0) (le)f1.0 null<1>:ud r1.0<0;1,0>:ud 63:ud
(W&f1.0) jmpi LSumsReady
        mov (8|M0) r224.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r225.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r226.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r227.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r228.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r229.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r230.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r231.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r232.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r233.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r234.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r235.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r236.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r237.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r238.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r239.0<1>:f 0.0:f {Compacted}
LSumsReady:
// The order of these lines fills the waits of the address chain with work that does not depend on it.
(W)     add (1|M0)               r96.1<1>:d   r96.0<0;1,0>:d   r96.2<0;1,0>:d  {$13.dst}
// The down projection indexes tiles by route slot, in selection order.
(W)     cmp (8|M0) (lt)f1.0 null<1>:d r6.6<0;1,0>:d 0:w {A@1}
// Keep the padded entry origin after the input address replaces the starts binding.
(W)     mov (1|M0)               r5.0<1>:ud    r96.1<0;1,0>:ud
(W)     mov (1|M0) a0.0<1>:ud r6.0<0;1,0>:ud
(W)     shr (1|M0)               r96.0<1>:ud  r5.4<0;1,0>:ud    1:w
(W&f1.0) shl (1|M0) r5.0<1>:ud r2.7<0;1,0>:ud 3:w
(W)     mul (1|M0) r53.0<1>:ud r5.4<0;1,0>:ud 64:uw
(W)     mul (1|M0)               acc0.0<1>:d   r96.1<0;1,0>:d   r96.0<0;1,0>:uw {I@3}
(W)     mul (1|M0) r53.1<1>:ud r5.4<0;1,0>:ud 80:uw
(W)     mov (1|M0) a0.1<1>:ud r6.1<0;1,0>:ud
(W)     mach (1|M0)              r96.0<1>:d   r96.1<0;1,0>:d   r96.0<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.10<0;1,0>:uw
(W)     mov (1|M0) a0.2<1>:ud r6.3<0;1,0>:ud
(W)     mov (1|M0)               r71.0<1>:d    r96.0<0;1,0>:d                  {I@3}
(W)     shr (1|M0)               r96.0<1>:ud  r5.4<0;1,0>:ud    8:w
// Threads 2n and 2n + 1 share each tile: the even one loads entries 0..3, the odd one 4..7, and dpasw takes the other four rows from the
// neighbour. Both must run the same passes together, so no jump may go different ways in a pair.
(W)     and (1|M0) r53.7<1>:ud r2.8<0;1,0>:ub 1:uw
(W)     mov (1|M0)               r1.2<1>:ud    r71.0<0;1,0>:ud                  {I@3}
// The expert's count, for the panel loads: with 64 entries or fewer one group reads its weights, once. Beside it a
// copy of the loop limit r1.1, for the compare at the loop's end: r0 and r1 share a bank.
(W)     mov (1|M0) r248.0<1>:ud r96.4<0;1,0>:ud
(W)     mov (1|M0) r248.1<1>:ud r1.1<0;1,0>:ud
(W)     mul (1|M0)               r96.1<1>:d   r96.0<0;1,0>:d   1088:w               {I@5}
(W)     mach (1|M0)              r96.0<1>:d   r3.0<0;1,0>:d     r5.5<0;1,0>:d
(W)     shl (1|M0) r53.7<1>:ud r53.7<0;1,0>:ud 7:w {I@6}
(W)     shl (1|M0) r6.4<1>:ud r1.2<0;1,0>:ud 2:w {I@6}
(W)     add (1|M0)               r96.0<1>:d   r96.0<0;1,0>:d   r6.7<0;1,0>:d    {I@3}
(W)     mul (1|M0) r53.2<1>:ud r5.4<0;1,0>:ud 96:uw
(W)     mul (1|M0) r53.3<1>:ud r5.4<0;1,0>:ud 112:uw
(W)     shr (1|M0)               r96.0<1>:ud  r96.0<0;1,0>:ud  3:w               {I@3}
(W)     add (1|M0) r6.4<1>:ud r6.4<0;1,0>:ud r53.7<0;1,0>:ud {I@5}
(W)     and (1|M0) r73.0<1>:ud r96.0<0;1,0>:ud 3:ud {I@2}
(W)     and (1|M0) r96.0<1>:ud r96.0<0;1,0>:ud 0xfffffffc:ud
(W)     shl (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     5:w
(W)     mul (1|M0)               acc0.0<1>:d   r96.0<0;1,0>:d   r96.2<0;1,0>:uw {I@2}
(W)     mul (1|M0) r75.0<1>:ud r73.0<0;1,0>:ud 64:uw
(W)     mul (1|M0) r76.0<1>:ud r73.0<0;1,0>:ud 192:uw
(W)     mach (1|M0)              r72.0<1>:d    r96.0<0;1,0>:d   r96.1<0;1,0>:d
(W)     shr (1|M0)               r96.0<1>:ud  r4.0<0;1,0>:ud    3:w
(W)     mul (1|M0)               r4.0<1>:d     r5.4<0;1,0>:d     48:w
(W)     add (1|M0) r72.0<1>:ud r72.0<0;1,0>:ud r75.0<0;1,0>:ud {I@3}
(W)     mov (1|M0) r1.4<1>:ud r76.0<0;1,0>:ud
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r96.0<0;1,0>:d   0:w               {I@4}
(W)     add3 (1|M0)              r96.0<1>:d   r96.4<0;0>:d     -r96.2<0;0>:d    7:w
(W)     mov (1|M0)               r1.3<1>:ud    r72.0<0;1,0>:ud                  {I@4}
(W)     mov (1|M0)               r73.0<1>:uw   f0.0<0;1,0>:uw                   {I@4}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r96.0<0;1,0>:ud  0xF:uw              {I@3}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r96.0<0;1,0>:ud  0x17:uw
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r96.0<0;1,0>:ud  0x1F:uw
(W)     mov (1|M0)               r96.0<1>:d   0:w
(W)     sync.allwr null
(W)     sync.allrd null
// r0 keeps the K step, tile origin and count, two masks and the scale
// shifts. r1 holds the loop limit, row offset and byte strides for tiles 1..3.
(W)     mov (8|M0) r0.0<1>:ud r96.0<1;1,0>:ud {I@1}
(W)     mov (1|M0) r0.1<1>:ud 0x0F000F00:ud {I@1}
(W)     mov (1|M0) r0.3<1>:ud 0x00F000F0:ud
// Each 4352-byte K block starts with four 64-byte headers. Group h reads
// its panel at header + 256 + 192*h + 1024*pair. Read 64 channels into
// r32..47. Each pair uses the same header in r8..11 for four iterations.
// r53.0..3 holds byte offsets for routed token tiles 4..7, r53.4..7 the address scalars.
(W)     shr (1|M0) r53.4<1>:ud r0.0<0;1,0>:ud 3:w
(W)     and (1|M0) r53.5<1>:ud r0.0<0;1,0>:ud 7:w
(W)     mul (1|M0) r53.4<1>:ud r53.4<0;1,0>:ud 4352:w {I@2}
(W)     shl (1|M0) r53.6<1>:ud r53.5<0;1,0>:ud 9:w {I@2}
(W)     add3 (1|M0) r57.0<1>:d r5.7<0;0>:d r1.3<0;0>:d r53.4<0>:d {I@2}
(W)     add3 (1|M0) r58.0<1>:d r5.6<0;0>:d r1.3<0;0>:d r53.4<0>:d
(W)     send.ugm (1|M0) r8 r57 null:0 a0.1 0x2220D500 {ExBSO,A@2,$8}
(W)     send.ugm (1|M0) r10 r58 null:0 a0.2 0x2220D500 {ExBSO,A@1,$9}
(W)     add (1|M0) r53.6<1>:ud r53.6<0;1,0>:ud r1.4<0;1,0>:ud {I@4}
(W)     add3 (1|M0) r59.0<1>:d r57.0<0;0>:d r53.6<0;0>:d 256:w {I@1}
(W)     add3 (1|M0) r60.0<1>:d r58.0<0;0>:d r53.6<0;0>:d 256:w {I@2}
// An expert with 64 entries or fewer has one group for these weights, so its panels go past the L2 and leave it to the
// activation rows. A larger expert's panels are read again by its other groups and stay cached.
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r248.0<0;1,0>:ud 64:uw {A@1}
(W&f1.1) jmpi LPanelsCached0
(W)     send.ugm (1|M0) r32 r59 null:0 a0.1 0x2282F500 {ExBSO,A@1,$10}
(W)     send.ugm (1|M0) r40 r60 null:0 a0.2 0x2282F500 {ExBSO,A@1,$11}
(W)     jmpi LPanelsSent0
LPanelsCached0:
(W)     send.ugm (1|M0) r32 r59 null:0 a0.1 0x2284F500 {ExBSO,A@1,$10}
(W)     send.ugm (1|M0) r40 r60 null:0 a0.2 0x2284F500 {ExBSO,A@1,$11}
LPanelsSent0:
        sync.nop null {A@1}
// The activations are the tokens' own FP16 rows, hidden * 2 bytes each. A list entry is token * 8 + slot. Lanes 0..3 of
// r3, r4, r7, r111 hold the byte offsets of this thread's four rows of tiles 0, 2, 4, 6 and lanes 4..7 those of tiles
// 1, 3, 5, 7. Rows past the list's end repeat its last entry, as the tiles did. The odd thread of a pair takes rows 4..7.
(W)     and (1|M0) r247.0<1>:ud r2.8<0;1,0>:ub 1:uw {A@1}
(W)     shl (1|M0) r247.0<1>:ud r247.0<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r247.1<1>:d r1.0<0;1,0>:d -8:w {A@1}
(W)     shl (1|M0) r247.2<1>:ud r2.1<0;1,0>:ud 6:w {A@1}
(W)     add (1|M0) r247.2<1>:ud r247.2<0;1,0>:ud r1.5<0;1,0>:ud {A@1}
(W)     mov (8|M0) r245.0<1>:uw 0xBA983210:uv {A@1}
(W)     add (8|M0) r61.0<1>:d r245.0<1;1,0>:uw r247.0<0;1,0>:d {A@1}
(W)     mov (1|M0) a0.3<1>:ud r1.7<0;1,0>:ud {A@1}
(W)     sel (8|M0) (lt)f1.0 r12.0<1>:d r61.0<1;1,0>:d r247.1<0;1,0>:d {A@1}
(W)     add (8|M0) r61.0<1>:d r61.0<1;1,0>:d 16:w {A@2}
(W)     sel (8|M0) (lt)f1.0 r13.0<1>:d r61.0<1;1,0>:d r247.1<0;1,0>:d {A@1}
(W)     add (8|M0) r61.0<1>:d r61.0<1;1,0>:d 16:w {A@2}
(W)     sel (8|M0) (lt)f1.0 r14.0<1>:d r61.0<1;1,0>:d r247.1<0;1,0>:d {A@1}
(W)     add (8|M0) r61.0<1>:d r61.0<1;1,0>:d 16:w {A@2}
(W)     sel (8|M0) (lt)f1.0 r15.0<1>:d r61.0<1;1,0>:d r247.1<0;1,0>:d {A@1}
(W)     add (8|M0) r12.0<1>:d r12.0<1;1,0>:d r247.2<0;1,0>:d {A@4}
(W)     add (8|M0) r13.0<1>:d r13.0<1;1,0>:d r247.2<0;1,0>:d {A@4}
(W)     add (8|M0) r14.0<1>:d r14.0<1;1,0>:d r247.2<0;1,0>:d {A@4}
(W)     add (8|M0) r15.0<1>:d r15.0<1;1,0>:d r247.2<0;1,0>:d {A@4}
(W)     shl (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud 2:w {A@4}
(W)     shl (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud 2:w {A@4}
(W)     shl (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 2:w {A@4}
(W)     shl (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 2:w {A@4}
(W)     send.ugm (8|M0) r3 r12 null:0 a0.3 0x22100500 {ExBSO,A@4,$0}
(W)     send.ugm (8|M0) r4 r13 null:0 a0.3 0x22100500 {ExBSO,A@3,$1}
(W)     send.ugm (8|M0) r7 r14 null:0 a0.3 0x22100500 {ExBSO,A@2,$2}
(W)     send.ugm (8|M0) r111 r15 null:0 a0.3 0x22100500 {ExBSO,A@1,$3}
(W)     shl (1|M0) r247.3<1>:ud r5.4<0;1,0>:ud 1:w {A@1}
        sync.allwr ($0,$1,$2,$3)
(W)     shr (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 3:w {A@1}
(W)     shr (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 3:w
(W)     shr (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 3:w
(W)     shr (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud 3:w
(W)     mul (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud r247.6<0;1,0>:uw {A@4}
(W)     mul (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud r247.6<0;1,0>:uw {A@4}
(W)     mul (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r247.6<0;1,0>:uw {A@4}
(W)     mul (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r247.6<0;1,0>:uw {A@4}
// r245: the lanes' offsets within a row: qword lane & 3 of the step's 32 channels.
(W)     mov (8|M0) r247.0<1>:uw 0x32103210:uv {A@1}
(W)     shl (8|M0) r245.0<1>:ud r247.0<1;1,0>:uw 3:uw {A@1}
        sync.nop null {A@1}
L3912:
// Alternate activation buffers across the live eight-token tiles, four entries
// each: r16..19 and r20..23 (channel pairs low and high), then r24..27
// and r28..31. SBIDs 12..15 track those loads, 8..11 track weights.
// r112..239 keep both sums for up to 64 tokens in K order.
// Each pair of panel loads is waited for under the same test of r1.0 that sent it, so their address registers are free
// here.
(W)     add (8|M0) r12.0<1>:ud r245.0<1;1,0>:ud r3.0<1;4,0>:ud {A@1}
(W)     add (8|M0) r13.0<1>:ud r245.0<1;1,0>:ud r3.2<1;4,0>:ud
(W)     add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r15.0<1>:ud r13.0<1;1,0>:ud 32:uw {A@2}
(W)     send.ugm (16|M0) r16 r12 null:0 a0.0 0x24400700 {ExBSO,A@2,$12}
(W)     send.ugm (16|M0) r20 r14 null:0 a0.0 0x24400700 {ExBSO,A@1,$13}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 15:ud
(W&~f1.1) jmpi LReady0_1
(W)     add (8|M0) r54.0<1>:ud r245.0<1;1,0>:ud r3.4<1;4,0>:ud {A@1}
(W)     add (8|M0) r55.0<1>:ud r245.0<1;1,0>:ud r3.6<1;4,0>:ud
(W)     add (8|M0) r61.0<1>:ud r54.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r62.0<1>:ud r55.0<1;1,0>:ud 32:uw {A@2}
(W)     send.ugm (16|M0) r24 r54 null:0 a0.0 0x24400700 {ExBSO,A@2,$14}
(W)     send.ugm (16|M0) r28 r61 null:0 a0.0 0x24400700 {ExBSO,A@1,$15}
LReady0_1:
(W)     and (1|M0) r84.0<1>:ud r0.0<0;1,0>:ud 7:w
        sync.nop null {I@1}
// The first header GRF holds d[8] and scales_h[8], the second scales_l[8].
// Combine two high and four low bits per panel before subtracting 32.
(W)     shl (1|M0) r0.5<1>:ud r84.0<0;1,0>:ud 2:w
(W)     shl (1|M0) r0.6<1>:ud r84.0<0;1,0>:ud 1:w
        sync.nop null {A@1}
        sync.allwr ($8,$9,$10,$11)
// The first panel reads indices and scales in place. Copy the second panel
// before issuing the next pair of weight loads into these same registers.
// The panel's scales are worked out between the lookups and their waits, in r240..246, which no lookup uses.
        sync.nop null {A@1}
// Native SIMD8 lane l owns row first+l. A four-byte source stride picks
// the same byte of each lane's dword. Bytes 0 and 2 give low-plane pairs,
// 1 and 3 high-plane pairs. Each index selects one four-byte SLM word.
// Adjacent table indices occupy consecutive banks. The lookup is a gather.
// One 16-lane (W) gather takes two address registers, the indices of bytes
// 0 and 2 (or 1 and 3) of one source register, and fills two registers as
// two 8-lane gathers would: lane l stays row first+l in each of them.
// Address vectors alternate between r79..86 and r63..70, and a wait between
// the groups of four frees the scoreboard IDs and those registers.
        shl (8|M0) r79.0<1>:d r32.0<4;1,0>:ub 5:w {I@7}
        shl (8|M0) r80.0<1>:d r32.2<4;1,0>:ub 5:w
        shl (8|M0) r81.0<1>:d r33.0<4;1,0>:ub 5:w
        shl (8|M0) r82.0<1>:d r33.2<4;1,0>:ub 5:w
        add (8|M0) r79.0<1>:d r79.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r80.0<1>:d r80.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r81.0<1>:d r81.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r82.0<1>:d r82.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        shl (8|M0) r83.0<1>:d r34.0<4;1,0>:ub 5:w
        shl (8|M0) r84.0<1>:d r34.2<4;1,0>:ub 5:w
        shl (8|M0) r85.0<1>:d r35.0<4;1,0>:ub 5:w
        shl (8|M0) r86.0<1>:d r35.2<4;1,0>:ub 5:w
        add (8|M0) r83.0<1>:d r83.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r84.0<1>:d r84.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r85.0<1>:d r85.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r86.0<1>:d r86.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
(W)     send.slm (16|M0) r103 r79 null:0 0x0 0x04200500 {A@1,$0}
(W)     send.slm (16|M0) r105 r81 null:0 0x0 0x04200500 {A@1,$1}
(W)     send.slm (16|M0) r107 r83 null:0 0x0 0x04200500 {A@1,$2}
(W)     send.slm (16|M0) r109 r85 null:0 0x0 0x04200500 {A@1,$3}
        shl (8|M0) r63.0<1>:d r32.1<4;1,0>:ub 5:w {I@7}
        shl (8|M0) r64.0<1>:d r32.3<4;1,0>:ub 5:w
        shl (8|M0) r65.0<1>:d r33.1<4;1,0>:ub 5:w
        shl (8|M0) r66.0<1>:d r33.3<4;1,0>:ub 5:w
        add (8|M0) r63.0<1>:d r63.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r64.0<1>:d r64.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r65.0<1>:d r65.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r66.0<1>:d r66.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        shl (8|M0) r67.0<1>:d r34.1<4;1,0>:ub 5:w
        shl (8|M0) r68.0<1>:d r34.3<4;1,0>:ub 5:w
        shl (8|M0) r69.0<1>:d r35.1<4;1,0>:ub 5:w
        shl (8|M0) r70.0<1>:d r35.3<4;1,0>:ub 5:w
        add (8|M0) r67.0<1>:d r67.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r68.0<1>:d r68.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r69.0<1>:d r69.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r70.0<1>:d r70.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
(W)     send.slm (16|M0) r95 r63 null:0 0x0 0x04200500 {A@1,$4}
(W)     send.slm (16|M0) r97 r65 null:0 0x0 0x04200500 {A@1,$5}
(W)     send.slm (16|M0) r99 r67 null:0 0x0 0x04200500 {A@1,$6}
(W)     send.slm (16|M0) r101 r69 null:0 0x0 0x04200500 {A@1,$7}
        sync.nop null {A@1}
        mov (8|M0) r240.0<1>:ud r8.8<1;1,0>:uw
        mov (8|M0) r241.0<1>:ud r10.8<1;1,0>:uw
        shr (8|M0) r242.0<1>:ud r9.0<1;1,0>:ud r0.5<0;1,0>:ud
        shr (8|M0) r243.0<1>:ud r11.0<1;1,0>:ud r0.5<0;1,0>:ud
        shr (8|M0) r240.0<1>:ud r240.0<1;1,0>:ud r0.6<0;1,0>:ud {I@4}
        shr (8|M0) r241.0<1>:ud r241.0<1;1,0>:ud r0.6<0;1,0>:ud {I@4}
        mov (8|M0) r244.0<1>:f r8.0<1;1,0>:hf
        mov (8|M0) r246.0<1>:f r10.0<1;1,0>:hf
        shl (8|M0) r240.0<1>:ud r240.0<1;1,0>:ud 4:w {I@2}
        shl (8|M0) r241.0<1>:ud r241.0<1;1,0>:ud 4:w {I@2}
        and (8|M0) r240.0<1>:ud r240.0<1;1,0>:ud 48:w {I@2}
        and (8|M0) r241.0<1>:ud r241.0<1;1,0>:ud 48:w {I@2}
        bfn.0xF8 (8|M0) r240.0<1>:ud r242.0<1;0>:ud r0.7<0;0>:ud r240.0<1>:ud {I@2}
        bfn.0xF8 (8|M0) r241.0<1>:ud r243.0<1;0>:ud r0.7<0;0>:ud r241.0<1>:ud {I@2}
        add (8|M0) r240.0<1>:d r240.0<1;1,0>:d -32:w {I@2}
        add (8|M0) r241.0<1>:d r241.0<1;1,0>:d -32:w {I@2}
        sync.nop null {A@1}
        mov (8|M0) r56.0<1>:f r240.0<1;1,0>:d {I@2}
        mov (8|M0) r52.0<1>:f r241.0<1;1,0>:d {I@2}
        sync.nop null {A@1}
        mul (8|M0) r56.0<1>:f r244.0<1;1,0>:f r56.0<1;1,0>:f {F@2}
        mul (8|M0) r52.0<1>:f r246.0<1;1,0>:f r52.0<1;1,0>:f {F@2}
        sync.nop null {A@1}
        sync.allwr ($0,$1,$2,$3)
        shl (8|M0) r79.0<1>:d r40.0<4;1,0>:ub 5:w {I@7}
        shl (8|M0) r80.0<1>:d r40.2<4;1,0>:ub 5:w
        shl (8|M0) r81.0<1>:d r41.0<4;1,0>:ub 5:w
        shl (8|M0) r82.0<1>:d r41.2<4;1,0>:ub 5:w
        add (8|M0) r79.0<1>:d r79.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r80.0<1>:d r80.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r81.0<1>:d r81.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r82.0<1>:d r82.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        shl (8|M0) r83.0<1>:d r42.0<4;1,0>:ub 5:w
        shl (8|M0) r84.0<1>:d r42.2<4;1,0>:ub 5:w
        shl (8|M0) r85.0<1>:d r43.0<4;1,0>:ub 5:w
        shl (8|M0) r86.0<1>:d r43.2<4;1,0>:ub 5:w
        add (8|M0) r83.0<1>:d r83.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r84.0<1>:d r84.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r85.0<1>:d r85.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r86.0<1>:d r86.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
(W)     send.slm (16|M0) r87 r79 null:0 0x0 0x04200500 {A@1,$0}
(W)     send.slm (16|M0) r89 r81 null:0 0x0 0x04200500 {A@1,$1}
(W)     send.slm (16|M0) r91 r83 null:0 0x0 0x04200500 {A@1,$2}
(W)     send.slm (16|M0) r93 r85 null:0 0x0 0x04200500 {A@1,$3}
        sync.allwr ($4,$5,$6,$7)
        shl (8|M0) r63.0<1>:d r40.1<4;1,0>:ub 5:w {I@7}
        shl (8|M0) r64.0<1>:d r40.3<4;1,0>:ub 5:w
        shl (8|M0) r65.0<1>:d r41.1<4;1,0>:ub 5:w
        shl (8|M0) r66.0<1>:d r41.3<4;1,0>:ub 5:w
        add (8|M0) r63.0<1>:d r63.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r64.0<1>:d r64.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r65.0<1>:d r65.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r66.0<1>:d r66.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        shl (8|M0) r67.0<1>:d r42.1<4;1,0>:ub 5:w
        shl (8|M0) r68.0<1>:d r42.3<4;1,0>:ub 5:w
        shl (8|M0) r69.0<1>:d r43.1<4;1,0>:ub 5:w
        shl (8|M0) r70.0<1>:d r43.3<4;1,0>:ub 5:w
        add (8|M0) r67.0<1>:d r67.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r68.0<1>:d r68.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r69.0<1>:d r69.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r70.0<1>:d r70.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        sync.allrd ($0,$1,$2,$3)
(W)     send.slm (16|M0) r79 r63 null:0 0x0 0x04200500 {A@1,$4}
(W)     send.slm (16|M0) r81 r65 null:0 0x0 0x04200500 {A@1,$5}
(W)     send.slm (16|M0) r83 r67 null:0 0x0 0x04200500 {A@1,$6}
(W)     send.slm (16|M0) r85 r69 null:0 0x0 0x04200500 {A@1,$7}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        sync.allwr ($12,$13)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r16.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r16.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r20.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r20.0:hf {$3}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 23:ud
(W&~f1.1) jmpi LReady0_2
(W)     add (8|M0) r12.0<1>:ud r245.0<1;1,0>:ud r4.0<1;4,0>:ud {A@1}
(W)     add (8|M0) r13.0<1>:ud r245.0<1;1,0>:ud r4.2<1;4,0>:ud
(W)     add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r15.0<1>:ud r13.0<1;1,0>:ud 32:uw {A@2}
        sync.allrd ($2,$3)
(W)     send.ugm (16|M0) r16 r12 null:0 a0.0 0x24400700 {ExBSO,A@2,$12}
(W)     send.ugm (16|M0) r20 r14 null:0 a0.0 0x24400700 {ExBSO,A@1,$13}
LReady0_2:
        mad (8|M0) r112.0<1>:f r112.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r113.0<1>:f r113.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r114.0<1>:f r114.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r115.0<1>:f r115.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r116.0<1>:f r116.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r117.0<1>:f r117.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r118.0<1>:f r118.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r119.0<1>:f r119.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r120.0<1>:f r120.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r121.0<1>:f r121.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r122.0<1>:f r122.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r123.0<1>:f r123.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r124.0<1>:f r124.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r125.0<1>:f r125.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r126.0<1>:f r126.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r127.0<1>:f r127.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 15:ud
(W&~f1.1) jmpi LDone0
        sync.allwr ($14,$15)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r24.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r24.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r28.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r28.0:hf {$3}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 31:ud
(W&~f1.1) jmpi LReady0_3
(W)     add (8|M0) r54.0<1>:ud r245.0<1;1,0>:ud r4.4<1;4,0>:ud {A@1}
(W)     add (8|M0) r55.0<1>:ud r245.0<1;1,0>:ud r4.6<1;4,0>:ud
(W)     add (8|M0) r61.0<1>:ud r54.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r62.0<1>:ud r55.0<1;1,0>:ud 32:uw {A@2}
        sync.allrd ($2,$3)
(W)     send.ugm (16|M0) r24 r54 null:0 a0.0 0x24400700 {ExBSO,A@2,$14}
(W)     send.ugm (16|M0) r28 r61 null:0 a0.0 0x24400700 {ExBSO,A@1,$15}
LReady0_3:
        mad (8|M0) r128.0<1>:f r128.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r129.0<1>:f r129.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r130.0<1>:f r130.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r131.0<1>:f r131.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r132.0<1>:f r132.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r133.0<1>:f r133.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r134.0<1>:f r134.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r135.0<1>:f r135.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r136.0<1>:f r136.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r137.0<1>:f r137.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r138.0<1>:f r138.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r139.0<1>:f r139.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r140.0<1>:f r140.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r141.0<1>:f r141.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r142.0<1>:f r142.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r143.0<1>:f r143.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 23:ud
(W&~f1.1) jmpi LDone0
        sync.allwr ($12,$13)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r16.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r16.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r20.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r20.0:hf {$3}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 39:ud
(W&~f1.1) jmpi LReady0_4
(W)     add (8|M0) r12.0<1>:ud r245.0<1;1,0>:ud r7.0<1;4,0>:ud {A@1}
(W)     add (8|M0) r13.0<1>:ud r245.0<1;1,0>:ud r7.2<1;4,0>:ud
(W)     add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r15.0<1>:ud r13.0<1;1,0>:ud 32:uw {A@2}
        sync.allrd ($2,$3)
(W)     send.ugm (16|M0) r16 r12 null:0 a0.0 0x24400700 {ExBSO,A@2,$12}
(W)     send.ugm (16|M0) r20 r14 null:0 a0.0 0x24400700 {ExBSO,A@1,$13}
LReady0_4:
        mad (8|M0) r144.0<1>:f r144.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 31:ud
(W&~f1.1) jmpi LDone0
        sync.allwr ($14,$15)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r24.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r24.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r28.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r28.0:hf {$3}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 47:ud
(W&~f1.1) jmpi LReady0_5
(W)     add (8|M0) r54.0<1>:ud r245.0<1;1,0>:ud r7.4<1;4,0>:ud {A@1}
(W)     add (8|M0) r55.0<1>:ud r245.0<1;1,0>:ud r7.6<1;4,0>:ud
(W)     add (8|M0) r61.0<1>:ud r54.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r62.0<1>:ud r55.0<1;1,0>:ud 32:uw {A@2}
        sync.allrd ($2,$3)
(W)     send.ugm (16|M0) r24 r54 null:0 a0.0 0x24400700 {ExBSO,A@2,$14}
(W)     send.ugm (16|M0) r28 r61 null:0 a0.0 0x24400700 {ExBSO,A@1,$15}
LReady0_5:
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 39:ud
(W&~f1.1) jmpi LDone0
        sync.allwr ($12,$13)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r16.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r16.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r20.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r20.0:hf {$3}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 55:ud
(W&~f1.1) jmpi LReady0_6
(W)     add (8|M0) r12.0<1>:ud r245.0<1;1,0>:ud r111.0<1;4,0>:ud {A@1}
(W)     add (8|M0) r13.0<1>:ud r245.0<1;1,0>:ud r111.2<1;4,0>:ud
(W)     add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r15.0<1>:ud r13.0<1;1,0>:ud 32:uw {A@2}
        sync.allrd ($2,$3)
(W)     send.ugm (16|M0) r16 r12 null:0 a0.0 0x24400700 {ExBSO,A@2,$12}
(W)     send.ugm (16|M0) r20 r14 null:0 a0.0 0x24400700 {ExBSO,A@1,$13}
LReady0_6:
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 47:ud
(W&~f1.1) jmpi LDone0
        sync.allwr ($14,$15)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r24.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r24.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r28.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r28.0:hf {$3}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 63:ud
(W&~f1.1) jmpi LReady0_7
(W)     add (8|M0) r54.0<1>:ud r245.0<1;1,0>:ud r111.4<1;4,0>:ud {A@1}
(W)     add (8|M0) r55.0<1>:ud r245.0<1;1,0>:ud r111.6<1;4,0>:ud
(W)     add (8|M0) r61.0<1>:ud r54.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r62.0<1>:ud r55.0<1;1,0>:ud 32:uw {A@2}
        sync.allrd ($2,$3)
(W)     send.ugm (16|M0) r24 r54 null:0 a0.0 0x24400700 {ExBSO,A@2,$14}
(W)     send.ugm (16|M0) r28 r61 null:0 a0.0 0x24400700 {ExBSO,A@1,$15}
LReady0_7:
        mad (8|M0) r192.0<1>:f r192.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r193.0<1>:f r193.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r194.0<1>:f r194.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r195.0<1>:f r195.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r196.0<1>:f r196.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r197.0<1>:f r197.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r198.0<1>:f r198.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r199.0<1>:f r199.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r200.0<1>:f r200.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r201.0<1>:f r201.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r202.0<1>:f r202.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r203.0<1>:f r203.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r204.0<1>:f r204.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r205.0<1>:f r205.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r206.0<1>:f r206.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r207.0<1>:f r207.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 55:ud
(W&~f1.1) jmpi LDone0
        sync.allwr ($12,$13)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r16.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r16.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r20.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r20.0:hf {$3}
        mad (8|M0) r208.0<1>:f r208.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r209.0<1>:f r209.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r210.0<1>:f r210.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r211.0<1>:f r211.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r212.0<1>:f r212.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r213.0<1>:f r213.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r214.0<1>:f r214.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r215.0<1>:f r215.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r216.0<1>:f r216.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r217.0<1>:f r217.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r218.0<1>:f r218.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r219.0<1>:f r219.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r220.0<1>:f r220.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r221.0<1>:f r221.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r222.0<1>:f r222.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r223.0<1>:f r223.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 63:ud
(W&~f1.1) jmpi LDone0
        sync.allwr ($14,$15)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r24.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r24.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r28.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r28.0:hf {$3}
        mad (8|M0) r224.0<1>:f r224.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r225.0<1>:f r225.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r226.0<1>:f r226.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r227.0<1>:f r227.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r228.0<1>:f r228.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r229.0<1>:f r229.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r230.0<1>:f r230.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r231.0<1>:f r231.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r232.0<1>:f r232.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r233.0<1>:f r233.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r234.0<1>:f r234.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r235.0<1>:f r235.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r236.0<1>:f r236.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r237.0<1>:f r237.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r238.0<1>:f r238.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r239.0<1>:f r239.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
LDone0:
        sync.nop                             null                             {Compacted,F@1}
(W)     add (1|M0) r0.0<1>:ud r0.0<0;1,0>:ud 1:w
(W)     add (8|M0) r245.0<1>:ud r245.0<1;1,0>:ud 64:uw
(W)     add (8|M0) r12.0<1>:ud r245.0<1;1,0>:ud r3.0<1;4,0>:ud {A@1}
(W)     add (8|M0) r13.0<1>:ud r245.0<1;1,0>:ud r3.2<1;4,0>:ud
(W)     add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r15.0<1>:ud r13.0<1;1,0>:ud 32:uw {A@2}
(W)     send.ugm (16|M0) r16 r12 null:0 a0.0 0x24400700 {ExBSO,A@2,$12}
(W)     send.ugm (16|M0) r20 r14 null:0 a0.0 0x24400700 {ExBSO,A@1,$13}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 15:ud
(W&~f1.1) jmpi LReady1_1
(W)     add (8|M0) r54.0<1>:ud r245.0<1;1,0>:ud r3.4<1;4,0>:ud {A@1}
(W)     add (8|M0) r55.0<1>:ud r245.0<1;1,0>:ud r3.6<1;4,0>:ud
(W)     add (8|M0) r61.0<1>:ud r54.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r62.0<1>:ud r55.0<1;1,0>:ud 32:uw {A@2}
(W)     send.ugm (16|M0) r24 r54 null:0 a0.0 0x24400700 {ExBSO,A@2,$14}
(W)     send.ugm (16|M0) r28 r61 null:0 a0.0 0x24400700 {ExBSO,A@1,$15}
LReady1_1:
// Consume the second panel before fetching the next pair. Skip the
// final prefetch and refresh scales only at the next 4352-byte block.
(W)     and (1|M0) r84.0<1>:ud r0.0<0;1,0>:ud 7:w
        sync.nop null {I@1}
// The first header GRF holds d[8] and scales_h[8], the second scales_l[8].
// Combine two high and four low bits per panel before subtracting 32.
(W)     shl (1|M0) r0.5<1>:ud r84.0<0;1,0>:ud 2:w
(W)     shl (1|M0) r0.6<1>:ud r84.0<0;1,0>:ud 1:w
        sync.nop null {A@1}
        mov (8|M0) r71.0<1>:ud r36.0<1;1,0>:ud
        mov (8|M0) r72.0<1>:ud r37.0<1;1,0>:ud
        mov (8|M0) r73.0<1>:ud r38.0<1;1,0>:ud
        mov (8|M0) r74.0<1>:ud r39.0<1;1,0>:ud
        mov (8|M0) r75.0<1>:ud r44.0<1;1,0>:ud
        mov (8|M0) r76.0<1>:ud r45.0<1;1,0>:ud
        mov (8|M0) r77.0<1>:ud r46.0<1;1,0>:ud
        mov (8|M0) r78.0<1>:ud r47.0<1;1,0>:ud
        mov (8|M0) r252.0<1>:ud r8.0<1;1,0>:ud
        mov (8|M0) r253.0<1>:ud r9.0<1;1,0>:ud
        mov (8|M0) r254.0<1>:ud r10.0<1;1,0>:ud
        mov (8|M0) r255.0<1>:ud r11.0<1;1,0>:ud
(W)     add (1|M0) r53.7<1>:ud r0.0<0;1,0>:ud 1:w
(W)     cmp (1|M0) (lt)f1.1 null<1>:ud r53.7<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W&~f1.1) jmpi LNoNext
(W)     shr (1|M0) r53.4<1>:ud r53.7<0;1,0>:ud 3:w {A@1}
(W)     and (1|M0) r53.5<1>:ud r53.7<0;1,0>:ud 7:w
(W)     mul (1|M0) r53.4<1>:ud r53.4<0;1,0>:ud 4352:w {I@2}
(W)     shl (1|M0) r53.6<1>:ud r53.5<0;1,0>:ud 9:w {I@2}
(W)     add3 (1|M0) r57.0<1>:d r5.7<0;0>:d r1.3<0;0>:d r53.4<0>:d {I@2}
(W)     add3 (1|M0) r58.0<1>:d r5.6<0;0>:d r1.3<0;0>:d r53.4<0>:d
(W)     cmp (1|M0) (eq)f1.1 null<1>:ud r53.5<0;1,0>:ud 0:ud
(W&~f1.1) jmpi LHeaderReady
(W)     send.ugm (1|M0) r8 r57 null:0 a0.1 0x2220D500 {ExBSO,A@2,$8}
(W)     send.ugm (1|M0) r10 r58 null:0 a0.2 0x2220D500 {ExBSO,A@1,$9}
LHeaderReady:
(W)     add (1|M0) r53.6<1>:ud r53.6<0;1,0>:ud r1.4<0;1,0>:ud {I@3}
(W)     add3 (1|M0) r59.0<1>:d r57.0<0;0>:d r53.6<0;0>:d 256:w {I@1}
(W)     add3 (1|M0) r60.0<1>:d r58.0<0;0>:d r53.6<0;0>:d 256:w {I@2}
// As at the first panels.
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r248.0<0;1,0>:ud 64:uw {A@1}
(W&f1.1) jmpi LPanelsCached1
(W)     send.ugm (1|M0) r32 r59 null:0 a0.1 0x2282F500 {ExBSO,A@1,$10}
(W)     send.ugm (1|M0) r40 r60 null:0 a0.2 0x2282F500 {ExBSO,A@1,$11}
(W)     jmpi LNoNext
LPanelsCached1:
(W)     send.ugm (1|M0) r32 r59 null:0 a0.1 0x2284F500 {ExBSO,A@1,$10}
(W)     send.ugm (1|M0) r40 r60 null:0 a0.2 0x2284F500 {ExBSO,A@1,$11}
LNoNext:
        sync.nop null {A@1}
// Native SIMD8 lane l owns row first+l. A four-byte source stride picks
// the same byte of each lane's dword. Bytes 0 and 2 give low-plane pairs,
// 1 and 3 high-plane pairs. Each index selects one four-byte SLM word.
// Adjacent table indices occupy consecutive banks. The lookup is a gather.
// One 16-lane (W) gather takes two address registers, the indices of bytes
// 0 and 2 (or 1 and 3) of one source register, and fills two registers as
// two 8-lane gathers would: lane l stays row first+l in each of them.
// Address vectors alternate between r79..86 and r63..70, and a wait between
// the groups of four frees the scoreboard IDs and those registers.
        shl (8|M0) r79.0<1>:d r71.0<4;1,0>:ub 5:w {I@7}
        shl (8|M0) r80.0<1>:d r71.2<4;1,0>:ub 5:w
        shl (8|M0) r81.0<1>:d r72.0<4;1,0>:ub 5:w
        shl (8|M0) r82.0<1>:d r72.2<4;1,0>:ub 5:w
        add (8|M0) r79.0<1>:d r79.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r80.0<1>:d r80.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r81.0<1>:d r81.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r82.0<1>:d r82.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        shl (8|M0) r83.0<1>:d r73.0<4;1,0>:ub 5:w
        shl (8|M0) r84.0<1>:d r73.2<4;1,0>:ub 5:w
        shl (8|M0) r85.0<1>:d r74.0<4;1,0>:ub 5:w
        shl (8|M0) r86.0<1>:d r74.2<4;1,0>:ub 5:w
        add (8|M0) r83.0<1>:d r83.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r84.0<1>:d r84.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r85.0<1>:d r85.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r86.0<1>:d r86.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
(W)     send.slm (16|M0) r103 r79 null:0 0x0 0x04200500 {A@1,$0}
(W)     send.slm (16|M0) r105 r81 null:0 0x0 0x04200500 {A@1,$1}
(W)     send.slm (16|M0) r107 r83 null:0 0x0 0x04200500 {A@1,$2}
(W)     send.slm (16|M0) r109 r85 null:0 0x0 0x04200500 {A@1,$3}
        shl (8|M0) r63.0<1>:d r71.1<4;1,0>:ub 5:w {I@7}
        shl (8|M0) r64.0<1>:d r71.3<4;1,0>:ub 5:w
        shl (8|M0) r65.0<1>:d r72.1<4;1,0>:ub 5:w
        shl (8|M0) r66.0<1>:d r72.3<4;1,0>:ub 5:w
        add (8|M0) r63.0<1>:d r63.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r64.0<1>:d r64.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r65.0<1>:d r65.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r66.0<1>:d r66.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        shl (8|M0) r67.0<1>:d r73.1<4;1,0>:ub 5:w
        shl (8|M0) r68.0<1>:d r73.3<4;1,0>:ub 5:w
        shl (8|M0) r69.0<1>:d r74.1<4;1,0>:ub 5:w
        shl (8|M0) r70.0<1>:d r74.3<4;1,0>:ub 5:w
        add (8|M0) r67.0<1>:d r67.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r68.0<1>:d r68.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r69.0<1>:d r69.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r70.0<1>:d r70.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
(W)     send.slm (16|M0) r95 r63 null:0 0x0 0x04200500 {A@1,$4}
(W)     send.slm (16|M0) r97 r65 null:0 0x0 0x04200500 {A@1,$5}
(W)     send.slm (16|M0) r99 r67 null:0 0x0 0x04200500 {A@1,$6}
(W)     send.slm (16|M0) r101 r69 null:0 0x0 0x04200500 {A@1,$7}
        sync.nop null {A@1}
        mov (8|M0) r240.0<1>:ud r252.8<1;1,0>:uw
        mov (8|M0) r241.0<1>:ud r254.8<1;1,0>:uw
        shr (8|M0) r242.0<1>:ud r253.0<1;1,0>:ud r0.5<0;1,0>:ud
        shr (8|M0) r243.0<1>:ud r255.0<1;1,0>:ud r0.5<0;1,0>:ud
        shr (8|M0) r240.0<1>:ud r240.0<1;1,0>:ud r0.6<0;1,0>:ud {I@4}
        shr (8|M0) r241.0<1>:ud r241.0<1;1,0>:ud r0.6<0;1,0>:ud {I@4}
        mov (8|M0) r244.0<1>:f r252.0<1;1,0>:hf
        mov (8|M0) r246.0<1>:f r254.0<1;1,0>:hf
        shl (8|M0) r240.0<1>:ud r240.0<1;1,0>:ud 4:w {I@2}
        shl (8|M0) r241.0<1>:ud r241.0<1;1,0>:ud 4:w {I@2}
        and (8|M0) r240.0<1>:ud r240.0<1;1,0>:ud 48:w {I@2}
        and (8|M0) r241.0<1>:ud r241.0<1;1,0>:ud 48:w {I@2}
        bfn.0xF8 (8|M0) r240.0<1>:ud r242.0<1;0>:ud r0.7<0;0>:ud r240.0<1>:ud {I@2}
        bfn.0xF8 (8|M0) r241.0<1>:ud r243.0<1;0>:ud r0.7<0;0>:ud r241.0<1>:ud {I@2}
        add (8|M0) r240.0<1>:d r240.0<1;1,0>:d -32:w {I@2}
        add (8|M0) r241.0<1>:d r241.0<1;1,0>:d -32:w {I@2}
        sync.nop null {A@1}
        mov (8|M0) r56.0<1>:f r240.0<1;1,0>:d {I@2}
        mov (8|M0) r52.0<1>:f r241.0<1;1,0>:d {I@2}
        sync.nop null {A@1}
        mul (8|M0) r56.0<1>:f r244.0<1;1,0>:f r56.0<1;1,0>:f {F@2}
        mul (8|M0) r52.0<1>:f r246.0<1;1,0>:f r52.0<1;1,0>:f {F@2}
        sync.nop null {A@1}
        sync.allwr ($0,$1,$2,$3)
        shl (8|M0) r79.0<1>:d r75.0<4;1,0>:ub 5:w {I@7}
        shl (8|M0) r80.0<1>:d r75.2<4;1,0>:ub 5:w
        shl (8|M0) r81.0<1>:d r76.0<4;1,0>:ub 5:w
        shl (8|M0) r82.0<1>:d r76.2<4;1,0>:ub 5:w
        add (8|M0) r79.0<1>:d r79.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r80.0<1>:d r80.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r81.0<1>:d r81.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r82.0<1>:d r82.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        shl (8|M0) r83.0<1>:d r77.0<4;1,0>:ub 5:w
        shl (8|M0) r84.0<1>:d r77.2<4;1,0>:ub 5:w
        shl (8|M0) r85.0<1>:d r78.0<4;1,0>:ub 5:w
        shl (8|M0) r86.0<1>:d r78.2<4;1,0>:ub 5:w
        add (8|M0) r83.0<1>:d r83.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r84.0<1>:d r84.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r85.0<1>:d r85.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r86.0<1>:d r86.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
(W)     send.slm (16|M0) r87 r79 null:0 0x0 0x04200500 {A@1,$0}
(W)     send.slm (16|M0) r89 r81 null:0 0x0 0x04200500 {A@1,$1}
(W)     send.slm (16|M0) r91 r83 null:0 0x0 0x04200500 {A@1,$2}
(W)     send.slm (16|M0) r93 r85 null:0 0x0 0x04200500 {A@1,$3}
        sync.allwr ($4,$5,$6,$7)
        shl (8|M0) r63.0<1>:d r75.1<4;1,0>:ub 5:w {I@7}
        shl (8|M0) r64.0<1>:d r75.3<4;1,0>:ub 5:w
        shl (8|M0) r65.0<1>:d r76.1<4;1,0>:ub 5:w
        shl (8|M0) r66.0<1>:d r76.3<4;1,0>:ub 5:w
        add (8|M0) r63.0<1>:d r63.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r64.0<1>:d r64.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r65.0<1>:d r65.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r66.0<1>:d r66.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        shl (8|M0) r67.0<1>:d r77.1<4;1,0>:ub 5:w
        shl (8|M0) r68.0<1>:d r77.3<4;1,0>:ub 5:w
        shl (8|M0) r69.0<1>:d r78.1<4;1,0>:ub 5:w
        shl (8|M0) r70.0<1>:d r78.3<4;1,0>:ub 5:w
        add (8|M0) r67.0<1>:d r67.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r68.0<1>:d r68.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r69.0<1>:d r69.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        add (8|M0) r70.0<1>:d r70.0<1;1,0>:d r249.0<1;1,0>:d {I@4}
        sync.allrd ($0,$1,$2,$3)
(W)     send.slm (16|M0) r79 r63 null:0 0x0 0x04200500 {A@1,$4}
(W)     send.slm (16|M0) r81 r65 null:0 0x0 0x04200500 {A@1,$5}
(W)     send.slm (16|M0) r83 r67 null:0 0x0 0x04200500 {A@1,$6}
(W)     send.slm (16|M0) r85 r69 null:0 0x0 0x04200500 {A@1,$7}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        sync.allwr ($12,$13)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r16.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r16.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r20.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r20.0:hf {$3}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 23:ud
(W&~f1.1) jmpi LReady1_2
(W)     add (8|M0) r12.0<1>:ud r245.0<1;1,0>:ud r4.0<1;4,0>:ud {A@1}
(W)     add (8|M0) r13.0<1>:ud r245.0<1;1,0>:ud r4.2<1;4,0>:ud
(W)     add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r15.0<1>:ud r13.0<1;1,0>:ud 32:uw {A@2}
        sync.allrd ($2,$3)
(W)     send.ugm (16|M0) r16 r12 null:0 a0.0 0x24400700 {ExBSO,A@2,$12}
(W)     send.ugm (16|M0) r20 r14 null:0 a0.0 0x24400700 {ExBSO,A@1,$13}
LReady1_2:
        mad (8|M0) r112.0<1>:f r112.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r113.0<1>:f r113.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r114.0<1>:f r114.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r115.0<1>:f r115.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r116.0<1>:f r116.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r117.0<1>:f r117.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r118.0<1>:f r118.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r119.0<1>:f r119.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r120.0<1>:f r120.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r121.0<1>:f r121.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r122.0<1>:f r122.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r123.0<1>:f r123.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r124.0<1>:f r124.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r125.0<1>:f r125.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r126.0<1>:f r126.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r127.0<1>:f r127.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 15:ud
(W&~f1.1) jmpi LDone1
        sync.allwr ($14,$15)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r24.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r24.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r28.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r28.0:hf {$3}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 31:ud
(W&~f1.1) jmpi LReady1_3
(W)     add (8|M0) r54.0<1>:ud r245.0<1;1,0>:ud r4.4<1;4,0>:ud {A@1}
(W)     add (8|M0) r55.0<1>:ud r245.0<1;1,0>:ud r4.6<1;4,0>:ud
(W)     add (8|M0) r61.0<1>:ud r54.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r62.0<1>:ud r55.0<1;1,0>:ud 32:uw {A@2}
        sync.allrd ($2,$3)
(W)     send.ugm (16|M0) r24 r54 null:0 a0.0 0x24400700 {ExBSO,A@2,$14}
(W)     send.ugm (16|M0) r28 r61 null:0 a0.0 0x24400700 {ExBSO,A@1,$15}
LReady1_3:
        mad (8|M0) r128.0<1>:f r128.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r129.0<1>:f r129.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r130.0<1>:f r130.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r131.0<1>:f r131.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r132.0<1>:f r132.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r133.0<1>:f r133.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r134.0<1>:f r134.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r135.0<1>:f r135.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r136.0<1>:f r136.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r137.0<1>:f r137.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r138.0<1>:f r138.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r139.0<1>:f r139.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r140.0<1>:f r140.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r141.0<1>:f r141.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r142.0<1>:f r142.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r143.0<1>:f r143.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 23:ud
(W&~f1.1) jmpi LDone1
        sync.allwr ($12,$13)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r16.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r16.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r20.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r20.0:hf {$3}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 39:ud
(W&~f1.1) jmpi LReady1_4
(W)     add (8|M0) r12.0<1>:ud r245.0<1;1,0>:ud r7.0<1;4,0>:ud {A@1}
(W)     add (8|M0) r13.0<1>:ud r245.0<1;1,0>:ud r7.2<1;4,0>:ud
(W)     add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r15.0<1>:ud r13.0<1;1,0>:ud 32:uw {A@2}
        sync.allrd ($2,$3)
(W)     send.ugm (16|M0) r16 r12 null:0 a0.0 0x24400700 {ExBSO,A@2,$12}
(W)     send.ugm (16|M0) r20 r14 null:0 a0.0 0x24400700 {ExBSO,A@1,$13}
LReady1_4:
        mad (8|M0) r144.0<1>:f r144.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 31:ud
(W&~f1.1) jmpi LDone1
        sync.allwr ($14,$15)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r24.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r24.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r28.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r28.0:hf {$3}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 47:ud
(W&~f1.1) jmpi LReady1_5
(W)     add (8|M0) r54.0<1>:ud r245.0<1;1,0>:ud r7.4<1;4,0>:ud {A@1}
(W)     add (8|M0) r55.0<1>:ud r245.0<1;1,0>:ud r7.6<1;4,0>:ud
(W)     add (8|M0) r61.0<1>:ud r54.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r62.0<1>:ud r55.0<1;1,0>:ud 32:uw {A@2}
        sync.allrd ($2,$3)
(W)     send.ugm (16|M0) r24 r54 null:0 a0.0 0x24400700 {ExBSO,A@2,$14}
(W)     send.ugm (16|M0) r28 r61 null:0 a0.0 0x24400700 {ExBSO,A@1,$15}
LReady1_5:
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 39:ud
(W&~f1.1) jmpi LDone1
        sync.allwr ($12,$13)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r16.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r16.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r20.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r20.0:hf {$3}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 55:ud
(W&~f1.1) jmpi LReady1_6
(W)     add (8|M0) r12.0<1>:ud r245.0<1;1,0>:ud r111.0<1;4,0>:ud {A@1}
(W)     add (8|M0) r13.0<1>:ud r245.0<1;1,0>:ud r111.2<1;4,0>:ud
(W)     add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r15.0<1>:ud r13.0<1;1,0>:ud 32:uw {A@2}
        sync.allrd ($2,$3)
(W)     send.ugm (16|M0) r16 r12 null:0 a0.0 0x24400700 {ExBSO,A@2,$12}
(W)     send.ugm (16|M0) r20 r14 null:0 a0.0 0x24400700 {ExBSO,A@1,$13}
LReady1_6:
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 47:ud
(W&~f1.1) jmpi LDone1
        sync.allwr ($14,$15)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r24.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r24.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r28.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r28.0:hf {$3}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 63:ud
(W&~f1.1) jmpi LReady1_7
(W)     add (8|M0) r54.0<1>:ud r245.0<1;1,0>:ud r111.4<1;4,0>:ud {A@1}
(W)     add (8|M0) r55.0<1>:ud r245.0<1;1,0>:ud r111.6<1;4,0>:ud
(W)     add (8|M0) r61.0<1>:ud r54.0<1;1,0>:ud 32:uw {A@2}
(W)     add (8|M0) r62.0<1>:ud r55.0<1;1,0>:ud 32:uw {A@2}
        sync.allrd ($2,$3)
(W)     send.ugm (16|M0) r24 r54 null:0 a0.0 0x24400700 {ExBSO,A@2,$14}
(W)     send.ugm (16|M0) r28 r61 null:0 a0.0 0x24400700 {ExBSO,A@1,$15}
LReady1_7:
        mad (8|M0) r192.0<1>:f r192.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r193.0<1>:f r193.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r194.0<1>:f r194.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r195.0<1>:f r195.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r196.0<1>:f r196.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r197.0<1>:f r197.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r198.0<1>:f r198.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r199.0<1>:f r199.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r200.0<1>:f r200.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r201.0<1>:f r201.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r202.0<1>:f r202.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r203.0<1>:f r203.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r204.0<1>:f r204.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r205.0<1>:f r205.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r206.0<1>:f r206.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r207.0<1>:f r207.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 55:ud
(W&~f1.1) jmpi LDone1
        sync.allwr ($12,$13)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r16.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r16.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r20.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r20.0:hf {$3}
        mad (8|M0) r208.0<1>:f r208.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r209.0<1>:f r209.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r210.0<1>:f r210.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r211.0<1>:f r211.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r212.0<1>:f r212.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r213.0<1>:f r213.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r214.0<1>:f r214.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r215.0<1>:f r215.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r216.0<1>:f r216.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r217.0<1>:f r217.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r218.0<1>:f r218.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r219.0<1>:f r219.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r220.0<1>:f r220.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r221.0<1>:f r221.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r222.0<1>:f r222.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r223.0<1>:f r223.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.0<0;1,0>:ud 63:ud
(W&~f1.1) jmpi LDone1
        sync.allwr ($14,$15)
        dpasw.8x8 (8|M0) r71:f null:f r103:hf r24.0:hf {$0}
        dpasw.8x8 (8|M0) r63:f null:f r87:hf r24.0:hf {$1}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r71:f r71:f r95:hf r28.0:hf {$2}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r63:f r63:f r79:hf r28.0:hf {$3}
        mad (8|M0) r224.0<1>:f r224.0<1;0>:f r56.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r225.0<1>:f r225.0<1;0>:f r56.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r226.0<1>:f r226.0<1;0>:f r56.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r227.0<1>:f r227.0<1;0>:f r56.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r228.0<1>:f r228.0<1;0>:f r56.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r229.0<1>:f r229.0<1;0>:f r56.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r230.0<1>:f r230.0<1;0>:f r56.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r231.0<1>:f r231.0<1;0>:f r56.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r232.0<1>:f r232.0<1;0>:f r52.0<1;0>:f r63.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r233.0<1>:f r233.0<1;0>:f r52.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r234.0<1>:f r234.0<1;0>:f r52.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r235.0<1>:f r235.0<1;0>:f r52.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r236.0<1>:f r236.0<1;0>:f r52.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r237.0<1>:f r237.0<1;0>:f r52.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r238.0<1>:f r238.0<1;0>:f r52.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r239.0<1>:f r239.0<1;0>:f r52.0<1;0>:f r70.0<1>:f {Compacted}
LDone1:
        sync.nop                             null                             {Compacted,F@1}
(W)     add (1|M0) r0.0<1>:ud r0.0<0;1,0>:ud 1:w
(W)     add (8|M0) r245.0<1>:ud r245.0<1;1,0>:ud 64:uw
(W)     cmp (8|M0) (lt)f1.1 null<1>:ud r0.0<0;1,0>:ud r248.1<0;1,0>:ud {I@2}
(f1.1)  goto.b (8|M0)                        L8600                  L3912
L8600:
        join (8|M0)                          L17032
L8616:
// The two retained CT accumulators now hold gate and up of the same eight channels.
// The matrix loop and its per-projection FMA order are unchanged. Retire its sends
// before reusing temporary registers for the exact SiLU and FP16 packing epilogue.
(W)     sync.allrd                           null
(W)     sync.allwr                           null
(W)     mov (1|M0)               r80.0<1>:ud   r5.0<0;1,0>:ud
(W)     shr (1|M0)               r81.0<1>:ud   r5.5<0;1,0>:ud    1:w
        sync.nop                             null                             {A@1}
(W)     mul (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:uw
(W)     shr (1|M0)               r82.0<1>:ud   r6.7<0;1,0>:ud    5:w
(W)     shr (1|M0)               r83.0<1>:ud   r6.7<0;1,0>:ud    4:w
(W)     and (1|M0)               r84.0<1>:ud   r6.7<0;1,0>:ud    15:ud
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r82.0<1>:ud   r82.0<0;1,0>:ud   7:w
(W)     and (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   1:ud
(W)     shr (1|M0)               r84.0<1>:ud   r84.0<0;1,0>:ud   1:w
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   6:w
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r82.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     add3 (1|M0)              r80.0<1>:ud   r80.0<0;0>:ud     r83.0<0;0>:ud     r84.0<0>:ud
(W)     add (1|M0)               r85.0<1>:ud   r0.4<0;1,0>:ud  -r0.2<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   2:w
(W)     shl (1|M0)               r81.0<1>:ud   r5.5<0;1,0>:ud    4:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:ud
        sync.nop                             null                             {A@1}
// FP16 channel/2 is a dword index; channel&1 selects its half. A native SIMD8
// conversion packs eight adjacent channels into four dwords. Each entry advances
// eight dwords, and each 16-channel half advances 64: identical to the existing
// down operands. All eight entries are written, including the repeated input tail.
LJointTile0:
        mul (8|M0) r44.0<1>:f r112.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r45.0<1>:f r113.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r46.0<1>:f r114.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r47.0<1>:f r115.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r48.0<1>:f r116.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r49.0<1>:f r117.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r50.0<1>:f r118.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r51.0<1>:f r119.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {F@1}
        math.exp (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.exp (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.exp (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.exp (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.exp (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.exp (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.exp (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.exp (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        add (8|M0) r44.0<1>:f r36.0<1;1,0>:f 1.0:f {$0.dst}
        add (8|M0) r45.0<1>:f r37.0<1;1,0>:f 1.0:f {$1.dst}
        add (8|M0) r46.0<1>:f r38.0<1;1,0>:f 1.0:f {$2.dst}
        add (8|M0) r47.0<1>:f r39.0<1;1,0>:f 1.0:f {$3.dst}
        add (8|M0) r48.0<1>:f r40.0<1;1,0>:f 1.0:f {$4.dst}
        add (8|M0) r49.0<1>:f r41.0<1;1,0>:f 1.0:f {$5.dst}
        add (8|M0) r50.0<1>:f r42.0<1;1,0>:f 1.0:f {$6.dst}
        add (8|M0) r51.0<1>:f r43.0<1;1,0>:f 1.0:f {$7.dst}
        sync.nop null {F@1}
        math.inv (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.inv (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.inv (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.inv (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.inv (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.inv (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.inv (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.inv (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        mul (8|M0) r44.0<1>:f r112.0<1;1,0>:f r36.0<1;1,0>:f {$0.dst}
        mul (8|M0) r45.0<1>:f r113.0<1;1,0>:f r37.0<1;1,0>:f {$1.dst}
        mul (8|M0) r46.0<1>:f r114.0<1;1,0>:f r38.0<1;1,0>:f {$2.dst}
        mul (8|M0) r47.0<1>:f r115.0<1;1,0>:f r39.0<1;1,0>:f {$3.dst}
        mul (8|M0) r48.0<1>:f r116.0<1;1,0>:f r40.0<1;1,0>:f {$4.dst}
        mul (8|M0) r49.0<1>:f r117.0<1;1,0>:f r41.0<1;1,0>:f {$5.dst}
        mul (8|M0) r50.0<1>:f r118.0<1;1,0>:f r42.0<1;1,0>:f {$6.dst}
        mul (8|M0) r51.0<1>:f r119.0<1;1,0>:f r43.0<1;1,0>:f {$7.dst}
        mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r120.0<1;1,0>:f {F@1}
        mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r121.0<1;1,0>:f
        mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r122.0<1;1,0>:f
        mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r123.0<1;1,0>:f
        mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r124.0<1;1,0>:f
        mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r125.0<1;1,0>:f
        mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r126.0<1;1,0>:f
        mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r127.0<1;1,0>:f
        mov (8|M0) r36.0<1>:hf r44.0<1;1,0>:f {F@1}
        mov (8|M0) r37.0<1>:hf r45.0<1;1,0>:f
        mov (8|M0) r38.0<1>:hf r46.0<1;1,0>:f
        mov (8|M0) r39.0<1>:hf r47.0<1;1,0>:f
        mov (8|M0) r40.0<1>:hf r48.0<1;1,0>:f
        mov (8|M0) r41.0<1>:hf r49.0<1;1,0>:f
        mov (8|M0) r42.0<1>:hf r50.0<1;1,0>:f
        mov (8|M0) r43.0<1>:hf r51.0<1;1,0>:f
(W)     add (1|M0) r104.0<1>:ud r80.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r105.0<1>:ud r80.0<0;1,0>:ud 32:ud
(W)     add (1|M0) r106.0<1>:ud r80.0<0;1,0>:ud 64:ud
(W)     add (1|M0) r107.0<1>:ud r80.0<0;1,0>:ud 96:ud
(W)     add (1|M0) r108.0<1>:ud r80.0<0;1,0>:ud 128:ud
(W)     add (1|M0) r109.0<1>:ud r80.0<0;1,0>:ud 160:ud
(W)     add (1|M0) r110.0<1>:ud r80.0<0;1,0>:ud 192:ud
(W)     add (1|M0) r111.0<1>:ud r80.0<0;1,0>:ud 224:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r104 r36:1 a0.0 0x2200B504 {ExBSO,$0}
(W)     send.ugm (1|M0) null r105 r37:1 a0.0 0x2200B504 {ExBSO,$1}
(W)     send.ugm (1|M0) null r106 r38:1 a0.0 0x2200B504 {ExBSO,$2}
(W)     send.ugm (1|M0) null r107 r39:1 a0.0 0x2200B504 {ExBSO,$3}
(W)     send.ugm (1|M0) null r108 r40:1 a0.0 0x2200B504 {ExBSO,$4}
(W)     send.ugm (1|M0) null r109 r41:1 a0.0 0x2200B504 {ExBSO,$5}
(W)     send.ugm (1|M0) null r110 r42:1 a0.0 0x2200B504 {ExBSO,$6}
(W)     send.ugm (1|M0) null r111 r43:1 a0.0 0x2200B504 {ExBSO,$7}
(W)     sync.allrd null
LJointTile1:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   8:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0) r44.0<1>:f r128.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r45.0<1>:f r129.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r46.0<1>:f r130.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r47.0<1>:f r131.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r48.0<1>:f r132.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r49.0<1>:f r133.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r50.0<1>:f r134.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r51.0<1>:f r135.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {F@1}
        math.exp (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.exp (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.exp (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.exp (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.exp (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.exp (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.exp (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.exp (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        add (8|M0) r44.0<1>:f r36.0<1;1,0>:f 1.0:f {$0.dst}
        add (8|M0) r45.0<1>:f r37.0<1;1,0>:f 1.0:f {$1.dst}
        add (8|M0) r46.0<1>:f r38.0<1;1,0>:f 1.0:f {$2.dst}
        add (8|M0) r47.0<1>:f r39.0<1;1,0>:f 1.0:f {$3.dst}
        add (8|M0) r48.0<1>:f r40.0<1;1,0>:f 1.0:f {$4.dst}
        add (8|M0) r49.0<1>:f r41.0<1;1,0>:f 1.0:f {$5.dst}
        add (8|M0) r50.0<1>:f r42.0<1;1,0>:f 1.0:f {$6.dst}
        add (8|M0) r51.0<1>:f r43.0<1;1,0>:f 1.0:f {$7.dst}
        sync.nop null {F@1}
        math.inv (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.inv (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.inv (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.inv (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.inv (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.inv (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.inv (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.inv (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        mul (8|M0) r44.0<1>:f r128.0<1;1,0>:f r36.0<1;1,0>:f {$0.dst}
        mul (8|M0) r45.0<1>:f r129.0<1;1,0>:f r37.0<1;1,0>:f {$1.dst}
        mul (8|M0) r46.0<1>:f r130.0<1;1,0>:f r38.0<1;1,0>:f {$2.dst}
        mul (8|M0) r47.0<1>:f r131.0<1;1,0>:f r39.0<1;1,0>:f {$3.dst}
        mul (8|M0) r48.0<1>:f r132.0<1;1,0>:f r40.0<1;1,0>:f {$4.dst}
        mul (8|M0) r49.0<1>:f r133.0<1;1,0>:f r41.0<1;1,0>:f {$5.dst}
        mul (8|M0) r50.0<1>:f r134.0<1;1,0>:f r42.0<1;1,0>:f {$6.dst}
        mul (8|M0) r51.0<1>:f r135.0<1;1,0>:f r43.0<1;1,0>:f {$7.dst}
        mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r136.0<1;1,0>:f {F@1}
        mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r137.0<1;1,0>:f
        mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r138.0<1;1,0>:f
        mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r139.0<1;1,0>:f
        mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r140.0<1;1,0>:f
        mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r141.0<1;1,0>:f
        mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r142.0<1;1,0>:f
        mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r143.0<1;1,0>:f
        mov (8|M0) r36.0<1>:hf r44.0<1;1,0>:f {F@1}
        mov (8|M0) r37.0<1>:hf r45.0<1;1,0>:f
        mov (8|M0) r38.0<1>:hf r46.0<1;1,0>:f
        mov (8|M0) r39.0<1>:hf r47.0<1;1,0>:f
        mov (8|M0) r40.0<1>:hf r48.0<1;1,0>:f
        mov (8|M0) r41.0<1>:hf r49.0<1;1,0>:f
        mov (8|M0) r42.0<1>:hf r50.0<1;1,0>:f
        mov (8|M0) r43.0<1>:hf r51.0<1;1,0>:f
(W)     add (1|M0) r104.0<1>:ud r80.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r105.0<1>:ud r80.0<0;1,0>:ud 32:ud
(W)     add (1|M0) r106.0<1>:ud r80.0<0;1,0>:ud 64:ud
(W)     add (1|M0) r107.0<1>:ud r80.0<0;1,0>:ud 96:ud
(W)     add (1|M0) r108.0<1>:ud r80.0<0;1,0>:ud 128:ud
(W)     add (1|M0) r109.0<1>:ud r80.0<0;1,0>:ud 160:ud
(W)     add (1|M0) r110.0<1>:ud r80.0<0;1,0>:ud 192:ud
(W)     add (1|M0) r111.0<1>:ud r80.0<0;1,0>:ud 224:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r104 r36:1 a0.0 0x2200B504 {ExBSO,$0}
(W)     send.ugm (1|M0) null r105 r37:1 a0.0 0x2200B504 {ExBSO,$1}
(W)     send.ugm (1|M0) null r106 r38:1 a0.0 0x2200B504 {ExBSO,$2}
(W)     send.ugm (1|M0) null r107 r39:1 a0.0 0x2200B504 {ExBSO,$3}
(W)     send.ugm (1|M0) null r108 r40:1 a0.0 0x2200B504 {ExBSO,$4}
(W)     send.ugm (1|M0) null r109 r41:1 a0.0 0x2200B504 {ExBSO,$5}
(W)     send.ugm (1|M0) null r110 r42:1 a0.0 0x2200B504 {ExBSO,$6}
(W)     send.ugm (1|M0) null r111 r43:1 a0.0 0x2200B504 {ExBSO,$7}
(W)     sync.allrd null
LJointTile2:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   16:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0) r44.0<1>:f r144.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r45.0<1>:f r145.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r46.0<1>:f r146.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r47.0<1>:f r147.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r48.0<1>:f r148.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r49.0<1>:f r149.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r50.0<1>:f r150.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r51.0<1>:f r151.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {F@1}
        math.exp (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.exp (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.exp (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.exp (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.exp (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.exp (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.exp (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.exp (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        add (8|M0) r44.0<1>:f r36.0<1;1,0>:f 1.0:f {$0.dst}
        add (8|M0) r45.0<1>:f r37.0<1;1,0>:f 1.0:f {$1.dst}
        add (8|M0) r46.0<1>:f r38.0<1;1,0>:f 1.0:f {$2.dst}
        add (8|M0) r47.0<1>:f r39.0<1;1,0>:f 1.0:f {$3.dst}
        add (8|M0) r48.0<1>:f r40.0<1;1,0>:f 1.0:f {$4.dst}
        add (8|M0) r49.0<1>:f r41.0<1;1,0>:f 1.0:f {$5.dst}
        add (8|M0) r50.0<1>:f r42.0<1;1,0>:f 1.0:f {$6.dst}
        add (8|M0) r51.0<1>:f r43.0<1;1,0>:f 1.0:f {$7.dst}
        sync.nop null {F@1}
        math.inv (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.inv (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.inv (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.inv (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.inv (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.inv (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.inv (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.inv (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        mul (8|M0) r44.0<1>:f r144.0<1;1,0>:f r36.0<1;1,0>:f {$0.dst}
        mul (8|M0) r45.0<1>:f r145.0<1;1,0>:f r37.0<1;1,0>:f {$1.dst}
        mul (8|M0) r46.0<1>:f r146.0<1;1,0>:f r38.0<1;1,0>:f {$2.dst}
        mul (8|M0) r47.0<1>:f r147.0<1;1,0>:f r39.0<1;1,0>:f {$3.dst}
        mul (8|M0) r48.0<1>:f r148.0<1;1,0>:f r40.0<1;1,0>:f {$4.dst}
        mul (8|M0) r49.0<1>:f r149.0<1;1,0>:f r41.0<1;1,0>:f {$5.dst}
        mul (8|M0) r50.0<1>:f r150.0<1;1,0>:f r42.0<1;1,0>:f {$6.dst}
        mul (8|M0) r51.0<1>:f r151.0<1;1,0>:f r43.0<1;1,0>:f {$7.dst}
        mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r152.0<1;1,0>:f {F@1}
        mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r153.0<1;1,0>:f
        mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r154.0<1;1,0>:f
        mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r155.0<1;1,0>:f
        mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r156.0<1;1,0>:f
        mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r157.0<1;1,0>:f
        mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r158.0<1;1,0>:f
        mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r159.0<1;1,0>:f
        mov (8|M0) r36.0<1>:hf r44.0<1;1,0>:f {F@1}
        mov (8|M0) r37.0<1>:hf r45.0<1;1,0>:f
        mov (8|M0) r38.0<1>:hf r46.0<1;1,0>:f
        mov (8|M0) r39.0<1>:hf r47.0<1;1,0>:f
        mov (8|M0) r40.0<1>:hf r48.0<1;1,0>:f
        mov (8|M0) r41.0<1>:hf r49.0<1;1,0>:f
        mov (8|M0) r42.0<1>:hf r50.0<1;1,0>:f
        mov (8|M0) r43.0<1>:hf r51.0<1;1,0>:f
(W)     add (1|M0) r104.0<1>:ud r80.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r105.0<1>:ud r80.0<0;1,0>:ud 32:ud
(W)     add (1|M0) r106.0<1>:ud r80.0<0;1,0>:ud 64:ud
(W)     add (1|M0) r107.0<1>:ud r80.0<0;1,0>:ud 96:ud
(W)     add (1|M0) r108.0<1>:ud r80.0<0;1,0>:ud 128:ud
(W)     add (1|M0) r109.0<1>:ud r80.0<0;1,0>:ud 160:ud
(W)     add (1|M0) r110.0<1>:ud r80.0<0;1,0>:ud 192:ud
(W)     add (1|M0) r111.0<1>:ud r80.0<0;1,0>:ud 224:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r104 r36:1 a0.0 0x2200B504 {ExBSO,$0}
(W)     send.ugm (1|M0) null r105 r37:1 a0.0 0x2200B504 {ExBSO,$1}
(W)     send.ugm (1|M0) null r106 r38:1 a0.0 0x2200B504 {ExBSO,$2}
(W)     send.ugm (1|M0) null r107 r39:1 a0.0 0x2200B504 {ExBSO,$3}
(W)     send.ugm (1|M0) null r108 r40:1 a0.0 0x2200B504 {ExBSO,$4}
(W)     send.ugm (1|M0) null r109 r41:1 a0.0 0x2200B504 {ExBSO,$5}
(W)     send.ugm (1|M0) null r110 r42:1 a0.0 0x2200B504 {ExBSO,$6}
(W)     send.ugm (1|M0) null r111 r43:1 a0.0 0x2200B504 {ExBSO,$7}
(W)     sync.allrd null
LJointTile3:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   24:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0) r44.0<1>:f r160.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r45.0<1>:f r161.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r46.0<1>:f r162.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r47.0<1>:f r163.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r48.0<1>:f r164.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r49.0<1>:f r165.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r50.0<1>:f r166.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r51.0<1>:f r167.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {F@1}
        math.exp (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.exp (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.exp (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.exp (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.exp (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.exp (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.exp (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.exp (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        add (8|M0) r44.0<1>:f r36.0<1;1,0>:f 1.0:f {$0.dst}
        add (8|M0) r45.0<1>:f r37.0<1;1,0>:f 1.0:f {$1.dst}
        add (8|M0) r46.0<1>:f r38.0<1;1,0>:f 1.0:f {$2.dst}
        add (8|M0) r47.0<1>:f r39.0<1;1,0>:f 1.0:f {$3.dst}
        add (8|M0) r48.0<1>:f r40.0<1;1,0>:f 1.0:f {$4.dst}
        add (8|M0) r49.0<1>:f r41.0<1;1,0>:f 1.0:f {$5.dst}
        add (8|M0) r50.0<1>:f r42.0<1;1,0>:f 1.0:f {$6.dst}
        add (8|M0) r51.0<1>:f r43.0<1;1,0>:f 1.0:f {$7.dst}
        sync.nop null {F@1}
        math.inv (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.inv (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.inv (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.inv (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.inv (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.inv (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.inv (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.inv (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        mul (8|M0) r44.0<1>:f r160.0<1;1,0>:f r36.0<1;1,0>:f {$0.dst}
        mul (8|M0) r45.0<1>:f r161.0<1;1,0>:f r37.0<1;1,0>:f {$1.dst}
        mul (8|M0) r46.0<1>:f r162.0<1;1,0>:f r38.0<1;1,0>:f {$2.dst}
        mul (8|M0) r47.0<1>:f r163.0<1;1,0>:f r39.0<1;1,0>:f {$3.dst}
        mul (8|M0) r48.0<1>:f r164.0<1;1,0>:f r40.0<1;1,0>:f {$4.dst}
        mul (8|M0) r49.0<1>:f r165.0<1;1,0>:f r41.0<1;1,0>:f {$5.dst}
        mul (8|M0) r50.0<1>:f r166.0<1;1,0>:f r42.0<1;1,0>:f {$6.dst}
        mul (8|M0) r51.0<1>:f r167.0<1;1,0>:f r43.0<1;1,0>:f {$7.dst}
        mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r168.0<1;1,0>:f {F@1}
        mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r169.0<1;1,0>:f
        mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r170.0<1;1,0>:f
        mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r171.0<1;1,0>:f
        mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r172.0<1;1,0>:f
        mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r173.0<1;1,0>:f
        mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r174.0<1;1,0>:f
        mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r175.0<1;1,0>:f
        mov (8|M0) r36.0<1>:hf r44.0<1;1,0>:f {F@1}
        mov (8|M0) r37.0<1>:hf r45.0<1;1,0>:f
        mov (8|M0) r38.0<1>:hf r46.0<1;1,0>:f
        mov (8|M0) r39.0<1>:hf r47.0<1;1,0>:f
        mov (8|M0) r40.0<1>:hf r48.0<1;1,0>:f
        mov (8|M0) r41.0<1>:hf r49.0<1;1,0>:f
        mov (8|M0) r42.0<1>:hf r50.0<1;1,0>:f
        mov (8|M0) r43.0<1>:hf r51.0<1;1,0>:f
(W)     add (1|M0) r104.0<1>:ud r80.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r105.0<1>:ud r80.0<0;1,0>:ud 32:ud
(W)     add (1|M0) r106.0<1>:ud r80.0<0;1,0>:ud 64:ud
(W)     add (1|M0) r107.0<1>:ud r80.0<0;1,0>:ud 96:ud
(W)     add (1|M0) r108.0<1>:ud r80.0<0;1,0>:ud 128:ud
(W)     add (1|M0) r109.0<1>:ud r80.0<0;1,0>:ud 160:ud
(W)     add (1|M0) r110.0<1>:ud r80.0<0;1,0>:ud 192:ud
(W)     add (1|M0) r111.0<1>:ud r80.0<0;1,0>:ud 224:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r104 r36:1 a0.0 0x2200B504 {ExBSO,$0}
(W)     send.ugm (1|M0) null r105 r37:1 a0.0 0x2200B504 {ExBSO,$1}
(W)     send.ugm (1|M0) null r106 r38:1 a0.0 0x2200B504 {ExBSO,$2}
(W)     send.ugm (1|M0) null r107 r39:1 a0.0 0x2200B504 {ExBSO,$3}
(W)     send.ugm (1|M0) null r108 r40:1 a0.0 0x2200B504 {ExBSO,$4}
(W)     send.ugm (1|M0) null r109 r41:1 a0.0 0x2200B504 {ExBSO,$5}
(W)     send.ugm (1|M0) null r110 r42:1 a0.0 0x2200B504 {ExBSO,$6}
(W)     send.ugm (1|M0) null r111 r43:1 a0.0 0x2200B504 {ExBSO,$7}
(W)     sync.allrd null
LJointTile4:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   32:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0) r44.0<1>:f r176.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r45.0<1>:f r177.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r46.0<1>:f r178.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r47.0<1>:f r179.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r48.0<1>:f r180.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r49.0<1>:f r181.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r50.0<1>:f r182.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r51.0<1>:f r183.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {F@1}
        math.exp (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.exp (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.exp (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.exp (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.exp (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.exp (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.exp (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.exp (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        add (8|M0) r44.0<1>:f r36.0<1;1,0>:f 1.0:f {$0.dst}
        add (8|M0) r45.0<1>:f r37.0<1;1,0>:f 1.0:f {$1.dst}
        add (8|M0) r46.0<1>:f r38.0<1;1,0>:f 1.0:f {$2.dst}
        add (8|M0) r47.0<1>:f r39.0<1;1,0>:f 1.0:f {$3.dst}
        add (8|M0) r48.0<1>:f r40.0<1;1,0>:f 1.0:f {$4.dst}
        add (8|M0) r49.0<1>:f r41.0<1;1,0>:f 1.0:f {$5.dst}
        add (8|M0) r50.0<1>:f r42.0<1;1,0>:f 1.0:f {$6.dst}
        add (8|M0) r51.0<1>:f r43.0<1;1,0>:f 1.0:f {$7.dst}
        sync.nop null {F@1}
        math.inv (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.inv (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.inv (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.inv (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.inv (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.inv (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.inv (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.inv (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        mul (8|M0) r44.0<1>:f r176.0<1;1,0>:f r36.0<1;1,0>:f {$0.dst}
        mul (8|M0) r45.0<1>:f r177.0<1;1,0>:f r37.0<1;1,0>:f {$1.dst}
        mul (8|M0) r46.0<1>:f r178.0<1;1,0>:f r38.0<1;1,0>:f {$2.dst}
        mul (8|M0) r47.0<1>:f r179.0<1;1,0>:f r39.0<1;1,0>:f {$3.dst}
        mul (8|M0) r48.0<1>:f r180.0<1;1,0>:f r40.0<1;1,0>:f {$4.dst}
        mul (8|M0) r49.0<1>:f r181.0<1;1,0>:f r41.0<1;1,0>:f {$5.dst}
        mul (8|M0) r50.0<1>:f r182.0<1;1,0>:f r42.0<1;1,0>:f {$6.dst}
        mul (8|M0) r51.0<1>:f r183.0<1;1,0>:f r43.0<1;1,0>:f {$7.dst}
        mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r184.0<1;1,0>:f {F@1}
        mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r186.0<1;1,0>:f
        mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r187.0<1;1,0>:f
        mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r188.0<1;1,0>:f
        mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r189.0<1;1,0>:f
        mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r190.0<1;1,0>:f
        mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r191.0<1;1,0>:f
        mov (8|M0) r36.0<1>:hf r44.0<1;1,0>:f {F@1}
        mov (8|M0) r37.0<1>:hf r45.0<1;1,0>:f
        mov (8|M0) r38.0<1>:hf r46.0<1;1,0>:f
        mov (8|M0) r39.0<1>:hf r47.0<1;1,0>:f
        mov (8|M0) r40.0<1>:hf r48.0<1;1,0>:f
        mov (8|M0) r41.0<1>:hf r49.0<1;1,0>:f
        mov (8|M0) r42.0<1>:hf r50.0<1;1,0>:f
        mov (8|M0) r43.0<1>:hf r51.0<1;1,0>:f
(W)     add (1|M0) r104.0<1>:ud r80.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r105.0<1>:ud r80.0<0;1,0>:ud 32:ud
(W)     add (1|M0) r106.0<1>:ud r80.0<0;1,0>:ud 64:ud
(W)     add (1|M0) r107.0<1>:ud r80.0<0;1,0>:ud 96:ud
(W)     add (1|M0) r108.0<1>:ud r80.0<0;1,0>:ud 128:ud
(W)     add (1|M0) r109.0<1>:ud r80.0<0;1,0>:ud 160:ud
(W)     add (1|M0) r110.0<1>:ud r80.0<0;1,0>:ud 192:ud
(W)     add (1|M0) r111.0<1>:ud r80.0<0;1,0>:ud 224:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r104 r36:1 a0.0 0x2200B504 {ExBSO,$0}
(W)     send.ugm (1|M0) null r105 r37:1 a0.0 0x2200B504 {ExBSO,$1}
(W)     send.ugm (1|M0) null r106 r38:1 a0.0 0x2200B504 {ExBSO,$2}
(W)     send.ugm (1|M0) null r107 r39:1 a0.0 0x2200B504 {ExBSO,$3}
(W)     send.ugm (1|M0) null r108 r40:1 a0.0 0x2200B504 {ExBSO,$4}
(W)     send.ugm (1|M0) null r109 r41:1 a0.0 0x2200B504 {ExBSO,$5}
(W)     send.ugm (1|M0) null r110 r42:1 a0.0 0x2200B504 {ExBSO,$6}
(W)     send.ugm (1|M0) null r111 r43:1 a0.0 0x2200B504 {ExBSO,$7}
(W)     sync.allrd null
LJointTile5:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   40:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0) r44.0<1>:f r192.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r45.0<1>:f r193.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r46.0<1>:f r194.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r47.0<1>:f r195.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r48.0<1>:f r196.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r49.0<1>:f r197.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r50.0<1>:f r198.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r51.0<1>:f r199.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {F@1}
        math.exp (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.exp (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.exp (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.exp (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.exp (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.exp (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.exp (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.exp (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        add (8|M0) r44.0<1>:f r36.0<1;1,0>:f 1.0:f {$0.dst}
        add (8|M0) r45.0<1>:f r37.0<1;1,0>:f 1.0:f {$1.dst}
        add (8|M0) r46.0<1>:f r38.0<1;1,0>:f 1.0:f {$2.dst}
        add (8|M0) r47.0<1>:f r39.0<1;1,0>:f 1.0:f {$3.dst}
        add (8|M0) r48.0<1>:f r40.0<1;1,0>:f 1.0:f {$4.dst}
        add (8|M0) r49.0<1>:f r41.0<1;1,0>:f 1.0:f {$5.dst}
        add (8|M0) r50.0<1>:f r42.0<1;1,0>:f 1.0:f {$6.dst}
        add (8|M0) r51.0<1>:f r43.0<1;1,0>:f 1.0:f {$7.dst}
        sync.nop null {F@1}
        math.inv (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.inv (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.inv (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.inv (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.inv (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.inv (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.inv (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.inv (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        mul (8|M0) r44.0<1>:f r192.0<1;1,0>:f r36.0<1;1,0>:f {$0.dst}
        mul (8|M0) r45.0<1>:f r193.0<1;1,0>:f r37.0<1;1,0>:f {$1.dst}
        mul (8|M0) r46.0<1>:f r194.0<1;1,0>:f r38.0<1;1,0>:f {$2.dst}
        mul (8|M0) r47.0<1>:f r195.0<1;1,0>:f r39.0<1;1,0>:f {$3.dst}
        mul (8|M0) r48.0<1>:f r196.0<1;1,0>:f r40.0<1;1,0>:f {$4.dst}
        mul (8|M0) r49.0<1>:f r197.0<1;1,0>:f r41.0<1;1,0>:f {$5.dst}
        mul (8|M0) r50.0<1>:f r198.0<1;1,0>:f r42.0<1;1,0>:f {$6.dst}
        mul (8|M0) r51.0<1>:f r199.0<1;1,0>:f r43.0<1;1,0>:f {$7.dst}
        mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r200.0<1;1,0>:f {F@1}
        mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r201.0<1;1,0>:f
        mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r202.0<1;1,0>:f
        mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r203.0<1;1,0>:f
        mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r204.0<1;1,0>:f
        mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r205.0<1;1,0>:f
        mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r206.0<1;1,0>:f
        mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r207.0<1;1,0>:f
        mov (8|M0) r36.0<1>:hf r44.0<1;1,0>:f {F@1}
        mov (8|M0) r37.0<1>:hf r45.0<1;1,0>:f
        mov (8|M0) r38.0<1>:hf r46.0<1;1,0>:f
        mov (8|M0) r39.0<1>:hf r47.0<1;1,0>:f
        mov (8|M0) r40.0<1>:hf r48.0<1;1,0>:f
        mov (8|M0) r41.0<1>:hf r49.0<1;1,0>:f
        mov (8|M0) r42.0<1>:hf r50.0<1;1,0>:f
        mov (8|M0) r43.0<1>:hf r51.0<1;1,0>:f
(W)     add (1|M0) r104.0<1>:ud r80.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r105.0<1>:ud r80.0<0;1,0>:ud 32:ud
(W)     add (1|M0) r106.0<1>:ud r80.0<0;1,0>:ud 64:ud
(W)     add (1|M0) r107.0<1>:ud r80.0<0;1,0>:ud 96:ud
(W)     add (1|M0) r108.0<1>:ud r80.0<0;1,0>:ud 128:ud
(W)     add (1|M0) r109.0<1>:ud r80.0<0;1,0>:ud 160:ud
(W)     add (1|M0) r110.0<1>:ud r80.0<0;1,0>:ud 192:ud
(W)     add (1|M0) r111.0<1>:ud r80.0<0;1,0>:ud 224:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r104 r36:1 a0.0 0x2200B504 {ExBSO,$0}
(W)     send.ugm (1|M0) null r105 r37:1 a0.0 0x2200B504 {ExBSO,$1}
(W)     send.ugm (1|M0) null r106 r38:1 a0.0 0x2200B504 {ExBSO,$2}
(W)     send.ugm (1|M0) null r107 r39:1 a0.0 0x2200B504 {ExBSO,$3}
(W)     send.ugm (1|M0) null r108 r40:1 a0.0 0x2200B504 {ExBSO,$4}
(W)     send.ugm (1|M0) null r109 r41:1 a0.0 0x2200B504 {ExBSO,$5}
(W)     send.ugm (1|M0) null r110 r42:1 a0.0 0x2200B504 {ExBSO,$6}
(W)     send.ugm (1|M0) null r111 r43:1 a0.0 0x2200B504 {ExBSO,$7}
(W)     sync.allrd null
LJointTile6:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   48:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0) r44.0<1>:f r208.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r45.0<1>:f r209.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r46.0<1>:f r210.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r47.0<1>:f r211.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r48.0<1>:f r212.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r49.0<1>:f r213.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r50.0<1>:f r214.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r51.0<1>:f r215.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {F@1}
        math.exp (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.exp (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.exp (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.exp (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.exp (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.exp (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.exp (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.exp (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        add (8|M0) r44.0<1>:f r36.0<1;1,0>:f 1.0:f {$0.dst}
        add (8|M0) r45.0<1>:f r37.0<1;1,0>:f 1.0:f {$1.dst}
        add (8|M0) r46.0<1>:f r38.0<1;1,0>:f 1.0:f {$2.dst}
        add (8|M0) r47.0<1>:f r39.0<1;1,0>:f 1.0:f {$3.dst}
        add (8|M0) r48.0<1>:f r40.0<1;1,0>:f 1.0:f {$4.dst}
        add (8|M0) r49.0<1>:f r41.0<1;1,0>:f 1.0:f {$5.dst}
        add (8|M0) r50.0<1>:f r42.0<1;1,0>:f 1.0:f {$6.dst}
        add (8|M0) r51.0<1>:f r43.0<1;1,0>:f 1.0:f {$7.dst}
        sync.nop null {F@1}
        math.inv (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.inv (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.inv (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.inv (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.inv (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.inv (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.inv (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.inv (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        mul (8|M0) r44.0<1>:f r208.0<1;1,0>:f r36.0<1;1,0>:f {$0.dst}
        mul (8|M0) r45.0<1>:f r209.0<1;1,0>:f r37.0<1;1,0>:f {$1.dst}
        mul (8|M0) r46.0<1>:f r210.0<1;1,0>:f r38.0<1;1,0>:f {$2.dst}
        mul (8|M0) r47.0<1>:f r211.0<1;1,0>:f r39.0<1;1,0>:f {$3.dst}
        mul (8|M0) r48.0<1>:f r212.0<1;1,0>:f r40.0<1;1,0>:f {$4.dst}
        mul (8|M0) r49.0<1>:f r213.0<1;1,0>:f r41.0<1;1,0>:f {$5.dst}
        mul (8|M0) r50.0<1>:f r214.0<1;1,0>:f r42.0<1;1,0>:f {$6.dst}
        mul (8|M0) r51.0<1>:f r215.0<1;1,0>:f r43.0<1;1,0>:f {$7.dst}
        mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r216.0<1;1,0>:f {F@1}
        mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r217.0<1;1,0>:f
        mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r218.0<1;1,0>:f
        mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r219.0<1;1,0>:f
        mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r220.0<1;1,0>:f
        mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r221.0<1;1,0>:f
        mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r222.0<1;1,0>:f
        mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r223.0<1;1,0>:f
        mov (8|M0) r36.0<1>:hf r44.0<1;1,0>:f {F@1}
        mov (8|M0) r37.0<1>:hf r45.0<1;1,0>:f
        mov (8|M0) r38.0<1>:hf r46.0<1;1,0>:f
        mov (8|M0) r39.0<1>:hf r47.0<1;1,0>:f
        mov (8|M0) r40.0<1>:hf r48.0<1;1,0>:f
        mov (8|M0) r41.0<1>:hf r49.0<1;1,0>:f
        mov (8|M0) r42.0<1>:hf r50.0<1;1,0>:f
        mov (8|M0) r43.0<1>:hf r51.0<1;1,0>:f
(W)     add (1|M0) r104.0<1>:ud r80.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r105.0<1>:ud r80.0<0;1,0>:ud 32:ud
(W)     add (1|M0) r106.0<1>:ud r80.0<0;1,0>:ud 64:ud
(W)     add (1|M0) r107.0<1>:ud r80.0<0;1,0>:ud 96:ud
(W)     add (1|M0) r108.0<1>:ud r80.0<0;1,0>:ud 128:ud
(W)     add (1|M0) r109.0<1>:ud r80.0<0;1,0>:ud 160:ud
(W)     add (1|M0) r110.0<1>:ud r80.0<0;1,0>:ud 192:ud
(W)     add (1|M0) r111.0<1>:ud r80.0<0;1,0>:ud 224:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r104 r36:1 a0.0 0x2200B504 {ExBSO,$0}
(W)     send.ugm (1|M0) null r105 r37:1 a0.0 0x2200B504 {ExBSO,$1}
(W)     send.ugm (1|M0) null r106 r38:1 a0.0 0x2200B504 {ExBSO,$2}
(W)     send.ugm (1|M0) null r107 r39:1 a0.0 0x2200B504 {ExBSO,$3}
(W)     send.ugm (1|M0) null r108 r40:1 a0.0 0x2200B504 {ExBSO,$4}
(W)     send.ugm (1|M0) null r109 r41:1 a0.0 0x2200B504 {ExBSO,$5}
(W)     send.ugm (1|M0) null r110 r42:1 a0.0 0x2200B504 {ExBSO,$6}
(W)     send.ugm (1|M0) null r111 r43:1 a0.0 0x2200B504 {ExBSO,$7}
(W)     sync.allrd null
LJointTile7:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   56:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0) r44.0<1>:f r224.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r45.0<1>:f r225.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r46.0<1>:f r226.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r47.0<1>:f r227.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r48.0<1>:f r228.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r49.0<1>:f r229.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r50.0<1>:f r230.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r51.0<1>:f r231.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {F@1}
        math.exp (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.exp (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.exp (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.exp (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.exp (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.exp (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.exp (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.exp (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        add (8|M0) r44.0<1>:f r36.0<1;1,0>:f 1.0:f {$0.dst}
        add (8|M0) r45.0<1>:f r37.0<1;1,0>:f 1.0:f {$1.dst}
        add (8|M0) r46.0<1>:f r38.0<1;1,0>:f 1.0:f {$2.dst}
        add (8|M0) r47.0<1>:f r39.0<1;1,0>:f 1.0:f {$3.dst}
        add (8|M0) r48.0<1>:f r40.0<1;1,0>:f 1.0:f {$4.dst}
        add (8|M0) r49.0<1>:f r41.0<1;1,0>:f 1.0:f {$5.dst}
        add (8|M0) r50.0<1>:f r42.0<1;1,0>:f 1.0:f {$6.dst}
        add (8|M0) r51.0<1>:f r43.0<1;1,0>:f 1.0:f {$7.dst}
        sync.nop null {F@1}
        math.inv (8|M0) r36.0<1>:f r44.0<1;1,0>:f {$0}
        math.inv (8|M0) r37.0<1>:f r45.0<1;1,0>:f {$1}
        math.inv (8|M0) r38.0<1>:f r46.0<1;1,0>:f {$2}
        math.inv (8|M0) r39.0<1>:f r47.0<1;1,0>:f {$3}
        math.inv (8|M0) r40.0<1>:f r48.0<1;1,0>:f {$4}
        math.inv (8|M0) r41.0<1>:f r49.0<1;1,0>:f {$5}
        math.inv (8|M0) r42.0<1>:f r50.0<1;1,0>:f {$6}
        math.inv (8|M0) r43.0<1>:f r51.0<1;1,0>:f {$7}
        mul (8|M0) r44.0<1>:f r224.0<1;1,0>:f r36.0<1;1,0>:f {$0.dst}
        mul (8|M0) r45.0<1>:f r225.0<1;1,0>:f r37.0<1;1,0>:f {$1.dst}
        mul (8|M0) r46.0<1>:f r226.0<1;1,0>:f r38.0<1;1,0>:f {$2.dst}
        mul (8|M0) r47.0<1>:f r227.0<1;1,0>:f r39.0<1;1,0>:f {$3.dst}
        mul (8|M0) r48.0<1>:f r228.0<1;1,0>:f r40.0<1;1,0>:f {$4.dst}
        mul (8|M0) r49.0<1>:f r229.0<1;1,0>:f r41.0<1;1,0>:f {$5.dst}
        mul (8|M0) r50.0<1>:f r230.0<1;1,0>:f r42.0<1;1,0>:f {$6.dst}
        mul (8|M0) r51.0<1>:f r231.0<1;1,0>:f r43.0<1;1,0>:f {$7.dst}
        mul (8|M0) r44.0<1>:f r44.0<1;1,0>:f r232.0<1;1,0>:f {F@1}
        mul (8|M0) r45.0<1>:f r45.0<1;1,0>:f r233.0<1;1,0>:f
        mul (8|M0) r46.0<1>:f r46.0<1;1,0>:f r234.0<1;1,0>:f
        mul (8|M0) r47.0<1>:f r47.0<1;1,0>:f r235.0<1;1,0>:f
        mul (8|M0) r48.0<1>:f r48.0<1;1,0>:f r236.0<1;1,0>:f
        mul (8|M0) r49.0<1>:f r49.0<1;1,0>:f r237.0<1;1,0>:f
        mul (8|M0) r50.0<1>:f r50.0<1;1,0>:f r238.0<1;1,0>:f
        mul (8|M0) r51.0<1>:f r51.0<1;1,0>:f r239.0<1;1,0>:f
        mov (8|M0) r36.0<1>:hf r44.0<1;1,0>:f {F@1}
        mov (8|M0) r37.0<1>:hf r45.0<1;1,0>:f
        mov (8|M0) r38.0<1>:hf r46.0<1;1,0>:f
        mov (8|M0) r39.0<1>:hf r47.0<1;1,0>:f
        mov (8|M0) r40.0<1>:hf r48.0<1;1,0>:f
        mov (8|M0) r41.0<1>:hf r49.0<1;1,0>:f
        mov (8|M0) r42.0<1>:hf r50.0<1;1,0>:f
        mov (8|M0) r43.0<1>:hf r51.0<1;1,0>:f
(W)     add (1|M0) r104.0<1>:ud r80.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r105.0<1>:ud r80.0<0;1,0>:ud 32:ud
(W)     add (1|M0) r106.0<1>:ud r80.0<0;1,0>:ud 64:ud
(W)     add (1|M0) r107.0<1>:ud r80.0<0;1,0>:ud 96:ud
(W)     add (1|M0) r108.0<1>:ud r80.0<0;1,0>:ud 128:ud
(W)     add (1|M0) r109.0<1>:ud r80.0<0;1,0>:ud 160:ud
(W)     add (1|M0) r110.0<1>:ud r80.0<0;1,0>:ud 192:ud
(W)     add (1|M0) r111.0<1>:ud r80.0<0;1,0>:ud 224:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r104 r36:1 a0.0 0x2200B504 {ExBSO,$0}
(W)     send.ugm (1|M0) null r105 r37:1 a0.0 0x2200B504 {ExBSO,$1}
(W)     send.ugm (1|M0) null r106 r38:1 a0.0 0x2200B504 {ExBSO,$2}
(W)     send.ugm (1|M0) null r107 r39:1 a0.0 0x2200B504 {ExBSO,$3}
(W)     send.ugm (1|M0) null r108 r40:1 a0.0 0x2200B504 {ExBSO,$4}
(W)     send.ugm (1|M0) null r109 r41:1 a0.0 0x2200B504 {ExBSO,$5}
(W)     send.ugm (1|M0) null r110 r42:1 a0.0 0x2200B504 {ExBSO,$6}
(W)     send.ugm (1|M0) null r111 r43:1 a0.0 0x2200B504 {ExBSO,$7}
(W)     sync.allrd null
L17032:
        join (8|M0)                          L17048
L17048:
(W)     mov (8|M0)               r240.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r240    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17072:
(W)     mov (8|M0)              null<1>:ud    0xBA77EF6A:ud
(W)     mov (8|M0)              null<1>:ud    0x636F38F6:ud
(W)     mov (8|M0)              null<1>:ud    0x0:ud
(W)     mov (8|M0)              null<1>:ud    0x1:ud
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
