// dense_iq4xs: y[row] = dot(IQ4_XS row, x) in FP32 (baseline dense_iq4xs.cl).
// Arguments (r1): x = r1.0-1, weights = r1.2-3, y = r1.4-5, k = r1.6, n = r1.7. 64-bit addresses are dword pairs.
// SIMD16 logical subgroup (two native SIMD8 halves), one output row per thread, eight threads per group.
// A block is 136 bytes: FP16 d, 16 high scale bits, 4 low scale bytes, 128 codebook index bytes. The 16 codebook values
// are int8 packed into four dwords (0xBFAD9881, 0xF6EADDCF, 0x26190D01, 0x71594535); a lookup is selects and a shift.
// Registers: r90 thread header; r92 lane ids; r91.0 row, r91.1 blocks, r91.2 block address high dword, .5 = 24, .6 = 15,
// .7 block index; r93.1 block address low dword; r25-r28 the lane's index words lane and lane + 16; r6, r7 two of the
// codebook dwords; r40 d | high bits; r57 low scale bytes; r96-r115 per-lane offsets and shifts; r94 the running sum.
// Prologue: row = group * 8 + subgroup; rows >= n exit.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r90.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r90.1<0;1,0>:d    3:w               {Compacted,A@1}
(W)     add (1|M0)               r91.0<1>:d    r90.8<0;1,0>:ub   r2.0<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r91.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L5248                  L5248                
// blocks = k / 256; block address = weights + row * blocks * 136.
L136:
(W)     shr (1|M0)               r91.1<1>:ud   r1.6<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r92.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r91.0<0;1,0>:ud   r91.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r91.0<0;1,0>:ud   r91.1<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r91.1<0;1,0>:d    0:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x88:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0x88:uw              {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    0x88:ud              {AccWrEn}
(W)     add (8|M0)               r92.8<1>:w    r92.0<1;1,0>:w    8:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     addc (1|M0)              r93.0<1>:ud   r4.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r91.2<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f1.1) goto (16|M0)                         L392                  L392                
L360:
        mov (16|M0)              r94.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L392                  L5008                
L392:
        join (16|M0)                         L5008                                
// Once per row: from the lane id, the sub-block shifts and the offsets into x of the two words.
L408:
        shl (16|M0)              r2.0<1>:d     r92.0<1;1,0>:uw   2:w              
        and (16|M0)              r4.0<1>:d     r2.0<1;1,0>:d     12:w               {Compacted,I@1}
        shl (16|M0)              r108.0<1>:d   r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (16|M0)              r8.0<1>:d     r92.0<1;1,0>:uw   16:w              
(W)     mov (1|M0)               r12.0<1>:hf   0.0:hf                             
        shr (16|M0)              r110.0<1>:ud  r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r112.0<1>:ud  r108.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted,I@3}
        shr (16|M0)              r6.0<1>:ud    r92.0<1;1,0>:uw   2:w              
        shr (16|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    2:w               {I@4}
        add3 (8|M0)              r114.0<1>:ud  acc0.0<1;0>:ud    r12.0<0;0>:uw     r110.0<1>:ud     {A@1}
        addc (8|M8)              r113.0<1>:ud  r109.0<1;1,0>:ud  0x40:ud              {AccWrEn}
        and (16|M0)              r96.0<1>:d    r92.0<1;1,0>:uw   28:w              
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
        and (16|M0)              r102.0<1>:d   r8.0<1;1,0>:d     28:w               {Compacted}
        shl (16|M0)              r98.0<1>:d    r6.0<1;1,0>:d     1:w               {Compacted,I@6}
        shl (16|M0)              r100.0<1>:d   r6.0<1;1,0>:d     7:w               {Compacted}
        shl (16|M0)              r104.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@7}
        shl (16|M0)              r106.0<1>:d   r10.0<1;1,0>:d    7:w               {Compacted}
(W)     mov (1|M0)               r91.3<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r91.4<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r91.5<1>:d    24:w                              
(W)     mov (1|M0)               r91.6<1>:d    15:w                              
(W)     mov (1|M0)               r91.7<1>:d    0:w                              
(W)     mov (1|M0)               r93.1<1>:d    r93.0<0;1,0>:d                  
        add3 (8|M8)              r115.0<1>:ud  acc0.0<1;0>:ud    r12.0<0;0>:uw     r111.0<1>:ud    
