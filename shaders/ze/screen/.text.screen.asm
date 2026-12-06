// screen: 2-bit draft screen (port of shaders/qwen35_screen.comp; source shaders/ze/screen.cl). SIMD16 logical subgroup (two native SIMD8 halves), one lane per output row,
// 8 subgroups = 8 tiles of 16 rows per workgroup of 128. Arguments (cross-thread payload r1, 64-bit addresses): x r1.0, codes r1.2, steps r1.4, y r1.6 (each a dword pair; the loop copies them to r79.6, r79.2, r79.4), then k r2.0, n r2.1.
// Register map: r108 lane id (0..15), r110 row, r112 running sum (float), r114.0 blocks=k/32, r114.2 block counter b, r79.0 tile, r79.1 blocks,
// r26..r29 the lane's 8 code bytes (two dwords), r73 FP16 step pair word, r42 the four level bytes, r46 the integer dot, r56 dot as float.
// Prologue: read the per-thread payload (local ids, group ids) with one block load.

L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r78.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
// tile = group_id * 8 + subgroup id; row = tile * 16 + lane. Lanes whose row >= n skip to the exit.
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.2<1>:d     r78.1<0;1,0>:d    3:w               {A@1}
(W)     mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r79.0<1>:d    r78.8<0;1,0>:ub   r2.2<0;1,0>:d    {I@2}
(W)     add (8|M0)               r3.8<1>:w     r3.0<1;1,0>:w     8:w               {I@2}
(W)     shl (1|M0)               r4.0<1>:d     r79.0<0;1,0>:d    4:w               {Compacted,I@2}
        mov (16|M0)              r108.0<1>:d   r3.0<1;1,0>:uw                   {I@2}
        add (16|M0)              r110.0<1>:d   r4.0<0;1,0>:d     r108.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r110.0<1;1,0>:ud  r2.1<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L4016                  L4016                
// sum = 0 (rows past n never get here); r79.1 = blocks = k / 32; blocks == 0 jumps to the store with sum 0.
L240:
(W)     shr (1|M0)               r79.1<1>:ud   r2.0<0;1,0>:ud    5:w              
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r79.1<0;1,0>:d    0:w               {Compacted,I@1}
(~f0.0) goto (16|M0)                         L312                  L312                
L280:
        mov (16|M0)              r112.0<1>:ud  0x0:ud                             
        goto (16|M0)                         L312                  L3856                
L312:
        join (16|M0)                         L3856                                
// Loop setup: copy the 64-bit buffer addresses and the constant 0x01010101 (r114.1); r114.0 = tile * blocks via mul/mach (64-bit product).
L328:
(W)     mul (1|M0)               acc0.0<1>:d   r79.0<0;1,0>:d    r79.2<0;1,0>:uw  {Compacted}
        and (16|M0)   (eq)f1.1   null<1>:d     r108.0<1;1,0>:d   1:w              
        mov (16|M0)              r112.0<1>:f   0.0:f                               {Compacted,I@5}
(W)     mov (1|M0)               r79.2<1>:f    r1.2<0;1,0>:f                   
(W)     mov (1|M0)               r79.3<1>:f    r1.3<0;1,0>:f                    {Compacted}
// Per block b (loop top): at = (tile * blocks + b) * 16 + lane is the group index in the 16-row tile layout.
(W)     mov (1|M0)               r79.4<1>:f    r1.4<0;1,0>:f                   
(W)     mov (1|M0)               r79.5<1>:f    r1.5<0;1,0>:f                   
(W)     mov (1|M0)               r79.6<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r79.7<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r114.1<1>:f   0x1010101:f                              
(W)     mov (1|M0)               r114.2<1>:d   0:w                              
(W)     mach (1|M0)              r114.0<1>:d   r79.0<0;1,0>:d    r79.1<0;1,0>:d   {Compacted}
// Address of codes[at] (8 bytes: eight 2-bit code bytes) for each lane, then the load below.
L488:
(W)     add (1|M0)               r2.2<1>:d     r114.0<0;1,0>:d   r114.2<0;1,0>:d  {I@1}
(W)     shl (1|M0)               r32.0<1>:d    r114.2<0;1,0>:d   3:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.2<0;1,0>:d     4:w               {Compacted,I@2}
(W)     add (1|M0)               r35.0<1>:d    r79.1<0;1,0>:d    r32.0<0;1,0>:d   {Compacted,I@2}
        add (16|M0)              r4.0<1>:d     r3.0<0;1,0>:d     r108.0<1;1,0>:d  {Compacted,I@2}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     3:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r79.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        shr (16|M0)              r12.0<1>:ud   r4.0<1;1,0>:ud    29:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r79.2<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r24.0<1>:ud   r4.0<1;1,0>:ud    1:w              
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r19.1<2>:ud   r10.0<1;0>:ud     r12.0<1;0>:ud     r79.3<0>:ud      {A@4}
        add3 (8|M8)              r21.1<2>:ud   r18.0<1;0>:ud     r13.0<1;0>:ud     r79.3<0>:ud      {I@2}
        mov (8|M0)               r19.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M8)               r21.0<2>:d    r9.0<1;1,0>:d                   
        shl (16|M0)              r30.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted}
