// dense_q4k: y[row] = dot(Q4_K row, x) in FP32 (baseline dense_q4k.cl).
// Arguments (r1): x = r1.0-1, weights = r1.2-3, y = r1.4-5, k = r1.6, n = r1.7. 64-bit addresses are dword pairs.
// SIMD16 logical subgroup (two native SIMD8 halves), one output row per thread, eight threads per group.
// A block is 144 bytes: FP16 d, dmin, 12 bytes of packed 6-bit scales and mins, 128 nibble bytes.
// Registers: r116 thread header; r124 lane ids; r125.0 blocks per row (k / 256); r125.1 row; r125.4/.5 d and dmin (FP16);
// r117.0-2 the block's 12 scale bytes, .3 = 15, .4-5 block address, .6 d (float), .7 block index; r98.0 dmin (float);
// r44-r47 the lane's words lane and lane + 16 of the nibbles; r70-r73 and r74-r81 per-lane byte offsets into x;
// r56-r68 shift counts that pick the lane's scale bytes; r64 the lane's running sum.
// Prologue: row = group * 8 + subgroup; rows >= n exit.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r116.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r116.1<0;1,0>:d   3:w               {Compacted,A@1}
(W)     add (1|M0)               r125.1<1>:d   r116.8<0;1,0>:ub  r2.0<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r125.1<0;1,0>:ud  r1.7<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L3928                  L3928                
// blocks = k / 256; block address = weights + row * blocks * 144. A row with no blocks sums to 0.
L136:
(W)     shr (1|M0)               r125.0<1>:ud  r1.6<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r124.0<1>:w   0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r125.1<0;1,0>:ud  r125.0<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r125.1<0;1,0>:ud  r125.0<0;1,0>:ud {AccWrEn}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r125.0<0;1,0>:d   0:w               {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x90:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0x90:uw              {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    0x90:ud              {AccWrEn}
(W)     add (8|M0)               r124.8<1>:w   r124.0<1;1,0>:w   8:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     addc (1|M0)              r14.0<1>:ud   r4.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r117.5<1>:ud  r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.0) goto (16|M0)                         L384                  L384                
L352:
        mov (16|M0)              r64.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L384                  L3672                
L384:
        join (16|M0)                         L3672                                
// Once per row: from the lane id, the byte offsets into x of the four (word half, nibble) pieces and the scale shifts.
L400:
        shl (16|M0)              r2.0<1>:d     r124.0<1;1,0>:uw  4:w              
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     112:w               {Compacted,I@1}
        addc (8|M0)              r72.0<1>:ud   r1.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r124.0<1;1,0>:uw  2:w              
        add (8|M0)               r70.0<1>:ud   acc0.0<1;1,0>:ud  r1.1<0;1,0>:ud  
        addc (8|M8)              r73.0<1>:ud   r1.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r2.0<1>:d     r124.0<1;1,0>:uw  16:w              
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    2:w               {I@1}
        and (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     6:w               {Compacted}
        or (16|M0)               r8.0<1>:d     r4.0<1;1,0>:d     1:w               {Compacted}
        shl (16|M0)              r10.0<1>:d    r2.0<1;1,0>:d     3:w               {Compacted,I@3}
        shl (16|M0)              r12.0<1>:d    r2.0<1;1,0>:d     7:w               {Compacted}
        or (16|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted}
        shl (16|M0)              r68.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted,I@5}
        shl (16|M0)              r80.0<1>:d    r6.0<1;1,0>:d     7:w               {Compacted}
        shl (16|M0)              r66.0<1>:d    r8.0<1;1,0>:d     3:w               {Compacted,I@6}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     3:w               {Compacted,I@4}
        cmp (16|M0)   (lt)f0.0   null<1>:w     r124.0<1;1,0>:uw  0x10:uw             
        mov (16|M0)              r64.0<1>:f    0.0:f                               {Compacted}
        shl (16|M0)              r78.0<1>:d    r8.0<1;1,0>:d     7:w               {Compacted}
        and (16|M0)              r58.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted}
        and (16|M0)              r76.0<1>:d    r12.0<1;1,0>:d    1792:w               {Compacted}
        shl (16|M0)              r74.0<1>:d    r2.0<1;1,0>:d     7:w               {Compacted}
        and (16|M0)              r62.0<1>:d    r68.0<1;1,0>:d    16:w               {Compacted,I@7}
        and (16|M0)              r60.0<1>:d    r66.0<1;1,0>:d    24:w               {Compacted,I@7}
        and (16|M0)              r56.0<1>:d    r6.0<1;1,0>:d     24:w               {Compacted,I@7}
