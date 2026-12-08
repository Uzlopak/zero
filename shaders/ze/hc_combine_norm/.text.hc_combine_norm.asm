// hc_combine_norm(residual, block, inject, w, words, low, norms, width, streams, stride, epsilon, flags): hc_combine
// and the next connection's hc_norm_f16 in one pass, bit for bit. One group of 128 (SIMD16) per (token, stream) row,
// row = token * streams + stream; width = 2048, so work-item `lane` holds values lane + 128j (j < 16) in registers.
//   residual[row][c] += block[token][c] * 2 / (1 + exp(-inject[token * stride + stream]))   (as hc_combine)
//   norms[row] = r = rsqrt(sum(x^2) / width + epsilon): each lane sums its 16 squares in order, then the subgroup
//   sum, then the eight subgroup sums in order through SLM (as hc_norm_f16)
//   words = (x * r) * w as FP16 pairs, flags bit 1: their FP16 rounding errors into low. Pair (2q, 2q + 1) is held
//   by an even lane and the next one: for j, j + 1 the even lane packs the pair at j, the odd lane the one at j + 1,
//   taking the other value from its neighbour (shuffle xor 1).
// Baseline ../hc_combine_norm.cl (`-cl-intel-greater-than-4GB-buffer-required`). Tokens: {$n} send scoreboard,
// {I@n}/{F@n}/{A@n} pipe distances.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// send: per-thread payload (local ids) into r1.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// send: cross-thread payload, bytes 0-31.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: cross-thread payload, bytes 32-95 (pointers and the scalar arguments).
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r80.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.7<0;1,0>:d     0:w               {A@1}
(W)     mov (1|M0)               r6.6<1>:d     r80.1<0;1,0>:d                   {I@3}
(~f1.1) goto (16|M0)                         L384                  L384                
L352:
(W)     mov (1|M0)               r81.1<1>:d    -1:w                              
        goto (16|M0)                         L384                  L824                
L384:
        join (16|M0)                         L824                                
// token = row / streams: unsigned division through the float reciprocal with a correction step (the branch
// above is the compiler's guard for streams == 0).
L400:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r2.3<1>:f     r5.7<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r2.2<1>:f     r6.6<0;1,0>:ud                   {I@6}
(W)     mov (1|M0)               r6.7<1>:ud    r2.3<0;1,0>:f                    {F@2}
(W)     math.inv (1|M0)          r2.0<1>:f     r2.3<0;1,0>:f                    {$3}
(W)     add (1|M0)               r2.4<1>:d     r5.7<0;1,0>:d     -r6.7<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r6.7<1>:f     0xB4C00000:f                               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r2.7<1>:f     r2.0<0;0>:f       r6.7<0;0>:f       r2.0<0>:f        {F@1}
(W)     mov (1|M0)               r6.7<1>:ud    r2.2<0;1,0>:f                    {F@1}
(W)     mul (1|M0)               r81.0<1>:f    r2.2<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.5<1>:d     r6.6<0;1,0>:d     -r6.7<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r2.6<1>:ud    r81.0<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r2.0<1>:f     r2.4<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r2.1<1>:f     r2.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r2.4<1>:f     r2.6<0;1,0>:ud                   {I@1}
(W)     mad (1|M0)               r81.0<1>:f    r2.2<0;0>:f       r2.4<0;0>:f       -r2.3<0>:f       {F@1}
(W)     mad (1|M0)               r6.7<1>:f     r2.1<0;0>:f       r2.4<0;0>:f       -r2.0<0>:f      
(W)     add (1|M0)               r6.7<1>:f     r81.0<0;1,0>:f    r6.7<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r2.0<1>:f     r2.7<0;1,0>:f     r6.7<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r2.0<1>:d     r2.1<0;1,0>:d     r2.6<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r6.7<1>:d     r6.6<0;1,0>:d     -r2.0<0;1,0>:d   {I@1}
(W)     cmp (1|M0)    (ge)f0.1   r6.7<1>:ud    r6.7<0;1,0>:ud    r5.7<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r81.1<1>:d    r2.1<0;0>:d       r2.6<0;0>:d       -r6.7<0>:d       {I@1}
L824:
        join (16|M0)                         L840                                
L840:
(W)     mul (1|M0)               acc0.0<1>:d   r81.1<0;1,0>:d    r5.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r3.0<1>:d     r81.1<0;1,0>:d    r5.7<0;1,0>:d    {$1.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r6.6<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r81.0<1>:d    r6.6<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r81.1<0;1,0>:d    r6.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r81.1<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,$0.dst}
(W)     add (1|M0)               r6.7<1>:d     r6.6<0;1,0>:d     -r3.0<0;1,0>:d   {I@5}
(W)     add3 (1|M0)              r5.7<1>:d     r2.0<0;0>:d       r6.6<0;0>:d       -r3.0<0>:d       {I@2}
        mov (16|M0)              r12.0<1>:d    r1.0<1;1,0>:uw                  
(W)     shl (1|M0)               r81.2<1>:d    r5.7<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r5.7<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r81.2<0;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r81.0<0;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.1<0;0>:ud      r4.5<0>:ud       {I@2}
(W)     mov (1|M0)               r2.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@1}
// send: load inject[token * stride + stream].
(W)     send.ugm (1|M0)          r16      r2      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M8)              r9.0<1>:ud    r81.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r50.0<1>:ud   r10.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (16|M0)               r2.0<1>:d     r2.0<1;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r48.0<1>:ud   acc0.0<1;0>:ud    r2.0<1;0>:ud      r4.1<0>:ud       {I@1}
        addc (8|M8)              r51.0<1>:ud   r11.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r74.0<2>:d    r50.0<1;1,0>:d                  
        add3 (8|M8)              r49.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r4.1<0>:ud      
(W)     mul (1|M0)               acc0.0<1>:d   r81.1<0;1,0>:d    r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r7.0<1>:d     r81.1<0;1,0>:d    r5.6<0;1,0>:d   
        mov (8|M8)               r76.0<2>:d    r51.0<1;1,0>:d                   {I@5}
        addc (8|M0)              r2.0<1>:ud    r7.0<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r74.1<2>:d    r48.0<1;1,0>:d                  
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r7.0<0;1,0>:ud    r13.0<1;1,0>:ud  {AccWrEn}
        mov (8|M8)               r76.1<2>:d    r49.0<1;1,0>:d                  
        mov (8|M8)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r12.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@3}
        shl (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r52.0<1>:ud   r12.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (16|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r2.0<1>:ud    acc0.0<1;0>:ud    r10.0<1;0>:ud     r4.3<0>:ud       {I@1}
        addc (8|M8)              r53.0<1>:ud   r13.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r12.0<2>:d    r52.0<1;1,0>:d                  
        add3 (8|M8)              r3.0<1>:ud    acc0.0<1;0>:ud    r11.0<1;0>:ud     r4.3<0>:ud      
        mov (8|M8)               r14.0<2>:d    r53.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r12.1<2>:d    r2.0<1;1,0>:d                   
        mov (8|M8)               r14.1<2>:d    r3.0<1;1,0>:d                    {I@3}
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r8       r74     null:0  0x0            0x08200580           {$5} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r10      r12     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r14.0<1>:ud   r50.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted,$6.src}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r5.7<1>:f     r16.0<0;1,0>:f    -1.442695e+00:f               {$4.dst}
        add (8|M0)               r70.1<2>:ud   r12.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@1}
(W)     rndz (1|M0)              r7.0<1>:f     r5.7<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r5.7<1>:f     0xBF317200:f                              
        mov (8|M0)               r70.0<2>:d    r14.0<1;1,0>:d                  
(W)     mad (1|M0)               r7.2<1>:f     -r16.0<0;0>:f     r5.7<0;0>:f       r7.0<0>:f        {F@1}
(W)     mov (1|M0)               r5.7<1>:f     0xB5BFBE8E:f                              
        sync.nop                             null                             {Compacted,I@1}
// gate = 2 / (1 + exp(-inject)): the precise exp as two native exp2 halves, then the reciprocal (math.inv).
(W)     math.exp (1|M0)          r14.0<1>:f    r7.0<0;1,0>:f                    {$7}
(W)     mad (1|M0)               r5.7<1>:f     r7.2<0;0>:f       r5.7<0;0>:f       r7.0<0>:f        {F@1}
        addc (8|M8)              r15.0<1>:ud   r51.0<1;1,0>:ud   0x200:ud              {AccWrEn}
