// dense_q6k_m(x, weights, y, k, n, m): dense_q6k over m <= 4 tokens (the verify trunk's head). Each block is
// decoded once and multiplied into every token's sum with dense_q6k's own expressions in its order, so each
// token's result is bit-identical to dense_q6k on it alone. x: m rows of k; y: m rows of n.
// Q6_K padded to 212 bytes: 128 low-nibble bytes, 64 bytes of top bit pairs, 16 int8 scales (one per 16 values)
// at 192, d (half) at 208. SIMD8, the native width: one row per subgroup, 16 rows per group of 128; lane l
// takes bytes 4l..4l+3 of each 32-byte stretch: in half h, low words l and l + 8, top word l, and scale bytes
// 8h + l / 4 + 2p. The vocabulary matrix is read at the bandwidth limit, so each token's activations are read
// where they are used. Source of truth (bootstrapped from ../dense_q6k_m.cl); stateless 64-bit addressing.
// Registers: arguments x r1.0-1, weights r1.2-3, y r1.4-5, k r1.6, n r1.7, m r2.0. row r37.0; blocks = k / 256
// r37.1; the block address r39.6 (low) and r37.2 (high); b r39.5; x + 16 * lane r48/r50 (the lane's first
// activation); 8 * (lane / 4) r46 (the scale shift); the per-lane sums r42-r45 (tokens 0-3); flags m > 1, 2, 3.
L0:
// Prologue: the arguments by an oword block read.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r36.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// row = group * 16 + subgroup; rows past n leave at once.
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.1<1>:d     r36.1<0;1,0>:d    4:w               {Compacted,A@1}
(W)     add (1|M0)               r37.0<1>:d    r36.8<0;1,0>:ub   r2.1<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r37.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L8904                  L8904                
L168:
// blocks = k >> 8; block = weights + row * blocks * 212 (64-bit); no blocks: the sums stay 0.
(W)     shr (1|M0)               r37.1<1>:ud   r1.6<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r39.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r37.0<0;1,0>:ud   r37.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r37.0<0;1,0>:ud   r37.1<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r37.1<0;1,0>:d    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r2.1<1>:d     r4.0<0;1,0>:d     0xD4:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r41.0<1>:ud   r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r37.2<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.0) goto (8|M0)                          L440                  L440                
L376:
        mov (8|M0)               r42.0<1>:ud   0x0:ud                             
        mov (8|M0)               r43.0<1>:ud   0x0:ud                             
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L440                  L7768                
L440:
        join (8|M0)                          L7768                                