// send: each lane loads codes[at], a uint2 (two dwords = 16 weights each, 2 bits per weight).
        send.ugm (16|M0)         r26      r19     null:0  0x0            0x08401580           {A@2,$1} // wr:4+0, rd:4; load.ugm.d32x2.a64
        addc (8|M0)              r33.0<1>:ud   r30.0<1;1,0>:ud   r79.4<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     shl (1|M0)               r39.0<1>:d    r35.0<0;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r34.0<1>:ud   r31.0<1;1,0>:ud   r79.4<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r44.0<1>:ud   r35.0<0;1,0>:ud   30:w              
        mov (8|M8)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r43.0<1>:ud   r39.0<0;1,0>:ud   r79.6<0;1,0>:ud  {AccWrEn,I@5}
        shr (16|M0)              r24.0<1>:ud   r24.0<1;1,0>:ud   30:w              
(W)     mov (1|M0)               r46.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r48.0<2>:f    r43.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r47.0<1>:ud   r46.0<0;0>:ud     r44.0<0;0>:ud     r79.7<0>:ud      {I@1}
(W)     addc (1|M0)              r49.0<1>:ud   r43.0<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r48.1<2>:d    r47.0<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r51.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: scalar load of x[blocks + b*8 .. +3] (the int8 activation words of the block, 4 words = 16 values).
(W)     send.ugm (1|M0)          r50      r48     null:0  0x0            0x0210B580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r52.0<2>:f    r49.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r52.1<2>:ud   r51.0<0;1,0>:ud   r47.0<0;1,0>:ud  {Compacted,I@1}
(W)     addc (1|M0)              r54.0<1>:ud   r43.0<0;1,0>:ud   0x14:ud              {AccWrEn}
// send: scalar load of one more activation word (x[blocks + b*8 + 4]).
(W)     send.ugm (1|M0)          r53      r52     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add3 (8|M0)              r57.1<2>:ud   r38.0<1;0>:ud     r24.0<1;0>:ud     r79.5<0>:ud     
        add3 (8|M8)              r59.1<2>:ud   r42.0<1;0>:ud     r25.0<1;0>:ud     r79.5<0>:ud     
(W)     mov (1|M0)               r56.0<2>:f    r54.0<0;1,0>:f                   {Compacted,I@4}
(W)     add (1|M0)               r56.1<2>:ud   r55.0<0;1,0>:ud   r47.0<0;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r57.0<2>:d    r33.0<1;1,0>:d                  
        mov (8|M8)               r59.0<2>:d    r34.0<1;1,0>:d                  
// send: scalar load of three more activation words (x[blocks + b*8 + 5..7]).
(W)     send.ugm (1|M0)          r61      r56     null:0  0x0            0x0210A580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x3t.a64
// send: per-lane load of the FP16 step word steps[at/2] (two lanes share a word, the low or high half is picked below).
        send.ugm (16|M0)         r62      r57     null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     shl (1|M0)               r64.0<1>:d    r114.2<0;1,0>:d   2:w               {Compacted}