(W)     mul (1|M0)               r7.1<1>:f     r5.7<0;1,0>:f     1.442695e+00:f               {F@1}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r14.1<1>:f    r7.1<0;1,0>:f                    {$8}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mul (1|M0)               r5.7<1>:f     r14.0<0;1,0>:f    r14.1<0;1,0>:f   {$7.dst}
        add (8|M8)               r72.1<2>:ud   r12.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted,I@1}
(W)     add (1|M0)               r81.1<1>:f    r5.7<0;1,0>:f     1.0:f               {F@1}
(W)     mov (1|M0)               r5.7<1>:f     0x4F800000:f                               {Compacted}
(W)     and (1|M0)    (eq)f0.0   r16.2<1>:d    r81.1<0;1,0>:d    2139095040:d               {F@2}
        mov (8|M8)               r72.0<2>:d    r15.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r12      r70     null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r16.2<0;1,0>:ud   0x64000000:ud             
(W&f0.0) sel (1|M0)              r5.7<1>:f     r5.7<0;1,0>:f     1.0:f               {F@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:f     r16.0<0;1,0>:f    -105.0:f              
(W&~f1.0) sel (1|M0)             r16.1<1>:f    r5.7<0;1,0>:f     0x2F800000:f               {F@2}
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r81.1<0;1,0>:d    8388607:d               {F@1}
(W)     mul (1|M0)               r5.7<1>:f     r81.1<0;1,0>:f    r16.1<0;1,0>:f  
(W)     math.inv (1|M0)          r5.7<1>:f     r5.7<0;1,0>:f                    {@1,$10}
(W&~f1.0) cmp (1|M0)  (eq)f1.0   null<1>:d     r16.2<0;1,0>:d    0:w              
(W)     mul (1|M0)               r5.7<1>:f     r5.7<0;1,0>:f     2.0:f               {$10.dst}
(W)     mul (1|M0)               r16.1<1>:f    r5.7<0;1,0>:f     r16.1<0;1,0>:f   {F@1}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r5.7<1>:f     2.0:f                               {Compacted}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r5.7<0;1,0>:f     r81.1<0;1,0>:f   {A@1}
(W&~f0.1) sel (1|M0)             r5.7<1>:f     r16.1<0;1,0>:f    1.0:f              
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r16.0<0;1,0>:f    105.0:f              
(W&~f0.1) sel (1|M0)             r5.7<1>:f     r5.7<0;1,0>:f     2.0:f               {F@2}
(W&~f0.0) sel (1|M0)             r5.7<1>:f     r5.7<0;1,0>:f     0.0:f               {F@1}
        sync.allwr                           ($5,$6)                
        mad (16|M0)              r86.0<1>:f    r8.0<1;0>:f       r10.0<1;0>:f      r5.7<0>:f        {Compacted,F@1}
        addc (8|M0)              r10.0<1>:ud   r52.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r53.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        add (8|M0)               r18.1<2>:ud   r8.0<1;1,0>:ud    r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r20.1<2>:ud   r8.0<1;1,0>:ud    r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r20.0<2>:d    r11.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r50.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted}
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r16      r18     null:0  0x0            0x08200580           {A@2,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r51.0<1;1,0>:ud   0x400:ud              {AccWrEn}
        add (8|M0)               r66.1<2>:ud   r8.0<1;1,0>:ud    r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r52.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted,$11.src}
        add (8|M8)               r68.1<2>:ud   r8.0<1;1,0>:ud    r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r53.0<1;1,0>:ud   0x400:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r14.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r66.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r68.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r7.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r14.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@4}
        mov (8|M8)               r9.0<2>:d     r21.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r18      r66     null:0  0x0            0x08200580           {A@4,$12} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r20      r7      null:0  0x0            0x08200580           {A@1,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r10.0<1>:ud   r50.0<1;1,0>:ud   0x600:ud              {AccWrEn,Compacted,$13.src}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r51.0<1;1,0>:ud   0x600:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r8.0<1;1,0>:ud    r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r64.1<2>:ud   r8.0<1;1,0>:ud    r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r64.0<2>:d    r11.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r14      r62     null:0  0x0            0x08200580           {A@1,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              r78.0<1>:f    r12.0<1;0>:f      r16.0<1;0>:f      r5.7<0>:f        {Compacted,$9.dst}
        addc (8|M0)              r16.0<1>:ud   r52.0<1;1,0>:ud   0x600:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r53.0<1;1,0>:ud   0x600:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r12.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r16.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r12.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r9.0<2>:d     r17.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r12      r7      null:0  0x0            0x08200580           {A@1,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r10.0<1>:ud   r50.0<1;1,0>:ud   0x800:ud              {AccWrEn,Compacted,$15.src}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r51.0<1;1,0>:ud   0x800:ud              {AccWrEn}
        add (8|M0)               r58.1<2>:ud   r8.0<1;1,0>:ud    r48.0<1;1,0>:ud  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$13.dst}
        mad (16|M0)              r90.0<1>:f    r18.0<1;0>:f      r20.0<1;0>:f      r5.7<0>:f        {Compacted,$12.dst}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r52.0<1;1,0>:ud   0x800:ud              {AccWrEn,Compacted,F@1}
        add (8|M8)               r60.1<2>:ud   r8.0<1;1,0>:ud    r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r53.0<1;1,0>:ud   0x800:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r16.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r58.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r60.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r7.0<2>:d     r18.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r16.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@4}
        mov (8|M8)               r9.0<2>:d     r19.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r20      r58     null:0  0x0            0x08200580           {A@4,$0} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r16      r7      null:0  0x0            0x08200580           {A@1,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r10.0<1>:ud   r50.0<1;1,0>:ud   0xA00:ud              {AccWrEn,Compacted,$1.src}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r51.0<1;1,0>:ud   0xA00:ud              {AccWrEn}
        add (8|M0)               r54.1<2>:ud   r8.0<1;1,0>:ud    r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r54.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r56.1<2>:ud   r8.0<1;1,0>:ud    r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r56.0<2>:d    r11.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r18      r54     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$15.dst}
        mad (16|M0)              r84.0<1>:f    r14.0<1;0>:f      r12.0<1;0>:f      r5.7<0>:f        {Compacted,$14.dst}
        addc (8|M0)              r12.0<1>:ud   r52.0<1;1,0>:ud   0xA00:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r53.0<1;1,0>:ud   0xA00:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r14.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r14.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$1.dst}
        mad (16|M0)              r94.0<1>:f    r20.0<1;0>:f      r16.0<1;0>:f      r5.7<0>:f        {Compacted,$0.dst}
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r16      r7      null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r50.0<1;1,0>:ud   0xC00:ud              {AccWrEn,Compacted,$3.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r51.0<1;1,0>:ud   0xC00:ud              {AccWrEn}
        add (8|M0)               r39.1<2>:ud   r10.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r52.0<1;1,0>:ud   0xC00:ud              {AccWrEn,Compacted}
        mov (8|M0)               r39.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r53.0<1;1,0>:ud   0xC00:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r20.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r41.1<2>:ud   r10.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r41.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M8)               r9.1<2>:ud    r20.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@4}
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r14      r39     null:0  0x0            0x08200580           {A@3,$4} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r12      r7      null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r50.0<1;1,0>:ud   0xE00:ud              {AccWrEn,Compacted,$5.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r51.0<1;1,0>:ud   0xE00:ud              {AccWrEn}
        add (8|M0)               r35.1<2>:ud   r10.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r35.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r37.1<2>:ud   r10.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r37.0<2>:d    r9.0<1;1,0>:d                   
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r20      r35     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              r88.0<1>:f    r18.0<1;0>:f      r16.0<1;0>:f      r5.7<0>:f        {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (16|M0)              r98.0<1>:f    r14.0<1;0>:f      r12.0<1;0>:f      r5.7<0>:f        {Compacted,$4.dst}
        addc (8|M0)              r12.0<1>:ud   r52.0<1;1,0>:ud   0xE00:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r53.0<1;1,0>:ud   0xE00:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r14.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r14.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r16      r7      null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r50.0<1;1,0>:ud   0x1000:ud              {AccWrEn,$7.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r51.0<1;1,0>:ud   0x1000:ud              {AccWrEn}
        add (8|M0)               r31.1<2>:ud   r10.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r52.0<1;1,0>:ud   0x1000:ud              {AccWrEn}
        mov (8|M0)               r31.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r53.0<1;1,0>:ud   0x1000:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r18.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r33.1<2>:ud   r10.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r33.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M8)               r9.1<2>:ud    r18.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@4}
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r14      r31     null:0  0x0            0x08200580           {A@3,$8} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r12      r7      null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r50.0<1;1,0>:ud   0x1200:ud              {AccWrEn,$9.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r51.0<1;1,0>:ud   0x1200:ud              {AccWrEn}
        add (8|M0)               r27.1<2>:ud   r10.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r27.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r29.1<2>:ud   r10.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r29.0<2>:d    r9.0<1;1,0>:d                   
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r46      r27     null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$7.dst}
        mad (16|M0)              r92.0<1>:f    r20.0<1;0>:f      r16.0<1;0>:f      r5.7<0>:f        {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$9.dst}
        mad (16|M0)              r102.0<1>:f   r14.0<1;0>:f      r12.0<1;0>:f      r5.7<0>:f        {Compacted,$8.dst}
        addc (8|M0)              r12.0<1>:ud   r52.0<1;1,0>:ud   0x1200:ud              {AccWrEn,F@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r53.0<1;1,0>:ud   0x1200:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r14.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r14.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r44      r7      null:0  0x0            0x08200580           {A@1,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r50.0<1;1,0>:ud   0x1400:ud              {AccWrEn,$11.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r51.0<1;1,0>:ud   0x1400:ud              {AccWrEn}
        add (8|M0)               r23.1<2>:ud   r10.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r52.0<1;1,0>:ud   0x1400:ud              {AccWrEn}
        mov (8|M0)               r23.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r53.0<1;1,0>:ud   0x1400:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r14.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r25.1<2>:ud   r10.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r25.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M8)               r9.1<2>:ud    r14.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@4}
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r16      r23     null:0  0x0            0x08200580           {A@3,$12} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r12      r7      null:0  0x0            0x08200580           {A@1,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r50.0<1;1,0>:ud   0x1600:ud              {AccWrEn,$13.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r51.0<1;1,0>:ud   0x1600:ud              {AccWrEn}
        add (8|M0)               r19.1<2>:ud   r10.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r19.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r21.1<2>:ud   r10.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r21.0<2>:d    r9.0<1;1,0>:d                   
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r104     r19     null:0  0x0            0x08200580           {A@1,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              r96.0<1>:f    r46.0<1;0>:f      r44.0<1;0>:f      r5.7<0>:f        {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        mad (16|M0)              r108.0<1>:f   r16.0<1;0>:f      r12.0<1;0>:f      r5.7<0>:f        {Compacted,$12.dst}
        addc (8|M0)              r12.0<1>:ud   r52.0<1;1,0>:ud   0x1600:ud              {AccWrEn,F@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r53.0<1;1,0>:ud   0x1600:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r14.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r14.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r100     r7      null:0  0x0            0x08200580           {A@1,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r50.0<1;1,0>:ud   0x1800:ud              {AccWrEn,$15.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r51.0<1;1,0>:ud   0x1800:ud              {AccWrEn}
        add (8|M0)               r15.1<2>:ud   r10.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r44.0<1>:ud   r52.0<1;1,0>:ud   0x1800:ud              {AccWrEn}
        mov (8|M0)               r15.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r45.0<1>:ud   r53.0<1;1,0>:ud   0x1800:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r12.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r17.1<2>:ud   r10.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r44.0<1;1,0>:d                  
        mov (8|M8)               r17.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M8)               r9.1<2>:ud    r12.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@4}
        mov (8|M8)               r9.0<2>:d     r45.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r82      r15     null:0  0x0            0x08200580           {A@3,$0} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r46      r7      null:0  0x0            0x08200580           {A@1,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r44.0<1>:ud   r50.0<1;1,0>:ud   0x1A00:ud              {AccWrEn}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$1.src}
        addc (8|M8)              r45.0<1>:ud   r51.0<1;1,0>:ud   0x1A00:ud              {AccWrEn}
        add (8|M0)               r11.1<2>:ud   r8.0<1;1,0>:ud    r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r44.0<1;1,0>:d                  
        add (8|M8)               r13.1<2>:ud   r8.0<1;1,0>:ud    r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r13.0<2>:d    r45.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r118     r11     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$15.dst}
        mad (16|M0)              r100.0<1>:f   r104.0<1;0>:f     r100.0<1;0>:f     r5.7<0>:f        {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        mad (16|M0)              r110.0<1>:f   r82.0<1;0>:f      r46.0<1;0>:f      r5.7<0>:f        {Compacted,$0.dst}
        addc (8|M0)              r46.0<1>:ud   r52.0<1;1,0>:ud   0x1A00:ud              {AccWrEn,F@1}
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r47.0<1>:ud   r53.0<1;1,0>:ud   0x1A00:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r44.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r46.0<1;1,0>:d                  
        addc (8|M0)              r46.0<1>:ud   r50.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
        add (8|M8)               r9.1<2>:ud    r44.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M8)               r9.0<2>:d     r47.0<1;1,0>:d                  
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r47.0<1>:ud   r51.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r106     r7      null:0  0x0            0x08200580           {A@3,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r7.1<2>:ud    r44.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r104.0<1>:ud  r52.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
        add (8|M8)               r9.1<2>:ud    r44.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r105.0<1>:ud  r53.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
        add (8|M0)               r43.1<2>:ud   r82.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r43.0<2>:d    r104.0<1;1,0>:d                 
        addc (8|M0)              r104.0<1>:ud  r50.0<1;1,0>:ud   0x1E00:ud              {AccWrEn}
        mov (8|M0)               r7.0<2>:d     r46.0<1;1,0>:d                  
        add (8|M8)               r45.1<2>:ud   r82.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@4}
        mov (8|M8)               r45.0<2>:d    r105.0<1;1,0>:d                 
        mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r105.0<1>:ud  r51.0<1;1,0>:ud   0x1E00:ud              {AccWrEn}
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r112     r43     null:0  0x0            0x08200580           {A@3,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r43.1<2>:ud   r82.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r43.0<2>:d    r104.0<1;1,0>:d                 
        addc (8|M0)              r104.0<1>:ud  r52.0<1;1,0>:ud   0x1E00:ud              {AccWrEn}
        add (8|M8)               r45.1<2>:ud   r50.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M8)               r45.0<2>:d    r105.0<1;1,0>:d                 
        mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r105.0<1>:ud  r53.0<1;1,0>:ud   0x1E00:ud              {AccWrEn}
        mov (8|M8)               r9.0<2>:d     r47.0<1;1,0>:d                  
        mov (8|M8)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r47.1<2>:ud   r82.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@4}
        add (8|M8)               r49.1<2>:ud   r52.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r47.0<2>:d    r104.0<1;1,0>:d                 
        mov (8|M8)               r49.0<2>:d    r105.0<1;1,0>:d                 
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r114     r43     null:0  0x0            0x08200580           {$5} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r116     r7      null:0  0x0            0x08200580           {$6} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r2       r47     null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r74     r86:2   0x0            0x08000584           {$8} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r70     r78:2   0x0            0x08000584           {$9} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r66     r90:2   0x0            0x08000584           {$10} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r62     r84:2   0x0            0x08000584           {$11} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r58     r94:2   0x0            0x08000584           {$12} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r54     r88:2   0x0            0x08000584           {$13} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              r106.0<1>:f   r118.0<1;0>:f     r106.0<1;0>:f     r5.7<0>:f        {Compacted,$2.dst}
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r39     r98:2   0x0            0x08000584           {$14} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r35     r92:2   0x0            0x08000584           {$15} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r31     r102:2  0x0            0x08000584           {$0} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r27     r96:2   0x0            0x08000584           {$1} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r23     r108:2  0x0            0x08000584           {$2} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r19     r100:2  0x0            0x08000584           {$3} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r15     r110:2  0x0            0x08000584           {$8} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r11     r106:2  0x0            0x08000584           {A@1,$9} // wr:4+2, rd:0; store.ugm.d32.a64
(W)     mul (1|M0)               acc0.0<1>:d   r6.7<0;1,0>:d     r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r6.0<1>:d     r6.7<0;1,0>:d     r5.6<0;1,0>:d   
(W)     shr (1|M0)               r6.7<1>:ud    r6.0<0;1,0>:ud    30:w               {I@1}
        sync.nop                             null                             {Compacted,$6.dst}
        mad (16|M0)              r112.0<1>:f   r116.0<1;0>:f     r112.0<1;0>:f     r5.7<0>:f        {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (16|M0)              r2.0<1>:f     r114.0<1;0>:f     r2.0<1;0>:f       r5.7<0>:f        {Compacted,$5.dst}
(W)     mov (1|M0)               r5.7<1>:f     0.0:f                               {Compacted}
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r7      r112:2  0x0            0x08000584           {A@3,$4} // wr:4+2, rd:0; store.ugm.d32.a64
        mad (16|M0)              acc0.0<1>:f   r5.7<0;0>:f       r86.0<1;0>:f      r86.0<1>:f       {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r90.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r84.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r94.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r88.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r98.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r92.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r102.0<1>:f     
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:f      r96.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r108.0<1;0>:f     r108.0<1>:f     
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r100.0<1>:f     
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:f     r110.0<1>:f     
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r106.0<1>:f     
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r112.0<1;0>:f     r112.0<1>:f     
(W)     mov (16|M0)              r8.0<1>:f     0.0:f                               {Compacted,$4.src}
        mad (16|M0)              r8.0<1>:f     acc0.0<1;0>:f     r2.0<1;0>:f       r2.0<1>:f       
(W)     add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r5.7<1>:d     r6.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (4|M0)               r4.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     addc (1|M0)              r7.0<1>:ud    r5.7<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (4|M0)               r4.0<1>:f     r8.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                               {A@1}
(W)     add3 (1|M0)              r6.7<1>:ud    r6.0<0;0>:ud      r6.7<0;0>:ud      r4.7<0>:ud       {I@2}
(W)     add (1|M0)               r8.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f   
(W)     add (8|M0)               r4.8<1>:w     r4.0<1;1,0>:w     8:w               {A@1}
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r43     r2:2    0x0            0x08000584           {$5} // wr:4+2, rd:0; store.ugm.d32.a64
        cmp (16|M0)   (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     0:w               {I@1}
// The squares summed in order and over the subgroup; its first lane stores the sum.
(~f1.1) goto (16|M0)                         L6312                  L6312                
L6280:
(W)     shl (1|M0)               r4.0<1>:d     r80.8<0;1,0>:ub   2:w              
// send: store the subgroup's sum into partial[subgroup] (SLM).
(W)     send.slm (1|M0)          null     r4      r8:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6312:
        join (16|M0)                         L6328                                
L6328:
        sync.nop                             null                             {Compacted,$6.src}
// send: SLM fence, then the barrier: every partial lands before the total.
(W)     send.slm (1|M0)          r4       r80     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r4.0<1;1,0>:ud                   {$7.dst}
(W)     mov (1|M0)               r4.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r4.10<1>:ub   r80.11<0;1,0>:ub                 {F@1}
// send: signal the barrier.
(W)     send.gtwy (1|M0)         null     r4      null:0  0x0            0x02000004           {A@1,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mul (1|M0)               acc0.0<1>:d   r6.4<0;1,0>:d     r6.6<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:d     r6.4<0;1,0>:d     r6.3<0;1,0>:d    {$10.src}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.10<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r4.0<1>:d     r4.0<0;1,0>:d     r6.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r4.0<0;1,0>:d     15:w               {Compacted,I@1}
(W)     shr (1|M0)               r4.4<1>:ud    r5.7<0;1,0>:ud    4:w               {I@1}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r4.4<0;1,0>:d     0:w               {I@1}
// total = partial[0] + ... + partial[7], in order.
(~f1.0) goto (16|M0)                         L6552                  L6552                
L6528:
(W)     mov (1|M0)               r4.3<1>:f     0.0:f                               {Compacted}
        goto (16|M0)                         L6552                  L6688                
L6552:
        join (16|M0)                         L6688                                
L6568:
(W)     mov (1|M0)               r4.1<1>:d     0:w                              
(W)     mov (1|M0)               r4.2<1>:f     0.0:f                               {Compacted}
L6592:
(W)     shl (1|M0)               r8.0<1>:d     r4.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r4.1<1>:d     r4.1<0;1,0>:d     1:w               {Compacted}
// send: load partial[s] (uniform).
(W)     send.slm (1|M0)          r4       r8      null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r4.1<0;1,0>:ud    r4.4<0;1,0>:ud   {$4.dst}
(W)     add (1|M0)               r4.2<1>:f     r4.2<0;1,0>:f     r4.0<0;1,0>:f   
(W)     mov (1|M0)               r4.3<1>:f     r4.2<0;1,0>:f                    {F@1}
(f0.1)  goto.b (16|M0)                       L6688                  L6592                
L6688:
        join (16|M0)                         L6704                                
L6704:
(W)     mov (1|M0)               r4.0<1>:f     r5.6<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                              {F@1}
(W)     and (1|M0)    (eq)f1.1   r4.2<1>:d     r4.0<0;1,0>:d     2139095040:d              
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     8388607:d              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r4.2<0;1,0>:ud    0x64000000:ud              {I@2}
(W&f1.1) sel (1|M0)              r4.1<1>:f     r5.6<0;1,0>:f     1.0:f              
(W&~f0.0) cmp (1|M0)  (eq)f0.0   null<1>:d     r4.2<0;1,0>:d     0:w              
(W&~f0.1) sel (1|M0)             r4.1<1>:f     r4.1<0;1,0>:f     0x2F800000:f               {F@1}
(W)     mul (1|M0)               r5.6<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {F@1}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// r = rsqrt(total / width + epsilon): the division as a reciprocal-based divide, then the native rsqrt.
(W)     math.inv (1|M0)          r5.6<1>:f     r5.6<0;1,0>:f                    {$6}
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r4.3<0;1,0>:f     r4.0<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r5.6<1>:f     r5.6<0;1,0>:f     r4.3<0;1,0>:f    {$6.dst}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(W)     mul (1|M0)               r4.1<1>:f     r5.6<0;1,0>:f     r4.1<0;1,0>:f    {F@1}
(W&~f1.1) sel (1|M0)             r5.6<1>:f     r4.1<0;1,0>:f     1.0:f               {F@1}
(W)     add (1|M0)               r5.6<1>:f     r5.6<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(W)     math.rsqt (1|M0)         r6.0<1>:f     r5.6<0;1,0>:f                    {@1,$7}
// Lane 0 stores norms[row].
(~f0.0) goto (16|M0)                         L7096                  L7096                
L7000:
(W)     shl (1|M0)               r5.6<1>:d     r6.6<0;1,0>:d     2:w               {$7.dst}
(W)     shr (1|M0)               r4.1<1>:ud    r6.6<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r5.6<0;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r4.1<2>:ud    r4.0<0;0>:ud      r4.1<0;0>:ud      r5.5<0>:ud       {I@1}
(W)     mov (1|M0)               r4.0<2>:f     r8.0<0;1,0>:f                    {Compacted,I@1}
// send: store norms[row].
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7096:
        join (16|M0)                         L7112                                
// Pairs: for j = 0, 2, ..., 14, the shuffled neighbour value, the pair index (lane - odd + (j + odd) * 128) / 2,
// value = x * r * w[pair], its FP16 rounding into a word, and with flags bit 1 the rounding errors.
L7112:
(W)     shr (1|M0)               r5.4<1>:ud    r81.0<0;1,0>:ud   1:w              
(W)     and (1|M0)               r7.3<1>:d     r6.2<0;1,0>:d     2:w               {$7.dst}
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r4.1<1>:d     r5.4<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r4.2<1>:ud    r5.4<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$3.src}
(W)     addc (1|M0)              r19.0<1>:ud   r4.1<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r7.3<0;1,0>:d     0:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r18.0<1>:ud   r4.1<0;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,$8.src}
(W)     add3 (1|M0)              r7.2<1>:ud    r4.0<0;0>:ud      r4.2<0;0>:ud      r5.1<0>:ud       {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r7.1<1>:ud    r5.0<0;0>:ud      r4.2<0;0>:ud      r5.3<0>:ud       {I@1}
        mov (16|M0)              r4.0<1>:d     r1.0<1;1,0>:uw                  
        sync.nop                             null                             {Compacted,$9.src}
        and (16|M0)   (eq)f0.0   r12.0<1>:d    r4.0<1;1,0>:d     1:w               {Compacted,I@1}
(f0.0)  sel (16|M0)              r8.0<1>:f     r78.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        shl (16|M0)              r16.0<1>:d    r12.0<1;1,0>:d    7:w               {Compacted,I@1}
(W)     mov (8|M0)               r10.0<2>:ud   r8.1<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r10.1<2>:ud   r8.0<2;1,0>:ud                  
        add (16|M0)              r8.0<1>:d     r16.0<1;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@3}
        shr (16|M0)              r20.0<1>:ud   r8.0<1;1,0>:ud    1:w               {I@1}
        sync.nop                             null                             {Compacted,$2.src}
        shl (16|M0)              r22.0<1>:d    r20.0<1;1,0>:d    3:w               {Compacted,I@1}
(f0.0)  sel (16|M0)              r12.0<1>:f    r86.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
(f0.0)  sel (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        addc (8|M0)              r10.0<1>:ud   r7.0<0;1,0>:ud    r22.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        mul (16|M0)              r26.0<1>:f    acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,$1.src}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r7.0<0;1,0>:ud    r23.0<1;1,0>:ud  {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   r12.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted}
        add (8|M0)               r12.1<2>:ud   r8.0<1;1,0>:ud    r6.7<0;1,0>:ud   {A@1}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r14.1<2>:ud   r8.0<1;1,0>:ud    r6.7<0;1,0>:ud   {I@2}
        mov (8|M8)               r14.0<2>:d    r11.0<1;1,0>:d                  
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r8       r12     null:0  0x0            0x08401580           {A@1,$6} // wr:4+0, rd:4; load.ugm.d32x2.a64
        shl (16|M0)              r12.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,$6.src}
        addc (8|M0)              r20.0<1>:ud   r19.0<0;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r19.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn}
        mul (16|M0)              r24.0<1>:f    acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$6.dst}
        mul (16|M0)              r22.0<1>:f    r26.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r15.0<1>:hf   r24.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r15.8<1>:hf   r25.0<1;1,0>:f                  
        add (8|M0)               r8.1<2>:ud    r14.0<1;1,0>:ud   r7.2<0;1,0>:ud   {I@2}
        mov (8|M0)               r26.0<1>:hf   r22.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r26.8<1>:hf   r23.0<1;1,0>:f                  
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r28.0<2>:uw   r15.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r8.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r10.1<2>:ud   r14.0<1;1,0>:ud   r7.2<0;1,0>:ud   {I@3}
        mov (16|M0)              r28.1<2>:uw   r26.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r10.0<2>:d    r21.0<1;1,0>:d                  
// send: store the pair's FP16 word into words.
        send.ugm (16|M0)         null     r8      r28:2   0x0            0x08000584           {A@1,$7} // wr:4+2, rd:0; store.ugm.d32.a64
// Without flags bit 1, skip the errors.
(f1.0)  goto (16|M0)                         L8064                  L8064                
L7816:
        mov (8|M0)               r8.0<1>:f     r15.0<1;1,0>:hf                  {$7.src}
        mov (8|M8)               r9.0<1>:f     r15.8<1;1,0>:hf                 
        mov (8|M0)               r10.0<1>:f    r26.0<1;1,0>:hf                 
        mov (8|M8)               r11.0<1>:f    r26.8<1;1,0>:hf                 
        addc (8|M0)              r20.0<1>:ud   r18.0<0;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (16|M0)              acc2.0<1>:f   r24.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        add (16|M0)              r10.0<1>:f    r22.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r18.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn}
        mov (16|M0)              r22.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r8.0<2>:hf    r10.0<1;1,0>:f                   {F@2}
        mov (16|M0)              r22.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        add (8|M8)               r10.1<2>:ud   r12.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@2}
        add (8|M0)               r8.1<2>:ud    r14.0<1;1,0>:ud   r7.1<0;1,0>:ud  
        mov (8|M8)               r10.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r8.0<2>:d     r20.0<1;1,0>:d                  
// send: flags bit 1: store the pair's FP16 rounding errors into low.
        send.ugm (16|M0)         null     r8      r22:2   0x0            0x08000584           {A@1,$1} // wr:4+2, rd:0; store.ugm.d32.a64
L8064:
        join (16|M0)                         L8080                                
L8080:
        sync.nop                             null                             {Compacted,$1.src}
(f0.0)  sel (16|M0)              r8.0<1>:f     r84.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$7.src}
(W)     mov (8|M0)               r10.0<2>:ud   r8.1<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r10.1<2>:ud   r8.0<2;1,0>:ud                  
        or (16|M0)               r8.0<1>:d     r16.0<1;1,0>:d    256:w               {Compacted}
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        shr (16|M0)              r20.0<1>:ud   r8.0<1;1,0>:ud    1:w               {I@1}
        shl (16|M0)              r22.0<1>:d    r20.0<1;1,0>:d    3:w               {Compacted,I@1}
(f0.0)  sel (16|M0)              r12.0<1>:f    r90.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
(f0.0)  sel (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted}
        addc (8|M0)              r10.0<1>:ud   r7.0<0;1,0>:ud    r22.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        mul (16|M0)              r26.0<1>:f    acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r7.0<0;1,0>:ud    r23.0<1;1,0>:ud  {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   r12.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted}
        add (8|M0)               r12.1<2>:ud   r8.0<1;1,0>:ud    r6.7<0;1,0>:ud   {A@1}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r14.1<2>:ud   r8.0<1;1,0>:ud    r6.7<0;1,0>:ud   {I@2}
        mov (8|M8)               r14.0<2>:d    r11.0<1;1,0>:d                  
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r8       r12     null:0  0x0            0x08401580           {A@1,$2} // wr:4+0, rd:4; load.ugm.d32x2.a64
        shl (16|M0)              r14.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,$2.src}
        addc (8|M0)              r20.0<1>:ud   r19.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r19.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        mul (16|M0)              r24.0<1>:f    acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$2.dst}
        mul (16|M0)              r22.0<1>:f    r26.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r13.0<1>:hf   r24.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r13.8<1>:hf   r25.0<1;1,0>:f                  
        add (8|M0)               r8.1<2>:ud    r12.0<1;1,0>:ud   r7.2<0;1,0>:ud   {I@2}
        mov (8|M0)               r26.0<1>:hf   r22.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r26.8<1>:hf   r23.0<1;1,0>:f                  
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r28.0<2>:uw   r13.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r8.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r10.1<2>:ud   r12.0<1;1,0>:ud   r7.2<0;1,0>:ud   {I@3}
        mov (16|M0)              r28.1<2>:uw   r26.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r10.0<2>:d    r21.0<1;1,0>:d                  
