// q8_xmx: int8 matmul on the matrix engine (port of shaders/qwen35_q8_xmx.comp; source shaders/ze/q8_xmx.cl). Native SIMD8: (8|M0) throughout.
// Stateful addressing (`ocloc compile` without -cl-intel-greater-than-4GB-buffer-required): sends use surface-relative 32-bit offsets (a0.0 {ExBSO}).
// One subgroup owns 16 weight rows (two column tiles of 8; lane = output column) and 16 tokens (two token tiles of 8). Group = 8 subgroups = 128 rows; grid (token tiles of 16, n / 128).
// dpas.8x8 (8|M0) rD:d, null, rB:b, rA:b computes C[8 tokens][8 columns] += A[8 x 32 int8] * B[32 x 8 int8] exactly in 32-bit integers:
// B (per lane, 8 dwords) is that lane's weight row bytes for one 32-byte block, A (8 registers, component r = token r) holds word l of token r's row in lane l.
// Both column tiles of a token tile reuse one A tile. After each dpas the int results are converted to float and added with fma: sums[i] += float(p[i]) * (token scale[i] * weight scale).
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction; `sync.allwr`/`sync.allrd` wait for outstanding loads/stores.
//
// Arguments (inferred from use): words*, weights*, scales*, y*, step*, m, k, n. Rows >= n or token tiles past the live token count are skipped (uniform per subgroup).
// Block loop (g += 2 blocks = 64 bytes of k): one scale dword holds the two half scales of a row's two blocks; per block u, B tiles for the two column tiles,
// then per token tile t: the A tile (eight dword loads, one per token row), the 8 token scales (one block load), the dpas per column tile and the fma epilogue.
// The 32 float accumulators live in r82.. (16 tokens x 2 column tiles, one register of 8 columns each). Finally y[(token+i)*n + row] is stored per accumulator.

