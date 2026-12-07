// dense_q5k: y[row] = dot(Q5_K row, x) in FP32 (baseline shaders/ze/dense_q5k.cl).
// Arguments (r1): x = r1.0-1, weights = r1.2-3, y = r1.4-5, k = r1.6, n = r1.7. 64-bit addresses are dword pairs.
// SIMD16 logical subgroup (two native SIMD8 halves), one output row per thread, eight threads per group.
// A block is 176 bytes: FP16 d, dmin, 12 scale bytes, 32 bytes of fifth bits (bit j of byte i is value i of sub-block j),
// 128 nibble bytes.
// Registers: r98 thread header; r108 lane ids; r109.4 blocks (k / 256), r109.5 row, r109.0 block index, r109.14/.15 d and
// dmin (FP16); r99.0-2 scale dwords, .3 = 15, .4-5 block address, .6 dmin and .7 d (float); r46-r49 the lane's nibble words
// lane and lane + 16; r54-r61 the lane's fifth-bit word and its bytes; r66-r72 sub-block numbers (shift counts);
// r74-r97 per-lane offsets and shifts; r82 the running sum.
// Prologue: row = group * 8 + subgroup; rows >= n exit.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r98.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r98.1<0;1,0>:d    3:w               {Compacted,A@1}
(W)     add (1|M0)               r109.5<1>:d   r98.8<0;1,0>:ub   r2.0<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r109.5<0;1,0>:ud  r1.7<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L4752                  L4752                
// blocks = k / 256; block address = weights + row * blocks * 176.
L136:
(W)     shr (1|M0)               r109.4<1>:ud  r1.6<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r108.0<1>:w   0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r109.5<0;1,0>:ud  r109.8<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r109.5<0;1,0>:ud  r109.4<0;1,0>:ud {AccWrEn}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r109.4<0;1,0>:d   0:w               {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0xB0:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xB0:uw              {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W)     add (8|M0)               r108.8<1>:w   r108.0<1;1,0>:w   8:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     addc (1|M0)              r99.0<1>:ud   r4.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r99.5<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.0) goto (16|M0)                         L384                  L384                
L352:
        mov (16|M0)              r82.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L384                  L4496                
L384:
        join (16|M0)                         L4496                                
// Once per row: from the lane id, the offsets into x, the sub-block numbers and the scale shifts of the four pieces.
L400:
        add (16|M0)              r6.0<1>:d     r108.0<1;1,0>:uw  16:w              
        shr (16|M0)              r4.0<1>:ud    r108.0<1;1,0>:uw  2:w              
        shr (16|M0)              r6.0<1>:ud    r6.0<1;1,0>:ud    2:w               {I@2}
        shl (16|M0)              r110.0<1>:d   r108.0<1;1,0>:uw  2:w              
        and (16|M0)              r70.0<1>:d    r4.0<1;1,0>:d     6:w               {Compacted,I@3}
        or (16|M0)               r68.0<1>:d    r4.0<1;1,0>:d     1:w               {Compacted}
        or (16|M0)               r66.0<1>:d    r6.0<1;1,0>:d     1:w               {Compacted,I@4}
        and (16|M0)              r72.0<1>:d    r6.0<1;1,0>:d     14:w               {Compacted}
        shl (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     3:w               {Compacted}
        and (16|M0)              r2.0<1>:d     r110.0<1;1,0>:d   28:w               {Compacted,I@6}
        shl (16|M0)              r86.0<1>:d    r70.0<1;1,0>:d    3:w               {Compacted,I@6}
        shl (16|M0)              r84.0<1>:d    r68.0<1;1,0>:d    3:w               {Compacted,I@6}
        shl (16|M0)              r10.0<1>:d    r66.0<1;1,0>:d    3:w               {Compacted,I@6}
        cmp (16|M0)   (lt)f0.0   null<1>:w     r108.0<1;1,0>:uw  0x10:uw             
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
        shl (16|M0)              r96.0<1>:d    r70.0<1;1,0>:d    7:w               {Compacted}
        shl (16|M0)              r94.0<1>:d    r68.0<1;1,0>:d    7:w               {Compacted}
        shl (16|M0)              r90.0<1>:d    r66.0<1;1,0>:d    7:w               {Compacted}
        shl (16|M0)              r92.0<1>:d    r72.0<1;1,0>:d    7:w               {Compacted,I@7}
        and (16|M0)              r76.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted,I@7}
        add (16|M0)              r88.0<1>:d    r2.0<1;1,0>:d     16:w               {Compacted,I@7}
        and (16|M0)              r80.0<1>:d    r86.0<1;1,0>:d    16:w               {Compacted,I@7}
        and (16|M0)              r78.0<1>:d    r84.0<1;1,0>:d    24:w               {Compacted,I@7}
        and (16|M0)              r74.0<1>:d    r10.0<1;1,0>:d    24:w               {Compacted,I@7}