(W)     shr (1|M0)               r68.0<1>:ud   r114.2<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r65.0<1>:ud   r64.0<0;1,0>:ud   r79.6<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r114.2<1>:d   r114.2<0;1,0>:d   1:w              
(W)     mov (1|M0)               r70.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r72.0<2>:f    r65.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r72.1<2>:ud   r70.0<0;0>:ud     r68.0<0;0>:ud     r79.7<0>:ud      {I@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r114.2<0;1,0>:ud  r79.1<0;1,0>:ud 
// send: scalar load of the block's activation scale x[b] (float bits).
(W)     send.ugm (1|M0)          r73      r72     null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        not (16|M0)              r76.0<1>:d    r26.0<1;1,0>:d                   {$1.dst}
        shr (16|M0)              r76.0<1>:ud   r76.0<1;1,0>:ud   1:w               {I@1}
        shl (16|M0)              r80.0<1>:d    r26.0<1;1,0>:d    1:w               {Compacted}
// Unrolled over the 8 word pairs: levels = 0x01010101 | ((v & 0x01010101) << 1) | (((~v >> 1) & 0x01010101) * 252) turns each 2-bit code into the signed byte -3,-1,1,3;
// dp4a accumulates the dot of four level bytes with four activation bytes into r46 (exact integer arithmetic), the shifts v = codes >> (2*(i%4)) select the code plane.
        shr (16|M0)              r84.0<1>:ud   r26.0<1;1,0>:ud   3:w              
        and (16|M0)              r76.0<1>:d    r76.0<1;1,0>:d    16843009:d               {I@3}
        shr (16|M0)              r92.0<1>:ud   r26.0<1;1,0>:ud   1:w              
        shr (16|M0)              r96.0<1>:ud   r26.0<1;1,0>:ud   5:w              
        and (16|M0)              r80.0<1>:d    r80.0<1;1,0>:d    33686018:d               {I@5}
        bfn.0x78 (16|M0)         r88.0<1>:ud   r84.0<1;0>:ud     r114.1<0;0>:ud    r114.1<0>:ud     {I@5} // (~s0|~s1)^~s2
        mul (16|M0)              r76.0<1>:d    r76.0<1;1,0>:d    252:w               {Compacted,I@5}
        shr (16|M0)              r104.0<1>:ud  r26.0<1;1,0>:ud   7:w              
        not (16|M0)              r4.0<1>:d     r28.0<1;1,0>:d                  
        and (16|M0)              r92.0<1>:d    r92.0<1;1,0>:d    33686018:d               {I@7}
        bfn.0x78 (16|M0)         r100.0<1>:ud  r96.0<1;0>:ud     r114.1<0;0>:ud    r114.1<0>:ud     {I@7} // (~s0|~s1)^~s2
        mul (16|M0)              r88.0<1>:d    r88.0<1;1,0>:d    252:w               {Compacted,I@6}
        bfn.0xFE (16|M0)         r98.0<1>:ud   r80.0<1;0>:ud     r76.0<1;0>:ud     r114.1<0>:ud     {I@6} // s0|s1|s2
        and (16|M0)              r12.0<1>:d    r84.0<1;1,0>:d    33686018:d              
        bfn.0x78 (16|M0)         r16.0<1>:ud   r104.0<1;0>:ud    r114.1<0;0>:ud    r114.1<0>:ud     {I@7} // (~s0|~s1)^~s2
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    1:w               {I@7}
        mul (16|M0)              r100.0<1>:d   r100.0<1;1,0>:d   252:w               {Compacted,I@6}
        bfn.0xFE (16|M0)         r10.0<1>:ud   r92.0<1;0>:ud     r88.0<1;0>:ud     r114.1<0>:ud     {I@6} // s0|s1|s2
        shr (16|M0)              r6.0<1>:ud    r98.0<1;1,0>:ud   16:w               {I@6}
        shr (16|M0)              r8.0<1>:ud    r98.0<1;1,0>:ud   24:w              
        shl (16|M0)              r40.0<1>:d    r28.0<1;1,0>:d    1:w               {Compacted}
        shr (16|M0)              r44.0<1>:ud   r28.0<1;1,0>:ud   3:w              
        and (16|M0)              r34.0<1>:d    r96.0<1;1,0>:d    33686018:d              
        shr (16|M0)              r18.0<1>:ud   r98.0<1;1,0>:ud   8:w              
        mul (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    252:w               {Compacted,I@7}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     16843009:d               {I@7}
        bfn.0xFE (16|M0)         r32.0<1>:ud   r12.0<1;0>:ud     r100.0<1;0>:ud    r114.1<0>:ud     {I@7} // s0|s1|s2
        shr (16|M0)              r24.0<1>:ud   r10.0<1;1,0>:ud   16:w               {I@7}
        shr (16|M0)              r30.0<1>:ud   r10.0<1;1,0>:ud   24:w              
        mov (16|M0)              r20.0<4>:b    r6.0<1;1,0>:d                    {I@7}
        mov (16|M0)              r22.0<4>:b    r8.0<1;1,0>:d                    {I@7}
(W)     mov (1|M0)               r48.0<2>:b    r50.0<0;1,0>:b                   {$2.dst}
(W)     mov (1|M0)               r48.1<2>:b    r50.1<0;1,0>:b                  
(W)     mov (1|M0)               r48.2<2>:b    r50.2<0;1,0>:b                  
(W)     mov (1|M0)               r48.3<2>:b    r50.3<0;1,0>:b                  
        mov (16|M0)              r54.0<4>:b    r98.0<1;1,0>:d                  
        shr (16|M0)              r80.0<1>:ud   r28.0<1;1,0>:ud   1:w              
        shr (16|M0)              r84.0<1>:ud   r28.0<1;1,0>:ud   5:w              
        sync.nop                             null                             {Compacted,$5.src}
        shr (16|M0)              r56.0<1>:ud   r10.0<1;1,0>:ud   8:w               {$4.src}
        and (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    33686018:d              
        bfn.0x78 (16|M0)         r76.0<1>:ud   r44.0<1;0>:ud     r114.1<0;0>:ud    r114.1<0>:ud     // (~s0|~s1)^~s2
        bfn.0xFE (16|M0)         r70.0<1>:ud   r34.0<1;0>:ud     r16.0<1;0>:ud     r114.1<0>:ud     // s0|s1|s2
        mul (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     252:w               {Compacted}
        shr (16|M0)              r66.0<1>:ud   r32.0<1;1,0>:ud   16:w              
        shr (16|M0)              r68.0<1>:ud   r32.0<1;1,0>:ud   24:w              
        mov (16|M0)              r58.0<4>:b    r24.0<1;1,0>:d                  
        mov (16|M0)              r64.0<4>:b    r30.0<1;1,0>:d                  
        mov (16|M0)              r54.1<4>:b    r18.0<1;1,0>:d                  
        mov (16|M0)              r54.2<4>:b    r20.0<4;1,0>:b                  
        mov (16|M0)              r54.3<4>:b    r22.0<4;1,0>:b                  
(W)     mov (1|M0)               r88.0<2>:b    r50.4<0;1,0>:b                  
(W)     mov (1|M0)               r88.1<2>:b    r50.5<0;1,0>:b                  
(W)     mov (1|M0)               r88.2<2>:b    r50.6<0;1,0>:b                  
(W)     mov (1|M0)               r88.3<2>:b    r50.7<0;1,0>:b                  
        mov (16|M0)              r94.0<4>:b    r10.0<1;1,0>:d                  
        shr (16|M0)              r96.0<1>:ud   r32.0<1;1,0>:ud   8:w              
        shr (16|M0)              r8.0<1>:ud    r28.0<1;1,0>:ud   7:w              
        and (16|M0)              r80.0<1>:d    r80.0<1;1,0>:d    33686018:d              
        mul (16|M0)              r76.0<1>:d    r76.0<1;1,0>:d    252:w               {Compacted}
        shr (16|M0)              r102.0<1>:ud  r70.0<1;1,0>:ud   16:w              
        shr (16|M0)              r104.0<1>:ud  r70.0<1;1,0>:ud   24:w              
        bfn.0xFE (16|M0)         r106.0<1>:ud  r40.0<1;0>:ud     r4.0<1;0>:ud      r114.1<0>:ud     // s0|s1|s2
        mov (16|M0)              r98.0<4>:b    r66.0<1;1,0>:d                  
        mov (16|M0)              r100.0<4>:b   r68.0<1;1,0>:d                  
        dp4a (16|M0)             r86.0<1>:d    0:w                r54.0<1;0>:d      r48.0<0>:d      
        mov (16|M0)              r94.1<4>:b    r56.0<1;1,0>:d                  
        bfn.0x78 (16|M0)         r4.0<1>:ud    r84.0<1;0>:ud     r114.1<0;0>:ud    r114.1<0>:ud     // (~s0|~s1)^~s2
        mov (16|M0)              r94.2<4>:b    r58.0<4;1,0>:b                  
        mov (16|M0)              r94.3<4>:b    r64.0<4;1,0>:b                  
(W)     mov (1|M0)               r12.0<2>:b    r50.8<0;1,0>:b                  
(W)     mov (1|M0)               r12.1<2>:b    r50.9<0;1,0>:b                  
(W)     mov (1|M0)               r12.2<2>:b    r50.10<0;1,0>:b                 
(W)     mov (1|M0)               r12.3<2>:b    r50.11<0;1,0>:b                 
        and (16|M0)              r34.0<1>:d    r44.0<1;1,0>:d    33686018:d              
(W)     shr (1|M0)               r30.0<1>:ud   r53.0<0;1,0>:ud   16:w               {$3.dst}
(W)     shr (1|M0)               r31.0<1>:ud   r53.0<0;1,0>:ud   24:w              
        mov (16|M0)              r18.0<4>:b    r32.0<1;1,0>:d                  
        shr (16|M0)              r20.0<1>:ud   r70.0<1;1,0>:ud   8:w              
        bfn.0x78 (16|M0)         r36.0<1>:ud   r8.0<1;0>:ud      r114.1<0;0>:ud    r114.1<0>:ud     // (~s0|~s1)^~s2
        mov (16|M0)              r22.0<4>:b    r102.0<1;1,0>:d                 
        mov (16|M0)              r24.0<4>:b    r104.0<1;1,0>:d                 
        shr (16|M0)              r26.0<1>:ud   r106.0<1;1,0>:ud  16:w              
        shr (16|M0)              r28.0<1>:ud   r106.0<1;1,0>:ud  24:w              
        mul (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     252:w               {Compacted}
        dp4a (16|M0)             r10.0<1>:d    r86.0<1;0>:d      r94.0<1;0>:d      r88.0<0>:d      
        mov (16|M0)              r18.1<4>:b    r96.0<1;1,0>:d                  
        bfn.0xFE (16|M0)         r32.0<1>:ud   r80.0<1;0>:ud     r76.0<1;0>:ud     r114.1<0>:ud     // s0|s1|s2
        mov (16|M0)              r18.2<4>:b    r98.0<4;1,0>:b                  
        mov (16|M0)              r18.3<4>:b    r100.0<4;1,0>:b                 
(W)     shr (1|M0)               r50.5<1>:ud   r53.0<0;1,0>:ud   8:w              
        and (16|M0)              r74.0<1>:d    r84.0<1;1,0>:d    33686018:d              
        mov (16|M0)              r46.0<4>:b    r70.0<1;1,0>:d                  
(W)     mov (1|M0)               r40.0<2>:b    r50.12<0;1,0>:b                 
(W)     mov (1|M0)               r40.1<2>:b    r50.13<0;1,0>:b                 
(W)     mov (1|M0)               r40.2<2>:b    r50.14<0;1,0>:b                 
(W)     mov (1|M0)               r40.3<2>:b    r50.15<0;1,0>:b                 
        shr (16|M0)              r48.0<1>:ud   r106.0<1;1,0>:ud  8:w              
(W)     mov (1|M0)               r56.0<4>:b    r30.0<0;1,0>:d                  
(W)     mov (1|M0)               r57.0<4>:b    r31.0<0;1,0>:d                  
        mul (16|M0)              r36.0<1>:d    r36.0<1;1,0>:d    252:w               {Compacted}
        mov (16|M0)              r51.0<4>:b    r26.0<1;1,0>:d                  
        mov (16|M0)              r54.0<4>:b    r28.0<1;1,0>:d                  
        bfn.0xFE (16|M0)         r66.0<1>:ud   r34.0<1;0>:ud     r4.0<1;0>:ud      r114.1<0>:ud     // s0|s1|s2
        shr (16|M0)              r58.0<1>:ud   r32.0<1;1,0>:ud   16:w              
        shr (16|M0)              r64.0<1>:ud   r32.0<1;1,0>:ud   24:w              
        dp4a (16|M0)             r38.0<1>:d    r10.0<1;0>:d      r18.0<1;0>:d      r12.0<0>:d      
        mov (16|M0)              r46.1<4>:b    r20.0<1;1,0>:d                  
        mov (16|M0)              r46.2<4>:b    r22.0<4;1,0>:b                  
        mov (16|M0)              r46.3<4>:b    r24.0<4;1,0>:b                  
        mov (16|M0)              r82.0<4>:b    r106.0<1;1,0>:d                 
(W)     mov (1|M0)               r84.0<4>:b    r53.0<0;1,0>:d                  
(W)     mov (1|M0)               r84.1<4>:b    r50.5<0;1,0>:d                  
        shr (16|M0)              r85.0<1>:ud   r32.0<1;1,0>:ud   8:w              
(W)     mov (1|M0)               r84.2<4>:b    r56.0<0;1,0>:b                  
(W)     mov (1|M0)               r84.3<4>:b    r57.0<0;1,0>:b                  
        bfn.0xFE (16|M0)         r95.0<1>:ud   r74.0<1;0>:ud     r36.0<1;0>:ud     r114.1<0>:ud     // s0|s1|s2
        shr (16|M0)              r91.0<1>:ud   r66.0<1;1,0>:ud   16:w              
        shr (16|M0)              r93.0<1>:ud   r66.0<1;1,0>:ud   24:w              
        mov (16|M0)              r87.0<4>:b    r58.0<1;1,0>:d                  
        mov (16|M0)              r89.0<4>:b    r64.0<1;1,0>:d                  
        dp4a (16|M0)             r76.0<1>:d    r38.0<1;0>:d      r46.0<1;0>:d      r40.0<0>:d      
        mov (16|M0)              r82.1<4>:b    r48.0<1;1,0>:d                  
        mov (16|M0)              r82.2<4>:b    r51.0<4;1,0>:b                  
        mov (16|M0)              r82.3<4>:b    r54.0<4;1,0>:b                  
        mov (16|M0)              r14.0<1>:uw   r62.1<2;1,0>:uw                  {$5.dst}
        mov (16|M0)              r13.0<1>:uw   r62.0<2;1,0>:uw                 
(W)     mov (1|M0)               r100.0<2>:b   r61.0<0;1,0>:b                   {$4.dst}
(W)     mov (1|M0)               r100.1<2>:b   r61.1<0;1,0>:b                  
(W)     mov (1|M0)               r100.2<2>:b   r61.2<0;1,0>:b                  
(W)     mov (1|M0)               r100.3<2>:b   r61.3<0;1,0>:b                  
        shr (16|M0)              r3.0<1>:ud    r66.0<1;1,0>:ud   8:w              
        mov (16|M0)              r106.0<4>:b   r32.0<1;1,0>:d                  
        shr (16|M0)              r9.0<1>:ud    r95.0<1;1,0>:ud   16:w              
        shr (16|M0)              r11.0<1>:ud   r95.0<1;1,0>:ud   24:w              
        mov (16|M0)              r5.0<4>:b     r91.0<1;1,0>:d                  
        mov (16|M0)              r7.0<4>:b     r93.0<1;1,0>:d                  
        dp4a (16|M0)             r97.0<1>:d    r76.0<1;0>:d      r82.0<1;0>:d      r84.0<0>:d      
        mov (16|M0)              r106.1<4>:b   r85.0<1;1,0>:d                  
        mov (16|M0)              r106.2<4>:b   r87.0<4;1,0>:b                  
        mov (16|M0)              r106.3<4>:b   r89.0<4;1,0>:b                  
(W)     mov (1|M0)               r17.0<2>:b    r61.4<0;1,0>:b                  
(W)     mov (1|M0)               r17.1<2>:b    r61.5<0;1,0>:b                  
(W)     mov (1|M0)               r17.2<2>:b    r61.6<0;1,0>:b                  
(W)     mov (1|M0)               r17.3<2>:b    r61.7<0;1,0>:b                  
        mov (16|M0)              r22.0<4>:b    r66.0<1;1,0>:d                  
        shr (16|M0)              r24.0<1>:ud   r95.0<1;1,0>:ud   8:w              
(f1.1)  sel (16|M0)              r26.0<1>:hf   r13.0<1;1,0>:hf   r14.0<1;1,0>:hf 
        mov (16|M0)              r27.0<4>:b    r9.0<1;1,0>:d                   
        mov (16|M0)              r29.0<4>:b    r11.0<1;1,0>:d                  
        dp4a (16|M0)             r15.0<1>:d    r97.0<1;0>:d      r106.0<1;0>:d     r100.0<0>:d      {I@7}
        mov (16|M0)              r22.1<4>:b    r3.0<1;1,0>:d                   
        mov (16|M0)              r22.2<4>:b    r5.0<4;1,0>:b                   
        mov (16|M0)              r22.3<4>:b    r7.0<4;1,0>:b                   
(W)     mov (1|M0)               r36.0<2>:b    r61.8<0;1,0>:b                  
(W)     mov (1|M0)               r36.1<2>:b    r61.9<0;1,0>:b                  
(W)     mov (1|M0)               r36.2<2>:b    r61.10<0;1,0>:b                 
(W)     mov (1|M0)               r36.3<2>:b    r61.11<0;1,0>:b                 
        mov (16|M0)              r42.0<4>:b    r95.0<1;1,0>:d                  
        mov (8|M0)               r33.0<1>:f    r26.0<1;1,0>:hf                  {F@1}
        mov (8|M8)               r34.0<1>:f    r26.8<1;1,0>:hf                 
        dp4a (16|M0)             r31.0<1>:d    r15.0<1;0>:d      r22.0<1;0>:d      r17.0<0>:d       {I@6}
        mov (16|M0)              r42.1<4>:b    r24.0<1;1,0>:d                  
        mov (16|M0)              r42.2<4>:b    r27.0<4;1,0>:b                  
        mov (16|M0)              r42.3<4>:b    r29.0<4;1,0>:b                  
        mul (16|M0)              acc0.0<1>:f   r33.0<1;1,0>:f    0.5:f               {Compacted,F@1}
        dp4a (16|M0)             r46.0<1>:d    r31.0<1;0>:d      r42.0<1;0>:d      r36.0<0>:d       {I@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r73.0<0;1,0>:f   {Compacted,$6.dst}
        mov (16|M0)              r56.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@1}
(W)     mov (1|M0)               r50.4<1>:d    r53.0<0;1,0>:d                  
// sum = fma(float(dots), 0.5 * step * scale_b, sum): acc0 = step * 0.5 then * scale; the mad adds float(dots) * acc0 to the running sum in block order.
        mad (16|M0)              r112.0<1>:f   r112.0<1;0>:f     acc0.0<1;0>:f     r56.0<1>:f       {Compacted,F@1}
// Loop back while b < blocks.
(f1.0)  goto.b (16|M0)                       L3856                  L488                
L3856:
        join (16|M0)                         L4016                                
// Store y[row] = sum (per-lane 4-byte store at y + 4*row).
L3872:
        shl (16|M0)              r3.0<1>:d     r110.0<1;1,0>:d   2:w               {Compacted}
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r6.0<1>:ud    r110.0<1;1,0>:ud  30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r4.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r6.0<1;0>:ud      r1.7<0>:ud       {I@2}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r15.0<1;0>:ud     r7.0<1;0>:ud      r1.7<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (16|M0)         null     r11     r112:2  0x0            0x08000584           {A@1,$7} // wr:4+2, rd:0; store.ugm.d32.a64
// Exit: end of thread.
L4016:
        join (16|M0)                         L4032                                
L4032:
(W)     mov (8|M0)               r127.0<1>:f   r78.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4056:
(W)     mov (16|M0)              null<1>:ud    0x9DB90F02:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC58EC158:ud                             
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