// Prologue (compiler boilerplate): read the per-thread and cross-thread payload with block reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r80.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    4:w                              
(W)     shl (1|M0)               r116.2<1>:d   r80.1<0;1,0>:d    4:w               {I@4}
(W)     shl (1|M0)               r2.0<1>:d     r80.6<0;1,0>:d    7:w               {Compacted}
// load step[1] (live token count)
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x22108500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r2.1<1>:d     r80.8<0;1,0>:ub   4:w              
(W)     add (1|M0)               r116.3<1>:d   r2.0<0;1,0>:d     r2.1<0;1,0>:d    {I@1}
(W)     sel (1|M0)    (lt)f0.0   r116.5<1>:ud  r2.2<0;1,0>:ud    r5.0<0;1,0>:ud   {$1.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r116.2<0;1,0>:ud  r116.5<0;1,0>:ud {I@1}
(W&f1.0) cmp (8|M0)   (lt)f1.0   null<1>:ud    r116.3<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L11424                  L11424                
L280:
(W)     shr (1|M0)               r116.6<1>:ud  r2.3<0;1,0>:ud    5:w              
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r116.6<0;1,0>:d   0:w               {I@2}
        mov (8|M0)               r115.0<1>:d   r4.0<1;1,0>:w                    {I@2}
        add (8|M0)               r114.0<1>:d   r116.3<0;1,0>:d   r115.0<1;1,0>:d  {Compacted,I@1}
(~f0.1) goto (8|M0)                          L768                  L768                
L368:
        mov (8|M0)               r113.0<1>:ud  0x0:ud                             
        mov (8|M0)               r112.0<1>:ud  0x0:ud                             
        mov (8|M0)               r111.0<1>:ud  0x0:ud                             
        mov (8|M0)               r110.0<1>:ud  0x0:ud                             
        mov (8|M0)               r109.0<1>:ud  0x0:ud                             
        mov (8|M0)               r108.0<1>:ud  0x0:ud                             
        mov (8|M0)               r107.0<1>:ud  0x0:ud                             
        mov (8|M0)               r106.0<1>:ud  0x0:ud                             
        mov (8|M0)               r105.0<1>:ud  0x0:ud                             
        mov (8|M0)               r104.0<1>:ud  0x0:ud                             
        mov (8|M0)               r103.0<1>:ud  0x0:ud                             
        mov (8|M0)               r102.0<1>:ud  0x0:ud                             
        mov (8|M0)               r101.0<1>:ud  0x0:ud                             
        mov (8|M0)               r100.0<1>:ud  0x0:ud                             
        mov (8|M0)               r99.0<1>:ud   0x0:ud                             
        mov (8|M0)               r98.0<1>:ud   0x0:ud                             
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L768                  L6144                
L768:
        join (8|M0)                          L6144                                
L784:
(W)     or (1|M0)                r4.1<1>:d     r116.3<0;1,0>:d   8:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r116.12<0;1,0>:uw
        add (8|M0)               r5.0<1>:d     r4.1<0;1,0>:d     r115.0<1;1,0>:d  {Compacted,I@2}
(W)     mach (1|M0)              r2.0<1>:d     r2.2<0;1,0>:d     r116.6<0;1,0>:d 
(W)     mul (8|M0)               acc0.0<1>:d   r114.0<1;1,0>:d   r116.12<0;1,0>:uw {Compacted}
(W)     shr (1|M0)               r3.2<1>:ud    r2.3<0;1,0>:ud    1:w              
        mach (8|M0)              r125.0<1>:d   r114.0<1;1,0>:d   r116.6<0;1,0>:d  {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:d     r116.12<0;1,0>:uw {Compacted,I@5}
(W)     shr (1|M0)               r2.1<1>:ud    r2.3<0;1,0>:ud    2:w              
        mach (8|M0)              r124.0<1>:d   r5.0<1;1,0>:d     r116.6<0;1,0>:d  {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r114.0<1;1,0>:d   r2.6<0;1,0>:uw   {Compacted}
(W)     and (1|M0)               r4.0<1>:d     r3.2<0;1,0>:d     2147483646:d               {I@6}
        mach (8|M0)              r81.0<1>:d    r114.0<1;1,0>:d   r2.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r3.2<1>:d     r116.2<0;1,0>:d   8:w              
(W)     mul (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:d     r2.6<0;1,0>:uw   {Compacted}
        mach (8|M0)              r123.0<1>:d   r5.0<1;1,0>:d     r2.3<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r116.2<0;1,0>:d   r2.2<0;1,0>:uw   {I@7}
(W)     mach (1|M0)              r6.0<1>:d     r116.2<0;1,0>:d   r2.1<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.2<0;1,0>:d     r2.2<0;1,0>:uw   {I@5}
(W)     mach (1|M0)              r7.0<1>:d     r3.2<0;1,0>:d     r2.1<0;1,0>:d   
(W)     and (1|M0)               r116.4<1>:d   r2.3<0;1,0>:d     -4:w              
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r115.0<1;0>:d     r6.0<0>:d        {I@4}
        add3 (8|M0)              acc2.0<1>:d   r2.0<0;0>:d       r115.0<1;0>:d     r7.0<0>:d        {I@3}
        shl (8|M0)               r122.0<1>:d   acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r9.0<1>:d     acc0.0<1;1,0>:d   r4.0<0;1,0>:d   
        shl (8|M0)               r119.0<1>:d   acc2.0<1;1,0>:d   2:w              
        add (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   r4.0<0;1,0>:d   
        add (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   r116.4<0;1,0>:d  {I@7}
        add (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   r116.4<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r116.2<0;1,0>:ud  r2.2<0;1,0>:ud  
        mov (8|M0)               r78.0<1>:f    r116.0<0;1,0>:f                  {Compacted}
        mov (8|M0)               r79.0<1>:f    r116.1<0;1,0>:f                  {Compacted}
        mov (8|M0)               r54.0<1>:f    r40.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r55.0<1>:d    r40.1<0;1,0>:d                  
        mov (8|M0)               r56.0<1>:d    r40.2<0;1,0>:d                  
        mov (8|M0)               r57.0<1>:d    r40.3<0;1,0>:d                  
        mov (8|M0)               r58.0<1>:d    r40.4<0;1,0>:d                  
        mov (8|M0)               r59.0<1>:d    r40.5<0;1,0>:d                  
        mov (8|M0)               r60.0<1>:d    r40.6<0;1,0>:d                  
        mov (8|M0)               r61.0<1>:d    r40.7<0;1,0>:d                  
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.1<0;1,0>:ud    r2.4<0;1,0>:ud  
(W)     mul (1|M0)               r3.4<1>:d     r2.1<0;1,0>:d     12:w              
(W)     mul (1|M0)               r3.3<1>:d     r2.1<0;1,0>:d     20:w              
(W)     mul (1|M0)               r3.1<1>:d     r2.1<0;1,0>:d     28:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.2<0;1,0>:ud    r2.2<0;1,0>:ud  
        shl (8|M0)               r121.0<1>:d   r9.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r118.0<1>:d   r6.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r120.0<1>:d   acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r117.0<1>:d   acc2.0<1;1,0>:d   2:w              
(W)     mov (1|M0)               r116.1<1>:d   0:w                              
(W)     mul (1|M0)               r3.2<1>:d     r2.1<0;1,0>:d     24:w              
// Block loop head: scale pair loads for the two column tiles, then per u the B tile loads (8 dwords per lane) for each column tile.
L1736:
        add (8|M0)               acc0.0<1>:d   r125.0<1;1,0>:d   r116.1<0;1,0>:d  {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($2,$3)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   1:w               {$5.src}
(W)     or (1|M0)                r116.0<1>:d   r116.1<0;1,0>:d   1:w               {Compacted}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     -4:w               {Compacted,I@2}
(W)     shl (2|M0)               r22.0<1>:d    r116.0<1;1,0>:d   5:w               {Compacted,I@2}
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r9.0<1>:uw    r5.0<2;1,0>:uw                   {$6.dst}
        mov (8|M0)               r24.0<1>:uw   r5.1<2;1,0>:uw                  
(~f1.0) goto (8|M0)                          L2096                  L2096                
L1888:
        add (8|M0)               acc0.0<1>:d   r124.0<1;1,0>:d   r116.1<0;1,0>:d 
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   1:w              
        add (8|M0)               acc0.0<1>:d   r123.0<1;1,0>:d   r22.1<0;1,0>:d   {I@7}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     -4:w               {Compacted,I@2}
        and (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   -4:w               {$4.src}
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
// B tile: this lane's 32 weight bytes of the block (8 dwords per lane, into 8 registers)
        send.ugm (8|M0)          r54      r8      null:0  a0.0        0x22804500           {ExBSO,A@2,$4} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        mov (8|M0)               r6.0<1>:uw    r5.0<2;1,0>:uw                   {$7.dst}
        mov (8|M0)               r7.0<1>:uw    r5.1<2;1,0>:uw                  
        mov (8|M0)               r78.0<1>:f    r6.0<1;1,0>:hf                   {I@2}
        mov (8|M0)               r79.0<1>:f    r7.0<1;1,0>:hf                   {I@1}
L2096:
        join (8|M0)                          L6144                                
L2112:
        add (8|M0)               acc0.0<1>:d   r81.0<1;1,0>:d    r22.1<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        and (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   -4:w              
(W)     mul (1|M0)               acc0.0<1>:d   r116.1<0;1,0>:d   r2.4<0;1,0>:uw  
(W)     shl (1|M0)               r3.5<1>:d     r116.1<0;1,0>:d   5:w              
// B tile: this lane's 32 weight bytes of the block (8 dwords per lane, into 8 registers)
        send.ugm (8|M0)          r70      r4      null:0  a0.0        0x22804500           {ExBSO,A@3,$5} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        mov (8|M0)               r126.0<1>:f   r9.0<1;1,0>:hf                  
(W)     mach (1|M0)              r23.0<1>:d    r116.1<0;1,0>:d   r2.2<0;1,0>:d   
(~f0.1) goto (8|M0)                          L3056                  L3056                
L2256:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r4.0<1>:d     r122.0<1;1,0>:d   r3.5<0;1,0>:d    {Compacted,I@4}
        add3 (8|M0)              r5.0<1>:d     r122.0<1;0>:d     r3.5<0;0>:d       r116.4<0>:d     
        add (8|M0)               r6.0<1>:d     r121.0<1;1,0>:d   r3.5<0;1,0>:d    {Compacted,F@3}
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r38      r4      null:0  a0.0        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r7.0<1>:d     r122.0<1;0>:d     r3.5<0;0>:d       r3.4<0>:d        {F@2}
        add (8|M0)               r8.0<1>:d     r120.0<1;1,0>:d   r3.5<0;1,0>:d    {Compacted,$4.src}
        add3 (8|M0)              r9.0<1>:d     r122.0<1;0>:d     r3.5<0;0>:d       r3.3<0>:d        {F@1}
        add3 (8|M0)              r10.0<1>:d    r122.0<1;0>:d     r3.5<0;0>:d       r3.2<0>:d       
        add3 (8|M0)              r4.0<1>:d     r122.0<1;0>:d     r3.5<0;0>:d       r3.1<0>:d        {$8.src}
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r39      r5      null:0  a0.0        0x22100500           {ExBSO,A@7,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r40      r6      null:0  a0.0        0x22100500           {ExBSO,A@6,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r41      r7      null:0  a0.0        0x22100500           {ExBSO,A@5,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r42      r8      null:0  a0.0        0x22100500           {ExBSO,A@4,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r43      r9      null:0  a0.0        0x22100500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r44      r10     null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r45      r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     add (1|M0)               r2.0<1>:d     r23.0<0;1,0>:d    r116.2<0;1,0>:d  {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r5.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@1}
        sync.nop                             null                             {Compacted,$10.src}
// the 8 token scales of this tile: words[(g+u)*m + base .. +8] as one block load
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2210C500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.allwr                           ($8,$9,$10,$11,$12,$13,$14,$15)                
        sync.nop                             null                             {Compacted,$2.src}
// matrix multiply: C(8 tokens x 8 columns) = A * B in integers
        dpas.8x8 (8|M0)          r11:d         null:d            r70:b             r38.0:b          {$5}
(W)     mov (8|M0)               r25.0<1>:ud   r6.0<1;1,0>:ud                   {$0.dst}
        mul (8|M0)               acc0.0<1>:f   r25.0<0;1,0>:f    r126.0<1;1,0>:f  {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r25.1<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r25.2<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r5.0<1>:f     r25.3<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r7.0<1>:f     r11.0<1;1,0>:d                   {Compacted,$5.dst}
        mov (8|M0)               r9.0<1>:f     r12.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r10.0<1>:f    r13.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r25.4<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r20.0<1>:f    r14.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r6.0<1>:f     r15.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted,F@6}
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      acc1.0<1;0>:f     r9.0<1>:f        {Compacted,F@6}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      acc2.0<1;0>:f     r10.0<1>:f       {Compacted,F@6}
        mov (8|M0)               r7.0<1>:f     r16.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r25.5<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r9.0<1>:f     r17.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r25.6<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r4.0<1>:f     r18.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r25.7<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r5.0<1;0>:f       r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc3.0<1;0>:f     r6.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc1.0<1;0>:f     r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc2.0<1;0>:f     r4.0<1>:f        {Compacted,F@6}
(~f1.0) goto (8|M0)                          L3056                  L3056                
L2832:
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$4.dst}
// matrix multiply: C(8 tokens x 8 columns) = A * B in integers
        dpas.8x8 (8|M0)          r4:d          null:d            r54:b             r38.0:b          {$3}
        mul (8|M0)               acc0.0<1>:f   r25.0<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r25.1<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r25.2<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r25.3<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r21.0<1>:f    r25.4<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r12.0<1>:f    r4.0<1;1,0>:d                    {Compacted,$3.dst}
        mov (8|M0)               r14.0<1>:f    r5.0<1;1,0>:d                    {Compacted}
        mov (8|M0)               r16.0<1>:f    r6.0<1;1,0>:d                    {Compacted}
        mov (8|M0)               r18.0<1>:f    r7.0<1;1,0>:d                    {Compacted}
        mov (8|M0)               r20.0<1>:f    r8.0<1;1,0>:d                    {Compacted}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc1.0<1;0>:f     r14.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f       {Compacted,F@5}
        mov (8|M0)               r12.0<1>:f    r9.0<1;1,0>:d                    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r25.5<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r14.0<1>:f    r10.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r25.6<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r16.0<1>:f    r11.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r25.7<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     acc3.0<1;0>:f     r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r21.0<1;0>:f      r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc1.0<1;0>:f     r14.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f       {Compacted,F@6}
L3056:
        join (8|M0)                          L6144                                
L3072:
(f1.1)  goto (8|M0)                          L3200                  L3200                
L3088:
        add (8|M0)               acc0.0<1>:d   r81.0<1;1,0>:d    r22.0<0;1,0>:d   {A@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        and (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   -4:w               {$5.src}
// B tile: this lane's 32 weight bytes of the block (8 dwords per lane, into 8 registers)
        send.ugm (8|M0)          r62      r4      null:0  a0.0        0x22804500           {ExBSO,A@1,$2} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L3200                  L4216                
L3168:
(W)     mov (1|M0)               r3.6<1>:d     r116.0<0;1,0>:d                 
        goto (8|M0)                          L3200                  L4328                
L3200:
        join (8|M0)                          L4216                                
L3216:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M0)               r4.0<1>:d     r119.0<1;1,0>:d   r3.5<0;1,0>:d    {Compacted,$5.src}
        add3 (8|M0)              r5.0<1>:d     r119.0<1;0>:d     r3.5<0;0>:d       r116.4<0>:d     
        add (8|M0)               r6.0<1>:d     r118.0<1;1,0>:d   r3.5<0;1,0>:d    {Compacted}
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r46      r4      null:0  a0.0        0x22100500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r7.0<1>:d     r119.0<1;0>:d     r3.5<0;0>:d       r3.4<0>:d       
        add (8|M0)               r8.0<1>:d     r117.0<1;1,0>:d   r3.5<0;1,0>:d    {Compacted,$4.src}
        add3 (8|M0)              r9.0<1>:d     r119.0<1;0>:d     r3.5<0;0>:d       r3.3<0>:d       
        add3 (8|M0)              r10.0<1>:d    r119.0<1;0>:d     r3.5<0;0>:d       r3.2<0>:d       
        add3 (8|M0)              r4.0<1>:d     r119.0<1;0>:d     r3.5<0;0>:d       r3.1<0>:d        {$1.src}
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r47      r5      null:0  a0.0        0x22100500           {ExBSO,A@7,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r48      r6      null:0  a0.0        0x22100500           {ExBSO,A@6,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r49      r7      null:0  a0.0        0x22100500           {ExBSO,A@5,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r50      r8      null:0  a0.0        0x22100500           {ExBSO,A@4,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r51      r9      null:0  a0.0        0x22100500           {ExBSO,A@3,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r52      r10     null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r53      r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     add3 (1|M0)              r2.0<1>:d     r23.0<0;0>:d      r116.2<0;0>:d     8:w              
        sync.nop                             null                             {Compacted,$6.src}
(W)     shl (1|M0)               r5.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@1}
        sync.nop                             null                             {Compacted,$7.src}
// the 8 token scales of this tile: words[(g+u)*m + base .. +8] as one block load
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2210C500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,F@1}
        sync.allwr                           ($5,$6,$7,$8,$9,$10,$11,$12)                
// matrix multiply: C(8 tokens x 8 columns) = A * B in integers
        dpas.8x8 (8|M0)          r11:d         null:d            r70:b             r46.0:b          {$1}
(W)     mov (8|M0)               r39.0<1>:ud   r6.0<1;1,0>:ud                   {$13.dst}
        mul (8|M0)               acc0.0<1>:f   r39.0<0;1,0>:f    r126.0<1;1,0>:f  {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r39.1<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r39.2<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r5.0<1>:f     r39.3<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r7.0<1>:f     r11.0<1;1,0>:d                   {Compacted,$1.dst}
        mov (8|M0)               r9.0<1>:f     r12.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r10.0<1>:f    r13.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r39.4<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r20.0<1>:f    r14.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r6.0<1>:f     r15.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted,F@6}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r9.0<1>:f        {Compacted,F@6}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc2.0<1;0>:f     r10.0<1>:f       {Compacted,F@6}
        mov (8|M0)               r7.0<1>:f     r16.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r39.5<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r9.0<1>:f     r17.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r39.6<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r4.0<1>:f     r18.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r39.7<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r5.0<1;0>:f       r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc3.0<1;0>:f     r6.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc1.0<1;0>:f     r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc2.0<1;0>:f     r4.0<1>:f        {Compacted,F@6}
(f1.0)  goto (8|M0)                          L3912                  L3912                
L3800:
(W)     or (1|M0)                r2.0<1>:d     r116.1<0;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     5:w               {Compacted,I@2}
(W)     mov (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d                   
        add (8|M0)               acc0.0<1>:d   r81.0<1;1,0>:d    r2.1<0;1,0>:d    {A@2}
        and (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   -4:w               {F@1}
// B tile: this lane's 32 weight bytes of the block (8 dwords per lane, into 8 registers)
        send.ugm (8|M0)          r62      r4      null:0  a0.0        0x22804500           {ExBSO,A@1,$2} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        goto (8|M0)                          L3912                  L4328                
L3912:
        join (8|M0)                          L4216                                
L3928:
        sync.nop                             null                             {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$2.src}
// matrix multiply: C(8 tokens x 8 columns) = A * B in integers
        dpas.8x8 (8|M0)          r4:d          null:d            r54:b             r46.0:b          {$3}
        mul (8|M0)               acc0.0<1>:f   r39.3<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r13.0<1>:f    r39.0<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r39.1<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r39.2<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        mul (8|M0)               r21.0<1>:f    r39.4<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r18.0<1>:f    r7.0<1;1,0>:d                    {Compacted,$3.dst}
        mov (8|M0)               r12.0<1>:f    r4.0<1;1,0>:d                    {Compacted}
        mov (8|M0)               r14.0<1>:f    r5.0<1;1,0>:d                    {Compacted}
        mov (8|M0)               r16.0<1>:f    r6.0<1;1,0>:d                    {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r18.0<1>:f       {Compacted,F@4}
        add (8|M0)               acc0.0<1>:d   r81.0<1;1,0>:d    r22.0<0;1,0>:d   {F@1}
        mov (8|M0)               r20.0<1>:f    r8.0<1;1,0>:d                    {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r13.0<1;0>:f      r12.0<1>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc2.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc3.0<1;0>:f     r16.0<1>:f       {Compacted}
        and (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   -4:w              
        mov (8|M0)               r12.0<1>:f    r9.0<1;1,0>:d                    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r39.5<0;1,0>:f    r78.0<1;1,0>:f   {Compacted,A@1}
        mov (8|M0)               r14.0<1>:f    r10.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r39.6<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r16.0<1>:f    r11.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r39.7<0;1,0>:f    r78.0<1;1,0>:f   {Compacted}
// B tile: this lane's 32 weight bytes of the block (8 dwords per lane, into 8 registers)
        send.ugm (8|M0)          r62      r18     null:0  a0.0        0x22804500           {ExBSO,$2} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r21.0<1;0>:f      r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     acc1.0<1;0>:f     r14.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f       {Compacted,F@5}
L4216:
        join (8|M0)                          L4328                                
L4232:
        add (8|M0)               acc0.0<1>:d   r123.0<1;1,0>:d   r22.0<0;1,0>:d   {A@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.src}
        and (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   -4:w               {$5.src}
(W)     mov (1|M0)               r3.6<1>:d     r116.0<0;1,0>:d                 
        sync.nop                             null                             {Compacted,$4.dst}
// B tile: this lane's 32 weight bytes of the block (8 dwords per lane, into 8 registers)
        send.ugm (8|M0)          r54      r4      null:0  a0.0        0x22804500           {ExBSO,A@2,$3} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
L4328:
        join (8|M0)                          L6144                                
L4344:
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r2.4<0;1,0>:uw   {I@2}
(W)     shl (1|M0)               r3.5<1>:d     r3.6<0;1,0>:d     5:w              
        mov (8|M0)               r38.0<1>:f    r24.0<1;1,0>:hf                 
(W)     mach (1|M0)              r39.0<1>:d    r3.6<0;1,0>:d     r2.2<0;1,0>:d   
(~f0.1) goto (8|M0)                          L5232                  L5232                
L4424:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        sync.allrd                           ($2,$3,$5)                
        add (8|M0)               r4.0<1>:d     r122.0<1;1,0>:d   r3.5<0;1,0>:d    {Compacted,I@4}
        add3 (8|M0)              r5.0<1>:d     r122.0<1;0>:d     r3.5<0;0>:d       r116.4<0>:d     
        add (8|M0)               r6.0<1>:d     r121.0<1;1,0>:d   r3.5<0;1,0>:d    {Compacted}
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r30      r4      null:0  a0.0        0x22100500           {ExBSO,A@3,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r7.0<1>:d     r122.0<1;0>:d     r3.5<0;0>:d       r3.4<0>:d       
        add (8|M0)               r8.0<1>:d     r120.0<1;1,0>:d   r3.5<0;1,0>:d    {Compacted,$4.src}
        add3 (8|M0)              r9.0<1>:d     r122.0<1;0>:d     r3.5<0;0>:d       r3.3<0>:d       
        add3 (8|M0)              r10.0<1>:d    r122.0<1;0>:d     r3.5<0;0>:d       r3.2<0>:d       
        add3 (8|M0)              r4.0<1>:d     r122.0<1;0>:d     r3.5<0;0>:d       r3.1<0>:d        {$14.src}
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r31      r5      null:0  a0.0        0x22100500           {ExBSO,A@7,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r32      r6      null:0  a0.0        0x22100500           {ExBSO,A@6,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r33      r7      null:0  a0.0        0x22100500           {ExBSO,A@5,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r34      r8      null:0  a0.0        0x22100500           {ExBSO,A@4,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r35      r9      null:0  a0.0        0x22100500           {ExBSO,A@3,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r36      r10     null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r37      r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     add (1|M0)               r2.0<1>:d     r39.0<0;1,0>:d    r116.2<0;1,0>:d  {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     shl (1|M0)               r5.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@1}
        sync.nop                             null                             {Compacted,$0.src}
// the 8 token scales of this tile: words[(g+u)*m + base .. +8] as one block load
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2210C500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,F@2}
        sync.allwr                           ($0,$1,$6,$7,$8,$9,$14,$15)                
// matrix multiply: C(8 tokens x 8 columns) = A * B in integers
        dpas.8x8 (8|M0)          r11:d         null:d            r62:b             r30.0:b          {$2}
(W)     mov (8|M0)               r22.0<1>:ud   r6.0<1;1,0>:ud                   {$10.dst}
        mul (8|M0)               acc0.0<1>:f   r22.0<0;1,0>:f    r38.0<1;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   r22.1<0;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r22.2<0;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r22.3<0;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r7.0<1>:f     r11.0<1;1,0>:d                   {Compacted,$2.dst}
        mov (8|M0)               r9.0<1>:f     r12.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r10.0<1>:f    r13.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r22.4<0;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r20.0<1>:f    r14.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r6.0<1>:f     r15.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted,F@6}
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      acc1.0<1;0>:f     r9.0<1>:f        {Compacted,F@6}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      acc2.0<1;0>:f     r10.0<1>:f       {Compacted,F@6}
        mov (8|M0)               r7.0<1>:f     r16.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r22.5<0;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r9.0<1>:f     r17.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r22.6<0;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r4.0<1>:f     r18.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r22.7<0;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r5.0<1;0>:f       r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc3.0<1;0>:f     r6.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc1.0<1;0>:f     r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc2.0<1;0>:f     r4.0<1>:f        {Compacted,F@6}
(~f1.0) goto (8|M0)                          L5232                  L5232                
L5008:
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$4.dst}
// matrix multiply: C(8 tokens x 8 columns) = A * B in integers
        dpas.8x8 (8|M0)          r4:d          null:d            r54:b             r30.0:b          {$3}
        mul (8|M0)               acc0.0<1>:f   r22.0<0;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r22.1<0;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r22.2<0;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r22.3<0;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r21.0<1>:f    r22.4<0;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r12.0<1>:f    r4.0<1;1,0>:d                    {Compacted,$3.dst}
        mov (8|M0)               r14.0<1>:f    r5.0<1;1,0>:d                    {Compacted}
        mov (8|M0)               r16.0<1>:f    r6.0<1;1,0>:d                    {Compacted}
        mov (8|M0)               r18.0<1>:f    r7.0<1;1,0>:d                    {Compacted}
        mov (8|M0)               r20.0<1>:f    r8.0<1;1,0>:d                    {Compacted}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc1.0<1;0>:f     r14.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f       {Compacted,F@5}
        mov (8|M0)               r12.0<1>:f    r9.0<1;1,0>:d                    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r22.5<0;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r14.0<1>:f    r10.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r22.6<0;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r16.0<1>:f    r11.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r22.7<0;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     acc3.0<1;0>:f     r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r21.0<1;0>:f      r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc1.0<1;0>:f     r14.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f       {Compacted,F@6}
L5232:
        join (8|M0)                          L6144                                
L5248:
(~f1.1) goto (8|M0)                          L6088                  L6088                
L5264:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        sync.allrd                           ($2,$3)                
        add (8|M0)               r4.0<1>:d     r119.0<1;1,0>:d   r3.5<0;1,0>:d    {Compacted,$5.src}
        add3 (8|M0)              r5.0<1>:d     r119.0<1;0>:d     r3.5<0;0>:d       r116.4<0>:d     
        add (8|M0)               r6.0<1>:d     r118.0<1;1,0>:d   r3.5<0;1,0>:d    {Compacted}
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r22      r4      null:0  a0.0        0x22100500           {ExBSO,A@3,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r7.0<1>:d     r119.0<1;0>:d     r3.5<0;0>:d       r3.4<0>:d       
        add (8|M0)               r8.0<1>:d     r117.0<1;1,0>:d   r3.5<0;1,0>:d    {Compacted,$4.src}
        add3 (8|M0)              r9.0<1>:d     r119.0<1;0>:d     r3.5<0;0>:d       r3.3<0>:d       
        add3 (8|M0)              r10.0<1>:d    r119.0<1;0>:d     r3.5<0;0>:d       r3.2<0>:d       
        add3 (8|M0)              r4.0<1>:d     r119.0<1;0>:d     r3.5<0;0>:d       r3.1<0>:d        {$11.src}
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r23      r5      null:0  a0.0        0x22100500           {ExBSO,A@7,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r24      r6      null:0  a0.0        0x22100500           {ExBSO,A@6,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r25      r7      null:0  a0.0        0x22100500           {ExBSO,A@5,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r26      r8      null:0  a0.0        0x22100500           {ExBSO,A@4,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r27      r9      null:0  a0.0        0x22100500           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r28      r10     null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// one dword per lane: the scale pair scales[(row*blocks+g)/2] of a column tile, or word l of token row r of an A tile (eight loads build the operand)
        send.ugm (8|M0)          r29      r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     add3 (1|M0)              r2.0<1>:d     r39.0<0;0>:d      r116.2<0;0>:d     8:w              
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r5.0<1>:ud    r2.0<0;1,0>:d     2:w               {I@1}
        sync.nop                             null                             {Compacted,$13.src}
// the 8 token scales of this tile: words[(g+u)*m + base .. +8] as one block load
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2210C500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$1,$2,$6,$12,$13,$14,$15)                
// matrix multiply: C(8 tokens x 8 columns) = A * B in integers
        dpas.8x8 (8|M0)          r11:d         null:d            r62:b             r22.0:b          {$11}
(W)     mov (8|M0)               r127.0<1>:ud  r6.0<1;1,0>:ud                   {$7.dst}
        mul (8|M0)               acc0.0<1>:f   r127.0<0;1,0>:f   r38.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r127.1<0;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r127.2<0;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r127.3<0;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r7.0<1>:f     r11.0<1;1,0>:d                   {Compacted,$11.dst}
        mov (8|M0)               r9.0<1>:f     r12.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r10.0<1>:f    r13.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r127.4<0;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r20.0<1>:f    r14.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r6.0<1>:f     r15.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted,F@6}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r9.0<1>:f        {Compacted,F@6}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc2.0<1;0>:f     r10.0<1>:f       {Compacted,F@6}
        mov (8|M0)               r7.0<1>:f     r16.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r127.5<0;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r9.0<1>:f     r17.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r127.6<0;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r4.0<1>:f     r18.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r127.7<0;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r5.0<1;0>:f       r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc3.0<1;0>:f     r6.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc1.0<1;0>:f     r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc2.0<1;0>:f     r4.0<1>:f        {Compacted,F@6}
(~f1.0) goto (8|M0)                          L6088                  L6088                
L5856:
        sync.nop                             null                             {Compacted,F@1}
        sync.allwr                           ($3,$4)                
// matrix multiply: C(8 tokens x 8 columns) = A * B in integers
        dpas.8x8 (8|M0)          r4:d          null:d            r54:b             r22.0:b          {$8}
        mul (8|M0)               acc0.0<1>:f   r127.0<0;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r127.1<0;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r127.2<0;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r127.3<0;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r21.0<1>:f    r127.4<0;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r12.0<1>:f    r4.0<1;1,0>:d                    {Compacted,$8.dst}
        mov (8|M0)               r14.0<1>:f    r5.0<1;1,0>:d                    {Compacted}
        mov (8|M0)               r16.0<1>:f    r6.0<1;1,0>:d                    {Compacted}
        mov (8|M0)               r18.0<1>:f    r7.0<1;1,0>:d                    {Compacted}
        mov (8|M0)               r20.0<1>:f    r8.0<1;1,0>:d                    {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc1.0<1;0>:f     r14.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f       {Compacted,F@5}
        mov (8|M0)               r12.0<1>:f    r9.0<1;1,0>:d                    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r127.5<0;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r14.0<1>:f    r10.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r127.6<0;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r16.0<1>:f    r11.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r127.7<0;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc3.0<1;0>:f     r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r21.0<1;0>:f      r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     acc1.0<1;0>:f     r14.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f       {Compacted,F@6}
L6088:
        join (8|M0)                          L6144                                
L6104:
(W)     add (1|M0)               r116.1<1>:d   r116.1<0;1,0>:d   2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r116.1<0;1,0>:ud  r116.6<0;1,0>:ud {I@1}
(f0.0)  goto.b (8|M0)                        L6144                  L1736                
L6144:
        join (8|M0)                          L11424                                
L6160:
(W)     mul (1|M0)               acc0.0<1>:d   r116.2<0;1,0>:d   r2.8<0;1,0>:uw   {A@2}
(W)     add (1|M0)               r5.2<1>:d     r116.2<0;1,0>:d   1:w              
(W)     mach (1|M0)              r6.0<1>:d     r116.2<0;1,0>:d   r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.2<0;1,0>:ud    r116.5<0;1,0>:ud {I@3}
        add3 (8|M0)              acc0.0<1>:d   r6.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@3}
        sync.allrd                           ($2,$3)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
(W)     mov (1|M0)               r6.3<1>:uw    f1.1<0;1,0>:uw                  
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r82:1   a0.0        0x22000504           {ExBSO,A@2,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L6432                  L6432                
L6336:
(W)     mul (1|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r5.2<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r83:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6432:
        join (8|M0)                          L11424                                
L6448:
(W)     add (1|M0)               r5.1<1>:d     r116.2<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r116.5<0;1,0>:ud {I@1}
(W)     mov (1|M0)               r6.2<1>:uw    f0.1<0;1,0>:uw                  
(~f0.1) goto (8|M0)                          L6616                  L6616                
L6512:
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r5.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r84:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6616:
        join (8|M0)                          L11424                                
L6632:
(W)     add (1|M0)               r5.0<1>:d     r116.2<0;1,0>:d   3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r116.5<0;1,0>:ud {I@1}
(W)     mov (1|M0)               r5.15<1>:uw   f1.1<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L6784                  L6784                
L6688:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r2.8<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($10,$11)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r85:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6784:
        join (8|M0)                          L11424                                
L6800:
(W)     add (1|M0)               r116.7<1>:d   r116.2<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r116.7<0;1,0>:ud  r116.5<0;1,0>:ud {I@1}
(W)     mov (1|M0)               r5.14<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
(~f0.1) goto (8|M0)                          L6968                  L6968                
L6856:
(W)     mul (1|M0)               acc0.0<1>:d   r116.7<0;1,0>:d   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r116.7<0;1,0>:d   r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($10,$11,$12)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r86:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6968:
        join (8|M0)                          L11424                                
L6984:
(W)     add (1|M0)               r116.6<1>:d   r116.2<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r116.6<0;1,0>:ud  r116.5<0;1,0>:ud {I@1}
(W)     mov (1|M0)               r5.13<1>:uw   f1.1<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L7160                  L7160                
L7048:
(W)     mul (1|M0)               acc0.0<1>:d   r116.6<0;1,0>:d   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r116.6<0;1,0>:d   r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($10,$11,$12,$13)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r87:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7160:
        join (8|M0)                          L11424                                
L7176:
(W)     add (1|M0)               r116.4<1>:d   r116.2<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r116.4<0;1,0>:ud  r116.5<0;1,0>:ud {I@1}
(W)     mov (1|M0)               r5.12<1>:uw   f0.1<0;1,0>:uw                  
(~f0.1) goto (8|M0)                          L7352                  L7352                
L7240:
(W)     mul (1|M0)               acc0.0<1>:d   r116.4<0;1,0>:d   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r116.4<0;1,0>:d   r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($10,$11,$12,$13,$14)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r88:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7352:
        join (8|M0)                          L11424                                
L7368:
(W)     add (1|M0)               r116.1<1>:d   r116.2<0;1,0>:d   7:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r116.1<0;1,0>:ud  r116.5<0;1,0>:ud {I@1}
(W)     mov (1|M0)               r5.11<1>:uw   f1.1<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L7544                  L7544                
L7432:
(W)     mul (1|M0)               acc0.0<1>:d   r116.1<0;1,0>:d   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r116.1<0;1,0>:d   r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r89:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7544:
        join (8|M0)                          L11424                                
L7560:
(W)     add (1|M0)               r116.0<1>:d   r116.2<0;1,0>:d   8:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r116.0<0;1,0>:ud  r116.5<0;1,0>:ud {I@1}
(W)     mov (1|M0)               r5.10<1>:uw   f0.1<0;1,0>:uw                  
(~f0.1) goto (8|M0)                          L7712                  L7712                
L7616:
(W)     mul (1|M0)               acc0.0<1>:d   r116.0<0;1,0>:d   r2.8<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r116.0<0;1,0>:d   r2.4<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($0,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r90:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7712:
        join (8|M0)                          L11424                                
L7728:
(W)     add (1|M0)               r3.7<1>:d     r116.2<0;1,0>:d   9:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.7<0;1,0>:ud    r116.5<0;1,0>:ud {I@1}
(W)     mov (1|M0)               r5.9<1>:uw    f1.1<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L7904                  L7904                
L7792:
(W)     mul (1|M0)               acc0.0<1>:d   r3.7<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.7<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($0,$1,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r91:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7904:
        join (8|M0)                          L11424                                
L7920:
(W)     add (1|M0)               r3.6<1>:d     r116.2<0;1,0>:d   10:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.6<0;1,0>:ud    r116.5<0;1,0>:ud {I@1}
(W)     mov (1|M0)               r5.8<1>:uw    f0.1<0;1,0>:uw                  
(~f0.1) goto (8|M0)                          L8096                  L8096                
L7984:
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.6<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($0,$1,$6,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r92:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8096:
        join (8|M0)                          L11424                                
L8112:
(W)     add (1|M0)               r3.5<1>:d     r116.2<0;1,0>:d   11:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.5<0;1,0>:ud    r116.5<0;1,0>:ud {I@1}
(W)     mov (1|M0)               r5.7<1>:uw    f1.1<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L8288                  L8288                
L8176:
(W)     mul (1|M0)               acc0.0<1>:d   r3.5<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.5<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($0,$1,$6,$7,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r93:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8288:
        join (8|M0)                          L11424                                
L8304:
(W)     add (1|M0)               r3.4<1>:d     r116.2<0;1,0>:d   12:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.4<0;1,0>:ud    r116.5<0;1,0>:ud {I@1}
(W)     mov (1|M0)               r5.6<1>:uw    f0.1<0;1,0>:uw                  
(~f0.1) goto (8|M0)                          L8480                  L8480                
L8368:
(W)     mul (1|M0)               acc0.0<1>:d   r3.4<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.4<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($0,$1,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r94:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8480:
        join (8|M0)                          L11424                                
L8496:
(W)     add (1|M0)               r3.3<1>:d     r116.2<0;1,0>:d   13:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.3<0;1,0>:ud    r116.5<0;1,0>:ud {I@1}
(~f1.0) goto (8|M0)                          L8656                  L8656                
L8544:
(W)     mul (1|M0)               acc0.0<1>:d   r3.3<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.3<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($0,$1,$4,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r95:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8656:
        join (8|M0)                          L11424                                
L8672:
(W)     add (1|M0)               r3.2<1>:d     r116.2<0;1,0>:d   14:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.2<0;1,0>:ud    r116.5<0;1,0>:ud {I@1}
(~f0.1) goto (8|M0)                          L8832                  L8832                
L8720:
(W)     mul (1|M0)               acc0.0<1>:d   r3.2<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.2<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r96:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8832:
        join (8|M0)                          L11424                                
L8848:
(W)     add (1|M0)               r3.1<1>:d     r116.2<0;1,0>:d   15:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.1<0;1,0>:ud    r116.5<0;1,0>:ud {I@1}
(~f0.0) goto (8|M0)                          L9008                  L9008                
L8896:
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r116.3<0;0>:d     r115.0<1>:d      {I@2}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r97:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9008:
        join (8|M0)                          L11424                                
L9024:
(W)     or (1|M0)                r2.0<1>:d     r116.3<0;1,0>:d   8:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<0;1,0>:ud    r2.4<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L11424                  L11424                
L9064:
        add3 (8|M0)              acc0.0<1>:d   r6.0<0;0>:d       r114.0<1;0>:d     8:w              
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r6.3<0;1,0>:uw                  
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r98:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L9272                  L9272                
L9176:
(W)     mul (1|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r5.2<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r99:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9272:
        join (8|M0)                          L11424                                
L9288:
(W)     mov (1|M0)               f1.1<1>:uw    r6.2<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L9424                  L9424                
L9320:
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r5.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r100:1  a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9424:
        join (8|M0)                          L11424                                
L9440:
(W)     mov (1|M0)               f1.1<1>:uw    r5.15<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L9568                  L9568                
L9472:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r2.8<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r5.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($10,$11)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r101:1  a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9568:
        join (8|M0)                          L11424                                
L9584:
(W)     mov (1|M0)               f1.1<1>:uw    r5.14<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L9728                  L9728                
L9616:
(W)     mul (1|M0)               acc0.0<1>:d   r116.7<0;1,0>:d   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r116.7<0;1,0>:d   r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($10,$11,$12)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r102:1  a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9728:
        join (8|M0)                          L11424                                
L9744:
(W)     mov (1|M0)               f1.1<1>:uw    r5.13<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L9888                  L9888                
L9776:
(W)     mul (1|M0)               acc0.0<1>:d   r116.6<0;1,0>:d   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r116.6<0;1,0>:d   r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($10,$11,$12,$13)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r103:1  a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9888:
        join (8|M0)                          L11424                                
L9904:
(W)     mov (1|M0)               f1.1<1>:uw    r5.12<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L10048                  L10048                
L9936:
(W)     mul (1|M0)               acc0.0<1>:d   r116.4<0;1,0>:d   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r116.4<0;1,0>:d   r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($10,$11,$12,$13,$14)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r104:1  a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10048:
        join (8|M0)                          L11424                                
L10064:
(W)     mov (1|M0)               f1.1<1>:uw    r5.11<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L10208                  L10208                
L10096:
(W)     mul (1|M0)               acc0.0<1>:d   r116.1<0;1,0>:d   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r116.1<0;1,0>:d   r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r105:1  a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10208:
        join (8|M0)                          L11424                                
L10224:
(W)     mov (1|M0)               f1.1<1>:uw    r5.10<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L10352                  L10352                
L10256:
(W)     mul (1|M0)               acc0.0<1>:d   r116.0<0;1,0>:d   r2.8<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r116.0<0;1,0>:d   r2.4<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($0,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r106:1  a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10352:
        join (8|M0)                          L11424                                
L10368:
(W)     mov (1|M0)               f1.1<1>:uw    r5.9<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L10512                  L10512                
L10400:
(W)     mul (1|M0)               acc0.0<1>:d   r3.7<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.7<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($0,$1,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r107:1  a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10512:
        join (8|M0)                          L11424                                
L10528:
(W)     mov (1|M0)               f1.1<1>:uw    r5.8<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L10672                  L10672                
L10560:
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.6<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($0,$1,$6,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r108:1  a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10672:
        join (8|M0)                          L11424                                
L10688:
(W)     mov (1|M0)               f1.1<1>:uw    r5.7<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L10832                  L10832                
L10720:
(W)     mul (1|M0)               acc0.0<1>:d   r3.5<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.5<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($0,$1,$6,$7,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r109:1  a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10832:
        join (8|M0)                          L11424                                
L10848:
(W)     mov (1|M0)               f1.1<1>:uw    r5.6<0;1,0>:uw                  
(~f1.1) goto (8|M0)                          L10992                  L10992                
L10880:
(W)     mul (1|M0)               acc0.0<1>:d   r3.4<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.4<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($0,$1,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r110:1  a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10992:
        join (8|M0)                          L11424                                
L11008:
(~f1.0) goto (8|M0)                          L11136                  L11136                
L11024:
(W)     mul (1|M0)               acc0.0<1>:d   r3.3<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.3<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($0,$1,$4,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r111:1  a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11136:
        join (8|M0)                          L11424                                
L11152:
(~f0.1) goto (8|M0)                          L11280                  L11280                
L11168:
(W)     mul (1|M0)               acc0.0<1>:d   r3.2<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.2<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r112:1  a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11280:
        join (8|M0)                          L11424                                
L11296:
(~f0.0) goto (8|M0)                          L11424                  L11424                
L11312:
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r3.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r114.0<1;0>:d     8:w               {I@2}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
// y[(token+i)*n + row] = accumulator i (one float per lane, one store per token row)
        send.ugm (8|M0)          null     r4      r113:1  a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11424:
        join (8|M0)                          L11440                                
L11440:
(W)     mov (8|M0)               r127.0<1>:f   r80.0<1;1,0>:f                   {Compacted}
// Exit: the thread ends.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L11464:
(W)     mov (16|M0)              null<1>:ud    0xF45ABDC:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB54D5306:ud                             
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