(W)     mov (1|M0)               r109.3<1>:d   r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r109.2<1>:d   r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r109.1<1>:d   16:w                              
(W)     mov (1|M0)               r99.3<1>:d    15:w                              
(W)     mov (1|M0)               r109.6<1>:d   28:w                              
(W)     mov (1|M0)               r109.0<1>:d   0:w                              
(W)     mov (1|M0)               r99.4<1>:d    r99.0<0;1,0>:d                  
// Block loop. send $0: d | dmin. send $1: the 3 scale dwords at block + 4. send $2: block read of the 32 nibble words at
// block + 48 (lane l gets words l and l + 16). send $3: the lane's dword of fifth bits at block + 16 + 4 * (w % 8).
L744:
(W)     addc (1|M0)              r2.0<1>:ud    r99.4<0;1,0>:ud   0x4:ud              {AccWrEn,I@1}
(W)     mov (1|M0)               r12.0<2>:d    r99.4<0;1,0>:d                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r4.0<1>:ud    r99.4<0;1,0>:ud   0x30:ud              {AccWrEn}
(W)     mov (1|M0)               r12.1<2>:d    r99.5<0;1,0>:d                  
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r99.4<0;1,0>:ud   r88.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r4.0<0;1,0>:d                    {I@4}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r99.4<0;1,0>:ud   r89.0<1;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r2.3<2>:ud    r5.0<0;1,0>:ud    r99.5<0;1,0>:ud  {I@5}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r22.0<2>:f    r2.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r22.1<2>:ud   r3.0<0;1,0>:ud    r99.5<0;1,0>:ud 
        add (8|M0)               r13.1<2>:ud   r8.0<1;1,0>:ud    r99.5<0;1,0>:ud  {I@5}
(W)     mov (2|M0)               r9.0<1>:ud    r2.2<1;1,0>:ud                   {I@4}
        add (8|M8)               r15.1<2>:ud   r10.0<1;1,0>:ud   r99.5<0;1,0>:ud  {I@4}
        mov (8|M0)               r13.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M8)               r15.0<2>:d    r7.0<1;1,0>:d                   