// send: store the pair's FP16 word into words.
        send.ugm (16|M0)         null     r8      r28:2   0x0            0x08000584           {A@1,$3} // wr:4+2, rd:0; store.ugm.d32.a64
// Without flags bit 1, skip the errors.
(f1.0)  goto (16|M0)                         L8824                  L8824                
L8576:
        mov (8|M0)               r8.0<1>:f     r13.0<1;1,0>:hf                  {$3.src}
        mov (8|M8)               r9.0<1>:f     r13.8<1;1,0>:hf                 
        mov (8|M0)               r10.0<1>:f    r26.0<1;1,0>:hf                 
        mov (8|M8)               r11.0<1>:f    r26.8<1;1,0>:hf                 
        addc (8|M0)              r20.0<1>:ud   r18.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (16|M0)              acc2.0<1>:f   r24.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        add (16|M0)              r10.0<1>:f    r22.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r22.0<2>:hf   acc2.0<1;1,0>:f                 
        addc (8|M8)              r21.0<1>:ud   r18.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        mov (16|M0)              r8.0<2>:hf    r10.0<1;1,0>:f                   {F@2}
        mov (16|M0)              r22.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        add (8|M0)               r8.1<2>:ud    r12.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@3}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r10.1<2>:ud   r12.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r10.0<2>:d    r21.0<1;1,0>:d                  