(W)     mov (1|M0)               r117.3<1>:d   15:w                              
(W)     mov (1|M0)               r117.7<1>:d   0:w                              
(W)     mov (1|M0)               r117.4<1>:d   r14.0<0;1,0>:d                  
        add (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud  r1.1<0;1,0>:ud  
// Block loop. send $0: dword d | dmin at the block. send $1: block read of the 32 nibble words (128 bytes at block + 16),
// lane l gets words l and l + 16. send $2: the 3 scale dwords at block + 4. The shifts split word 0 into its bytes and nibbles.
L728:
(W)     addc (1|M0)              r2.0<1>:ud    r117.4<0;1,0>:ud  0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r6.0<2>:d     r117.4<0;1,0>:d                 
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r4.0<1>:ud    r117.4<0;1,0>:ud  0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r6.1<2>:d     r117.5<0;1,0>:d                 
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r4.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r2.3<2>:ud    r5.0<0;1,0>:ud    r117.5<0;1,0>:ud {I@2}
(W)     send.ugm (1|M0)          r8       r6      null:0  0x0            0x04180580           {$0} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r7.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     shl (1|M0)               r3.1<1>:d     r117.7<0;1,0>:d   8:w              
(W)     send.ugm (1|M0)          r44      r7      null:0  0x0            0x0248E580           {A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     shl (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r3.1<0;1,0>:ud    30:w               {$0.dst}
        addc (8|M0)              r50.0<1>:ud   r72.0<1;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r10.0<2>:f    r2.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r10.1<2>:ud   r3.0<0;1,0>:ud    r117.5<0;1,0>:ud
        add3 (8|M0)              r48.0<1>:ud   acc0.0<1;0>:ud    r70.0<1;0>:ud     r8.1<0>:ud       {I@3}
        addc (8|M8)              r51.0<1>:ud   r73.0<1;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn}
(W)     send.ugm (1|M0)          r117     r10     null:0  0x0            0x0218A580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x3t.a64
        add3 (8|M8)              r49.0<1>:ud   acc0.0<1;0>:ud    r71.0<1;0>:ud     r8.1<0>:ud      
(W)     mov (1|M0)               r125.4<1>:hf  r8.0<0;1,0>:hf                  
(W)     mov (1|M0)               r125.5<1>:hf  r8.1<0;1,0>:hf                  
        shr (16|M0)              r12.0<1>:ud   r44.0<1;1,0>:ud   8:w               {$1.dst}
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   16:w               {$2.src}
        shr (16|M0)              r126.0<1>:ud  r44.0<1;1,0>:ud   24:w              
        shr (16|M0)              r106.0<1>:ud  r44.0<1;1,0>:ud   4:w              
        shr (16|M0)              r102.0<1>:ud  r44.0<1;1,0>:ud   12:w              
        shr (16|M0)              r100.0<1>:ud  r44.0<1;1,0>:ud   20:w              
        shr (16|M0)              r96.0<1>:ud   r44.0<1;1,0>:ud   28:w              
(f0.0)  goto (16|M0)                         L1360                  L1360                
// Scale and min of sub-block j (first piece: word half 0, low nibbles). L1200 is the j >= 4 form, whose six bits are
// split across bytes; L1376 is the j < 4 form, plain bytes. The lane's j picks one.
L1200:
        shr (16|M0)              r4.0<1>:ud    r117.0<0;1,0>:ud  r62.0<1;1,0>:d   {$2.dst}
        shr (16|M0)              r8.0<1>:ud    r117.1<0;1,0>:ud  r62.0<1;1,0>:d   {F@1}
        shr (16|M0)              r2.0<1>:ud    r117.2<0;1,0>:ud  r62.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r108.0<1>:ud  r2.0<1;0>:ud      r117.3<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        bfn.0xF8 (16|M0)         r98.0<1>:ud   r6.0<1;0>:ud      r117.3<0;0>:ud    r8.0<1>:ud       {I@2} // s0&s1|s2
        goto (16|M0)                         L1360                  L1424                
L1360:
        join (16|M0)                         L1424                                
L1376:
        shr (16|M0)              r2.0<1>:ud    r117.0<0;1,0>:ud  r68.0<1;1,0>:d   {$2.dst}
        shr (16|M0)              r4.0<1>:ud    r117.1<0;1,0>:ud  r68.0<1;1,0>:d  
        and (16|M0)              r108.0<1>:d   r2.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (16|M0)              r98.0<1>:d    r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L1424:
        join (16|M0)                         L3672                                
// Piece 1 (half 0, low nibbles): value = q * (d * scale) - dmin * min for four weights. send $3: float4 of x at
// b * 256 + j * 32 + at. The mul/mad chain is the dot; r86 = sum + dot.
L1440:
        and (16|M0)              r8.0<1>:d     r10.0<1;1,0>:d    15:w               {Compacted,A@1}
        and (16|M0)              r2.0<1>:d     r126.0<1;1,0>:d   15:w               {Compacted}
        mov (16|M0)              r14.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@2}
        addc (8|M0)              r8.0<1>:ud    r50.0<1;1,0>:ud   r80.0<1;1,0>:ud  {AccWrEn,Compacted,F@1}
        mov (16|M0)              r18.0<1>:f    r108.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r117.6<1>:f   r125.4<0;1,0>:hf                 {$2.dst}
        mov (16|M0)              r16.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@2}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r9.0<1>:ud    r51.0<1;1,0>:ud   r81.0<1;1,0>:ud  {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   r117.6<0;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r30.1<2>:ud   r2.0<1;1,0>:ud    r48.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r32.1<2>:ud   r18.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r30.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M8)               r32.0<2>:d    r9.0<1;1,0>:d                   
        and (16|M0)              r4.0<1>:d     r44.0<1;1,0>:d    15:w               {Compacted}
        send.ugm (16|M0)         r34      r30     null:0  0x0            0x08883580           {A@2,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        and (16|M0)              r6.0<1>:d     r12.0<1;1,0>:d    15:w               {Compacted}
        mov (16|M0)              r22.0<1>:f    r98.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r98.0<1>:f    r125.5<0;1,0>:hf                
        mov (16|M0)              r10.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@2}
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@1}
        mul (16|M0)              acc0.0<1>:f   r98.0<0;1,0>:f    -r22.0<1;1,0>:f  {Compacted,F@3}
        mad (16|M0)              r26.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r10.0<1>:f       {F@3}
        mad (16|M0)              r28.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r12.0<1>:f       {F@3}
        mad (16|M0)              r4.0<1>:f     acc0.0<1;0>:f     acc2.0<1;0>:f     r14.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f      
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r38.0<1>:f       {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r36.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r34.0<1>:f      
        add (16|M0)              r86.0<1>:f    r64.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  goto (16|M0)                         L1984                  L1984                
// Scale and min for piece 2 (half 0, high nibbles), same two forms.
L1824:
        shr (16|M0)              r4.0<1>:ud    r117.0<0;1,0>:ud  r60.0<1;1,0>:d   {F@4}
        shr (16|M0)              r8.0<1>:ud    r117.1<0;1,0>:ud  r60.0<1;1,0>:d  
        shr (16|M0)              r2.0<1>:ud    r117.2<0;1,0>:ud  r60.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r114.0<1>:ud  r2.0<1;0>:ud      r117.3<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        bfn.0xF8 (16|M0)         r104.0<1>:ud  r6.0<1;0>:ud      r117.3<0;0>:ud    r8.0<1>:ud       {I@2} // s0&s1|s2
        goto (16|M0)                         L1984                  L2048                
L1984:
        join (16|M0)                         L2048                                
L2000:
        shr (16|M0)              r2.0<1>:ud    r117.0<0;1,0>:ud  r66.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r117.1<0;1,0>:ud  r66.0<1;1,0>:d   {A@1}
        and (16|M0)              r114.0<1>:d   r2.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (16|M0)              r104.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L2048:
        join (16|M0)                         L3672                                
// Piece 2. send $4: its float4 of x. r84 = r86 + dot. Also splits the second word (r46) into bytes and nibbles.
L2064:
        and (16|M0)              r2.0<1>:d     r106.0<1;1,0>:d   15:w               {Compacted}
        and (16|M0)              r4.0<1>:d     r102.0<1;1,0>:d   15:w               {Compacted,A@1}
        mov (16|M0)              r8.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@2}
        addc (8|M0)              r2.0<1>:ud    r50.0<1;1,0>:ud   r78.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        and (16|M0)              r6.0<1>:d     r100.0<1;1,0>:d   15:w               {Compacted}
        mov (16|M0)              r10.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r3.0<1>:ud    r51.0<1;1,0>:ud   r79.0<1;1,0>:ud  {AccWrEn}
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@3}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r32.1<2>:ud   r4.0<1;1,0>:ud    r48.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r34.1<2>:ud   r6.0<1;1,0>:ud    r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r32.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M8)               r34.0<2>:d    r3.0<1;1,0>:d                   
        mov (16|M0)              r16.0<1>:f    r114.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r36      r32     null:0  0x0            0x08883580           {A@1,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (16|M0)              r20.0<1>:f    r104.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r14.0<1>:f    r96.0<1;1,0>:ud                  {Compacted}
        mul (16|M0)              acc0.0<1>:f   r117.6<0;1,0>:f   r16.0<1;1,0>:f   {Compacted,F@3}
        mul (16|M0)              acc2.0<1>:f   r98.0<0;1,0>:f    -r20.0<1;1,0>:f  {Compacted,F@3}
        mad (16|M0)              r24.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r8.0<1>:f       
        mad (16|M0)              r26.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r10.0<1>:f      
        mad (16|M0)              r28.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r14.0<1>:f       {F@6}
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw                             
        shr (16|M0)              r122.0<1>:ud  r46.0<1;1,0>:ud   8:w              
        shr (16|M0)              r120.0<1>:ud  r46.0<1;1,0>:ud   16:w              
        shr (16|M0)              r118.0<1>:ud  r46.0<1;1,0>:ud   24:w              
        shr (16|M0)              r94.0<1>:ud   r46.0<1;1,0>:ud   4:w              
        shr (16|M0)              r92.0<1>:ud   r46.0<1;1,0>:ud   12:w              
        shr (16|M0)              r90.0<1>:ud   r46.0<1;1,0>:ud   20:w              
        shr (16|M0)              r88.0<1>:ud   r46.0<1;1,0>:ud   28:w              
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r40.0<1>:f       {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r38.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r36.0<1>:f      
        add (16|M0)              r84.0<1>:f    r86.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  goto (16|M0)                         L2704                  L2704                
// Scale and min for piece 3 (half 1, low nibbles); here every lane has j >= 4.
L2536:
        shr (16|M0)              r4.0<1>:ud    r117.0<0;1,0>:ud  r58.0<1;1,0>:d  
        shr (16|M0)              r10.0<1>:ud   r117.1<0;1,0>:ud  r58.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@2}
        shr (16|M0)              r2.0<1>:ud    r117.2<0;1,0>:ud  r58.0<1;1,0>:d  
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   2:w               {I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        shr (16|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r2.0<1;0>:ud      r117.3<0;0>:ud    r4.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (16|M0)         r10.0<1>:ud   r8.0<1;0>:ud      r117.3<0;0>:ud    r10.0<1>:ud      {I@2} // s0&s1|s2
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@2}
        mov (16|M0)              r112.0<1>:f   r10.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              r54.0<1>:f    r12.0<1;1,0>:f    r117.6<0;1,0>:f  {Compacted,F@2}
L2704:
        join (16|M0)                         L3672                                
// Piece 3. send $5: float4 of x. r82 = r84 + dot.
L2720:
        addc (8|M0)              r28.0<1>:ud   r50.0<1;1,0>:ud   r76.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        and (16|M0)              r4.0<1>:d     r46.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r51.0<1;1,0>:ud   r77.0<1;1,0>:ud  {AccWrEn}
        mov (16|M0)              r10.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@3}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r31.1<2>:ud   r30.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r33.1<2>:ud   r4.0<1;1,0>:ud    r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r31.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r33.0<2>:d    r29.0<1;1,0>:d                  
        and (16|M0)              r2.0<1>:d     r118.0<1;1,0>:d   15:w               {Compacted}
        send.ugm (16|M0)         r36      r31     null:0  0x0            0x08883580           {A@2,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        and (16|M0)              r6.0<1>:d     r122.0<1;1,0>:d   15:w               {Compacted}
        and (16|M0)              r8.0<1>:d     r120.0<1;1,0>:d   15:w               {Compacted}
        mul (16|M0)              acc0.0<1>:f   r98.0<0;1,0>:f    -r112.0<1;1,0>:f {Compacted}
        mov (16|M0)              r16.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@3}
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@2}
        mov (16|M0)              r14.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@1}
        mad (16|M0)              r20.0<1>:f    acc0.0<1;0>:f     r54.0<1;0>:f      r10.0<1>:f      
        mad (16|M0)              r22.0<1>:f    acc0.0<1;0>:f     r54.0<1;0>:f      r12.0<1>:f       {F@3}
        mad (16|M0)              acc2.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r14.0<1>:f       {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r16.0<1>:f      
(W)     mov (1|M0)               f1.0<1>:uw    0x0:uw                             
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r40.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r38.0<1>:f       {F@5}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r36.0<1>:f      
        add (16|M0)              r82.0<1>:f    r84.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  goto (16|M0)                         L3232                  L3232                
// Scale and min for piece 4 (half 1, high nibbles).
L3064:
        shr (16|M0)              r4.0<1>:ud    r117.0<0;1,0>:ud  r56.0<1;1,0>:d  
        shr (16|M0)              r10.0<1>:ud   r117.1<0;1,0>:ud  r56.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@2}
        shr (16|M0)              r2.0<1>:ud    r117.2<0;1,0>:ud  r56.0<1;1,0>:d  
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   2:w               {I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        shr (16|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r2.0<1;0>:ud      r117.3<0;0>:ud    r4.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (16|M0)         r10.0<1>:ud   r8.0<1;0>:ud      r117.3<0;0>:ud    r10.0<1>:ud      {I@2} // s0&s1|s2
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@2}
        mov (16|M0)              r110.0<1>:f   r10.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              r52.0<1>:f    r12.0<1;1,0>:f    r117.6<0;1,0>:f  {Compacted,F@2}
L3232:
        join (16|M0)                         L3672                                
// Piece 4. send $6: float4 of x. r64 = r82 + dot. Advance the block address by 144 and loop while b < blocks.
L3248:
        addc (8|M0)              r26.0<1>:ud   r50.0<1;1,0>:ud   r74.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        and (16|M0)              r2.0<1>:d     r94.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r51.0<1;1,0>:ud   r75.0<1;1,0>:ud  {AccWrEn}
        mov (16|M0)              r8.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@3}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r29.1<2>:ud   r28.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r31.1<2>:ud   r2.0<1;1,0>:ud    r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r29.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r31.0<2>:d    r27.0<1;1,0>:d                  
        and (16|M0)              r4.0<1>:d     r92.0<1;1,0>:d    15:w               {Compacted}
        send.ugm (16|M0)         r34      r29     null:0  0x0            0x08883580           {A@2,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        and (16|M0)              r6.0<1>:d     r90.0<1;1,0>:d    15:w               {Compacted}
        mov (16|M0)              r14.0<1>:f    r88.0<1;1,0>:ud                  {Compacted}
        mul (16|M0)              acc0.0<1>:f   r98.0<0;1,0>:f    -r110.0<1;1,0>:f {Compacted}
        mov (16|M0)              r10.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@2}
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@1}
        mad (16|M0)              r18.0<1>:f    acc0.0<1;0>:f     r52.0<1;0>:f      r8.0<1>:f       
        mad (16|M0)              r20.0<1>:f    acc0.0<1;0>:f     r52.0<1;0>:f      r10.0<1>:f       {F@3}
        mad (16|M0)              acc2.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r12.0<1>:f       {F@3}
        mad (16|M0)              r24.0<1>:f    acc0.0<1;0>:f     r52.0<1;0>:f      r14.0<1>:f      
