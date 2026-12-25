// Eight native SIMD8 subgroups. The hardware subgroup index is always 0..7,
// so each thread executes exactly eight 32-channel blocks, j = part + 8*i.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r77.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        mov (8|M0)               r2.0<1>:w     0x76543210:v                               {$0.dst}
(W)     mov (1|M0)               r78.0<1>:d    r77.6<0;1,0>:d
(W)     shl (1|M0)               r78.1<1>:d    r77.1<0;1,0>:d    4:w               {Compacted}
(W)     mov (1|M0)               r78.2<1>:d    r77.8<0;1,0>:ub
        mov (8|M0)               r79.0<1>:d    r2.0<1;1,0>:w                    {I@4}
L488:
        add (8|M0)               acc0.0<1>:d   r78.1<0;1,0>:d    r79.0<1;1,0>:d  {I@1}
(W)     shl (1|M0)               r78.3<1>:d    r78.0<0;1,0>:d    13:w               {Compacted}
        shl (8|M0)               r96.0<1>:d    acc0.0<1;1,0>:d   6:w
        mov (8|M0)               r98.0<1>:ud   0x0:ud
        mov (8|M0)               r99.0<1>:ud   0x0:ud
        mov (8|M0)               r100.0<1>:ud  0x0:ud
        mov (8|M0)               r101.0<1>:ud  0x0:ud
        mov (8|M0)               r102.0<1>:ud  0x0:ud
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r78.4<1>:d    r78.2<0;1,0>:d
// Eight rows share a tile: 128-byte weight pieces (4 blocks) and 16-byte scale pieces (8 blocks) take turns by row.
// r96, r97: weight bytes of rows 0..7 and 8..15. r119, r120: their scale bytes. A step is 8 blocks.
(W)     and (1|M0)               r121.0<1>:d   r78.2<0;1,0>:d    4:w
(W)     and (1|M0)               r121.1<1>:d   r78.2<0;1,0>:d    3:w
(W)     shl (1|M0)               r121.2<1>:d   r78.2<0;1,0>:d    1:w
(W)     shl (1|M0)               r121.0<1>:d   r121.0<0;1,0>:d   8:w               {I@3}
(W)     shl (1|M0)               r121.1<1>:d   r121.1<0;1,0>:d   5:w               {I@3}
(W)     shl (1|M0)               r121.3<1>:d   r78.1<0;1,0>:d    11:w
(W)     shl (1|M0)               r121.4<1>:d   r78.1<0;1,0>:d    7:w
(W)     add3 (1|M0)              r121.0<1>:d   r121.0<0;0>:d     r121.1<0;0>:d     r121.3<0>:d      {I@2}
(W)     add (1|M0)               r121.2<1>:d   r121.2<0;1,0>:d   r121.4<0;1,0>:d  {I@2}
        shl (8|M0)               r96.0<1>:d    r79.0<1;1,0>:d    7:w
        shl (8|M0)               r119.0<1>:d   r79.0<1;1,0>:d    4:w
        add (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    r121.0<0;1,0>:d  {I@2}
        add (8|M0)               r119.0<1>:d   r119.0<1;1,0>:d   r121.2<0;1,0>:d  {I@2}
        add (8|M0)               r97.0<1>:d    r96.0<1;1,0>:d    16384:w           {I@2}
        add (8|M0)               r120.0<1>:d   r119.0<1;1,0>:d   1024:w            {I@2}
        sync.nop                             null                             {I@1}
// The loop waits for each step's weights and scales from memory, one step at a time. Ask for all eight
// steps' weight pieces (32 bytes a row, both row tiles) and the two tiles' 1 KiB of scales now: the loop
// then finds them in L1. Prefetches (response length 0) change no result.
(W)     mov (1|M0)               a0.2<1>:ud    r2.7<0;1,0>:ud
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:ud
        mov (8|M0)               r46.0<1>:d    r96.0<1;1,0>:d
        add (8|M0)               r47.0<1>:d    r96.0<1;1,0>:d    2048:w
        add (8|M0)               r48.0<1>:d    r96.0<1;1,0>:d    4096:w
        add (8|M0)               r49.0<1>:d    r96.0<1;1,0>:d    6144:w
        add (8|M0)               r50.0<1>:d    r96.0<1;1,0>:d    8192:w
        add (8|M0)               r51.0<1>:d    r96.0<1;1,0>:d    10240:w
        add (8|M0)               r52.0<1>:d    r96.0<1;1,0>:d    12288:w
        add (8|M0)               r53.0<1>:d    r96.0<1;1,0>:d    14336:w
        mov (8|M0)               r54.0<1>:d    r97.0<1;1,0>:d
        add (8|M0)               r55.0<1>:d    r97.0<1;1,0>:d    2048:w
        add (8|M0)               r56.0<1>:d    r97.0<1;1,0>:d    4096:w
        add (8|M0)               r57.0<1>:d    r97.0<1;1,0>:d    6144:w
        add (8|M0)               r58.0<1>:d    r97.0<1;1,0>:d    8192:w
        add (8|M0)               r59.0<1>:d    r97.0<1;1,0>:d    10240:w
        add (8|M0)               r60.0<1>:d    r97.0<1;1,0>:d    12288:w
        add (8|M0)               r61.0<1>:d    r97.0<1;1,0>:d    14336:w
        shl (8|M0)               r62.0<1>:d    r79.0<1;1,0>:d    7:w
        add (8|M0)               r62.0<1>:d    r62.0<1;1,0>:d    r121.4<0;1,0>:d  {I@1}
        add (8|M0)               r62.0<1>:d    r62.0<1;1,0>:d    r2.4<0;1,0>:d    {I@1}
        add (8|M0)               r63.0<1>:d    r62.0<1;1,0>:d    64:w             {I@1}
        add (8|M0)               r64.0<1>:d    r62.0<1;1,0>:d    1024:w           {I@2}
        add (8|M0)               r65.0<1>:d    r62.0<1;1,0>:d    1088:w           {I@3}
        send.ugm (8|M0)          null     r46     null:0  a0.2        0x22084500           {ExBSO,A@1,$0}
        send.ugm (8|M0)          null     r47     null:0  a0.2        0x22084500           {ExBSO,$1}
        send.ugm (8|M0)          null     r48     null:0  a0.2        0x22084500           {ExBSO,$2}
        send.ugm (8|M0)          null     r49     null:0  a0.2        0x22084500           {ExBSO,$3}
        send.ugm (8|M0)          null     r50     null:0  a0.2        0x22084500           {ExBSO,$4}
        send.ugm (8|M0)          null     r51     null:0  a0.2        0x22084500           {ExBSO,$5}
        send.ugm (8|M0)          null     r52     null:0  a0.2        0x22084500           {ExBSO,$6}
        send.ugm (8|M0)          null     r53     null:0  a0.2        0x22084500           {ExBSO,$7}
        send.ugm (8|M0)          null     r54     null:0  a0.2        0x22084500           {ExBSO,$8}
        send.ugm (8|M0)          null     r55     null:0  a0.2        0x22084500           {ExBSO,$9}
        send.ugm (8|M0)          null     r56     null:0  a0.2        0x22084500           {ExBSO,$10}
        send.ugm (8|M0)          null     r57     null:0  a0.2        0x22084500           {ExBSO,$11}
        send.ugm (8|M0)          null     r58     null:0  a0.2        0x22084500           {ExBSO,$12}
        send.ugm (8|M0)          null     r59     null:0  a0.2        0x22084500           {ExBSO,$13}
        send.ugm (8|M0)          null     r60     null:0  a0.2        0x22084500           {ExBSO,$14}
        send.ugm (8|M0)          null     r61     null:0  a0.2        0x22084500           {ExBSO,$15}
        send.ugm (8|M0)          null     r62     null:0  a0.0        0x22080500           {ExBSO,A@1,$0}
        send.ugm (8|M0)          null     r63     null:0  a0.0        0x22080500           {ExBSO,$1}
        send.ugm (8|M0)          null     r64     null:0  a0.0        0x22080500           {ExBSO,$2}
        send.ugm (8|M0)          null     r65     null:0  a0.0        0x22080500           {ExBSO,$3}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
// Each block accumulates both eight-row tiles. r106..113 and r98..105
// stay in token order through the final stores, including the low products.
L720:
(W)     shl (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    7:w               {Compacted,I@1}
        mov (8|M0)               r45.0<1>:d    r96.0<1;1,0>:d
(W)     mov (1|M0)               a0.2<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r3.3<1>:d     r78.3<0;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@3}
        add (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    2048:w
(W)     shl (1|M0)               r4.0<1>:d     r3.3<0;1,0>:d     2:w               {Compacted,I@2}
        send.ugm (8|M0)          r46      r45     null:0  a0.2        0x22804500           {ExBSO,A@2,$1} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     or (1|M0)                r15.0<1>:d    r4.0<0;1,0>:d     256:w               {Compacted}
(W)     add (1|M0)               r14.0<1>:ud   r5.0<0;1,0>:ud    0x80:uw              {F@1}
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r10      r14     null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               r16.0<1>:f    r15.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r34.0<1>:ud   r5.0<0;1,0>:ud    0x80:uw
(W)     add (1|M0)               r25.0<1>:ud   r16.0<0;1,0>:ud   0x80:uw              {F@1}
(W)     send.ugm (1|M0)          r17      r16     null:0  a0.0        0x2240E500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r21      r25     null:0  a0.0        0x2240E500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r43.0<1>:ud   r16.0<0;1,0>:ud   0x80:uw
        mov (8|M0)               r44.0<1>:d    r119.0<1;1,0>:d
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r78.4<0;1,0>:ud   0x38:uw
(W)     send.ugm (1|M0)          r26      r5      null:0  a0.0        0x2240E500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r30      r34     null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r35      r16     null:0  a0.0        0x2240E500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r39      r43     null:0  a0.0        0x2240E500           {ExBSO,A@3,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add (8|M0)               r44.0<1>:d    r2.4<0;1,0>:d     r44.0<1;1,0>:d   {Compacted,I@3}
        send.ugm (8|M0)          r54      r44     null:0  a0.0        0x22100B00           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r63.0<4>:ub   r46.1<4;1,0>:ub                  {$1.dst}
        mov (8|M0)               r66.0<4>:ub   r46.3<4;1,0>:ub
        mov (8|M0)               r68.0<4>:ub   r47.1<4;1,0>:ub
        mov (8|M0)               r71.0<4>:ub   r47.3<4;1,0>:ub
        mov (8|M0)               r73.0<4>:ub   r48.1<4;1,0>:ub
        mov (8|M0)               r76.0<4>:ub   r48.3<4;1,0>:ub
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r5.0<4>:ub    r49.1<4;1,0>:ub                  {$2.src}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r16.0<4>:ub   r49.3<4;1,0>:ub                  {$4.src}
        mov (8|M0)               r65.0<4>:ub   r46.2<4;1,0>:ub
        mov (8|M0)               r70.0<4>:ub   r47.2<4;1,0>:ub
        mov (8|M0)               r75.0<4>:ub   r48.2<4;1,0>:ub
        mov (8|M0)               r15.0<4>:ub   r49.2<4;1,0>:ub
        mov (8|M0)               r43.0<4>:ub   r52.3<4;1,0>:ub                  {$9.src}
        mov (8|M0)               r64.0<2>:hf   r63.0<4;1,0>:b
        mov (8|M0)               r67.0<2>:hf   r66.0<4;1,0>:b
        mov (8|M0)               r69.0<2>:hf   r68.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r72.0<2>:hf   r71.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r74.0<2>:hf   r73.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r4.0<2>:hf    r76.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r14.0<2>:hf   r5.0<4;1,0>:b                    {I@7}
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r25.0<2>:hf   r16.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r55.0<2>:hf   r46.0<4;1,0>:b
        mov (8|M0)               r57.0<2>:hf   r47.0<4;1,0>:b
        mov (8|M0)               r59.0<2>:hf   r48.0<4;1,0>:b
        mov (8|M0)               r61.0<2>:hf   r49.0<4;1,0>:b
        mov (8|M0)               r34.0<4>:ub   r52.2<4;1,0>:ub                  {$7.src}
        mov (8|M0)               r45.0<4>:ub   r53.1<4;1,0>:ub
        mov (8|M0)               r56.0<2>:hf   r65.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r58.0<2>:hf   r70.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r60.0<2>:hf   r75.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r62.0<2>:hf   r15.0<4;1,0>:b                   {I@4}
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r44.0<2>:hf   r43.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r71.0<4>:ub   r50.1<4;1,0>:ub
        mov (8|M0)               r55.1<2>:uw   r64.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r57.1<2>:uw   r69.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r59.1<2>:uw   r74.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r61.1<2>:uw   r14.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r56.1<2>:uw   r67.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r58.1<2>:uw   r72.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r60.1<2>:uw   r4.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r62.1<2>:uw   r25.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r63.0<2>:hf   r50.0<4;1,0>:b
        mov (8|M0)               r73.0<4>:ub   r50.2<4;1,0>:ub
        mov (8|M0)               r68.0<2>:hf   r34.0<4;1,0>:b
        mov (8|M0)               r74.0<4>:ub   r50.3<4;1,0>:ub
        mov (8|M0)               r72.0<2>:hf   r71.0<4;1,0>:b                   {A@5}
        mov (8|M0)               r68.1<2>:uw   r44.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r71.0<2>:hf   r45.0<4;1,0>:b
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        dpas.8x8 (8|M0)          r43:f         null:f            r55:hf            r6.0:hf          {$2}
        mov (8|M0)               r76.0<4>:ub   r51.1<4;1,0>:ub
        mov (8|M0)               r16.0<4>:ub   r52.1<4;1,0>:ub
        mov (8|M0)               r14.0<4>:ub   r51.3<4;1,0>:ub
        mov (8|M0)               r64.0<2>:hf   r73.0<4;1,0>:b
        mov (8|M0)               r73.0<4>:ub   r53.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r5.0<4>:ub    r51.2<4;1,0>:ub
        mov (8|M0)               r75.0<2>:hf   r74.0<4;1,0>:b
        mov (8|M0)               r63.1<2>:uw   r72.0<2;1,0>:uw
        mov (8|M0)               r4.0<2>:hf    r76.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r25.0<2>:hf   r16.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r15.0<2>:hf   r14.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r74.0<2>:hf   r73.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r72.0<4>:ub   r53.2<4;1,0>:ub
        mov (8|M0)               r65.0<2>:hf   r51.0<4;1,0>:b
        mov (8|M0)               r69.0<2>:hf   r53.0<4;1,0>:b
        mov (8|M0)               r67.0<2>:hf   r52.0<4;1,0>:b
        mov (8|M0)               r66.0<2>:hf   r5.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r64.1<2>:uw   r75.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r65.1<2>:uw   r4.0<2;1,0>:uw                   {A@4}
        mov (8|M0)               r70.0<2>:hf   r72.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r69.1<2>:uw   r71.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r67.1<2>:uw   r25.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r66.1<2>:uw   r15.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r70.1<2>:uw   r74.0<2;1,0>:uw                  {F@1}
        add (8|M0)               r119.0<1>:d   r119.0<1;1,0>:d   128:w
        sync.nop                             null                             {Compacted,A@2}
        sync.allwr                           ($2,$5)
        dpas.8x8 (8|M0)          r43:f         r43:f             r63:hf            r17.0:hf         {$4}
        mov (8|M0)               r51.0<1>:uw   r54.0<2;1,0>:uw                  {$10.dst}
        mov (8|M0)               r54.0<1>:d    r97.0<1;1,0>:d
        mov (8|M0)               r53.0<1>:d    r120.0<1;1,0>:d
        mov (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:hf                  {A@1}
        add (8|M0)               r53.0<1>:d    r2.4<0;1,0>:d     r53.0<1;1,0>:d   {Compacted}
        sync.allwr                           ($4,$7)
        dpas.8x8 (8|M0)          r43:f         r43:f             r55:hf            r26.0:hf         {$6}
        sync.nop                             null                             {Compacted,$6.src}
        send.ugm (8|M0)          r55      r54     null:0  a0.2        0x22804500           {ExBSO,$11} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        sync.allwr                           ($6,$9)
        dpas.8x8 (8|M0)          r43:f         r43:f             r63:hf            r35.0:hf         {$8}
        sync.nop                             null                             {Compacted,$8.src}
        send.ugm (8|M0)          r63      r53     null:0  a0.0        0x22100B00           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc0.0<1;0>:f     r43.0<1>:f       {Compacted,$8.dst}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc0.0<1;0>:f     r45.0<1>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc0.0<1;0>:f     r47.0<1>:f       {Compacted}
        mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     acc0.0<1;0>:f     r48.0<1>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     acc0.0<1;0>:f     r49.0<1>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     acc0.0<1;0>:f     r50.0<1>:f       {Compacted}
        mov (8|M0)               r72.0<4>:ub   r55.1<4;1,0>:ub                  {$11.dst}
        mov (8|M0)               r75.0<4>:ub   r55.3<4;1,0>:ub
        mov (8|M0)               r4.0<4>:ub    r56.1<4;1,0>:ub
        mov (8|M0)               r15.0<4>:ub   r56.3<4;1,0>:ub
        mov (8|M0)               r25.0<4>:ub   r57.1<4;1,0>:ub
        mov (8|M0)               r44.0<4>:ub   r57.3<4;1,0>:ub                  {F@7}
        mov (8|M0)               r46.0<4>:ub   r58.1<4;1,0>:ub                  {F@5}
        mov (8|M0)               r49.0<4>:ub   r58.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r74.0<4>:ub   r55.2<4;1,0>:ub
        mov (8|M0)               r14.0<4>:ub   r56.2<4;1,0>:ub
        mov (8|M0)               r43.0<4>:ub   r57.2<4;1,0>:ub
        mov (8|M0)               r48.0<4>:ub   r58.2<4;1,0>:ub
        mov (8|M0)               r51.0<4>:ub   r59.1<4;1,0>:ub
        mov (8|M0)               r73.0<2>:hf   r72.0<4;1,0>:b
        mov (8|M0)               r76.0<2>:hf   r75.0<4;1,0>:b
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r16.0<2>:hf   r15.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r34.0<2>:hf   r25.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r45.0<2>:hf   r44.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r47.0<2>:hf   r46.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r50.0<2>:hf   r49.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r64.0<2>:hf   r55.0<4;1,0>:b
        mov (8|M0)               r66.0<2>:hf   r56.0<4;1,0>:b
        mov (8|M0)               r68.0<2>:hf   r57.0<4;1,0>:b
        mov (8|M0)               r70.0<2>:hf   r58.0<4;1,0>:b
        mov (8|M0)               r53.0<4>:ub   r59.2<4;1,0>:ub                  {$12.src}
        mov (8|M0)               r65.0<2>:hf   r74.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r67.0<2>:hf   r14.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r69.0<2>:hf   r43.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r71.0<2>:hf   r48.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r52.0<2>:hf   r51.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r64.1<2>:uw   r73.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r66.1<2>:uw   r5.0<2;1,0>:uw                   {F@7}
        mov (8|M0)               r68.1<2>:uw   r34.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r70.1<2>:uw   r47.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r65.1<2>:uw   r76.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r67.1<2>:uw   r16.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r69.1<2>:uw   r45.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r71.1<2>:uw   r50.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r54.0<4>:ub   r59.3<4;1,0>:ub
        mov (8|M0)               r75.0<4>:ub   r60.2<4;1,0>:ub
        mov (8|M0)               r15.0<4>:ub   r61.2<4;1,0>:ub
        mov (8|M0)               r49.0<2>:hf   r62.0<4;1,0>:b
        mov (8|M0)               r44.0<2>:hf   r53.0<4;1,0>:b
        mov (8|M0)               r43.0<2>:hf   r59.0<4;1,0>:b
        mov (8|M0)               r73.0<4>:ub   r60.1<4;1,0>:ub
        mov (8|M0)               r5.0<4>:ub    r61.1<4;1,0>:ub
        mov (8|M0)               r34.0<4>:ub   r62.1<4;1,0>:ub
        mov (8|M0)               r47.0<2>:hf   r61.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r76.0<4>:ub   r60.3<4;1,0>:ub
        mov (8|M0)               r16.0<4>:ub   r61.3<4;1,0>:ub
        mov (8|M0)               r45.0<2>:hf   r60.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r53.0<4>:ub   r62.3<4;1,0>:ub                  {F@4}
        mov (8|M0)               r43.1<2>:uw   r52.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r52.0<4>:ub   r62.2<4;1,0>:ub
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r55:f         null:f            r64:hf            r6.0:hf          {$13}
        mov (8|M0)               r72.0<2>:hf   r54.0<4;1,0>:b
        mov (8|M0)               r74.0<2>:hf   r73.0<4;1,0>:b
        mov (8|M0)               r14.0<2>:hf   r5.0<4;1,0>:b
        mov (8|M0)               r51.0<2>:hf   r34.0<4;1,0>:b
        mov (8|M0)               r4.0<2>:hf    r76.0<4;1,0>:b
        mov (8|M0)               r25.0<2>:hf   r16.0<4;1,0>:b
        mov (8|M0)               r54.0<2>:hf   r53.0<4;1,0>:b
        mov (8|M0)               r46.0<2>:hf   r75.0<4;1,0>:b
        mov (8|M0)               r48.0<2>:hf   r15.0<4;1,0>:b
        mov (8|M0)               r50.0<2>:hf   r52.0<4;1,0>:b
        mov (8|M0)               r44.1<2>:uw   r72.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r45.1<2>:uw   r74.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r47.1<2>:uw   r14.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r49.1<2>:uw   r51.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r46.1<2>:uw   r4.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r48.1<2>:uw   r25.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r50.1<2>:uw   r54.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r63.0<1>:uw   r63.0<2;1,0>:uw                  {$12.dst}
        sync.nop                             null                             {Compacted,A@2}
        dpas.8x8 (8|M0)          r55:f         r55:f             r43:hf            r17.0:hf         {$13}
        dpas.8x8 (8|M0)          r55:f         r55:f             r64:hf            r26.0:hf         {$13}
        mov (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:hf                  {I@1}
        dpas.8x8 (8|M0)          r55:f         r55:f             r43:hf            r35.0:hf         {$13}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc0.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r57.0<1>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     acc0.0<1;0>:f     r60.0<1>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc0.0<1;0>:f     r61.0<1>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc0.0<1;0>:f     r62.0<1>:f       {Compacted}
(W)     add (1|M0)               r78.4<1>:d    r78.4<0;1,0>:d    8:w
        add (8|M0)               r97.0<1>:d    r97.0<1;1,0>:d    2048:w
        add (8|M0)               r120.0<1>:d   r120.0<1;1,0>:d   128:w
        sync.nop                             null                             {I@1}
(W&f0.0) jmpi                                L720
// Part p writes its row of token t at 2048 * c + 256 * t + 32 * p in SLM (c: rows 0..7 or 8..15), one GRF a row. The eight parts of
// a token then lie side by side, and the thread that sums them reads them with one block message per c.
(W)     shl (1|M0) r2.0<1>:d r78.2<0;1,0>:d 5:w
(W)     or (1|M0) r4.0<1>:d r2.0<0;1,0>:d 0x10000000:d {I@1}
(W)     or (1|M0) r6.0<1>:d r2.0<0;1,0>:d 0x10000100:d
(W)     or (1|M0) r8.0<1>:d r2.0<0;1,0>:d 0x10000200:d
(W)     or (1|M0) r10.0<1>:d r2.0<0;1,0>:d 0x10000300:d
(W)     or (1|M0) r12.0<1>:d r2.0<0;1,0>:d 0x10000400:d
(W)     or (1|M0) r14.0<1>:d r2.0<0;1,0>:d 0x10000500:d
(W)     or (1|M0) r16.0<1>:d r2.0<0;1,0>:d 0x10000600:d
(W)     or (1|M0) r18.0<1>:d r2.0<0;1,0>:d 0x10000700:d
(W)     or (1|M0) r20.0<1>:d r2.0<0;1,0>:d 0x10000800:d
(W)     or (1|M0) r22.0<1>:d r2.0<0;1,0>:d 0x10000900:d
(W)     or (1|M0) r24.0<1>:d r2.0<0;1,0>:d 0x10000A00:d
(W)     or (1|M0) r26.0<1>:d r2.0<0;1,0>:d 0x10000B00:d
(W)     or (1|M0) r28.0<1>:d r2.0<0;1,0>:d 0x10000C00:d
(W)     or (1|M0) r30.0<1>:d r2.0<0;1,0>:d 0x10000D00:d
(W)     or (1|M0) r32.0<1>:d r2.0<0;1,0>:d 0x10000E00:d
(W)     or (1|M0) r34.0<1>:d r2.0<0;1,0>:d 0x10000F00:d
        sync.nop null {A@1}
(W)     send.slm (1|M0)          null     r4      r106:1    0x0            0x0200B704           {$14} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r6      r107:1    0x0            0x0200B704           {$15} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r8      r108:1    0x0            0x0200B704           {$0} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r10     r109:1   0x0            0x0200B704           {$1} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r12     r110:1   0x0            0x0200B704           {$2} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r14     r111:1   0x0            0x0200B704           {A@7,$3} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r16     r112:1   0x0            0x0200B704           {A@7,$4} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r18     r113:1   0x0            0x0200B704           {A@7,$5} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r20     r98:1   0x0            0x0200B704           {A@7,$6} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r22     r99:1   0x0            0x0200B704           {A@7,$7} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r24     r100:1   0x0            0x0200B704           {A@6,$8} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r26     r101:1   0x0            0x0200B704           {A@5,$9} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r28     r102:1   0x0            0x0200B704           {A@4,$10} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r30     r103:1   0x0            0x0200B704           {A@3,$11} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r32     r104:1   0x0            0x0200B704           {A@2,$12} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r34     r105:1   0x0            0x0200B704           {A@1,$13} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          r36      r77     null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r37.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r37.10<1>:ub  r77.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r36.0<1;1,0>:ud                  {$14.dst}
(W)     send.gtwy (1|M0)         null     r37     null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
// This thread sums the parts of token p in the order 0..7, both groups of eight rows side by side.
(W)     shl (1|M0) r40.0<1>:d r78.2<0;1,0>:d 8:w
(W)     or (1|M0) r41.0<1>:d r40.0<0;1,0>:d 0x10000000:d {I@1}
(W)     or (1|M0) r42.0<1>:d r40.0<0;1,0>:d 0x10000800:d {I@2}
(W)     send.slm (1|M0) r48 r41 null:0 0x0 0x0280F500 {A@1,$0}
(W)     send.slm (1|M0) r56 r42 null:0 0x0 0x0280F500 {A@1,$1}
// Output float 256 * tile + 32 * p + (first row & 16), in bytes, of beta (rows 0..31) or alpha.
(W)     shl (1|M0) r43.0<1>:d r78.0<0;1,0>:d 10:w
(W)     shl (1|M0) r43.1<1>:d r78.2<0;1,0>:d 7:w
(W)     and (1|M0) r43.2<1>:d r78.1<0;1,0>:d 16:w
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r78.1<0;1,0>:ud 0x20:uw
(W)     shl (1|M0) r43.2<1>:d r43.2<0;1,0>:d 2:w {I@2}
(W)     add3 (1|M0) r44.0<1>:d r43.0<0;0>:d r43.1<0;0>:d r43.2<0>:d {I@1}
(W&f1.0) sel (1|M0) r43.3<1>:ud r3.1<0;1,0>:ud r3.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.0<1>:ud r43.3<0;1,0>:ud {A@1}
        sync.allwr ($0,$1)
(W)     add (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r49.0<1;1,0>:f
(W)     add (8|M0) acc1.0<1>:f r56.0<1;1,0>:f r57.0<1;1,0>:f
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r50.0<1;1,0>:f
(W)     add (8|M0) acc1.0<1>:f acc1.0<1;1,0>:f r58.0<1;1,0>:f
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r51.0<1;1,0>:f
(W)     add (8|M0) acc1.0<1>:f acc1.0<1;1,0>:f r59.0<1;1,0>:f
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r52.0<1;1,0>:f
(W)     add (8|M0) acc1.0<1>:f acc1.0<1;1,0>:f r60.0<1;1,0>:f
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r53.0<1;1,0>:f
(W)     add (8|M0) acc1.0<1>:f acc1.0<1;1,0>:f r61.0<1;1,0>:f
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r54.0<1;1,0>:f
(W)     add (8|M0) acc1.0<1>:f acc1.0<1;1,0>:f r62.0<1;1,0>:f
(W)     add (8|M0) r64.0<1>:f acc0.0<1;1,0>:f r55.0<1;1,0>:f
(W)     add (8|M0) r65.0<1>:f acc1.0<1;1,0>:f r63.0<1;1,0>:f
(W)     send.ugm (1|M0) null r44 r64:2 a0.0 0x2200D504 {ExBSO,A@1,$2}
L6488:
(W)     mov (8|M0)               r127.0<1>:f   r77.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6512:
(W)     mov (16|M0)              null<1>:ud    0x25E5DF17:ud
(W)     mov (16|M0)              null<1>:ud    0xE15803A1:ud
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