// send: flags bit 1: store the pair's FP16 rounding errors into low.
        send.ugm (16|M0)         null     r8      r22:2   0x0            0x08000584           {A@1,$4} // wr:4+2, rd:0; store.ugm.d32.a64
L8824:
        join (16|M0)                         L8840                                
L8840:
        sync.nop                             null                             {Compacted,$4.src}
(f0.0)  sel (16|M0)              r8.0<1>:f     r88.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$3.src}
(W)     mov (8|M0)               r10.0<2>:ud   r8.1<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r10.1<2>:ud   r8.0<2;1,0>:ud                  
        or (16|M0)               r8.0<1>:d     r16.0<1;1,0>:d    512:w               {Compacted}
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        sync.nop                             null                             {Compacted,$0.src}
        shr (16|M0)              r30.0<1>:ud   r8.0<1;1,0>:ud    1:w               {I@1}
        shl (16|M0)              r20.0<1>:d    r30.0<1;1,0>:d    3:w               {Compacted,I@1}
(f0.0)  sel (16|M0)              r12.0<1>:f    r94.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
(f0.0)  sel (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted}
        addc (8|M0)              r10.0<1>:ud   r7.0<0;1,0>:ud    r20.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        mul (16|M0)              r22.0<1>:f    acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r7.0<0;1,0>:ud    r21.0<1;1,0>:ud  {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   r12.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted}
        add (8|M0)               r12.1<2>:ud   r8.0<1;1,0>:ud    r6.7<0;1,0>:ud   {A@1}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r14.1<2>:ud   r8.0<1;1,0>:ud    r6.7<0;1,0>:ud   {I@2}
        mov (8|M8)               r14.0<2>:d    r11.0<1;1,0>:d                  
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r8       r12     null:0  0x0            0x08401580           {A@1,$6} // wr:4+0, rd:4; load.ugm.d32x2.a64
        shl (16|M0)              r14.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted,$6.src}
        addc (8|M0)              r20.0<1>:ud   r19.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r19.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        mul (16|M0)              r24.0<1>:f    acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$6.dst}
        mul (16|M0)              r22.0<1>:f    r22.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r13.0<1>:hf   r24.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r13.8<1>:hf   r25.0<1;1,0>:f                  
        add (8|M0)               r8.1<2>:ud    r12.0<1;1,0>:ud   r7.2<0;1,0>:ud   {I@2}
        mov (8|M0)               r26.0<1>:hf   r22.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r26.8<1>:hf   r23.0<1;1,0>:f                  
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r28.0<2>:uw   r13.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r8.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r10.1<2>:ud   r12.0<1;1,0>:ud   r7.2<0;1,0>:ud   {I@3}
        mov (16|M0)              r28.1<2>:uw   r26.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r10.0<2>:d    r21.0<1;1,0>:d                  
