L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r41.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// Two threads a group: thread t takes channel group 2 * group_y + t, the last group again when their number is odd (the
// same values are then stored twice). Both share the eight queries' weights: thread 0 loads rows 0-3, thread 1 rows 4-7
// (dpasw).
(W)     and (1|M0)               r61.1<1>:d    r41.8<0;1,0>:ub   1:uw
(W)     mad (1|M0)               r61.0<1>:d    r61.1<0;0>:d      r41.6<0;0>:d      2:w                  {I@1}
(W)     add (1|M0)               r61.2<1>:d    r1.7<0;1,0>:d     -1:w
(W)     sel (1|M0)    (lt)f0.0   r61.0<1>:ud   r61.0<0;1,0>:ud   r61.2<0;1,0>:ud     {I@1}
// Each thread takes two query tiles, so that a value block is loaded once for both. Group u = x + z * (groups along x)
// takes tiles 2u and 2u + 1; their number is (groups along x) * (groups along z), and when it is odd the last tile is
// done twice. Groups past the half end at once. A block of x groups meets every channel group before the next does.
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mul (1|M0)               r63.1<1>:d    r41.7<0;1,0>:d    r3.4<0;1,0>:uw   {A@1}
(W)     add (1|M0)               r63.0<1>:d    r41.1<0;1,0>:d    r63.1<0;1,0>:d   {I@1}
(W)     mul (1|M0)               r63.2<1>:d    r3.2<0;1,0>:d     r3.8<0;1,0>:uw
(W)     shl (1|M0)               r63.0<1>:d    r63.0<0;1,0>:d    1:w               {I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r63.0<0;1,0>:d    r63.2<0;1,0>:d    {I@1}
(W&~f1.1) jmpi                               LEnd
(W)     add (1|M0)               r92.3<1>:d    r63.2<0;1,0>:d    -1:w              {A@1}
(W)     add (1|M0)               r92.1<1>:d    r63.0<0;1,0>:d    1:w
(W)     sel (1|M0)    (lt)f1.1   r92.1<1>:d    r92.1<0;1,0>:d    r92.3<0;1,0>:d    {I@1}
(W)     add (1|M0)               r92.3<1>:d    r92.1<0;1,0>:d    -r63.0<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r120.0<1>:d   0:w
        sync.nop                             null                             {Compacted,A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r1.6<0;1,0>:d     0:w               {A@1}
(~f1.1) goto (8|M0)                          L336                  L336
L128:
        mov (8|M0)               r44.0<1>:ud   0x0:ud                             
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r46.0<1>:ud   0x0:ud                             
        mov (8|M0)               r47.0<1>:ud   0x0:ud                             
        mov (8|M0)               r48.0<1>:ud   0x0:ud                             
        mov (8|M0)               r49.0<1>:ud   0x0:ud                             
        mov (8|M0)               r50.0<1>:ud   0x0:ud                             
        mov (8|M0)               r51.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:ud  0x0:ud
        mov (8|M0)               r101.0<1>:ud  0x0:ud
        mov (8|M0)               r102.0<1>:ud  0x0:ud
        mov (8|M0)               r103.0<1>:ud  0x0:ud
        mov (8|M0)               r104.0<1>:ud  0x0:ud
        mov (8|M0)               r105.0<1>:ud  0x0:ud
        mov (8|M0)               r106.0<1>:ud  0x0:ud
        mov (8|M0)               r107.0<1>:ud  0x0:ud
        mov (8|M0)               r108.0<1>:ud  0x0:ud
        mov (8|M0)               r109.0<1>:ud  0x0:ud
        mov (8|M0)               r110.0<1>:ud  0x0:ud
        mov (8|M0)               r111.0<1>:ud  0x0:ud
        mov (8|M0)               r112.0<1>:ud  0x0:ud
        mov (8|M0)               r113.0<1>:ud  0x0:ud
        mov (8|M0)               r114.0<1>:ud  0x0:ud
        mov (8|M0)               r115.0<1>:ud  0x0:ud
        sync.nop                             null                             {Compacted,A@1}
        goto (8|M0)                          L336                  L984
L336:
        join (8|M0)                          L984                                
L352:
        mov (8|M0)               r100.0<1>:ud  0x0:ud                              {A@1}
        mov (8|M0)               r101.0<1>:ud  0x0:ud
        mov (8|M0)               r102.0<1>:ud  0x0:ud
        mov (8|M0)               r103.0<1>:ud  0x0:ud
        mov (8|M0)               r104.0<1>:ud  0x0:ud
        mov (8|M0)               r105.0<1>:ud  0x0:ud
        mov (8|M0)               r106.0<1>:ud  0x0:ud
        mov (8|M0)               r107.0<1>:ud  0x0:ud
        mov (8|M0)               r108.0<1>:ud  0x0:ud
        mov (8|M0)               r109.0<1>:ud  0x0:ud
        mov (8|M0)               r110.0<1>:ud  0x0:ud
        mov (8|M0)               r111.0<1>:ud  0x0:ud
        mov (8|M0)               r112.0<1>:ud  0x0:ud
        mov (8|M0)               r113.0<1>:ud  0x0:ud
        mov (8|M0)               r114.0<1>:ud  0x0:ud
        mov (8|M0)               r115.0<1>:ud  0x0:ud
// The second tile's weights lie (second - first) * key_groups * 256 bytes behind the first's.
(W)     shl (1|M0)               r92.2<1>:d    r1.6<0;1,0>:d     8:w
(W)     mul (1|M0)               r92.0<1>:d    r92.2<0;1,0>:d    r92.6<0;1,0>:uw   {I@1}
        sync.nop                             null                             {Compacted,A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r63.0<0;1,0>:d    r1.12<0;1,0>:uw
(W)     mov (1|M0)               r42.1<1>:d    0:w                              
        mov (8|M0)               r52.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r53.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r54.0<1>:ud   0x0:ud                              {F@6}
        mov (8|M0)               r55.0<1>:ud   0x0:ud                              {F@5}
        mov (8|M0)               r56.0<1>:ud   0x0:ud                              {F@4}
        mov (8|M0)               r57.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted,I@7}
(W)     mach (1|M0)              r42.0<1>:d    r63.0<0;1,0>:d    r1.6<0;1,0>:d
// The odd thread's four weight rows start 128 bytes into the query tile.
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mad (1|M0)               r61.3<1>:d    r2.4<0;0>:d       r61.1<0;0>:d      128:w
// The loop walks its addresses: the weights of the first tile r5 and of the second r93 (256 bytes a key group), the two
// value halves r21 and r31 (groups * 512 bytes a key group, r94).
(W)     shl (1|M0)               r4.0<1>:d     r42.0<0;1,0>:d    8:w               {A@1}
(W)     add (1|M0)               r5.0<1>:d     r61.3<0;1,0>:d    r4.0<0;1,0>:d    {I@1}
(W)     add (1|M0)               r93.0<1>:d    r5.0<0;1,0>:d     r92.0<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r20.0<1>:d    r61.0<0;1,0>:d    9:w
(W)     add (1|M0)               r21.0<1>:d    r2.5<0;1,0>:d     r20.0<0;1,0>:d   {I@1}
(W)     add (1|M0)               r31.0<1>:d    r21.0<0;1,0>:d    256:w             {I@1}
(W)     shl (1|M0)               r94.0<1>:d    r1.7<0;1,0>:d     9:w
// Two loops, the same in all threads: the first loads a key group ahead, the second waits for each step. Loading ahead
// takes up to 208 key groups, and up to 288 where the block (group_count.x, r3.2) has 24 or more tiles. Elsewhere it was
// up to 3 times slower (measured, cause unknown; the studio README has the points).
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r1.6<0;1,0>:d     288:w             {A@1}
(W&f1.0) jmpi                                LPlain
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r1.6<0;1,0>:d     208:w
(W&~f1.0) jmpi                               LAhead
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r3.2<0;1,0>:d     24:w
(W&f1.0) jmpi                                LPlain
LAhead:
// One key group is loaded ahead. The loop takes two sets in turn: A has weights in r6 and r96, values in r22 and r32,
// addresses r5, r93, r21, r31; B has r64, r68, r72, r80 and r88-r91. n = r42.1 is the group the set about to be loaded
// takes, the other set holds n - 1. A set walks two groups at a time and stays where it is once its next one does not
// exist: that group is loaded again and never used. All threads loop alike, so the jumps are jmpi.
(W)     shl (1|M0)               r95.0<1>:d    r1.7<0;1,0>:d     10:w
(W)     add (1|M0)               r92.4<1>:d    r1.6<0;1,0>:d     -1:w
(W)     mov (1|M0)               r88.0<1>:d    r5.0<0;1,0>:d                      {A@1}
(W)     mov (1|M0)               r89.0<1>:d    r93.0<0;1,0>:d
(W)     mov (1|M0)               r90.0<1>:d    r21.0<0;1,0>:d
(W)     mov (1|M0)               r91.0<1>:d    r31.0<0;1,0>:d
(W)     mov (1|M0)               r42.1<1>:d    1:w
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r42.1<0;1,0>:d    r1.6<0;1,0>:d    {I@1}
(W&f1.0) add (1|M0)              r88.0<1>:d    r88.0<0;1,0>:d    256:w             {A@1}
(W&f1.0) add (1|M0)              r89.0<1>:d    r89.0<0;1,0>:d    256:w
(W&f1.0) add (1|M0)              r90.0<1>:d    r90.0<0;1,0>:d    r94.0<0;1,0>:d
(W&f1.0) add (1|M0)              r91.0<1>:d    r91.0<0;1,0>:d    r94.0<0;1,0>:d
// Group 0 into A.
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r96      r93     null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r22      r21     null:0  a0.0        0x2280F500           {ExBSO,A@1,$4} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r31     null:0  a0.0        0x2280F500           {ExBSO,$6} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
L576:
// Ask for group n into B, add group n - 1 from A.
        sync.allrd                           ($1,$8,$9,$10)
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r64      r88     null:0  a0.0        0x2240E500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r68      r89     null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r72      r90     null:0  a0.0        0x2280F500           {ExBSO,A@1,$11} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r80      r91     null:0  a0.0        0x2280F500           {ExBSO,$12} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r42.1<0;1,0>:d    r92.4<0;1,0>:d   {A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r42.1<0;1,0>:d    r1.6<0;1,0>:d
(W)     add (1|M0)               r42.1<1>:d    r42.1<0;1,0>:d    1:w               {Compacted}
        sync.allwr                           ($1,$2,$3,$4,$6,$8,$9,$10)
        dpasw.8x8 (8|M0)         r44:f         r44:f             r22:hf            r6.0:hf          {$1}
        dpasw.8x8 (8|M0)         r52:f         r52:f             r32:hf            r6.0:hf          {$8}
        dpasw.8x8 (8|M0)         r100:f        r100:f            r22:hf            r96.0:hf         {$9}
        dpasw.8x8 (8|M0)         r108:f        r108:f            r32:hf            r96.0:hf         {$10}
// A's data is here, so its sends have read their addresses: two groups on, if that group exists.
(W&f1.0) add (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     512:w
(W&f1.0) add (1|M0)              r93.0<1>:d    r93.0<0;1,0>:d    512:w
(W&f1.0) add (1|M0)              r21.0<1>:d    r21.0<0;1,0>:d    r95.0<0;1,0>:d
(W&f1.0) add (1|M0)              r31.0<1>:d    r31.0<0;1,0>:d    r95.0<0;1,0>:d
(W&~f1.1) jmpi                               L984
// The same the other way round: ask for group n into A, add group n - 1 from B.
        sync.allrd                           ($1,$8,$9,$10)
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r96      r93     null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r22      r21     null:0  a0.0        0x2280F500           {ExBSO,A@1,$4} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r31     null:0  a0.0        0x2280F500           {ExBSO,$6} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r42.1<0;1,0>:d    r92.4<0;1,0>:d   {A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r42.1<0;1,0>:d    r1.6<0;1,0>:d
(W)     add (1|M0)               r42.1<1>:d    r42.1<0;1,0>:d    1:w               {Compacted}
        sync.allwr                           ($1,$5,$7,$8,$9,$10,$11,$12)
        dpasw.8x8 (8|M0)         r44:f         r44:f             r72:hf            r64.0:hf         {$1}
        dpasw.8x8 (8|M0)         r52:f         r52:f             r80:hf            r64.0:hf         {$8}
        dpasw.8x8 (8|M0)         r100:f        r100:f            r72:hf            r68.0:hf         {$9}
        dpasw.8x8 (8|M0)         r108:f        r108:f            r80:hf            r68.0:hf         {$10}
(W&f1.0) add (1|M0)              r88.0<1>:d    r88.0<0;1,0>:d    512:w
(W&f1.0) add (1|M0)              r89.0<1>:d    r89.0<0;1,0>:d    512:w
(W&f1.0) add (1|M0)              r90.0<1>:d    r90.0<0;1,0>:d    r95.0<0;1,0>:d
(W&f1.0) add (1|M0)              r91.0<1>:d    r91.0<0;1,0>:d    r95.0<0;1,0>:d
(W&f1.1)  jmpi                               L576
(W)     jmpi                                 L984
// The loop for more than 288 key groups, with set A alone.
LPlain:
        sync.allrd                           ($1,$8,$9,$10)
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r96      r93     null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r22      r21     null:0  a0.0        0x2280F500           {ExBSO,A@1,$4} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r31     null:0  a0.0        0x2280F500           {ExBSO,$6} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     add (1|M0)               r42.1<1>:d    r42.1<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r42.1<0;1,0>:ud   r1.6<0;1,0>:ud   {I@1}
        sync.allwr                           ($1,$2,$3,$4,$6,$8,$9,$10)
        dpasw.8x8 (8|M0)         r44:f         r44:f             r22:hf            r6.0:hf          {$1}
        dpasw.8x8 (8|M0)         r52:f         r52:f             r32:hf            r6.0:hf          {$8}
        dpasw.8x8 (8|M0)         r100:f        r100:f            r22:hf            r96.0:hf         {$9}
        dpasw.8x8 (8|M0)         r108:f        r108:f            r32:hf            r96.0:hf         {$10}
// The data is here, so the sends have read their addresses.
(W)     add (1|M0)               r5.0<1>:d     r5.0<0;1,0>:d     256:w
(W)     add (1|M0)               r93.0<1>:d    r93.0<0;1,0>:d    256:w
(W)     add (1|M0)               r21.0<1>:d    r21.0<0;1,0>:d    r94.0<0;1,0>:d
(W)     add (1|M0)               r31.0<1>:d    r31.0<0;1,0>:d    r94.0<0;1,0>:d
(W&f1.0)  jmpi                               LPlain
L984:
        join (8|M0)                          L1000
L1000:
        sync.allwr                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)
(W)     mul (1|M0)               acc0.0<1>:ud  r61.0<0;1,0>:ud   r2.6<0;1,0>:uw   {$0.dst}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w
(W)     mach (1|M0)              r5.0<1>:ud    r61.0<0;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r42.2<1>:ud   r4.0<0;1,0>:ud                   {I@1}
(~f0.1) goto (8|M0)                          L1136                  L1136                
L1104:
(W)     mov (2|M0)               r62.0<1>:d    -1:w                              
        goto (8|M0)                          L1136                  L1496                
L1136:
        join (8|M0)                          L1496                                
L1152:
(W)     shl (1|M0)               r3.2<1>:d     r63.0<0;1,0>:d    3:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r4.0<0;1,0>:f                    {@2,$8}
(W)     mov (1|M0)               r7.0<1>:f     r3.2<0;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mad (1|M0)               r11.0<1>:f    r8.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r13.0<1>:ud   r7.0<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r12.0<1>:f    r7.0<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:d     r2.0<0;1,0>:d     -r5.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r6.1<1>:d     r3.2<0;1,0>:d     -r13.0<0;1,0>:d  {I@2}
(W)     mov (1|M0)               r14.0<1>:ud   r12.0<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r6.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r16.1<1>:f    r6.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r18.0<1>:f    r14.0<0;1,0>:ud                  {Compacted,I@1}
(W)     mad (1|M0)               r19.0<1>:f    r7.0<0;0>:f       r18.0<0;0>:f      -r4.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r20.0<1>:f    r16.1<0;0>:f      r18.0<0;0>:f      -r16.0<0>:f      {Compacted}
(W)     add (1|M0)               r21.0<1>:f    r19.0<0;1,0>:f    r20.0<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r22.0<1>:f    r11.0<0;1,0>:f    r21.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r23.0<1>:ud   r22.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r24.0<1>:d    r23.0<0;1,0>:d    r14.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r24.0<0;1,0>:d    r2.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r26.0<1>:d    r24.0<0;1,0>:d    r2.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r27.0<1>:d    r3.2<0;1,0>:d     -r26.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r28.0<1>:ud   r27.0<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(W)     and (1|M0)               r29.0<1>:d    r2.0<0;1,0>:d     r28.0<0;1,0>:d   {Compacted,I@1}
(W)     add3 (1|M0)              r62.1<1>:d    r23.0<0;0>:d      r14.0<0;0>:d      -r28.0<0>:d     
(W)     add3 (1|M0)              r62.0<1>:d    r3.2<0;0>:d       -r26.0<0;0>:d     -r29.0<0>:d      {I@2}
L1496:
        join (8|M0)                          L1512                                
L1512:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r62.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(~f0.0) goto (8|M0)                          L1728                  L1728                
L1544:
(W)     add (1|M0)               r3.2<1>:d     r62.1<0;1,0>:d    1:w              
        mov (8|M0)               r12.0<2>:hf   r52.0<1;1,0>:f                   {$1.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.2<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r5.0<1>:ud    r3.2<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:hf   r44.0<1;1,0>:f                  
(W)     add (1|M0)               r7.0<1>:d     r42.2<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@1}
        mov (8|M0)               r11.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     add (1|M0)               r8.0<1>:d     r62.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     5:w               {Compacted,I@1}
(W)     add3 (1|M0)              r10.0<1>:d    r2.6<0;0>:d       r9.0<0;0>:d       32:w               {I@1}
(W)     send.ugm (1|M0)          null     r10     r11:1   a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L1728:
        join (8|M0)                          L1744                                
L1744:
(W)     add (1|M0)               r3.2<1>:d     r62.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r3.2<0;1,0>:d     r2.0<0;1,0>:d    {I@1}
(W)     cmp (1|M0)    (eq)f1.0   r60.0<1>:d    r3.2<0;1,0>:d     r2.0<0;1,0>:d   
(W&~f0.1) sel (1|M0)             r42.4<1>:d    r3.2<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r42.3<1>:d    r62.1<0;0>:d      -r60.0<0;0>:d     0:w               {I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r42.4<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(~f1.1) goto (8|M0)                          L2032                  L2032                
L1848:
(W)     add3 (1|M0)              r3.2<1>:d     r62.1<0;0>:d      -r60.0<0;0>:d     1:w              
        mov (8|M0)               r12.0<2>:hf   r53.0<1;1,0>:f                   {$1.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.2<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r5.0<1>:ud    r3.2<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:hf   r45.0<1;1,0>:f                   {$9.src}
(W)     add (1|M0)               r7.0<1>:d     r42.2<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@1}
        mov (8|M0)               r11.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     add (1|M0)               r8.0<1>:d     r42.4<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     5:w               {Compacted,I@1}
(W)     add3 (1|M0)              r10.0<1>:d    r2.6<0;0>:d       r9.0<0;0>:d       32:w               {I@1}
(W)     send.ugm (1|M0)          null     r10     r11:1   a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L2032:
        join (8|M0)                          L2048                                
L2048:
(W)     add (1|M0)               r3.2<1>:d     r42.4<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.2<0;1,0>:d     r2.0<0;1,0>:d    {I@1}
(W)     cmp (1|M0)    (eq)f0.1   r60.1<1>:d    r3.2<0;1,0>:d     r2.0<0;1,0>:d   
(W&~f0.0) sel (1|M0)             r42.6<1>:d    r3.2<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r42.5<1>:d    r62.1<0;0>:d      -r60.0<0;0>:d     -r60.1<0>:d      {I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r42.6<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(~f1.0) goto (8|M0)                          L2352                  L2352                
L2160:
(W)     add3 (1|M0)              r3.2<1>:d     r42.3<0;0>:d      -r60.1<0;0>:d     1:w              
        mov (8|M0)               r12.0<2>:hf   r54.0<1;1,0>:f                   {$1.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.2<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r5.0<1>:ud    r3.2<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r11.0<2>:hf   r46.0<1;1,0>:f                   {$9.src}
(W)     add (1|M0)               r7.0<1>:d     r42.2<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@1}
        mov (8|M0)               r11.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     add (1|M0)               r8.0<1>:d     r42.6<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     5:w               {Compacted,I@1}
(W)     add3 (1|M0)              r10.0<1>:d    r2.6<0;0>:d       r9.0<0;0>:d       32:w               {I@1}
(W)     send.ugm (1|M0)          null     r10     r11:1   a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L2352:
        join (8|M0)                          L2368                                
L2368:
(W)     add (1|M0)               r3.2<1>:d     r42.6<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r3.2<0;1,0>:d     r2.0<0;1,0>:d    {I@1}
(W)     cmp (1|M0)    (eq)f0.0   r60.2<1>:d    r3.2<0;1,0>:d     r2.0<0;1,0>:d   
(W&~f1.1) sel (1|M0)             r43.0<1>:d    r3.2<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r42.7<1>:d    r42.3<0;0>:d      -r60.1<0;0>:d     -r60.2<0>:d      {I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r43.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(~f0.1) goto (8|M0)                          L2680                  L2680                
L2480:
(W)     add3 (1|M0)              r3.2<1>:d     r42.5<0;0>:d      -r60.2<0;0>:d     1:w              
        mov (8|M0)               r12.0<2>:hf   r55.0<1;1,0>:f                   {$1.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.2<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r5.0<1>:ud    r3.2<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($10,$11)                
        mov (8|M0)               r11.0<2>:hf   r47.0<1;1,0>:f                   {$9.src}
(W)     add (1|M0)               r7.0<1>:d     r42.2<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@1}
        mov (8|M0)               r11.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     add (1|M0)               r8.0<1>:d     r43.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     5:w               {Compacted,I@1}
(W)     add3 (1|M0)              r10.0<1>:d    r2.6<0;0>:d       r9.0<0;0>:d       32:w               {I@1}
(W)     send.ugm (1|M0)          null     r10     r11:1   a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L2680:
        join (8|M0)                          L2696                                
L2696:
(W)     add (1|M0)               r3.2<1>:d     r43.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r3.2<0;1,0>:d     r2.0<0;1,0>:d    {I@1}
(W)     cmp (1|M0)    (eq)f1.1   r60.3<1>:d    r3.2<0;1,0>:d     r2.0<0;1,0>:d   
(W&~f1.0) sel (1|M0)             r43.2<1>:d    r3.2<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r43.1<1>:d    r42.5<0;0>:d      -r60.2<0;0>:d     -r60.3<0>:d      {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r43.2<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(~f0.0) goto (8|M0)                          L3000                  L3000                
L2800:
(W)     add3 (1|M0)              r3.2<1>:d     r42.7<0;0>:d      -r60.3<0;0>:d     1:w              
        mov (8|M0)               r12.0<2>:hf   r56.0<1;1,0>:f                   {$1.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.2<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r5.0<1>:ud    r3.2<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($10,$11,$12)                
        mov (8|M0)               r11.0<2>:hf   r48.0<1;1,0>:f                   {$9.src}
(W)     add (1|M0)               r7.0<1>:d     r42.2<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@1}
        mov (8|M0)               r11.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     add (1|M0)               r8.0<1>:d     r43.2<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     5:w               {Compacted,I@1}
(W)     add3 (1|M0)              r10.0<1>:d    r2.6<0;0>:d       r9.0<0;0>:d       32:w               {I@1}
(W)     send.ugm (1|M0)          null     r10     r11:1   a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L3000:
        join (8|M0)                          L3016                                
L3016:
(W)     add (1|M0)               r3.2<1>:d     r43.2<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r3.2<0;1,0>:d     r2.0<0;1,0>:d    {I@1}
(W)     cmp (1|M0)    (eq)f1.0   r60.4<1>:d    r3.2<0;1,0>:d     r2.0<0;1,0>:d   
(W&~f0.1) sel (1|M0)             r43.4<1>:d    r3.2<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r43.3<1>:d    r42.7<0;0>:d      -r60.3<0;0>:d     -r60.4<0>:d      {I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r43.4<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(~f1.1) goto (8|M0)                          L3328                  L3328                
L3128:
(W)     add3 (1|M0)              r3.2<1>:d     r43.1<0;0>:d      -r60.4<0;0>:d     1:w              
        mov (8|M0)               r12.0<2>:hf   r57.0<1;1,0>:f                   {$1.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.2<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r5.0<1>:ud    r3.2<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($10,$11,$12,$13)                
        mov (8|M0)               r11.0<2>:hf   r49.0<1;1,0>:f                   {$9.src}
(W)     add (1|M0)               r7.0<1>:d     r42.2<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@1}
        mov (8|M0)               r11.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     add (1|M0)               r8.0<1>:d     r43.4<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     5:w               {Compacted,I@1}
(W)     add3 (1|M0)              r10.0<1>:d    r2.6<0;0>:d       r9.0<0;0>:d       32:w               {I@1}
(W)     send.ugm (1|M0)          null     r10     r11:1   a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L3328:
        join (8|M0)                          L3344                                
L3344:
(W)     add (1|M0)               r3.2<1>:d     r43.4<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.2<0;1,0>:d     r2.0<0;1,0>:d    {I@1}
(W)     cmp (1|M0)    (eq)f0.1   r60.5<1>:d    r3.2<0;1,0>:d     r2.0<0;1,0>:d   
(W&~f0.0) sel (1|M0)             r43.6<1>:d    r3.2<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r43.5<1>:d    r43.1<0;0>:d      -r60.4<0;0>:d     -r60.5<0>:d      {I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r43.6<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(~f1.0) goto (8|M0)                          L3656                  L3656                
L3456:
(W)     add3 (1|M0)              r3.2<1>:d     r43.3<0;0>:d      -r60.5<0;0>:d     1:w              
        mov (8|M0)               r12.0<2>:hf   r58.0<1;1,0>:f                   {$1.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.2<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r5.0<1>:ud    r3.2<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($10,$11,$12,$13,$14)                
        mov (8|M0)               r11.0<2>:hf   r50.0<1;1,0>:f                   {$9.src}
(W)     add (1|M0)               r7.0<1>:d     r42.2<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@1}
        mov (8|M0)               r11.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     add (1|M0)               r8.0<1>:d     r43.6<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     5:w               {Compacted,I@1}
(W)     add3 (1|M0)              r10.0<1>:d    r2.6<0;0>:d       r9.0<0;0>:d       32:w               {I@1}
(W)     send.ugm (1|M0)          null     r10     r11:1   a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L3656:
        join (8|M0)                          L3672                                
L3672:
(W)     add (1|M0)               r43.7<1>:d    r43.6<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r43.7<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W&~f0.1) sel (1|M0)             r60.6<1>:d    r43.7<0;1,0>:d    0:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r60.6<0;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L3968                  L3968                
L3752:
(W)     cmp (1|M0)    (eq)f1.0   r4.0<1>:d     r43.7<0;1,0>:d    r2.0<0;1,0>:d   
        mov (8|M0)               r15.0<2>:hf   r59.0<1;1,0>:f                   {$1.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        mov (8|M0)               r14.0<2>:hf   r51.0<1;1,0>:f                  
(W)     add3 (1|M0)              r5.0<1>:d     r43.5<0;0>:d      -r4.0<0;0>:d      1:w               {A@2}
        mov (8|M0)               r14.1<2>:uw   r15.0<2;1,0>:uw                  {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r9.0<1>:d     r42.2<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@1}
        sync.allrd                           ($9,$10,$11,$12,$13,$14,$15)                
(W)     add (1|M0)               r10.0<1>:d    r60.6<0;1,0>:d    r9.0<0;1,0>:d    {Compacted,I@1}
(W)     shl (1|M0)               r12.0<1>:d    r10.0<0;1,0>:d    5:w               {Compacted,I@1}
(W)     add3 (1|M0)              r13.0<1>:d    r2.6<0;0>:d       r12.0<0;0>:d      32:w               {I@1}
(W)     send.ugm (1|M0)          null     r13     r14:1   a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L3968:
        join (8|M0)                          L3984                                
L3984:
// The same end once more for the second tile, its sums moved to where the first one's were.
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r120.0<0;1,0>:d   0:w               {A@1}
(W&~f1.0) jmpi                               LEnd
        sync.allrd                           ($0,$9,$10,$11,$12,$13,$14,$15)
        sync.allwr                           ($0,$9,$10,$11,$12,$13,$14,$15)
(W)     mov (8|M0)               r44.0<1>:ud   r100.0<1;1,0>:ud                    {A@1}
(W)     mov (8|M0)               r45.0<1>:ud   r101.0<1;1,0>:ud
(W)     mov (8|M0)               r46.0<1>:ud   r102.0<1;1,0>:ud
(W)     mov (8|M0)               r47.0<1>:ud   r103.0<1;1,0>:ud
(W)     mov (8|M0)               r48.0<1>:ud   r104.0<1;1,0>:ud
(W)     mov (8|M0)               r49.0<1>:ud   r105.0<1;1,0>:ud
(W)     mov (8|M0)               r50.0<1>:ud   r106.0<1;1,0>:ud
(W)     mov (8|M0)               r51.0<1>:ud   r107.0<1;1,0>:ud
(W)     mov (8|M0)               r52.0<1>:ud   r108.0<1;1,0>:ud
(W)     mov (8|M0)               r53.0<1>:ud   r109.0<1;1,0>:ud
(W)     mov (8|M0)               r54.0<1>:ud   r110.0<1;1,0>:ud
(W)     mov (8|M0)               r55.0<1>:ud   r111.0<1;1,0>:ud
(W)     mov (8|M0)               r56.0<1>:ud   r112.0<1;1,0>:ud
(W)     mov (8|M0)               r57.0<1>:ud   r113.0<1;1,0>:ud
(W)     mov (8|M0)               r58.0<1>:ud   r114.0<1;1,0>:ud
(W)     mov (8|M0)               r59.0<1>:ud   r115.0<1;1,0>:ud
(W)     mov (1|M0)               r63.0<1>:d    r92.1<0;1,0>:d
(W)     mov (1|M0)               r120.0<1>:d   1:w
        sync.nop                             null                             {Compacted,A@1}
(W)     jmpi                                 L1000
LEnd:
        sync.nop                             null                             {Compacted,A@1}
(W)     mov (8|M0)               r127.0<1>:f   r41.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4008:
(W)     mov (16|M0)              null<1>:ud    0xDC1F6E0F:ud                             
(W)     mov (16|M0)              null<1>:ud    0x5E385A33:ud                             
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
