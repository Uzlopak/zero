// hc_down_q8_m(x, w, words, scales, y, norms, width, n, rank, scale, epsilon, m): hc_down_q8 over m <= 2 tokens
// (the verify trunk). Each row's int8 words and scale are loaded once per chunk and multiplied into both tokens'
// sums with hc_down_q8's own expressions in its order, so each token's results are bit-identical to hc_down_q8
// on it alone. x: m residuals of [4][width]; y: m rows of n; norms: m rows of 4. y[t][row] = sum over streams s
// of r_s * dot(row segment s, x[t][s] * w[s]), r_s = rsqrt(sum(x[t][s]^2) / width + epsilon), then v * scale
// with SiLU below rank. Workgroup of 16 subgroups of 8 takes two rows; subgroup p takes the 128-value chunks
// p, p + 16, ... of each stream, lane l values 16l..16l+15; each subgroup also sums its values' squares per
// token and stream. The second token's residual is read at x + (m > 1) * 4 * width: a single token reads its
// own twice and drops the second sums. The partial sums meet in SLM in subgroup order (partial[t][r][s][p] at
// 0, squares[t][s][p] at 1024); group 0 stores each token's r_s to norms. Baseline ../hc_down_q8_m.cl.
// Registers: arguments x r4.0-1, w r4.2-3, words r4.4-5, scales r4.6-7, y r5.0-1, norms r5.2-3, width r5.4,
// n r5.5, rank r5.6, scale r5.7, epsilon r6.0, m r6.1; chunks = width / 128 r123.0; the subgroup's chunk c
// r6.7; first = group * 2 r124.7; the 24 sums (2 tokens x 2 rows x 4 streams) and 8 squares in r98-r122.
L0:
// Prologue block reads: local ids, then the arguments and work-group sizes.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
// Set-up: first, the second token's offset 16 * width bytes (if m > 1); a subgroup whose first chunk is past
// width / 128 skips the loops (its sums stay zero, below).
(W)     mov (8|M0)               r103.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
(W)     cmp (1|M0)    (gt)f1.1   r2.0<1>:ud    r6.1<0;1,0>:ud    0x1:uw              {A@1}
(W)     shl (1|M0)               r123.3<1>:d   r5.4<0;1,0>:d     2:w              
(W)     mov (1|M0)               r123.2<1>:d   r4.0<0;1,0>:d                   
(W)     shr (1|M0)               r123.0<1>:ud  r5.4<0;1,0>:ud    7:w              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     and (1|M0)               r3.0<1>:d     r123.3<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r124.5<1>:d   r103.8<0;1,0>:ub                
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r123.0<0;1,0>:ud  r124.5<0;1,0>:ud {I@2}
(W)     addc (1|M0)              r125.0<1>:ud  r3.1<0;1,0>:ud    r123.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (1|M0)               r125.1<1>:f   r103.1<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r123.1<1>:f   r4.1<0;1,0>:f                    {Compacted}
(W)     shr (1|M0)               r6.2<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (8|M0)               r126.0<1>:w   0x76543210:v                              
(W)     shl (1|M0)               r124.7<1>:d   r125.1<0;1,0>:d   1:w               {F@2}
(W)     add3 (1|M0)              r124.4<1>:ud  r7.0<0;0>:ud      r6.2<0;0>:ud      r123.1<0>:ud     {A@1}
(f1.1)  goto (8|M0)                          L856                  L856                
L552:
        mov (8|M0)               r116.0<1>:ud  0x0:ud                             
        mov (8|M0)               r115.0<1>:ud  0x0:ud                             
        mov (8|M0)               r114.0<1>:ud  0x0:ud                             
        mov (8|M0)               r113.0<1>:ud  0x0:ud                             
        mov (8|M0)               r118.0<1>:ud  0x0:ud                             
        mov (8|M0)               r119.0<1>:ud  0x0:ud                             
        mov (8|M0)               r108.0<1>:ud  0x0:ud                             
        mov (8|M0)               r107.0<1>:ud  0x0:ud                             
        mov (8|M0)               r106.0<1>:ud  0x0:ud                             
        mov (8|M0)               r105.0<1>:ud  0x0:ud                             
        mov (8|M0)               r104.0<1>:ud  0x0:ud                             
        mov (8|M0)               r117.0<1>:ud  0x0:ud                             
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r122.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r121.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L856                  L15520                
L856:
        join (8|M0)                          L15520                                