// Block loop. send $0: block read of the 128 index bytes at block + 8 (lane l gets words l and l + 16).
// send $1: dword d | high bits. send $2, $3: float4 of x for word half 0, low-nibble and high-nibble weights.
// send $4: the low scale bytes at block + 4.
L736:
(W)     addc (1|M0)              r2.0<1>:ud    r93.1<0;1,0>:ud   0x4:ud              {AccWrEn,A@1}
(W)     shl (1|M0)               r3.0<1>:d     r91.7<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r93.1<0;1,0>:ud   0x8:ud              {AccWrEn}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r19.0<2>:f    r5.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r19.1<2>:ud   r7.0<0;1,0>:ud    r91.2<0;1,0>:ud  {I@1}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r91.3<0;1,0>:ud  {AccWrEn}
(W)     mov (2|M0)               r23.0<1>:f    r19.0<1;1,0>:f                   {Compacted,A@1}
(W)     shr (1|M0)               r9.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r25      r23     null:0  0x0            0x0248E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r8.0<0;1,0>:ud    r100.0<1;1,0>:ud {AccWrEn,Compacted,I@3}
(W)     add3 (1|M0)              r11.0<1>:ud   r10.0<0;0>:ud     r9.0<0;0>:ud      r91.4<0>:ud      {I@2}
(W)     mov (1|M0)               r38.0<2>:d    r93.1<0;1,0>:d                  
        add (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<0;1,0>:ud  {I@2}
        addc (8|M8)              r13.0<1>:ud   r8.0<0;1,0>:ud    r101.0<1;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r38.1<2>:d    r91.2<0;1,0>:d                  
        add (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<0;1,0>:ud 
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r108.0<1;1,0>:ud {AccWrEn,Compacted}
(W)     send.ugm (1|M0)          r40      r38     null:0  0x0            0x04180580           {A@3,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r13.0<1;1,0>:ud   r109.0<1;1,0>:ud {AccWrEn}
        add3 (8|M0)              r41.0<1>:ud   r18.0<1;0>:ud     r14.0<1;0>:ud     r110.0<1>:ud     {I@2}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r112.0<1;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M8)              r42.0<1>:ud   r20.0<1;0>:ud     r15.0<1;0>:ud     r111.0<1>:ud     {I@2}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r22.0<1>:ud   r13.0<1;1,0>:ud   r113.0<1;1,0>:ud {AccWrEn}
        add3 (8|M0)              r43.0<1>:ud   r24.0<1;0>:ud     r14.0<1;0>:ud     r114.0<1>:ud     {I@2}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r47.1<2>:ud   r41.0<1;1,0>:ud                 
        add3 (8|M8)              r44.0<1>:ud   acc0.0<1;0>:ud    r15.0<1;0>:ud     r115.0<1>:ud    
        mov (8|M8)               r49.1<2>:ud   r42.0<1;1,0>:ud                 
        mov (8|M0)               r51.1<2>:ud   r43.0<1;1,0>:ud                  {I@5}
        mov (8|M0)               r47.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M8)               r49.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M8)               r53.1<2>:ud   r44.0<1;1,0>:ud                  {I@5}
        mov (8|M0)               r51.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M8)               r53.0<2>:d    r22.0<1;1,0>:d                  
        send.ugm (16|M0)         r58      r47     null:0  0x0            0x08883580           {A@4,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r66      r51     null:0  0x0            0x08883580           {A@1,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
(W)     mov (1|M0)               r46.0<2>:f    r2.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r46.1<2>:ud   r4.0<0;1,0>:ud    r91.2<0;1,0>:ud 
        addc (8|M0)              r30.0<1>:ud   r8.0<0;1,0>:ud    r106.0<1;1,0>:ud {AccWrEn,Compacted}
(W)     send.ugm (1|M0)          r57      r46     null:0  0x0            0x02188580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        add (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<0;1,0>:ud 
        addc (8|M8)              r31.0<1>:ud   r8.0<0;1,0>:ud    r107.0<1;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:f     0x71594535:f                              
        add (8|M8)               r33.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<0;1,0>:ud 
        addc (8|M0)              r34.0<1>:ud   r30.0<1;1,0>:ud   r108.0<1;1,0>:ud {AccWrEn,Compacted,I@4}
(W)     mov (1|M0)               r6.0<1>:f     0xF6EADDCF:f                              
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r35.0<1>:ud   r31.0<1;1,0>:ud   r109.0<1;1,0>:ud {AccWrEn,I@4}
        add3 (8|M0)              r55.0<1>:ud   r36.0<1;0>:ud     r32.0<1;0>:ud     r110.0<1>:ud     {I@2}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r74.1<2>:ud   r55.0<1;1,0>:ud                  {I@2}
        add3 (8|M8)              r56.0<1>:ud   acc0.0<1;0>:ud    r33.0<1;0>:ud     r111.0<1>:ud    
// Half 0: for each of the word's eight nibbles, compare the index with 3, 7 and 11, select the codebook dword, and
// shift its byte to the top (the arithmetic shift by 24 sign-extends it). send $5, $6: x for word half 1.
        shr (16|M0)              r78.0<1>:ud   r25.0<1;1,0>:ud   24:w               {$0.dst}
        and (16|M0)              r82.0<1>:d    r78.0<1;1,0>:d    15:w               {Compacted,I@1}
        shr (16|M0)              r80.0<1>:ud   r25.0<1;1,0>:ud   16:w              
        cmp (16|M0)   (gt)f1.0   null<1>:d     r82.0<1;1,0>:ud   0x3:uw              {I@2}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r82.0<1;1,0>:ud   0xB:uw             
        and (16|M0)              r2.0<1>:d     r80.0<1;1,0>:d    15:w               {Compacted,I@3}
        mov (8|M0)               r74.0<2>:d    r34.0<1;1,0>:d                  
        shr (16|M0)              r86.0<1>:ud   r25.0<1;1,0>:ud   8:w              
        mov (8|M8)               r76.1<2>:ud   r56.0<1;1,0>:ud                 
(f1.0)  sel (16|M0)              r18.0<1>:d    r6.0<0;1,0>:d     -1079142271:d               {F@1}
(f0.1)  sel (16|M0)              r22.0<1>:d    r7.0<0;1,0>:d     639175937:d              
        mov (8|M8)               r76.0<2>:d    r35.0<1;1,0>:d                  
        cmp (16|M0)   (gt)f1.0   r20.0<1>:ud   r82.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (lt)f0.1   r34.0<1>:d    r25.0<1;1,0>:d    0:w              
        cmp (16|M0)   (gt)f1.0   null<1>:d     r2.0<1;1,0>:ud    0xB:uw              {I@7}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r2.0<1;1,0>:ud    0x3:uw             
        shr (16|M0)              r84.0<1>:ud   r25.0<1;1,0>:ud   20:w              
        cmp (16|M0)   (gt)f0.0   null<1>:d     r25.0<1;1,0>:ud   0x3FFFFFFF:ud             
        cmp (16|M0)   (gt)f1.1   null<1>:d     r25.0<1;1,0>:ud   0xBFFFFFFF:ud             
        and (16|M0)              r10.0<1>:d    r86.0<1;1,0>:d    15:w               {Compacted}
        shl (16|M0)              r14.0<1>:d    r78.0<1;1,0>:d    3:w               {Compacted}
        shl (16|M0)              r47.0<1>:d    r80.0<1;1,0>:d    3:w               {Compacted,$2.src}
        and (16|M0)              r4.0<1>:d     r84.0<1;1,0>:d    15:w               {Compacted,I@6}
(f0.1)  sel (16|M0)              r78.0<1>:d    r6.0<0;1,0>:d     -1079142271:d              
(f1.0)  sel (16|M0)              r80.0<1>:d    r7.0<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f0.1   null<1>:d     r10.0<1;1,0>:ud   0x3:uw              {I@6}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r10.0<1;1,0>:ud   0xB:uw             
        shr (16|M0)              r88.0<1>:ud   r25.0<1;1,0>:ud   12:w              
        and (16|M0)              r41.0<1>:d    r25.0<1;1,0>:d    15:w               {Compacted}
(f0.0)  sel (16|M0)              r36.0<1>:d    r6.0<0;1,0>:d     -1079142271:d              
(f1.1)  sel (16|M0)              r38.0<1>:d    r7.0<0;1,0>:d     639175937:d               {$1.src}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r4.0<1;1,0>:ud    0x3:uw              {I@7}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r4.0<1;1,0>:ud    0xB:uw             
        shr (16|M0)              r16.0<1>:ud   r25.0<1;1,0>:ud   25:w              
        bfn.0xD8 (16|M0)         r45.0<1>:ud   r20.0<1;0>:ud     r22.0<1;0>:ud     r18.0<1>:ud      {$4.src} // s0&s1|~s0&s2
        and (16|M0)              r12.0<1>:d    r88.0<1;1,0>:d    15:w               {Compacted,I@7}
(f0.1)  sel (16|M0)              r18.0<1>:d    r6.0<0;1,0>:d     -1079142271:d              
(f1.0)  sel (16|M0)              r22.0<1>:d    r7.0<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f0.1   r20.0<1>:ud   r4.0<1;1,0>:ud    0x7:uw             
        cmp (16|M0)   (gt)f1.0   null<1>:d     r41.0<1;1,0>:ud   0x3:uw              {I@7}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r41.0<1;1,0>:ud   0xB:uw             
        shr (16|M0)              r8.0<1>:ud    r25.0<1;1,0>:ud   4:w              
        shl (16|M0)              r53.0<1>:d    r84.0<1;1,0>:d    3:w               {Compacted,$3.src}
        bfn.0xD8 (16|M0)         r51.0<1>:ud   r34.0<1;0>:ud     r38.0<1;0>:ud     r36.0<1>:ud      // s0&s1|~s0&s2
(f0.0)  sel (16|M0)              r82.0<1>:d    r6.0<0;1,0>:d     -1079142271:d              
        bfn.0x78 (16|M0)         r55.0<1>:ud   r16.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
        cmp (16|M0)   (gt)f0.0   r84.0<1>:ud   r2.0<1;1,0>:ud    0x7:uw             
(f1.1)  sel (16|M0)              r2.0<1>:d     r7.0<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f0.0   null<1>:d     r12.0<1;1,0>:ud   0x3:uw             
        cmp (16|M0)   (gt)f1.1   null<1>:d     r12.0<1;1,0>:ud   0xB:uw             
        bfn.0x78 (16|M0)         r49.0<1>:ud   r14.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
        and (16|M0)              r43.0<1>:d    r8.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (16|M0)              r16.0<1>:d    r88.0<1;1,0>:d    3:w               {Compacted}
        shl (16|M0)              r55.0<1>:d    r51.0<1;1,0>:d    r55.0<1;1,0>:d   {Compacted,I@7}
        shl (16|M0)              r14.0<1>:d    r86.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xD8 (16|M0)         r51.0<1>:ud   r20.0<1;0>:ud     r2.0<1;0>:ud      r82.0<1>:ud      {I@7} // s0&s1|~s0&s2
(f1.0)  sel (16|M0)              r86.0<1>:d    r6.0<0;1,0>:d     -1079142271:d              
(f0.1)  sel (16|M0)              r2.0<1>:d     r7.0<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f1.0   r88.0<1>:ud   r12.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (gt)f0.1   r4.0<1>:ud    r41.0<1;1,0>:ud   0x7:uw             
        bfn.0x78 (16|M0)         r36.0<1>:ud   r47.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
(f0.0)  sel (16|M0)              r38.0<1>:d    r6.0<0;1,0>:d     -1079142271:d              
        shl (16|M0)              r49.0<1>:d    r45.0<1;1,0>:d    r49.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r82.0<1>:d    r25.0<1;1,0>:d    3:w               {Compacted}
(f1.1)  sel (16|M0)              r47.0<1>:d    r7.0<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f0.0   r45.0<1>:ud   r10.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (gt)f1.1   null<1>:d     r43.0<1;1,0>:ud   0xB:uw             
        cmp (16|M0)   (gt)f0.0   null<1>:d     r43.0<1;1,0>:ud   0x3:uw             
        bfn.0xD8 (16|M0)         r34.0<1>:ud   r84.0<1;0>:ud     r80.0<1;0>:ud     r78.0<1>:ud      // s0&s1|~s0&s2
        bfn.0x78 (16|M0)         r41.0<1>:ud   r82.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      {I@6} // (~s0|~s1)^~s2
        bfn.0xD8 (16|M0)         r20.0<1>:ud   r88.0<1;0>:ud     r47.0<1;0>:ud     r38.0<1>:ud      {I@6} // s0&s1|~s0&s2
        shl (16|M0)              r84.0<1>:d    r8.0<1;1,0>:d     3:w               {Compacted}
        bfn.0xD8 (16|M0)         r38.0<1>:ud   r4.0<1;0>:ud      r2.0<1;0>:ud      r86.0<1>:ud      // s0&s1|~s0&s2
        cmp (16|M0)   (gt)f1.0   r8.0<1>:ud    r43.0<1;1,0>:ud   0x7:uw             
        bfn.0x78 (16|M0)         r12.0<1>:ud   r14.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
        bfn.0xD8 (16|M0)         r10.0<1>:ud   r45.0<1;0>:ud     r22.0<1;0>:ud     r18.0<1>:ud      {I@7} // s0&s1|~s0&s2
        shl (16|M0)              r41.0<1>:d    r38.0<1;1,0>:d    r41.0<1;1,0>:d   {Compacted,I@4}
(f0.0)  sel (16|M0)              r14.0<1>:d    r6.0<0;1,0>:d     -1079142271:d              
(f1.1)  sel (16|M0)              r18.0<1>:d    r7.0<0;1,0>:d     639175937:d              
        bfn.0x78 (16|M0)         r78.0<1>:ud   r53.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
        bfn.0x78 (16|M0)         r45.0<1>:ud   r84.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
        asr (16|M0)              r41.0<1>:d    r41.0<1;1,0>:d    24:w               {Compacted,I@5}
        bfn.0xD8 (16|M0)         r43.0<1>:ud   r8.0<1;0>:ud      r18.0<1;0>:ud     r14.0<1>:ud      {I@4} // s0&s1|~s0&s2
(W)     mov (1|M0)               r6.1<1>:d     r40.1<0;1,0>:uw                  {$1.dst}
        asr (16|M0)              r55.0<1>:d    r55.0<1;1,0>:d    24:w               {Compacted}
        asr (16|M0)              r49.0<1>:d    r49.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r36.0<1>:d    r34.0<1;1,0>:d    r36.0<1;1,0>:d   {Compacted}
        bfn.0x78 (16|M0)         r22.0<1>:ud   r16.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
        shl (16|M0)              r78.0<1>:d    r51.0<1;1,0>:d    r78.0<1;1,0>:d   {Compacted,I@7}
        shl (16|M0)              r45.0<1>:d    r43.0<1;1,0>:d    r45.0<1;1,0>:d   {Compacted,I@7}
        mov (16|M0)              r8.0<1>:f     r41.0<1;1,0>:d                   {Compacted}
        addc (8|M0)              r42.0<1>:ud   r30.0<1;1,0>:ud   r112.0<1;1,0>:ud {AccWrEn,Compacted,F@1}
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted}
        shr (16|M0)              r80.0<1>:ud   r6.1<0;1,0>:ud    r98.0<1;1,0>:d   {I@7}
        mov (16|M0)              r47.0<1>:f    r49.0<1;1,0>:d                   {Compacted,I@7}
        asr (16|M0)              r36.0<1>:d    r36.0<1;1,0>:d    24:w               {Compacted,I@7}
        shl (16|M0)              r22.0<1>:d    r20.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@7}
        asr (16|M0)              r78.0<1>:d    r78.0<1;1,0>:d    24:w               {Compacted,I@7}
        asr (16|M0)              r45.0<1>:d    r45.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r49.0<1>:f    r55.0<1;1,0>:d                   {Compacted}
        addc (8|M8)              r43.0<1>:ud   r31.0<1;1,0>:ud   r113.0<1;1,0>:ud {AccWrEn}
        asr (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    24:w               {Compacted,I@7}
        shl (16|M0)              r80.0<1>:d    r80.0<1;1,0>:d    4:w               {Compacted,I@7}
// Half 0's dot: multiply and add the eight codebook values with the two float4s of x. The sub-block scale is
// (low nibble | high pair << 4) - 32, times d.
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              r53.0<1>:f    r64.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,F@2}
        asr (16|M0)              r22.0<1>:d    r22.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (16|M0)              r82.0<1>:f    r78.0<1;1,0>:d                   {Compacted,I@7}
        mov (16|M0)              r10.0<1>:f    r45.0<1;1,0>:d                   {Compacted,I@6}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (16|M0)              acc2.0<1>:f   r72.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,F@4}
        mov (16|M0)              r55.0<1>:f    r36.0<1;1,0>:d                   {Compacted}
        mov (8|M8)               r45.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@3}
        shr (16|M0)              r51.0<1>:ud   r57.0<0;1,0>:ud   r96.0<1;1,0>:d   {$4.dst}
        mov (16|M0)              r86.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@5}
        and (16|M0)              r80.0<1>:d    r80.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (16|M0)              r88.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@4}
        add3 (8|M0)              r46.0<1>:ud   r44.0<1;0>:ud     r32.0<1;0>:ud     r114.0<1>:ud    
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   r53.0<1;0>:f      r62.0<1;0>:f      r55.0<1>:f       {Compacted,A@4}
        add3 (8|M8)              r47.0<1>:ud   r45.0<1;0>:ud     r33.0<1;0>:ud     r115.0<1>:ud    
        bfn.0xF8 (16|M0)         r80.0<1>:ud   r51.0<1;0>:ud     r91.6<0;0>:ud     r80.0<1>:ud      {I@3} // s0&s1|s2
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r88.0<1>:f       {F@3}
        mov (8|M0)               r48.1<2>:ud   r46.0<1;1,0>:ud                  {I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r86.0<1>:f      
        mov (8|M8)               r50.1<2>:ud   r47.0<1;1,0>:ud                  {I@3}
        mov (8|M0)               r48.0<2>:d    r42.0<1;1,0>:d                  
        mov (8|M8)               r50.0<2>:d    r43.0<1;1,0>:d                  
        shr (16|M0)              r84.0<1>:ud   r57.0<0;1,0>:ud   r102.0<1;1,0>:d 
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r10.0<1>:f      
        send.ugm (16|M0)         r60      r48     null:0  0x0            0x08883580           {A@1,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r8.0<1>:f       
// Half 1: the same lookup for the second word, interleaved with adding half 0 (scaled) into the sum.
        send.ugm (16|M0)         r52      r74     null:0  0x0            0x08883580           {A@1,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shr (16|M0)              r34.0<1>:ud   r6.1<0;1,0>:ud    r104.0<1;1,0>:d 
        shr (16|M0)              r68.0<1>:ud   r27.0<1;1,0>:ud   24:w              
        shl (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted,I@2}
        and (16|M0)              r72.0<1>:d    r68.0<1;1,0>:d    15:w               {Compacted,I@2}
        shr (16|M0)              r70.0<1>:ud   r27.0<1;1,0>:ud   16:w              
        add (16|M0)              r80.0<1>:d    r80.0<1;1,0>:d    -32:w               {Compacted}
        and (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    48:w               {Compacted,I@4}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r72.0<1;1,0>:ud   0x3:uw              {I@4}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r72.0<1;1,0>:ud   0xB:uw             
        mov (16|M0)              r16.0<1>:f    r80.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (16|M0)         r34.0<1>:ud   r84.0<1;0>:ud     r91.6<0;0>:ud     r34.0<1>:ud      {I@3} // s0&s1|s2
        and (16|M0)              r80.0<1>:d    r70.0<1;1,0>:d    15:w               {Compacted,F@1}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r27.0<1;1,0>:ud   0x3FFFFFFF:ud             
        cmp (16|M0)   (gt)f0.0   null<1>:d     r27.0<1;1,0>:ud   0xBFFFFFFF:ud             
(W)     mov (1|M0)               r18.0<1>:f    r40.0<0;1,0>:hf                 
        shr (16|M0)              r74.0<1>:ud   r27.0<1;1,0>:ud   20:w               {$6.src}
        shr (16|M0)              r76.0<1>:ud   r27.0<1;1,0>:ud   8:w              
(f1.1)  sel (16|M0)              r8.0<1>:d     r6.0<0;1,0>:d     -1079142271:d              
        add (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    -32:w               {Compacted,I@7}
        cmp (16|M0)   (gt)f1.1   r10.0<1>:ud   r72.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (lt)f1.1   r14.0<1>:d    r27.0<1;1,0>:d    0:w              
        cmp (16|M0)   (gt)f1.1   null<1>:d     r80.0<1;1,0>:ud   0xB:uw              {I@7}
        add (16|M0)              r19.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(f1.0)  sel (16|M0)              r12.0<1>:d    r7.0<0;1,0>:d     639175937:d              
        mul (16|M0)              acc0.0<1>:f   r18.0<0;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@2}
        and (16|M0)              r82.0<1>:d    r74.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (16|M0)              r86.0<1>:d    r76.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (16|M0)              r36.0<1>:f    r34.0<1;1,0>:d                   {Compacted,I@7}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r80.0<1;1,0>:ud   0x3:uw             
        shr (16|M0)              r78.0<1>:ud   r27.0<1;1,0>:ud   12:w              
(f1.1)  sel (16|M0)              r48.0<1>:d    r7.0<0;1,0>:d     639175937:d               {$5.src}
        mad (16|M0)              r40.0<1>:f    r94.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted,F@3}
(f0.1)  sel (16|M0)              r16.0<1>:d    r6.0<0;1,0>:d     -1079142271:d               {F@3}
        mul (16|M0)              r38.0<1>:f    r18.0<0;1,0>:f    r36.0<1;1,0>:f   {Compacted,F@2}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r86.0<1;1,0>:ud   0xB:uw              {I@5}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r82.0<1;1,0>:ud   0x3:uw             
(f0.0)  sel (16|M0)              r18.0<1>:d    r7.0<0;1,0>:d     639175937:d               {F@1}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r82.0<1;1,0>:ud   0xB:uw             
        and (16|M0)              r88.0<1>:d    r78.0<1;1,0>:d    15:w               {Compacted,I@7}
(f1.0)  sel (16|M0)              r46.0<1>:d    r6.0<0;1,0>:d     -1079142271:d              
        and (16|M0)              r20.0<1>:d    r27.0<1;1,0>:d    15:w               {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r86.0<1;1,0>:ud   0x3:uw             
        shl (16|M0)              r2.0<1>:d     r68.0<1;1,0>:d    3:w               {Compacted}
        shl (16|M0)              r31.0<1>:d    r70.0<1;1,0>:d    3:w               {Compacted}
        shr (16|M0)              r84.0<1>:ud   r27.0<1;1,0>:ud   4:w              
(f0.1)  sel (16|M0)              r50.0<1>:d    r6.0<0;1,0>:d     -1079142271:d              
(f0.0)  sel (16|M0)              r70.0<1>:d    r7.0<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f0.1   r68.0<1>:ud   r80.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (gt)f0.0   null<1>:d     r88.0<1;1,0>:ud   0xB:uw              {I@7}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r88.0<1;1,0>:ud   0x3:uw             
(f1.1)  sel (16|M0)              r80.0<1>:d    r7.0<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f1.1   null<1>:d     r20.0<1;1,0>:ud   0x3:uw              {I@7}
        shr (16|M0)              r4.0<1>:ud    r27.0<1;1,0>:ud   25:w              
        shl (16|M0)              r42.0<1>:d    r74.0<1;1,0>:d    3:w               {Compacted}
        shl (16|M0)              r72.0<1>:d    r76.0<1;1,0>:d    3:w               {Compacted}
        and (16|M0)              r22.0<1>:d    r84.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (16|M0)              r74.0<1>:d    r78.0<1;1,0>:d    3:w               {Compacted}
(f1.0)  sel (16|M0)              r76.0<1>:d    r6.0<0;1,0>:d     -1079142271:d              
        cmp (16|M0)   (gt)f1.0   r78.0<1>:ud   r82.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (gt)f1.0   null<1>:d     r20.0<1;1,0>:ud   0xB:uw             
        bfn.0xD8 (16|M0)         r29.0<1>:ud   r10.0<1;0>:ud     r12.0<1;0>:ud     r8.0<1>:ud       // s0&s1|~s0&s2
        bfn.0xD8 (16|M0)         r35.0<1>:ud   r14.0<1;0>:ud     r18.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        bfn.0x78 (16|M0)         r33.0<1>:ud   r2.0<1;0>:ud      r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
        bfn.0x78 (16|M0)         r44.0<1>:ud   r4.0<1;0>:ud      r91.5<0;0>:ud     r91.5<0>:ud      {I@7} // (~s0|~s1)^~s2
(f1.1)  sel (16|M0)              r24.0<1>:d    r6.0<0;1,0>:d     -1079142271:d              
(f0.0)  sel (16|M0)              r10.0<1>:d    r7.0<0;1,0>:d     639175937:d              
        shl (16|M0)              r16.0<1>:d    r27.0<1;1,0>:d    3:w               {Compacted}
(f0.1)  sel (16|M0)              r4.0<1>:d     r6.0<0;1,0>:d     -1079142271:d              
        cmp (16|M0)   (gt)f0.0   null<1>:d     r22.0<1;1,0>:ud   0x3:uw             
        cmp (16|M0)   (gt)f1.1   r26.0<1>:ud   r88.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (gt)f0.1   r8.0<1>:ud    r86.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (gt)f0.1   null<1>:d     r22.0<1;1,0>:ud   0xB:uw             
        bfn.0xD8 (16|M0)         r82.0<1>:ud   r68.0<1;0>:ud     r48.0<1;0>:ud     r46.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (16|M0)         r12.0<1>:ud   r78.0<1;0>:ud     r70.0<1;0>:ud     r50.0<1>:ud      // s0&s1|~s0&s2
        bfn.0x78 (16|M0)         r14.0<1>:ud   r42.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
        shl (16|M0)              r33.0<1>:d    r29.0<1;1,0>:d    r33.0<1;1,0>:d   {Compacted}
        bfn.0x78 (16|M0)         r2.0<1>:ud    r31.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
        shl (16|M0)              r44.0<1>:d    r35.0<1;1,0>:d    r44.0<1;1,0>:d   {Compacted}
(f1.0)  sel (16|M0)              r28.0<1>:d    r7.0<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f1.1   r30.0<1>:ud   r20.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (gt)f1.0   r35.0<1>:ud   r22.0<1;1,0>:ud   0x7:uw             
        shl (16|M0)              r18.0<1>:d    r84.0<1;1,0>:d    3:w               {Compacted}
        bfn.0x78 (16|M0)         r46.0<1>:ud   r72.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
(f0.0)  sel (16|M0)              r48.0<1>:d    r6.0<0;1,0>:d     -1079142271:d              
        bfn.0xD8 (16|M0)         r68.0<1>:ud   r26.0<1;0>:ud     r10.0<1;0>:ud     r4.0<1>:ud       // s0&s1|~s0&s2
(f0.1)  sel (16|M0)              r50.0<1>:d    r7.0<0;1,0>:d     639175937:d              
        bfn.0x78 (16|M0)         r70.0<1>:ud   r74.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
        bfn.0xD8 (16|M0)         r42.0<1>:ud   r8.0<1;0>:ud      r80.0<1;0>:ud     r76.0<1>:ud      // s0&s1|~s0&s2
        shl (16|M0)              r14.0<1>:d    r12.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
        asr (16|M0)              r33.0<1>:d    r33.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r2.0<1>:d     r82.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        asr (16|M0)              r44.0<1>:d    r44.0<1;1,0>:d    24:w               {Compacted}
        bfn.0x78 (16|M0)         r78.0<1>:ud   r18.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      {I@7} // (~s0|~s1)^~s2
        bfn.0xD8 (16|M0)         r72.0<1>:ud   r30.0<1;0>:ud     r28.0<1;0>:ud     r24.0<1>:ud      // s0&s1|~s0&s2
        bfn.0x78 (16|M0)         r74.0<1>:ud   r16.0<1;0>:ud     r91.5<0;0>:ud     r91.5<0>:ud      // (~s0|~s1)^~s2
        shl (16|M0)              r70.0<1>:d    r68.0<1;1,0>:d    r70.0<1;1,0>:d   {Compacted,I@7}
        shl (16|M0)              r46.0<1>:d    r42.0<1;1,0>:d    r46.0<1;1,0>:d   {Compacted,I@7}
        bfn.0xD8 (16|M0)         r76.0<1>:ud   r35.0<1;0>:ud     r50.0<1;0>:ud     r48.0<1>:ud      // s0&s1|~s0&s2
        asr (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (16|M0)              r80.0<1>:f    r33.0<1;1,0>:d                   {Compacted,I@7}
        asr (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     24:w               {Compacted,I@7}
        mov (16|M0)              r82.0<1>:f    r44.0<1;1,0>:d                   {Compacted,I@7}
        shl (16|M0)              r74.0<1>:d    r72.0<1;1,0>:d    r74.0<1;1,0>:d   {Compacted,I@6}
        asr (16|M0)              r70.0<1>:d    r70.0<1;1,0>:d    24:w               {Compacted,I@6}
        asr (16|M0)              r46.0<1>:d    r46.0<1;1,0>:d    24:w               {Compacted,I@6}
        shl (16|M0)              r78.0<1>:d    r76.0<1;1,0>:d    r78.0<1;1,0>:d   {Compacted,I@6}
        mov (16|M0)              r88.0<1>:f    r14.0<1;1,0>:d                   {Compacted,I@6}
// Half 1's dot and scale; r94 = sum + both halves. Advance the block address by 136 and loop while b < blocks.
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              acc2.0<1>:f   r58.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted,F@3}
        mov (16|M0)              r86.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@5}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (16|M0)              acc0.0<1>:f   r66.0<1;1,0>:f    r82.0<1;1,0>:f   {Compacted,F@4}
        asr (16|M0)              r74.0<1>:d    r74.0<1;1,0>:d    24:w               {Compacted,I@4}
        mov (16|M0)              r4.0<1>:f     r70.0<1;1,0>:d                   {Compacted,I@4}
        asr (16|M0)              r78.0<1>:d    r78.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r2.0<1>:f     r46.0<1;1,0>:d                   {Compacted}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r86.0<1>:f       {F@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r88.0<1>:f      
(W)     add (1|M0)               r91.7<1>:d    r91.7<0;1,0>:d    1:w              
        mov (16|M0)              r23.0<1>:f    r74.0<1;1,0>:d                   {Compacted,I@3}
        mov (16|M0)              r25.0<1>:f    r78.0<1;1,0>:d                   {Compacted,I@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r54.0<1;0>:f      r2.0<1>:f        {F@5}
        mad (16|M0)              r16.0<1>:f    acc0.0<1;0>:f     r62.0<1;0>:f      r4.0<1>:f       
(W)     addc (1|M0)              r116.0<1>:ud  r93.1<0;1,0>:ud   0x88:ud              {AccWrEn,A@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r91.7<0;1,0>:ud   r91.1<0;1,0>:ud  {I@2}
        mad (16|M0)              r18.0<1>:f    acc2.0<1;0>:f     r52.0<1;0>:f      r23.0<1>:f
        mad (16|M0)              acc2.0<1>:f   r16.0<1;0>:f      r60.0<1;0>:f      r25.0<1>:f       {Compacted}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (16|M0)              acc0.0<1>:f   r18.0<1;1,0>:f    acc2.0<1;1,0>:f  {A@1}
(W)     add (1|M0)               r91.2<1>:ud   r22.0<0;1,0>:ud   r91.2<0;1,0>:ud 
        mad (16|M0)              r94.0<1>:f    r40.0<1;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
(~f0.1) goto (16|M0)                         L5008                  L5008                
L4976:
(W)     mov (1|M0)               r93.1<1>:d    r116.0<0;1,0>:d                 
(W)     jmpi                                 L736                                
L5008:
        join (16|M0)                         L5248                                
// Row done: add the 16 lane sums pairwise (8, 4, 2, 1), as sub_group_reduce_add does.
L5024:
// The upper eight sums go to r8, out of r2's bank.
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud
        mov (8|M0)               r2.0<1>:ud    r94.0<1;1,0>:ud                  {A@1}
        mov (8|M8)               r8.0<1>:ud    r95.0<1;1,0>:ud
(W)     add (8|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r92.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r9.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.1<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r118.0<1>:f   r7.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L5248                  L5248                
// Lane 0 only: send $7 stores y[row].
L5160:
(W)     shl (1|M0)               r2.0<1>:d     r91.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r91.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r2.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.0<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r118:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5248:
        join (16|M0)                         L5264                                
// End of thread.
L5264:
(W)     mov (8|M0)               r127.0<1>:f   r90.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5288:
(W)     mov (16|M0)              null<1>:ud    0xB09C1674:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE04ACE3D:ud                             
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