// send: store the pair's FP16 word into words.
        send.ugm (16|M0)         null     r8      r28:2   0x0            0x08000584           {A@1,$7} // wr:4+2, rd:0; store.ugm.d32.a64
// Without flags bit 1, skip the errors.
(f1.0)  goto (16|M0)                         L9592                  L9592                
L9344:
        mov (8|M0)               r8.0<1>:f     r13.0<1;1,0>:hf                  {$7.src}
        mov (8|M8)               r9.0<1>:f     r13.8<1;1,0>:hf                 
        mov (8|M0)               r10.0<1>:f    r26.0<1;1,0>:hf                 
        mov (8|M8)               r11.0<1>:f    r26.8<1;1,0>:hf                 
        add (16|M0)              r8.0<1>:f     r24.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r22.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@2}
        addc (8|M0)              r20.0<1>:ud   r18.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (16|M0)              r22.0<2>:hf   r8.0<1;1,0>:f                    {F@2}
        mov (16|M0)              r8.0<2>:hf    acc2.0<1;1,0>:f                 
        mov (16|M0)              r22.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r18.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r9.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r8.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r11.0<2>:d    r21.0<1;1,0>:d                  
// send: flags bit 1: store the pair's FP16 rounding errors into low.
        send.ugm (16|M0)         null     r9      r22:2   0x0            0x08000584           {A@1,$1} // wr:4+2, rd:0; store.ugm.d32.a64
