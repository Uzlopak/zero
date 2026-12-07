// moe_q5k(x0, weights, routes, y, k, n, xstride): y[slot * n + row] = dot(Q5_K row of expert routes[slot],
// x0 + slot * xstride), for the MTP block. SIMD8, the native width: one row per thread, sixteen per workgroup,
// one 176-byte, 256-weight block per loop step; the loop is dense_q5k's. Baseline moe_q5k.cl.
// Registers: r0 thread payload (copied to r106), r1 pointer arguments (x0 r1.0-1, weights r1.2-3, routes r1.4-5,
// y r1.6-7), r2 the scalar arguments (k r2.0, n r2.1, xstride r2.2); r107.0 row, r107.1 slot, r107.2 blocks,
// r107.3-4 slot * xstride, r107.5-6 x0, r107.7 block address (high dword), r108.0 lane ids, r108.7 b,
// r109.1 block address (low dword), r110 per-lane partial sum, r111-r112 the lane's activation index.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// The scalar arguments k, n and xstride into r2 (indirect data, oword block read).
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r106.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// row = group * 16 + subgroup; rows past n leave at once.
(W)     shl (1|M0)               r2.3<1>:d     r106.1<0;1,0>:d   4:w               {A@1}
(W)     add (1|M0)               r107.0<1>:d   r106.8<0;1,0>:ub  r2.3<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<0;1,0>:ud  r2.1<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L5544                  L5544                
L176:
// slot = group id 1; blocks = k >> 8; slot * xstride (64-bit) for the slot's activations.
(W)     mov (1|M0)               r107.1<1>:d   r106.6<0;1,0>:d                 
(W)     shr (1|M0)               r107.2<1>:ud  r2.0<0;1,0>:ud    8:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r107.1<0;1,0>:ud  r2.4<0;1,0>:uw   {I@2}
// routes + slot * 4.
(W)     shl (1|M0)               r5.0<1>:d     r107.1<0;1,0>:d   2:w               {Compacted}
(W)     mach (1|M0)              r4.0<1>:ud    r107.1<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r6.0<1>:ud    r107.1<0;1,0>:ud  30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@4}
// No blocks: the sum stays 0.
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r107.2<0;1,0>:d   0:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r6.0<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     mov (8|M0)               r108.0<1>:w   0x76543210:v                              
// load.ugm.d32x1t: routes[slot], the slot's expert.
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r107.5<1>:d   r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r107.6<1>:d   r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r107.4<1>:d   r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r107.3<1>:ud  r3.0<0;1,0>:ud                  
// block = weights + ((routes[slot] * n + row) * blocks) * 176 (64-bit).
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r2.2<0;1,0>:uw   {$1.dst}
(W)     mach (1|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r107.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r14.0<0;1,0>:ud   r107.4<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r18.0<1>:ud   r14.0<0;1,0>:ud   r107.2<0;1,0>:ud {AccWrEn}
(W)     add (1|M0)               r16.0<1>:ud   r15.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted,I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r107.2<0;1,0>:ud  r16.0<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r19.0<1>:d    r107.2<0;1,0>:ud  r16.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r17.0<0;1,0>:ud   0xB0:uw              {I@3}
(W)     mach (1|M0)              r22.0<1>:ud   r17.0<0;1,0>:ud   0xB0:ud              {AccWrEn}
(W)     add (1|M0)               r20.0<1>:d    r18.0<0;1,0>:d    r19.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r23.0<1>:d    r20.0<0;1,0>:d    0xB0:uw              {I@2}
(W)     addc (1|M0)              r109.0<1>:ud  r21.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r26.0<1>:d    r22.0<0;1,0>:d    r23.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r107.7<1>:ud  r27.0<0;0>:ud     r26.0<0;0>:ud     r1.3<0>:ud       {I@1}
(~f0.1) goto (8|M0)                          L728                  L728                
L704:
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L728                  L5224                
L728:
        join (8|M0)                          L5224                                
L744:
// Loop set-up: slot * xstride + 4 * lane (the lane's first activation in each sub-block), the constants
// 16, 15 and 48, b = 0, sum = 0.
        shl (8|M0)               r3.0<1>:w     r108.0<1;1,0>:w   2:w              
(W)     mov (1|M0)               r108.4<1>:d   16:w                              
        mov (8|M0)               r4.0<1>:d     r3.0<1;1,0>:uw                   {I@2}
(W)     mov (1|M0)               r108.5<1>:d   15:w                              
        addc (8|M0)              r111.0<1>:ud  r107.3<0;1,0>:ud  r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r108.6<1>:d   48:w                              
(W)     mov (1|M0)               r108.7<1>:d   0:w                              
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r109.1<1>:d   r109.0<0;1,0>:d                 
        add (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud  r107.4<0;1,0>:ud
// Per block b:
L888:
// x0 address of activation slot * xstride + b * 256 + 4 * lane.
(W)     shl (1|M0)               r2.3<1>:d     r108.7<0;1,0>:d   8:w               {I@3}
(W)     mov (1|M0)               r30.0<2>:d    r109.1<0;1,0>:d                  {I@3}
        addc (8|M0)              r3.0<1>:ud    r111.0<1;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r30.1<2>:d    r107.7<0;1,0>:d                 
        add (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  r112.0<1;1,0>:ud
        shl (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@3}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@3}
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r107.5<0;1,0>:ud {AccWrEn,Compacted,I@3}
        or (8|M0)                r4.0<1>:d     r4.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
// load.ugm.d32x4t: the block's first 16 bytes, the same for every lane: d and dmin (half) in r34.0, the packed
// 6-bit scales and minimums in r34.1-3.
(W)     send.ugm (1|M0)          r34      r30     null:0  0x0            0x0210B580           {$2} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r4.0<1;0>:ud      r107.6<0>:ud     {I@1}
// Addresses of the eight sub-blocks' activations, 128 bytes apart.
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r40.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        mov (8|M0)               r40.1<2>:d    r7.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
// load.ugm.d32x4 (one per sub-block j, into r42, r50, r58, r66, r74, r82, r90, r98): xs[j], floats
// b * 256 + 32j + 4 * lane .. + 3 of the slot's activations for each lane.
        send.ugm (8|M0)          r42      r40     null:0  0x0            0x04403580           {A@3,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r6.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        add (8|M0)               r46.1<2>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r6.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
        mov (8|M0)               r46.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r6.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r50      r46     null:0  0x0            0x04403580           {A@3,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r6.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        add (8|M0)               r54.1<2>:ud   r11.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Addresses of the nibbles (block + 48) and the fifth bits (block + 16).
(W)     addc (1|M0)              r22.0<1>:ud   r109.1<0;1,0>:ud  0x30:ud              {AccWrEn}
        mov (8|M0)               r54.0<2>:d    r10.0<1;1,0>:d                  
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r24.0<1>:ud   r109.1<0;1,0>:ud  0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r27.0<2>:f    r22.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r26.0<2>:f    r24.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r26.1<2>:ud   r25.0<0;1,0>:ud   r107.7<0;1,0>:ud {I@1}
(W)     add (1|M0)               r27.1<2>:ud   r23.0<0;1,0>:ud   r107.7<0;1,0>:ud
(W)     mov (2|M0)               r28.0<1>:f    r26.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (2|M0)               r31.0<1>:f    r27.0<1;1,0>:f                   {Compacted,I@1}
// load.ugm.d32x8t: the 32 fifth-bit bytes as eight words, one row of r29: lane l takes word l (bytes 4l..4l+3,
// bit j of byte i the fifth bit of value 4l + i of sub-block j).
(W)     send.ugm (1|M0)          r29      r28     null:0  0x0            0x0210C580           {A@2,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// load.ugm.d32x32t: the 128 nibble bytes, r36-r39: lane l takes word 8p + l of r36 + p, bytes 4l..4l+3 of the 32
// for sub-blocks 2p (low nibbles) and 2p + 1 (high nibbles). Each row is one contiguous 32-byte read.
(W)     send.ugm (1|M0)          r36      r31     null:0  0x0            0x0240E580           {A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        send.ugm (8|M0)          r58      r54     null:0  0x0            0x04403580           {$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r62.1<2>:ud   r13.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r62.0<2>:d    r12.0<1;1,0>:d                  
        add (8|M0)               r70.1<2>:ud   r15.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r66      r62     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r70.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M0)               r78.1<2>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r74      r70     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r78.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M0)               r86.1<2>:ud   r19.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r82      r78     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r86.0<2>:d    r18.0<1;1,0>:d                  
        add (8|M0)               r94.1<2>:ud   r21.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r90      r86     null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r94.0<2>:d    r20.0<1;1,0>:d                  
// Scalar, once per block for all lanes: the eight sub-blocks' 6-bit scales and minimums (j < 4 from bytes j and
// j + 4; later ones add two high bits from earlier bytes), converted and multiplied into d * scale and
// -dmin * minimum.
(W)     and (2|M0)               r4.0<1>:d     r34.1<1;1,0>:d    63:w               {Compacted,$2.dst}
        send.ugm (8|M0)          r98      r94     null:0  0x0            0x04403580           {A@2,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     shr (1|M0)               r6.0<1>:ud    r34.1<0;1,0>:ud   8:w              
(W)     shr (1|M0)               r7.0<1>:ud    r34.2<0;1,0>:ud   8:w              
(W)     mov (1|M0)               r14.0<1>:f    r34.0<0;1,0>:hf                 
(W)     mov (1|M0)               r16.0<1>:f    r34.1<0;1,0>:hf                 
(W)     shr (1|M0)               r22.0<1>:ud   r34.1<0;1,0>:ud   16:w              
(W)     shr (1|M0)               r23.0<1>:ud   r34.2<0;1,0>:ud   16:w              
(W)     mov (1|M0)               r13.0<1>:f    r4.0<0;1,0>:ud                   {Compacted,I@5}
(W)     mov (1|M0)               r15.0<1>:f    r4.1<0;1,0>:ud                   {Compacted}
(W)     and (1|M0)               r17.0<1>:d    r6.0<0;1,0>:d     63:w               {Compacted,I@4}
(W)     and (1|M0)               r18.0<1>:d    r7.0<0;1,0>:d     63:w               {Compacted,I@4}
(W)     shr (1|M0)               r62.0<1>:ud   r34.1<0;1,0>:ud   24:w               {$8.src}
(W)     shr (1|M0)               r63.0<1>:ud   r34.2<0;1,0>:ud   24:w              
(W)     shr (1|M0)               r64.0<1>:ud   r34.1<0;1,0>:ud   2:w              
(W)     shr (1|M0)               r65.0<1>:ud   r34.2<0;1,0>:ud   2:w              
        sync.nop                             null                             {Compacted,$7.src}
(W)     and (1|M0)               r55.0<1>:d    r22.0<0;1,0>:d    63:w               {Compacted,I@7}
(W)     and (1|M0)               r56.0<1>:d    r23.0<0;1,0>:d    63:w               {Compacted,I@7}
(W)     mul (1|M0)               r32.0<1>:f    r14.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@2}
(W)     mul (1|M0)               r33.0<1>:f    r16.0<0;1,0>:f    -r15.0<0;1,0>:f  {Compacted,F@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r46.0<1>:f    r17.0<0;1,0>:ud                  {Compacted,I@7}
(W)     mov (1|M0)               r47.0<1>:f    r18.0<0;1,0>:ud                  {Compacted,I@7}
(W)     shr (1|M0)               r19.0<1>:ud   r34.2<0;1,0>:ud   10:w              
(W)     and (1|M0)               r103.0<1>:d   r62.0<0;1,0>:d    63:w               {Compacted,I@7}
(W)     and (1|M0)               r8.0<1>:d     r64.0<0;1,0>:d    48:w               {Compacted,I@6}
(W)     mov (1|M0)               r97.0<1>:f    r55.0<0;1,0>:ud                  {Compacted,I@5}
(W)     mov (1|M0)               r102.0<1>:f   r56.0<0;1,0>:ud                  {Compacted,I@4}
(W)     and (1|M0)               r13.0<1>:d    r65.0<0;1,0>:d    48:w               {Compacted,F@6}
(W)     mul (1|M0)               r88.0<1>:f    r14.0<0;1,0>:f    r46.0<0;1,0>:f   {Compacted,F@4}
(W)     shr (1|M0)               r18.0<1>:ud   r34.1<0;1,0>:ud   10:w               {F@4}
(W)     mul (1|M0)               r89.0<1>:f    r16.0<0;1,0>:f    -r47.0<0;1,0>:f  {Compacted}
(W)     shr (1|M0)               r2.3<1>:ud    r34.3<0;1,0>:ud   12:w              
(W)     shr (1|M0)               r6.0<1>:ud    r34.1<0;1,0>:ud   18:w              
// Per lane: the four nibbles of each sub-block (shift, and 15), the fifth bit as 16 (shift, and 16), joined by
// bfn (s0 & 15 | s1), converted to float.
        shr (8|M0)               r104.0<1>:ud  r29.0<1;1,0>:ud   20:w               {$5.dst}
        shr (8|M0)               r5.0<1>:ud    r29.0<1;1,0>:ud   12:w              
        shr (8|M0)               acc0.0<1>:ud  r36.0<1;1,0>:ud   24:w               {$6.dst}
        and (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   16:w               {Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r29.0<1;1,0>:ud   4:w              
        shr (8|M0)               r20.0<1>:ud   r29.0<1;1,0>:ud   13:w              
        shr (8|M0)               r21.0<1>:ud   r29.0<1;1,0>:ud   21:w              
        shr (8|M0)               r24.0<1>:ud   r29.0<1;1,0>:ud   22:w              
        shr (8|M0)               r10.0<1>:ud   r36.0<1;1,0>:ud   16:w              
        shr (8|M0)               acc2.0<1>:ud  r36.0<1;1,0>:ud   28:w              
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     16:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r104.0<1>:ud  acc0.0<1;0>:ud    r108.5<0;0>:ud    r104.0<1>:ud     {I@7} // s0&s1|s2
        shl (8|M0)               r30.0<1>:d    r29.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               r40.0<1>:ud   r29.0<1;1,0>:ud   5:w               {$3.src}
        shr (8|M0)               r57.0<1>:ud   r29.0<1;1,0>:ud   14:w              
        shr (8|M0)               acc0.0<1>:ud  r36.0<1;1,0>:ud   8:w              
        shr (8|M0)               r27.0<1>:ud   r36.0<1;1,0>:ud   20:w              
        shr (8|M0)               r54.0<1>:ud   r37.0<1;1,0>:ud   24:w              
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xEA (8|M0)          r41.0<1>:ud   acc2.0<1;0>:ud    r21.0<1;0>:ud     r108.4<0>:ud     // s0|s1&s2
        bfn.0xF8 (8|M0)          r5.0<1>:ud    r10.0<1;0>:ud     r108.5<0;0>:ud    r5.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r31.0<1>:f    r104.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r80.0<1>:d    r29.0<1;1,0>:d    3:w               {Compacted}
        shr (8|M0)               r96.0<1>:ud   r29.0<1;1,0>:ud   6:w              
        shr (8|M0)               r4.0<1>:ud    r29.0<1;1,0>:ud   15:w              
        shr (8|M0)               r17.0<1>:ud   r29.0<1;1,0>:ud   24:w              
        shr (8|M0)               r70.0<1>:ud   r36.0<1;1,0>:ud   12:w               {$9.src}
        shr (8|M0)               r94.0<1>:ud   r37.0<1;1,0>:ud   16:w               {$12.src}
        shr (8|M0)               r95.0<1>:ud   r37.0<1;1,0>:ud   28:w              
        and (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r108.5<0;0>:ud    r12.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r27.0<1;0>:ud     r108.5<0;0>:ud    r20.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r54.0<1;0>:ud     r108.5<0;0>:ud    r24.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r86.0<1>:f    r41.0<1;1,0>:ud                  {Compacted,$11.src}
(W)     shr (1|M0)               r10.0<1>:ud   r34.3<0;1,0>:ud   4:w              
        mov (8|M0)               r71.0<1>:f    r5.0<1;1,0>:ud                   {Compacted}
(W)     and (1|M0)               r104.0<1>:d   r63.0<0;1,0>:d    63:w               {Compacted,F@3}
// values = q * (d * scale) - dmin * minimum (mad), then dot(values, xs[j]) folded into the partial sums (mad).
        mad (8|M0)               acc0.0<1>:f   r33.0<0;0>:f      r31.0<1;0>:f      r32.0<0>:f       {Compacted,I@5}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   23:w              
(W)     shr (1|M0)               r7.0<1>:ud    r34.2<0;1,0>:ud   18:w              
(W)     bfn.0xF8 (1|M0)          r81.0<1>:ud   r34.3<0;0>:ud     r108.5<0;0>:ud    r8.0<0>:ud       // s0&s1|s2
(W)     mul (1|M0)               r56.0<1>:f    r14.0<0;1,0>:f    r97.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r62.0<1>:f    r16.0<0;1,0>:f    -r102.0<0;1,0>:f {Compacted}
        shr (8|M0)               r64.0<1>:ud   r29.0<1;1,0>:ud   7:w              
        shr (8|M0)               r22.0<1>:ud   r36.0<1;1,0>:ud   4:w              
        shr (8|M0)               r46.0<1>:ud   r37.0<1;1,0>:ud   8:w              
        shr (8|M0)               r47.0<1>:ud   r37.0<1;1,0>:ud   20:w              
        shr (8|M0)               r79.0<1>:ud   r38.0<1;1,0>:ud   24:w               {$10.src}
        and (8|M0)               r80.0<1>:d    r80.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xF8 (8|M0)          r30.0<1>:ud   r36.0<1;0>:ud     r108.5<0;0>:ud    r30.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r40.0<1>:ud   r70.0<1;0>:ud     r108.5<0;0>:ud    r40.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r57.0<1>:ud   r94.0<1;0>:ud     r108.5<0;0>:ud    r57.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r23.0<1>:f    r12.0<1;1,0>:ud                  {Compacted}
        shl (8|M0)               r54.0<1>:d    r29.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r55.0<1>:f    r24.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               acc1.0<1>:f   r89.0<0;0>:f      r86.0<1;0>:f      r88.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    r33.0<0;0>:f      r71.0<1;0>:f      r32.0<0>:f       {Compacted,F@7}
        mov (8|M0)               r31.0<1>:f    r20.0<1;1,0>:ud                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$3.dst}
        bfn.0xEA (8|M0)          r65.0<1>:ud   r95.0<1;0>:ud     acc2.0<1;0>:ud    r108.4<0>:ud     // s0|s1&s2
        shr (8|M0)               r97.0<1>:ud   r29.0<1;1,0>:ud   16:w               {F@7}
(W)     shr (1|M0)               r102.0<1>:ud  r34.3<0;1,0>:ud   8:w               {F@7}
(W)     mov (1|M0)               r70.0<1>:f    r103.0<0;1,0>:ud                 {Compacted,I@6}
(W)     bfn.0xF8 (1|M0)          r86.0<1>:ud   r10.0<0;0>:ud     r108.5<0;0>:ud    r13.0<0>:ud      {F@5} // s0&s1|s2
(W)     mov (1|M0)               r71.0<1>:f    r104.0<0;1,0>:ud                 {Compacted}
(W)     and (1|M0)               r5.0<1>:d     r19.0<0;1,0>:d    48:w               {Compacted}
(W)     and (1|M0)               r104.0<1>:d   r18.0<0;1,0>:d    48:w               {Compacted,F@1}
        shl (8|M0)               r49.0<1>:d    r29.0<1;1,0>:d    1:w               {Compacted}
        shr (8|M0)               r72.0<1>:ud   r29.0<1;1,0>:ud   8:w              
(W)     and (1|M0)               r16.1<1>:d    r6.0<0;1,0>:d     48:w               {Compacted}
(W)     shr (1|M0)               r11.0<1>:ud   r34.3<0;1,0>:ud   16:w              
        shr (8|M0)               r21.0<1>:ud   r29.0<1;1,0>:ud   26:w              
        shr (8|M0)               r63.0<1>:ud   r38.0<1;1,0>:ud   16:w              
        shr (8|M0)               r8.0<1>:ud    r29.0<1;1,0>:ud   25:w              
(W)     mov (1|M0)               r73.0<1>:f    r81.0<0;1,0>:ud                  {Compacted}
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xF8 (8|M0)          r80.0<1>:ud   r22.0<1;0>:ud     r108.5<0;0>:ud    r80.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r96.0<1>:ud   r46.0<1;0>:ud     r108.5<0;0>:ud    r96.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r47.0<1;0>:ud     r108.5<0;0>:ud    r4.0<1>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r79.0<1;0>:ud     r108.5<0;0>:ud    r17.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r15.0<1>:f    r40.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               acc2.0<1>:f   r33.0<0;0>:f      r23.0<1;0>:f      r32.0<0>:f       {Compacted}
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    16:w               {Compacted}
(W)     shr (1|M0)               r24.0<1>:ud   r34.1<0;1,0>:ud   26:w              
        mad (8|M0)               acc3.0<1>:f   r62.0<0;0>:f      r55.0<1;0>:f      r56.0<0>:f       {Compacted}
        mul (8|M0)               r35.0<1>:f    acc1.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$4.dst}
(W)     and (1|M0)               r20.0<1>:d    r7.0<0;1,0>:d     48:w               {Compacted}
        and (8|M0)               r97.0<1>:d    r97.0<1;1,0>:d    16:w               {Compacted}
        mov (8|M0)               r10.0<1>:f    r30.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r44.0<1>:f      
(W)     mul (1|M0)               r56.1<1>:f    r14.0<0;1,0>:f    r70.0<0;1,0>:f   {Compacted}
(W)     shr (1|M0)               r18.0<1>:ud   r34.3<0;1,0>:ud   20:w              
(W)     bfn.0xF8 (1|M0)          r81.0<1>:ud   r2.3<0;0>:ud      r108.5<0;0>:ud    r5.0<0>:ud       {F@7} // s0&s1|s2
        mad (8|M0)               r22.0<1>:f    r89.0<0;0>:f      r31.0<1;0>:f      r88.0<0>:f       {Compacted,I@7}
        mov (8|M0)               r46.0<1>:f    r57.0<1;1,0>:ud                  {Compacted,I@7}
(W)     bfn.0xF8 (1|M0)          r79.0<1>:ud   r102.0<0;0>:ud    r108.5<0;0>:ud    r104.0<0>:ud     // s0&s1|s2
        shr (8|M0)               r23.0<1>:ud   r37.0<1;1,0>:ud   12:w               {F@7}
        mov (8|M0)               r55.0<1>:f    r65.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r78.0<1>:f    r86.0<0;1,0>:ud                  {Compacted}
        shr (8|M0)               r70.0<1>:ud   r38.0<1;1,0>:ud   28:w               {F@5}
(W)     mul (1|M0)               r57.0<1>:f    r16.0<0;1,0>:f    -r71.0<0;1,0>:f  {Compacted}
        shr (8|M0)               r104.0<1>:ud  r29.0<1;1,0>:ud   17:w              
(W)     shr (1|M0)               r14.1<1>:ud   r34.3<0;1,0>:ud   24:w              
        shr (8|M0)               r94.0<1>:ud   r38.0<1;1,0>:ud   8:w              
        shr (8|M0)               r95.0<1>:ud   r38.0<1;1,0>:ud   20:w              
        and (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r72.0<1>:d    r72.0<1;1,0>:d    16:w               {Compacted}
(W)     bfn.0xF8 (1|M0)          r11.0<1>:ud   r11.0<0;0>:ud     r108.5<0;0>:ud    r16.1<0>:ud      // s0&s1|s2
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted}
(W)     mul (1|M0)               r105.0<1>:f   r14.0<0;1,0>:f    r73.0<0;1,0>:f   {Compacted}
        mov (8|M0)               r47.0<1>:f    r96.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r54.0<1>:ud   r37.0<1;0>:ud     r108.5<0;0>:ud    r54.0<1>:ud      // s0&s1|s2
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$7.dst}
        mov (8|M0)               r30.0<1>:f    r80.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r97.0<1>:ud   r63.0<1;0>:ud     r108.5<0;0>:ud    r97.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r25.0<1>:f    r33.0<0;0>:f      r10.0<1;0>:f      r32.0<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r43.0<1>:f      
(W)     mov (1|M0)               r7.0<1>:f     r81.0<0;1,0>:ud                  {Compacted}
        mov (8|M0)               r102.0<1>:f   r17.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r6.0<1>:f     r79.0<0;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r64.0<1>:ud   r23.0<1;0>:ud     r108.5<0;0>:ud    r64.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r86.0<1>:f    r4.0<1;1,0>:ud                   {Compacted}
(W)     mul (1|M0)               r2.3<1>:f     r16.0<0;1,0>:f    -r78.0<0;1,0>:f  {Compacted}
        mad (8|M0)               acc2.0<1>:f   r62.0<0;0>:f      r46.0<1;0>:f      r56.0<0>:f       {Compacted}
        bfn.0xEA (8|M0)          r5.0<1>:ud    r70.0<1;0>:ud     r8.0<1;0>:ud      r108.4<0>:ud     // s0|s1&s2
        mad (8|M0)               acc1.0<1>:f   r57.0<0;0>:f      r55.0<1;0>:f      r56.1<0>:f       {Compacted}
        and (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   16:w               {Compacted}
(W)     and (1|M0)               r16.1<1>:d    r24.0<0;1,0>:d    48:w               {Compacted}
        mad (8|M0)               r32.0<1>:f    r89.0<0;0>:f      r15.0<1;0>:f      r88.0<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r35.0<1;0>:f      r22.0<1;0>:f      r52.0<1>:f       {Compacted}
        shr (8|M0)               r10.0<1>:ud   r39.0<1;1,0>:ud   24:w               {F@7}
(W)     bfn.0xF8 (1|M0)          r12.0<1>:ud   r18.0<0;0>:ud     r108.5<0;0>:ud    r20.0<0>:ud      // s0&s1|s2
        shr (8|M0)               r13.0<1>:ud   r29.0<1;1,0>:ud   18:w              
        shr (8|M0)               r4.0<1>:ud    r29.0<1;1,0>:ud   9:w               {F@6}
        shr (8|M0)               r35.0<1>:ud   r37.0<1;1,0>:ud   4:w               {F@1}
(W)     shr (1|M0)               r18.0<1>:ud   r34.3<0;1,0>:ud   28:w              
(W)     shr (1|M0)               r20.0<1>:ud   r34.2<0;1,0>:ud   26:w              
        bfn.0xF8 (8|M0)          r72.0<1>:ud   r94.0<1;0>:ud     r108.5<0;0>:ud    r72.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r40.0<1>:f    r62.0<0;0>:f      r47.0<1;0>:f      r56.0<0>:f       {Compacted}
        shr (8|M0)               r79.0<1>:ud   r39.0<1;1,0>:ud   16:w              
(W)     mul (1|M0)               r73.0<1>:f    r14.0<0;1,0>:f    r6.0<0;1,0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f    r57.0<0;0>:f      r86.0<1;0>:f      r56.1<0>:f       {Compacted}
(W)     mul (1|M0)               r78.0<1>:f    r16.0<0;1,0>:f    -r7.0<0;1,0>:f   {Compacted}
        shr (8|M0)               r46.0<1>:ud   r38.0<1;1,0>:ud   12:w              
        mad (8|M0)               r41.0<1>:f    acc3.0<1;0>:f     acc2.0<1;0>:f     r60.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   r2.3<0;0>:f       r102.0<1;0>:f     r105.0<0>:f      {Compacted}
        mov (8|M0)               r70.0<1>:f    r5.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               r24.0<1>:f    r89.0<0;0>:f      r30.0<1;0>:f      r88.0<0>:f       {Compacted,I@7}
        bfn.0xF8 (8|M0)          r104.0<1>:ud  r95.0<1;0>:ud     r108.5<0;0>:ud    r104.0<1>:ud     // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   r26.0<1;0>:f      r25.0<1;0>:f      r42.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r10.0<1;0>:ud     r108.5<0;0>:ud    r21.0<1>:ud      {I@7} // s0&s1|s2
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    16:w               {Compacted,I@7}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r49.0<1>:ud   r35.0<1;0>:ud     r108.5<0;0>:ud    r49.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r34.0<1>:f    r54.0<1;1,0>:ud                  {Compacted,A@7}
(W)     mov (1|M0)               r94.0<1>:f    r12.0<0;1,0>:ud                  {Compacted,I@7}
(W)     bfn.0xEA (1|M0)          r96.0<1>:ud   r18.0<0;0>:ud     r20.0<0;0>:ud     r108.6<0>:ud     // s0|s1&s2
        shr (8|M0)               r86.0<1>:ud   r39.0<1;1,0>:ud   28:w               {F@7}
        and (8|M0)               r48.0<1>:d    r29.0<1;1,0>:d    16:w               {Compacted}
        shr (8|M0)               r5.0<1>:ud    r29.0<1;1,0>:ud   27:w               {F@6}
        shr (8|M0)               r88.0<1>:ud   r29.0<1;1,0>:ud   10:w               {F@4}
(W)     mov (1|M0)               r89.0<1>:f    r11.0<0;1,0>:ud                  {Compacted}
(W)     bfn.0xF8 (1|M0)          r95.0<1>:ud   r14.1<0;0>:ud     r108.5<0;0>:ud    r16.1<0>:ud      // s0&s1|s2
        mad (8|M0)               acc2.0<1>:f   r33.0<1;0>:f      r32.0<1;0>:f      r51.0<1>:f       {Compacted}
        mov (8|M0)               r42.0<1>:f    r64.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r54.0<1>:f    r97.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r64.0<1>:ud   r29.0<1;1,0>:ud   1:w               {F@2}
        shr (8|M0)               r97.0<1>:ud   r29.0<1;1,0>:ud   19:w               {F@1}
        shr (8|M0)               r28.0<1>:ud   r29.0<1;1,0>:ud   2:w              
        shr (8|M0)               r27.0<1>:ud   r39.0<1;1,0>:ud   20:w              
        mov (8|M0)               r19.0<1>:f    r72.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r9.0<1>:f     r41.0<1;0>:f      r40.0<1;0>:f      r59.0<1>:f       {Compacted}
        mul (8|M0)               r55.0<1>:f    acc3.0<1;1,0>:f   r77.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r15.0<1>:f    acc1.0<1;0>:f     r43.0<1;0>:f      r68.0<1>:f      
        mov (8|M0)               r23.0<1>:f    r104.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r26.0<1>:ud   r39.0<1;1,0>:ud   8:w              
        add (8|M0)               r6.0<1>:f     r110.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mov (8|M0)               r30.0<1>:f    r21.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r79.0<1;0>:ud     r108.5<0;0>:ud    r13.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r46.0<1;0>:ud     r108.5<0;0>:ud    r4.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r10.0<1>:f    r49.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r8.0<1>:f     r62.0<0;0>:f      r34.0<1;0>:f      r56.0<0>:f       {Compacted}
        shr (8|M0)               r18.0<1>:ud   r38.0<1;1,0>:ud   4:w              
        bfn.0xF8 (8|M0)          r48.0<1>:ud   r38.0<1;0>:ud     r108.5<0;0>:ud    r48.0<1>:ud      // s0&s1|s2
        and (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     mul (1|M0)               r32.0<1>:f    r14.0<0;1,0>:f    r89.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r33.0<1>:f    r16.0<0;1,0>:f    -r94.0<0;1,0>:f  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r50.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   r57.0<0;0>:f      r42.0<1;0>:f      r56.1<0>:f       {Compacted}
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    16:w               {Compacted,I@7}
        and (8|M0)               r97.0<1>:d    r97.0<1;1,0>:d    16:w               {Compacted,I@7}
        shr (8|M0)               r40.0<1>:ud   r29.0<1;1,0>:ud   11:w              
        bfn.0xEA (8|M0)          r41.0<1>:ud   r86.0<1;0>:ud     r5.0<1;0>:ud      r108.4<0>:ud     // s0|s1&s2
(W)     mov (1|M0)               r43.0<1>:f    r96.0<0;1,0>:ud                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r2.3<0;0>:f       r54.0<1;0>:f      r105.0<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r78.0<0;0>:f      r70.0<1;0>:f      r73.0<0>:f       {Compacted}
(W)     mov (1|M0)               r42.0<1>:f    r95.0<0;1,0>:ud                  {Compacted}
        shr (8|M0)               r61.0<1>:ud   r29.0<1;1,0>:ud   3:w              
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r52.0<1>:f    r2.3<0;0>:f       r19.0<1;0>:f      r105.0<0>:f      {Compacted}
        mov (8|M0)               r59.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r49.0<1>:f    r57.0<0;0>:f      r10.0<1;0>:f      r56.1<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r9.0<1;0>:f       r8.0<1;0>:f       r58.0<1>:f       {Compacted}
        mov (8|M0)               r51.0<1>:f    r48.0<1;1,0>:ud                  {Compacted,I@7}
        bfn.0xF8 (8|M0)          r88.0<1>:ud   r26.0<1;0>:ud     r108.5<0;0>:ud    r88.0<1>:ud      {I@7} // s0&s1|s2
        mad (8|M0)               r60.0<1>:f    r33.0<0;0>:f      r30.0<1;0>:f      r32.0<0>:f       {Compacted}
        add (8|M0)               r44.0<1>:f    r6.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mad (8|M0)               r50.0<1>:f    r15.0<1;0>:f      acc1.0<1;0>:f     r67.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r64.0<1>:ud   r18.0<1;0>:ud     r108.5<0;0>:ud    r64.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r97.0<1>:ud   r27.0<1;0>:ud     r108.5<0;0>:ud    r97.0<1>:ud      {I@7} // s0&s1|s2
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted,I@7}
        mov (8|M0)               r62.0<1>:f    r41.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r54.0<1>:f    r4.0<1;1,0>:ud                   {Compacted}
        mad (8|M0)               r53.0<1>:f    r55.0<1;0>:f      acc0.0<1;0>:f     r76.0<1>:f       {Compacted}
(W)     mul (1|M0)               r70.0<1>:f    r16.0<0;1,0>:f    -r43.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r24.0<1>:f    acc3.0<1;1,0>:f   r85.0<1;1,0>:f   {Compacted,$10.dst}
(W)     mul (1|M0)               r65.0<1>:f    r14.0<0;1,0>:f    r42.0<0;1,0>:f   {Compacted}
        shr (8|M0)               r58.0<1>:ud   r39.0<1;1,0>:ud   12:w               {F@7}
        mad (8|M0)               r55.0<1>:f    r78.0<0;0>:f      r23.0<1;0>:f      r73.0<0>:f       {Compacted}
        shr (8|M0)               r95.0<1>:ud   r39.0<1;1,0>:ud   4:w              
        and (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    16:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r39.0<1;0>:ud     r108.5<0;0>:ud    r28.0<1>:ud      {I@7} // s0&s1|s2
        mad (8|M0)               r103.0<1>:f   r33.0<0;0>:f      r59.0<1;0>:f      r32.0<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r2.3<0;0>:f       r51.0<1;0>:f      r105.0<0>:f      {Compacted}
        mov (8|M0)               r102.0<1>:f   r88.0<1;1,0>:ud                  {Compacted,I@7}
        mul (8|M0)               r60.0<1>:f    r60.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               r71.0<1>:f    r44.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r50.0<1;0>:f      r49.0<1;0>:f      r66.0<1>:f       {Compacted}
        mov (8|M0)               r86.0<1>:f    r64.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r10.0<1>:f    r97.0<1;1,0>:ud                  {Compacted,I@6}
        mad (8|M0)               r89.0<1>:f    r78.0<0;0>:f      r54.0<1;0>:f      r73.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r53.0<1;0>:f      r52.0<1;0>:f      r75.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r70.0<0;0>:f      r62.0<1;0>:f      r65.0<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r40.0<1>:ud   r58.0<1;0>:ud     r108.5<0;0>:ud    r40.0<1>:ud      {I@4} // s0&s1|s2
        mad (8|M0)               acc3.0<1>:f   r24.0<1;0>:f      r55.0<1;0>:f      r84.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r95.0<1;0>:ud     r108.5<0;0>:ud    r61.0<1>:ud      {I@3} // s0&s1|s2
        mov (8|M0)               r22.0<1>:f    r28.0<1;1,0>:ud                  {Compacted,I@3}
        mad (8|M0)               r29.0<1>:f    r60.0<1;0>:f      r103.0<1;0>:f     r92.0<1>:f       {Compacted,F@7}
        add (8|M0)               r12.0<1>:f    r71.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@7}
        mad (8|M0)               r20.0<1>:f    r78.0<0;0>:f      r86.0<1;0>:f      r73.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    r70.0<0;0>:f      r10.0<1;0>:f      r65.0<0>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r74.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r101.0<1;1,0>:f  {Compacted,$12.dst}
        mov (8|M0)               r30.0<1>:f    r40.0<1;1,0>:ud                  {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r89.0<1;0>:f      r83.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r33.0<0;0>:f      r102.0<1;0>:f     r32.0<0>:f       {Compacted}
// b += 1; the next block address (block + 176 into r113, carry in r52 added to the high dword at the loop end).
(W)     add (1|M0)               r108.7<1>:d   r108.7<0;1,0>:d   1:w              
        mov (8|M0)               r43.0<1>:f    r61.0<1;1,0>:ud                  {Compacted,I@2}
        mad (8|M0)               r41.0<1>:f    r33.0<0;0>:f      r22.0<1;0>:f      r32.0<0>:f       {Compacted,F@7}
        add (8|M0)               r39.0<1>:f    r12.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@7}
        mad (8|M0)               r45.0<1>:f    acc0.0<1;0>:f     r38.0<1;0>:f      r100.0<1>:f      {F@7}
        mad (8|M0)               r44.0<1>:f    r70.0<0;0>:f      r30.0<1;0>:f      r65.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r40.0<1>:f    acc3.0<1;0>:f     r20.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               r42.0<1>:f    r29.0<1;0>:f      acc2.0<1;0>:f     r91.0<1>:f       {Compacted}
(W)     addc (1|M0)              r113.0<1>:ud  r109.1<0;1,0>:ud  0xB0:ud              {AccWrEn,F@4}
// Loop while b < blocks.
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r108.7<0;1,0>:ud  r107.2<0;1,0>:ud {I@2}
        mad (8|M0)               r48.0<1>:f    r70.0<0;0>:f      r43.0<1;0>:f      r65.0<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r45.0<1;0>:f      r44.0<1;0>:f      r99.0<1>:f       {Compacted,F@4}
        add (8|M0)               acc3.0<1>:f   r39.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   r42.0<1;0>:f      r41.0<1;0>:f      r90.0<1>:f       {Compacted,F@4}
(W)     mov (1|M0)               r52.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mad (8|M0)               acc0.0<1>:f   r49.0<1;0>:f      r48.0<1;0>:f      r98.0<1>:f       {Compacted,A@1}
// The step's partial sums into r110.
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     add (1|M0)               r107.7<1>:ud  r52.0<0;1,0>:ud   r107.7<0;1,0>:ud
        add (8|M0)               r110.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L5224                  L5224                
L5192:
(W)     mov (1|M0)               r109.1<1>:d   r113.0<0;1,0>:d                 
(W)     jmpi                                 L888                                
L5224:
        join (8|M0)                          L5544                                
L5240:
// sub_group_reduce_add: the eight lanes' sums halved in place to one value in r114.
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r110.0<1;1,0>:ud                 {F@1}
// Lane 0 alone stores.
        cmp (8|M0)    (eq)f0.0   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r114.0<1>:f   r6.0<0;1,0>:f     r6.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (8|M0)                          L5544                  L5544                
L5368:
// y + (slot * n + row) * 4.
(W)     mul (1|M0)               acc0.0<1>:ud  r107.1<0;1,0>:ud  r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r107.1<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r107.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     shl (1|M0)               r8.0<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r7.0<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r9.0<1>:ud    r5.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r12.0<1>:ud   r8.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r10.0<1>:d    r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r9.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r14.0<2>:f    r12.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r14.1<2>:ud   r13.0<0;0>:ud     r11.0<0;0>:ud     r1.7<0>:ud       {I@1}
// store.ugm.d32x1t: y[slot * n + row] = r114.
(W)     send.ugm (1|M0)          null     r14     r114:1  0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5544:
        join (8|M0)                          L5560                                
L5560:
// End of thread.
(W)     mov (8|M0)               r127.0<1>:f   r106.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5584:
(W)     mov (16|M0)              null<1>:ud    0xCDD6BBDE:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1FF7567D:ud                             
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
