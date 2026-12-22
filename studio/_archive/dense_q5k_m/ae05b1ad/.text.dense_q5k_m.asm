// dense_q5k_m(x, weights, y, z, k, n, split, m): dense_q5k over m <= 4 tokens (the verify trunk). Each 256-weight
// block is decoded once into registers and multiplied into every token's sum with dense_q5k's own expressions in its
// order, so each token's result is bit-identical to dense_q5k on it alone. Rows below split go to y (m rows of
// split), the rest to z (m rows of n - split): the delta net's projection and its gate from one pass.
// SIMD8, the native width: one row per subgroup, sixteen per group of 128, one 176-byte block per loop step (as
// dense_q5k: d and dmin, 12 bytes of packed 6-bit scales and minimums, fifth bits at 16, nibbles at 48). Token 0's
// activations are loaded before the block is decoded, each later token's just before its sums (m is uniform).
// Source of truth (bootstrapped from ../dense_q5k_m.cl); stateless 64-bit addressing.
// Registers: r74 thread payload; arguments x r1.0-1 (copy r75.3-4), weights r1.2-3, y r1.4-5, z r1.6-7, k r2.0,
// n r2.1, split r2.2, m r2.3. row r75.0; blocks = k / 256 r75.1; b r77.3; the block address r77.4 (low) and r75.2
// (high); lane ids r76.0 (words), 4 * lane r82; the lane's x address for block b r83 (low) / r84 (high); the token
// strides 4k, 8k, 12k bytes as low/high pairs r75.5-6, r75.7/r76.4, r76.5-6; the per-lane sums r81 (token 0), r80,
// r79, r78 (token 3); the decoded block r85-r116; the constants 16, 48 and 15 in r76.7, r77.1, r77.2; f1.1, f1.0,
// f0.1 = m > 1, 2, 3. Peak register r126 of 128, no spills.
L0:
// Prologue: the arguments by an oword block read.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: the cross-thread payload (pointers and scalar arguments) into r2 (an oword block read of the indirect data).
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r74.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// row = group * 16 + subgroup; rows past n leave at once.
(W)     shl (1|M0)               r2.4<1>:d     r74.1<0;1,0>:d    4:w               {A@1}
(W)     add (1|M0)               r75.0<1>:d    r74.8<0;1,0>:ub   r2.4<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r75.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L10056                  L10056                
L176:
// blocks = k >> 8; block = weights + row * blocks * 176 (64-bit); no blocks: the sums stay 0.
(W)     shr (1|M0)               r75.1<1>:ud   r2.0<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r76.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r75.0<0;1,0>:ud   r75.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r75.0<0;1,0>:ud   r75.1<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r75.1<0;1,0>:d    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     0xB0:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0xB0:uw              {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r77.0<1>:ud   r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r75.2<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.1) goto (8|M0)                          L448                  L448                
L384:
// k < 256: no blocks, every sum zero; straight to the epilogue.
        mov (8|M0)               r78.0<1>:ud   0x0:ud                             
        mov (8|M0)               r79.0<1>:ud   0x0:ud                             
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L448                  L8776                
L448:
        join (8|M0)                          L8776                                