L9592:
        join (16|M0)                         L9608                                
L9608:
        sync.nop                             null                             {Compacted,$1.src}
(f0.0)  sel (16|M0)              r8.0<1>:f     r92.0<1;1,0>:f    r98.0<1;1,0>:f   {Compacted,$7.src}
(W)     mov (8|M0)               r10.0<2>:ud   r8.1<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r10.1<2>:ud   r8.0<2;1,0>:ud                  
        or (16|M0)               r8.0<1>:d     r16.0<1;1,0>:d    768:w               {Compacted}
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        shr (16|M0)              r30.0<1>:ud   r8.0<1;1,0>:ud    1:w               {I@1}
        shl (16|M0)              r20.0<1>:d    r30.0<1;1,0>:d    3:w               {Compacted,I@1}
(f0.0)  sel (16|M0)              r8.0<1>:f     r10.0<1;1,0>:f    r92.0<1;1,0>:f   {Compacted}
        addc (8|M0)              r14.0<1>:ud   r7.0<0;1,0>:ud    r20.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mul (16|M0)              r26.0<1>:f    r8.0<1;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r15.0<1>:ud   r7.0<0;1,0>:ud    r21.0<1;1,0>:ud  {AccWrEn}
(f0.0)  sel (16|M0)              acc2.0<1>:f   r98.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r6.7<0;1,0>:ud   {A@1}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (16|M0)              acc0.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,A@1}
        mov (8|M0)               r9.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r8.0<1;1,0>:ud    r6.7<0;1,0>:ud  
        mov (8|M8)               r11.0<2>:d    r15.0<1;1,0>:d                  
        shl (16|M0)              r14.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted}
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r20      r9      null:0  0x0            0x08401580           {A@2,$2} // wr:4+0, rd:4; load.ugm.d32x2.a64
        mul (16|M0)              r24.0<1>:f    acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,$2.dst}
        addc (8|M0)              r20.0<1>:ud   r19.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        mul (16|M0)              r22.0<1>:f    r26.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r19.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r13.0<1>:hf   r24.0<1;1,0>:f                  
        mov (8|M8)               r13.8<1>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               r26.0<1>:hf   r22.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r26.8<1>:hf   r23.0<1;1,0>:f                  
        add (8|M0)               r8.1<2>:ud    r12.0<1;1,0>:ud   r7.2<0;1,0>:ud   {I@2}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r28.0<2>:uw   r13.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r8.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r10.1<2>:ud   r12.0<1;1,0>:ud   r7.2<0;1,0>:ud   {I@3}
        mov (16|M0)              r28.1<2>:uw   r26.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r10.0<2>:d    r21.0<1;1,0>:d                  
// send: store the pair's FP16 word into words.
        send.ugm (16|M0)         null     r8      r28:2   0x0            0x08000584           {A@1,$3} // wr:4+2, rd:0; store.ugm.d32.a64
// Without flags bit 1, skip the errors.
(f1.0)  goto (16|M0)                         L10352                  L10352                
L10104:
        mov (8|M0)               r8.0<1>:f     r13.0<1;1,0>:hf                  {$3.src}
        mov (8|M8)               r9.0<1>:f     r13.8<1;1,0>:hf                 
        mov (8|M0)               r10.0<1>:f    r26.0<1;1,0>:hf                 
        mov (8|M8)               r11.0<1>:f    r26.8<1;1,0>:hf                 
        add (16|M0)              r8.0<1>:f     r24.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r22.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@2}
        addc (8|M0)              r20.0<1>:ud   r18.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (16|M0)              r22.0<2>:hf   r8.0<1;1,0>:f                    {F@2}
        mov (16|M0)              r8.0<2>:hf    acc2.0<1;1,0>:f                 
        mov (16|M0)              r22.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r18.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r9.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r8.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r11.0<2>:d    r21.0<1;1,0>:d                  