L456:
// Loop set-up: x + 16 * lane, the scale shift, the distances k * 4, k * 8 and k * 12 between tokens' x, the
// mask 0x0F0F0F0F, the sums = 0, b = 0, and the token-count flags (m == 0 kept in r41.6).
        shl (8|M0)               r4.0<1>:d     r39.0<1;1,0>:uw   4:w              
        shl (8|M0)               r3.0<1>:d     r39.0<1;1,0>:uw   1:w              
        addc (8|M0)              r48.0<1>:ud   r1.0<0;1,0>:ud    r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w              
        add (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud  r1.1<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0xC:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r1.6<0;1,0>:ud    0xC:ud              {AccWrEn}
        and (8|M0)               r46.0<1>:d    r3.0<1;1,0>:d     24:w               {Compacted,I@6}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x1:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(W)     shl (1|M0)               r37.3<1>:d    r1.6<0;1,0>:d     3:w              
(W)     shr (1|M0)               r37.4<1>:ud   r1.6<0;1,0>:ud    29:w              
(W)     shl (1|M0)               r37.5<1>:d    r1.6<0;1,0>:d     2:w              
(W)     shr (1|M0)               r37.6<1>:ud   r1.6<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r39.4<1>:f    0xF0F0F0F:f                              
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r39.5<1>:d    0:w                              
(W)     mov (1|M0)               r39.6<1>:d    r41.0<0;1,0>:d                  
(W)     mov (1|M0)               r41.6<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r41.1<1>:d    r4.0<0;1,0>:d                   
        xor (8|M0)               r47.0<1>:d    r46.0<1;1,0>:d    16:w               {Compacted}
(W)     mov (1|M0)               r37.7<1>:ud   r3.0<0;1,0>:ud                  
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x3:uw             
// Per block b, half 0: the addresses of d (block + 208), the scales (+ 192), the top bits (+ 128) and the
// low nibbles.
L816:
(W)     addc (1|M0)              r3.0<1>:ud    r39.6<0;1,0>:ud   0xD0:ud              {AccWrEn,I@6}
(W)     mov (1|M0)               r2.4<2>:d     r39.6<0;1,0>:d                  
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r39.6<0;1,0>:ud   0xC0:ud              {AccWrEn}
(W)     mov (1|M0)               r2.5<2>:d     r37.2<0;1,0>:d                  
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r39.6<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (2|M0)               r11.0<1>:ud   r2.4<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r2.3<2>:ud    r8.0<0;1,0>:ud    r37.2<0;1,0>:ud  {I@2}
// load.ugm.d32x16t: low words l and l + 8 (two rows, ql). load.ugm.d32x8t: top word l (qh).
(W)     send.ugm (1|M0)          r14      r11     null:0  0x0            0x0220D580           {$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r9.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     mov (1|M0)               r12.0<2>:f    r5.0<0;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0210C580           {$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     add (1|M0)               r12.1<2>:ud   r6.0<0;1,0>:ud    r37.2<0;1,0>:ud 
(W)     mov (1|M0)               r16.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
// load.ugm.d32x4t: the 16 scale bytes (r49), the same for every lane. load.ugm.d16u32: d (half).
(W)     send.ugm (1|M0)          r49      r12     null:0  0x0            0x0210B580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     add (1|M0)               r16.1<2>:ud   r4.0<0;1,0>:ud    r37.2<0;1,0>:ud 
(W)     shl (1|M0)               r2.1<1>:d     r39.5<0;1,0>:d    8:w              
(W)     send.ugm (1|M0)          r8       r16     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Four 6-bit values per word ((ql & 0x0F0F0F0F) | top bits << 4), then (q + 96) ^ 128 per byte = q - 32 as
// int8, converted to float; scale = d * the four int8 scales at this lane's shift.
(W)     mov (1|M0)               f1.1<1>:uw    r41.6<0;1,0>:uw                 
(W)     shl (1|M0)               r2.2<1>:d     r2.1<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r8.1<1>:ud    r2.1<0;1,0>:ud    30:w               {$4.dst}
        addc (8|M0)              r51.0<1>:ud   r48.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r54.0<1>:ud   acc0.0<1;0>:ud    r50.0<1;0>:ud     r8.1<0>:ud       {I@2}
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {$1.dst}
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   4:w              
        shl (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,$2.dst}
        shl (8|M0)               r17.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r20.0<1>:ud   r10.0<1;1,0>:ud   2:w              
        and (8|M0)               r9.0<1>:d     r10.0<1;1,0>:d    808464432:d              
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    808464432:d               {I@4}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    808464432:d               {I@4}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    808464432:d               {I@4}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r39.4<0;0>:ud     r9.0<1>:ud       {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r14.0<1;0>:ud     r39.4<0;0>:ud     r13.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r15.0<1;0>:ud     r39.4<0;0>:ud     r17.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r20.0<1>:ud   acc2.0<1;0>:ud    r39.4<0;0>:ud     r20.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               acc2.0<1>:d   r4.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1616928864:d               {I@4}
        shr (8|M0)               r7.0<1>:ud    r49.0<0;1,0>:ud   r46.0<1;1,0>:d   {$3.dst}
        shr (8|M0)               r15.0<1>:ud   r49.1<0;1,0>:ud   r46.0<1;1,0>:d  
        shr (8|M0)               r6.0<1>:ud    r49.0<0;1,0>:ud   r47.0<1;1,0>:d  
        xor (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        shr (8|M0)               r4.0<1>:ud    r49.1<0;1,0>:ud   r47.0<1;1,0>:d  
        xor (8|M0)               r10.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        xor (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    -2139062144:d               {I@7}
        xor (8|M0)               r14.0<1>:d    r20.0<1;1,0>:d    -2139062144:d               {I@7}
(W)     mov (1|M0)               r39.7<1>:f    r8.0<0;1,0>:hf                  
        mov (8|M0)               r3.0<1>:f     r7.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r16.0<1>:f    r6.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r22.0<4>:ub   r13.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r5.0<1>:f     r15.0<4;1,0>:b                  
        mov (8|M0)               r11.0<1>:f    r4.0<4;1,0>:b                    {A@3}
        mov (8|M0)               r9.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r17.0<4>:ub   r10.2<4;1,0>:ub                 
        mov (8|M0)               r18.0<4>:ub   r10.3<4;1,0>:ub                 
        mov (8|M0)               r19.0<4>:ub   r12.1<4;1,0>:ub                 
        mov (8|M0)               r20.0<4>:ub   r12.2<4;1,0>:ub                 
        mov (8|M0)               r21.0<4>:ub   r12.3<4;1,0>:ub                 
        mov (8|M0)               r23.0<4>:ub   r14.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r7.0<4>:ub    r13.2<4;1,0>:ub                  {F@4}
        mov (8|M0)               r6.0<4>:ub    r13.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r15.0<4>:ub   r14.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r4.0<4>:ub    r14.2<4;1,0>:ub                  {F@1}
        mov (8|M0)               r65.0<1>:f    r13.0<4;1,0>:b                  
        mov (8|M0)               r53.0<1>:f    r10.0<4;1,0>:b                  
        mov (8|M0)               r60.0<1>:f    r12.0<4;1,0>:b                  
        mov (8|M0)               r69.0<1>:f    r14.0<4;1,0>:b                  
        mul (8|M0)               r55.0<1>:f    r39.7<0;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r56.0<1>:f    r39.7<0;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r66.0<1>:f    r22.0<4;1,0>:b                  
        mul (8|M0)               r64.0<1>:f    r39.7<0;1,0>:f    r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r52.0<1>:f    r39.7<0;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r57.0<1>:f    r9.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r58.0<1>:f    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r59.0<1>:f    r18.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r61.0<1>:f    r19.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r62.0<1>:f    r20.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r63.0<1>:f    r21.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r72.0<1>:f    r23.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r67.0<1>:f    r7.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r68.0<1>:f    r6.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r70.0<1>:f    r15.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r71.0<1>:f    r4.0<4;1,0>:b                    {I@1}
(f1.1)  goto (8|M0)                          L2648                  L2648                
// Token 0 (m >= 1): load.ugm.d32x4 its activations b * 256 + 4 * lane + 0, 32, 64, 96 (+ 128h); then
// sum = fma(dot(v_i, a_i), scale_i, sum) for the four quarters in order.
L2152:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<2>:d     r51.0<1;1,0>:d                   {F@1}
        mov (8|M0)               r4.1<2>:d     r54.0<1;1,0>:d                  
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r51.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r4      null:0  0x0            0x04403580           {A@3,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r12.1<2>:ud   r6.0<1;1,0>:ud    r54.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                   
        addc (8|M0)              r15.0<1>:ud   r51.0<1;1,0>:ud   0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r20.1<2>:ud   r14.0<1;1,0>:ud   r54.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r20.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r28.1<2>:ud   r22.0<1;1,0>:ud   r54.0<1;1,0>:ud  {Compacted,I@2}
        send.ugm (8|M0)          r24      r20     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r28.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r28     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r57.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r53.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r45.0<1;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r61.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r67.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r25.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r56.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               r45.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r52.0<1>:f      
L2648:
        join (8|M0)                          L7768                                
L2664:
// Token 1 (m > 1): the same on x + k.
(~f1.0) goto (8|M0)                          L3200                  L3200                
L2680:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   r37.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r54.0<1;0>:ud     r37.6<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r57.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r53.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r44.0<1;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r61.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r67.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r56.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               r44.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r52.0<1>:f      
L3200:
        join (8|M0)                          L7768                                
L3216:
// Token 2 (m > 2): x + 2k.
(~f0.1) goto (8|M0)                          L3752                  L3752                
L3232:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   r37.3<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r54.0<1;0>:ud     r37.4<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r57.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r53.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r43.0<1;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r61.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r67.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r56.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               r43.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r52.0<1>:f      
L3752:
        join (8|M0)                          L7768                                
L3768:
// Token 3 (m > 3): x + 3k.
(~f0.0) goto (8|M0)                          L4304                  L4304                
L3784:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   r37.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r54.0<1;0>:ud     r41.1<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r57.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r53.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r61.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r67.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r56.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               r42.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r52.0<1>:f      
L4304:
        join (8|M0)                          L7768                                
// Half 1: load.ugm.d32x8t its top word and load.ugm.d32x16t its two low words (block + 160, + 64), decoded as
// half 0 with scale bytes 8..15; then each token's activations + 128 as above.
L4320:
(W)     addc (1|M0)              r3.0<1>:ud    r39.6<0;1,0>:ud   0x40:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r41.6<0;1,0>:uw                 
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r39.6<0;1,0>:ud   0xA0:ud              {AccWrEn}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r2.3<2>:ud    r6.0<0;1,0>:ud    r37.2<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r2.5<2>:ud    r4.0<0;1,0>:ud    r37.2<0;1,0>:ud 
(W)     mov (2|M0)               r7.0<1>:ud    r2.2<1;1,0>:ud                   {I@2}
(W)     mov (2|M0)               r9.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     send.ugm (1|M0)          r8       r7      null:0  0x0            0x0210C580           {A@2,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0220D580           {A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        addc (8|M0)              r91.0<1>:ud   r51.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        add (8|M0)               r94.0<1>:ud   acc0.0<1;1,0>:ud  r54.0<1;1,0>:ud 
        shl (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,$5.dst}
        shl (8|M0)               r13.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r16.0<1>:ud   r8.0<1;1,0>:ud    2:w              
        and (8|M0)               r4.0<1>:d     r8.0<1;1,0>:d     808464432:d              
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   4:w               {$6.dst}
        shr (8|M0)               acc2.0<1>:ud  r11.0<1;1,0>:ud   4:w              
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    808464432:d               {I@6}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    808464432:d               {I@6}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    808464432:d               {I@6}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    acc0.0<1;0>:ud    r39.4<0;0>:ud     r4.0<1>:ud       {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r5.0<1>:ud    r10.0<1;0>:ud     r39.4<0;0>:ud     r12.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r7.0<1>:ud    r11.0<1;0>:ud     r39.4<0;0>:ud     r13.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r16.0<1>:ud   acc2.0<1;0>:ud    r39.4<0;0>:ud     r16.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               acc2.0<1>:d   r5.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               r14.0<1>:d    r7.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    1616928864:d               {I@4}
        shr (8|M0)               r6.0<1>:ud    r49.3<0;1,0>:ud   r46.0<1;1,0>:d  
        shr (8|M0)               r12.0<1>:ud   r49.2<0;1,0>:ud   r46.0<1;1,0>:d  
        shr (8|M0)               r10.0<1>:ud   r49.2<0;1,0>:ud   r47.0<1;1,0>:d  
        shr (8|M0)               r3.0<1>:ud    r49.3<0;1,0>:ud   r47.0<1;1,0>:d  
        xor (8|M0)               r17.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        xor (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        xor (8|M0)               r8.0<1>:d     r14.0<1;1,0>:d    -2139062144:d               {I@7}
        xor (8|M0)               r18.0<1>:d    r16.0<1;1,0>:d    -2139062144:d               {I@7}
        mov (8|M0)               r11.0<1>:f    r6.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r5.0<1>:f     r12.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r7.0<1>:f     r10.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r13.0<1>:f    r3.0<4;1,0>:b                    {I@5}
        mov (8|M0)               r21.0<4>:ub   r17.1<4;1,0>:ub                  {I@4}
        mov (8|M0)               r22.0<4>:ub   r17.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r15.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r14.0<4>:ub   r15.2<4;1,0>:ub                 
        mov (8|M0)               r4.0<4>:ub    r15.3<4;1,0>:ub                 
        mov (8|M0)               r16.0<4>:ub   r8.1<4;1,0>:ub                   {I@7}
        mov (8|M0)               r19.0<4>:ub   r8.2<4;1,0>:ub                  
        mov (8|M0)               r20.0<4>:ub   r8.3<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r18.2<4;1,0>:ub                  {A@4}
        mov (8|M0)               r12.0<4>:ub   r17.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r10.0<4>:ub   r18.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r3.0<4>:ub    r18.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r82.0<1>:f    r17.0<4;1,0>:b                  
        mov (8|M0)               r80.0<1>:f    r15.0<4;1,0>:b                  
        mov (8|M0)               r78.0<1>:f    r8.0<4;1,0>:b                   
        mov (8|M0)               r85.0<1>:f    r18.0<4;1,0>:b                  
        mul (8|M0)               r74.0<1>:f    r39.7<0;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r86.0<1>:f    r39.7<0;1,0>:f    r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r73.0<1>:f    r39.7<0;1,0>:f    r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r75.0<1>:f    r39.7<0;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r96.0<1>:f    r21.0<4;1,0>:b                  
        mov (8|M0)               r92.0<1>:f    r22.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r81.0<1>:f    r9.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r76.0<1>:f    r14.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r77.0<1>:f    r4.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r88.0<1>:f    r16.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r84.0<1>:f    r19.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r79.0<1>:f    r20.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r89.0<1>:f    r6.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r83.0<1>:f    r12.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r87.0<1>:f    r10.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r90.0<1>:f    r3.0<4;1,0>:b                    {I@1}
(f1.1)  goto (8|M0)                          L5976                  L5976                
L5480:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   0x280:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r4.0<2>:d     r91.0<1;1,0>:d                  
        mov (8|M0)               r4.1<2>:d     r94.0<1;1,0>:d                  
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r51.0<1;1,0>:ud   0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r4      null:0  0x0            0x04403580           {A@3,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r12.1<2>:ud   r6.0<1;1,0>:ud    r54.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                   
        addc (8|M0)              r15.0<1>:ud   r51.0<1;1,0>:ud   0x380:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r20.1<2>:ud   r14.0<1;1,0>:ud   r54.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r20.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r28.1<2>:ud   r22.0<1;1,0>:ud   r54.0<1;1,0>:ud  {Compacted,I@2}
        send.ugm (8|M0)          r24      r20     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r28.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r28     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r81.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r80.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r45.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r88.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r78.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r25.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r73.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r74.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               r45.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r75.0<1>:f      
L5976:
        join (8|M0)                          L7768                                
L5992:
(~f1.0) goto (8|M0)                          L6528                  L6528                
L6008:
        addc (8|M0)              r3.0<1>:ud    r91.0<1;1,0>:ud   r37.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r94.0<1;0>:ud     r37.6<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r81.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r80.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r44.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r88.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r78.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r73.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r74.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               r44.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r75.0<1>:f      
L6528:
        join (8|M0)                          L7768                                
L6544:
(~f0.1) goto (8|M0)                          L7080                  L7080                
L6560:
        addc (8|M0)              r3.0<1>:ud    r91.0<1;1,0>:ud   r37.3<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r94.0<1;0>:ud     r37.4<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r81.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r80.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r43.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r88.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r78.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r73.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r74.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               r43.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r75.0<1>:f      
L7080:
        join (8|M0)                          L7768                                
L7096:
(~f0.0) goto (8|M0)                          L7632                  L7632                
L7112:
        addc (8|M0)              r3.0<1>:ud    r91.0<1;1,0>:ud   r37.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r94.0<1;0>:ud     r41.1<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r81.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r80.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r88.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r78.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r73.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r74.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               r42.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r75.0<1>:f      
L7632:
        join (8|M0)                          L7768                                
// b += 1; the next block (block + 212); loop while b < blocks.
L7648:
(W)     add (1|M0)               r39.5<1>:d    r39.5<0;1,0>:d    1:w              
(W)     addc (1|M0)              r93.0<1>:ud   r39.6<0;1,0>:ud   0xD4:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r39.5<0;1,0>:ud   r37.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r37.2<1>:ud   r3.0<0;1,0>:ud    r37.2<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L7768                  L7768                
L7736:
(W)     mov (1|M0)               r39.6<1>:d    r93.0<0;1,0>:d                  
(W)     jmpi                                 L816                                
L7768:
        join (8|M0)                          L8904                                
// Epilogue, per token t < m: sub_group_reduce_add of its sum; lane 0 stores y[t * n + row]
// (store.ugm.d32x1t).
L7784:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L8904                  L8904                
L7816:
(W)     mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:f     r45.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r37.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r39.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r95.0<1>:ud   r2.1<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.2<1>:ud    r37.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add3 (1|M0)              r41.2<1>:ud   r3.0<0;0>:ud      r2.2<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r98.0<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L8048                  L8048                
L8008:
(W)     mov (1|M0)               r4.0<2>:f     r95.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r41.2<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r98:1   0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8048:
        join (8|M0)                          L8904                                
L8064:
// Token 1 (m > 1).
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<0;1,0>:d     1:w              
(f1.1)  goto (8|M0)                          L8904                  L8904                
L8096:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r44.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r100.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L8328                  L8328                
L8232:
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     2:w               {F@1}
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r95.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r41.2<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r100:1  0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8328:
        join (8|M0)                          L8904                                
L8344:
// Token 2 (m > 2).
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(~f1.0) goto (8|M0)                          L8904                  L8904                
L8376:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r43.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r102.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L8608                  L8608                
L8504:
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     3:w               {F@1}
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    29:w              
(W)     addc (1|M0)              r3.0<1>:ud    r95.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r41.2<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r102:1  0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8608:
        join (8|M0)                          L8904                                
L8624:
// Token 3 (m > 3).
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     3:w              
(f0.1)  goto (8|M0)                          L8904                  L8904                
L8656:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r42.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r104.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L8904                  L8904                
L8784:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0xC:uw             
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r95.0<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$9)                
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r41.2<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r104:1  0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
// Exit: the thread ends.
L8904:
        join (8|M0)                          L8920                                
L8920:
(W)     mov (8|M0)               r127.0<1>:f   r36.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8944:
(W)     mov (16|M0)              null<1>:ud    0xC84E869D:ud                             
(W)     mov (16|M0)              null<1>:ud    0x3623C4DC:ud                             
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