L464:
// Bit 31 of m selects MTP EH. The first k/2 columns share one embedding.
// r118.0 is free until the output address calculation.
(W)     asr (1|M0)               r118.0<1>:d   r2.3<0;1,0>:d     31:w
(W)     and (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    0x7FFFFFFF:ud
(W)     and (1|M0)               r118.0<1>:ud  r118.0<0;1,0>:ud  r75.1<0;1,0>:ud   {I@2}
(W)     shr (1|M0)               r118.0<1>:ud  r118.0<0;1,0>:ud  1:w               {I@1}
// Loop setup: the token flags, the token strides (t * 4k bytes, 64-bit), the constants, the sums zeroed, b = 0.
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xC:uw             
(W)     mach (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    0xC:ud              {AccWrEn}
        shl (8|M0)               r3.0<1>:w     r76.0<1;1,0>:w    2:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r75.3<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r75.4<1>:d    r1.1<0;1,0>:d                   
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.3<0;1,0>:ud    0x1:uw             
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0x2:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x3:uw             
(W)     shl (1|M0)               r75.5<1>:d    r2.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r75.6<1>:ud   r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r75.7<1>:d    r2.0<0;1,0>:d     3:w               {Compacted}
(W)     shr (1|M0)               r76.4<1>:ud   r2.0<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r76.7<1>:d    16:w                              
(W)     mov (1|M0)               r77.1<1>:d    48:w                              
(W)     mov (1|M0)               r77.2<1>:d    15:w                              
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r77.3<1>:d    0:w                              
(W)     mov (1|M0)               r77.4<1>:d    r77.0<0;1,0>:d                  
(W)     mov (1|M0)               r76.6<1>:d    r5.0<0;1,0>:d                   
        mov (8|M0)               r82.0<1>:d    r3.0<1;1,0>:uw                  
(W)     mov (1|M0)               r76.5<1>:ud   r4.0<0;1,0>:ud                  
L808:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r77.3<0;1,0>:ud   r118.0<0;1,0>:ud  {I@1}
// Block loop. The lane's x address x + 4 * (256 b + 4 lane), then the block's header and the eight sub-blocks of
// token 0's activations, all issued before the decoding so the loads overlap it.
(W)     shl (1|M0)               r2.4<1>:d     r77.3<0;1,0>:d    8:w               {I@5}
(W)     mov (1|M0)               r26.0<2>:d    r77.4<0;1,0>:d                   {I@5}
        addc (8|M0)              r3.0<1>:ud    r82.0<1;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r26.1<2>:d    r75.2<0;1,0>:d                  
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r83.0<1>:ud   r4.0<1;1,0>:ud    r75.3<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
// send: load.ugm.d32x4t, the same for every lane: the block's first 16 bytes, d and dmin (half) in r28.0, the
// packed 6-bit scales and minimums in r28.1-3.
(W)     send.ugm (1|M0)          r28      r26     null:0  0x0            0x0210B580           {$1} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        add3 (8|M0)              r84.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r75.4<0>:ud      {I@1}
        addc (8|M0)              r6.0<1>:ud    r83.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r30.0<2>:d    r83.0<1;1,0>:d                  
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r83.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        mov (8|M0)               r30.1<2>:d    r84.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r83.0<1;1,0>:ud   0x180:ud              {AccWrEn,Compacted}
// send: load.ugm.d32x4: token 0's xs[0] = x[256b + 4 lane .. + 3] into r32.
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@3,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r83.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        add (8|M0)               r36.1<2>:ud   r7.0<1;1,0>:ud    r84.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r83.0<1;1,0>:ud   0x280:ud              {AccWrEn,Compacted}
        mov (8|M0)               r36.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r4.0<1>:ud    r83.0<1;1,0>:ud   0x300:ud              {AccWrEn,Compacted}
// send: token 0's xs[1] (x + 32 floats) into r38.
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@3,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r83.0<1;1,0>:ud   0x380:ud              {AccWrEn,Compacted}
        add (8|M0)               r42.1<2>:ud   r9.0<1;1,0>:ud    r84.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r77.4<0;1,0>:ud   0x30:ud              {AccWrEn}
        mov (8|M0)               r42.0<2>:d    r8.0<1;1,0>:d                   
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r77.4<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r2.4<2>:d     r17.0<0;1,0>:d                   {I@4}
(W)     add (1|M0)               r2.5<2>:ud    r18.0<0;1,0>:ud   r75.2<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r19.2<2>:d    r19.0<0;1,0>:d                   {I@4}
(W)     mov (2|M0)               r21.0<1>:ud   r2.4<1;1,0>:ud                   {I@3}
(W)     add (1|M0)               r19.3<2>:ud   r20.0<0;1,0>:ud   r75.2<0;1,0>:ud  {I@3}
// send: load.ugm.d32x32t: the 128 nibble bytes (48..175) into r22-r25; lane l takes word 8p + l of r22 + p, bytes
// 4l..4l+3 of the 32 for sub-blocks 2p (low nibbles) and 2p + 1 (high).
(W)     send.ugm (1|M0)          r22      r21     null:0  0x0            0x0240E580           {A@2,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (2|M0)               r27.0<1>:ud   r19.2<1;1,0>:ud                  {I@1}
// send: token 0's xs[2] (x + 64 floats) into r44.
        send.ugm (8|M0)          r44      r42     null:0  0x0            0x04403580           {$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
// send: load.ugm.d32x8t (one dword per lane): the fifth-bit word l of the block (bytes 16..47) into r29: byte i
// holds the fifth bit of value 4l + i of sub-block j as bit j.
(W)     send.ugm (1|M0)          r29      r27     null:0  0x0            0x0210C580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        add (8|M0)               r18.1<2>:ud   r11.0<1;1,0>:ud   r84.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r18.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M0)               r20.1<2>:ud   r13.0<1;1,0>:ud   r84.0<1;1,0>:ud  {Compacted,$4.src}
// send: token 0's xs[3] (x + 96 floats) into r48.
        send.ugm (8|M0)          r48      r18     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r20.0<2>:d    r12.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$6.src}
        add (8|M0)               r26.1<2>:ud   r3.0<1;1,0>:ud    r84.0<1;1,0>:ud  {Compacted,$1.src}
// send: token 0's xs[4] (x + 128 floats) into r52.
        send.ugm (8|M0)          r52      r20     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M0)               r6.1<2>:ud    r5.0<1;1,0>:ud    r84.0<1;1,0>:ud  {Compacted}
// send: token 0's xs[5] (x + 160 floats) into r56.
        send.ugm (8|M0)          r56      r26     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r6.0<2>:d     r4.0<1;1,0>:d                   
        add (8|M0)               r8.1<2>:ud    r16.0<1;1,0>:ud   r84.0<1;1,0>:ud  {Compacted}
// send: token 0's xs[6] (x + 192 floats) into r60.
        send.ugm (8|M0)          r60      r6      null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r8.0<2>:d     r15.0<1;1,0>:d                  
// Decoding: the 6-bit scales and minimums of sub-blocks 0-3 (low six bits of the packed bytes) and 4-7 (four bits
// from the third word, two from the first two), as d * scale and -dmin * minimum (uniform). Per lane, each nibble
// word is masked once, w & 0x0F0F0F0F and (w >> 4) & 0x0F0F0F0F, and its four bytes are read as :ub regions
// (stride 4) for values 4l..4l+3 of sub-blocks 2p and 2p + 1; the fifth bit, shifted to bit 4 and masked by 16, is merged
// in by bfn (r76.7 = 16), converted and scaled by mad into r85-r116 (values[j]); token 0's sum r81 +=
// dot(values[j], xs[j]) in j order (mad chains through acc0-3).
(W)     and (2|M0)               r2.4<1>:d     r28.1<1;1,0>:d    63:w               {$1.dst}
// send: token 0's xs[7] (x + 224 floats) into r64.
        send.ugm (8|M0)          r64      r8      null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     shr (1|M0)               r2.6<1>:ud    r28.1<0;1,0>:ud   8:w              
(W)     shr (1|M0)               r2.7<1>:ud    r28.2<0;1,0>:ud   8:w              
(W)     mov (1|M0)               r7.1<1>:f     r28.0<0;1,0>:hf                  {$10.src}
(W)     mov (1|M0)               r7.3<1>:f     r28.1<0;1,0>:hf                 
(W)     shr (1|M0)               r7.6<1>:ud    r28.1<0;1,0>:ud   16:w              
(W)     shr (1|M0)               r7.7<1>:ud    r28.2<0;1,0>:ud   16:w              
(W)     mov (1|M0)               r7.0<1>:f     r2.4<0;1,0>:ud                   {Compacted,I@5}
(W)     mov (1|M0)               r7.2<1>:f     r2.5<0;1,0>:ud                  
(W)     and (1|M0)               r7.4<1>:d     r2.6<0;1,0>:d     63:w               {I@4}
(W)     and (1|M0)               r7.5<1>:d     r2.7<0;1,0>:d     63:w               {I@4}
(W)     and (1|M0)               r16.1<1>:d    r7.7<0;1,0>:d     63:w               {I@3}
(W)     mul (1|M0)               r16.0<1>:f    r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r2.4<1>:f     r7.3<0;1,0>:f     -r7.2<0;1,0>:f   {F@2}
(W)     mov (1|M0)               r2.5<1>:f     r7.4<0;1,0>:ud                   {I@3}
(W)     and (1|M0)               r2.7<1>:d     r7.6<0;1,0>:d     63:w              
(W)     mov (1|M0)               r2.6<1>:f     r7.5<0;1,0>:ud                   {I@3}
(W)     shr (1|M0)               r7.4<1>:ud    r28.3<0;1,0>:ud   16:w               {F@2}
(W)     shr (1|M0)               r7.6<1>:ud    r28.3<0;1,0>:ud   20:w              
        shr (8|M0)               r10.0<1>:ud   r22.0<1;1,0>:ud   4:w               {$4.dst}
        and (8|M0)               r11.0<1>:d    r22.0<1;1,0>:d    252645135:d              
        and (8|M0)               r5.0<1>:d     r10.0<1;1,0>:d    252645135:d               {I@2}
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   20:w               {$6.dst}
        mov (8|M0)               r3.0<1>:ud    r11.3<4;1,0>:ub                  {I@3}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   12:w              
        mov (8|M0)               r6.0<1>:ud    r11.2<4;1,0>:ub                 
        shr (8|M0)               r8.0<1>:ud    r29.0<1;1,0>:ud   21:w               {$11.src}
        shr (8|M0)               r10.0<1>:ud   r23.0<1;1,0>:ud   4:w              
        mov (8|M0)               r9.0<1>:ud    r5.3<4;1,0>:ub                   {I@7}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r76.7<0;0>:ud     r3.0<1>:ud       {I@6} // s0&s1|s2
        and (8|M0)               r12.0<1>:d    r23.0<1;1,0>:d    252645135:d              
        shr (8|M0)               r13.0<1>:ud   r29.0<1;1,0>:ud   4:w              
        mov (8|M0)               r14.0<1>:ud   r11.1<4;1,0>:ub                 
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   13:w              
        shr (8|M0)               r19.0<1>:ud   r29.0<1;1,0>:ud   22:w               {$7.src}
        mov (8|M0)               r18.0<1>:ud   r5.2<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r6.0<1>:ud    acc2.0<1;0>:ud    r76.7<0;0>:ud     r6.0<1>:ud       {I@7} // s0&s1|s2
        sync.nop                             null                             {Compacted,$8.src}
        and (8|M0)               r20.0<1>:d    r10.0<1;1,0>:d    252645135:d               {I@7}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r8.0<1;0>:ud      r76.7<0;0>:ud     r9.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r15.0<1>:f    r3.0<1;1,0>:ud                   {Compacted,I@7}
        mov (8|M0)               r4.0<1>:ud    r12.3<4;1,0>:ub                  {I@7}
(W)     shr (1|M0)               r3.0<1>:ud    r28.1<0;1,0>:ud   24:w               {F@1}
(W)     shr (1|M0)               r3.1<1>:ud    r28.2<0;1,0>:ud   24:w              
(W)     shr (1|M0)               r3.2<1>:ud    r28.1<0;1,0>:ud   2:w              
(W)     shr (1|M0)               r3.3<1>:ud    r28.2<0;1,0>:ud   2:w              
        mov (8|M0)               r21.0<1>:ud   r11.0<4;1,0>:ub                 
        shr (8|M0)               r27.0<1>:ud   r29.0<1;1,0>:ud   5:w               {$9.src}
        mov (8|M0)               r30.0<1>:ud   r5.1<4;1,0>:ub                   {$2.src}
        mov (8|M0)               r36.0<1>:ud   r12.2<4;1,0>:ub                  {$3.src}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r13.0<1;0>:ud     r76.7<0;0>:ud     r14.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r18.0<1>:ud   acc0.0<1;0>:ud    r76.7<0;0>:ud     r18.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r26.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   14:w              
        shl (8|M0)               r8.0<1>:d     r29.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r31.0<1>:f    r9.0<1;1,0>:ud                   {Compacted}
(W)     mul (1|M0)               r3.4<1>:f     r7.1<0;1,0>:f     r2.5<0;1,0>:f   
(W)     mul (1|M0)               r3.5<1>:f     r7.3<0;1,0>:f     -r2.6<0;1,0>:f  
(W)     mov (1|M0)               r3.6<1>:f     r2.7<0;1,0>:ud                  
(W)     mov (1|M0)               r3.7<1>:f     r16.1<0;1,0>:ud                 
        mad (8|M0)               r88.0<1>:f    r2.4<0;0>:f       r15.0<1;0>:f      r16.0<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r19.0<1;0>:ud     r76.7<0;0>:ud     r4.0<1>:ud       // s0&s1|s2
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   23:w              
        mov (8|M0)               r13.0<1>:ud   r20.3<4;1,0>:ub                 
(W)     and (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     63:w               {Compacted,F@7}
(W)     and (1|M0)               r6.1<1>:d     r3.1<0;1,0>:d     63:w               {Compacted}
(W)     and (1|M0)               r6.2<1>:d     r3.2<0;1,0>:d     48:w              
(W)     shr (1|M0)               r6.3<1>:ud    r28.3<0;1,0>:ud   4:w              
(W)     and (1|M0)               r6.4<1>:d     r3.3<0;1,0>:d     48:w              
(W)     shr (1|M0)               r6.5<1>:ud    r28.1<0;1,0>:ud   10:w              
        shr (8|M0)               r9.0<1>:ud    r24.0<1;1,0>:ud   4:w               {F@6}
(W)     shr (1|M0)               r2.5<1>:ud    r28.2<0;1,0>:ud   10:w               {F@5}
        and (8|M0)               r15.0<1>:d    r24.0<1;1,0>:d    252645135:d               {F@1}
        shl (8|M0)               r37.0<1>:d    r29.0<1;1,0>:d    3:w               {Compacted}
        shr (8|M0)               r68.0<1>:ud   r29.0<1;1,0>:ud   6:w              
        mov (8|M0)               r42.0<1>:ud   r5.0<4;1,0>:ub                   {$5.src}
        mov (8|M0)               r69.0<1>:ud   r12.1<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r30.0<1>:ud   r27.0<1;0>:ud     r76.7<0;0>:ud     r30.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r17.0<1>:f    r14.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r43.0<1>:f    r18.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r87.0<1>:f    r2.4<0;0>:f       r26.0<1;0>:f      r16.0<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r36.0<1>:ud   acc0.0<1;0>:ud    r76.7<0;0>:ud     r36.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r8.0<1;0>:ud      r76.7<0;0>:ud     r21.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r92.0<1>:f    r3.5<0;0>:f       r31.0<1;0>:f      r3.4<0>:f        {Compacted}
(W)     mul (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r3.6<0;1,0>:f   
(W)     mul (1|M0)               r2.7<1>:f     r7.3<0;1,0>:f     -r3.7<0;1,0>:f  
        mul (8|M0)               r19.0<1>:f    r88.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$2.dst}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r76.7<0;0>:ud     r13.0<1>:ud      // s0&s1|s2
(W)     shr (1|M0)               r3.0<1>:ud    r28.3<0;1,0>:ud   12:w              
(W)     shr (1|M0)               r3.2<1>:ud    r28.1<0;1,0>:ud   18:w              
(W)     shr (1|M0)               r3.3<1>:ud    r28.2<0;1,0>:ud   18:w              
(W)     and (1|M0)               r3.1<1>:d     r2.5<0;1,0>:d     48:w              
(W)     mov (1|M0)               r5.0<1>:f     r6.0<0;1,0>:ud                   {Compacted,I@7}
(W)     mov (1|M0)               r5.1<1>:f     r6.1<0;1,0>:ud                   {Compacted}
(W)     bfn.0xF8 (1|M0)          r5.2<1>:ud    r28.3<0;0>:ud     r77.2<0;0>:ud     r6.2<0>:ud       // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r5.3<1>:ud    r6.3<0;0>:ud      r77.2<0;0>:ud     r6.4<0>:ud       // s0&s1|s2
        and (8|M0)               r27.0<1>:d    r9.0<1;1,0>:d     252645135:d              
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   15:w              
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   24:w              
        mov (8|M0)               r26.0<1>:ud   r20.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r10.0<1>:ud   r15.3<4;1,0>:ub                 
        mov (8|M0)               r8.0<1>:f     r4.0<1;1,0>:ud                   {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r28.3<0;1,0>:ud   8:w               {F@1}
(W)     and (1|M0)               r4.1<1>:d     r6.5<0;1,0>:d     48:w              
        shl (8|M0)               r71.0<1>:d    r29.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r72.0<1>:ud   r12.0<4;1,0>:ub                 
(W)     shr (1|M0)               r16.1<1>:ud   r28.1<0;1,0>:ud   26:w              
        bfn.0xF8 (8|M0)          r42.0<1>:ud   r37.0<1;0>:ud     r76.7<0;0>:ud     r42.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r69.0<1>:ud   r68.0<1;0>:ud     r76.7<0;0>:ud     r69.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r70.0<1>:f    r30.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r86.0<1>:f    r2.4<0;0>:f       r17.0<1;0>:f      r16.0<0>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r3.5<0;0>:f       r43.0<1;0>:f      r3.4<0>:f        {Compacted}
        mov (8|M0)               r11.0<1>:f    r21.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r31.0<1>:f    r19.0<1;0>:f      r34.0<1;0>:f      r87.0<1>:f       {Compacted}
(W)     and (1|M0)               r7.5<1>:d     r3.2<0;1,0>:d     48:w              
(W)     and (1|M0)               r7.7<1>:d     r3.3<0;1,0>:d     48:w              
(W)     bfn.0xF8 (1|M0)          r7.2<1>:ud    r3.0<0;0>:ud      r77.2<0;0>:ud     r3.1<0>:ud       // s0&s1|s2
(W)     mul (1|M0)               r2.5<1>:f     r7.1<0;1,0>:f     r5.0<0;1,0>:f   
(W)     mul (1|M0)               r3.6<1>:f     r7.3<0;1,0>:f     -r5.1<0;1,0>:f  
(W)     mov (1|M0)               r3.7<1>:f     r5.2<0;1,0>:ud                  
        mov (8|M0)               r9.0<1>:f     r36.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r26.0<1>:ud   acc2.0<1;0>:ud    r76.7<0;0>:ud     r26.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r10.0<1>:ud   acc0.0<1;0>:ud    r76.7<0;0>:ud     r10.0<1>:ud      // s0&s1|s2
(W)     mov (1|M0)               r4.2<1>:f     r5.3<0;1,0>:ud                  
        mad (8|M0)               r96.0<1>:f    r2.7<0;0>:f       r8.0<1;0>:f       r2.6<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r6.0<1>:f     r92.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,I@7}
(W)     bfn.0xF8 (1|M0)          r7.0<1>:ud    r4.0<0;0>:ud      r77.2<0;0>:ud     r4.1<0>:ud       // s0&s1|s2
        mov (8|M0)               r12.0<1>:ud   r27.3<4;1,0>:ub                 
        mov (8|M0)               r37.0<1>:ud   r15.2<4;1,0>:ub                 
        shr (8|M0)               r30.0<1>:ud   r29.0<1;1,0>:ud   16:w              
        mov (8|M0)               r17.0<1>:ud   r20.1<4;1,0>:ub                  {F@7}
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   7:w              
        mov (8|M0)               r19.0<1>:f    r13.0<1;1,0>:ud                  {Compacted}
        and (8|M0)               r14.0<1>:d    r25.0<1;1,0>:d    252645135:d              
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   25:w              
        shr (8|M0)               r13.0<1>:ud   r25.0<1;1,0>:ud   4:w               {F@1}
        shl (8|M0)               r73.0<1>:d    r29.0<1;1,0>:d    1:w               {Compacted}
        shr (8|M0)               r23.0<1>:ud   r29.0<1;1,0>:ud   8:w              
        mov (8|M0)               r22.0<1>:ud   r20.0<4;1,0>:ub                 
        mov (8|M0)               r24.0<1>:ud   r15.1<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r72.0<1>:ud   r71.0<1;0>:ud     r76.7<0;0>:ud     r72.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r90.0<1>:f    r3.5<0;0>:f       r70.0<1;0>:f      r3.4<0>:f        {Compacted}
        mov (8|M0)               r43.0<1>:f    r69.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r85.0<1>:f    r2.4<0;0>:f       r11.0<1;0>:f      r16.0<0>:f       {Compacted}
(W)     shr (1|M0)               r3.2<1>:ud    r28.2<0;1,0>:ud   26:w              
(W)     and (1|M0)               r3.0<1>:d     r16.1<0;1,0>:d    48:w               {Compacted}
(W)     shr (1|M0)               r3.1<1>:ud    r28.3<0;1,0>:ud   28:w              
        mad (8|M0)               r95.0<1>:f    r2.7<0;0>:f       r9.0<1;0>:f       r2.6<0>:f        {Compacted}
        mov (8|M0)               r18.0<1>:f    r42.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r5.0<1>:f     r31.0<1;0>:f      r33.0<1;0>:f      r86.0<1>:f       {Compacted}
        mul (8|M0)               r68.0<1>:f    r96.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               r36.0<1>:f    r6.0<1;0>:f       r40.0<1;0>:f      r91.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r37.0<1>:ud   r30.0<1;0>:ud     r76.7<0;0>:ud     r37.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r17.0<1>:ud   acc0.0<1;0>:ud    r76.7<0;0>:ud     r17.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r100.0<1>:f   r3.6<0;0>:f       r19.0<1;0>:f      r2.5<0>:f       
        shr (8|M0)               r25.0<1>:ud   r29.0<1;1,0>:ud   17:w              
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc2.0<1;0>:ud    r76.7<0;0>:ud     r12.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r20.0<1>:ud   r14.3<4;1,0>:ub                 
        mov (8|M0)               r11.0<1>:f    r26.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r2.4<1>:f     r7.1<0;1,0>:f     r3.7<0;1,0>:f   
(W)     mul (1|M0)               r9.0<1>:f     r7.3<0;1,0>:f     -r4.2<0;1,0>:f  
(W)     mov (1|M0)               r9.1<1>:f     r7.0<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r9.2<1>:f     r7.2<0;1,0>:ud                  
(W)     bfn.0xF8 (1|M0)          r9.3<1>:ud    r7.4<0;0>:ud      r77.2<0;0>:ud     r7.5<0>:ud       {F@7} // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r9.4<1>:ud    r7.6<0;0>:ud      r77.2<0;0>:ud     r7.7<0>:ud       // s0&s1|s2
(W)     shr (1|M0)               r9.5<1>:ud    r28.3<0;1,0>:ud   24:w              
        mov (8|M0)               r31.0<1>:ud   r27.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r6.0<1>:f     r10.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   26:w              
        and (8|M0)               r4.0<1>:d     r13.0<1;1,0>:d    252645135:d               {F@4}
        bfn.0xF8 (8|M0)          r22.0<1>:ud   r73.0<1;0>:ud     r76.7<0;0>:ud     r22.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r23.0<1;0>:ud     r76.7<0;0>:ud     r24.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r94.0<1>:f    r2.7<0;0>:f       r43.0<1;0>:f      r2.6<0>:f        {Compacted}
        mad (8|M0)               r89.0<1>:f    r3.5<0;0>:f       r18.0<1;0>:f      r3.4<0>:f        {Compacted}
        mov (8|M0)               r21.0<1>:f    r72.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r30.0<1>:f    r17.0<1;1,0>:ud                  {Compacted}
        mul (8|M0)               r16.0<1>:f    r100.0<1;1,0>:f   r51.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               r8.0<1>:f     r5.0<1;0>:f       r32.0<1;0>:f      r85.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r68.0<1;0>:f      r46.0<1;0>:f      r95.0<1>:f       {Compacted}
        mad (8|M0)               r99.0<1>:f    r3.6<0;0>:f       r11.0<1;0>:f      r2.5<0>:f       
(W)     mul (1|M0)               r3.3<1>:f     r7.1<0;1,0>:f     r9.1<0;1,0>:f    {F@7}
        mov (8|M0)               r28.0<1>:ud   r15.0<4;1,0>:ub                 
(W)     mov (1|M0)               r3.7<1>:f     r9.4<0;1,0>:ud                   {I@7}
        mad (8|M0)               acc1.0<1>:f   r36.0<1;0>:f      r39.0<1;0>:f      r90.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r31.0<1>:ud   r25.0<1;0>:ud     r76.7<0;0>:ud     r31.0<1>:ud      {I@6} // s0&s1|s2
        mad (8|M0)               r104.0<1>:f   r9.0<0;0>:f       r6.0<1;0>:f       r2.4<0>:f        {Compacted}
        shr (8|M0)               r13.0<1>:ud   r29.0<1;1,0>:ud   9:w              
        bfn.0xF8 (8|M0)          r20.0<1>:ud   acc2.0<1;0>:ud    r76.7<0;0>:ud     r20.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r23.0<1>:ud   r4.3<4;1,0>:ub                   {I@7}
        mov (8|M0)               r18.0<1>:ud   r27.1<4;1,0>:ub                  {F@7}
(W)     mul (1|M0)               r3.4<1>:f     r7.3<0;1,0>:f     -r9.2<0;1,0>:f  
(W)     mov (1|M0)               r3.5<1>:f     r9.3<0;1,0>:ud                  
        mov (8|M0)               r17.0<1>:ud   r14.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r5.0<1>:f     r37.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r32.0<1>:f    r12.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   18:w              
        shr (8|M0)               r15.0<1>:ud   r29.0<1;1,0>:ud   27:w              
(W)     bfn.0xF8 (1|M0)          r6.0<1>:ud    r9.5<0;0>:ud      r77.2<0;0>:ud     r3.0<0>:ud       {F@5} // s0&s1|s2
(W)     bfn.0xEA (1|M0)          r6.1<1>:ud    r3.1<0;0>:ud      r3.2<0;0>:ud      r77.1<0>:ud      // s0|s1&s2
        mov (8|M0)               r34.0<1>:f    r22.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r35.0<1>:f    r24.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r93.0<1>:f    r2.7<0;0>:f       r21.0<1;0>:f      r2.6<0>:f        {Compacted}
        mad (8|M0)               r98.0<1>:f    r3.6<0;0>:f       r30.0<1;0>:f      r2.5<0>:f       
        mad (8|M0)               r33.0<1>:f    acc0.0<1;0>:f     r45.0<1;0>:f      r94.0<1>:f      
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r29.0<1;0>:ud     r76.7<0;0>:ud     r28.0<1>:ud      {I@7} // s0&s1|s2
        mad (8|M0)               r25.0<1>:f    acc1.0<1;0>:f     r38.0<1;0>:f      r89.0<1>:f       {I@7}
        mul (8|M0)               r36.0<1>:f    r104.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               r19.0<1>:f    r16.0<1;0>:f      r50.0<1;0>:f      r99.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r18.0<1>:ud   r13.0<1;0>:ud     r76.7<0;0>:ud     r18.0<1>:ud      {I@7} // s0&s1|s2
        shr (8|M0)               r37.0<1>:ud   r29.0<1;1,0>:ud   1:w               {F@7}
        add (8|M0)               acc1.0<1>:f   r81.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r103.0<1>:f   r9.0<0;0>:f       r5.0<1;0>:f       r2.4<0>:f        {Compacted}
        mad (8|M0)               r108.0<1>:f   r3.4<0;0>:f       r32.0<1;0>:f      r3.3<0>:f        {F@7}
        bfn.0xF8 (8|M0)          r17.0<1>:ud   acc2.0<1;0>:ud    r76.7<0;0>:ud     r17.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r23.0<1>:ud   r15.0<1;0>:ud     r76.7<0;0>:ud     r23.0<1>:ud      {I@7} // s0&s1|s2
(W)     mov (1|M0)               r7.0<1>:f     r6.0<0;1,0>:ud                   {Compacted,I@7}
        mov (8|M0)               r22.0<1>:ud   r14.1<4;1,0>:ub                 
(W)     mov (1|M0)               r7.2<1>:f     r6.1<0;1,0>:ud                   {I@7}
        mov (8|M0)               r24.0<1>:ud   r4.2<4;1,0>:ub                  
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   10:w              
(W)     mul (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r3.5<0;1,0>:f   
(W)     mul (1|M0)               r2.7<1>:f     r7.3<0;1,0>:f     -r3.7<0;1,0>:f  
        mov (8|M0)               r10.0<1>:f    r31.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r16.0<1>:f    r20.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r8.0<1>:ud    r27.0<4;1,0>:ub                  {F@7}
        shr (8|M0)               r5.0<1>:ud    r29.0<1;1,0>:ud   19:w               {F@7}
        mad (8|M0)               r97.0<1>:f    r3.6<0;0>:f       r34.0<1;0>:f      r2.5<0>:f       
        mad (8|M0)               r102.0<1>:f   r9.0<0;0>:f       r35.0<1;0>:f      r2.4<0>:f        {Compacted}
        mad (8|M0)               r26.0<1>:f    r33.0<1;0>:f      r44.0<1;0>:f      r93.0<1>:f       {Compacted}
        mov (8|M0)               r30.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@7}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r19.0<1;0>:f      r49.0<1;0>:f      r98.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r15.0<1>:f    r108.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted,I@6}
        shr (8|M0)               r6.0<1>:ud    r29.0<1;1,0>:ud   2:w              
(W)     mul (1|M0)               r3.0<1>:f     r7.3<0;1,0>:f     -r7.2<0;1,0>:f  
        bfn.0xF8 (8|M0)          r22.0<1>:ud   acc2.0<1;0>:ud    r76.7<0;0>:ud     r22.0<1>:ud      {I@6} // s0&s1|s2
        mov (8|M0)               r31.0<1>:f    r23.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r20.0<1>:f    r28.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r107.0<1>:f   r3.4<0;0>:f       r10.0<1;0>:f      r3.3<0>:f       
        mad (8|M0)               acc2.0<1>:f   r36.0<1;0>:f      r54.0<1;0>:f      r103.0<1>:f      {Compacted,A@1}
        mad (8|M0)               r112.0<1>:f   r2.7<0;0>:f       r16.0<1;0>:f      r2.6<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r37.0<1;0>:ud     r76.7<0;0>:ud     r8.0<1>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r5.0<1;0>:ud      r76.7<0;0>:ud     r24.0<1>:ud      // s0&s1|s2
(W)     mul (1|M0)               r2.5<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f   
        mov (8|M0)               r12.0<1>:ud   r14.0<4;1,0>:ub                 
        mov (8|M0)               r25.0<1>:f    r17.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r19.0<1>:ud   r29.0<1;1,0>:ud   11:w               {F@7}
        mov (8|M0)               r28.0<1>:ud   r4.1<4;1,0>:ub                   {F@6}
        mad (8|M0)               r106.0<1>:f   r3.4<0;0>:f       r30.0<1;0>:f      r3.3<0>:f       
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r97.0<1>:f      
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r101.0<1>:f   r9.0<0;0>:f       r20.0<1;0>:f      r2.4<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   r15.0<1;0>:f      r58.0<1;0>:f      r107.0<1>:f      {Compacted,F@7}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r21.0<1>:f    r112.0<1;1,0>:f   r63.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r5.0<1>:f     r22.0<1;1,0>:ud                  {Compacted,I@4}
        shr (8|M0)               r7.0<1>:ud    r29.0<1;1,0>:ud   3:w               {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r53.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               r116.0<1>:f   r3.0<0;0>:f       r31.0<1;0>:f      r2.5<0>:f        {Compacted}
        mov (8|M0)               r17.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r6.0<1;0>:ud      r76.7<0;0>:ud     r12.0<1>:ud      {I@4} // s0&s1|s2
        mad (8|M0)               r111.0<1>:f   r2.7<0;0>:f       r25.0<1;0>:f      r2.6<0>:f        {Compacted,F@7}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r19.0<1;0>:ud     r76.7<0;0>:ud     r28.0<1>:ud      {I@3} // s0&s1|s2
        mov (8|M0)               r13.0<1>:ud   r4.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<1>:f     r24.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r110.0<1>:f   r2.7<0;0>:f       r5.0<1;0>:f       r2.6<0>:f        {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r52.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r105.0<1>:f   r3.4<0;0>:f       r17.0<1;0>:f      r3.3<0>:f        {F@6}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r57.0<1;0>:f      r106.0<1>:f     
        mov (8|M0)               r15.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@3}
        mad (8|M0)               acc3.0<1>:f   r21.0<1;0>:f      r62.0<1;0>:f      r111.0<1>:f      {Compacted,F@7}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r19.0<1>:f    r116.0<1;1,0>:f   r67.0<1;1,0>:f   {Compacted,I@2}
        mov (8|M0)               r4.0<1>:f     r28.0<1;1,0>:ud                  {Compacted,I@1}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r7.0<1;0>:ud      r76.7<0;0>:ud     r13.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r115.0<1>:f   r3.0<0;0>:f       r9.0<1;0>:f       r2.5<0>:f        {Compacted,F@7}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r105.0<1>:f      {F@7}
        mad (8|M0)               r109.0<1>:f   r2.7<0;0>:f       r15.0<1;0>:f      r2.6<0>:f        {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               r114.0<1>:f   r3.0<0;0>:f       r4.0<1;0>:f       r2.5<0>:f        {Compacted,F@6}
        mov (8|M0)               r16.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc3.0<1>:f   r19.0<1;0>:f      r66.0<1;0>:f      r115.0<1>:f      {Compacted,F@7}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r109.0<1>:f      {F@6}
        mad (8|M0)               r113.0<1>:f   r3.0<0;0>:f       r16.0<1;0>:f      r2.5<0>:f        {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r114.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r113.0<1>:f      {F@3}
        add (8|M0)               r81.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
// Uniform jump leaves the SIMD mask unchanged, bypassing the other streams' loads.
(W&f0.0) jmpi                                Lshared
// m < 2: the block is done.
(~f1.1) goto (8|M0)                          L8648                  L8648                
L5496:
// Token 1: its x (x + 4k bytes, stride r75.5-6) for the eight sub-blocks, then r80 += dot(values[j], x) in j order.
        addc (8|M0)              r3.0<1>:ud    r83.0<1;1,0>:ud   r75.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r84.0<1;0>:ud     r75.6<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
// send: token 1's x[256b + 4 lane .. + 3] (sub-block 0).
        send.ugm (8|M0)          r10      r6      null:0  0x0            0x04403580           {A@3,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
// send: token 1's sub-block 1 (+32 floats).
        send.ugm (8|M0)          r18      r14     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r25.0<1>:ud   r3.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
// send: token 1's sub-block 2 (+64 floats).
        send.ugm (8|M0)          r26      r22     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r30.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        mov (8|M0)               r30.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
// send: token 1's sub-block 3 (+96 floats).
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r36.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r36.0<2>:d    r25.0<1;1,0>:d                  
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
// send: token 1's sub-block 4 (+128 floats).
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r5.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$13.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r16.0<1>:ud   r3.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
// send: token 1's sub-block 5 (+160 floats).
        send.ugm (8|M0)          r42      r14     null:0  0x0            0x04403580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$14.src}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r24.1<2>:ud   r17.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
// send: token 1's sub-block 6 (+192 floats).
        send.ugm (8|M0)          r46      r22     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r24.0<2>:d    r16.0<1;1,0>:d                  
// send: token 1's sub-block 7 (+224 floats).
        send.ugm (8|M0)          r50      r24     null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r88.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r86.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r92.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r80.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r90.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r96.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r95.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r94.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r99.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r98.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r106.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r112.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r111.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r116.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r115.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r114.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r113.0<1>:f     
        add (8|M0)               r80.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
// m < 3: the block is done.
(~f1.0) goto (8|M0)                          L8648                  L8648                
L6552:
// Token 2: its x (x + 8k bytes, stride r75.7/r76.4), then r79 += dot(values[j], x) in j order.
        addc (8|M0)              r3.0<1>:ud    r83.0<1;1,0>:ud   r75.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r84.0<1;0>:ud     r76.4<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
// send: token 2's sub-block 0 of x.
        send.ugm (8|M0)          r10      r6      null:0  0x0            0x04403580           {A@3,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
// send: token 2's sub-block 1 of x.
        send.ugm (8|M0)          r18      r14     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r25.0<1>:ud   r3.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
// send: token 2's sub-block 2 of x.
        send.ugm (8|M0)          r26      r22     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r30.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        mov (8|M0)               r30.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
// send: token 2's sub-block 3 of x.
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r36.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r36.0<2>:d    r25.0<1;1,0>:d                  
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
// send: token 2's sub-block 4 of x.
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r5.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$5.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r16.0<1>:ud   r3.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
// send: token 2's sub-block 5 of x.
        send.ugm (8|M0)          r42      r14     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$6.src}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r24.1<2>:ud   r17.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
// send: token 2's sub-block 6 of x.
        send.ugm (8|M0)          r46      r22     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r24.0<2>:d    r16.0<1;1,0>:d                  
// send: token 2's sub-block 7 of x.
        send.ugm (8|M0)          r50      r24     null:0  0x0            0x04403580           {A@1,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r88.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r86.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r92.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r79.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r90.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r96.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r95.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r94.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r99.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r98.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r106.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r112.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r111.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r116.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r115.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r114.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r113.0<1>:f     
        add (8|M0)               r79.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
// m < 4: the block is done.
(~f0.1) goto (8|M0)                          L8648                  L8648                
L7608:
// Token 3: its x (x + 12k bytes, stride r76.5-6), then r78 += dot(values[j], x) in j order.
        addc (8|M0)              r3.0<1>:ud    r83.0<1;1,0>:ud   r76.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r84.0<1;0>:ud     r76.6<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
// send: token 3's sub-block 0 of x.
        send.ugm (8|M0)          r10      r6      null:0  0x0            0x04403580           {A@3,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
// send: token 3's sub-block 1 of x.
        send.ugm (8|M0)          r18      r14     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r25.0<1>:ud   r3.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
// send: token 3's sub-block 2 of x.
        send.ugm (8|M0)          r26      r22     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r30.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        mov (8|M0)               r30.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
// send: token 3's sub-block 3 of x.
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r36.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r36.0<2>:d    r25.0<1;1,0>:d                  
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
// send: token 3's sub-block 4 of x.
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r5.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$13.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r16.0<1>:ud   r3.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
// send: token 3's sub-block 5 of x.
        send.ugm (8|M0)          r42      r14     null:0  0x0            0x04403580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$14.src}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r24.1<2>:ud   r17.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
// send: token 3's sub-block 6 of x.
        send.ugm (8|M0)          r46      r22     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r24.0<2>:d    r16.0<1;1,0>:d                  
// send: token 3's sub-block 7 of x.
        send.ugm (8|M0)          r50      r24     null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r88.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r86.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r92.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r90.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r96.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r95.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r94.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r99.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r98.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r106.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r112.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r111.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r116.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r115.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r114.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r113.0<1>:f     
        add (8|M0)               r78.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
L8648:
        join (8|M0)                          L8776                                
L8664:
// b += 1, block += 176 bytes; the loop runs while b < blocks.
(W)     add (1|M0)               r77.3<1>:d    r77.3<0;1,0>:d    1:w               {Compacted}
(W)     addc (1|M0)              r117.0<1>:ud  r77.4<0;1,0>:ud   0xB0:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r77.3<0;1,0>:ud   r75.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r75.2<1>:ud   r3.0<0;1,0>:ud    r75.2<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L8776                  L8776                
L8744:
(W)     mov (1|M0)               r77.4<1>:d    r117.0<0;1,0>:d                 
(W)     jmpi                                 L808                                
Lshared:
// Copy the FP32 partial sums before any horizontal reduction. The next block
// accumulates in exactly the same order as four independent scalar projections.
        mov (8|M0)               r80.0<1>:f    r81.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r79.0<1>:f    r81.0<1;1,0>:f
        mov (8|M0)               r78.0<1>:f    r81.0<1;1,0>:f
(W)     jmpi                                 L8664
L8776:
        join (8|M0)                          L10056                                
L8792:
// Epilogue: out = row < split ? y + row : z + (row - split) (r77.7 low, r117.1 high), stride = split or n - split
// (r117.2); m == 0 stores nothing.
(W)     shl (1|M0)               r2.4<1>:d     r75.0<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r75.0<0;1,0>:d    -r2.2<0;1,0>:d   {Compacted}
(W)     addc (1|M0)              r118.0<1>:ud  r2.4<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r119.0<1>:ud  r4.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     shr (1|M0)               r2.5<1>:ud    r75.0<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r77.5<1>:ud   r3.0<0;0>:ud      r2.5<0;0>:ud      r1.5<0>:ud       {I@3}
(W)     add3 (1|M0)              r77.6<1>:ud   r6.0<0;0>:ud      r5.0<0;0>:ud      r1.7<0>:ud       {I@2}
(f1.1)  goto (8|M0)                          L10056                  L10056                
L8960:
// Token 0: the subgroup sum of r81 (pairs of four, two, one: sub_group_reduce_add's order); lane 0 stores it.
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r75.0<0;1,0>:ud   r2.2<0;1,0>:ud  
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted,I@4}
        mov (8|M0)               r3.0<1>:f     r81.0<1;1,0>:f                   {Compacted}
(W)     add (1|M0)               r2.4<1>:d     r2.1<0;1,0>:d     -r2.2<0;1,0>:d  
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(W&f1.1) sel (1|M0)              r77.7<1>:d    r118.0<0;1,0>:d   r119.0<0;1,0>:d 
(W&f1.1) sel (1|M0)              r117.1<1>:d   r77.5<0;1,0>:d    r77.6<0;1,0>:d   {I@6}
(W&f1.1) sel (1|M0)              r117.2<1>:d   r2.2<0;1,0>:d     r2.4<0;1,0>:d    {I@4}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@4}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r76.0<1;1,0>:w    0:w              
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r120.0<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L9208                  L9208                
L9168:
(W)     mov (1|M0)               r4.0<2>:d     r77.7<0;1,0>:d                   {I@5}
(W)     mov (1|M0)               r4.1<2>:f     r117.1<0;1,0>:f                  {Compacted,I@5}
// send: store.ugm.d32x1t: token 0's result to out[0].
(W)     send.ugm (1|M0)          null     r4      r120:1  0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9208:
        join (8|M0)                          L10056                                
L9224:
// Token 1 (m > 1): the sum of r80, stored to out[stride].
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.3<0;1,0>:d     1:w              
(f1.0)  goto (8|M0)                          L10056                  L10056                
L9256:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r80.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r122.0<1>:f   r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L9488                  L9488                
L9392:
(W)     shl (1|M0)               r2.4<1>:d     r117.2<0;1,0>:d   2:w               {F@1}
(W)     shr (1|M0)               r2.5<1>:ud    r117.2<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r77.7<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r117.1<0;0>:ud    r2.5<0>:ud       {I@1}
// send: store.ugm.d32x1t: token 1's result to out[stride].
(W)     send.ugm (1|M0)          null     r6      r122:1  0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9488:
        join (8|M0)                          L10056                                
L9504:
// Token 2 (m > 2): the sum of r79, stored to out[2 * stride].
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x2:uw             
(~f0.1) goto (8|M0)                          L10056                  L10056                
L9536:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r79.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r124.0<1>:f   r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L9768                  L9768                
L9664:
(W)     shl (1|M0)               r2.4<1>:d     r117.2<0;1,0>:d   3:w               {F@1}
(W)     shr (1|M0)               r2.5<1>:ud    r117.2<0;1,0>:ud  29:w              
(W)     addc (1|M0)              r3.0<1>:ud    r77.7<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r117.1<0;0>:ud    r2.5<0>:ud       {I@1}
// send: store.ugm.d32x1t: token 2's result to out[2 * stride].
(W)     send.ugm (1|M0)          null     r6      r124:1  0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9768:
        join (8|M0)                          L10056                                
L9784:
// Token 3 (m > 3): the sum of r78, stored to out[3 * stride].
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     3:w              
(f0.0)  goto (8|M0)                          L10056                  L10056                
L9816:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r78.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r126.0<1>:f   r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L10056                  L10056                
L9944:
(W)     mul (1|M0)               acc0.0<1>:ud  r117.2<0;1,0>:ud  0xC:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r117.2<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r77.7<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$5.src}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r117.1<0;0>:ud    r4.0<0>:ud       {I@1}
// send: store.ugm.d32x1t: token 3's result to out[3 * stride].
(W)     send.ugm (1|M0)          null     r8      r126:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10056:
        join (8|M0)                          L10072                                
L10072:
// End of thread.
(W)     mov (8|M0)               r127.0<1>:f   r74.0<1;1,0>:f                   {Compacted}
// send: end of thread (the thread payload back through r127).
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L10096:
(W)     mov (16|M0)              null<1>:ud    0xA38A2728:ud                             
(W)     mov (16|M0)              null<1>:ud    0xF7DAE576:ud                             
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