// send: flags bit 1: store the pair's FP16 rounding errors into low.
        send.ugm (16|M0)         null     r9      r22:2   0x0            0x08000584           {A@1,$4} // wr:4+2, rd:0; store.ugm.d32.a64
L10352:
        join (16|M0)                         L10368                                
L10368:
        sync.nop                             null                             {Compacted,$4.src}
(f0.0)  sel (16|M0)              r8.0<1>:f     r96.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,$3.src}
(W)     mov (8|M0)               r10.0<2>:ud   r8.1<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r10.1<2>:ud   r8.0<2;1,0>:ud                  
        or (16|M0)               r8.0<1>:d     r16.0<1;1,0>:d    1024:w               {Compacted}
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        shr (16|M0)              r30.0<1>:ud   r8.0<1;1,0>:ud    1:w               {I@1}
        shl (16|M0)              r20.0<1>:d    r30.0<1;1,0>:d    3:w               {Compacted,I@1}
(f0.0)  sel (16|M0)              r8.0<1>:f     r10.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted}
        addc (8|M0)              r14.0<1>:ud   r7.0<0;1,0>:ud    r20.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mul (16|M0)              r26.0<1>:f    r8.0<1;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r15.0<1>:ud   r7.0<0;1,0>:ud    r21.0<1;1,0>:ud  {AccWrEn}
(f0.0)  sel (16|M0)              acc2.0<1>:f   r102.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r6.7<0;1,0>:ud   {A@1}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (16|M0)              acc0.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,A@1}
        mov (8|M0)               r9.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r8.0<1;1,0>:ud    r6.7<0;1,0>:ud  
        mov (8|M8)               r11.0<2>:d    r15.0<1;1,0>:d                  
        shl (16|M0)              r14.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted}
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r20      r9      null:0  0x0            0x08401580           {A@2,$6} // wr:4+0, rd:4; load.ugm.d32x2.a64
        mul (16|M0)              r24.0<1>:f    acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,$6.dst}
        addc (8|M0)              r20.0<1>:ud   r19.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        mul (16|M0)              r22.0<1>:f    r26.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r19.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r13.0<1>:hf   r24.0<1;1,0>:f                  
        mov (8|M8)               r13.8<1>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               r26.0<1>:hf   r22.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r26.8<1>:hf   r23.0<1;1,0>:f                  
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r7.2<0;1,0>:ud   {I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r28.0<2>:uw   r13.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r9.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r8.0<1;1,0>:ud    r7.2<0;1,0>:ud   {I@3}
        mov (16|M0)              r28.1<2>:uw   r26.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r11.0<2>:d    r21.0<1;1,0>:d                  
// send: store the pair's FP16 word into words.
        send.ugm (16|M0)         null     r9      r28:2   0x0            0x08000584           {A@1,$7} // wr:4+2, rd:0; store.ugm.d32.a64
// Without flags bit 1, skip the errors.
(f1.0)  goto (16|M0)                         L11112                  L11112                
L10864:
        mov (8|M0)               r8.0<1>:f     r13.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r13.8<1;1,0>:hf                  {$7.src}
        mov (8|M0)               r10.0<1>:f    r26.0<1;1,0>:hf                 
        mov (8|M8)               r11.0<1>:f    r26.8<1;1,0>:hf                 
        add (16|M0)              r8.0<1>:f     r24.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r22.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@2}
        addc (8|M0)              r20.0<1>:ud   r18.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (16|M0)              r22.0<2>:hf   r8.0<1;1,0>:f                    {F@2}
        mov (16|M0)              r8.0<2>:hf    acc2.0<1;1,0>:f                 
        mov (16|M0)              r22.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r18.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r9.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r8.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r11.0<2>:d    r21.0<1;1,0>:d                  
// send: flags bit 1: store the pair's FP16 rounding errors into low.
        send.ugm (16|M0)         null     r9      r22:2   0x0            0x08000584           {A@1,$0} // wr:4+2, rd:0; store.ugm.d32.a64
L11112:
        join (16|M0)                         L11128                                
L11128:
        sync.nop                             null                             {Compacted,$0.src}
(f0.0)  sel (16|M0)              r8.0<1>:f     r100.0<1;1,0>:f   r108.0<1;1,0>:f  {Compacted,$7.src}
(W)     mov (8|M0)               r10.0<2>:ud   r8.1<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r10.1<2>:ud   r8.0<2;1,0>:ud                  
        or (16|M0)               r8.0<1>:d     r16.0<1;1,0>:d    1280:w               {Compacted}
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        shr (16|M0)              r30.0<1>:ud   r8.0<1;1,0>:ud    1:w               {I@1}
        shl (16|M0)              r20.0<1>:d    r30.0<1;1,0>:d    3:w               {Compacted,I@1}
(f0.0)  sel (16|M0)              r8.0<1>:f     r10.0<1;1,0>:f    r100.0<1;1,0>:f  {Compacted}
        addc (8|M0)              r14.0<1>:ud   r7.0<0;1,0>:ud    r20.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mul (16|M0)              r26.0<1>:f    r8.0<1;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r15.0<1>:ud   r7.0<0;1,0>:ud    r21.0<1;1,0>:ud  {AccWrEn}
(f0.0)  sel (16|M0)              acc2.0<1>:f   r108.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r6.7<0;1,0>:ud   {A@1}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (16|M0)              acc0.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,A@1}
        mov (8|M0)               r9.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r8.0<1;1,0>:ud    r6.7<0;1,0>:ud  
        mov (8|M8)               r11.0<2>:d    r15.0<1;1,0>:d                  
        shl (16|M0)              r14.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted}
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r20      r9      null:0  0x0            0x08401580           {A@2,$1} // wr:4+0, rd:4; load.ugm.d32x2.a64
        mul (16|M0)              r24.0<1>:f    acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,$1.dst}
        addc (8|M0)              r20.0<1>:ud   r19.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        mul (16|M0)              r22.0<1>:f    r26.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r19.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r13.0<1>:hf   r24.0<1;1,0>:f                  
        mov (8|M8)               r13.8<1>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               r26.0<1>:hf   r22.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r26.8<1>:hf   r23.0<1;1,0>:f                  
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r7.2<0;1,0>:ud   {I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r28.0<2>:uw   r13.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r9.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r8.0<1;1,0>:ud    r7.2<0;1,0>:ud   {I@3}
        mov (16|M0)              r28.1<2>:uw   r26.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r11.0<2>:d    r21.0<1;1,0>:d                  
// send: store the pair's FP16 word into words.
        send.ugm (16|M0)         null     r9      r28:2   0x0            0x08000584           {A@1,$2} // wr:4+2, rd:0; store.ugm.d32.a64
// Without flags bit 1, skip the errors.
(f1.0)  goto (16|M0)                         L11872                  L11872                
L11624:
        mov (8|M0)               r8.0<1>:f     r13.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r13.8<1;1,0>:hf                  {$2.src}
        mov (8|M0)               r10.0<1>:f    r26.0<1;1,0>:hf                 
        mov (8|M8)               r11.0<1>:f    r26.8<1;1,0>:hf                 
        add (16|M0)              r8.0<1>:f     r24.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r22.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@2}
        addc (8|M0)              r20.0<1>:ud   r18.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (16|M0)              r22.0<2>:hf   r8.0<1;1,0>:f                    {F@2}
        mov (16|M0)              r8.0<2>:hf    acc2.0<1;1,0>:f                 
        mov (16|M0)              r22.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r18.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r9.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r8.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r11.0<2>:d    r21.0<1;1,0>:d                  
// send: flags bit 1: store the pair's FP16 rounding errors into low.
        send.ugm (16|M0)         null     r9      r22:2   0x0            0x08000584           {A@1,$3} // wr:4+2, rd:0; store.ugm.d32.a64
L11872:
        join (16|M0)                         L11888                                
L11888:
        sync.nop                             null                             {Compacted,$3.src}
(f0.0)  sel (16|M0)              r8.0<1>:f     r106.0<1;1,0>:f   r110.0<1;1,0>:f  {Compacted,$2.src}
(W)     mov (8|M0)               r10.0<2>:ud   r8.1<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r10.1<2>:ud   r8.0<2;1,0>:ud                  
        or (16|M0)               r8.0<1>:d     r16.0<1;1,0>:d    1536:w               {Compacted}
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        shr (16|M0)              r30.0<1>:ud   r8.0<1;1,0>:ud    1:w               {I@1}
        shl (16|M0)              r20.0<1>:d    r30.0<1;1,0>:d    3:w               {Compacted,I@1}