(W)     add (1|M0)               r117.7<1>:d   r117.7<0;1,0>:d   1:w              
(W)     addc (1|M0)              r2.0<1>:ud    r117.4<0;1,0>:ud  0x90:ud              {AccWrEn,F@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r117.7<0;1,0>:ud  r125.0<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r117.5<1>:ud  r3.0<0;1,0>:ud    r117.5<0;1,0>:ud {I@1}
        mul (16|M0)              acc0.0<1>:f   r24.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r38.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r36.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r34.0<1>:f      
        add (16|M0)              r64.0<1>:f    r82.0<1;1,0>:f    acc0.0<1;1,0>:f 
(~f0.1) goto (16|M0)                         L3672                  L3672                
L3640:
(W)     mov (1|M0)               r117.4<1>:d   r2.0<0;1,0>:d                   
(W)     jmpi                                 L728                                
L3672:
        join (16|M0)                         L3928                                
// Row done: add the 16 lane sums pairwise (8, 4, 2, 1), as sub_group_reduce_add does.
L3688:
// The upper eight sums go to r7, out of r2's bank.
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud
(W)     mov (8|M0)               r7.0<1>:ud    0x0:ud
        mov (8|M0)               r2.0<1>:ud    r64.0<1;1,0>:ud                  {A@1}
        mov (8|M8)               r7.0<1>:ud    r65.0<1;1,0>:ud
(W)     add (8|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r124.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r9.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L3928                  L3928                
// Lane 0 only: send $7 stores y[row] (one dword at y + 4 * row).
L3840:
(W)     shl (1|M0)               r2.0<1>:d     r125.1<0;1,0>:d   2:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r125.1<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r2.1<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3928:
        join (16|M0)                         L3944                                
// End of thread.
L3944:
(W)     mov (8|M0)               r127.0<1>:f   r116.0<1;1,0>:f                  {Compacted,A@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3968:
(W)     mov (16|M0)              null<1>:ud    0x3B6786F6:ud                             
(W)     mov (16|M0)              null<1>:ud    0x28C93722:ud                             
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
