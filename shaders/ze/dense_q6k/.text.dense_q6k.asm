// dense_q6k: y[row] = dot(Q6_K row, x) in FP32 (baseline shaders/ze/dense_q6k.cl).
// Arguments (r1): x = r1.0-1, weights = r1.2-3, y = r1.4-5, k = r1.6, n = r1.7. 64-bit addresses are dword pairs.
// SIMD16 logical subgroup (two native SIMD8 halves), one output row per thread, eight threads per group.
// A block is padded to 212 bytes: 128 low-nibble bytes, 64 bytes of top bit pairs, 16 int8 scales (one per 16 values),
// FP16 d at 208. A value is (nibble | pair << 4) - 32, times d * scale.
// Registers: r89 thread header; r91 lane ids; r90.0 row, r90.1 blocks, r90.2 block address high dword, .5 = 48, .6 = 15;
// r92.1 block index, r92.2 block address low dword; r59-r62 the lane's low-byte words lane and lane + 16; r44 and r56 its
// top-pair words of the two halves; r95-r114 per-lane offsets and shifts; r93 the running sum.
// Prologue: row = group * 8 + subgroup; rows >= n exit.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r89.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r89.1<0;1,0>:d    3:w               {Compacted,A@1}
(W)     add (1|M0)               r90.0<1>:d    r89.8<0;1,0>:ub   r2.0<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r90.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L4320                  L4320                
// blocks = k / 256; block address = weights + row * blocks * 212.
L136:
(W)     shr (1|M0)               r90.1<1>:ud   r1.6<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r91.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r90.0<0;1,0>:ud   r90.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r90.0<0;1,0>:ud   r90.1<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r90.1<0;1,0>:d    0:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0xD4:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
(W)     add (8|M0)               r91.8<1>:w    r91.0<1;1,0>:w    8:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     addc (1|M0)              r92.0<1>:ud   r4.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r90.2<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.1) goto (16|M0)                         L392                  L392                
L360:
        mov (16|M0)              r93.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L392                  L4080                
L392:
        join (16|M0)                         L4080                                
// Once per row: from the lane id, the offsets into the block (top pairs, scales) and into x, and the pair shifts.
L408:
        mov (16|M0)              r95.0<1>:d    r91.0<1;1,0>:uw                 
        shr (16|M0)              r2.0<1>:ud    r95.0<1;1,0>:ud   3:w               {I@1}
        shl (16|M0)              r8.0<1>:d     r2.0<1;1,0>:d     5:w               {Compacted,I@1}
        shl (16|M0)              r95.0<1>:d    r95.0<1;1,0>:d    2:w               {Compacted}
        shl (16|M0)              r105.0<1>:d   r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        and (16|M0)              r4.0<1>:d     r95.0<1;1,0>:d    28:w               {Compacted,I@2}
