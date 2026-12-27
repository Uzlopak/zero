L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r4.0<1>:ud    r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// 128 threads a group, eight pairs (dpasw). Thread t of a pair takes 4 query tiles (shared by the pair) and 4 key
// tiles of its own, so the group computes query tiles 32u..32u+31 and key tiles 8y..8y+7. The grid is (block,
// ceil(tiles / 8), passes) with u = x + z * block: a block of query tiles meets all key tiles before the next block
// starts, so both stay in the L2. r5.0 = t; r5.2 = 8u + p is the pair's group of four query tiles.
(W)     and (1|M0)               r5.0<1>:d     r4.8<0;1,0>:ub    1:uw                {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     add (1|M0)               r5.1<1>:d     r1.6<0;1,0>:d     -1:w                {A@1}
(W)     mul (1|M0)               r5.2<1>:d     r4.7<0;1,0>:d     r2.14<0;1,0>:uw
(W)     add (1|M0)               r5.2<1>:d     r4.1<0;1,0>:d     r5.2<0;1,0>:d       {I@1}
// Eight pairs a group: pair p takes query tile group 8 (x + z * block) + p; all pairs of a group read the same key tiles.
(W)     shr (1|M0)               r5.7<1>:d     r4.8<0;1,0>:ub    1:uw
(W)     shl (1|M0)               r5.2<1>:d     r5.2<0;1,0>:d     3:w                 {I@2}
(W)     add (1|M0)               r5.2<1>:d     r5.2<0;1,0>:d     r5.7<0;1,0>:d       {I@1}
(W)     add (1|M0)               r5.3<1>:d     r1.6<0;1,0>:d     3:w
(W)     shr (1|M0)               r5.3<1>:d     r5.3<0;1,0>:d     2:w                 {I@1}
(W)     add (1|M0)               r5.6<1>:d     r1.6<0;1,0>:d     7:w
(W)     shr (1|M0)               r5.6<1>:d     r5.6<0;1,0>:d     3:w                 {I@1}
// Groups past the last query or key tile end at once (the same for both threads of a group).
(W)     cmp (8|M0)    (ge)f0.0   null<1>:d     r5.2<0;1,0>:d     r5.3<0;1,0>:d       {A@1}
(W&f0.0) jmpi                                LEnd
(W)     cmp (8|M0)    (ge)f0.0   null<1>:d     r4.6<0;1,0>:d     r5.6<0;1,0>:d       {A@1}
(W&f0.0) jmpi                                LEnd
// Query tiles r8.i = min(4 r5.2 + i, tiles - 1). Key tiles: the first is min(8y + 4t, max(tiles - 4, 0)) (r5.4), so that the
// four are adjacent and in range for tiles >= 4 (tiles taken twice store the same values twice); r10.j = min(r5.4 + j,
// tiles - 1).
(W)     shl (1|M0)               r9.0<1>:d     r5.2<0;1,0>:d     2:w                 {A@1}
(W)     add (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     1:w                 {I@1}
(W)     add (1|M0)               r9.2<1>:d     r9.0<0;1,0>:d     2:w
(W)     add (1|M0)               r9.3<1>:d     r9.0<0;1,0>:d     3:w
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:d     r9.0<0;1,0>:d     r5.1<0;1,0>:d       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r8.1<1>:d     r9.1<0;1,0>:d     r5.1<0;1,0>:d
(W)     sel (1|M0)    (lt)f0.0   r8.2<1>:d     r9.2<0;1,0>:d     r5.1<0;1,0>:d
(W)     sel (1|M0)    (lt)f0.0   r8.3<1>:d     r9.3<0;1,0>:d     r5.1<0;1,0>:d
(W)     shl (1|M0)               r9.4<1>:d     r4.6<0;1,0>:d     3:w                 {A@1}
(W)     shl (1|M0)               r9.5<1>:d     r5.0<0;1,0>:d     2:w
(W)     add (1|M0)               r9.4<1>:d     r9.4<0;1,0>:d     r9.5<0;1,0>:d       {I@1}
(W)     add (1|M0)               r9.6<1>:d     r1.6<0;1,0>:d     -4:w
(W)     sel (1|M0)    (ge)f0.0   r9.6<1>:d     r9.6<0;1,0>:d     0:w                 {I@1}
(W)     sel (1|M0)    (lt)f0.0   r5.4<1>:d     r9.4<0;1,0>:d     r9.6<0;1,0>:d       {I@1}
(W)     mov (1|M0)               r10.0<1>:d    r5.4<0;1,0>:d                         {I@1}
(W)     add (1|M0)               r10.1<1>:d    r5.4<0;1,0>:d     1:w
(W)     add (1|M0)               r10.2<1>:d    r5.4<0;1,0>:d     2:w
(W)     add (1|M0)               r10.3<1>:d    r5.4<0;1,0>:d     3:w
(W)     sel (1|M0)    (lt)f0.0   r10.0<1>:d    r10.0<0;1,0>:d    r5.1<0;1,0>:d       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r10.1<1>:d    r10.1<0;1,0>:d    r5.1<0;1,0>:d
(W)     sel (1|M0)    (lt)f0.0   r10.2<1>:d    r10.2<0;1,0>:d    r5.1<0;1,0>:d
(W)     sel (1|M0)    (lt)f0.0   r10.3<1>:d    r10.3<0;1,0>:d    r5.1<0;1,0>:d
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
(W)     mul (1|M0)               r18.0<1>:d    r6.0<0;1,0>:d     r8.4<0;1,0>:uw
(W)     mul (1|M0)               r19.0<1>:d    r6.0<0;1,0>:d     r8.6<0;1,0>:uw
(W)     mul (1|M0)               r20.0<1>:d    r6.0<0;1,0>:d     r10.0<0;1,0>:uw
(W)     mul (1|M0)               r21.0<1>:d    r6.0<0;1,0>:d     r10.2<0;1,0>:uw
(W)     mul (1|M0)               r22.0<1>:d    r6.0<0;1,0>:d     r10.4<0;1,0>:uw
(W)     mul (1|M0)               r23.0<1>:d    r6.0<0;1,0>:d     r10.6<0;1,0>:uw
(W)     add (1|M0)               r16.0<1>:d    r16.0<0;1,0>:d    r6.3<0;1,0>:d       {A@1}
(W)     add (1|M0)               r17.0<1>:d    r17.0<0;1,0>:d    r6.3<0;1,0>:d
(W)     add (1|M0)               r18.0<1>:d    r18.0<0;1,0>:d    r6.3<0;1,0>:d
(W)     add (1|M0)               r19.0<1>:d    r19.0<0;1,0>:d    r6.3<0;1,0>:d
(W)     add (1|M0)               r20.0<1>:d    r20.0<0;1,0>:d    r2.2<0;1,0>:d
(W)     add (1|M0)               r21.0<1>:d    r21.0<0;1,0>:d    r2.2<0;1,0>:d
(W)     add (1|M0)               r22.0<1>:d    r22.0<0;1,0>:d    r2.2<0;1,0>:d
(W)     add (1|M0)               r23.0<1>:d    r23.0<0;1,0>:d    r2.2<0;1,0>:d
// Sums of query tile i and key tile j: r(64 + 32 i + 8 j) .. + 7, register = query, lane = key.
(W)     mov (16|M0)              r64.0<1>:f    0.0:f
(W)     mov (16|M0)              r66.0<1>:f    0.0:f
(W)     mov (16|M0)              r68.0<1>:f    0.0:f
(W)     mov (16|M0)              r70.0<1>:f    0.0:f
(W)     mov (16|M0)              r72.0<1>:f    0.0:f
(W)     mov (16|M0)              r74.0<1>:f    0.0:f
(W)     mov (16|M0)              r76.0<1>:f    0.0:f
(W)     mov (16|M0)              r78.0<1>:f    0.0:f
(W)     mov (16|M0)              r80.0<1>:f    0.0:f
(W)     mov (16|M0)              r82.0<1>:f    0.0:f
(W)     mov (16|M0)              r84.0<1>:f    0.0:f
(W)     mov (16|M0)              r86.0<1>:f    0.0:f
(W)     mov (16|M0)              r88.0<1>:f    0.0:f
(W)     mov (16|M0)              r90.0<1>:f    0.0:f
(W)     mov (16|M0)              r92.0<1>:f    0.0:f
(W)     mov (16|M0)              r94.0<1>:f    0.0:f
(W)     mov (16|M0)              r96.0<1>:f    0.0:f
(W)     mov (16|M0)              r98.0<1>:f    0.0:f
(W)     mov (16|M0)              r100.0<1>:f   0.0:f
(W)     mov (16|M0)              r102.0<1>:f   0.0:f
(W)     mov (16|M0)              r104.0<1>:f   0.0:f
(W)     mov (16|M0)              r106.0<1>:f   0.0:f
(W)     mov (16|M0)              r108.0<1>:f   0.0:f
(W)     mov (16|M0)              r110.0<1>:f   0.0:f
(W)     mov (16|M0)              r112.0<1>:f   0.0:f
(W)     mov (16|M0)              r114.0<1>:f   0.0:f
(W)     mov (16|M0)              r116.0<1>:f   0.0:f
(W)     mov (16|M0)              r118.0<1>:f   0.0:f
(W)     mov (16|M0)              r120.0<1>:f   0.0:f
(W)     mov (16|M0)              r122.0<1>:f   0.0:f
(W)     mov (16|M0)              r124.0<1>:f   0.0:f
(W)     mov (16|M0)              r126.0<1>:f   0.0:f
(W)     mov (16|M0)              r128.0<1>:f   0.0:f
(W)     mov (16|M0)              r130.0<1>:f   0.0:f
(W)     mov (16|M0)              r132.0<1>:f   0.0:f
(W)     mov (16|M0)              r134.0<1>:f   0.0:f
(W)     mov (16|M0)              r136.0<1>:f   0.0:f
(W)     mov (16|M0)              r138.0<1>:f   0.0:f
(W)     mov (16|M0)              r140.0<1>:f   0.0:f
(W)     mov (16|M0)              r142.0<1>:f   0.0:f
(W)     mov (16|M0)              r144.0<1>:f   0.0:f
(W)     mov (16|M0)              r146.0<1>:f   0.0:f
(W)     mov (16|M0)              r148.0<1>:f   0.0:f
(W)     mov (16|M0)              r150.0<1>:f   0.0:f
(W)     mov (16|M0)              r152.0<1>:f   0.0:f
(W)     mov (16|M0)              r154.0<1>:f   0.0:f
(W)     mov (16|M0)              r156.0<1>:f   0.0:f
(W)     mov (16|M0)              r158.0<1>:f   0.0:f
(W)     mov (16|M0)              r160.0<1>:f   0.0:f
(W)     mov (16|M0)              r162.0<1>:f   0.0:f
(W)     mov (16|M0)              r164.0<1>:f   0.0:f
(W)     mov (16|M0)              r166.0<1>:f   0.0:f
(W)     mov (16|M0)              r168.0<1>:f   0.0:f
(W)     mov (16|M0)              r170.0<1>:f   0.0:f
(W)     mov (16|M0)              r172.0<1>:f   0.0:f
(W)     mov (16|M0)              r174.0<1>:f   0.0:f
(W)     mov (16|M0)              r176.0<1>:f   0.0:f
(W)     mov (16|M0)              r178.0<1>:f   0.0:f
(W)     mov (16|M0)              r180.0<1>:f   0.0:f
(W)     mov (16|M0)              r182.0<1>:f   0.0:f
(W)     mov (16|M0)              r184.0<1>:f   0.0:f
(W)     mov (16|M0)              r186.0<1>:f   0.0:f
(W)     mov (16|M0)              r188.0<1>:f   0.0:f
(W)     mov (16|M0)              r190.0<1>:f   0.0:f
(W)     mov (1|M0)               r5.5<1>:d     0:w
        sync.nop                             null                             {Compacted,A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r1.7<0;1,0>:d     0:w                 {A@1}
(W&f0.0) jmpi                                LStore
// Two register sets, loaded a channel group ahead: set A (q r32-47, k r192-223, addresses r16-23) holds even groups,
// set B (q r48-63, k r224-255, addresses r24-31) odd ones. B starts at group 1, or at 0 where there is only one. A
// set moves on two groups only if that group exists, so a load past the last group repeats one in range and is not used.
// Tokens: loads A $0-$7, loads B $8-$15; the four dpas macros of a step take the tokens of the set they read, whose
// loads are done, and the next loads of that set wait on them before they write its registers again.
(W)     add (1|M0)               r7.0<1>:d     r1.7<0;1,0>:d     -1:w
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:d     r7.0<0;1,0>:d     1:w                 {I@1}
(W)     shl (1|M0)               r7.0<1>:d     r7.0<0;1,0>:d     8:w                 {I@1}
(W)     add (1|M0)               r24.0<1>:d    r16.0<0;1,0>:d    r7.0<0;1,0>:d       {I@1}
(W)     add (1|M0)               r25.0<1>:d    r17.0<0;1,0>:d    r7.0<0;1,0>:d
(W)     add (1|M0)               r26.0<1>:d    r18.0<0;1,0>:d    r7.0<0;1,0>:d
(W)     add (1|M0)               r27.0<1>:d    r19.0<0;1,0>:d    r7.0<0;1,0>:d
(W)     add (1|M0)               r28.0<1>:d    r20.0<0;1,0>:d    r7.0<0;1,0>:d
(W)     add (1|M0)               r29.0<1>:d    r21.0<0;1,0>:d    r7.0<0;1,0>:d
(W)     add (1|M0)               r30.0<1>:d    r22.0<0;1,0>:d    r7.0<0;1,0>:d
(W)     add (1|M0)               r31.0<1>:d    r23.0<0;1,0>:d    r7.0<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          r32      r16     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r17     null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r40      r18     null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r44      r19     null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          r192     r20     null:0  a0.0        0x2280F500           {ExBSO,A@1,$4} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r200     r21     null:0  a0.0        0x2280F500           {ExBSO,$5} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r208     r22     null:0  a0.0        0x2280F500           {ExBSO,$6} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r216     r23     null:0  a0.0        0x2280F500           {ExBSO,$7} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
// A round: set A holds group r5.5. Ask for the next group into B, add A's.
LLoop:
        sync.allwr                           ($8,$9,$10,$11)
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          r48      r24     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r52      r25     null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r56      r26     null:0  a0.0        0x2240E500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r60      r27     null:0  a0.0        0x2240E500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          r224     r28     null:0  a0.0        0x2280F500           {ExBSO,A@1,$12} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r232     r29     null:0  a0.0        0x2280F500           {ExBSO,$13} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r240     r30     null:0  a0.0        0x2280F500           {ExBSO,$14} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r248     r31     null:0  a0.0        0x2280F500           {ExBSO,$15} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     add (1|M0)               r7.1<1>:d     r5.5<0;1,0>:d     2:w
(W)     cmp (8|M0)    (lt)f0.1   null<1>:d     r7.1<0;1,0>:d     r1.7<0;1,0>:d       {I@1}
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$6,$7)
        dpasw.8x8 (8|M0)         r64:f         r64:f             r192:hf           r32.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r96:f         r96:f             r192:hf           r36.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r128:f        r128:f            r192:hf           r40.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r160:f        r160:f            r192:hf           r44.0:hf         {$0}
        dpasw.8x8 (8|M0)         r72:f         r72:f             r200:hf           r32.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r104:f        r104:f            r200:hf           r36.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r136:f        r136:f            r200:hf           r40.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r168:f        r168:f            r200:hf           r44.0:hf         {$1}
        dpasw.8x8 (8|M0)         r80:f         r80:f             r208:hf           r32.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r112:f        r112:f            r208:hf           r36.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r144:f        r144:f            r208:hf           r40.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r176:f        r176:f            r208:hf           r44.0:hf         {$2}
        dpasw.8x8 (8|M0)         r88:f         r88:f             r216:hf           r32.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r120:f        r120:f            r216:hf           r36.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r152:f        r152:f            r216:hf           r40.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r184:f        r184:f            r216:hf           r44.0:hf         {$3}
(W&f0.1) add (1|M0)              r16.0<1>:d    r16.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r17.0<1>:d    r17.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r18.0<1>:d    r18.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r19.0<1>:d    r19.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r20.0<1>:d    r20.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r21.0<1>:d    r21.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r22.0<1>:d    r22.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r23.0<1>:d    r23.0<0;1,0>:d    512:w
(W)     add (1|M0)               r5.5<1>:d     r5.5<0;1,0>:d     1:w
(W)     cmp (8|M0)    (ge)f0.0   null<1>:d     r5.5<0;1,0>:d     r1.7<0;1,0>:d       {I@1}
(W&f0.0) jmpi                                LStore
// Set B holds group r5.5. Ask for the next group into A, add B's.
        sync.allwr                           ($0,$1,$2,$3)
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          r32      r16     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r17     null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r40      r18     null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r44      r19     null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          r192     r20     null:0  a0.0        0x2280F500           {ExBSO,A@1,$4} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r200     r21     null:0  a0.0        0x2280F500           {ExBSO,$5} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r208     r22     null:0  a0.0        0x2280F500           {ExBSO,$6} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r216     r23     null:0  a0.0        0x2280F500           {ExBSO,$7} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     add (1|M0)               r7.1<1>:d     r5.5<0;1,0>:d     2:w
(W)     cmp (8|M0)    (lt)f0.1   null<1>:d     r7.1<0;1,0>:d     r1.7<0;1,0>:d       {I@1}
        sync.allwr                           ($8,$9,$10,$11,$12,$13,$14,$15)
        dpasw.8x8 (8|M0)         r64:f         r64:f             r224:hf           r48.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r96:f         r96:f             r224:hf           r52.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r128:f        r128:f            r224:hf           r56.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r160:f        r160:f            r224:hf           r60.0:hf         {$8}
        dpasw.8x8 (8|M0)         r72:f         r72:f             r232:hf           r48.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r104:f        r104:f            r232:hf           r52.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r136:f        r136:f            r232:hf           r56.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r168:f        r168:f            r232:hf           r60.0:hf         {$9}
        dpasw.8x8 (8|M0)         r80:f         r80:f             r240:hf           r48.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r112:f        r112:f            r240:hf           r52.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r144:f        r144:f            r240:hf           r56.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r176:f        r176:f            r240:hf           r60.0:hf         {$10}
        dpasw.8x8 (8|M0)         r88:f         r88:f             r248:hf           r48.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r120:f        r120:f            r248:hf           r52.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r152:f        r152:f            r248:hf           r56.0:hf         {Atomic}
        dpasw.8x8 (8|M0)         r184:f        r184:f            r248:hf           r60.0:hf         {$11}
(W&f0.1) add (1|M0)              r24.0<1>:d    r24.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r25.0<1>:d    r25.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r26.0<1>:d    r26.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r27.0<1>:d    r27.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r28.0<1>:d    r28.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r29.0<1>:d    r29.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r30.0<1>:d    r30.0<0;1,0>:d    512:w
(W&f0.1) add (1|M0)              r31.0<1>:d    r31.0<0;1,0>:d    512:w
(W)     add (1|M0)               r5.5<1>:d     r5.5<0;1,0>:d     1:w
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r5.5<0;1,0>:d     r1.7<0;1,0>:d       {I@1}
(W&f0.0) jmpi                                LLoop
// scores[query][key]: query = 8 * tile + row, key = 8 * tile + lane. A query row of the four key tiles is 128 bytes:
// payload register j holds scale * the sum of key tile j.
LStore:
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
(W)     cmp (8|M0)    (lt)f0.1   null<1>:d     r1.6<0;1,0>:d     4:w                 {A@1}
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
        mul (8|M0)               r34.0<1>:f    r80.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r35.0<1>:f    r88.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r36.0<1>:f    r65.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r37.0<1>:f    r73.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r38.0<1>:f    r81.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r39.0<1>:f    r89.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r40.0<1>:f    r66.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r41.0<1>:f    r74.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r42.0<1>:f    r82.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r43.0<1>:f    r90.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r44.0<1>:f    r67.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r45.0<1>:f    r75.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r46.0<1>:f    r83.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r47.0<1>:f    r91.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r48.0<1>:f    r68.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r49.0<1>:f    r76.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r50.0<1>:f    r84.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r51.0<1>:f    r92.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r52.0<1>:f    r69.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r53.0<1>:f    r77.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r54.0<1>:f    r85.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r55.0<1>:f    r93.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r56.0<1>:f    r70.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r57.0<1>:f    r78.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r58.0<1>:f    r86.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r59.0<1>:f    r94.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r60.0<1>:f    r71.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r61.0<1>:f    r79.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r62.0<1>:f    r87.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r63.0<1>:f    r95.0<1;1,0>:f    r2.0<0;1,0>:f
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                         {A@1}
(W)     send.ugm (1|M0)          null     r24     r32:4   a0.0        0x2200E504           {ExBSO,A@1,$0} // wr:1+4, rd:0; store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r25     r36:4   a0.0        0x2200E504           {ExBSO,$1} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r26     r40:4   a0.0        0x2200E504           {ExBSO,$2} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r27     r44:4   a0.0        0x2200E504           {ExBSO,$3} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r28     r48:4   a0.0        0x2200E504           {ExBSO,$4} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r29     r52:4   a0.0        0x2200E504           {ExBSO,$5} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r30     r56:4   a0.0        0x2200E504           {ExBSO,$6} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r31     r60:4   a0.0        0x2200E504           {ExBSO,$7} // store.ugm.d32x32t.a32.bss[a0.0]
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
        mul (8|M0)               r192.0<1>:f   r96.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r193.0<1>:f   r104.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r194.0<1>:f   r112.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r195.0<1>:f   r120.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r196.0<1>:f   r97.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r197.0<1>:f   r105.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r198.0<1>:f   r113.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r199.0<1>:f   r121.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r200.0<1>:f   r98.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r201.0<1>:f   r106.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r202.0<1>:f   r114.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r203.0<1>:f   r122.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r204.0<1>:f   r99.0<1;1,0>:f    r2.0<0;1,0>:f
        mul (8|M0)               r205.0<1>:f   r107.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r206.0<1>:f   r115.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r207.0<1>:f   r123.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r208.0<1>:f   r100.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r209.0<1>:f   r108.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r210.0<1>:f   r116.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r211.0<1>:f   r124.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r212.0<1>:f   r101.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r213.0<1>:f   r109.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r214.0<1>:f   r117.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r215.0<1>:f   r125.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r216.0<1>:f   r102.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r217.0<1>:f   r110.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r218.0<1>:f   r118.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r219.0<1>:f   r126.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r220.0<1>:f   r103.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r221.0<1>:f   r111.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r222.0<1>:f   r119.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r223.0<1>:f   r127.0<1;1,0>:f   r2.0<0;1,0>:f
(W)     send.ugm (1|M0)          null     r24     r192:4  a0.0        0x2200E504           {ExBSO,A@1,$8} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r25     r196:4  a0.0        0x2200E504           {ExBSO,$9} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r26     r200:4  a0.0        0x2200E504           {ExBSO,$10} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r27     r204:4  a0.0        0x2200E504           {ExBSO,$11} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r28     r208:4  a0.0        0x2200E504           {ExBSO,$12} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r29     r212:4  a0.0        0x2200E504           {ExBSO,$13} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r30     r216:4  a0.0        0x2200E504           {ExBSO,$14} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r31     r220:4  a0.0        0x2200E504           {ExBSO,$15} // store.ugm.d32x32t.a32.bss[a0.0]
// Query tile 2.
        sync.allrd                           ($8,$9,$10,$11,$12,$13,$14,$15)
(W)     mul (1|M0)               r11.1<1>:d    r6.2<0;1,0>:d     r8.4<0;1,0>:uw
(W)     add (1|M0)               r24.0<1>:d    r11.0<0;1,0>:d    r11.1<0;1,0>:d      {I@1}
(W)     add (1|M0)               r25.0<1>:d    r24.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r26.0<1>:d    r25.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r27.0<1>:d    r26.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r28.0<1>:d    r27.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r29.0<1>:d    r28.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r30.0<1>:d    r29.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r31.0<1>:d    r30.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
        mul (8|M0)               r224.0<1>:f   r128.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r225.0<1>:f   r136.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r226.0<1>:f   r144.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r227.0<1>:f   r152.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r228.0<1>:f   r129.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r229.0<1>:f   r137.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r230.0<1>:f   r145.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r231.0<1>:f   r153.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r232.0<1>:f   r130.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r233.0<1>:f   r138.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r234.0<1>:f   r146.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r235.0<1>:f   r154.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r236.0<1>:f   r131.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r237.0<1>:f   r139.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r238.0<1>:f   r147.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r239.0<1>:f   r155.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r240.0<1>:f   r132.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r241.0<1>:f   r140.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r242.0<1>:f   r148.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r243.0<1>:f   r156.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r244.0<1>:f   r133.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r245.0<1>:f   r141.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r246.0<1>:f   r149.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r247.0<1>:f   r157.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r248.0<1>:f   r134.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r249.0<1>:f   r142.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r250.0<1>:f   r150.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r251.0<1>:f   r158.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r252.0<1>:f   r135.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r253.0<1>:f   r143.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r254.0<1>:f   r151.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r255.0<1>:f   r159.0<1;1,0>:f   r2.0<0;1,0>:f
(W)     send.ugm (1|M0)          null     r24     r224:4  a0.0        0x2200E504           {ExBSO,A@1,$0} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r25     r228:4  a0.0        0x2200E504           {ExBSO,$1} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r26     r232:4  a0.0        0x2200E504           {ExBSO,$2} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r27     r236:4  a0.0        0x2200E504           {ExBSO,$3} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r28     r240:4  a0.0        0x2200E504           {ExBSO,$4} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r29     r244:4  a0.0        0x2200E504           {ExBSO,$5} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r30     r248:4  a0.0        0x2200E504           {ExBSO,$6} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r31     r252:4  a0.0        0x2200E504           {ExBSO,$7} // store.ugm.d32x32t.a32.bss[a0.0]
// Query tile 3.
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7)
(W)     mul (1|M0)               r11.1<1>:d    r6.2<0;1,0>:d     r8.6<0;1,0>:uw
(W)     add (1|M0)               r24.0<1>:d    r11.0<0;1,0>:d    r11.1<0;1,0>:d      {I@1}
(W)     add (1|M0)               r25.0<1>:d    r24.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r26.0<1>:d    r25.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r27.0<1>:d    r26.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r28.0<1>:d    r27.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r29.0<1>:d    r28.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r30.0<1>:d    r29.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r31.0<1>:d    r30.0<0;1,0>:d    r6.1<0;1,0>:d       {I@1}
        mul (8|M0)               r64.0<1>:f    r160.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r65.0<1>:f    r168.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r66.0<1>:f    r176.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r67.0<1>:f    r184.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r68.0<1>:f    r161.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r69.0<1>:f    r169.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r70.0<1>:f    r177.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r71.0<1>:f    r185.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r72.0<1>:f    r162.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r73.0<1>:f    r170.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r74.0<1>:f    r178.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r75.0<1>:f    r186.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r76.0<1>:f    r163.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r77.0<1>:f    r171.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r78.0<1>:f    r179.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r79.0<1>:f    r187.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r80.0<1>:f    r164.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r81.0<1>:f    r172.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r82.0<1>:f    r180.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r83.0<1>:f    r188.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r84.0<1>:f    r165.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r85.0<1>:f    r173.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r86.0<1>:f    r181.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r87.0<1>:f    r189.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r88.0<1>:f    r166.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r89.0<1>:f    r174.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r90.0<1>:f    r182.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r91.0<1>:f    r190.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r92.0<1>:f    r167.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r93.0<1>:f    r175.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r94.0<1>:f    r183.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r95.0<1>:f    r191.0<1;1,0>:f   r2.0<0;1,0>:f
(W)     send.ugm (1|M0)          null     r24     r64:4   a0.0        0x2200E504           {ExBSO,A@1,$8} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r25     r68:4   a0.0        0x2200E504           {ExBSO,$9} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r26     r72:4   a0.0        0x2200E504           {ExBSO,$10} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r27     r76:4   a0.0        0x2200E504           {ExBSO,$11} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r28     r80:4   a0.0        0x2200E504           {ExBSO,$12} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r29     r84:4   a0.0        0x2200E504           {ExBSO,$13} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r30     r88:4   a0.0        0x2200E504           {ExBSO,$14} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r31     r92:4   a0.0        0x2200E504           {ExBSO,$15} // store.ugm.d32x32t.a32.bss[a0.0]
(W)     jmpi                                 LEnd
// Fewer than four tiles: a 128-byte row store would pass the end of a row. One key tile a round (r12.0), 32 bytes a row
// (r5.4 is 0 then), with the sums of the next key tile moved down to the first place after each.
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
(W)     mul (1|M0)               r11.1<1>:d    r6.2<0;1,0>:d     r8.4<0;1,0>:uw
(W)     add (1|M0)               r240.0<1>:d   r2.3<0;1,0>:d     r11.1<0;1,0>:d      {I@1}
(W)     add (1|M0)               r241.0<1>:d   r240.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r242.0<1>:d   r241.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r243.0<1>:d   r242.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r244.0<1>:d   r243.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r245.0<1>:d   r244.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r246.0<1>:d   r245.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r247.0<1>:d   r246.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     mul (1|M0)               r11.1<1>:d    r6.2<0;1,0>:d     r8.6<0;1,0>:uw
(W)     add (1|M0)               r248.0<1>:d   r2.3<0;1,0>:d     r11.1<0;1,0>:d      {I@1}
(W)     add (1|M0)               r249.0<1>:d   r248.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r250.0<1>:d   r249.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r251.0<1>:d   r250.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r252.0<1>:d   r251.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r253.0<1>:d   r252.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r254.0<1>:d   r253.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r255.0<1>:d   r254.0<0;1,0>:d   r6.1<0;1,0>:d       {I@1}
(W)     mov (1|M0)               r12.0<1>:d    0:w
LSmallLoop:
        sync.nop                             null                             {Compacted,A@1}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
        mul (8|M0)               r192.0<1>:f   r64.0<1;1,0>:f    r2.0<0;1,0>:f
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
        mul (8|M0)               r208.0<1>:f   r128.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r209.0<1>:f   r129.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r210.0<1>:f   r130.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r211.0<1>:f   r131.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r212.0<1>:f   r132.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r213.0<1>:f   r133.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r214.0<1>:f   r134.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r215.0<1>:f   r135.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r216.0<1>:f   r160.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r217.0<1>:f   r161.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r218.0<1>:f   r162.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r219.0<1>:f   r163.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r220.0<1>:f   r164.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r221.0<1>:f   r165.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r222.0<1>:f   r166.0<1;1,0>:f   r2.0<0;1,0>:f
        mul (8|M0)               r223.0<1>:f   r167.0<1;1,0>:f   r2.0<0;1,0>:f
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
(W)     send.ugm (1|M0)          null     r240    r208:1  a0.0        0x2200B704           {ExBSO,$0} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r241    r209:1  a0.0        0x2200B704           {ExBSO,$1} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r242    r210:1  a0.0        0x2200B704           {ExBSO,$2} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r243    r211:1  a0.0        0x2200B704           {ExBSO,$3} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r244    r212:1  a0.0        0x2200B704           {ExBSO,$4} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r245    r213:1  a0.0        0x2200B704           {ExBSO,$5} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r246    r214:1  a0.0        0x2200B704           {ExBSO,$6} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r247    r215:1  a0.0        0x2200B704           {ExBSO,$7} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r248    r216:1  a0.0        0x2200B704           {ExBSO,$8} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r249    r217:1  a0.0        0x2200B704           {ExBSO,$9} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r250    r218:1  a0.0        0x2200B704           {ExBSO,$10} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r251    r219:1  a0.0        0x2200B704           {ExBSO,$11} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r252    r220:1  a0.0        0x2200B704           {ExBSO,$12} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r253    r221:1  a0.0        0x2200B704           {ExBSO,$13} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r254    r222:1  a0.0        0x2200B704           {ExBSO,$14} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r255    r223:1  a0.0        0x2200B704           {ExBSO,$15} // store.ugm.d64x4t.a32.bss[a0.0]
(W)     add (1|M0)               r12.0<1>:d    r12.0<0;1,0>:d    1:w
(W)     cmp (8|M0)    (ge)f0.0   null<1>:d     r12.0<0;1,0>:d    r1.6<0;1,0>:d       {I@1}
(W&f0.0) jmpi                                LEnd
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
(W)     add (1|M0)               r224.0<1>:d   r224.0<0;1,0>:d   32:w
(W)     add (1|M0)               r225.0<1>:d   r225.0<0;1,0>:d   32:w
(W)     add (1|M0)               r226.0<1>:d   r226.0<0;1,0>:d   32:w
(W)     add (1|M0)               r227.0<1>:d   r227.0<0;1,0>:d   32:w
(W)     add (1|M0)               r228.0<1>:d   r228.0<0;1,0>:d   32:w
(W)     add (1|M0)               r229.0<1>:d   r229.0<0;1,0>:d   32:w
(W)     add (1|M0)               r230.0<1>:d   r230.0<0;1,0>:d   32:w
(W)     add (1|M0)               r231.0<1>:d   r231.0<0;1,0>:d   32:w
(W)     add (1|M0)               r232.0<1>:d   r232.0<0;1,0>:d   32:w
(W)     add (1|M0)               r233.0<1>:d   r233.0<0;1,0>:d   32:w
(W)     add (1|M0)               r234.0<1>:d   r234.0<0;1,0>:d   32:w
(W)     add (1|M0)               r235.0<1>:d   r235.0<0;1,0>:d   32:w
(W)     add (1|M0)               r236.0<1>:d   r236.0<0;1,0>:d   32:w
(W)     add (1|M0)               r237.0<1>:d   r237.0<0;1,0>:d   32:w
(W)     add (1|M0)               r238.0<1>:d   r238.0<0;1,0>:d   32:w
(W)     add (1|M0)               r239.0<1>:d   r239.0<0;1,0>:d   32:w
(W)     add (1|M0)               r240.0<1>:d   r240.0<0;1,0>:d   32:w
(W)     add (1|M0)               r241.0<1>:d   r241.0<0;1,0>:d   32:w
(W)     add (1|M0)               r242.0<1>:d   r242.0<0;1,0>:d   32:w
(W)     add (1|M0)               r243.0<1>:d   r243.0<0;1,0>:d   32:w
(W)     add (1|M0)               r244.0<1>:d   r244.0<0;1,0>:d   32:w
(W)     add (1|M0)               r245.0<1>:d   r245.0<0;1,0>:d   32:w
(W)     add (1|M0)               r246.0<1>:d   r246.0<0;1,0>:d   32:w
(W)     add (1|M0)               r247.0<1>:d   r247.0<0;1,0>:d   32:w
(W)     add (1|M0)               r248.0<1>:d   r248.0<0;1,0>:d   32:w
(W)     add (1|M0)               r249.0<1>:d   r249.0<0;1,0>:d   32:w
(W)     add (1|M0)               r250.0<1>:d   r250.0<0;1,0>:d   32:w
(W)     add (1|M0)               r251.0<1>:d   r251.0<0;1,0>:d   32:w
(W)     add (1|M0)               r252.0<1>:d   r252.0<0;1,0>:d   32:w
(W)     add (1|M0)               r253.0<1>:d   r253.0<0;1,0>:d   32:w
(W)     add (1|M0)               r254.0<1>:d   r254.0<0;1,0>:d   32:w
(W)     add (1|M0)               r255.0<1>:d   r255.0<0;1,0>:d   32:w
(W)     mov (16|M0)              r64.0<1>:f    r72.0<1;1,0>:f
(W)     mov (16|M0)              r66.0<1>:f    r74.0<1;1,0>:f
(W)     mov (16|M0)              r68.0<1>:f    r76.0<1;1,0>:f
(W)     mov (16|M0)              r70.0<1>:f    r78.0<1;1,0>:f
(W)     mov (16|M0)              r72.0<1>:f    r80.0<1;1,0>:f
(W)     mov (16|M0)              r74.0<1>:f    r82.0<1;1,0>:f
(W)     mov (16|M0)              r76.0<1>:f    r84.0<1;1,0>:f
(W)     mov (16|M0)              r78.0<1>:f    r86.0<1;1,0>:f
(W)     mov (16|M0)              r96.0<1>:f    r104.0<1;1,0>:f
(W)     mov (16|M0)              r98.0<1>:f    r106.0<1;1,0>:f
(W)     mov (16|M0)              r100.0<1>:f   r108.0<1;1,0>:f
(W)     mov (16|M0)              r102.0<1>:f   r110.0<1;1,0>:f
(W)     mov (16|M0)              r104.0<1>:f   r112.0<1;1,0>:f
(W)     mov (16|M0)              r106.0<1>:f   r114.0<1;1,0>:f
(W)     mov (16|M0)              r108.0<1>:f   r116.0<1;1,0>:f
(W)     mov (16|M0)              r110.0<1>:f   r118.0<1;1,0>:f
(W)     mov (16|M0)              r128.0<1>:f   r136.0<1;1,0>:f
(W)     mov (16|M0)              r130.0<1>:f   r138.0<1;1,0>:f
(W)     mov (16|M0)              r132.0<1>:f   r140.0<1;1,0>:f
(W)     mov (16|M0)              r134.0<1>:f   r142.0<1;1,0>:f
(W)     mov (16|M0)              r136.0<1>:f   r144.0<1;1,0>:f
(W)     mov (16|M0)              r138.0<1>:f   r146.0<1;1,0>:f
(W)     mov (16|M0)              r140.0<1>:f   r148.0<1;1,0>:f
(W)     mov (16|M0)              r142.0<1>:f   r150.0<1;1,0>:f
(W)     mov (16|M0)              r160.0<1>:f   r168.0<1;1,0>:f
(W)     mov (16|M0)              r162.0<1>:f   r170.0<1;1,0>:f
(W)     mov (16|M0)              r164.0<1>:f   r172.0<1;1,0>:f
(W)     mov (16|M0)              r166.0<1>:f   r174.0<1;1,0>:f
(W)     mov (16|M0)              r168.0<1>:f   r176.0<1;1,0>:f
(W)     mov (16|M0)              r170.0<1>:f   r178.0<1;1,0>:f
(W)     mov (16|M0)              r172.0<1>:f   r180.0<1;1,0>:f
(W)     mov (16|M0)              r174.0<1>:f   r182.0<1;1,0>:f
(W)     jmpi                                 LSmallLoop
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
