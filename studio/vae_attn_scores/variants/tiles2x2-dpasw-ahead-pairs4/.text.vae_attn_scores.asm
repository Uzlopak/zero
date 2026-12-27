L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r4.0<1>:ud    r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// For few tiles: 64 threads a group, four pairs (dpasw). Thread t of a pair takes 2 query tiles (shared by the pair) and
// 2 key tiles of its own, so the group computes query tiles 8u..8u+7 and key tiles 4y..4y+3. The grid is (block,
// ceil(tiles / 4), passes) with u = x + z * block: a block of query tiles meets all key tiles before the next block
// starts. r5.0 = t; r5.2 = 4u + p is the pair's group of two query tiles.
(W)     and (1|M0)               r5.0<1>:d     r4.8<0;1,0>:ub    1:uw                {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     add (1|M0)               r5.1<1>:d     r1.6<0;1,0>:d     -1:w                {A@1}
(W)     mul (1|M0)               r5.2<1>:d     r4.7<0;1,0>:d     r2.14<0;1,0>:uw
(W)     add (1|M0)               r5.2<1>:d     r4.1<0;1,0>:d     r5.2<0;1,0>:d       {I@1}
(W)     shr (1|M0)               r5.7<1>:d     r4.8<0;1,0>:ub    1:uw
(W)     shl (1|M0)               r5.2<1>:d     r5.2<0;1,0>:d     2:w                 {I@2}
(W)     add (1|M0)               r5.2<1>:d     r5.2<0;1,0>:d     r5.7<0;1,0>:d       {I@1}
(W)     add (1|M0)               r5.3<1>:d     r1.6<0;1,0>:d     1:w
(W)     shr (1|M0)               r5.3<1>:d     r5.3<0;1,0>:d     1:w                 {I@1}
(W)     add (1|M0)               r5.6<1>:d     r1.6<0;1,0>:d     3:w
(W)     shr (1|M0)               r5.6<1>:d     r5.6<0;1,0>:d     2:w                 {I@1}
// Groups past the last query or key tile end at once (the same for both threads of a pair).
(W)     cmp (8|M0)    (ge)f0.0   null<1>:d     r5.2<0;1,0>:d     r5.3<0;1,0>:d       {A@1}
(W&f0.0) jmpi                                LEnd
(W)     cmp (8|M0)    (ge)f0.0   null<1>:d     r4.6<0;1,0>:d     r5.6<0;1,0>:d       {A@1}
(W&f0.0) jmpi                                LEnd
// Query tiles r8.i = min(2 r5.2 + i, tiles - 1). Key tiles: the first is min(4y + 2t, max(tiles - 2, 0)) (r5.4), so that
// the two are adjacent and in range for tiles >= 2 (tiles taken twice store the same values twice); r10.j =
// min(r5.4 + j, tiles - 1).
(W)     shl (1|M0)               r9.0<1>:d     r5.2<0;1,0>:d     1:w                 {A@1}
(W)     add (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     1:w                 {I@1}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:d     r9.0<0;1,0>:d     r5.1<0;1,0>:d       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r8.1<1>:d     r9.1<0;1,0>:d     r5.1<0;1,0>:d
(W)     shl (1|M0)               r9.4<1>:d     r4.6<0;1,0>:d     2:w                 {A@1}
(W)     shl (1|M0)               r9.5<1>:d     r5.0<0;1,0>:d     1:w
(W)     add (1|M0)               r9.4<1>:d     r9.4<0;1,0>:d     r9.5<0;1,0>:d       {I@1}
(W)     add (1|M0)               r9.6<1>:d     r1.6<0;1,0>:d     -2:w
(W)     sel (1|M0)    (ge)f0.0   r9.6<1>:d     r9.6<0;1,0>:d     0:w                 {I@1}
(W)     sel (1|M0)    (lt)f0.0   r5.4<1>:d     r9.4<0;1,0>:d     r9.6<0;1,0>:d       {I@1}
(W)     mov (1|M0)               r10.0<1>:d    r5.4<0;1,0>:d                         {I@1}
(W)     add (1|M0)               r10.1<1>:d    r5.4<0;1,0>:d     1:w
(W)     sel (1|M0)    (lt)f0.0   r10.0<1>:d    r10.0<0;1,0>:d    r5.1<0;1,0>:d       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r10.1<1>:d    r10.1<0;1,0>:d    r5.1<0;1,0>:d
// r6.0 = bytes of a tile in q and k (groups * 256), r6.1 = bytes of a score row (tiles * 32), r6.2 = eight of them,
// r6.3 = the thread's offset in q: rows 4-7 of a tile-group start 128 bytes in.
(W)     shl (1|M0)               r6.0<1>:d     r1.7<0;1,0>:d     8:w                 {A@1}
(W)     shl (1|M0)               r6.1<1>:d     r1.6<0;1,0>:d     5:w
(W)     shl (1|M0)               r6.2<1>:d     r1.6<0;1,0>:d     8:w
(W)     shl (1|M0)               r6.3<1>:d     r5.0<0;1,0>:d     7:w
(W)     add (1|M0)               r6.3<1>:d     r6.3<0;1,0>:d     r2.1<0;1,0>:d       {I@1}
// Addresses: q tile i in r16 + i, k tile j in r20 + j; both move on 256 bytes a channel group.
(W)     mul (1|M0)               r16.0<1>:d    r6.0<0;1,0>:d     r8.0<0;1,0>:uw      {A@1}
(W)     mul (1|M0)               r17.0<1>:d    r6.0<0;1,0>:d     r8.2<0;1,0>:uw
(W)     mul (1|M0)               r20.0<1>:d    r6.0<0;1,0>:d     r10.0<0;1,0>:uw
(W)     mul (1|M0)               r21.0<1>:d    r6.0<0;1,0>:d     r10.2<0;1,0>:uw
(W)     add (1|M0)               r16.0<1>:d    r16.0<0;1,0>:d    r6.3<0;1,0>:d       {A@1}
(W)     add (1|M0)               r17.0<1>:d    r17.0<0;1,0>:d    r6.3<0;1,0>:d
(W)     add (1|M0)               r20.0<1>:d    r20.0<0;1,0>:d    r2.2<0;1,0>:d
(W)     add (1|M0)               r21.0<1>:d    r21.0<0;1,0>:d    r2.2<0;1,0>:d
// Sums of query tile i and key tile j: r(64 + 32 i + 8 j) .. + 7, register = query, lane = key.
(W)     mov (16|M0)              r64.0<1>:f    0.0:f
(W)     mov (16|M0)              r66.0<1>:f    0.0:f
(W)     mov (16|M0)              r68.0<1>:f    0.0:f
(W)     mov (16|M0)              r70.0<1>:f    0.0:f
(W)     mov (16|M0)              r72.0<1>:f    0.0:f
(W)     mov (16|M0)              r74.0<1>:f    0.0:f
(W)     mov (16|M0)              r76.0<1>:f    0.0:f
(W)     mov (16|M0)              r78.0<1>:f    0.0:f
(W)     mov (16|M0)              r96.0<1>:f    0.0:f
(W)     mov (16|M0)              r98.0<1>:f    0.0:f
(W)     mov (16|M0)              r100.0<1>:f   0.0:f
(W)     mov (16|M0)              r102.0<1>:f   0.0:f
(W)     mov (16|M0)              r104.0<1>:f   0.0:f
(W)     mov (16|M0)              r106.0<1>:f   0.0:f
(W)     mov (16|M0)              r108.0<1>:f   0.0:f
(W)     mov (16|M0)              r110.0<1>:f   0.0:f
(W)     mov (1|M0)               r5.5<1>:d     0:w
        sync.nop                             null                             {Compacted,A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r1.7<0;1,0>:d     0:w                 {A@1}
(W&f0.0) jmpi                                LStore
// Two register sets, loaded a channel group ahead: set A (q r32-39, k r192-207, addresses r16-21) holds even groups,
// set B (q r48-55, k r224-239, addresses r24-29) odd ones. B starts at group 1, or at 0 where there is only one. A set
// moves on two groups only if that group exists, so a load past the last group repeats one in range and is not used.
// Tokens: loads A $0-$3, loads B $8-$11; the two dpasw macros of a step take the first two tokens of the set they read,
// whose loads are done, and the next loads of that set wait on them before they write its registers again.
(W)     add (1|M0)               r7.0<1>:d     r1.7<0;1,0>:d     -1:w
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:d     r7.0<0;1,0>:d     1:w                 {I@1}
(W)     shl (1|M0)               r7.0<1>:d     r7.0<0;1,0>:d     8:w                 {I@1}
(W)     add (1|M0)               r24.0<1>:d    r16.0<0;1,0>:d    r7.0<0;1,0>:d       {I@1}
(W)     add (1|M0)               r25.0<1>:d    r17.0<0;1,0>:d    r7.0<0;1,0>:d
(W)     add (1|M0)               r28.0<1>:d    r20.0<0;1,0>:d    r7.0<0;1,0>:d
(W)     add (1|M0)               r29.0<1>:d    r21.0<0;1,0>:d    r7.0<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          r32      r16     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r17     null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          r192     r20     null:0  a0.0        0x2280F500           {ExBSO,A@1,$2} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r200     r21     null:0  a0.0        0x2280F500           {ExBSO,$3} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
// A round: set A holds group r5.5. Ask for the next group into B, add A's.
LLoop:
        sync.allwr                           ($8,$9)
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          r48      r24     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r52      r25     null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          r224     r28     null:0  a0.0        0x2280F500           {ExBSO,A@1,$10} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r232     r29     null:0  a0.0        0x2280F500           {ExBSO,$11} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     add (1|M0)               r7.1<1>:d     r5.5<0;1,0>:d     2:w
(W)     cmp (8|M0)    (lt)f0.1   null<1>:d     r7.1<0;1,0>:d     r1.7<0;1,0>:d       {I@1}
        sync.allwr                           ($0,$1,$2,$3)
        dpasw.8x8 (8|M0)         r64:f         r64:f             r192:hf           r32.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r96:f         r96:f             r192:hf           r36.0:hf         {$0}
        dpasw.8x8 (8|M0)         r72:f         r72:f             r200:hf           r32.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r104:f        r104:f            r200:hf           r36.0:hf         {$1}
(W&f0.1) add (1|M0)              r16.0<1>:d    r16.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r17.0<1>:d    r17.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r20.0<1>:d    r20.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r21.0<1>:d    r21.0<0;1,0>:d    512:w
(W)     add (1|M0)               r5.5<1>:d     r5.5<0;1,0>:d     1:w
(W)     cmp (8|M0)    (ge)f0.0   null<1>:d     r5.5<0;1,0>:d     r1.7<0;1,0>:d       {I@1}
(W&f0.0) jmpi                                LStore
// Set B holds group r5.5. Ask for the next group into A, add B's.
        sync.allwr                           ($0,$1)
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          r32      r16     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r17     null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          r192     r20     null:0  a0.0        0x2280F500           {ExBSO,A@1,$2} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r200     r21     null:0  a0.0        0x2280F500           {ExBSO,$3} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     add (1|M0)               r7.1<1>:d     r5.5<0;1,0>:d     2:w
(W)     cmp (8|M0)    (lt)f0.1   null<1>:d     r7.1<0;1,0>:d     r1.7<0;1,0>:d       {I@1}
        sync.allwr                           ($8,$9,$10,$11)
        dpasw.8x8 (8|M0)         r64:f         r64:f             r224:hf           r48.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r96:f         r96:f             r224:hf           r52.0:hf         {$8}
        dpasw.8x8 (8|M0)         r72:f         r72:f             r232:hf           r48.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r104:f        r104:f            r232:hf           r52.0:hf         {$9}
(W&f0.1) add (1|M0)              r24.0<1>:d    r24.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r25.0<1>:d    r25.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r28.0<1>:d    r28.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r29.0<1>:d    r29.0<0;1,0>:d    512:w
(W)     add (1|M0)               r5.5<1>:d     r5.5<0;1,0>:d     1:w
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r5.5<0;1,0>:d     r1.7<0;1,0>:d       {I@1}
(W&f0.0) jmpi                                LLoop
// scores[query][key]: query = 8 * tile + row, key = 8 * tile + lane. A query row of the two key tiles is 64 bytes:
// payload register j holds scale * the sum of key tile j.
LStore:
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
(W)     cmp (8|M0)    (lt)f0.1   null<1>:d     r1.6<0;1,0>:d     2:w                 {A@1}
(W&f0.1) jmpi                                LSmall
(W)     shl (1|M0)               r11.0<1>:d    r5.4<0;1,0>:d     5:w                 {A@1}
(W)     add (1|M0)               r11.0<1>:d    r11.0<0;1,0>:d    r2.3<0;1,0>:d       {I@1}
(W)     mul (1|M0)               r11.1<1>:d    r6.2<0;1,0>:d     r8.0<0;1,0>:uw
(W)     add (1|M0)               r24.0<1>:d    r11.0<0;1,0>:d    r11.1<0;1,0>:d      {I@1}
(W)     add (1|M0)               r25.0<1>:d    r24.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r26.0<1>:d    r25.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r27.0<1>:d    r26.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r28.0<1>:d    r27.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r29.0<1>:d    r28.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r30.0<1>:d    r29.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r31.0<1>:d    r30.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
        mul (8|M0)               r32.0<1>:f    r64.0<1;1,0>:f    r2.0<0;1,0>:f       {A@1}
        mul (8|M0)               r33.0<1>:f    r72.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r34.0<1>:f    r65.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r35.0<1>:f    r73.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r36.0<1>:f    r66.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r37.0<1>:f    r74.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r38.0<1>:f    r67.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r39.0<1>:f    r75.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r40.0<1>:f    r68.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r41.0<1>:f    r76.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r42.0<1>:f    r69.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r43.0<1>:f    r77.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r44.0<1>:f    r70.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r45.0<1>:f    r78.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r46.0<1>:f    r71.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r47.0<1>:f    r79.0<1;1,0>:f    r2.0<0;1,0>:f
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          null     r24     r32:2   a0.0        0x2200C704           {ExBSO,A@1,$0} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r25     r34:2   a0.0        0x2200C704           {ExBSO,$1} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r26     r36:2   a0.0        0x2200C704           {ExBSO,$2} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r27     r38:2   a0.0        0x2200C704           {ExBSO,$3} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r28     r40:2   a0.0        0x2200C704           {ExBSO,$4} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r29     r42:2   a0.0        0x2200C704           {ExBSO,$5} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r30     r44:2   a0.0        0x2200C704           {ExBSO,$6} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r31     r46:2   a0.0        0x2200C704           {ExBSO,$7} // store.ugm.d64x8t.a32.bss[a0.0]
// Query tile 1.
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7)
(W)     mul (1|M0)               r11.1<1>:d    r6.2<0;1,0>:d     r8.2<0;1,0>:uw
(W)     add (1|M0)               r24.0<1>:d    r11.0<0;1,0>:d    r11.1<0;1,0>:d      {I@1}
(W)     add (1|M0)               r25.0<1>:d    r24.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r26.0<1>:d    r25.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r27.0<1>:d    r26.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r28.0<1>:d    r27.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r29.0<1>:d    r28.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r30.0<1>:d    r29.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r31.0<1>:d    r30.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
        mul (8|M0)               r192.0<1>:f   r96.0<1;1,0>:f    r2.0<0;1,0>:f       {A@1}
        mul (8|M0)               r193.0<1>:f   r104.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r194.0<1>:f   r97.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r195.0<1>:f   r105.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r196.0<1>:f   r98.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r197.0<1>:f   r106.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r198.0<1>:f   r99.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r199.0<1>:f   r107.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r200.0<1>:f   r100.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r201.0<1>:f   r108.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r202.0<1>:f   r101.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r203.0<1>:f   r109.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r204.0<1>:f   r102.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r205.0<1>:f   r110.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r206.0<1>:f   r103.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r207.0<1>:f   r111.0<1;1,0>:f   r2.0<0;1,0>:f
(W)     send.ugm (1|M0)          null     r24     r192:2  a0.0        0x2200C704           {ExBSO,A@1,$8} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r25     r194:2  a0.0        0x2200C704           {ExBSO,$9} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r26     r196:2  a0.0        0x2200C704           {ExBSO,$10} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r27     r198:2  a0.0        0x2200C704           {ExBSO,$11} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r28     r200:2  a0.0        0x2200C704           {ExBSO,$12} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r29     r202:2  a0.0        0x2200C704           {ExBSO,$13} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r30     r204:2  a0.0        0x2200C704           {ExBSO,$14} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r31     r206:2  a0.0        0x2200C704           {ExBSO,$15} // store.ugm.d64x8t.a32.bss[a0.0]
(W)     jmpi                                 LEnd
// One tile (8 keys): a 64-byte row store would pass the end of a row. Both query tiles are tile 0 then, and only key tile
// 0 is stored, 32 bytes a row.
LSmall:
(W)     mul (1|M0)               r11.1<1>:d    r6.2<0;1,0>:d     r8.0<0;1,0>:uw      {A@1}
(W)     add (1|M0)               r224.0<1>:d   r2.3<0;1,0>:d     r11.1<0;1,0>:d      {I@1}
(W)     add (1|M0)               r225.0<1>:d   r224.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r226.0<1>:d   r225.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r227.0<1>:d   r226.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r228.0<1>:d   r227.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r229.0<1>:d   r228.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r230.0<1>:d   r229.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r231.0<1>:d   r230.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     mul (1|M0)               r11.1<1>:d    r6.2<0;1,0>:d     r8.2<0;1,0>:uw
(W)     add (1|M0)               r232.0<1>:d   r2.3<0;1,0>:d     r11.1<0;1,0>:d      {I@1}
(W)     add (1|M0)               r233.0<1>:d   r232.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r234.0<1>:d   r233.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r235.0<1>:d   r234.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r236.0<1>:d   r235.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r237.0<1>:d   r236.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r238.0<1>:d   r237.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r239.0<1>:d   r238.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
        mul (8|M0)               r192.0<1>:f   r64.0<1;1,0>:f    r2.0<0;1,0>:f       {A@1}
        mul (8|M0)               r193.0<1>:f   r65.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r194.0<1>:f   r66.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r195.0<1>:f   r67.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r196.0<1>:f   r68.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r197.0<1>:f   r69.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r198.0<1>:f   r70.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r199.0<1>:f   r71.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r200.0<1>:f   r96.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r201.0<1>:f   r97.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r202.0<1>:f   r98.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r203.0<1>:f   r99.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r204.0<1>:f   r100.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r205.0<1>:f   r101.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r206.0<1>:f   r102.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r207.0<1>:f   r103.0<1;1,0>:f   r2.0<0;1,0>:f
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          null     r224    r192:1  a0.0        0x2200B704           {ExBSO,A@1,$0} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r225    r193:1  a0.0        0x2200B704           {ExBSO,$1} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r226    r194:1  a0.0        0x2200B704           {ExBSO,$2} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r227    r195:1  a0.0        0x2200B704           {ExBSO,$3} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r228    r196:1  a0.0        0x2200B704           {ExBSO,$4} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r229    r197:1  a0.0        0x2200B704           {ExBSO,$5} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r230    r198:1  a0.0        0x2200B704           {ExBSO,$6} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r231    r199:1  a0.0        0x2200B704           {ExBSO,$7} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r232    r200:1  a0.0        0x2200B704           {ExBSO,$8} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r233    r201:1  a0.0        0x2200B704           {ExBSO,$9} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r234    r202:1  a0.0        0x2200B704           {ExBSO,$10} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r235    r203:1  a0.0        0x2200B704           {ExBSO,$11} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r236    r204:1  a0.0        0x2200B704           {ExBSO,$12} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r237    r205:1  a0.0        0x2200B704           {ExBSO,$13} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r238    r206:1  a0.0        0x2200B704           {ExBSO,$14} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r239    r207:1  a0.0        0x2200B704           {ExBSO,$15} // store.ugm.d64x4t.a32.bss[a0.0]
LEnd:
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
(W)     mov (8|M0)               r240.0<1>:ud  r4.0<1;1,0>:ud                        {A@1}
(W)     send.gtwy (1|M0)         null     r240    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1600:
(W)     mov (16|M0)              null<1>:ud    0xAF23CD42:ud
(W)     mov (16|M0)              null<1>:ud    0x9ED56556:ud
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