(f0.0)  sel (16|M0)              r8.0<1>:f     r10.0<1;1,0>:f    r106.0<1;1,0>:f  {Compacted}
        addc (8|M0)              r14.0<1>:ud   r7.0<0;1,0>:ud    r20.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mul (16|M0)              r26.0<1>:f    r8.0<1;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r15.0<1>:ud   r7.0<0;1,0>:ud    r21.0<1;1,0>:ud  {AccWrEn}
(f0.0)  sel (16|M0)              acc2.0<1>:f   r110.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r6.7<0;1,0>:ud   {A@1}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (16|M0)              acc0.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,A@1}
        mov (8|M0)               r9.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r8.0<1;1,0>:ud    r6.7<0;1,0>:ud  
        mov (8|M8)               r11.0<2>:d    r15.0<1;1,0>:d                  
        shl (16|M0)              r14.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted}
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r20      r9      null:0  0x0            0x08401580           {A@2,$4} // wr:4+0, rd:4; load.ugm.d32x2.a64
        mul (16|M0)              r24.0<1>:f    acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,$4.dst}
        addc (8|M0)              r20.0<1>:ud   r19.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        mul (16|M0)              r22.0<1>:f    r26.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r19.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r13.0<1>:hf   r24.0<1;1,0>:f                  
        mov (8|M8)               r13.8<1>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               r26.0<1>:hf   r22.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r26.8<1>:hf   r23.0<1;1,0>:f                  
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r7.2<0;1,0>:ud   {I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r28.0<2>:uw   r13.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r9.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r8.0<1;1,0>:ud    r7.2<0;1,0>:ud   {I@3}
        mov (16|M0)              r28.1<2>:uw   r26.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r11.0<2>:d    r21.0<1;1,0>:d                  
// send: store the pair's FP16 word into words.
        send.ugm (16|M0)         null     r9      r28:2   0x0            0x08000584           {A@1,$6} // wr:4+2, rd:0; store.ugm.d32.a64
// Without flags bit 1, skip the errors.
(f1.0)  goto (16|M0)                         L12632                  L12632                
L12384:
        mov (8|M0)               r8.0<1>:f     r13.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r13.8<1;1,0>:hf                  {$6.src}
        mov (8|M0)               r10.0<1>:f    r26.0<1;1,0>:hf                 
        mov (8|M8)               r11.0<1>:f    r26.8<1;1,0>:hf                 
        add (16|M0)              r8.0<1>:f     r24.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r22.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@2}
        addc (8|M0)              r20.0<1>:ud   r18.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (16|M0)              r22.0<2>:hf   r8.0<1;1,0>:f                    {F@2}
        mov (16|M0)              r8.0<2>:hf    acc2.0<1;1,0>:f                 
        mov (16|M0)              r22.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r18.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r9.0<2>:d     r20.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r8.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r11.0<2>:d    r21.0<1;1,0>:d                  
// send: flags bit 1: store the pair's FP16 rounding errors into low.
        send.ugm (16|M0)         null     r9      r22:2   0x0            0x08000584           {A@1,$7} // wr:4+2, rd:0; store.ugm.d32.a64
L12632:
        join (16|M0)                         L12648                                
L12648:
        sync.nop                             null                             {Compacted,$7.src}
(f0.0)  sel (16|M0)              r8.0<1>:f     r2.0<1;1,0>:f     r112.0<1;1,0>:f  {Compacted,$6.src}
(W)     mov (8|M0)               r10.0<2>:ud   r8.1<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r10.1<2>:ud   r8.0<2;1,0>:ud                  
        or (16|M0)               r8.0<1>:d     r16.0<1;1,0>:d    1792:w               {Compacted}
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        shr (16|M0)              r22.0<1>:ud   r8.0<1;1,0>:ud    1:w               {I@1}
(f0.0)  sel (16|M0)              acc0.0<1>:f   r112.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        shl (16|M0)              r12.0<1>:d    r22.0<1;1,0>:d    3:w               {Compacted,I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
        mul (16|M0)              r14.0<1>:f    acc0.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        addc (8|M0)              r4.0<1>:ud    r7.0<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        addc (8|M8)              r5.0<1>:ud    r7.0<0;1,0>:ud    r13.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r8.1<2>:ud    r2.0<1;1,0>:ud    r6.7<0;1,0>:ud   {I@2}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.0<2>:d     r4.0<1;1,0>:d                   
        add (8|M8)               r10.1<2>:ud   r2.0<1;1,0>:ud    r6.7<0;1,0>:ud   {I@2}
        mov (8|M8)               r10.0<2>:d    r5.0<1;1,0>:d                   
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r2       r8      null:0  0x0            0x08401580           {A@1,$0} // wr:4+0, rd:4; load.ugm.d32x2.a64
        shl (16|M0)              r10.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,$0.src}
        addc (8|M0)              r8.0<1>:ud    r19.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mul (16|M0)              r14.0<1>:f    r14.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$0.dst}
        mul (16|M0)              r12.0<1>:f    acc2.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@2}
        addc (8|M8)              r9.0<1>:ud    r19.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r16.0<1>:hf   r14.0<1;1,0>:f                  
        mov (8|M8)               r16.8<1>:hf   r15.0<1;1,0>:f                  
        mov (8|M0)               r17.0<1>:hf   r12.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r17.8<1>:hf   r13.0<1;1,0>:f                  
        add (8|M0)               r3.1<2>:ud    r2.0<1;1,0>:ud    r7.2<0;1,0>:ud   {I@2}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r20.0<2>:uw   r16.0<1;1,0>:uw                  {A@3}
        mov (8|M0)               r3.0<2>:d     r8.0<1;1,0>:d                   
        add (8|M8)               r5.1<2>:ud    r2.0<1;1,0>:ud    r7.2<0;1,0>:ud   {I@3}
        mov (16|M0)              r20.1<2>:uw   r17.0<1;1,0>:uw                  {A@1}
        mov (8|M8)               r5.0<2>:d     r9.0<1;1,0>:d                   
// send: store the pair's FP16 word into words.
        send.ugm (16|M0)         null     r3      r20:2   0x0            0x08000584           {A@1,$1} // wr:4+2, rd:0; store.ugm.d32.a64
// Without flags bit 1, skip the errors.
(f1.0)  goto (16|M0)                         L13392                  L13392                
L13144:
        mov (8|M0)               r2.0<1>:f     r16.0<1;1,0>:hf                 
        mov (8|M8)               r3.0<1>:f     r16.8<1;1,0>:hf                  {$1.src}
        mov (8|M0)               r4.0<1>:f     r17.0<1;1,0>:hf                 
        mov (8|M8)               r5.0<1>:f     r17.8<1;1,0>:hf                 
        add (16|M0)              r2.0<1>:f     r14.0<1;1,0>:f    -r2.0<1;1,0>:f   {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r12.0<1;1,0>:f    -r4.0<1;1,0>:f   {Compacted,F@2}
        addc (8|M0)              r8.0<1>:ud    r18.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (16|M0)              r12.0<2>:hf   r2.0<1;1,0>:f                    {F@2}
        mov (16|M0)              r2.0<2>:hf    acc2.0<1;1,0>:f                 
        mov (16|M0)              r12.1<2>:uw   r2.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r18.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r3.1<2>:ud    r2.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r3.0<2>:d     r8.0<1;1,0>:d                   
        add (8|M8)               r5.1<2>:ud    r2.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r5.0<2>:d     r9.0<1;1,0>:d                   
// send: flags bit 1: store the pair's FP16 rounding errors into low.
        send.ugm (16|M0)         null     r3      r12:2   0x0            0x08000584           {A@1,$2} // wr:4+2, rd:0; store.ugm.d32.a64
L13392:
        join (16|M0)                         L13408                                
L13408:
(W)     mov (8|M0)               r112.0<1>:f   r80.0<1;1,0>:f                   {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L13432:
(W)     mov (16|M0)              null<1>:ud    0x50E0488A:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4C5D27FB:ud                             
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