(W)     send.ugm (1|M0)          r18      r12     null:0  0x0            0x04100580           {A@2,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r99      r22     null:0  0x0            0x0210A580           {$1} // wr:1+0, rd:1; load.ugm.d32x3t.a64
(W)     send.ugm (1|M0)          r46      r9      null:0  0x0            0x0240E580           {$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        send.ugm (16|M0)         r54      r13     null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     shl (1|M0)               r3.1<1>:d     r109.0<0;1,0>:d   8:w               {Compacted}
        bfn.0xEA (16|M0)         r4.0<1>:ud    r3.1<0;0>:ud      r110.0<1;0>:ud    r109.6<0>:ud     {I@1} // s0|s1&s2
        shl (16|M0)              r20.0<1>:d    r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r52.0<1>:ud   r20.0<1;1,0>:ud   r109.3<0;1,0>:ud {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r50.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r109.2<0>:ud     {I@2}
        addc (8|M8)              r53.0<1>:ud   r21.0<1;1,0>:ud   r109.3<0;1,0>:ud {AccWrEn}
        add3 (8|M8)              r51.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r109.2<0>:ud    
(W)     mov (1|M0)               r109.14<1>:hf  r18.0<0;1,0>:hf                 {$0.dst}
(W)     mov (1|M0)               r109.15<1>:hf  r18.1<0;1,0>:hf                
        sync.nop                             null                             {Compacted,$3.src}
        shr (16|M0)              r14.0<1>:ud   r46.0<1;1,0>:ud   8:w               {$2.dst}
        shr (16|M0)              r12.0<1>:ud   r46.0<1;1,0>:ud   16:w              
        shr (16|M0)              r10.0<1>:ud   r46.0<1;1,0>:ud   24:w              
        shr (16|M0)              r102.0<1>:ud  r46.0<1;1,0>:ud   4:w              
        shr (16|M0)              r100.0<1>:ud  r46.0<1;1,0>:ud   12:w              
        shr (16|M0)              r44.0<1>:ud   r46.0<1;1,0>:ud   20:w              
        shr (16|M0)              r42.0<1>:ud   r46.0<1;1,0>:ud   28:w              
        shr (16|M0)              r60.0<1>:ud   r54.0<1;1,0>:ud   8:w               {$3.dst}
        shr (16|M0)              r58.0<1>:ud   r54.0<1;1,0>:ud   16:w              
        shr (16|M0)              r56.0<1>:ud   r54.0<1;1,0>:ud   24:w              
(f0.0)  goto (16|M0)                         L1552                  L1552                
// Scale and min of piece 1's sub-block: L1392 is the j >= 4 form (bits split across bytes), L1568 the j < 4 form.
L1392:
        shr (16|M0)              r4.0<1>:ud    r99.0<0;1,0>:ud   r80.0<1;1,0>:d   {$1.dst}
        shr (16|M0)              r8.0<1>:ud    r99.1<0;1,0>:ud   r80.0<1;1,0>:d  
        shr (16|M0)              r2.0<1>:ud    r99.2<0;1,0>:ud   r80.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r18.0<1>:ud   r2.0<1;0>:ud      r99.3<0;0>:ud     r4.0<1>:ud       {A@1} // s0&s1|s2
        bfn.0xF8 (16|M0)         r22.0<1>:ud   r6.0<1;0>:ud      r99.3<0;0>:ud     r8.0<1>:ud       {I@2} // s0&s1|s2
        goto (16|M0)                         L1552                  L1616                
L1552:
        join (16|M0)                         L1616                                
L1568:
        shr (16|M0)              r2.0<1>:ud    r99.0<0;1,0>:ud   r86.0<1;1,0>:d   {$1.dst}
        shr (16|M0)              r4.0<1>:ud    r99.1<0;1,0>:ud   r86.0<1;1,0>:d  
        and (16|M0)              r18.0<1>:d    r2.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (16|M0)              r22.0<1>:d    r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L1616:
        join (16|M0)                         L4496                                
// Piece 1 (half 0, low nibbles): q = nibble | fifth bit j << 4; value = q * (d * scale) - dmin * min.
// send $4: float4 of x at b * 256 + j * 32 + at. Add the dot to the sum.
L1632:
        shr (16|M0)              r6.0<1>:ud    r58.0<1;1,0>:ud   r70.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r60.0<1;1,0>:ud   r70.0<1;1,0>:d  
        shr (16|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   r70.0<1;1,0>:d  
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@3}
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@3}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,I@3}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r12.0<1;0>:ud     r99.3<0;0>:ud     r6.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r14.0<1;0>:ud     r99.3<0;0>:ud     r4.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (16|M0)         r8.0<1>:ud    r10.0<1;0>:ud     r99.3<0;0>:ud     r8.0<1>:ud       {I@3} // s0&s1|s2
        mov (16|M0)              r14.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,A@2}
        addc (8|M0)              r6.0<1>:ud    r52.0<1;1,0>:ud   r96.0<1;1,0>:ud  {AccWrEn,Compacted,F@1}
        mov (16|M0)              r18.0<1>:f    r18.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r99.7<1>:f    r109.14<0;1,0>:hf                {$1.dst}
        mov (16|M0)              r16.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r7.0<1>:ud    r53.0<1;1,0>:ud   r97.0<1;1,0>:ud  {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   r99.7<0;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r30.1<2>:ud   r8.0<1;1,0>:ud    r50.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r32.1<2>:ud   r18.0<1;1,0>:ud   r51.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r30.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M8)               r32.0<2>:d    r7.0<1;1,0>:d                   
        shr (16|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   r70.0<1;1,0>:d  
        send.ugm (16|M0)         r34      r30     null:0  0x0            0x08803580           {A@2,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@1}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@1}
        mov (16|M0)              r22.0<1>:f    r22.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r99.6<1>:f    r109.15<0;1,0>:hf               
        bfn.0xF8 (16|M0)         r2.0<1>:ud    r46.0<1;0>:ud     r99.3<0;0>:ud     r2.0<1>:ud       {I@1} // s0&s1|s2
        mov (16|M0)              r12.0<1>:f    r4.0<1;1,0>:ud                   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r99.6<0;1,0>:f    -r22.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r10.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@1}
        mad (16|M0)              r26.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r10.0<1>:f       {F@1}
        mad (16|M0)              r28.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r12.0<1>:f      
        mad (16|M0)              r2.0<1>:f     acc0.0<1;0>:f     acc2.0<1;0>:f     r14.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f      
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r38.0<1>:f       {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r36.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r34.0<1>:f      
        add (16|M0)              r82.0<1>:f    r82.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  goto (16|M0)                         L2336                  L2336                
// Scale and min for piece 2 (half 0, high nibbles).
L2176:
        shr (16|M0)              r4.0<1>:ud    r99.0<0;1,0>:ud   r78.0<1;1,0>:d  
        shr (16|M0)              r8.0<1>:ud    r99.1<0;1,0>:ud   r78.0<1;1,0>:d  
        shr (16|M0)              r2.0<1>:ud    r99.2<0;1,0>:ud   r78.0<1;1,0>:d   {F@4}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r20.0<1>:ud   r2.0<1;0>:ud      r99.3<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        bfn.0xF8 (16|M0)         r24.0<1>:ud   r6.0<1;0>:ud      r99.3<0;0>:ud     r8.0<1>:ud       {I@2} // s0&s1|s2
        goto (16|M0)                         L2336                  L2400                
L2336:
        join (16|M0)                         L2400                                
L2352:
        shr (16|M0)              r2.0<1>:ud    r99.0<0;1,0>:ud   r84.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r99.1<0;1,0>:ud   r84.0<1;1,0>:d  
        and (16|M0)              r20.0<1>:d    r2.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (16|M0)              r24.0<1>:d    r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L2400:
        join (16|M0)                         L4496                                
// Piece 2. send $5: float4 of x. Also splits the second word (r48) into bytes and nibbles.
L2416:
        shr (16|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   r68.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r60.0<1;1,0>:ud   r68.0<1;1,0>:d  
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (16|M0)              r6.0<1>:ud    r58.0<1;1,0>:ud   r68.0<1;1,0>:d  
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@3}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@3}
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r2.0<1>:ud    r102.0<1;0>:ud    r99.3<0;0>:ud     r2.0<1>:ud       {I@3} // s0&s1|s2
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r100.0<1;0>:ud    r99.3<0;0>:ud     r4.0<1>:ud       {I@3} // s0&s1|s2
        mov (16|M0)              r12.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@3}
        addc (8|M0)              r2.0<1>:ud    r52.0<1;1,0>:ud   r94.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r44.0<1;0>:ud     r99.3<0;0>:ud     r6.0<1>:ud       {I@3} // s0&s1|s2
        mov (16|M0)              r14.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r3.0<1>:ud    r53.0<1;1,0>:ud   r95.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   r68.0<1;1,0>:d  
        mov (16|M0)              r16.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@4}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r34.1<2>:ud   r4.0<1;1,0>:ud    r50.0<1;1,0>:ud  {Compacted,I@4}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        add (8|M8)               r36.1<2>:ud   r6.0<1;1,0>:ud    r51.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r34.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M8)               r36.0<2>:d    r3.0<1;1,0>:d                   
        bfn.0xEA (16|M0)         r10.0<1>:ud   r42.0<1;0>:ud     r8.0<1;0>:ud      r109.1<0>:ud     {I@4} // s0|s1&s2
        send.ugm (16|M0)         r38      r34     null:0  0x0            0x08803580           {A@1,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (16|M0)              r20.0<1>:f    r20.0<1;1,0>:ud                  {Compacted}
        mov (16|M0)              r24.0<1>:f    r24.0<1;1,0>:ud                  {Compacted}
        mov (16|M0)              r18.0<1>:f    r10.0<1;1,0>:ud                  {Compacted}
        mul (16|M0)              acc0.0<1>:f   r99.7<0;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@3}
        mul (16|M0)              acc2.0<1>:f   r99.6<0;1,0>:f    -r24.0<1;1,0>:f  {Compacted,F@3}
        mad (16|M0)              r28.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f      
        mad (16|M0)              r30.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r14.0<1>:f      
        mad (16|M0)              r32.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r16.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r18.0<1>:f       {F@6}
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw                             
        shr (16|M0)              r18.0<1>:ud   r48.0<1;1,0>:ud   8:w               {F@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r42.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r40.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r38.0<1>:f      
        shr (16|M0)              r44.0<1>:ud   r48.0<1;1,0>:ud   12:w               {F@4}
        shr (16|M0)              r42.0<1>:ud   r48.0<1;1,0>:ud   20:w               {F@3}
        shr (16|M0)              r40.0<1>:ud   r48.0<1;1,0>:ud   28:w               {F@2}
        add (16|M0)              r36.0<1>:f    r82.0<1;1,0>:f    acc0.0<1;1,0>:f 
        shr (16|M0)              r14.0<1>:ud   r48.0<1;1,0>:ud   24:w              
        shr (16|M0)              r16.0<1>:ud   r48.0<1;1,0>:ud   16:w              
        shr (16|M0)              r82.0<1>:ud   r48.0<1;1,0>:ud   4:w               {F@1}
(f1.1)  goto (16|M0)                         L3216                  L3216                
// Scale and min for piece 3 (half 1, low nibbles; j >= 4).
L3048:
        shr (16|M0)              r4.0<1>:ud    r99.0<0;1,0>:ud   r76.0<1;1,0>:d  
        shr (16|M0)              r10.0<1>:ud   r99.1<0;1,0>:ud   r76.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@2}
        shr (16|M0)              r2.0<1>:ud    r99.2<0;1,0>:ud   r76.0<1;1,0>:d  
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   2:w               {I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        shr (16|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r2.0<1;0>:ud      r99.3<0;0>:ud     r4.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (16|M0)         r10.0<1>:ud   r8.0<1;0>:ud      r99.3<0;0>:ud     r10.0<1>:ud      {I@2} // s0&s1|s2
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@2}
        mov (16|M0)              r106.0<1>:f   r10.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              r64.0<1>:f    r12.0<1;1,0>:f    r99.7<0;1,0>:f   {Compacted,F@2}
L3216:
        join (16|M0)                         L4496                                
// Piece 3. send $6: float4 of x.
L3232:
        shr (16|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   r72.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r60.0<1;1,0>:ud   r72.0<1;1,0>:d  
        shr (16|M0)              r6.0<1>:ud    r58.0<1;1,0>:ud   r72.0<1;1,0>:d  
        shr (16|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   r72.0<1;1,0>:d  
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@4}
        addc (8|M0)              r28.0<1>:ud   r52.0<1;1,0>:ud   r92.0<1;1,0>:ud  {AccWrEn,Compacted}
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@5}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@5}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,I@5}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@5}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r2.0<1>:ud    r48.0<1;0>:ud     r99.3<0;0>:ud     r2.0<1>:ud       {I@5} // s0&s1|s2
        addc (8|M8)              r29.0<1>:ud   r53.0<1;1,0>:ud   r93.0<1;1,0>:ud  {AccWrEn}
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r18.0<1;0>:ud     r99.3<0;0>:ud     r4.0<1>:ud       {I@5} // s0&s1|s2
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r16.0<1;0>:ud     r99.3<0;0>:ud     r6.0<1>:ud       {I@5} // s0&s1|s2
        bfn.0xF8 (16|M0)         r8.0<1>:ud    r14.0<1;0>:ud     r99.3<0;0>:ud     r8.0<1>:ud       {I@5} // s0&s1|s2
        mov (16|M0)              r10.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@5}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r31.1<2>:ud   r30.0<1;1,0>:ud   r50.0<1;1,0>:ud  {Compacted}
        mov (16|M0)              r12.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@5}
        mul (16|M0)              acc0.0<1>:f   r99.6<0;1,0>:f    -r106.0<1;1,0>:f {Compacted,I@2}
        mov (16|M0)              r14.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        mov (16|M0)              r16.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        add (8|M8)               r33.1<2>:ud   r2.0<1;1,0>:ud    r51.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r31.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r33.0<2>:d    r29.0<1;1,0>:d                  
        mad (16|M0)              r20.0<1>:f    acc0.0<1;0>:f     r64.0<1;0>:f      r10.0<1>:f      
        mad (16|M0)              r22.0<1>:f    acc0.0<1;0>:f     r64.0<1;0>:f      r12.0<1>:f       {F@5}
        mad (16|M0)              acc2.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r14.0<1>:f       {F@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r16.0<1>:f       {F@4}
        send.ugm (16|M0)         r4       r31     null:0  0x0            0x08803580           {A@1,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
(W)     mov (1|M0)               f1.0<1>:uw    0x0:uw                             
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r8.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r6.0<1>:f        {F@5}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r4.0<1>:f       
        add (16|M0)              r38.0<1>:f    r36.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  goto (16|M0)                         L3904                  L3904                
// Scale and min for piece 4 (half 1, high nibbles).
L3736:
        shr (16|M0)              r4.0<1>:ud    r99.0<0;1,0>:ud   r74.0<1;1,0>:d   {F@2}
        shr (16|M0)              r10.0<1>:ud   r99.1<0;1,0>:ud   r74.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@2}
        shr (16|M0)              r2.0<1>:ud    r99.2<0;1,0>:ud   r74.0<1;1,0>:d  
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   2:w               {I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        shr (16|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r2.0<1;0>:ud      r99.3<0;0>:ud     r4.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (16|M0)         r10.0<1>:ud   r8.0<1;0>:ud      r99.3<0;0>:ud     r10.0<1>:ud      {I@2} // s0&s1|s2
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@2}
        mov (16|M0)              r104.0<1>:f   r10.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              r62.0<1>:f    r12.0<1;1,0>:f    r99.7<0;1,0>:f   {Compacted,F@2}
L3904:
        join (16|M0)                         L4496                                
// Piece 4. send $7: float4 of x. Advance the block address by 176 and loop while b < blocks.
L3920:
        shr (16|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   r66.0<1;1,0>:d  
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r60.0<1;1,0>:ud   r66.0<1;1,0>:d  
        shr (16|M0)              r6.0<1>:ud    r58.0<1;1,0>:ud   r66.0<1;1,0>:d  
        addc (8|M0)              r30.0<1>:ud   r52.0<1;1,0>:ud   r90.0<1;1,0>:ud  {AccWrEn,Compacted}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@4}
        shr (16|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   r66.0<1;1,0>:d  
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@5}
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        bfn.0xF8 (16|M0)         r2.0<1>:ud    r82.0<1;0>:ud     r99.3<0;0>:ud     r2.0<1>:ud       {I@5} // s0&s1|s2
        addc (8|M8)              r31.0<1>:ud   r53.0<1;1,0>:ud   r91.0<1;1,0>:ud  {AccWrEn}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@6}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,I@6}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@6}
        mov (16|M0)              r12.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@5}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r33.1<2>:ud   r32.0<1;1,0>:ud   r50.0<1;1,0>:ud  {Compacted}
        bfn.0xEA (16|M0)         r10.0<1>:ud   r40.0<1;0>:ud     r8.0<1;0>:ud      r109.1<0>:ud     {I@5} // s0|s1&s2
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r44.0<1;0>:ud     r99.3<0;0>:ud     r4.0<1>:ud       {I@5} // s0&s1|s2
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r42.0<1;0>:ud     r99.3<0;0>:ud     r6.0<1>:ud       {I@5} // s0&s1|s2
        add (8|M8)               r35.1<2>:ud   r2.0<1;1,0>:ud    r51.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r33.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r35.0<2>:d    r31.0<1;1,0>:d                  
        mov (16|M0)              r18.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@6}
        mov (16|M0)              r14.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@5}
        mov (16|M0)              r16.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@4}
        send.ugm (16|M0)         r4       r33     null:0  0x0            0x08803580           {A@1,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r99.6<0;1,0>:f    -r104.0<1;1,0>:f {Compacted}
        mad (16|M0)              r22.0<1>:f    acc0.0<1;0>:f     r62.0<1;0>:f      r12.0<1>:f      
        mad (16|M0)              r24.0<1>:f    acc0.0<1;0>:f     r62.0<1;0>:f      r14.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r16.0<1>:f      
        mad (16|M0)              r28.0<1>:f    acc0.0<1;0>:f     r62.0<1;0>:f      r18.0<1>:f      
(W)     add (1|M0)               r109.0<1>:d   r109.0<0;1,0>:d   1:w               {Compacted}
(W)     addc (1|M0)              r99.0<1>:ud   r99.4<0;1,0>:ud   0xB0:ud              {AccWrEn,A@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r109.0<0;1,0>:ud  r109.4<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r99.5<1>:ud   r3.0<0;1,0>:ud    r99.5<0;1,0>:ud  {I@1}
        mul (16|M0)              acc0.0<1>:f   r28.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r8.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r6.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r4.0<1>:f       
        add (16|M0)              r82.0<1>:f    r38.0<1;1,0>:f    acc0.0<1;1,0>:f 
(~f0.1) goto (16|M0)                         L4496                  L4496                
L4464:
(W)     mov (1|M0)               r99.4<1>:d    r99.0<0;1,0>:d                  
(W)     jmpi                                 L744                                
L4496:
        join (16|M0)                         L4752                                
// Row done: add the 16 lane sums pairwise (8, 4, 2, 1), as sub_group_reduce_add does.
L4512:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                             
        mov (16|M0)              r2.0<1>:ud    r82.0<1;1,0>:ud                  {F@1}
(W)     add (8|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L4752                  L4752                
// Lane 0 only: send $8 stores y[row].
L4664:
(W)     shl (1|M0)               r2.0<1>:d     r109.5<0;1,0>:d   2:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r109.5<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r2.1<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4752:
        join (16|M0)                         L4768                                
// End of thread.
L4768:
(W)     mov (8|M0)               r127.0<1>:f   r98.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4792:
(W)     mov (16|M0)              null<1>:ud    0x6EB7AF3D:ud                             
(W)     mov (16|M0)              null<1>:ud    0x55A0E72F:ud                             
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