// Loop set-up: rows min(first, n - 1) and min(first + 1, n - 1); their word offsets row * width (dwords) and
// scale offsets row * width / 8 (halves); the lane's value offset 16 * lane; the sums = 0.
L872:
(W)     add (1|M0)               r2.4<1>:d     r5.5<0;1,0>:d     -1:w              
(W)     and (1|M0)               r2.5<1>:d     r5.4<0;1,0>:d     1073741823:d              
(W)     sel (1|M0)    (lt)f0.0   r2.7<1>:ud    r124.7<0;1,0>:ud  r2.4<0;1,0>:ud   {I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r123.3<0;1,0>:ud  5:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.7<0;1,0>:ud    r2.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r8.0<1>:ud    r2.7<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r3.0<1>:d     r124.7<0;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.7<0;1,0>:ud    r2.12<0;1,0>:uw  {I@5}
(W)     sel (1|M0)    (lt)f0.0   r6.2<1>:ud    r3.0<0;1,0>:ud    r2.4<0;1,0>:ud   {I@3}
(W)     mach (1|M0)              r10.0<1>:ud   r2.7<0;1,0>:ud    r2.6<0;1,0>:ud   {AccWrEn}
        shl (8|M0)               r2.0<1>:w     r126.0<1;1,0>:w   4:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.2<0;1,0>:ud    r2.10<0;1,0>:uw  {I@4}
(W)     mach (1|M0)              r12.0<1>:ud   r6.2<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r3.1<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.2<0;1,0>:ud    r2.12<0;1,0>:uw 
(W)     mach (1|M0)              r14.0<1>:ud   r6.2<0;1,0>:ud    r2.6<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r123.7<1>:d   r7.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r2.4<1>:d     r10.0<0;1,0>:d    1:w               {Compacted}
(W)     shr (1|M0)               r15.0<1>:ud   r9.0<0;1,0>:ud    31:w               {I@7}
(W)     shl (1|M0)               r6.3<1>:d     r12.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shr (1|M0)               r6.2<1>:ud    r11.0<0;1,0>:ud   30:w               {I@7}
(W)     shr (1|M0)               r16.0<1>:ud   r13.0<0;1,0>:ud   31:w               {I@6}
(W)     shl (1|M0)               r7.0<1>:d     r14.0<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r124.3<1>:d   r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r124.2<1>:d   r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r124.1<1>:d   r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r124.0<1>:d   r4.7<0;1,0>:d                   
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r6.7<1>:d     r124.5<0;1,0>:d                 
(W)     shl (1|M0)               r123.5<1>:d   r9.0<0;1,0>:d     1:w               {Compacted}
(W)     shl (1|M0)               r123.3<1>:d   r11.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r6.5<1>:d     r13.0<0;1,0>:d    1:w               {Compacted}
(W)     or (1|M0)                r123.6<1>:d   r3.1<0;1,0>:d     r3.0<0;1,0>:d   
(W)     or (1|M0)                r123.4<1>:d   r2.4<0;1,0>:d     r15.0<0;1,0>:d  
(W)     or (1|M0)                r6.6<1>:d     r6.3<0;1,0>:d     r6.2<0;1,0>:d   
(W)     or (1|M0)                r6.4<1>:d     r7.0<0;1,0>:d     r16.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               r6.3<1>:d     r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r6.2<1>:d     r4.3<0;1,0>:d                   
        mov (8|M0)               r4.0<1>:d     r2.0<1;1,0>:uw                  
// Stream 0: loop over this subgroup's chunks c of the stream (one for width 2048).
L1496:
(W)     shl (1|M0)               r2.0<1>:d     r6.7<0;1,0>:d     7:w               {Compacted,I@7}
(W)     add (1|M0)               r125.2<1>:d   r6.7<0;1,0>:d     16:w              
        add (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r125.2<0;1,0>:ud  r123.0<0;1,0>:ud {I@2}
        shr (8|M0)               r7.0<1>:ud    r3.0<1;1,0>:ud    4:w               {I@2}
        addc (8|M0)              r8.0<1>:ud    r124.3<0;1,0>:ud  r3.0<1;1,0>:ud   {AccWrEn,Compacted}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     268435454:d               {I@2}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r124.2<0;1,0>:ud
        addc (8|M0)              r10.0<1>:ud   r124.1<0;1,0>:ud  r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r18.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r124.0<0;1,0>:ud
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r123.7<0;1,0>:ud {AccWrEn,Compacted}
        shr (8|M0)               r20.0<1>:ud   r3.0<1;1,0>:ud    30:w              
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   r123.5<0;1,0>:ud {AccWrEn,Compacted,I@6}
        add3 (8|M0)              r28.1<2>:ud   r13.0<1;0>:ud     r9.0<1;0>:ud      r123.6<0>:ud     {I@2}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r8.0<1;1,0>:ud    r123.3<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r28.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r10.0<1;1,0>:ud   r6.5<0;1,0>:ud   {AccWrEn,Compacted}
// Per chunk: load.ugm.d32x4 each row's 16 int8 weights of the chunk (four dwords per lane; 128 contiguous
// bytes per row); load.ugm.d32x8 the norm weights and both tokens' residual values, values 16l..+7 and
// 16l + 8..+15 (six loads); load.ugm.d16u32 each row's FP16 scale of the lane's 32-value block. Then per token:
// v * norm, the squares (four dots), and per row the four byte-dots chained and fma'd by the scale.
        send.ugm (8|M0)          r32      r28     null:0  0x0            0x04403580           {A@3,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r18.0<1;1,0>:ud   r6.3<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r30.1<2>:ud   r2.0<1;0>:ud      r9.0<1;0>:ud      r6.6<0>:ud       {I@4}
        add3 (8|M0)              r21.0<1>:ud   acc0.0<1;0>:ud    r20.0<1;0>:ud     r6.2<0>:ud      
        addc (8|M0)              r22.0<1>:ud   r7.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r30.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r18.0<1;1,0>:ud   r123.2<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r40.0<2>:d    r7.0<1;1,0>:d                   
        add3 (8|M0)              r25.0<1>:ud   acc0.0<1;0>:ud    r20.0<1;0>:ud     r123.1<0>:ud    
        addc (8|M0)              r8.0<1>:ud    r24.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r42.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r42.1<2>:d    r25.0<1;1,0>:d                   {I@4}
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r28.1<2>:ud   r26.0<1;1,0>:ud   r25.0<1;1,0>:ud  {Compacted,I@2}
        send.ugm (8|M0)          r54      r42     null:0  0x0            0x04804580           {A@2,$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r28.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r40.1<2>:d    r21.0<1;1,0>:d                  
        send.ugm (8|M0)          r80      r28     null:0  0x0            0x04804580           {A@2,$5} // wr:2+0, rd:8; load.ugm.d32x8.a64
        send.ugm (8|M0)          r36      r30     null:0  0x0            0x04403580           {$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r46      r40     null:0  0x0            0x04804580           {A@1,$7} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r70.1<2>:ud   r23.0<1;1,0>:ud   r21.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r70.0<2>:d    r22.0<1;1,0>:d                  
        add3 (8|M0)              r96.1<2>:ud   r15.0<1;0>:ud     r11.0<1;0>:ud     r123.4<0>:ud    
        send.ugm (8|M0)          r72      r70     null:0  0x0            0x04804580           {A@2,$8} // wr:2+0, rd:8; load.ugm.d32x8.a64
        addc (8|M0)              r10.0<1>:ud   r125.0<0;1,0>:ud  r18.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r96.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M0)              r3.0<1>:ud    acc0.0<1;0>:ud    r124.4<0;0>:ud    r20.0<1>:ud     
        send.ugm (8|M0)          r2       r96     null:0  0x0            0x04100B80           {A@2,$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r44.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r44.1<2>:d    r3.0<1;1,0>:d                    {I@2}
        addc (8|M0)              r27.0<1>:ud   r10.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r62      r44     null:0  0x0            0x04804580           {A@2,$10} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r40.1<2>:ud   r19.0<1;0>:ud     r11.0<1;0>:ud     r6.4<0>:ud       {$7.src}
        sync.nop                             null                             {Compacted,$6.src}
        add (8|M0)               r30.1<2>:ud   r12.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r40.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r30.0<2>:d    r27.0<1;1,0>:d                  
        send.ugm (8|M0)          r7       r40     null:0  0x0            0x04100B80           {A@2,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r88      r30     null:0  0x0            0x04804580           {A@1,$12} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r98.0<1>:f    r34.0<4;1,0>:b                   {$3.dst}
        mul (8|M0)               acc0.0<1>:f   r57.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r61.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r83.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               acc3.0<1>:f   r87.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r55.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r86.0<1;0>:f      r86.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r81.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r85.0<1;0>:f      r85.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r80.0<1;0>:f      r80.0<1>:f      
        mov (8|M0)               r25.0<4>:ub   r32.3<4;1,0>:ub                 
        mov (8|M0)               r26.0<4>:ub   r33.3<4;1,0>:ub                 
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r84.0<1;0>:f      r84.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r57.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               acc3.0<1>:f   r61.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r28.0<4>:ub   r37.3<4;1,0>:ub                  {$6.dst}
        mov (8|M0)               r27.0<4>:ub   r36.3<4;1,0>:ub                 
        mov (8|M0)               r40.0<4>:ub   r33.2<4;1,0>:ub                  {$11.src}
        mov (8|M0)               r30.0<4>:ub   r32.2<4;1,0>:ub                  {$12.src}
        mov (8|M0)               r42.0<1>:f    r25.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r31.0<1>:f    r26.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r18.0<4>:ub   r34.3<4;1,0>:ub                 
        add (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mov (8|M0)               r43.0<4>:ub   r37.2<4;1,0>:ub                 
        mul (8|M0)               r3.0<1>:f     r56.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r60.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r15.0<1>:f    r55.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r21.0<1>:f    r54.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r22.0<1>:f    r58.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r12.0<1>:f    r83.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted,$8.dst}
        mov (8|M0)               r19.0<1>:f    r27.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r25.0<4>:ub   r32.1<4;1,0>:ub                  {F@7}
        mul (8|M0)               r45.0<1>:f    acc1.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted,$10.src}
        mov (8|M0)               r26.0<1>:f    r40.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r20.0<4>:ub   r36.2<4;1,0>:ub                 
        mov (8|M0)               r57.0<1>:f    r18.0<4;1,0>:b                   {I@4}
        add (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r56.0<4>:ub   r33.1<4;1,0>:ub                  {F@7}
        mul (8|M0)               r55.0<1>:f    acc3.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r54.0<1>:f    r30.0<4;1,0>:b                  
        mov (8|M0)               r58.0<4>:ub   r35.3<4;1,0>:ub                  {F@7}
        mov (8|M0)               r27.0<4>:ub   r34.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r16.0<1>:f    r28.0<4;1,0>:b                  
        mov (8|M0)               r44.0<4>:ub   r38.3<4;1,0>:ub                 
        mul (8|M0)               r14.0<1>:f    r59.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r82.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r17.0<1>:f    r87.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    r81.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r29.0<1>:f    r80.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r60.0<4>:ub   r36.1<4;1,0>:ub                 
        mov (8|M0)               r83.0<4>:ub   r34.1<4;1,0>:ub                 
        mov (8|M0)               r18.0<1>:f    r25.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r30.0<1>:f    r43.0<4;1,0>:b                  
        mul (8|M0)               r28.0<1>:f    acc1.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r61.0<1>:f    acc3.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r59.0<1>:f    r20.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r82.0<1>:f    r56.0<4;1,0>:b                   {I@6}
        mad (8|M0)               r81.0<1>:f    r55.0<1;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r45.0<1;0>:f      r3.0<1;0>:f       r54.0<1>:f       {Compacted}
        mov (8|M0)               r43.0<4>:ub   r35.2<4;1,0>:ub                  {F@7}
        mul (8|M0)               r9.0<1>:f     r12.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r8.0<1>:f     r58.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r20.0<1>:f    r27.0<4;1,0>:b                   {I@5}
        mul (8|M0)               acc3.0<1>:f   r86.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r13.0<1>:f    r85.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r41.0<1>:f    r84.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r40.0<4>:ub   r38.2<4;1,0>:ub                 
        mov (8|M0)               r71.0<1>:f    r44.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc1.0<1>:f   r81.0<1;0>:f      r14.0<1;0>:f      r82.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r58.0<1>:f    r33.0<4;1,0>:b                  
        mov (8|M0)               r27.0<1>:f    r32.0<4;1,0>:b                  
        mad (8|M0)               r86.0<1>:f    r80.0<1;0>:f      r15.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$9.src}
        mad (8|M0)               r96.0<1>:f    r9.0<1;0>:f       acc2.0<1;0>:f     r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r85.0<1>:f    r61.0<1;0>:f      acc0.0<1;0>:f     r30.0<1>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r28.0<1;0>:f      r3.0<1;0>:f       r59.0<1>:f       {Compacted}
        mov (8|M0)               r44.0<1>:f    r60.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r10.0<1>:f    r43.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r3.0<1>:f     r83.0<4;1,0>:b                  
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r60.0<4>:ub   r35.1<4;1,0>:ub                  {F@4}
        mov (8|M0)               r70.0<4>:ub   r37.1<4;1,0>:ub                 
        mov (8|M0)               r56.0<4>:ub   r38.1<4;1,0>:ub                 
        mov (8|M0)               r55.0<1>:f    r40.0<4;1,0>:b                   {I@4}
        mul (8|M0)               r25.0<1>:f    r12.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r97.0<1>:f    r86.0<1;0>:f      r21.0<1;0>:f      r27.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               r83.0<1>:f    r96.0<1;0>:f      r23.0<1;0>:f      r3.0<1>:f        {Compacted,F@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r10.0<1>:f      
        mov (8|M0)               r99.0<1>:f    r60.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r45.0<1>:f    r70.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r40.0<1>:f    r36.0<4;1,0>:b                  
        mov (8|M0)               r81.0<1>:f    r56.0<4;1,0>:b                   {I@1}
        mad (8|M0)               r12.0<1>:f    r84.0<1;0>:f      r15.0<1;0>:f      r44.0<1>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r25.0<1;0>:f      acc2.0<1;0>:f     r55.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r86.0<1>:f    r35.0<4;1,0>:b                  
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r99.0<1>:f       {F@7}
        add (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r83.0<1;0>:f      r29.0<1;0>:f      r98.0<1>:f       {Compacted}
        mov (8|M0)               r32.0<4>:ub   r39.3<4;1,0>:ub                 
        mov (8|M0)               r70.0<1>:f    r37.0<4;1,0>:b                  
        mad (8|M0)               r61.0<1>:f    r85.0<1;0>:f      r14.0<1;0>:f      r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r12.0<1;0>:f      r21.0<1;0>:f      r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r41.0<1;0>:f      r86.0<1>:f       {F@7}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   r80.0<1;0>:f      r23.0<1;0>:f      r81.0<1>:f       {Compacted}
        mov (8|M0)               r85.0<1>:f    r38.0<4;1,0>:b                  
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r12.0<1>:uw   r2.0<2;1,0>:uw                   {F@5}
        mad (8|M0)               r84.0<1>:f    r61.0<1;0>:f      r22.0<1;0>:f      r70.0<1>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r96.0<1>:f    acc2.0<1;0>:f     r29.0<1;0>:f      r85.0<1>:f       {F@3}
        mov (8|M0)               r22.0<1>:f    r12.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r28.0<4>:ub   r39.2<4;1,0>:ub                 
        mov (8|M0)               r29.0<1>:f    r32.0<4;1,0>:b                  
        mul (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$10.dst}
        mov (8|M0)               r80.0<4>:ub   r39.1<4;1,0>:ub                 
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc0.0<1;0>:f     r22.0<1>:f       {Compacted,F@3}
        mov (8|M0)               r61.0<1>:f    r28.0<4;1,0>:b                   {I@2}
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               r43.0<1>:f    acc2.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r61.0<1>:f       {F@3}
        mov (8|M0)               r25.0<1>:f    r80.0<4;1,0>:b                   {I@1}
        mul (8|M0)               acc3.0<1>:f   r65.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r83.0<1>:f    r62.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r69.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        add (8|M0)               r87.0<1>:f    r15.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r102.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r25.0<1>:f       {F@5}
        mov (8|M0)               r46.0<1>:f    r39.0<4;1,0>:b                  
        mul (8|M0)               r33.0<1>:f    r67.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r11.0<1>:f    r91.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r2.0<1>:f     r69.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r14.0<1>:f    r68.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r32.0<1>:f    r66.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r49.0<1>:f    acc3.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r64.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        add (8|M0)               r21.0<1>:f    r87.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r13.0<1>:f    acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r51.0<1>:f    acc3.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r50.0<1>:f    acc2.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        mov (8|M0)               r48.0<1>:uw   r7.0<2;1,0>:uw                   {F@5}
        mad (8|M0)               r96.0<1>:f    r43.0<1;0>:f      r63.0<1;0>:f      r63.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r102.0<1;0>:f     r41.0<1;0>:f      r46.0<1>:f       {Compacted}
        mul (8|M0)               acc3.0<1>:f   r90.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    r91.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r95.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r39.0<1>:f    r11.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r56.0<1>:f    r2.0<1;0>:f       r68.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r49.0<1;0>:f      acc1.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r50.0<1;0>:f      r14.0<1;0>:f      r26.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r7.0<1>:f     r51.0<1;0>:f      acc1.0<1;0>:f     r59.0<1>:f       {Compacted,I@1}
        mov (8|M0)               r24.0<1>:f    r48.0<1;1,0>:hf                 
        mul (8|M0)               r41.0<1>:f    r11.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted}
        add (8|M0)               r43.0<1>:f    r21.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r21.0<1>:f    r13.0<1;0>:f      r14.0<1;0>:f      r30.0<1>:f       {Compacted}
        mul (8|M0)               r84.0<1>:f    r89.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r42.0<1>:f    r95.0<1;1,0>:f    r95.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r94.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r19.0<1>:f    acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r16.0<1>:f    r39.0<1;0>:f      acc3.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r56.0<1;0>:f      r67.0<1;0>:f      r67.0<1>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r37.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r38.0<1;0>:f      r33.0<1;0>:f      r82.0<1>:f       {Compacted}
        mul (8|M0)               r15.0<1>:f    acc2.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r23.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r41.0<1;0>:f      acc3.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r43.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r21.0<1;0>:f      r33.0<1;0>:f      r45.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r36.0<1;0>:f      r90.0<1;0>:f      r90.0<1>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   r93.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r28.0<1>:f    r96.0<1;0>:f      r62.0<1;0>:f      r62.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r88.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r11.0<1>:f    r42.0<1;0>:f      r94.0<1;0>:f      r94.0<1>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r97.0<1;0>:f      r66.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r16.0<1;0>:f      r84.0<1;0>:f      r3.0<1>:f        {Compacted}
        mad (8|M0)               r14.0<1>:f    r31.0<1;0>:f      r83.0<1;0>:f      r27.0<1>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r9.0<1;0>:f       r32.0<1;0>:f      r58.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r15.0<1;0>:f      acc1.0<1;0>:f     r61.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r23.0<1;0>:f      r83.0<1;0>:f      r40.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r48.0<1;0>:f      r84.0<1;0>:f      r81.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r19.0<1;0>:f      acc1.0<1;0>:f     r10.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r26.0<1;0>:f      r32.0<1;0>:f      r70.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r43.0<1;0>:f      r89.0<1;0>:f      r89.0<1>:f       {Compacted}
        mul (8|M0)               acc3.0<1>:f   r92.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r29.0<1>:f    r11.0<1;0>:f      r93.0<1;0>:f      r93.0<1>:f       {Compacted}
        add (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r33.0<1>:f    r18.0<1;0>:f      acc0.0<1;0>:f     r98.0<1>:f       {Compacted}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     r12.0<1;0>:f      acc2.0<1;0>:f     r25.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r7.0<1;0>:f       acc0.0<1;0>:f     r85.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r27.0<1>:f    r36.0<1;0>:f      acc2.0<1;0>:f     r99.0<1>:f       {Compacted,F@7}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r13.0<1;0>:f      r88.0<1;0>:f      r88.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r29.0<1;0>:f      r92.0<1;0>:f      r92.0<1>:f       {Compacted,F@7}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r46.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r27.0<1;0>:f      acc3.0<1;0>:f     r86.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@6}
        add (8|M0)               acc2.0<1>:f   r28.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc3.0<1>:f   r14.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@5}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc3.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     acc0.0<1;0>:f     r24.0<1>:f       {Compacted}
        add (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   acc1.0<1;1,0>:f 
// Next chunk of the stream (c + 16).
(~f1.0) goto (8|M0)                          L4784                  L4784                
L4752:
(W)     mov (1|M0)               r6.7<1>:d     r125.2<0;1,0>:d                 
(W)     jmpi                                 L1496                                
L4784:
        join (8|M0)                          L15520                                
L4800:
        mov (8|M0)               r112.0<1>:ud  0x0:ud                             
        mov (8|M0)               r111.0<1>:ud  0x0:ud                             
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r6.7<1>:d     r124.5<0;1,0>:d                 
// Stream 1, as stream 0.
L4880:
(W)     shl (1|M0)               r2.0<1>:d     r6.7<0;1,0>:d     7:w               {Compacted,I@1}
(W)     add (1|M0)               r125.2<1>:d   r6.7<0;1,0>:d     16:w              
        add3 (8|M0)              r3.0<1>:d     r2.0<0;0>:d       r5.4<0;0>:d       r4.0<1>:d        {I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r125.2<0;1,0>:ud  r123.0<0;1,0>:ud {I@2}
        and (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r3.0<1;1,0>:ud    4:w              
        addc (8|M0)              r9.0<1>:ud    r124.3<0;1,0>:ud  r7.0<1;1,0>:ud   {AccWrEn,Compacted,A@2}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     268435454:d               {I@2}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r124.2<0;1,0>:ud
        addc (8|M0)              r11.0<1>:ud   r124.1<0;1,0>:ud  r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r124.0<0;1,0>:ud
        addc (8|M0)              r13.0<1>:ud   r9.0<1;1,0>:ud    r123.7<0;1,0>:ud {AccWrEn,Compacted}
        shr (8|M0)               r20.0<1>:ud   r3.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r11.0<1;1,0>:ud   r123.5<0;1,0>:ud {AccWrEn,Compacted,I@6}
        add3 (8|M0)              r28.1<2>:ud   r14.0<1;0>:ud     r10.0<1;0>:ud     r123.6<0>:ud     {I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r9.0<1;1,0>:ud    r123.3<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r28.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r11.0<1;1,0>:ud   r6.5<0;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r32      r28     null:0  0x0            0x04403580           {A@3,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    r6.3<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r30.1<2>:ud   r17.0<1;0>:ud     r10.0<1;0>:ud     r6.6<0>:ud       {I@4}
        add3 (8|M0)              r21.0<1>:ud   acc0.0<1;0>:ud    r20.0<1;0>:ud     r6.2<0>:ud      
        addc (8|M0)              r22.0<1>:ud   r8.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r30.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r7.0<1;1,0>:ud    r123.2<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r40.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M0)              r25.0<1>:ud   acc0.0<1;0>:ud    r20.0<1;0>:ud     r123.1<0>:ud    
        addc (8|M0)              r9.0<1>:ud    r24.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r42.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r42.1<2>:d    r25.0<1;1,0>:d                   {I@4}
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r28.1<2>:ud   r26.0<1;1,0>:ud   r25.0<1;1,0>:ud  {Compacted,I@2}
        send.ugm (8|M0)          r54      r42     null:0  0x0            0x04804580           {A@2,$14} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r28.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r40.1<2>:d    r21.0<1;1,0>:d                  
        send.ugm (8|M0)          r80      r28     null:0  0x0            0x04804580           {A@2,$15} // wr:2+0, rd:8; load.ugm.d32x8.a64
        send.ugm (8|M0)          r36      r30     null:0  0x0            0x04403580           {$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r46      r40     null:0  0x0            0x04804580           {A@1,$1} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r70.1<2>:ud   r23.0<1;1,0>:ud   r21.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r70.0<2>:d    r22.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r125.0<0;1,0>:ud  r7.0<1;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r72      r70     null:0  0x0            0x04804580           {A@2,$2} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add3 (8|M0)              r3.0<1>:ud    acc0.0<1;0>:ud    r124.4<0;0>:ud    r20.0<1>:ud     
        mov (8|M0)               r44.0<2>:d    r11.0<1;1,0>:d                   {I@2}
        addc (8|M0)              r27.0<1>:ud   r11.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        add3 (8|M0)              r10.1<2>:ud   r16.0<1;0>:ud     r12.0<1;0>:ud     r123.4<0>:ud    
        mov (8|M0)               r10.0<2>:d    r15.0<1;1,0>:d                  
        add3 (8|M0)              r40.1<2>:ud   r19.0<1;0>:ud     r12.0<1;0>:ud     r6.4<0>:ud       {$1.src}
        send.ugm (8|M0)          r2       r10     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r44.1<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r40.0<2>:d    r18.0<1;1,0>:d                  
        send.ugm (8|M0)          r62      r44     null:0  0x0            0x04804580           {A@3,$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        send.ugm (8|M0)          r8       r40     null:0  0x0            0x04100B80           {A@1,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r30.1<2>:ud   r7.0<1;1,0>:ud    r3.0<1;1,0>:ud   {Compacted,$0.src}
        mov (8|M0)               r30.0<2>:d    r27.0<1;1,0>:d                  
        send.ugm (8|M0)          r88      r30     null:0  0x0            0x04804580           {A@1,$6} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mul (8|M0)               acc0.0<1>:f   r57.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc1.0<1>:f   r61.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r83.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc3.0<1>:f   r87.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r55.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r86.0<1;0>:f      r86.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r81.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r85.0<1;0>:f      r85.0<1>:f      
        mov (8|M0)               r25.0<4>:ub   r32.3<4;1,0>:ub                  {$13.dst}
        mov (8|M0)               r26.0<4>:ub   r33.3<4;1,0>:ub                 
        add (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r80.0<1;0>:f      r80.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r57.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r9.0<1>:f     r61.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r27.0<4>:ub   r36.3<4;1,0>:ub                  {$0.dst}
        mov (8|M0)               r40.0<4>:ub   r33.2<4;1,0>:ub                  {$5.src}
        mad (8|M0)               r20.0<1>:f    acc3.0<1;0>:f     r84.0<1;0>:f      r84.0<1>:f      
        mov (8|M0)               r42.0<1>:f    r25.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r30.0<4>:ub   r32.2<4;1,0>:ub                  {$6.src}
        mov (8|M0)               r31.0<1>:f    r26.0<4;1,0>:b                   {I@4}
        add (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@7}
        mov (8|M0)               r11.0<4>:ub   r34.3<4;1,0>:ub                  {$3.src}
        mul (8|M0)               acc3.0<1>:f   r56.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r15.0<1>:f    r55.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r21.0<1>:f    r54.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r14.0<1>:f    r83.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted,$2.dst}
        mov (8|M0)               r28.0<4>:ub   r37.3<4;1,0>:ub                 
        mov (8|M0)               r57.0<4>:ub   r34.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r19.0<1>:f    r27.0<4;1,0>:b                   {I@6}
        sync.nop                             null                             {Compacted,$4.src}
        mul (8|M0)               r44.0<1>:f    acc2.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r45.0<1>:f    r30.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r26.0<4>:ub   r33.1<4;1,0>:ub                  {F@7}
        mul (8|M0)               r25.0<1>:f    r9.0<1;1,0>:f     r31.0<1;1,0>:f   {Compacted}
        add (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r56.0<1>:f    r11.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r55.0<1>:f    r40.0<4;1,0>:b                  
        mov (8|M0)               r54.0<4>:ub   r32.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r27.0<4>:ub   r35.3<4;1,0>:ub                  {F@7}
        mov (8|M0)               r20.0<4>:ub   r36.2<4;1,0>:ub                  {F@3}
        mov (8|M0)               r43.0<4>:ub   r37.2<4;1,0>:ub                 
        mul (8|M0)               acc0.0<1>:f   r59.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r22.0<1>:f    r58.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r18.0<1>:f    r82.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r87.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    r81.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r29.0<1>:f    r80.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r70.0<1>:f    r44.0<1;0>:f      acc3.0<1;0>:f     r45.0<1>:f       {Compacted}
        add (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r11.0<1>:f    r26.0<4;1,0>:b                   {I@5}
        mad (8|M0)               r71.0<1>:f    r25.0<1;0>:f      acc1.0<1;0>:f     r55.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r40.0<1>:f    r54.0<4;1,0>:b                   {I@4}
        mul (8|M0)               r58.0<1>:f    acc2.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r82.0<4>:ub   r35.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r81.0<1>:f    r57.0<4;1,0>:b                  
        mul (8|M0)               r80.0<1>:f    r14.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r16.0<1>:f    r28.0<4;1,0>:b                  
        mov (8|M0)               r13.0<4>:ub   r34.1<4;1,0>:ub                 
        mov (8|M0)               r28.0<1>:f    r20.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r20.0<1>:f    r27.0<4;1,0>:b                  
        mul (8|M0)               r24.0<1>:f    r86.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r17.0<1>:f    r85.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r41.0<1>:f    r84.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r61.0<4>:ub   r37.1<4;1,0>:ub                 
        mov (8|M0)               r59.0<4>:ub   r36.1<4;1,0>:ub                 
        mov (8|M0)               r30.0<1>:f    r43.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r25.0<1>:f    r32.0<4;1,0>:b                  
        mad (8|M0)               acc2.0<1>:f   r71.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r70.0<1;0>:f      r15.0<1;0>:f      r40.0<1>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r80.0<1;0>:f      r18.0<1;0>:f      r81.0<1>:f       {Compacted,F@7}
        mul (8|M0)               r60.0<1>:f    r9.0<1;1,0>:f     r16.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r27.0<1>:f    r10.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r86.0<1>:f    r82.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r85.0<1>:f    r13.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r84.0<1>:f    r33.0<4;1,0>:b                  
        mad (8|M0)               r9.0<1>:f     r58.0<1;0>:f      acc3.0<1;0>:f     r28.0<1>:f       {Compacted}
        mov (8|M0)               r3.0<4>:ub    r35.1<4;1,0>:ub                 
        mov (8|M0)               r44.0<1>:f    r61.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r43.0<1>:f    r59.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r71.0<1>:f    r34.0<4;1,0>:b                  
        mad (8|M0)               r83.0<1>:f    r60.0<1;0>:f      acc1.0<1;0>:f     r30.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r80.0<1>:f    r27.0<1;0>:f      r24.0<1;0>:f      r86.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r57.0<1;0>:f      r23.0<1;0>:f      r85.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f       {F@7}
        mov (8|M0)               r13.0<1>:f    r3.0<4;1,0>:b                    {I@1}
        mad (8|M0)               acc2.0<1>:f   r54.0<1;0>:f      r21.0<1;0>:f      r25.0<1>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r9.0<1;0>:f       r15.0<1;0>:f      r43.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r7.0<1>:f     r36.0<4;1,0>:b                  
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r71.0<1>:f       {F@7}
        mov (8|M0)               r3.0<4>:ub    r38.3<4;1,0>:ub                  {F@5}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   r80.0<1;0>:f      r17.0<1;0>:f      r13.0<1>:f       {Compacted}
        mov (8|M0)               r15.0<1>:f    r35.0<4;1,0>:b                  
        mad (8|M0)               acc0.0<1>:f   r83.0<1;0>:f      acc0.0<1;0>:f     r44.0<1>:f       {Compacted}
        mov (8|M0)               r27.0<4>:ub   r38.2<4;1,0>:ub                 
        mov (8|M0)               r26.0<1>:uw   r2.0<2;1,0>:uw                   {$3.dst}
        mad (8|M0)               r87.0<1>:f    r58.0<1;0>:f      r21.0<1;0>:f      r7.0<1>:f        {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r15.0<1>:f       {F@4}
        mov (8|M0)               r21.0<1>:f    r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r58.0<4>:ub   r39.3<4;1,0>:ub                  {F@4}
        mov (8|M0)               r33.0<4>:ub   r38.1<4;1,0>:ub                 
        mov (8|M0)               r32.0<1>:f    r27.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r2.0<4>:ub    r39.2<4;1,0>:ub                 
        mov (8|M0)               r57.0<1>:f    r26.0<1;1,0>:hf                  {I@4}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r9.0<1>:f     r58.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r34.0<1>:f    r33.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r3.0<1>:f     r2.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r12.0<1>:f    r37.0<4;1,0>:b                  
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc1.0<1;0>:f     r57.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r32.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@6}
        mov (8|M0)               r54.0<4>:ub   r39.1<4;1,0>:ub                 
        mov (8|M0)               r27.0<1>:f    r38.0<4;1,0>:b                  
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r12.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r23.0<1;0>:f      r34.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r3.0<1>:f       
        mov (8|M0)               r58.0<1>:f    r54.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r33.0<1>:f    r39.0<4;1,0>:b                  
        add (8|M0)               r80.0<1>:f    r87.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r29.0<1;0>:f      r27.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r58.0<1>:f       {F@4}
        mov (8|M0)               r60.0<1>:uw   r8.0<2;1,0>:uw                   {$5.dst}
        mul (8|M0)               acc3.0<1>:f   r65.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r69.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:f    r80.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@5}
        mad (8|M0)               r2.0<1>:f     acc2.0<1;0>:f     r41.0<1;0>:f      r33.0<1>:f      
        mul (8|M0)               r26.0<1>:f    r64.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r35.0<1>:f    r69.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r68.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r29.0<1>:f    r65.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r91.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted,$6.dst}
        mov (8|M0)               r22.0<1>:f    r60.0<1;1,0>:hf                  {I@1}
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r18.0<1>:f    acc3.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted}
        add (8|M0)               r2.0<1>:f     r10.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               r10.0<1>:f    acc3.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r37.0<1>:f    r67.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r38.0<1>:f    r90.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r59.0<1>:f    r91.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r95.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r54.0<1>:f    r35.0<1;0>:f      r68.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r29.0<1;0>:f      r64.0<1;0>:f      r64.0<1>:f       {Compacted}
        mul (8|M0)               r31.0<1>:f    acc1.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r42.0<1>:f    r8.0<1;0>:f       acc2.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r36.0<1;0>:f      acc2.0<1;0>:f     r30.0<1>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r18.0<1;0>:f      r26.0<1;0>:f      r45.0<1>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r2.0<1;0>:f       r22.0<1>:f       {Compacted}
        mul (8|M0)               r23.0<1>:f    acc1.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r19.0<1>:f    r10.0<1;0>:f      r26.0<1;0>:f      r28.0<1>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   r63.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r66.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r70.0<1>:f    r89.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r24.0<1>:f    r62.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r94.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r80.0<1>:f    r54.0<1;0>:f      r67.0<1;0>:f      r67.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r41.0<1;0>:f      r63.0<1;0>:f      r63.0<1>:f       {Compacted}
        mul (8|M0)               r8.0<1>:f     r95.0<1;1,0>:f    r95.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r14.0<1>:f    r31.0<1;0>:f      r38.0<1;0>:f      r81.0<1>:f       {Compacted}
        mul (8|M0)               r30.0<1>:f    acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r18.0<1>:f    r59.0<1;0>:f      r90.0<1;0>:f      r90.0<1>:f       {Compacted}
        mul (8|M0)               r17.0<1>:f    acc3.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r10.0<1>:f    r42.0<1;0>:f      r37.0<1;0>:f      r11.0<1>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r16.0<1;0>:f      r37.0<1;0>:f      r44.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r23.0<1;0>:f      r38.0<1;0>:f      r32.0<1>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r60.0<1;0>:f      acc2.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r19.0<1;0>:f      acc2.0<1;0>:f     r43.0<1>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   r88.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r93.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r47.0<1>:f    r80.0<1;0>:f      r66.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r35.0<1;0>:f      r62.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r8.0<1;0>:f       r94.0<1;0>:f      r94.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r84.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r17.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r26.0<1;0>:f      acc1.0<1;0>:f     r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r32.0<1>:f    r30.0<1;0>:f      acc0.0<1;0>:f     r3.0<1>:f        {Compacted}
        mad (8|M0)               r40.0<1>:f    r18.0<1;0>:f      r89.0<1;0>:f      r89.0<1>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r28.0<1;0>:f      r70.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r45.0<1;0>:f      r24.0<1;0>:f      r25.0<1>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r14.0<1;0>:f      r70.0<1;0>:f      r85.0<1>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r21.0<1;0>:f      r24.0<1;0>:f      r7.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   r92.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted}
        add (8|M0)               r46.0<1>:f    r46.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r8.0<1>:f     r11.0<1;0>:f      r93.0<1;0>:f      r93.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r32.0<1;0>:f      acc3.0<1;0>:f     r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r18.0<1>:f    r40.0<1;0>:f      r88.0<1;0>:f      r88.0<1>:f       {Compacted,F@7}
        add (8|M0)               r31.0<1>:f    acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r14.0<1>:f    r16.0<1;0>:f      acc3.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r2.0<1;0>:f       acc2.0<1;0>:f     r71.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r7.0<1>:f     r23.0<1;0>:f      acc2.0<1;0>:f     r27.0<1>:f       {Compacted}
        add (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r8.0<1;0>:f       r92.0<1;0>:f      r92.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r33.0<1>:f       {Compacted,F@7}
        add (8|M0)               acc2.0<1>:f   r46.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r14.0<1;0>:f      acc1.0<1;0>:f     r15.0<1>:f       {Compacted,F@7}
        add (8|M0)               acc3.0<1>:f   r31.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@6}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     acc1.0<1;0>:f     r57.0<1>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
(~f0.1) goto (8|M0)                          L8176                  L8176                
L8144:
(W)     mov (1|M0)               r6.7<1>:d     r125.2<0;1,0>:d                 
(W)     jmpi                                 L4880                                
L8176:
        join (8|M0)                          L15520                                
L8192:
(W)     shl (1|M0)               r124.6<1>:d   r5.4<0;1,0>:d     1:w              
        mov (8|M0)               r119.0<1>:ud  0x0:ud                             
        mov (8|M0)               r118.0<1>:ud  0x0:ud                             
        mov (8|M0)               r115.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r6.7<1>:d     r124.5<0;1,0>:d                 
// Stream 2, as stream 0.
L8288:
(W)     shl (1|M0)               r2.0<1>:d     r6.7<0;1,0>:d     7:w               {Compacted,I@1}
(W)     add (1|M0)               r125.2<1>:d   r6.7<0;1,0>:d     16:w              
        add3 (8|M0)              r3.0<1>:d     r2.0<0;0>:d       r124.6<0;0>:d     r4.0<1>:d        {A@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r125.2<0;1,0>:ud  r123.0<0;1,0>:ud {I@2}
        and (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -4:w               {Compacted,I@2}
        shr (8|M0)               r10.0<1>:ud   r3.0<1;1,0>:ud    4:w              
        addc (8|M0)              r8.0<1>:ud    r124.3<0;1,0>:ud  r7.0<1;1,0>:ud   {AccWrEn,Compacted,A@2}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    268435454:d               {I@2}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r124.2<0;1,0>:ud
        addc (8|M0)              r11.0<1>:ud   r124.1<0;1,0>:ud  r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r124.0<0;1,0>:ud
        addc (8|M0)              r13.0<1>:ud   r8.0<1;1,0>:ud    r123.7<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r11.0<1;1,0>:ud   r123.5<0;1,0>:ud {AccWrEn,Compacted,I@4}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r123.6<0>:ud     {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r123.3<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r22.1<2>:ud   r7.0<1;0>:ud      r12.0<1;0>:ud     r123.4<0>:ud     {I@2}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r14.0<1>:ud   r11.0<1;1,0>:ud   r6.5<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r2.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    r6.3<0;1,0>:ud   {AccWrEn,Compacted,I@6}
        send.ugm (8|M0)          r15      r22     null:0  0x0            0x04100B80           {A@4,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add3 (8|M0)              r26.1<2>:ud   r24.0<1;0>:ud     r9.0<1;0>:ud      r6.6<0>:ud      
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r2.0<1;0>:ud      r6.2<0>:ud       {I@3}
        addc (8|M0)              r9.0<1>:ud    r8.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r26.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    r123.2<0;1,0>:ud {AccWrEn,Compacted}
        send.ugm (8|M0)          r18      r16     null:0  0x0            0x04403580           {$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r16.1<2>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r6.4<0>:ud       {$8.src}
        add3 (8|M0)              r3.0<1>:ud    acc0.0<1;0>:ud    r2.0<1;0>:ud      r123.1<0>:ud    
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                  
        addc (8|M0)              r14.0<1>:ud   r11.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@4}
        send.ugm (8|M0)          r25      r16     null:0  0x0            0x04100B80           {A@2,$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r32.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r12.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r32.1<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r12.1<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r34      r32     null:0  0x0            0x04804580           {A@2,$10} // wr:2+0, rd:8; load.ugm.d32x8.a64
        send.ugm (8|M0)          r50      r12     null:0  0x0            0x04804580           {A@1,$11} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r32.1<2>:ud   r16.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,$10.src}
        mov (8|M0)               r32.0<2>:d    r14.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r26     null:0  0x0            0x04403580           {$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r58      r32     null:0  0x0            0x04804580           {A@1,$13} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r26.1<2>:ud   r10.0<1;1,0>:ud   r22.0<1;1,0>:ud  {Compacted,$12.src}
        mov (8|M0)               r26.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r8.0<1>:ud    r125.0<0;1,0>:ud  r7.0<1;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r42      r26     null:0  0x0            0x04804580           {A@2,$14} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r124.4<0;0>:ud    r2.0<1>:ud      
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r22.1<2>:d    r9.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r66      r22     null:0  0x0            0x04804580           {A@2,$15} // wr:2+0, rd:8; load.ugm.d32x8.a64
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r12.1<2>:ud   r17.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        send.ugm (8|M0)          r74      r12     null:0  0x0            0x04804580           {A@1,$0} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r57.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r52.0<1>:f      
        mul (8|M0)               r3.0<1>:f     r50.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   r61.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r51.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               r82.0<1>:f    acc0.0<1;0>:f     r50.0<1;0>:f      r50.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r59.0<1>:f      
        sync.nop                             null                             {Compacted,$8.dst}
        mov (8|M0)               r50.0<4>:ub   r18.3<4;1,0>:ub                  {F@2}
        mul (8|M0)               r11.0<1>:f    r51.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r53.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        mul (8|M0)               r22.0<1>:f    r58.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               r85.0<1>:f    acc1.0<1;0>:f     r55.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               r90.0<1>:f    acc3.0<1;0>:f     r58.0<1;0>:f      r58.0<1>:f      
        mov (8|M0)               r51.0<1>:f    r50.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r53.0<4>:ub   r18.2<4;1,0>:ub                  {F@6}
        mov (8|M0)               r58.0<4>:ub   r19.3<4;1,0>:ub                  {F@2}
        mul (8|M0)               r7.0<1>:f     r52.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r14.0<1>:f    r54.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r57.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    r59.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r60.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r85.0<1;0>:f      r54.0<1;0>:f      r54.0<1>:f       {Compacted}
        mul (8|M0)               r52.0<1>:f    r2.0<1;1,0>:f     r51.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r59.0<1>:f    r58.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r60.0<4>:ub   r19.2<4;1,0>:ub                  {F@5}
        mov (8|M0)               r54.0<1>:f    r53.0<4;1,0>:b                  
        mul (8|M0)               r16.0<1>:f    r55.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r56.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r61.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc2.0<1>:f   r82.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     r59.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    r52.0<1;0>:f      r7.0<1;0>:f       r54.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r56.0<4>:ub   r18.1<4;1,0>:ub                  {F@6}
        mov (8|M0)               r61.0<1>:f    r60.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r52.0<4>:ub   r19.1<4;1,0>:ub                  {F@2}
        mul (8|M0)               r12.0<1>:f    r62.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,$0.src}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r62.0<1>:f      
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r90.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r27.0<1>:f    r56.0<4;1,0>:b                   {I@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r61.0<1>:f       {F@5}
        mov (8|M0)               r62.0<1>:f    r52.0<4;1,0>:b                   {I@1}
        mul (8|M0)               r17.0<1>:f    r64.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r33.0<1>:f    r18.0<4;1,0>:b                  
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   r55.0<1;0>:f      r11.0<1;0>:f      r27.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r62.0<1>:f       {F@5}
        mov (8|M0)               r64.0<4>:ub   r20.3<4;1,0>:ub                  {F@5}
        mov (8|M0)               r55.0<1>:f    r19.0<4;1,0>:b                  
        mul (8|M0)               r13.0<1>:f    r63.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r3.0<1;0>:f       r33.0<1>:f       {F@7}
        mov (8|M0)               r58.0<1>:f    r64.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r55.0<1>:f       {F@5}
        mov (8|M0)               r82.0<4>:ub   r20.2<4;1,0>:ub                 
        mul (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r83.0<4>:ub   r20.1<4;1,0>:ub                 
        add (8|M0)               r32.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r60.0<1>:f    r82.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r63.0<4>:ub   r21.3<4;1,0>:ub                 
        mov (8|M0)               r86.0<4>:ub   r21.2<4;1,0>:ub                 
        mov (8|M0)               r52.0<1>:f    r83.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r60.0<1>:f       {F@2}
        mov (8|M0)               r64.0<1>:f    r63.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r87.0<4>:ub   r21.1<4;1,0>:ub                 
        mov (8|M0)               r84.0<1>:f    r20.0<4;1,0>:b                  
        mov (8|M0)               r82.0<1>:f    r86.0<4;1,0>:b                   {I@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r23.0<1;0>:f      r52.0<1>:f       {F@5}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r83.0<1>:f    r87.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f       {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r82.0<1>:f       {F@5}
        mov (8|M0)               r88.0<1>:f    r21.0<4;1,0>:b                  
        mov (8|M0)               r63.0<4>:ub   r28.3<4;1,0>:ub                  {$12.dst}
        add (8|M0)               r57.0<1>:f    r32.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r83.0<1>:f       {F@5}
        sync.nop                             null                             {Compacted,$7.dst}
        mov (8|M0)               r32.0<1>:uw   r15.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r89.0<4>:ub   r28.2<4;1,0>:ub                 
        mov (8|M0)               r86.0<1>:f    r63.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r88.0<1>:f      
        mov (8|M0)               r56.0<1>:f    r32.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r32.0<4>:ub   r29.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r18.0<4>:ub   r28.1<4;1,0>:ub                 
        mov (8|M0)               r87.0<1>:f    r89.0<4;1,0>:b                   {I@3}
        mul (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     r86.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r57.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mov (8|M0)               r50.0<1>:f    r32.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r2.0<4>:ub    r29.2<4;1,0>:ub                  {F@3}
        mov (8|M0)               r19.0<1>:f    r18.0<4;1,0>:b                   {I@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r7.0<1;0>:f       r87.0<1>:f      
        mad (8|M0)               r114.0<1>:f   r114.0<1;0>:f     acc0.0<1;0>:f     r56.0<1>:f       {Compacted}
        mov (8|M0)               r57.0<1>:f    r2.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r7.0<4>:ub    r29.1<4;1,0>:ub                  {F@3}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r50.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r15.0<1>:f    r28.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r19.0<1>:f      
        mov (8|M0)               r85.0<1>:f    r7.0<4;1,0>:b                    {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r57.0<1>:f       {F@5}
        mov (8|M0)               r11.0<1>:f    r29.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r3.0<1;0>:f       r15.0<1>:f       {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r85.0<1>:f       {F@4}
        mov (8|M0)               r20.0<4>:ub   r30.3<4;1,0>:ub                 
        mov (8|M0)               r89.0<4>:ub   r30.2<4;1,0>:ub                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r11.0<1>:f       {F@3}
        mov (8|M0)               r32.0<1>:f    r20.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r53.0<4>:ub   r30.1<4;1,0>:ub                 
        mov (8|M0)               r2.0<1>:f     r89.0<4;1,0>:b                   {I@2}
        add (8|M0)               r3.0<1>:f     acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,F@3}
        mov (8|M0)               r21.0<4>:ub   r31.3<4;1,0>:ub                 
        mov (8|M0)               r7.0<1>:f     r53.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r65.0<4>:ub   r31.2<4;1,0>:ub                 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r2.0<1>:f        {F@4}
        mov (8|M0)               r20.0<1>:f    r21.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r63.0<1>:f    r30.0<4;1,0>:b                  
        mov (8|M0)               r89.0<1>:f    r65.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r9.0<4>:ub    r31.1<4;1,0>:ub                  {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r23.0<1;0>:f      r7.0<1>:f       
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r30.0<1>:f    r69.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$15.dst}
        mov (8|M0)               r53.0<1>:f    r9.0<4;1,0>:b                    {I@1}
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     r22.0<1;0>:f      r63.0<1>:f       {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r89.0<1>:f       {F@6}
        mul (8|M0)               r22.0<1>:f    r67.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r24.0<1>:f    r31.0<4;1,0>:b                  
        mul (8|M0)               r10.0<1>:f    r68.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r23.0<1>:f    acc2.0<1;0>:f     r13.0<1;0>:f      r53.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   r30.0<1;0>:f      r68.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    acc1.0<1;0>:f     r72.0<1;0>:f      r72.0<1>:f      
        mul (8|M0)               r8.0<1>:f     r71.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r77.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$0.dst}
        add (8|M0)               r18.0<1>:f    r3.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r17.0<1>:f    r69.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r13.0<1>:f    r72.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r23.0<1;0>:f      r12.0<1;0>:f      r24.0<1>:f       {Compacted,F@7}
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r65.0<1>:f    acc3.0<1;0>:f     r67.0<1;0>:f      r67.0<1>:f      
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r3.0<1>:uw    r25.0<2;1,0>:uw                  {F@6}
        mad (8|M0)               r37.0<1>:f    r36.0<1;0>:f      r71.0<1;0>:f      r71.0<1>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    acc1.0<1;0>:f     r76.0<1;0>:f      r76.0<1>:f      
        mul (8|M0)               r21.0<1>:f    r66.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r70.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r12.0<1>:f    r73.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r80.0<1;0>:f      r80.0<1>:f      
        mov (8|M0)               r14.0<1>:f    r3.0<1;1,0>:hf                   {I@1}
        mad (8|M0)               r34.0<1>:f    r65.0<1;0>:f      r66.0<1;0>:f      r66.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    r37.0<1;0>:f      r70.0<1;0>:f      r70.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r41.0<1>:f    r40.0<1;0>:f      r75.0<1;0>:f      r75.0<1>:f       {Compacted,F@7}
        mul (8|M0)               r23.0<1>:f    r75.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    r17.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r18.0<1>:f    r74.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     acc1.0<1;0>:f     r14.0<1>:f       {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r40.0<1>:f    r12.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:f      r79.0<1>:f      
        mad (8|M0)               r42.0<1>:f    r41.0<1;0>:f      r74.0<1;0>:f      r74.0<1>:f       {Compacted,F@7}
        mul (8|M0)               r16.0<1>:f    r77.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r3.0<1>:f     r76.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r36.0<1;0>:f      r10.0<1;0>:f      r54.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r35.0<1>:f    acc0.0<1;0>:f     r78.0<1;0>:f      r78.0<1>:f      
        mad (8|M0)               r41.0<1>:f    r40.0<1;0>:f      r13.0<1;0>:f      r61.0<1>:f       {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               acc3.0<1>:f   r16.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:f      r27.0<1>:f      
        mad (8|M0)               r42.0<1>:f    r41.0<1;0>:f      r8.0<1;0>:f       r62.0<1>:f       {Compacted,F@5}
        add (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r3.0<1;0>:f       r60.0<1>:f      
        mul (8|M0)               r28.0<1>:f    r80.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r39.0<1>:f    acc2.0<1;0>:f     r21.0<1;0>:f      r33.0<1>:f      
        mad (8|M0)               r30.0<1>:f    r42.0<1;0>:f      r9.0<1;0>:f       r55.0<1>:f       {Compacted,F@6}
        add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted,F@6}
        mad (8|M0)               r34.0<1>:f    acc3.0<1;0>:f     r23.0<1;0>:f      r52.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r79.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r82.0<1>:f       {F@7}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               r43.0<1>:f    r34.0<1;0>:f      r18.0<1;0>:f      r84.0<1>:f       {Compacted,F@4}
        mul (8|M0)               r30.0<1>:f    r17.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r34.0<1>:f    r12.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r78.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r83.0<1>:f      
        mad (8|M0)               r38.0<1>:f    r30.0<1;0>:f      r10.0<1;0>:f      r87.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r40.0<1>:f    r34.0<1;0>:f      r13.0<1;0>:f      r57.0<1>:f       {Compacted,F@4}
        mul (8|M0)               r33.0<1>:f    r16.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r88.0<1>:f      
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r38.0<1;0>:f      r22.0<1;0>:f      r19.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r41.0<1>:f    r40.0<1;0>:f      r8.0<1;0>:f       r85.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r36.0<1>:f    r33.0<1;0>:f      r3.0<1;0>:f       r2.0<1>:f        {Compacted,F@6}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@6}
        mad (8|M0)               r35.0<1>:f    acc0.0<1;0>:f     r21.0<1;0>:f      r15.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r41.0<1;0>:f      r9.0<1;0>:f       r11.0<1>:f       {Compacted,F@4}
        mad (8|M0)               acc1.0<1>:f   r36.0<1;0>:f      r23.0<1;0>:f      r7.0<1>:f        {Compacted,F@4}
        mad (8|M0)               r15.0<1>:f    r10.0<1;0>:f      r28.0<1;0>:f      r89.0<1>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r63.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r15.0<1;0>:f      acc2.0<1;0>:f     r53.0<1>:f       {Compacted,F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r24.0<1>:f      
        mad (8|M0)               r118.0<1>:f   r118.0<1;0>:f     r39.0<1;0>:f      r56.0<1>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r119.0<1>:f   r119.0<1;0>:f     acc0.0<1;0>:f     r14.0<1>:f       {Compacted}
(~f1.0) goto (8|M0)                          L11848                  L11848                
L11816:
(W)     mov (1|M0)               r6.7<1>:d     r125.2<0;1,0>:d                 
(W)     jmpi                                 L8288                                
L11848:
        join (8|M0)                          L15520                                
L11864:
(W)     mul (1|M0)               r124.6<1>:d   r5.4<0;1,0>:d     3:w              
        mov (8|M0)               r122.0<1>:ud  0x0:ud                             
        mov (8|M0)               r121.0<1>:ud  0x0:ud                             
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r6.7<1>:d     r124.5<0;1,0>:d                 
// Stream 3, as stream 0.
L11960:
(W)     shl (1|M0)               r2.0<1>:d     r6.7<0;1,0>:d     7:w               {Compacted,I@1}
(W)     add (1|M0)               r125.2<1>:d   r6.7<0;1,0>:d     16:w              
        add3 (8|M0)              r3.0<1>:d     r2.0<0;0>:d       r124.6<0;0>:d     r4.0<1>:d        {I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r125.2<0;1,0>:ud  r123.0<0;1,0>:ud {I@2}
        and (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -4:w               {Compacted,I@2}
        shr (8|M0)               r10.0<1>:ud   r3.0<1;1,0>:ud    4:w              
        addc (8|M0)              r8.0<1>:ud    r124.3<0;1,0>:ud  r7.0<1;1,0>:ud   {AccWrEn,Compacted,A@2}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    268435454:d               {I@2}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r124.2<0;1,0>:ud
        addc (8|M0)              r11.0<1>:ud   r124.1<0;1,0>:ud  r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r124.0<0;1,0>:ud
        addc (8|M0)              r13.0<1>:ud   r8.0<1;1,0>:ud    r123.7<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r11.0<1;1,0>:ud   r123.5<0;1,0>:ud {AccWrEn,Compacted,I@4}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r123.6<0>:ud     {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r123.3<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r22.1<2>:ud   r7.0<1;0>:ud      r12.0<1;0>:ud     r123.4<0>:ud     {I@2}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r14.0<1>:ud   r11.0<1;1,0>:ud   r6.5<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r2.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    r6.3<0;1,0>:ud   {AccWrEn,Compacted,I@6}
        send.ugm (8|M0)          r15      r22     null:0  0x0            0x04100B80           {A@4,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add3 (8|M0)              r26.1<2>:ud   r24.0<1;0>:ud     r9.0<1;0>:ud      r6.6<0>:ud      
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r2.0<1;0>:ud      r6.2<0>:ud       {I@3}
        addc (8|M0)              r9.0<1>:ud    r8.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r26.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    r123.2<0;1,0>:ud {AccWrEn,Compacted}
        send.ugm (8|M0)          r18      r16     null:0  0x0            0x04403580           {$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r16.1<2>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r6.4<0>:ud       {$2.src}
        add3 (8|M0)              r3.0<1>:ud    acc0.0<1;0>:ud    r2.0<1;0>:ud      r123.1<0>:ud    
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                  
        addc (8|M0)              r14.0<1>:ud   r11.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@4}
        send.ugm (8|M0)          r25      r16     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r32.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r12.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        mov (8|M0)               r32.1<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r12.1<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r34      r32     null:0  0x0            0x04804580           {A@2,$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        send.ugm (8|M0)          r50      r12     null:0  0x0            0x04804580           {A@1,$5} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r32.1<2>:ud   r16.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,$4.src}
        mov (8|M0)               r32.0<2>:d    r14.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r26     null:0  0x0            0x04403580           {$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r58      r32     null:0  0x0            0x04804580           {A@1,$7} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r26.1<2>:ud   r10.0<1;1,0>:ud   r22.0<1;1,0>:ud  {Compacted,$6.src}
        mov (8|M0)               r26.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r8.0<1>:ud    r125.0<0;1,0>:ud  r7.0<1;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r42      r26     null:0  0x0            0x04804580           {A@2,$8} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r124.4<0;0>:ud    r2.0<1>:ud      
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r22.1<2>:d    r9.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r66      r22     null:0  0x0            0x04804580           {A@2,$9} // wr:2+0, rd:8; load.ugm.d32x8.a64
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r12.1<2>:ud   r17.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        send.ugm (8|M0)          r74      r12     null:0  0x0            0x04804580           {A@1,$10} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               acc1.0<1>:f   r57.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r52.0<1>:f      
        mul (8|M0)               r3.0<1>:f     r50.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc3.0<1>:f   r61.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r51.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               r82.0<1>:f    acc0.0<1;0>:f     r50.0<1;0>:f      r50.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r59.0<1>:f      
        sync.nop                             null                             {Compacted,$2.dst}
        mov (8|M0)               r50.0<4>:ub   r18.3<4;1,0>:ub                  {F@2}
        mul (8|M0)               r11.0<1>:f    r51.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r53.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        mul (8|M0)               r22.0<1>:f    r58.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               r85.0<1>:f    acc1.0<1;0>:f     r55.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               r90.0<1>:f    acc3.0<1;0>:f     r58.0<1;0>:f      r58.0<1>:f      
        mov (8|M0)               r51.0<1>:f    r50.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r53.0<4>:ub   r18.2<4;1,0>:ub                  {F@6}
        mov (8|M0)               r58.0<4>:ub   r19.3<4;1,0>:ub                  {F@2}
        mul (8|M0)               r7.0<1>:f     r52.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r14.0<1>:f    r54.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r57.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    r59.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r60.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r85.0<1;0>:f      r54.0<1;0>:f      r54.0<1>:f       {Compacted}
        mul (8|M0)               r52.0<1>:f    r2.0<1;1,0>:f     r51.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r59.0<1>:f    r58.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r60.0<4>:ub   r19.2<4;1,0>:ub                  {F@5}
        mov (8|M0)               r54.0<1>:f    r53.0<4;1,0>:b                  
        mul (8|M0)               r16.0<1>:f    r55.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r56.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r61.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc2.0<1>:f   r82.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     r59.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    r52.0<1;0>:f      r7.0<1;0>:f       r54.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r56.0<4>:ub   r18.1<4;1,0>:ub                  {F@6}
        mov (8|M0)               r61.0<1>:f    r60.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r52.0<4>:ub   r19.1<4;1,0>:ub                  {F@2}
        mul (8|M0)               r12.0<1>:f    r62.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,$10.src}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r62.0<1>:f      
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r90.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r27.0<1>:f    r56.0<4;1,0>:b                   {I@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r61.0<1>:f       {F@5}
        mov (8|M0)               r62.0<1>:f    r52.0<4;1,0>:b                   {I@1}
        mul (8|M0)               r17.0<1>:f    r64.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r33.0<1>:f    r18.0<4;1,0>:b                  
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   r55.0<1;0>:f      r11.0<1;0>:f      r27.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r62.0<1>:f       {F@5}
        mov (8|M0)               r64.0<4>:ub   r20.3<4;1,0>:ub                  {F@5}
        mov (8|M0)               r55.0<1>:f    r19.0<4;1,0>:b                  
        mul (8|M0)               r13.0<1>:f    r63.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r3.0<1;0>:f       r33.0<1>:f       {F@7}
        mov (8|M0)               r58.0<1>:f    r64.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r55.0<1>:f       {F@5}
        mov (8|M0)               r82.0<4>:ub   r20.2<4;1,0>:ub                 
        mul (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r83.0<4>:ub   r20.1<4;1,0>:ub                 
        add (8|M0)               r32.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r60.0<1>:f    r82.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r63.0<4>:ub   r21.3<4;1,0>:ub                 
        mov (8|M0)               r86.0<4>:ub   r21.2<4;1,0>:ub                 
        mov (8|M0)               r52.0<1>:f    r83.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r60.0<1>:f       {F@2}
        mov (8|M0)               r64.0<1>:f    r63.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r87.0<4>:ub   r21.1<4;1,0>:ub                 
        mov (8|M0)               r84.0<1>:f    r20.0<4;1,0>:b                  
        mov (8|M0)               r82.0<1>:f    r86.0<4;1,0>:b                   {I@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r23.0<1;0>:f      r52.0<1>:f       {F@5}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r83.0<1>:f    r87.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f       {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r82.0<1>:f       {F@5}
        mov (8|M0)               r88.0<1>:f    r21.0<4;1,0>:b                  
        mov (8|M0)               r63.0<4>:ub   r28.3<4;1,0>:ub                  {$6.dst}
        add (8|M0)               r57.0<1>:f    r32.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r83.0<1>:f       {F@5}
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r32.0<1>:uw   r15.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r89.0<4>:ub   r28.2<4;1,0>:ub                 
        mov (8|M0)               r86.0<1>:f    r63.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r88.0<1>:f      
        mov (8|M0)               r56.0<1>:f    r32.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r32.0<4>:ub   r29.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r18.0<4>:ub   r28.1<4;1,0>:ub                 
        mov (8|M0)               r87.0<1>:f    r89.0<4;1,0>:b                   {I@3}
        mul (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     r86.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r57.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mov (8|M0)               r50.0<1>:f    r32.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r2.0<4>:ub    r29.2<4;1,0>:ub                  {F@3}
        mov (8|M0)               r19.0<1>:f    r18.0<4;1,0>:b                   {I@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r7.0<1;0>:f       r87.0<1>:f      
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc0.0<1;0>:f     r56.0<1>:f       {Compacted}
        mov (8|M0)               r57.0<1>:f    r2.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r7.0<4>:ub    r29.1<4;1,0>:ub                  {F@3}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r50.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r15.0<1>:f    r28.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r19.0<1>:f      
        mov (8|M0)               r85.0<1>:f    r7.0<4;1,0>:b                    {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r57.0<1>:f       {F@5}
        mov (8|M0)               r11.0<1>:f    r29.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r3.0<1;0>:f       r15.0<1>:f       {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r85.0<1>:f       {F@4}
        mov (8|M0)               r20.0<4>:ub   r30.3<4;1,0>:ub                 
        mov (8|M0)               r89.0<4>:ub   r30.2<4;1,0>:ub                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r11.0<1>:f       {F@3}
        mov (8|M0)               r32.0<1>:f    r20.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r53.0<4>:ub   r30.1<4;1,0>:ub                 
        mov (8|M0)               r2.0<1>:f     r89.0<4;1,0>:b                   {I@2}
        add (8|M0)               r3.0<1>:f     acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,F@3}
        mov (8|M0)               r21.0<4>:ub   r31.3<4;1,0>:ub                 
        mov (8|M0)               r7.0<1>:f     r53.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r65.0<4>:ub   r31.2<4;1,0>:ub                 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r2.0<1>:f        {F@4}
        mov (8|M0)               r20.0<1>:f    r21.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r63.0<1>:f    r30.0<4;1,0>:b                  
        mov (8|M0)               r89.0<1>:f    r65.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r9.0<4>:ub    r31.1<4;1,0>:ub                  {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r23.0<1;0>:f      r7.0<1>:f       
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r30.0<1>:f    r69.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$9.dst}
        mov (8|M0)               r53.0<1>:f    r9.0<4;1,0>:b                    {I@1}
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     r22.0<1;0>:f      r63.0<1>:f       {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r89.0<1>:f       {F@6}
        mul (8|M0)               r22.0<1>:f    r67.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r24.0<1>:f    r31.0<4;1,0>:b                  
        mul (8|M0)               r10.0<1>:f    r68.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r23.0<1>:f    acc2.0<1;0>:f     r13.0<1;0>:f      r53.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   r30.0<1;0>:f      r68.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    acc1.0<1;0>:f     r72.0<1;0>:f      r72.0<1>:f      
        mul (8|M0)               r8.0<1>:f     r71.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r77.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               r18.0<1>:f    r3.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r17.0<1>:f    r69.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r13.0<1>:f    r72.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r23.0<1;0>:f      r12.0<1;0>:f      r24.0<1>:f       {Compacted,F@7}
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r65.0<1>:f    acc3.0<1;0>:f     r67.0<1;0>:f      r67.0<1>:f      
        sync.nop                             null                             {Compacted,$3.dst}
        mov (8|M0)               r3.0<1>:uw    r25.0<2;1,0>:uw                  {F@6}
        mad (8|M0)               r37.0<1>:f    r36.0<1;0>:f      r71.0<1;0>:f      r71.0<1>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    acc1.0<1;0>:f     r76.0<1;0>:f      r76.0<1>:f      
        mul (8|M0)               r21.0<1>:f    r66.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r70.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r12.0<1>:f    r73.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r80.0<1;0>:f      r80.0<1>:f      
        mov (8|M0)               r14.0<1>:f    r3.0<1;1,0>:hf                   {I@1}
        mad (8|M0)               r34.0<1>:f    r65.0<1;0>:f      r66.0<1;0>:f      r66.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    r37.0<1;0>:f      r70.0<1;0>:f      r70.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r41.0<1>:f    r40.0<1;0>:f      r75.0<1;0>:f      r75.0<1>:f       {Compacted,F@7}
        mul (8|M0)               r23.0<1>:f    r75.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    r17.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r18.0<1>:f    r74.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc1.0<1;0>:f     r14.0<1>:f       {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r40.0<1>:f    r12.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:f      r79.0<1>:f      
        mad (8|M0)               r42.0<1>:f    r41.0<1;0>:f      r74.0<1;0>:f      r74.0<1>:f       {Compacted,F@7}
        mul (8|M0)               r16.0<1>:f    r77.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r3.0<1>:f     r76.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r36.0<1;0>:f      r10.0<1;0>:f      r54.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r35.0<1>:f    acc0.0<1;0>:f     r78.0<1;0>:f      r78.0<1>:f      
        mad (8|M0)               r41.0<1>:f    r40.0<1;0>:f      r13.0<1;0>:f      r61.0<1>:f       {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               acc3.0<1>:f   r16.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:f      r27.0<1>:f      
        mad (8|M0)               r42.0<1>:f    r41.0<1;0>:f      r8.0<1;0>:f       r62.0<1>:f       {Compacted,F@5}
        add (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r3.0<1;0>:f       r60.0<1>:f      
        mul (8|M0)               r28.0<1>:f    r80.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r39.0<1>:f    acc2.0<1;0>:f     r21.0<1;0>:f      r33.0<1>:f      
        mad (8|M0)               r30.0<1>:f    r42.0<1;0>:f      r9.0<1;0>:f       r55.0<1>:f       {Compacted,F@6}
        add (8|M0)               r120.0<1>:f   r120.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted,F@6}
        mad (8|M0)               r34.0<1>:f    acc3.0<1;0>:f     r23.0<1;0>:f      r52.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r79.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r82.0<1>:f       {F@7}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               r43.0<1>:f    r34.0<1;0>:f      r18.0<1;0>:f      r84.0<1>:f       {Compacted,F@4}
        mul (8|M0)               r30.0<1>:f    r17.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r34.0<1>:f    r12.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r78.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r83.0<1>:f      
        mad (8|M0)               r38.0<1>:f    r30.0<1;0>:f      r10.0<1;0>:f      r87.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r40.0<1>:f    r34.0<1;0>:f      r13.0<1;0>:f      r57.0<1>:f       {Compacted,F@4}
        mul (8|M0)               r33.0<1>:f    r16.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r88.0<1>:f      
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r38.0<1;0>:f      r22.0<1;0>:f      r19.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r41.0<1>:f    r40.0<1;0>:f      r8.0<1;0>:f       r85.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r36.0<1>:f    r33.0<1;0>:f      r3.0<1;0>:f       r2.0<1>:f        {Compacted,F@6}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@6}
        mad (8|M0)               r35.0<1>:f    acc0.0<1;0>:f     r21.0<1;0>:f      r15.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r41.0<1;0>:f      r9.0<1;0>:f       r11.0<1>:f       {Compacted,F@4}
        mad (8|M0)               acc1.0<1>:f   r36.0<1;0>:f      r23.0<1;0>:f      r7.0<1>:f        {Compacted,F@4}
        mad (8|M0)               r15.0<1>:f    r10.0<1;0>:f      r28.0<1;0>:f      r89.0<1>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r63.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r15.0<1;0>:f      acc2.0<1;0>:f     r53.0<1>:f       {Compacted,F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r24.0<1>:f      
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     r39.0<1;0>:f      r56.0<1>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     acc0.0<1;0>:f     r14.0<1>:f       {Compacted}
(~f0.1) goto (8|M0)                          L15520                  L15520                
L15488:
(W)     mov (1|M0)               r6.7<1>:d     r125.2<0;1,0>:d                 
(W)     jmpi                                 L11960                                
L15520:
        join (8|M0)                          L15536                                
// m == 0 skips every store. Token 0: per stream, sub_group_reduce_add of its squares and of each row's
// partial dot; lane 0 stores each to SLM (store.slm.d32x1t), twelve stores.
L15536:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.1<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L19632                  L19632                
L15568:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:f     r108.0<1;1,0>:f                  {Compacted,I@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r126.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     shl (1|M0)               r125.0<1>:d   r124.5<0;1,0>:d   2:w               {Compacted}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L15736                  L15736                
L15712:
(W)     or (1|M0)                r2.0<1>:d     r125.0<0;1,0>:d   1024:w               {Compacted,I@2}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15736:
        join (8|M0)                          L19632                                
L15752:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$11.src}
        mov (8|M0)               r2.0<1>:ud    r106.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L15904                  L15904                
L15880:
(W)     mov (1|M0)               r2.0<1>:f     r125.0<0;1,0>:f                  {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15904:
        join (8|M0)                          L19632                                
L15920:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$12.src}
        mov (8|M0)               r2.0<1>:ud    r105.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L16072                  L16072                
L16048:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   256:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L16072:
        join (8|M0)                          L19632                                
L16088:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r2.0<1>:ud    r101.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L16240                  L16240                
L16216:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   1088:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32x1t.a32
L16240:
        join (8|M0)                          L19632                                
L16256:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$14.src}
        mov (8|M0)               r2.0<1>:ud    r109.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L16408                  L16408                
L16384:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   64:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L16408:
        join (8|M0)                          L19632                                
L16424:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$15.src}
        mov (8|M0)               r2.0<1>:ud    r110.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L16576                  L16576                
L16552:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   320:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L16576:
        join (8|M0)                          L19632                                
L16592:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$0.src}
        mov (8|M0)               r2.0<1>:ud    r116.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L16744                  L16744                
L16720:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   1152:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L16744:
        join (8|M0)                          L19632                                
L16760:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$1.src}
        mov (8|M0)               r2.0<1>:ud    r114.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L16912                  L16912                
L16888:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   128:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L16912:
        join (8|M0)                          L19632                                
L16928:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$2.src}
        mov (8|M0)               r2.0<1>:ud    r113.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L17080                  L17080                
L17056:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   384:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L17080:
        join (8|M0)                          L19632                                
L17096:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$3.src}
        mov (8|M0)               r2.0<1>:ud    r98.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L17248                  L17248                
L17224:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   1216:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L17248:
        join (8|M0)                          L19632                                
L17264:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$4.src}
        mov (8|M0)               r2.0<1>:ud    r99.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L17416                  L17416                
L17392:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   192:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L17416:
        join (8|M0)                          L19632                                
L17432:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$5.src}
        mov (8|M0)               r2.0<1>:ud    r100.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L17584                  L17584                
L17560:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   448:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L17584:
        join (8|M0)                          L19632                                
L17600:
// m == 1 skips token 1. Token 1: the same twelve reductions and stores, one token on (256 bytes in partial,
// 64 in squares).
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r6.1<0;1,0>:d     1:w              
(f1.1)  goto (8|M0)                          L19632                  L19632                
L17632:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$6.src}
        mov (8|M0)               r2.0<1>:ud    r107.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L17784                  L17784                
L17760:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   1280:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L17784:
        join (8|M0)                          L19632                                
L17800:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:ud    r104.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L17952                  L17952                
L17928:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   512:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L17952:
        join (8|M0)                          L19632                                
L17968:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        mov (8|M0)               r2.0<1>:ud    r117.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L18120                  L18120                
L18096:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   768:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L18120:
        join (8|M0)                          L19632                                
L18136:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r102.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L18288                  L18288                
L18264:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   1344:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L18288:
        join (8|M0)                          L19632                                
L18304:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$10.src}
        mov (8|M0)               r2.0<1>:ud    r111.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L18456                  L18456                
L18432:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   576:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L18456:
        join (8|M0)                          L19632                                
L18472:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$11.src}
        mov (8|M0)               r2.0<1>:ud    r112.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L18624                  L18624                
L18600:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   832:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L18624:
        join (8|M0)                          L19632                                
L18640:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$12.src}
        mov (8|M0)               r2.0<1>:ud    r115.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L18792                  L18792                
L18768:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   1408:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L18792:
        join (8|M0)                          L19632                                
L18808:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r2.0<1>:ud    r118.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L18960                  L18960                
L18936:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   640:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32x1t.a32
L18960:
        join (8|M0)                          L19632                                
L18976:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$14.src}
        mov (8|M0)               r2.0<1>:ud    r119.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L19128                  L19128                
L19104:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   896:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L19128:
        join (8|M0)                          L19632                                
L19144:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$15.src}
        mov (8|M0)               r2.0<1>:ud    r120.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L19296                  L19296                
L19272:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   1472:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L19296:
        join (8|M0)                          L19632                                
L19312:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$0.src}
        mov (8|M0)               r2.0<1>:ud    r121.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L19464                  L19464                
L19440:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   704:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L19464:
        join (8|M0)                          L19632                                
L19480:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$1.src}
        mov (8|M0)               r2.0<1>:ud    r122.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L19632                  L19632                
L19608:
(W)     add (1|M0)               r2.0<1>:d     r125.0<0;1,0>:d   960:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L19632:
        join (8|M0)                          L19648                                
// SLM fence and barrier: every subgroup's partials are written before any is read.
L19648:
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
(W)     send.slm (1|M0)          r2       r103    null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r103.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$3.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
// Work-item id finishes row first + id % 2 of token id / 2, for ids with id / 2 < m and the row below n: per
// stream add the 16 squares and the row's 16 partial dots in subgroup order (load.slm.d32x4, four per stream),
// r_s = rsqrt(squares / width + epsilon) (1 / width once), and total = fma(dot, r_s, total) stream by stream.
// (The barrier's wait comes first.)
(W)     sync.bar                             null
        mov (8|M0)               r86.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r6.2<1>:d     1:w                              
        shr (8|M0)               r85.0<1>:ud   r86.0<1;1,0>:ud   1:w               {I@2}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r86.0<1;0>:ud     r6.2<0;0>:ud      r124.7<0>:ud     {I@2} // s0&s1|s2
        and (8|M0)               r87.0<1>:d    r86.0<1;1,0>:d    1:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.0<1;1,0>:ud    r5.5<0;1,0>:ud   {I@2}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r85.0<1;1,0>:ud   r6.1<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L23600                  L23600                
L19872:
        shl (8|M0)               r2.0<1>:d     r85.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r28.0<1>:d    r85.0<1;1,0>:d    9:w               {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     1024:w               {Compacted,I@2}
        add (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     1088:w               {Compacted}
        send.slm (8|M0)          r7       r3      null:0  0x0            0x02403500           {A@2,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r12      r11     null:0  0x0            0x02403500           {A@1,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     1152:w               {Compacted}
        add (8|M0)               r21.0<1>:d    r2.0<1;1,0>:d     1216:w               {Compacted}
        send.slm (8|M0)          r17      r16     null:0  0x0            0x02403500           {A@2,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r27.0<1>:d    r2.0<1;1,0>:d     1040:w               {Compacted}
        send.slm (8|M0)          r23      r21     null:0  0x0            0x02403500           {A@2,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     0.0:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r31      r27     null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     1104:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f               {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r35      r3      null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        shl (8|M0)               r29.0<1>:d    r87.0<1;1,0>:d    8:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               r21.0<1>:d    r2.0<1;1,0>:d     1168:w               {Compacted,$8.src}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    0.0:f               {Compacted,$7.dst}
        or (8|M0)                r11.0<1>:d    r28.0<1;1,0>:d    r29.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r44      r21     null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     1056:w               {Compacted,$10.src}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               r28.0<1>:d    r2.0<1;1,0>:d     1232:w               {Compacted}
        send.slm (8|M0)          r39      r11     null:0  0x0            0x02403500           {A@3,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc3.0<1>:f   r23.0<1;1,0>:f    0.0:f               {Compacted,$8.dst}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        or (8|M0)                r43.0<1>:d    r11.0<1;1,0>:d    64:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,I@3}
        send.slm (8|M0)          r57      r3      null:0  0x0            0x02403500           {$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r7       r28     null:0  0x0            0x02403500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r48      r43     null:0  0x0            0x02403500           {$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r29.0<1>:d    r11.0<1;1,0>:d    128:w               {Compacted}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        or (8|M0)                r56.0<1>:d    r11.0<1;1,0>:d    192:w               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r52      r29     null:0  0x0            0x02403500           {$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r61      r56     null:0  0x0            0x02403500           {$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r14.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted}
        add (8|M0)               r15.0<1>:d    r2.0<1;1,0>:d     1184:w               {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r6.2<1>:f     r5.4<0;1,0>:ud                  
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1120:w               {Compacted}
        add (8|M0)               r27.0<1>:f    acc3.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r18      r14     null:0  0x0            0x02403500           {A@3,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r69      r15     null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc3.0<1>:f   r39.0<1;1,0>:f    0.0:f               {Compacted,$12.dst}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted}
        add (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     1072:w               {Compacted,$2.src}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r65      r12     null:0  0x0            0x02403500           {$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r3.0<1>:d     r11.0<1;1,0>:d    80:w               {Compacted,$13.src}
(W)     and (1|M0)    (eq)f1.0   r6.3<1>:d     r6.2<0;1,0>:d     2139095040:d               {F@6}
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$13.dst}
        add (8|M0)               r17.0<1>:f    r48.0<1;1,0>:f    0.0:f               {Compacted,$15.dst}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r35      r14     null:0  0x0            0x02403500           {A@1,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r73      r3      null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     mov (1|M0)               r6.5<1>:ud    0x4F800000:ud                             
        or (8|M0)                r24.0<1>:d    r11.0<1;1,0>:d    144:w               {Compacted}
(W)     and (1|M0)               r6.6<1>:d     r6.2<0;1,0>:d     8388607:d              
        add (8|M0)               acc1.0<1>:f   r27.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r46.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
        add (8|M0)               r23.0<1>:d    r2.0<1;1,0>:d     1248:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r12.0<1>:f    r52.0<1;1,0>:f    0.0:f               {Compacted,$0.dst}
        add (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        add (8|M0)               r13.0<1>:f    acc3.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted}
        or (8|M0)                r3.0<1>:d     r11.0<1;1,0>:d    208:w               {Compacted,$7.src}
        sync.nop                             null                             {Compacted,I@4}
        send.slm (8|M0)          r77      r24     null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     and (1|M0)    (eq)f0.1   r6.4<1>:d     r6.2<0;1,0>:d     2139095040:d              
        add (8|M0)               r25.0<1>:f    r61.0<1;1,0>:f    0.0:f               {Compacted,$1.dst}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r6.3<0;1,0>:ud    0x64000000:ud             
        add (8|M0)               r27.0<1>:f    acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted}
(W&f1.0) sel (1|M0)              r9.0<1>:f     r6.5<0;1,0>:f     1.0:f              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.6<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,I@5}
        send.slm (8|M0)          r31      r23     null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     1200:w               {Compacted,$6.src}
        add (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r17.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        add (8|M0)               r15.0<1>:f    r13.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,$3.src}
        send.slm (8|M0)          r39      r3      null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     and (1|M0)    (eq)f0.0   r6.7<1>:d     r6.2<0;1,0>:d     2139095040:d              
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r60.0<1;1,0>:f   {Compacted}
        add (8|M0)               r13.0<1>:d    r2.0<1;1,0>:d     1136:w               {Compacted}
        sync.nop                             null                             {Compacted,I@3}
        send.slm (8|M0)          r81      r14     null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               r12.0<1>:f    acc1.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r51.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r43      r13     null:0  0x0            0x02403500           {$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r7.0<1>:d     r11.0<1;1,0>:d    96:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     1264:w               {Compacted}
        or (8|M0)                r24.0<1>:d    r11.0<1;1,0>:d    32:w               {Compacted,$8.src}
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r6.3<0;1,0>:d     0:w              
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r70.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$6.dst}
(W&~f1.1) sel (1|M0)             r2.0<1>:f     r9.0<0;1,0>:f     0x2F800000:f               {I@3}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r6.4<0;1,0>:ud    0x64000000:ud              {F@1}
        add (8|M0)               acc1.0<1>:f   r15.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r15.0<1>:f    r12.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r51      r7      null:0  0x0            0x02403500           {$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@3}
        send.slm (8|M0)          r47      r24     null:0  0x0            0x02403500           {$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
(W&f0.0) sel (1|M0)              r9.1<1>:f     r6.5<0;1,0>:f     1.0:f              
(W&f0.1) sel (1|M0)              r2.1<1>:f     r6.5<0;1,0>:f     1.0:f              
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r71.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted}
        add (8|M0)               r12.0<1>:f    r25.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.6<0;1,0>:d     0:w               {F@5}
        or (8|M0)                r13.0<1>:d    r11.0<1;1,0>:d    160:w               {Compacted,$12.src}
        add (8|M0)               r23.0<1>:f    acc1.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted,$9.src}
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted}
        add (8|M0)               r3.0<1>:f     acc3.0<1;1,0>:f   r74.0<1;1,0>:f   {Compacted,$10.src}
        add (8|M0)               r10.0<1>:f    r15.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$8.dst}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r6.6<0;1,0>:d     0:w               {F@7}
        or (8|M0)                r15.0<1>:d    r11.0<1;1,0>:d    224:w               {Compacted,F@1}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     mul (1|M0)               r2.2<1>:f     r6.2<0;1,0>:f     r2.0<0;1,0>:f   
        add (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$9.dst}
(W&~f1.1) sel (1|M0)             r9.0<1>:f     r2.1<0;1,0>:f     0x2F800000:f              
        add (8|M0)               r16.0<1>:f    acc2.0<1;1,0>:f   r72.0<1;1,0>:f   {Compacted}
        add (8|M0)               r22.0<1>:f    acc0.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r7.0<1>:f     r12.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$10.dst}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r6.7<0;1,0>:ud    0x64000000:ud              {F@4}
        sync.nop                             null                             {Compacted,I@5}
        send.slm (8|M0)          r55      r13     null:0  0x0            0x02403500           {$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r23.0<1>:f    r23.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r17      r15     null:0  0x0            0x02403500           {A@1,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r75.0<1;1,0>:f   {Compacted}
(W&~f0.0) cmp (8|M0)  (eq)f0.0   null<1>:d     r6.7<0;1,0>:d     0:w              
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
(W)     math.inv (1|M0)          r9.2<1>:f     r2.2<0;1,0>:f                    {$1}
        add (8|M0)               acc3.0<1>:f   r27.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r16.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     r40.0<1;1,0>:f   {Compacted}
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r6.4<0;1,0>:d     0:w              
        add (8|M0)               r14.0<1>:f    r23.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r13.0<1>:f    r3.0<1;1,0>:f     r76.0<1;1,0>:f   {Compacted,F@7}
        or (8|M0)                r15.0<1>:d    r11.0<1;1,0>:d    112:w               {Compacted,$0.src}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r82.0<1;1,0>:f   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r6.2<0;1,0>:f    {I@5}
        add (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted}
        or (8|M0)                r21.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,F@7}
(W&~f1.1) sel (1|M0)             r3.0<1>:f     r9.1<0;1,0>:f     0x2F800000:f               {$1.dst}
        add (8|M0)               r12.0<1>:f    r14.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,$14.dst}
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r59      r21     null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r22.0<1>:f    r9.2<0;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               r23.0<1>:f    r10.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r27.0<1>:f    acc3.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r31      r15     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r16.0<1>:f    acc2.0<1;1,0>:f   r83.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(W)     mul (1|M0)               r2.2<1>:f     r6.2<0;1,0>:f     r3.0<0;1,0>:f   
        add (8|M0)               acc3.0<1>:f   r7.0<1;1,0>:f     r42.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               r9.3<1>:f     r6.2<0;1,0>:f     r9.0<0;1,0>:f   
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    r2.0<0;1,0>:f    {Compacted}
        add (8|M0)               r10.0<1>:f    r23.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,$15.dst}
(W)     math.inv (1|M0)          r3.1<1>:f     r2.2<0;1,0>:f                    {@7,$5}
        add (8|M0)               r7.0<1>:f     acc3.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,$0.dst}
(f1.0)  mov (8|M0)               r22.0<1>:ud   0x3F800000:ud                              {F@3}
        add (8|M0)               acc2.0<1>:f   r16.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted}
        or (8|M0)                r21.0<1>:d    r11.0<1;1,0>:d    176:w               {Compacted,$2.src}
(W)     math.inv (1|M0)          r2.1<1>:f     r9.3<0;1,0>:f                    {$6}
        add (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   r30.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r14.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r18.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted,I@2}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc2.0<1;1,0>:f   r6.2<0;1,0>:f   
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r35      r21     null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.2<0;1,0>:f   
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r19.0<1;1,0>:f   {Compacted,F@7}
        math.rsqt (8|M0)         r16.0<1>:f    r22.0<1;1,0>:f                   {@7,$8}
        mul (8|M0)               acc2.0<1>:f   r3.1<0;1,0>:f     acc2.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc1.0<1>:f   r2.1<0;1,0>:f     acc1.0<1;1,0>:f  {$6.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r2.0<1>:f     acc3.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$8.src}
        send.slm (8|M0)          r22      r8      null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f     r20.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r12.0<1>:f    acc2.0<1;1,0>:f   r3.0<0;1,0>:f    {Compacted}
(f1.1)  mov (8|M0)               r12.0<1>:ud   0x3F800000:ud                              {F@1}
(W)     and (1|M0)    (eq)f1.1   r20.0<1>:d    r6.2<0;1,0>:d     2139095040:d              
        mul (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r60.0<1;1,0>:f   {Compacted}
(f0.1)  mov (8|M0)               r15.0<1>:ud   0x3F800000:ud                              {F@2}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.6<0;1,0>:d     0:w              
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r2.0<1;1,0>:f     r32.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted,I@2}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r20.0<0;1,0>:ud   0x64000000:ud             
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$7.dst}
(W)     mov (1|M0)               r6.3<1>:ud    0x0:ud                             
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted}
        math.rsqt (8|M0)         r3.0<1>:f     r15.0<1;1,0>:f                   {@4,$10}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted}
        add (8|M0)               acc3.0<1>:f   r27.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$9.dst}
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r20.0<0;1,0>:d    0:w              
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted}
(W&f1.1) sel (1|M0)              r15.0<1>:f    r6.5<0;1,0>:f     1.0:f               {$10.src}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   r6.3<0;0>:f       acc0.0<1;0>:f     r16.0<1>:f       {Compacted,I@2}
        math.rsqt (8|M0)         r7.0<1>:f     r12.0<1;1,0>:f                   {@6,$11}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted}
(W&~f0.0) sel (1|M0)             r2.0<1>:f     r15.0<0;1,0>:f    0x2F800000:f               {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r3.0<1>:f        {$10.dst}
        or (8|M0)                r3.0<1>:d     r11.0<1;1,0>:d    240:w               {Compacted,F@1}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc3.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               r2.1<1>:f     r6.2<0;1,0>:f     r2.0<0;1,0>:f   
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r28      r3      null:0  0x0            0x02403500           {$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r7.0<1>:f        {$11.dst}
        sync.nop                             null                             {Compacted,A@1}
(W)     math.inv (1|M0)          r7.0<1>:f     r2.1<0;1,0>:f                    {$13}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r6.2<0;1,0>:f    {I@1}
        mul (8|M0)               acc1.0<1>:f   r7.0<0;1,0>:f     acc2.0<1;1,0>:f  {$13.dst}
        add (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   r2.0<0;1,0>:f    {Compacted}
(f1.0)  mov (8|M0)               r9.0<1>:ud    0x3F800000:ud                              {F@1}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r6.0<0;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted}
        math.rsqt (8|M0)         r11.0<1>:f    r9.0<1;1,0>:f                    {@2,$14}
// v = total * scale; rows at or past rank skip the SiLU.
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.0<1;1,0>:ud    r5.6<0;1,0>:ud  
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r11.0<1>:f       {$14.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted,I@1}
(~f1.1) goto (8|M0)                          L23400                  L23400                
// SiLU: v / (1 + exp(-v)), exp clamped at +-105 and the division to full precision.
L22944:
        mul (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:f     -1.442695e+00:f               {F@1}
(W)     mov (1|M0)               r6.2<1>:f     0xBF317200:f                              
        rndz (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r8.0<1>:f     0xB5BFBE8E:f                              
        mad (8|M0)               acc0.0<1>:f   -r4.0<1;0>:f      r3.0<1;0>:f       r6.2<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r10.0<1>:f    r3.0<1;1,0>:f                    {$15}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r8.0<0>:f        {Compacted,F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r4.0<1;1,0>:f     105.0:f              
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r4.0<1;1,0>:f     -105.0:f              
        math.exp (8|M0)          r11.0<1>:f    r9.0<1;1,0>:f                    {@2,$0}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$15.dst}
(W)     mov (1|M0)               r6.2<1>:f     0x4F800000:f                               {Compacted}
        add (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.0)  mov (8|M0)               r10.0<1>:f    1.0:f                              
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(~f0.1) sel (8|M0)               r2.0<1>:f     r10.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r2.0<1;1,0>:d     2139095040:d               {F@1}
(f1.0)  sel (8|M0)               r7.0<1>:f     r6.2<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f0.1)  sel (8|M0)               r9.0<1>:uw    r8.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r10.0<1>:uw   r8.0<0;1,0>:uw    0x0:uw             
(f0.0)  mov (8|M0)               r7.0<1>:f     0x2F800000:f                              
        or (8|M0)     (ne)f0.1   null<1>:uw    r9.0<1;1,0>:uw    r10.0<1;1,0>:uw  {I@1}
        mul (8|M0)               r3.0<1>:f     r2.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$1}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,$1.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r4.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   1.0:f              
L23400:
        join (8|M0)                          L23600                                
// store.ugm.d32: y[t * n + first + r].
L23416:
        mul (8|M0)               acc0.0<1>:ud  r85.0<1;1,0>:ud   r5.10<0;1,0>:uw  {A@1}
        mach (8|M0)              r3.0<1>:ud    r85.0<1;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,Compacted}
        shl (8|M0)               r12.0<1>:d    r87.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r2.0<1;1,0>:ud    r124.7<0;1,0>:ud {AccWrEn,Compacted,I@1}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r3.0<1;1,0>:ud  
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@3}
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r5.1<0>:ud       {I@1}
        addc (8|M0)              r13.0<1>:ud   r10.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r16     r4:1    0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
L23600:
        join (8|M0)                          L23616                                
// Group 0, work-items 64 + t * 4 + s with t < m: add the 16 squares of token t, stream s in subgroup order
// (load.slm.d32x4), r_s = rsqrt(squares / width + epsilon); store.ugm.d32 norms[t * 4 + s].
L23616:
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x3F:uw             
        add (8|M0)               r4.0<1>:d     r86.0<1;1,0>:d    -64:w               {Compacted,$2.src}
        shr (8|M0)               r2.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@1}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r125.1<0;1,0>:d   0:w              
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    r6.1<0;1,0>:ud   {I@2}
(~f1.1) goto (8|M0)                          L24312                  L24312                
L23704:
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     8:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     r86.0<1;1,0>:d    6:w               {Compacted,$4.src}
(W)     mov (1|M0)               r6.2<1>:d     192:w                              
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1024:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r7.0<1>:ud    r2.0<1;0>:ud      r3.0<1;0>:ud      r6.2<0>:ud       {I@1} // s0|s1&s2
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,I@1}
        send.slm (8|M0)          r8       r7      null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r13.0<1>:d    r7.0<1;1,0>:d     16:w               {Compacted}
        or (8|M0)                r18.0<1>:d    r7.0<1;1,0>:d     32:w               {Compacted}
        send.slm (8|M0)          r14      r13     null:0  0x0            0x02403500           {A@2,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r19      r18     null:0  0x0            0x02403500           {A@1,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r3.0<1>:d     r7.0<1;1,0>:d     48:w               {Compacted}
(W)     and (1|M0)    (eq)f0.0   r2.1<1>:d     r2.0<0;1,0>:d     2139095040:d               {F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0.0:f               {Compacted,$3.dst}
(W)     mov (1|M0)               r2.2<1>:f     0x4F800000:f                               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(W)     and (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     8388607:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W&f0.0) sel (1|M0)              r6.2<1>:f     r2.2<0;1,0>:f     1.0:f               {F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r8       r3      null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$5.dst}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     0:w               {I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r2.1<0;1,0>:ud    0x64000000:ud             
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
(W&~f0.0) cmp (8|M0)  (eq)f0.0   null<1>:d     r2.1<0;1,0>:d     0:w              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
(W&~f0.1) sel (1|M0)             r7.0<1>:f     r6.2<0;1,0>:f     0x2F800000:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted,$6.dst}
(W)     mul (1|M0)               r7.1<1>:f     r2.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     math.inv (1|M0)          r3.0<1>:f     r7.1<0;1,0>:f                    {@3,$8}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r15.0<1>:d    r4.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r12.0<1>:f    acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$7.dst}
        addc (8|M0)              r16.0<1>:ud   r15.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted}
        shr (8|M0)               r17.0<1>:ud   r4.0<1;1,0>:ud    30:w              
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,A@1}
        add3 (8|M0)              r20.1<2>:ud   r18.0<1;0>:ud     r17.0<1;0>:ud     r5.3<0>:ud      
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r2.0<0;1,0>:f   
        mul (8|M0)               acc0.0<1>:f   r3.0<0;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        mov (8|M0)               r20.0<2>:d    r16.0<1;1,0>:d                  
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   r7.0<0;1,0>:f    {Compacted}
(f0.0)  mov (8|M0)               r14.0<1>:f    1.0:f                              
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@1}
        math.rsqt (8|M0)         r19.0<1>:f    r14.0<1;1,0>:f                   {@1,$9}
        send.ugm (8|M0)          null     r20     r19:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
L24312:
        join (8|M0)                          L24328                                
// End of thread.
L24328:
(W)     mov (8|M0)               r127.0<1>:f   r103.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L24352:
(W)     mov (16|M0)              null<1>:ud    0x3F8385D8:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB3441C47:ud                             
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