(W)     mov (1|M0)               r10.0<1>:hf   0.0:hf                             
        shr (16|M0)              r107.0<1>:ud  r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r111.0<1>:ud  r105.0<1;1,0>:ud  0x200:ud              {AccWrEn,Compacted,I@3}
        shl (16|M0)              r97.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted}
        shr (16|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    4:w               {I@4}
        add3 (8|M0)              r113.0<1>:ud  acc0.0<1;0>:ud    r10.0<0;0>:uw     r107.0<1>:ud     {A@1}
        addc (8|M8)              r112.0<1>:ud  r106.0<1;1,0>:ud  0x200:ud              {AccWrEn}
        mov (16|M0)              r93.0<1>:f    0.0:f                               {Compacted}
        add (16|M0)              r101.0<1>:d   r4.0<1;1,0>:d     128:w               {Compacted}
        add (16|M0)              r99.0<1>:d    r97.0<1;1,0>:d    4:w               {Compacted,I@5}
        add (16|M0)              r109.0<1>:d   r97.0<1;1,0>:d    8:w               {Compacted}
        add (16|M0)              r103.0<1>:d   r6.0<1;1,0>:d     192:w               {Compacted,I@6}
(W)     mov (1|M0)               r90.3<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r90.4<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r90.5<1>:d    48:w                              
(W)     mov (1|M0)               r90.6<1>:d    15:w                              
(W)     mov (1|M0)               r90.7<1>:d    28:w                              
(W)     mov (1|M0)               r92.1<1>:d    0:w                              
(W)     mov (1|M0)               r92.2<1>:d    r92.0<0;1,0>:d                  
        add3 (8|M8)              r114.0<1>:ud  acc0.0<1;0>:ud    r10.0<0;0>:uw     r108.0<1>:ud    
// Block loop. Addresses first. send $0: the lane's top-pair dword of half 0 (block + 128 + at). send $1: block read of
// 128 low-nibble bytes (lane l gets words l and l + 16). send $2 and $3: float4 of x for the first two parts of half 0.
// send $4, $6, $7: one int8 scale per lane for three of the half-0 and half-1 parts. send $5: d (FP16 at block + 208).
// send $8: the lane's top-pair dword of half 1.
L736:
(W)     addc (1|M0)              r2.0<1>:ud    r92.2<0;1,0>:ud   0xD0:ud              {AccWrEn,I@2}
(W)     shl (1|M0)               r10.0<1>:d    r92.1<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r4.0<1>:ud    r92.2<0;1,0>:ud   r101.0<1;1,0>:ud {AccWrEn,Compacted}
        bfn.0xEA (16|M0)         r13.0<1>:ud   r10.0<0;0>:ud     r95.0<1;0>:ud     r90.7<0>:ud      {I@3} // s0|s1&s2
        add (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud  r90.2<0;1,0>:ud 
        addc (8|M8)              r5.0<1>:ud    r92.2<0;1,0>:ud   r102.0<1;1,0>:ud {AccWrEn}
        mov (8|M0)               r39.0<2>:d    r4.0<1;1,0>:d                    {I@4}
        add (8|M8)               r7.0<1>:ud    acc0.0<1;1,0>:ud  r90.2<0;1,0>:ud 
        addc (8|M0)              r8.0<1>:ud    r92.2<0;1,0>:ud   r103.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M8)               r41.0<2>:d    r5.0<1;1,0>:d                    {I@4}
        add (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r90.2<0;1,0>:ud 
        addc (8|M8)              r9.0<1>:ud    r92.2<0;1,0>:ud   r104.0<1;1,0>:ud {AccWrEn}
        mov (8|M0)               r39.1<2>:d    r6.0<1;1,0>:d                   
        mov (8|M8)               r41.1<2>:d    r7.0<1;1,0>:d                    {I@6}
        add (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r90.2<0;1,0>:ud 
        addc (8|M0)              r15.0<1>:ud   r8.0<1;1,0>:ud    r97.0<1;1,0>:ud  {AccWrEn,Compacted,I@7}
        send.ugm (16|M0)         r44      r39     null:0  0x0            0x08200580           {A@3,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r17.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<1;1,0>:ud 
        addc (8|M8)              r16.0<1>:ud   r9.0<1;1,0>:ud    r98.0<1;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r53.0<2>:d    r92.2<0;1,0>:d                  
(W)     mov (1|M0)               r53.1<2>:d    r90.2<0;1,0>:d                  
        shr (16|M0)              r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        add (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r12.0<1;1,0>:ud  {I@7}
        addc (8|M0)              r21.0<1>:ud   r17.0<1;1,0>:ud   r90.3<0;1,0>:ud  {AccWrEn,Compacted,I@7}
(W)     mov (2|M0)               r58.0<1>:f    r53.0<1;1,0>:f                   {Compacted,A@4}
        add3 (8|M0)              r23.0<1>:ud   acc0.0<1;0>:ud    r13.0<1;0>:ud     r90.4<0>:ud      {I@3}
        addc (8|M8)              r22.0<1>:ud   r18.0<1;1,0>:ud   r90.3<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r59      r58     null:0  0x0            0x0240E580           {$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        add3 (8|M8)              r24.0<1>:ud   acc0.0<1;0>:ud    r14.0<1;0>:ud     r90.4<0>:ud     
        addc (8|M0)              r25.0<1>:ud   r21.0<1;1,0>:ud   r105.0<1;1,0>:ud {AccWrEn,Compacted,I@4}
(W)     mov (1|M0)               r88.0<2>:f    r2.0<0;1,0>:f                    {Compacted}
        add3 (8|M0)              r27.0<1>:ud   acc0.0<1;0>:ud    r23.0<1;0>:ud     r107.0<1>:ud     {I@4}
        addc (8|M8)              r26.0<1>:ud   r22.0<1;1,0>:ud   r106.0<1;1,0>:ud {AccWrEn,I@4}
        mov (8|M0)               r63.0<2>:d    r25.0<1;1,0>:d                   {I@3}
        add3 (8|M8)              r28.0<1>:ud   acc0.0<1;0>:ud    r24.0<1;0>:ud     r108.0<1>:ud    
        mov (8|M8)               r65.0<2>:d    r26.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r63.1<2>:d    r27.0<1;1,0>:d                  
        addc (8|M0)              r29.0<1>:ud   r15.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        mov (8|M8)               r65.1<2>:d    r28.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r67      r63     null:0  0x0            0x08803580           {A@2,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r30.0<1>:ud   r16.0<1;1,0>:ud   0x4:ud              {AccWrEn}
(W)     add (1|M0)               r88.1<2>:ud   r3.0<0;1,0>:ud    r90.2<0;1,0>:ud 
        mov (8|M8)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r33.0<1>:ud   r25.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        mov (8|M0)               r2.0<2>:d     r15.0<1;1,0>:d                   {F@1}
        mov (8|M0)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r34.0<1>:ud   r26.0<1;1,0>:ud   0x100:ud              {AccWrEn}
        add (8|M0)               r75.1<2>:ud   r35.0<1;1,0>:ud   r27.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r75.0<2>:d    r33.0<1;1,0>:d                  
        addc (8|M0)              r37.0<1>:ud   r4.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted}
        add (8|M8)               r77.1<2>:ud   r36.0<1;1,0>:ud   r28.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r77.0<2>:d    r34.0<1;1,0>:d                  
        mov (8|M0)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r79      r75     null:0  0x0            0x08803580           {A@2,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r38.0<1>:ud   r5.0<1;1,0>:ud    0x20:ud              {AccWrEn}
        mov (8|M0)               r2.1<2>:d     r19.0<1;1,0>:d                  
        mov (8|M8)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r47.0<1>:ud   r8.0<1;1,0>:ud    r109.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M8)               r4.0<2>:d     r16.0<1;1,0>:d                  
        add (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<1;1,0>:ud 
        mov (8|M8)               r4.1<2>:d     r20.0<1;1,0>:d                  
        addc (8|M8)              r48.0<1>:ud   r9.0<1;1,0>:ud    r110.0<1;1,0>:ud {AccWrEn}
        send.ugm (16|M0)         r8       r2      null:0  0x0            0x08200980           {A@1,$4} // wr:4+0, rd:2; load.ugm.d8u32.a64
        add (8|M0)               r49.1<2>:ud   r43.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
(W)     send.ugm (1|M0)          r6       r88     null:0  0x0            0x04100B80           {A@1,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r10.1<2>:ud   r31.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted}
        add (8|M8)               r55.0<1>:ud   acc0.0<1;1,0>:ud  r12.0<1;1,0>:ud 
        mov (8|M0)               r10.0<2>:d    r29.0<1;1,0>:d                  
        add (8|M8)               r12.1<2>:ud   r32.0<1;1,0>:ud   r20.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r12.0<2>:d    r30.0<1;1,0>:d                  
// Half 0, both nibbles of the low word: build the four 6-bit values of each part (nibble | pair << 4), subtract 32 and
// convert to float. Each part's dot with its float4 of x is scaled by d * int8 scale.
        shr (16|M0)              r28.0<1>:ud   r44.0<1;1,0>:ud   24:w               {$0.dst}
        send.ugm (16|M0)         r14      r10     null:0  0x0            0x08200980           {A@2,$6} // wr:4+0, rd:2; load.ugm.d8u32.a64
        shr (16|M0)              r30.0<1>:ud   r44.0<1;1,0>:ud   16:w              
        shr (16|M0)              r32.0<1>:ud   r28.0<1;1,0>:ud   r97.0<1;1,0>:d   {I@2}
        shr (16|M0)              r34.0<1>:ud   r44.0<1;1,0>:ud   8:w              
        mov (8|M0)               r49.0<2>:d    r37.0<1;1,0>:d                  
        shl (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@3}
        shr (16|M0)              r36.0<1>:ud   r30.0<1;1,0>:ud   r97.0<1;1,0>:d  
        shr (16|M0)              r40.0<1>:ud   r59.0<1;1,0>:ud   24:w               {$1.dst}
        shr (16|M0)              r42.0<1>:ud   r34.0<1;1,0>:ud   r97.0<1;1,0>:d   {I@5}
        and (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    48:w               {Compacted,I@4}
        shl (16|M0)              r36.0<1>:d    r36.0<1;1,0>:d    4:w               {Compacted,I@4}
        shr (16|M0)              r63.0<1>:ud   r44.0<1;1,0>:ud   r97.0<1;1,0>:d   {$2.src}
        mov (8|M0)               r16.0<2>:d    r47.0<1;1,0>:d                  
        mov (8|M8)               r18.0<2>:d    r48.0<1;1,0>:d                  
        shr (16|M0)              r75.0<1>:ud   r59.0<1;1,0>:ud   16:w               {$3.src}
        shl (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r77.0<1>:ud   r40.0<1;0>:ud     r90.6<0;0>:ud     r32.0<1>:ud      {I@7} // s0&s1|s2
        and (16|M0)              r36.0<1>:d    r36.0<1;1,0>:d    48:w               {Compacted,I@7}
        mov (8|M0)               r16.1<2>:d    r54.0<1;1,0>:d                  
        mov (8|M8)               r18.1<2>:d    r55.0<1;1,0>:d                  
        add (8|M8)               r51.1<2>:ud   r46.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        send.ugm (16|M0)         r26      r16     null:0  0x0            0x08200980           {A@2,$7} // wr:4+0, rd:2; load.ugm.d8u32.a64
        shr (16|M0)              r87.0<1>:ud   r44.0<1;1,0>:ud   r99.0<1;1,0>:d   {$5.src}
        shr (16|M0)              r2.0<1>:ud    r59.0<1;1,0>:ud   8:w               {$4.src}
        shr (16|M0)              r65.0<1>:ud   r34.0<1;1,0>:ud   r99.0<1;1,0>:d  
        shl (16|M0)              r63.0<1>:d    r63.0<1;1,0>:d    4:w               {Compacted}
        and (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    48:w               {Compacted}
        add (16|M0)              r10.0<1>:d    r77.0<1;1,0>:d    -32:w               {Compacted,$6.src}
        mov (8|M8)               r51.0<2>:d    r38.0<1;1,0>:d                  
        bfn.0xF8 (16|M0)         r16.0<1>:ud   r75.0<1;0>:ud     r90.6<0;0>:ud     r36.0<1>:ud      {$7.src} // s0&s1|s2
        shr (16|M0)              r38.0<1>:ud   r28.0<1;1,0>:ud   r99.0<1;1,0>:d  
        send.ugm (16|M0)         r56      r49     null:0  0x0            0x08200580           {A@3,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r87.0<1>:d    r87.0<1;1,0>:d    4:w               {Compacted}
        shl (16|M0)              r65.0<1>:d    r65.0<1;1,0>:d    4:w               {Compacted}
        and (16|M0)              r63.0<1>:d    r63.0<1;1,0>:d    48:w               {Compacted}
        mov (16|M0)              r34.0<1>:f    r10.0<1;1,0>:d                   {Compacted}
        add (16|M0)              r32.0<1>:d    r16.0<1;1,0>:d    -32:w               {Compacted,I@5}
        shl (16|M0)              r38.0<1>:d    r38.0<1;1,0>:d    4:w               {Compacted,I@5}
        shr (16|M0)              r49.0<1>:ud   r30.0<1;1,0>:ud   r99.0<1;1,0>:d   {$8.src}
        shr (16|M0)              r51.0<1>:ud   r59.0<1;1,0>:ud   28:w              
        bfn.0xF8 (16|M0)         r30.0<1>:ud   r2.0<1;0>:ud      r90.6<0;0>:ud     r42.0<1>:ud      // s0&s1|s2
        shr (16|M0)              r18.0<1>:ud   r59.0<1;1,0>:ud   12:w              
        and (16|M0)              r87.0<1>:d    r87.0<1;1,0>:d    48:w               {Compacted,I@7}
        and (16|M0)              r65.0<1>:d    r65.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r40.0<1>:ud   r59.0<1;0>:ud     r90.6<0;0>:ud     r63.0<1>:ud      {I@7} // s0&s1|s2
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              acc0.0<1>:f   r73.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,F@1}
        shl (16|M0)              r49.0<1>:d    r49.0<1;1,0>:d    4:w               {Compacted,I@7}
        bfn.0xEA (16|M0)         r12.0<1>:ud   r51.0<1;0>:ud     r38.0<1;0>:ud     r90.5<0>:ud      {I@7} // s0|s1&s2
        add (16|M0)              r42.0<1>:d    r30.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (16|M0)              r63.0<1>:f    r32.0<1;1,0>:d                   {Compacted,I@4}
        shr (16|M0)              r38.0<1>:ud   r59.0<1;1,0>:ud   4:w              
        shr (16|M0)              r4.0<1>:ud    r59.0<1;1,0>:ud   20:w              
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r18.0<1;0>:ud     r90.6<0;0>:ud     r65.0<1>:ud      // s0&s1|s2
        and (16|M0)              r49.0<1>:d    r49.0<1;1,0>:d    48:w               {Compacted,I@6}
        mad (16|M0)              r2.0<1>:f     acc0.0<1;0>:f     r71.0<1;0>:f      r63.0<1>:f       {F@1}
        bfn.0xF8 (16|M0)         r75.0<1>:ud   r38.0<1;0>:ud     r90.6<0;0>:ud     r87.0<1>:ud      {I@4} // s0&s1|s2
        add (16|M0)              r65.0<1>:d    r40.0<1;1,0>:d    -32:w               {Compacted}
        addc (8|M0)              r63.0<1>:ud   r21.0<1;1,0>:ud   r111.0<1;1,0>:ud {AccWrEn,Compacted,F@1}
        mov (16|M0)              r87.0<1>:f    r42.0<1;1,0>:d                   {Compacted,I@3}
        bfn.0xF8 (16|M0)         r36.0<1>:ud   r4.0<1;0>:ud      r90.6<0;0>:ud     r49.0<1>:ud      // s0&s1|s2
        mov (16|M0)              r16.0<1>:f    r65.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc2.0<1>:f   r2.0<1;0>:f       r69.0<1;0>:f      r87.0<1>:f       {Compacted,F@2}
        add3 (8|M0)              r65.0<1>:ud   acc0.0<1;0>:ud    r23.0<1;0>:ud     r113.0<1>:ud     {F@2}
        addc (8|M8)              r64.0<1>:ud   r22.0<1;1,0>:ud   r112.0<1;1,0>:ud {AccWrEn}
        add (16|M0)              r28.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted}
        add (16|M0)              r49.0<1>:d    r36.0<1;1,0>:d    -32:w               {Compacted,I@4}
        add3 (8|M8)              r66.0<1>:ud   acc0.0<1;0>:ud    r24.0<1;0>:ud     r114.0<1>:ud    
        mad (16|M0)              r36.0<1>:f    acc2.0<1;0>:f     r67.0<1;0>:f      r16.0<1>:f       {I@2}
// More x loads for the remaining parts (send $9, $10) and the last scale (send $11), interleaved with half 1's unpacking
// the same way as half 0's.
        addc (8|M0)              r67.0<1>:ud   r47.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted,F@1}
        mov (16|M0)              r51.0<1>:f    r28.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r69.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r68.0<1>:ud   r48.0<1;1,0>:ud   0x4:ud              {AccWrEn}
        add (16|M0)              r77.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r4.0<1>:f     r49.0<1;1,0>:d                   {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (16|M0)              acc2.0<1>:f   r85.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,F@2}
        mov (8|M8)               r70.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r71.0<1>:ud   r63.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        add (16|M0)              r12.0<1>:d    r75.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r28.0<1>:f    r77.0<1;1,0>:d                   {Compacted,I@4}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:f      r4.0<1>:f        {F@3}
        mov (8|M0)               r73.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r72.0<1>:ud   r64.0<1;1,0>:ud   0x100:ud              {AccWrEn}
        mov (16|M0)              r38.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@3}
        mov (8|M0)               r74.0<2>:d    r63.0<1;1,0>:d                  
        mov (8|M8)               r76.0<2>:d    r64.0<1;1,0>:d                   {F@3}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r81.0<1;0>:f      r28.0<1>:f      
        mov (8|M8)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r74.1<2>:d    r65.0<1;1,0>:d                  
        mov (8|M8)               r76.1<2>:d    r66.0<1;1,0>:d                  
(W)     mov (1|M0)               r6.0<1>:f     r6.0<0;1,0>:hf                   {$5.dst}
        mov (16|M0)              r10.0<1>:f    r8.0<4;1,0>:b                    {$4.dst}
        add (8|M0)               r2.1<2>:ud    r73.0<1;1,0>:ud   r65.0<1;1,0>:ud  {Compacted,I@7}
        mad (16|M0)              r49.0<1>:f    acc2.0<1;0>:f     r79.0<1;0>:f      r38.0<1>:f       {F@4}
        send.ugm (16|M0)         r79      r74     null:0  0x0            0x08803580           {A@1,$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add (8|M8)               r4.1<2>:ud    r78.0<1;1,0>:ud   r66.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r2.0<2>:d     r71.0<1;1,0>:d                  
        mov (8|M8)               r4.0<2>:d     r72.0<1;1,0>:d                  
        mov (16|M0)              r34.0<1>:f    r14.0<4;1,0>:b                   {$6.dst}
        mul (16|M0)              acc0.0<1>:f   r6.0<0;1,0>:f     r10.0<1;1,0>:f   {Compacted}
        send.ugm (16|M0)         r7       r2      null:0  0x0            0x08803580           {A@1,$10} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add (8|M8)               r17.1<2>:ud   r70.0<1;1,0>:ud   r55.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r15.1<2>:ud   r69.0<1;1,0>:ud   r54.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r17.0<2>:d    r68.0<1;1,0>:d                  
        mov (8|M0)               r15.0<2>:d    r67.0<1;1,0>:d                  
        shr (16|M0)              r22.0<1>:ud   r56.0<1;1,0>:ud   24:w               {$8.dst}
        send.ugm (16|M0)         r20      r15     null:0  0x0            0x08200980           {A@2,$11} // wr:4+0, rd:2; load.ugm.d8u32.a64
        shr (16|M0)              r24.0<1>:ud   r56.0<1;1,0>:ud   16:w              
        shr (16|M0)              r28.0<1>:ud   r22.0<1;1,0>:ud   r97.0<1;1,0>:d   {I@2}
        shr (16|M0)              r30.0<1>:ud   r56.0<1;1,0>:ud   8:w              
        mad (16|M0)              acc0.0<1>:f   r93.0<1;0>:f      acc0.0<1;0>:f     r36.0<1>:f       {Compacted}
        shl (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r32.0<1>:ud   r24.0<1;1,0>:ud   r97.0<1;1,0>:d  
        mul (16|M0)              acc2.0<1>:f   r6.0<0;1,0>:f     r34.0<1;1,0>:f   {Compacted}
        shr (16|M0)              r40.0<1>:ud   r24.0<1;1,0>:ud   r99.0<1;1,0>:d  
        shr (16|M0)              r38.0<1>:ud   r30.0<1;1,0>:ud   r97.0<1;1,0>:d   {I@4}
        shr (16|M0)              r36.0<1>:ud   r61.0<1;1,0>:ud   24:w               {F@2}
        and (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@5}
        shl (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@5}
        shr (16|M0)              r34.0<1>:ud   r22.0<1;1,0>:ud   r99.0<1;1,0>:d   {F@1}
        shr (16|M0)              r46.0<1>:ud   r30.0<1;1,0>:ud   r99.0<1;1,0>:d  
        mad (16|M0)              r51.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r49.0<1>:f      
        shl (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (16|M0)              r38.0<1>:d    r38.0<1;1,0>:d    4:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r53.0<1>:ud   r36.0<1;0>:ud     r90.6<0;0>:ud     r28.0<1>:ud      {I@6} // s0&s1|s2
        and (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    48:w               {Compacted,I@6}
        shl (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted,I@6}
        shr (16|M0)              r42.0<1>:ud   r61.0<1;1,0>:ud   28:w              
        shr (16|M0)              r44.0<1>:ud   r56.0<1;1,0>:ud   r97.0<1;1,0>:d  
        shr (16|M0)              r48.0<1>:ud   r61.0<1;1,0>:ud   16:w               {F@1}
        shr (16|M0)              r63.0<1>:ud   r56.0<1;1,0>:ud   r99.0<1;1,0>:d  
        shr (16|M0)              r65.0<1>:ud   r61.0<1;1,0>:ud   8:w              
        shr (16|M0)              r67.0<1>:ud   r61.0<1;1,0>:ud   20:w              
        shl (16|M0)              r46.0<1>:d    r46.0<1;1,0>:d    4:w               {Compacted}
        and (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    48:w               {Compacted}
        and (16|M0)              r38.0<1>:d    r38.0<1;1,0>:d    48:w               {Compacted}
        add (16|M0)              r69.0<1>:d    r53.0<1;1,0>:d    -32:w               {Compacted}
        bfn.0xEA (16|M0)         r71.0<1>:ud   r42.0<1;0>:ud     r34.0<1;0>:ud     r90.5<0>:ud      {I@7} // s0|s1&s2
        shl (16|M0)              r44.0<1>:d    r44.0<1;1,0>:d    4:w               {Compacted,I@7}
        sync.nop                             null                             {Compacted,$9.src}
        bfn.0xF8 (16|M0)         r73.0<1>:ud   r48.0<1;0>:ud     r90.6<0;0>:ud     r32.0<1>:ud      {I@7} // s0&s1|s2
        shr (16|M0)              r75.0<1>:ud   r61.0<1;1,0>:ud   12:w              
        shl (16|M0)              r63.0<1>:d    r63.0<1;1,0>:d    4:w               {Compacted,I@7}
        and (16|M0)              r46.0<1>:d    r46.0<1;1,0>:d    48:w               {Compacted,I@7}
        sync.nop                             null                             {Compacted,$11.src}
        bfn.0xF8 (16|M0)         r15.0<1>:ud   r67.0<1;0>:ud     r90.6<0;0>:ud     r40.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r87.0<1>:ud   r65.0<1;0>:ud     r90.6<0;0>:ud     r38.0<1>:ud      {I@7} // s0&s1|s2
        sync.nop                             null                             {Compacted,$10.src}
        mov (16|M0)              r4.0<1>:f     r69.0<1;1,0>:d                   {Compacted,I@7}
        add (16|M0)              r77.0<1>:d    r71.0<1;1,0>:d    -32:w               {Compacted,I@7}
        and (16|M0)              r44.0<1>:d    r44.0<1;1,0>:d    48:w               {Compacted,I@7}
        add (16|M0)              r2.0<1>:d     r73.0<1;1,0>:d    -32:w               {Compacted,I@7}
        shr (16|M0)              r17.0<1>:ud   r61.0<1;1,0>:ud   4:w              
        and (16|M0)              r63.0<1>:d    r63.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r28.0<1>:ud   r75.0<1;0>:ud     r90.6<0;0>:ud     r46.0<1>:ud      {I@7} // s0&s1|s2
        add (16|M0)              r30.0<1>:d    r15.0<1;1,0>:d    -32:w               {Compacted,I@7}
        add (16|M0)              r24.0<1>:d    r87.0<1;1,0>:d    -32:w               {Compacted,I@7}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (16|M0)              acc2.0<1>:f   r85.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
        mov (16|M0)              r32.0<1>:f    r77.0<1;1,0>:d                   {Compacted,I@7}
        bfn.0xF8 (16|M0)         r22.0<1>:ud   r61.0<1;0>:ud     r90.6<0;0>:ud     r44.0<1>:ud      {I@7} // s0&s1|s2
        mov (16|M0)              r34.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@7}
        bfn.0xF8 (16|M0)         r38.0<1>:ud   r17.0<1;0>:ud     r90.6<0;0>:ud     r63.0<1>:ud      {I@5} // s0&s1|s2
        add (16|M0)              r40.0<1>:d    r28.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (16|M0)              r46.0<1>:f    r30.0<1;1,0>:d                   {Compacted,I@5}
        mov (16|M0)              r42.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (16|M0)              acc0.0<1>:f   r13.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,F@4}
        add (16|M0)              r36.0<1>:d    r22.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:f      r34.0<1>:f       {F@4}
// Finish the four half-1 dots, add all parts into r93, advance the block address by 212 and loop while b < blocks.
(W)     add (1|M0)               r92.1<1>:d    r92.1<0;1,0>:d    1:w               {Compacted}
        mov (16|M0)              r48.0<1>:f    r26.0<4;1,0>:b                   {$7.dst}
        add (16|M0)              r53.0<1>:d    r38.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (16|M0)              r59.0<1>:f    r40.0<1;1,0>:d                   {Compacted,I@4}
        mad (16|M0)              r61.0<1>:f    acc0.0<1;0>:f     r11.0<1;0>:f      r46.0<1>:f       {F@6}
        mov (16|M0)              r55.0<1>:f    r36.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              r57.0<1>:f    acc2.0<1;0>:f     r81.0<1;0>:f      r42.0<1>:f       {F@7}
(W)     addc (1|M0)              r115.0<1>:ud  r92.2<0;1,0>:ud   0xD4:ud              {AccWrEn,A@3}
        mov (16|M0)              r65.0<1>:f    r20.0<4;1,0>:b                   {$11.dst}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r92.1<0;1,0>:ud   r90.1<0;1,0>:ud  {I@3}
        mul (16|M0)              r63.0<1>:f    r6.0<0;1,0>:f     r48.0<1;1,0>:f   {Compacted}
        mov (16|M0)              r69.0<1>:f    r53.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc2.0<1>:f   r61.0<1;0>:f      r9.0<1;0>:f       r59.0<1>:f       {Compacted}
        mad (16|M0)              r67.0<1>:f    r57.0<1;0>:f      r79.0<1;0>:f      r55.0<1>:f       {Compacted,F@5}
        mul (16|M0)              r73.0<1>:f    r6.0<0;1,0>:f     r65.0<1;1,0>:f   {Compacted,F@5}
        mad (16|M0)              r77.0<1>:f    acc2.0<1;0>:f     r7.0<1;0>:f       r69.0<1>:f       {F@4}
        mad (16|M0)              acc2.0<1>:f   r51.0<1;0>:f      r67.0<1;0>:f      r63.0<1>:f       {Compacted,F@3}
(W)     mov (1|M0)               r79.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mad (16|M0)              r93.0<1>:f    acc2.0<1;0>:f     r77.0<1;0>:f      r73.0<1>:f       {F@2}
(W)     add (1|M0)               r90.2<1>:ud   r79.0<0;1,0>:ud   r90.2<0;1,0>:ud  {I@1}
(~f1.1) goto (16|M0)                         L4080                  L4080                
L4048:
(W)     mov (1|M0)               r92.2<1>:d    r115.0<0;1,0>:d                 
(W)     jmpi                                 L736                                
L4080:
        join (16|M0)                         L4320                                
// Row done: add the 16 lane sums pairwise (8, 4, 2, 1), as sub_group_reduce_add does.
L4096:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                             
        mov (16|M0)              r2.0<1>:ud    r93.0<1;1,0>:ud                  {F@1}
(W)     add (8|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r91.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.1<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r116.0<1>:f   r7.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L4320                  L4320                
// Lane 0 only: send $12 stores y[row].
L4232:
(W)     shl (1|M0)               r2.0<1>:d     r90.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r90.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r2.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.0<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r116:1  0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4320:
        join (16|M0)                         L4336                                
// End of thread.
L4336:
(W)     mov (8|M0)               r127.0<1>:f   r89.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4360:
(W)     mov (16|M0)              null<1>:ud    0x4C3346B0:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6C8E6DB1:ud                             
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
